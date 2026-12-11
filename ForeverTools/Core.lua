local addonName, FT = ...
_G.ForeverTools = FT
FT.name = addonName
FT.modules = {}
FT.order = {}

local function Copy(value, seen)
    if type(value)~="table" then return value end
    seen=seen or {}
    if seen[value] then return seen[value] end
    local out={};seen[value]=out
    for key,item in pairs(value) do out[key]=Copy(item,seen) end
    return out
end

local function Read(fn, ...)
    if type(fn)~="function" then return end
    local ok,value=pcall(fn,...)
    if ok and not (issecretvalue and issecretvalue(value)) then return value end
end

function FT:CharacterIdentity()
    local short=Read(UnitName,"player")
    local name=Read(GetUnitName,"player",true) or short
    local realm=Read(GetRealmName)
    if type(name)~="string" or name=="" or name==UNKNOWNOBJECT or name=="Unknown Entity" then return end
    if type(realm)~="string" then realm="" end
    -- Forever can hide realm information. A player's GUID identifies the
    -- character without depending on realm APIs or the (non-unique) first name.
    local guid=Read(UnitGUID,"player")
    local normalized=Read(GetNormalizedRealmName)
    if type(normalized)~="string" or normalized=="" then normalized=realm:gsub("%s+","") end
    local fallback=normalized~="" and name.."-"..normalized or name
    local key=type(guid)=="string" and guid:match("^Player%-") and guid or fallback
    local legacy=type(short)=="string" and normalized~="" and short.."-"..normalized or nil
    return key,name,realm,legacy
end

function FT:PrepareCharacterProfile()
    local key,name,realm,legacy=self:CharacterIdentity()
    if not key then return false end
    local db=self.db
    db.characterProfiles=type(db.characterProfiles)=="table" and db.characterProfiles or {}
    if type(db.characterProfileDefaults)~="table" then
        -- Freeze the pre-profile settings once. A new alt never inherits the
        -- changes made later to whichever character logged in most recently.
        db.characterProfileDefaults=Copy(db.modules)
        for _,settings in pairs(db.characterProfileDefaults) do
            if type(settings)=="table" then settings.visibilityBackup=nil end
        end
    end
    local profile=db.characterProfiles[key]
    if type(profile)~="table" and legacy and legacy~=key then
        local previous=db.characterProfiles[legacy]
        if type(previous)=="table" and (not previous.guid or previous.guid==key) then
            profile=previous
            db.characterProfiles[key]=profile
            db.characterProfiles[legacy]=nil
        end
    end
    self.profileIsNew=type(profile)~="table"
    if self.profileIsNew then
        profile={modules=Copy(db.characterProfileDefaults)}
        -- Graphics backups belong to the character that originally made them.
        local previous=db.modules.questmarkers
        if not next(db.characterProfiles) and type(previous)=="table" and previous.visibilityBackup then
            profile.modules.questmarkers=profile.modules.questmarkers or {}
            profile.modules.questmarkers.visibilityBackup=Copy(previous.visibilityBackup)
        end
        db.characterProfiles[key]=profile
    end
    profile.name=name
    if realm~="" or type(profile.realm)~="string" then profile.realm=realm end
    if key:match("^Player%-") then profile.guid=key end
    profile.modules=type(profile.modules)=="table" and profile.modules or {}
    self.activeCharacterKey,self.selectedCharacterKey=key,key
    -- Keep the established storage API for every module and the updater.
    db.modules=profile.modules
    return true
end

function FT:IsEditingCurrentCharacter()
    return not self.activeCharacterKey or self.selectedCharacterKey==self.activeCharacterKey
end

function FT:GetCharacterProfiles()
    local profiles={}
    for key,profile in pairs(self.db.characterProfiles or {}) do
        if type(profile)=="table" and type(profile.name)=="string" then
            profiles[#profiles+1]={key=key,name=profile.name,realm=profile.realm or ""}
        end
    end
    table.sort(profiles,function(a,b)
        if a.name==b.name then return a.realm<b.realm end
        return a.name<b.name
    end)
    return profiles
end

function FT:SelectedCharacterLabel()
    local profile=self.db.characterProfiles and self.db.characterProfiles[self.selectedCharacterKey]
    return profile and (profile.name..(profile.realm~="" and " - "..profile.realm or "")) or "Charakter wird erkannt..."
end

function FT:SelectCharacterProfile(key)
    local profile=self.db.characterProfiles and self.db.characterProfiles[key]
    if type(profile)~="table" or type(profile.modules)~="table" then return false end
    self.selectedCharacterKey=key
    if self.menu then self.menu:Refresh() end
    return true
end

function FT:SelectedSettings(id)
    if self:IsEditingCurrentCharacter() then return self.db.modules[id] end
    local profile=self.db.characterProfiles[self.selectedCharacterKey]
    local settings=profile.modules[id]
    if type(settings)~="table" then settings={};profile.modules[id]=settings end
    if settings.enabled==nil then settings.enabled=true end
    for key,value in pairs(self.modules[id].defaults or {}) do
        if settings[key]==nil then settings[key]=Copy(value) end
    end
    return settings
end

function FT:IsSelectedEnabled(id) return self:SelectedSettings(id).enabled and true or false end

function FT:SetSelectedEnabled(id,enabled)
    if self:IsEditingCurrentCharacter() then self:SetEnabled(id,enabled)
    else self:SelectedSettings(id).enabled=enabled and true or false end
end

function FT:SetSelectedOption(id,key,value)
    self:SelectedSettings(id)[key]=value
    local module=self.modules[id]
    if self:IsEditingCurrentCharacter() and module.OnSettingsChanged then module:OnSettingsChanged() end
end

function FT:RetireLegacyAddon(name)
    local api = C_AddOns or _G
    if type(api.DisableAddOn) == "function" and UnitName then
        -- Migrate each character when it logs in; do not disable unmigrated alts.
        local ok = pcall(api.DisableAddOn, name, UnitName("player"))
        if ok then
            self:Print(name .. ": Einstellungen übernommen. Die alte Einzelversion ist deaktiviert; ab dem nächsten /reload läuft das integrierte Modul.")
            return
        end
    end
    self:Print(name .. ": Einstellungen übernommen. Bitte die alte Einzelversion in der Addon-Auswahl deaktivieren und /reload eingeben.")
end

function FT:Print(message)
    DEFAULT_CHAT_FRAME:AddMessage("|cff65d6adForeverTools:|r " .. message)
end

function FT:RegisterModule(id, definition)
    assert(not self.modules[id], "Duplicate ForeverTools module: " .. id)
    self.modules[id] = definition
    self.order[#self.order + 1] = id
end

function FT:IsEnabled(id)
    local settings = self.db and self.db.modules and self.db.modules[id]
    return settings and settings.enabled or false
end

function FT:SetEnabled(id, enabled)
    self.db.modules[id].enabled = enabled and true or false
    local module = self.modules[id]
    if module.OnSettingsChanged then module:OnSettingsChanged() end
end

function FT:Initialize()
    ForeverToolsDB = type(ForeverToolsDB) == "table" and ForeverToolsDB or {}
    self.db = ForeverToolsDB
    self.db.modules = type(self.db.modules) == "table" and self.db.modules or {}
    self:PrepareCharacterProfile()
    for _, id in ipairs(self.order) do
        local module = self.modules[id]
        local settings = self.db.modules[id]
        if type(settings) ~= "table" then
            settings = {}
            self.db.modules[id] = settings
        end
        if settings.enabled == nil then settings.enabled = true end
        for key, value in pairs(module.defaults or {}) do
            if settings[key] == nil then settings[key] = Copy(value) end
        end
        module.settings = settings
    end
    -- Prepare every module's settings first. A client/API error in one module
    -- must not prevent later modules or the common launcher from starting.
    for _, id in ipairs(self.order) do
        local module = self.modules[id]
        if module.Initialize then
            local ok, err = pcall(module.Initialize, module)
            if not ok then
                module.initError = tostring(err)
                if self.RecordDiagnostic then self:RecordDiagnostic("INITIALIZE_ERROR",addonName,id..": "..module.initError) end
                self:Print((module.title or id) .. ": Startfehler: " .. module.initError)
            end
        end
    end
    if self.CreateLauncher and not self.launcher then self:CreateLauncher() end
    self:Print("geladen. Menü: Minimap-Schaltfläche, /ad oder /forevertools")
    if self.PrintUpdateStatus then self:PrintUpdateStatus() end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(_, event, name)
    if event=="ADDON_LOADED" and name == addonName then
        events:UnregisterEvent("ADDON_LOADED")
        -- A loading screen can deliver ADDON_LOADED before the player name.
        -- Choose the character before any module starts with its saved switches.
        if type(UnitName)=="function" and type(GetRealmName)=="function" and not FT:CharacterIdentity() then
            events:RegisterEvent("PLAYER_LOGIN")
            return
        end
        FT:Initialize()
    elseif event=="PLAYER_LOGIN" then
        events:UnregisterEvent("PLAYER_LOGIN")
        FT:Initialize()
    end
end)
