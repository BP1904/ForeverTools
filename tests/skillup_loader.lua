function LoadForeverToolsSkillUp(c,G,options)

    G.SkillUpForeverDB=options.saved
    if options.locale then c.locale=options.locale end
    G.ForeverToolsDB={modules={skillup={enabled=options.enabled~=false}}}
    local isLoaded=G.C_AddOns.IsAddOnLoaded
    G.C_AddOns.IsAddOnLoaded=function(name)
        if name=='SkillUpForever' and options.legacy then return true end
        return isLoaded(name)
    end
    local read=getmetatable(G).__index
    getmetatable(G).__index=function(t,key)
        if key:find('^ForeverTools') or key:find('^SLASH_') or key=='NIT' or key=='ForeverLedgerAPI' or key=='GetLibQuestieDB' then return nil end
        return read(t,key)
    end
    G.ForeverCore={external=true}
    function G.IsLoggedIn() return false end
    G.Settings.CreateControlTextContainer=function()
        local rows={}
        return {Add=function(_,value,label) rows[#rows+1]={value=value,label=label} end,
            GetData=function() return rows end}
    end
    G.Settings.CreateDropdownInitializer=function(...) return {...} end
    G.GenerateClosure=function(fn,...)
        local args={...}
        return function() return fn(unpack(args)) end
    end
    if G.ObjectiveTrackerFrame then
        function G.ObjectiveTrackerFrame:IsCollapsed() return false end
    end
    G.C_PartyInfo={}
    local create=G.CreateFrame
    G.CreateFrame=function(...)
        local frame=create(...)
        function frame:IsEventRegistered(event) return self.events[event] end
        -- The newer core listens for aura changes on player only.
        function frame:RegisterUnitEvent(event, ...) self:RegisterEvent(event) end
        function frame:IsCollapsed() return false end
        return frame
    end
    G.EventUtil.ContinueAfterAllEvents=function(callback,...)
        local pending={}
        local frame=G.CreateFrame('Frame')
        for _,event in ipairs({...}) do pending[event]=true;frame:RegisterEvent(event) end
        frame:SetScript('OnEvent',function(self,event)
            pending[event]=nil;self:UnregisterEvent(event)
            if not next(pending) then callback() end
        end)
    end
    function G.UnitName() return 'Tester' end
    G.GetUnitName=G.UnitName
    G.UNKNOWNOBJECT='Unknown Entity'
    local function Run(path,ns)
        return setfenv(assert(loadstring(readFile(path))),G)('ForeverTools',ns)
    end
    local ft={}
    Run(repo..'/ForeverTools/Core.lua',ft)
    Run(repo..'/ForeverTools/Embedded.lua',ft)
    if options.market then
        ft:RegisterModule('auctionator',{
            Market=function() return options.market end,
            Tick=function() options.market.stamp=(options.market.stamp or 0)+1 end,
        })
        local hook=G.hooksecurefunc
        G.hooksecurefunc=function(target,method,callback)
            if target==ft.modules.auctionator then
                local original=target[method]
                target[method]=function(...)
                    original(...);callback(...)
                end
            else hook(target,method,callback) end
        end
    end
    for _,entry in ipairs(entries) do
        if entry[1]=='lua' then Run(entry[2],ft)
        else
            for kind,attributes in readFile(entry[2]):gmatch('<(%w+)%s+([^>]+)>') do
                local name=attributes:match('name="([^"]+)"')
                if name then G.RegisterTemplate({name=name,type=kind,inherits=attributes:match('inherits="([^"]+)"')}) end
            end
        end
    end
    Run(repo..'/ForeverTools/Modules/SkillUp.lua',ft)
    function c.Boot() c.Fire('ADDON_LOADED','ForeverTools') end
    c.ft=ft
    if options.boot~=false then c.Boot() end
    c.ns=ft.embedded.SkillUpForever.packages.SkillUpForever.namespace
    c.runtime=ft.embedded.SkillUpForever
    c.native=G
    c.G=c.runtime.env
    return c
end
