-- Original ManaRise adaptation; see NOTICE.txt.
local _, FT = ...
local function Component(...)
-- ManaRise - CdmTimer.lua
-- Timer text on Cooldown Manager icons (Essential and Utility viewers).
--   show   - Blizzard's countdown numbers, untouched.
--   hide   - Blizzard's numbers are switched off (SetHideCountdownNumbers on
--            the icon's own cooldown frame, the same call the viewer makes).
--   last10 - Blizzard's numbers are off and ManaRise's own text counts
--            10, 9 ... 1 with a pulse on every number.
--
-- Facts from the 1.60.1 interface source: the viewer sets the cooldown
-- frame's countdown font (item.cooldownFont) and hides/shows the numbers with
-- item:SetTimerShown, which it calls again when it lays icons out. So we
-- re-apply after the viewer's RefreshLayout / RefreshData / SetTimerShown.
-- C_Spell.GetSpellCooldown is SecretWhenCooldownsRestricted: while the game
-- hides cooldown times the start and duration cannot be read, and last10 then
-- shows no number (nothing is guessed).
--
-- The text is a FontString ManaRise creates on the icon out of combat. No
-- keys are written onto Blizzard frames. Updates come from SPELL_UPDATE_COOLDOWN
-- and from one timer per cooldown that wakes at 10 seconds; only while an icon
-- is inside its last 10 seconds does the shared ticker run (one text change
-- per second, no per-frame work on the icons).

local _, ns = ...

local T = {}
ns.CdmTimer = T

local IsSecret = ns.IsSecret
local LIMIT = 10
local GCD_MAX = 2.5          -- cooldowns up to this long are the global cooldown
local state = setmetatable({}, { __mode = "k" })   -- [indicator] = { text, anim, origHide, ... }
T.state = state
local wakeToken = 0
local soonQueued = false

local function Mode()
    local db = ns.db
    if not db or not db.enabled or not ns:CatEnabled("cooldown") then return "show" end
    return db.cdmTimer or "show"
end
T.Mode = Mode

local function CooldownFrame(item)
    if type(item.GetCooldownFrame) ~= "function" then return nil end
    local ok, cf = pcall(item.GetCooldownFrame, item)
    if ok and type(cf) == "table" and type(cf.SetHideCountdownNumbers) == "function" then return cf end
end

-- Blizzard's own font for this icon (Essential icons use a larger one).
local function FontFor(item)
    local name = item.cooldownFont
    if type(name) == "string" and _G[name] then return name end
    if type(name) == "table" then return name end
    return "GameFontHighlightOutline"
end

-- Out of combat (called from Track): the text and its pulse.
function T:Setup(ind)
    if state[ind] or type(ind.button.CreateFontString) ~= "function" then return end
    local st = {}
    local fs = ind.button:CreateFontString(nil, "OVERLAY", FontFor(ind.button))
    fs:SetPoint("CENTER", ind.icon, "CENTER", 0, 0)
    fs:SetText("")
    fs:Hide()
    st.text = fs
    local ok, g = pcall(function()
        local group = fs:CreateAnimationGroup()
        local a = group:CreateAnimation("Alpha")
        a:SetFromAlpha(0.35)
        a:SetToAlpha(1)
        a:SetDuration(0.3)
        a:SetOrder(1)
        return group
    end)
    if ok then st.pulse = g end
    state[ind] = st
    self:ApplyOne(ind)
end

-- Blizzard's countdown numbers on or off for one icon.
function T:ApplyOne(ind)
    local st = state[ind]
    if not st then return end
    local cf = CooldownFrame(ind.button)
    if not cf then return end
    local mode = Mode()
    if mode == "show" then
        if st.touched then
            cf:SetHideCountdownNumbers(st.origHide == true)
            st.touched = nil
        end
        self:Clear(ind)
        return
    end
    if not st.touched then
        local ok, hidden = pcall(cf.GetHideCountdownNumbers, cf)
        st.origHide = ok and hidden == true or false
        st.touched = true
    end
    cf:SetHideCountdownNumbers(true)
    if mode == "last10" then self:Update() else self:Clear(ind) end
end

function T:ApplyAll()
    if not ns.ActionBars then return end
    ns.ActionBars:EachCdm(function(ind) T:ApplyOne(ind) end)
end

-- After a viewer refresh: re-apply on the next frame, once.
function T:Soon()
    if soonQueued or Mode() == "show" then return end
    soonQueued = true
    ns.api.TimerAfter(0, function()
        soonQueued = false
        T:ApplyAll()
    end)
end

function T:Clear(ind)
    local st = state[ind]
    if not st then return end
    st.endTime, st.shownNumber = nil, nil
    if st.text:IsShown() then st.text:SetText(""); st.text:Hide() end
end

-- End time of the icon's cooldown: a number, false (no cooldown) or nil (cannot be read).
local function EndTime(ind)
    local id = ind.spellID
    if not id or not ns.api.GetSpellCooldown then return false end
    local ok, info = pcall(ns.api.GetSpellCooldown, id)
    if not ok or type(info) ~= "table" then return false end
    if info.isActive == false then return false end
    local start, dur = info.startTime, info.duration
    if IsSecret(start) or IsSecret(dur) then return nil end
    if type(start) ~= "number" or type(dur) ~= "number" or dur <= GCD_MAX or start <= 0 then return false end
    return start + dur
end

local function Show(ind, st, n)
    if st.shownNumber == n then return end
    st.shownNumber = n
    st.text:SetText(tostring(n))
    st.text:Show()
    if st.pulse then st.pulse:Stop(); st.pulse:Play() end
end

local function Tick()
    local now = GetTime()
    local running = false
    ns.ActionBars:EachCdm(function(ind)
        local st = state[ind]
        if st and st.endTime then
            local rem = st.endTime - now
            if rem <= 0 then
                T:Clear(ind)
            elseif rem > LIMIT then
                -- outside the window: nothing shown (Update schedules the wake-up)
                if st.shownNumber then st.shownNumber = nil; st.text:SetText(""); st.text:Hide() end
            else
                Show(ind, st, math.ceil(rem))
                running = true
            end
        end
    end)
    return running
end

-- One line for /mr scan: why the text does or does not show.
function T:Info(ind)
    local st = state[ind]
    local parts = { "timer:" .. Mode() }
    parts[#parts + 1] = st and "text ok" or "NO text frame"
    parts[#parts + 1] = CooldownFrame(ind.button) and "cooldown frame ok" or "NO cooldown frame"
    if not ns.api.GetSpellCooldown then
        parts[#parts + 1] = "NO GetSpellCooldown"
    elseif not ind.spellID then
        parts[#parts + 1] = "no spell"
    else
        local ok, info = pcall(ns.api.GetSpellCooldown, ind.spellID)
        if not ok or type(info) ~= "table" then
            parts[#parts + 1] = "cooldown read failed"
        else
            local s, d = info.startTime, info.duration
            if IsSecret(s) or IsSecret(d) then
                parts[#parts + 1] = "cooldown SECRET"
            else
                parts[#parts + 1] = string.format("cooldown start=%s dur=%s active=%s", tostring(s), tostring(d), tostring(info.isActive))
            end
        end
    end
    if st and st.text then parts[#parts + 1] = st.text:IsShown() and "text shown" or "text hidden" end
    return "[" .. table.concat(parts, ", ") .. "]"
end

-- Reads every icon's cooldown (events only) and starts what is needed.
function T:Update()
    if Mode() ~= "last10" or not ns.ActionBars then return end
    local now = GetTime()
    local soonest, ticking
    ns.ActionBars:EachCdm(function(ind)
        local st = state[ind]
        if not st then return end
        local e = EndTime(ind)
        if not e or e <= now then
            T:Clear(ind)
            return
        end
        st.endTime = e
        local rem = e - now
        if rem > LIMIT then
            if st.shownNumber then st.shownNumber = nil; st.text:SetText(""); st.text:Hide() end
            if not soonest or rem - LIMIT < soonest then soonest = rem - LIMIT end
        else
            Show(ind, st, math.ceil(rem))
            ticking = true
        end
    end)
    if ticking then ns.Animation:AddTicker("cdmtimer", Tick) end
    if soonest then
        wakeToken = wakeToken + 1
        local token = wakeToken
        T.lastWake = soonest
        ns.api.TimerAfter(soonest, function()
            if token == wakeToken then T:Update() end
        end)
    end
end

end
FT.embedded.ManaRise:Add("ManaRise", Component, "CdmTimer.lua")
