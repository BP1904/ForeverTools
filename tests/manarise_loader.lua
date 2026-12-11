-- Load the real embedded ManaRise into the existing mock WoW client.
function LoadForeverToolsSkillUp(c,G,options)
    getmetatable(G).__index=function() return nil end
    G.ForeverToolsDB={modules={manarise={enabled=options.enabled~=false,importedProfilePending=options.importPending}}}
    G.ForeverToolsManaRiseDB=options.saved
    G.ManaRiseDB=options.legacySaved
    local loaded=G.C_AddOns.IsAddOnLoaded
    G.C_AddOns.IsAddOnLoaded=function(name)
        if name=='ManaRise' and options.legacy then return true end
        return loaded(name)
    end
    G.C_PartyInfo={}
    G.wipe=function(t) for key in pairs(t) do t[key]=nil end;return t end
    G.issecretvalue=function(value) return c.secret~=nil and rawequal(value,c.secret) end
    G.UnitPower=function(_,power) return c.power and c.power[power] or 0 end
    G.UnitPowerMax=function() return 1000 end
    G.UnitIsDeadOrGhost=function() return c.dead or false end
    G.HasAction=function(slot) return c.actions and c.actions[slot]~=nil end
    G.GetActionInfo=function(slot)
        local action=c.actions and c.actions[slot]
        if action then return action.kind or 'spell',action.id end
    end
    G.IsUsableAction=function() return c.usable~=false,c.noResource==true end
    G.C_Spell.GetSpellPowerCost=function(id) return c.costs and c.costs[id] end
    G.C_ActionBar={HasAction=G.HasAction,IsUsableAction=G.IsUsableAction}
    G.Enum.PowerType={Mana=0,Rage=1,Focus=2,Energy=3}
    G.LibStub=nil
    if options.locale then c.locale=options.locale end
    local create=G.CreateFrame
    local function Region(frame)
        for _,name in ipairs({'SetOrientation','SetDrawLayer','SetBlendMode','SetVertexColor','SetRotation',
            'SetHorizTile','SetVertTile','SetTextureSliceMargins','SetTextureSliceMode','SetSmoothing',
            'SetOrder','SetDuration','SetStartDelay','SetEndDelay','SetFromAlpha','SetToAlpha','SetOffset',
            'SetOffsetU','SetOffsetV','SetLooping','SetTranslation','SetDegrees','SetOrigin','SetScaleFrom','SetScaleTo'}) do
            if not frame[name] then frame[name]=function() end end
        end
        function frame:SetMinMaxValues(low,high) self.minimum=low;self.maximum=high end
        function frame:SetValue(value) self.value=value end
        function frame:CreateAnimationGroup()
            local group=Region(create('Frame'))
            group.animations={}
            function group:CreateAnimation()
                local anim=Region(create('Frame'));self.animations[#self.animations+1]=anim;return anim
            end
            function group:GetAnimations() return unpack(self.animations) end
            function group:Play() self.playing=true end
            function group:Stop() self.playing=false end
            function group:IsPlaying() return self.playing or false end
            return group
        end
        local texture=frame.CreateTexture
        function frame:CreateTexture(...) return Region(texture(self,...)) end
        local mask=frame.CreateMaskTexture
        function frame:CreateMaskTexture(...) return Region(mask(self,...)) end
        function frame:GetStatusBarTexture()
            self.statusTexture=self.statusTexture or self:CreateTexture()
            return self.statusTexture
        end
        return frame
    end
    G.CreateFrame=function(...)
        local frame=Region(create(...))
        function frame:IsEventRegistered(event) return self.events[event] end
        function frame:RegisterUnitEvent(event) self:RegisterEvent(event) end
        return frame
    end
    local function Run(path,ns)
        return setfenv(assert(loadstring(readFile(path))),G)('ForeverTools',ns)
    end
    local ft={}
    Run(repo..'/ForeverTools/Core.lua',ft)
    Run(repo..'/ForeverTools/Embedded.lua',ft)
    for _,entry in ipairs(entries) do
        if entry[1]=='lua' then Run(entry[2],ft) end
    end
    Run(repo..'/ForeverTools/Modules/ManaRise.lua',ft)
    c.ft=ft;c.native=G
    c.Fire('ADDON_LOADED','ForeverTools')
    c.runtime=ft.embedded.ManaRise
    c.ns=c.runtime.packages.ManaRise.namespace
    c.G=c.runtime.env
    if not options.legacy then c.Fire('PLAYER_LOGIN');c.Advance(0) end
    return c
end
