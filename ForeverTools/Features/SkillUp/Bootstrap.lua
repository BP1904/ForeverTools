local _, FT = ...
local runtime=FT:NewEmbeddedRuntime("SkillUpForever",FT.skillUpPackages)
FT.embedded.SkillUpForever=runtime
local env=runtime.env
local native=_G
runtime.packages.ForeverCore.namespace.root="Interface\\AddOns\\ForeverTools\\Features\\SkillUp\\ForeverCore"
local app=runtime.packages.SkillUpForever.namespace
function app.HasForeverToolsPrices() return FT:IsEnabled("auctionator") end
function app.ForeverToolsPrice(itemID)
    local ah=FT.modules.auctionator
    if not ah or not ah.settings or not app.HasForeverToolsPrices() then return end
    -- Only exact base-item observations; never mix suffixes, realms or auction factions.
    local market=ah:Market()
    local record=market.prices and market.prices[tostring(itemID)..":0"]
    if type(record)~="table" or type(record.unit)~="number" or record.unit~=record.unit or record.unit<0 or record.unit==math.huge then return end
    local age=type(record.stamp)=="number" and math.max(0,math.floor((time()-record.stamp)/86400)) or nil
    return {copper=record.unit,source="forevertools",days=age,ageUnavailable=age==nil}
end
-- Keep the bundled core independent of an external ForeverCore used by other addons.
local meta=getmetatable(env)
meta.__index=function(_,key)
    if key=="ForeverCore" or key=="ForeverCoreLoader" or key=="SkillUpForever" then return nil end
    return native[key]
end
env.rawget=function(t,key)
    if t~=env then return rawget(t,key) end
    local value=rawget(t,key)
    if value~=nil then return value end
    if key=="ForeverCore" or key=="ForeverCoreLoader" or key=="SkillUpForever" then return nil end
    return rawget(native,key)
end
local create=env.CreateFrame
env.CreateFrame=function(kind,name,parent,template,...)
    local frame=create(kind,name and ("ForeverTools"..name) or nil,parent,template,...)
    if name then rawset(env,name,frame) end
    return frame
end
-- Escape resolves names through the real client global table.
env.UISpecialFrames=setmetatable({}, {__newindex=function(_,_,name)
    table.insert(native.UISpecialFrames,"ForeverTools"..name)
end})
env.table=setmetatable({}, {__index=table})
env.table.insert=function(t,...)
    if t==env.UISpecialFrames then
        local name=select(select('#',...),...)
        table.insert(native.UISpecialFrames,"ForeverTools"..name)
    else table.insert(t,...) end
end
env.tinsert=env.table.insert
-- EventUtil normally asks the client's addon list, which cannot see embedded packages.
env.EventUtil=setmetatable({}, {__index=EventUtil})
env.EventUtil.ContinueOnAddOnLoaded=function(name,callback)
    if runtime.packages[name] then
        if runtime.packages[name].loaded then return callback() end
        local frame=env.CreateFrame("Frame")
        frame:RegisterEvent("ADDON_LOADED")
        frame:SetScript("OnEvent",function(_,_,loaded)
            if loaded==name then frame:UnregisterEvent("ADDON_LOADED"); callback() end
        end)
    elseif EventUtil and EventUtil.ContinueOnAddOnLoaded then
        EventUtil.ContinueOnAddOnLoaded(name,function(...) if runtime.running then return callback(...) end end)
    end
end
-- Saved-variable reads must also see assignments made directly by upstream rawset.
env.rawset=function(t,key,value)
    if t==env and (key=="ForeverToolsSkillUpDB" or key=="ForeverToolsSkillUpCoreDB") then native[key]=value end
    return rawset(t,key,value)
end
