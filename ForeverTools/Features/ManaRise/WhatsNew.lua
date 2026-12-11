-- Original ManaRise adaptation; see NOTICE.txt.
local _, FT = ...
local function Component(...)

-- ManaRise - WhatsNew.lua
-- A one-time window after an update (or a first install) with curated
-- highlights, and /mr whatsnew to open it again. It never opens in combat: the
-- window waits for PLAYER_REGEN_ENABLED. The frame is only created out of combat.
-- To add highlights for a new version, append one entry to HIGHLIGHTS.

local _, ns = ...
local L = ns.L

local W = {}
ns.WhatsNew = W

-- Oldest first. Each entry: version, list of short highlights.
local HIGHLIGHTS = {
    { version = "1.12.15", items = {
        "The ManaRise logo on the options page.",
    } },
    { version = "1.12.16", items = {
        "Calmer liquid waves: new Wave intensity option (Low is the default) and a separate Wave speed.",
        "Stance and form buttons now get the resource fill too.",
    } },
    { version = "1.12.17", items = {
        "Settings per bar category: main bar, additional bars, stance bar and other buttons can each use their own look.",
    } },
    { version = "1.12.19", items = {
        "Style per resource: Liquid, Flat, Ice, Burning or Burning parchment separately for Mana, Rage, Energy and Focus.",
    } },
    { version = "1.12.24", items = {
        "ManaRise's own color picker with Red, Green, Blue and Opacity sliders.",
    } },
    { version = "1.12.25", items = {
        "Settings can be saved per character (Settings profile: Whole account, Per class, Per character).",
    } },
    { version = "1.12.26", items = {
        "Behavior colors: choose the color of the ready flash, edge pulse and sweep per resource.",
    } },
    { version = "1.12.28", items = {
        "Cooldown Manager support: the Essential and Utility icons show the resource fill too.",
    } },
    { version = "1.12.29", items = {
        "A simpler options page: one Resource dropdown for Style per resource and Behavior colors.",
    } },
    { version = "1.12.30", items = {
        "This window. It opens once after an update; type /mr whatsnew to see it again.",
    } },
}
W.HIGHLIGHTS = HIGHLIGHTS

local WELCOME = {
    "Spell icons on your action bars fill up as you regenerate the mana, rage, energy or focus they need.",
    "Open the options with the minimap button, or from Game Menu > Options > AddOns > ManaRise.",
    "Type /mr for the list of commands. /mr whatsnew shows this window again.",
}
W.WELCOME = WELCOME

local function Parse(v)
    local t = {}
    for n in string.gmatch(tostring(v or ""), "%d+") do t[#t + 1] = tonumber(n) end
    return t
end

-- -1, 0 or 1
function W.Compare(a, b)
    local x, y = Parse(a), Parse(b)
    for i = 1, math.max(#x, #y) do
        local p, q = x[i] or 0, y[i] or 0
        if p ~= q then return p < q and -1 or 1 end
    end
    return 0
end

-- Entries newer than `from` (false = all) up to `current`, newest first.
function W:Range(from, current)
    local out = {}
    for i = #HIGHLIGHTS, 1, -1 do
        local e = HIGHLIGHTS[i]
        if (not from or W.Compare(e.version, from) > 0) and W.Compare(e.version, current) <= 0 then
            out[#out + 1] = e
        end
    end
    return out
end

function W:BuildText(mode, from)
    local lines = {}
    if mode == "welcome" then
        lines[#lines + 1] = L.WHATSNEW_WELCOME
        lines[#lines + 1] = ""
        for _, s in ipairs(WELCOME) do lines[#lines + 1] = "- " .. s end
        return table.concat(lines, "\n")
    end
    local entries = self:Range(from, ns.version)
    if #entries == 0 then return nil end
    if from then
        lines[#lines + 1] = string.format(L.WHATSNEW_RANGE, tostring(from), tostring(ns.version))
    else
        lines[#lines + 1] = L.WHATSNEW_ALL
    end
    for _, e in ipairs(entries) do
        lines[#lines + 1] = ""
        lines[#lines + 1] = "|cffffd100v" .. e.version .. "|r"
        for _, s in ipairs(e.items) do lines[#lines + 1] = "- " .. s end
    end
    return table.concat(lines, "\n")
end

local function Build()
    local f = CreateFrame("Frame", "ManaRiseWhatsNewFrame", UIParent, "BackdropTemplate")
    f:SetSize(520, 380)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    -- Blizzard's dialog frame (border and header textures), tinted bronze. The
    -- background is our own brown texture so the tint does not depend on how
    -- the client applies backdrop colors.
    local bg = f:CreateTexture(nil, "BACKGROUND")
    bg:SetPoint("TOPLEFT", f, "TOPLEFT", 8, -8)
    bg:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -8, 8)
    bg:SetColorTexture(0.22, 0.14, 0.08, 0.97)
    if f.SetBackdrop then
        f:SetBackdrop({
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
            tile = true, tileSize = 32, edgeSize = 32,
            insets = { left = 11, right = 12, top = 12, bottom = 11 },
        })
        if f.SetBackdropBorderColor then f:SetBackdropBorderColor(1, 0.72, 0.4, 1) end
    end

    local header = f:CreateTexture(nil, "ARTWORK")
    header:SetTexture("Interface\\DialogFrame\\UI-DialogBox-Header")
    header:SetSize(400, 64)
    header:SetPoint("TOP", f, "TOP", 0, 12)
    if header.SetVertexColor then header:SetVertexColor(1, 0.72, 0.4) end
    local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOP", header, "TOP", 0, -14)
    title:SetText(L.WHATSNEW_TITLE)

    local x = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    x:SetPoint("TOPRIGHT", f, "TOPRIGHT", -6, -6)
    x:SetScript("OnClick", function() f:Hide() end)

    local scroll = CreateFrame("ScrollFrame", "ManaRiseWhatsNewScroll", f, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", f, "TOPLEFT", 24, -44)
    scroll:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -42, 78)
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(460, 10)
    scroll:SetScrollChild(child)
    local body = child:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    body:SetPoint("TOPLEFT", child, "TOPLEFT", 0, 0)
    body:SetWidth(460)
    if body.SetJustifyH then body:SetJustifyH("LEFT") end
    if body.SetJustifyV then body:SetJustifyV("TOP") end
    f.body, f.child = body, child

    local check = CreateFrame("CheckButton", "ManaRiseWhatsNewCheck", f, "UICheckButtonTemplate")
    check:SetSize(24, 24)
    check:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 20, 44)
    check:SetScript("OnClick", function(self)
        ns.root.hideWhatsNew = self:GetChecked() and true or false
    end)
    local label = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    label:SetPoint("LEFT", check, "RIGHT", 4, 0)
    label:SetText(L.WHATSNEW_DISABLE)
    f.check = check

    local close = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    close:SetSize(100, 22)
    close:SetPoint("BOTTOM", f, "BOTTOM", 0, 18)
    close:SetText(L.REPORT_CLOSE)
    close:SetScript("OnClick", function() f:Hide() end)

    if type(UISpecialFrames) == "table" then table.insert(UISpecialFrames, "ManaRiseWhatsNewFrame") end
    return f
end

-- Opens the window. Returns true if it opened (or was queued for after combat).
function W:Show(mode, from)
    if ns:InCombat() then
        self.pending = { mode = mode, from = from }
        return false
    end
    local text = self:BuildText(mode, from)
    if not text then return false end
    if not self.frame then
        local ok, frame = pcall(Build)
        if not ok then
            ns:LogError("whatsnew", frame)
            return false
        end
        self.frame = frame
    end
    local f = self.frame
    f.body:SetText(text)
    if f.body.GetStringHeight then f.child:SetHeight(math.max(10, f.body:GetStringHeight() + 4)) end
    f.check:SetChecked(ns.root.hideWhatsNew and true or false)
    f:Show()
    self.shown = (self.shown or 0) + 1
    return true
end

-- After an update or install (called by ns:Greet). `from` is the last version seen.
function W:Offer(first, from)
    if ns.root.hideWhatsNew then return end
    self:Show(first and "welcome" or "update", from or false)
end

-- /mr whatsnew
function W:Command()
    if ns:InCombat() then
        self.pending = { mode = "update", from = false, manual = true }
        ns:Print(L.WHATSNEW_AFTER_COMBAT)
        return
    end
    self:Show("update", false)
end

function W:OnCombatEnded()
    local p = self.pending
    if not p then return end
    self.pending = nil
    if ns.root.hideWhatsNew and not p.manual then return end
    self:Show(p.mode, p.from)
end

end
FT.embedded.ManaRise:Add("ManaRise", Component, "WhatsNew.lua")
