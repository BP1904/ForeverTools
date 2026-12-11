local _, FT = ...
local M={title="SkillUp Forever: Berufsfenster und Lernrouten",
    description="Skillchancen, Rezeptkosten, Lernrouten und Einkaufsliste im Berufsfenster. /ftskillup öffnet Einstellungen. Ein-/Ausschalten mit /reload übernehmen."}
FT:RegisterModule("skillup",M)
local function Copy(value,seen)
    if type(value)~="table" then return value end
    seen=seen or {}; if seen[value] then return seen[value] end
    local result={};seen[value]=result
    for key,entry in pairs(value) do result[key]=Copy(entry,seen) end
    return result
end
function M:IsAvailable() return FT.embedded and FT.embedded.SkillUpForever~=nil and not self.legacyBlocked end
function M:Initialize()
    self.runtime=FT.embedded and FT.embedded.SkillUpForever
    if not self.runtime then return end
    local api=C_AddOns or _G
    self.legacyBlocked=api.IsAddOnLoaded and api.IsAddOnLoaded("SkillUpForever") or false
    for old,new in pairs({SkillUpForeverDB="ForeverToolsSkillUpDB",ForeverCoreDB="ForeverToolsSkillUpCoreDB"}) do
        if type(_G[new])~="table" and type(_G[old])=="table" then _G[new]=Copy(_G[old]) end
    end
    if self.legacyBlocked then FT:RetireLegacyAddon("SkillUpForever");return end
    self.startedEnabled=self.settings.enabled
    if not self.startedEnabled then return end
    self.runtime.running=true
    self.ready=self.runtime:Load("SkillUpForever") and true or false
    local package=self.runtime.packages.SkillUpForever
    if self.ready and package.namespace.broken then self.ready=false end
    if not self.ready then
        self.runtime:Stop()
        error("SkillUp Forever konnte nicht vollständig starten. Bitte /ftfehler prüfen.")
    end
    local ns=package.namespace
    local ah=FT.modules.auctionator
    if ah and ah.Tick and hooksecurefunc then
        local previous=ah:Market().stamp
        hooksecurefunc(ah,"Tick",function()
            local stamp=ah:Market().stamp
            if stamp~=previous then previous=stamp;ns.Changed("prices") end
        end)
    end
    ns.WhenEvent("AUCTION_HOUSE_CLOSED",function() return "prices" end)
end
function M:OnSettingsChanged() FT:Print("SkillUp Forever: Änderung gespeichert. Bitte außerhalb des Kampfes /reload eingeben.") end
function M:Open(command)
    if not self.ready or self.settings.enabled~=self.startedEnabled or not self.settings.enabled then
        FT:Print("SkillUp Forever im /ad-Menü einschalten und außerhalb des Kampfes /reload eingeben.");return
    end
    if InCombatLockdown and InCombatLockdown() then FT:Print("Bitte nach dem Kampf öffnen.");return end
    local handler=self.runtime.env.SlashCmdList.SKILLUPFOREVER
    if handler then handler(command=="settings" and "" or command or "") end
end
M.actions={
    {title="SkillUp-Einstellungen öffnen",run=function() M:Open() end},
    {title="SkillUp-Einkaufsliste öffnen",run=function() M:Open("shopping") end},
    {title="SkillUp-Diagnosebericht öffnen",run=function() M:Open("report") end},
}
SLASH_FOREVERTOOLSSKILLUP1="/ftskillup"
SlashCmdList.FOREVERTOOLSSKILLUP=function(message) M:Open(message) end
