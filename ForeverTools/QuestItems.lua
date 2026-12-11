local _, FT = ...
local Q = {}
FT.questItems = Q

local function Secret(value) return issecretvalue and issecretvalue(value) end
local function Read(fn, ...)
    if type(fn) ~= "function" then return nil, false end
    local ok, value = pcall(fn, ...)
    if not ok or Secret(value) then return nil, false end
    return value, true
end
local function ID(value)
    return not Secret(value) and type(value) == "number" and value > 0 and value % 1 == 0
end

function Q:Context()
    -- Questie's composed Forever data includes local client corrections.
    local loader = QuestieLoader
    if not loader or type(loader.ImportModule) ~= "function" then return end
    local db = Read(loader.ImportModule, loader, "QuestieDB")
    if type(db) ~= "table" or type(db.QueryItemSingle) ~= "function"
        or type(db.QueryQuestSingle) ~= "function" then return end
    local api = C_QuestLog
    if not api or type(api.IsQuestFlaggedCompleted) ~= "function" then return end
    local count = Read(api.GetNumQuestLogEntries)
    if type(count) ~= "number" or count < 0 then return end
    local active = {}
    for index = 1, count do
        local info = Read(api.GetInfo, index)
        if type(info) ~= "table" or Secret(info.isHeader) then return end
        if not info.isHeader then
            if not ID(info.questID) then return end
            active[info.questID] = true
        end
    end
    return {db = db, active = active}
end

function Q:Classify(bag, slot, item, context)
    -- Restrict this to actual quest-class items, never trade goods or equipment.
    local getInfo = C_Item and C_Item.GetItemInfo or GetItemInfo
    if not getInfo or Secret(item.itemID) or Secret(item.hyperlink) then return "keep" end
    local values = {pcall(getInfo, item.hyperlink or item.itemID)}
    if not values[1] or Secret(values[13]) then return "keep" end
    local class = values[13] -- GetItemInfo return 12: classID (after pcall's success flag).
    if type(class) ~= "number" then return "keep" end
    local questInfo, readable = Read(C_Container and C_Container.GetContainerItemQuestInfo, bag, slot)
    if class ~= 12 then
        if type(questInfo) == "table" and (Secret(questInfo.isQuestItem) or questInfo.isQuestItem) then
            return "keep"
        end
        return "ordinary"
    end
    if not context or not ID(item.itemID) or type(item.hyperlink) ~= "string"
        or not readable or type(questInfo) ~= "table"
        or Secret(questInfo.questID) or Secret(questInfo.isActive) or questInfo.isActive
        or questInfo.questID and questInfo.questID ~= 0 then return "keep" end
    local db = context.db
    local knownClass = Read(db.QueryItemSingle, item.itemID, "class")
    local starter, starterOK = Read(db.QueryItemSingle, item.itemID, "startQuest")
    local related = Read(db.QueryItemSingle, item.itemID, "relatedQuests")
    if knownClass ~= 12 or not starterOK or starter and starter ~= 0
        or type(related) ~= "table" or not next(related) then return "keep" end
    for _, questID in pairs(related) do
        if not ID(questID) or context.active[questID] then return "keep" end
        if C_QuestLog.IsOnQuest then
            local onQuest, ok = Read(C_QuestLog.IsOnQuest, questID)
            if not ok or onQuest ~= false then return "keep" end
        end
        -- IsComplete also means ready to turn in; only the completion flag means handed in.
        if Read(C_QuestLog.IsQuestFlaggedCompleted, questID) ~= true then return "keep" end
        local name = Read(db.QueryQuestSingle, questID, "name")
        local special, specialOK = Read(db.QueryQuestSingle, questID, "specialFlags")
        local flags, flagsOK = Read(db.QueryQuestSingle, questID, "questFlags")
        if type(name) ~= "string" or name == "" or not specialOK or not flagsOK
            or special ~= nil and type(special) ~= "number"
            or flags ~= nil and type(flags) ~= "number" then return "keep" end
        special, flags = special or 0, flags or 0
        if special % 2 >= 1 or flags % 8192 >= 4096
            or flags % 65536 >= 32768 or flags % 131072 >= 65536 then return "keep" end
    end
    return "sell"
end

function Q:Preview()
    if not C_Container or type(C_Container.GetContainerItemQuestInfo) ~= "function" then
        FT:Print("Questreste: Die Questgegenstandsprüfung ist auf diesem Client nicht verfügbar; Questreste werden behalten.")
        return
    end
    local context = self:Context()
    if not context then
        FT:Print("Questreste: Questie und seine Questdaten müssen geladen sein; ohne sichere Zuordnung wird nichts verkauft.")
        return
    end
    local count = 0
    for bag = 0, NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4 do
        for slot = 1, C_Container.GetContainerNumSlots(bag) do
            local item = C_Container.GetContainerItemInfo(bag, slot)
            if item and self:Classify(bag, slot, item, context) == "sell" then
                local price = select(11, C_Item.GetItemInfo(item.hyperlink or item.itemID))
                if not Secret(price) and type(price) == "number" and price > 0 and not item.hasNoValue then
                    count = count + 1
                    FT:Print("Questrest: " .. (item.hyperlink or ("Gegenstand " .. item.itemID)) .. " × " .. item.stackCount)
                end
            end
        end
    end
    FT:Print("Questreste: " .. count .. " verkaufbare Stapel aus bereits abgegebenen Quests. Verkauf beim Händler, wenn unter /ad aktiviert.")
end

SLASH_FOREVERTOOLSQUESTITEMS1 = "/ftquestreste"
SlashCmdList.FOREVERTOOLSQUESTITEMS = function() Q:Preview() end
