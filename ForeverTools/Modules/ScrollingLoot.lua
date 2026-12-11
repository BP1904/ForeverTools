local _, FT = ...
local M = {
    title = "Beuteanzeige: Simple Scrolling Loot",
    description = "Eigene Beute mit Symbol, Qualität und Menge. Einstellungen, Vorschau und Position: /ftloot.",
    defaults = {},
}
FT:RegisterModule("scrollingloot", M)
local ns = FT.scrollingLoot

local function Copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for key, entry in pairs(value) do result[key] = Copy(entry) end
    return result
end

function M:IsAvailable()
    return ns and ns.Core and not self.legacyBlocked
end

function M:OnSettingsChanged()
    if not self.started then return end
    local enabled = FT:IsEnabled("scrollingloot") and not self.legacyBlocked
    if ns.Database.Get("enabled") ~= enabled then ns.Database.Set("enabled", enabled) end
    if not enabled then
        ns.ItemResolver.ClearPending()
        ns.NotificationManager.Clear()
        ns.NotificationManager.LockAnchor()
    end
end

function M:Initialize()
    local api = C_AddOns or _G
    self.legacyBlocked = api.IsAddOnLoaded and api.IsAddOnLoaded("SimpleScrollingLoot") or false
    if type(ForeverToolsScrollingLootDB) ~= "table" then
        ForeverToolsScrollingLootDB = type(SimpleScrollingLootDB) == "table" and Copy(SimpleScrollingLootDB) or {}
        ForeverToolsScrollingLootDB.showLoginMessage = false
        if ForeverToolsScrollingLootDB.enabled ~= nil then
            self.settings.enabled = ForeverToolsScrollingLootDB.enabled and true or false
        end
    end
    -- Never run two loot engines during migration. The old addon stops next reload.
    if self.legacyBlocked then
        FT:RetireLegacyAddon("SimpleScrollingLoot")
        return
    end
    ForeverToolsScrollingLootDB.enabled = FT:IsEnabled("scrollingloot")
    ns.Events.Initialize()
    ns.Core.OnAddonLoaded()
    self.started = true
    ns.Database.RegisterCallback("enabled", function(enabled)
        self.settings.enabled = enabled and true or false
        if not enabled then
            ns.ItemResolver.ClearPending()
            ns.NotificationManager.Clear()
            ns.NotificationManager.LockAnchor()
        end
    end)
    self:OnSettingsChanged()
end

function M:Open(command)
    if not self.started then
        FT:Print("Beuteanzeige noch nicht verfügbar. Bitte außerhalb des Kampfes /reload eingeben.")
        return
    end
    if command == "on" or command == "off" then
        FT:SetEnabled("scrollingloot", command == "on")
    elseif command == "test" then ns.NotificationManager.ShowTestNotifications()
    elseif command == "unlock" then ns.NotificationManager.UnlockAnchor()
    elseif command == "lock" then ns.NotificationManager.LockAnchor()
    elseif command == "api" then ns.CompatibilityProbe.RunReport()
    else ns.Options.Open() end
end

M.actions = {
    {title="Beuteanzeige einstellen", run=function() M:Open() end},
    {title="Beutevorschau anzeigen", run=function() M:Open("test") end},
    {title="Position verschieben", run=function() M:Open("unlock") end},
    {title="Position sperren", run=function() M:Open("lock") end},
}
SLASH_FOREVERTOOLSLOOT1 = "/ftloot"
SlashCmdList.FOREVERTOOLSLOOT = function(message)
    M:Open((message or ""):lower():match("^%s*(.-)%s*$"))
end
