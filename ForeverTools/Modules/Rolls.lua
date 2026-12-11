local _, FT = ...
local M = {
    title = "Würfeln",
    description = "Kleine Zahlen direkt neben Bedarf und Gier im originalen WoW-Beutewurf. Zählt die gewählten Würfe von Gruppe und Raid.",
    defaults = {},
}
FT:RegisterModule("rolls", M)

local function Plain(value)
    if issecretvalue and issecretvalue(value) then return nil end
    return value
end
local function Number(value) return tonumber(Plain(value)) end
local function Text(value)
    value = Plain(value)
    return type(value)=="string" and value or nil
end
local function Read(fn, ...)
    if type(fn)~="function" then return nil end
    local ok, value = pcall(fn, ...)
    if ok then return Plain(value) end
end

-- Each snapshot replaces the previous choices. Repeated events never add votes.
function M:Store(key, link, choices, done, remaining, rollID)
    if not FT:IsEnabled("rolls") then return end
    local now = GetTime()
    local record = self.records[key]
    if not record then
        self.serial = self.serial + 1
        record = {key=key, serial=self.serial}
        self.records[key] = record
    end
    record.rollID = rollID
    record.link = Text(link) or record.link or "Gegenstand wird geladen …"
    record.need, record.greed, record.pass, record.other, record.waiting = 0, 0, 0, 0, 0
    record.unknown = choices==nil
    for _, choice in pairs(choices or {}) do
        if choice=="need" then record.need=record.need+1
        elseif choice=="greed" then record.greed=record.greed+1
        elseif choice=="pass" then record.pass=record.pass+1
        elseif choice=="waiting" then record.waiting=record.waiting+1
        elseif choice=="other" then record.other=record.other+1
        else record.unknown=true end
    end
    if done then record.finished = record.finished or now
    else record.finished=nil end
    record.expires = record.finished and record.finished+30 or now+math.max(1, remaining or 180)+30
    local ordered={}
    for _,r in pairs(self.records) do ordered[#ordered+1]=r end
    table.sort(ordered,function(a,b) return a.serial>b.serial end)
    for i=101,#ordered do self.records[ordered[i].key]=nil end
    self:Render()
end

function M:ReadDrop(encounterID, dropID)
    encounterID, dropID = Number(encounterID), Number(dropID)
    if not encounterID or not dropID then return end
    local H = C_LootHistory
    local info = H and Read(H.GetSortedInfoForDrop, encounterID, dropID)
    if type(info)~="table" then return end
    local S = Enum and Enum.EncounterLootDropRollState or {}
    local states = {
        [S.NeedMainSpec or 0]="need", [S.NeedOffSpec or 1]="need",
        [S.Greed or 3]="greed", [S.Pass or 5]="pass",
        [S.NoRoll or 4]="waiting", [S.Transmog or 2]="other",
    }
    local choices
    local rolls = Plain(info.rollInfos)
    if type(rolls)=="table" then
        choices = {}
        for i, roll in ipairs(rolls) do
            choices[i] = type(roll)=="table" and states[Number(roll.state)] or "unknown"
            if not choices[i] then choices[i]="unknown" end
        end
    end
    local remaining
    local start, duration, clock = Number(info.startTime), Number(info.duration), H and Number(Read(H.GetLootHistoryTime))
    if start and duration and clock then remaining=start+duration-clock end
    local done = Plain(info.allPassed)==true or type(Plain(info.winner))=="table" or (remaining and remaining<=0)
    if remaining and remaining < -30 then return end
    self:Store("drop:"..encounterID..":"..dropID, info.itemHyperlink, choices, done, remaining)
end

function M:ReadEncounter(encounterID)
    encounterID = Number(encounterID)
    if not encounterID then return end
    local H = C_LootHistory
    local drops = H and Read(H.GetSortedDropsForEncounter, encounterID)
    if type(drops)~="table" then return end
    for _, info in ipairs(drops) do
        if type(info)=="table" then self:ReadDrop(encounterID, info.lootListKey) end
    end
end

function M:ReadLegacy(index)
    local H = C_LootHistory
    index = Number(index)
    if not index or not H or type(H.GetItem)~="function" or type(H.GetPlayerInfo)~="function" then return end
    local ok, rollID, link, count, done = pcall(H.GetItem, index)
    rollID, count = Number(rollID), Number(count)
    if not ok or not rollID or not count then return end
    local choices = {}
    for i=1,math.min(count,40) do
        local good, _, _, kind = pcall(H.GetPlayerInfo, index, i)
        kind = Number(kind)
        choices[i] = good and ({[0]="pass",[1]="need",[2]="greed",[3]="other"})[kind] or nil
        if not choices[i] then choices[i]=good and kind==nil and "waiting" or "unknown" end
    end
    self:Store("roll:"..rollID, link, choices, Plain(done)==true, nil, rollID)
end

local function Usable(frame)
    return frame and (not frame.IsForbidden or Read(frame.IsForbidden,frame)==false)
end

function M:NativeFrames()
    local frames,seen={},{}
    local function Add(frame)
        if Usable(frame) and not seen[frame] then seen[frame]=true;frames[#frames+1]=frame end
    end
    local container=GroupLootContainer
    if Usable(container) then
        for _,frame in pairs(container.rollFrames or {}) do Add(frame) end
    end
    for i=1,4 do Add(_G["GroupLootFrame"..i]) end
    return frames
end

function M:RecordForRoll(rollID, link, frames)
    local direct=self.records["roll:"..rollID]
    if direct and direct.expires>GetTime() then return direct end
    -- The modern history has no documented rollID mapping. Match the FULL link
    -- only when both sides are unique; never borrow another identical drop's votes.
    if not link then return end
    local nativeIDs={}
    for _,frame in ipairs(frames) do
        local id=Number(frame.rollID)
        if id and Read(frame.IsShown,frame) and Text(Read(GetLootRollItemLink,id))==link then nativeIDs[id]=true end
    end
    local n=0
    for _ in pairs(nativeIDs) do n=n+1 end
    if n~=1 then return end
    local match
    for _,record in pairs(self.records) do
        if not record.rollID and record.link==link and record.expires>GetTime() then
            if match then return end
            match=record
        end
    end
    return match
end

function M:Label(frame, button, kind)
    if not Usable(button) or type(button.CreateFontString)~="function" then return end
    local labels=self.labels[frame]
    if not labels then labels={};self.labels[frame]=labels end
    local entry=labels[kind]
    if entry and entry.button==button then return entry.text end
    if entry then entry.text:SetText("") end
    local text=button:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
    text:SetPoint("RIGHT",button,"LEFT",-1,0)
    text:SetWidth(14)
    text:SetJustifyH("RIGHT")
    if text.GetFont then
        local font=Read(text.GetFont,text)
        if font then text:SetFont(font,12,"OUTLINE") end
    end
    if kind=="need" then text:SetTextColor(0.4,1,0.65) else text:SetTextColor(1,0.82,0) end
    labels[kind]={button=button,text=text}
    return text
end

function M:Render()
    for frame,labels in pairs(self.labels) do
        if Usable(frame) then for _,entry in pairs(labels) do entry.text:SetText("") end end
    end
    if not FT:IsEnabled("rolls") then return end
    local frames=self:NativeFrames()
    for _,frame in ipairs(frames) do
        local id=Number(frame.rollID)
        if id and Read(frame.IsShown,frame)==true then
            local link=Text(Read(GetLootRollItemLink,id))
            local record=self:RecordForRoll(id,link,frames)
            local buttons=frame.LootButtonContainer or frame
            for kind,button in pairs({need=buttons.NeedButton or frame.NeedButton,
                greed=buttons.GreedButton or frame.GreedButton}) do
                local label=self:Label(frame,button,kind)
                if label then label:SetText(record and not record.unknown and tostring(record[kind]) or "?") end
            end
        end
    end
end

function M:Clear()
    self.records={}
    self:Render()
end

function M:OnSettingsChanged() self:Render() end

function M:Open(command)
    if command=="off" or command=="on" then FT:SetEnabled("rolls",command=="on") end
    self:Render()
    FT:Print("Würfeln: "..(FT:IsEnabled("rolls") and "an" or "aus")
        ..". Zahlen stehen direkt neben Bedarf und Gier im WoW-Beutewurf. ? = noch keine eindeutig zuordenbaren Daten.")
end

function M:InstallHooks()
    if not hooksecurefunc then return end
    for _,name in ipairs({"GroupLootFrame_OnShow","GroupLootFrame_SetupItemDisplay","GroupLootContainer_AddFrame"}) do
        if not self.hooked[name] and type(_G[name])=="function" then
            hooksecurefunc(name,function() self:Render() end)
            self.hooked[name]=true
        end
    end
end

function M:Initialize()
    self.records,self.serial,self.hooked={},0,{}
    self.labels=setmetatable({},{__mode="k"})
    local f=CreateFrame("Frame")
    self.events=f
    self:InstallHooks()
    local events={"LOOT_HISTORY_CLEAR_HISTORY","PLAYER_ENTERING_WORLD","ADDON_LOADED",
        "START_LOOT_ROLL","CANCEL_LOOT_ROLL","CANCEL_ALL_LOOT_ROLLS"}
    local H=C_LootHistory
    if H and type(H.GetSortedInfoForDrop)=="function" then
        events[#events+1]="LOOT_HISTORY_UPDATE_DROP"
        events[#events+1]="LOOT_HISTORY_UPDATE_ENCOUNTER"
    end
    if H and type(H.GetItem)=="function" then
        events[#events+1]="LOOT_HISTORY_ROLL_CHANGED"
        events[#events+1]="LOOT_HISTORY_ROLL_COMPLETE"
        events[#events+1]="LOOT_HISTORY_FULL_UPDATE"
    end
    for _,event in ipairs(events) do pcall(f.RegisterEvent,f,event) end
    f:SetScript("OnEvent",function(_,event,a,b)
        if event=="ADDON_LOADED" then self:InstallHooks();self:Render();return end
        if not FT:IsEnabled("rolls") then return end
        if event=="LOOT_HISTORY_CLEAR_HISTORY" or event=="PLAYER_ENTERING_WORLD" or event=="CANCEL_ALL_LOOT_ROLLS" then self:Clear()
        elseif event=="LOOT_HISTORY_UPDATE_DROP" then self:ReadDrop(a,b)
        elseif event=="LOOT_HISTORY_UPDATE_ENCOUNTER" then self:ReadEncounter(a)
        elseif event=="LOOT_HISTORY_FULL_UPDATE" then
            local count=Number(Read(H.GetNumItems)) or 0
            for i=1,math.min(count,100) do self:ReadLegacy(i) end
        elseif event=="LOOT_HISTORY_ROLL_CHANGED" or event=="LOOT_HISTORY_ROLL_COMPLETE" then self:ReadLegacy(a)
        else self:Render() end
    end)
    -- Also handles native frames being reused, hidden or shown after our event.
    local elapsed=0
    f:SetScript("OnUpdate",function(_,delta)
        elapsed=elapsed+delta
        if elapsed<0.25 then return end
        elapsed=0
        if not FT:IsEnabled("rolls") then return end
        for key,record in pairs(self.records) do if record.expires<GetTime() then self.records[key]=nil end end
        self:Render()
    end)
end

M.actions={{title="Status der Würfelzähler",run=function() M:Open() end}}
SLASH_FOREVERTOOLSROLLS1="/ftwuerfeln"
SLASH_FOREVERTOOLSROLLS2="/ftroll"
SlashCmdList.FOREVERTOOLSROLLS=function(message) M:Open((message or ""):lower():match("^%s*(.-)%s*$")) end

