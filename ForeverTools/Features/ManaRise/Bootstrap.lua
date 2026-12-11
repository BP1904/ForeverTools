local _, FT = ...
local runtime=FT:NewEmbeddedRuntime("ManaRise",FT.manaRisePackages)
FT.embedded.ManaRise=runtime
local env=runtime.env
local create=env.CreateFrame
env.CreateFrame=function(kind,name,parent,template,...)
    local frame=create(kind,name and ("ForeverTools"..name) or nil,parent,template,...)
    if name then rawset(env,name,frame) end
    return frame
end
local special=UISpecialFrames
env.UISpecialFrames=setmetatable({}, {__newindex=function(_,_,name) table.insert(special,"ForeverTools"..name) end})
env.table=setmetatable({}, {__index=table})
env.table.insert=function(t,...)
    if t==env.UISpecialFrames then
        local name=select(select('#',...),...)
        table.insert(special,"ForeverTools"..name)
    else table.insert(t,...) end
end
env.tinsert=env.table.insert
