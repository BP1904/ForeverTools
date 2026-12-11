local _, FT = ...
local M={title="ManaRise: Ressourcen auf Zaubersymbolen",
    description="Mana, Wut, Energie und Fokus als Füllung auf Zaubersymbolen. Einstellungen: /ftmr. Vorschau: /ftmr test."}
FT:RegisterModule("manarise",M)
local function Copy(value,seen)
    if type(value)~="table" then return value end
    seen=seen or {};if seen[value] then return seen[value] end
    local out={};seen[value]=out
    for key,entry in pairs(value) do out[key]=Copy(entry,seen) end
    return out
end
function M:IsAvailable() return self.runtime~=nil and not self.legacyBlocked end
function M:Initialize()
    self.runtime=FT.embedded and FT.embedded.ManaRise
    if not self.runtime then return end
    local api=C_AddOns or _G
    self.legacyBlocked=api.IsAddOnLoaded and api.IsAddOnLoaded("ManaRise") or false
    if type(ForeverToolsManaRiseDB)~="table" then
        if type(ManaRiseDB)=="table" then
            ForeverToolsManaRiseDB=Copy(ManaRiseDB)
            self.settings.importedProfilePending=true
        else ForeverToolsManaRiseDB={minimap={hide=true}} end
    end
    if self.legacyBlocked then FT:RetireLegacyAddon("ManaRise");return end
    self.runtime.running=true
    if not self.runtime:Load("ManaRise") then self.runtime:Stop();error("ManaRise konnte nicht starten.") end
    local app=self.runtime.packages.ManaRise.namespace
    self.app=app
    local init=app.InitDB
    app.InitDB=function(ns)
        init(ns)
        if self.settings.importedProfilePending then self.settings.enabled=ns.db.enabled;self.settings.importedProfilePending=nil
        else ns.db.enabled=self.settings.enabled end
    end
    local apply=app.ApplySettings
    app.ApplySettings=function(ns,...)
        self.settings.enabled=ns.db.enabled and true or false
        return apply(ns,...)
    end
    -- Keep the original single PLAYER_LOGIN handler and add no second startup path.
    local handler=app.eventFrame:GetScript("OnEvent")
    app.eventFrame:SetScript("OnEvent",function(frame,event,...)
        handler(frame,event,...)
        if event=="PLAYER_LOGIN" then
            self.ready=app.db~=nil and app.apiOK and #app.errors==0
            if not self.ready then
                self.initError="ManaRise-Start unvollständig. Diagnose: /ftmr report"
                if FT.RecordDiagnostic then FT:RecordDiagnostic("INITIALIZE_ERROR","ForeverTools",self.initError) end
                FT:Print(self.initError)
            end
        end
    end)
end
function M:OnSettingsChanged()
    if not self.app or not self.app.db then return end
    self.app.db.enabled=self.settings.enabled and true or false
    self.app:ApplySettings()
    if self.app.Options then self.app.Options:Refresh() end
end
function M:Open(command)
    if not self.app or not self.app.db then FT:Print("ManaRise noch nicht bereit. Bitte außerhalb des Kampfes neu laden.");return end
    local handler=self.runtime.env.SlashCmdList.MANARISE
    if handler then handler(command=="settings" and "" or command or "") end
end
M.actions={
    {title="ManaRise einstellen",run=function() M:Open() end},
    {title="Ressourcen-Vorschau starten",run=function() M:Open("test") end},
    {title="Vorschau beenden",run=function() M:Open("test stop") end},
    {title="ManaRise-Status anzeigen",run=function() M:Open("status") end},
}
SLASH_FOREVERTOOLSMANARISE1="/ftmr"
SLASH_FOREVERTOOLSMANARISE2="/ftmanarise"
SlashCmdList.FOREVERTOOLSMANARISE=function(message) M:Open(message) end
