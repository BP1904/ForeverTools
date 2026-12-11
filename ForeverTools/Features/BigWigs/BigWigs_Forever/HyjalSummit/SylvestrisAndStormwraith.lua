-- Local adaptation; see ../NOTICE.txt.
local _, FT = ...
local function Component(...)
--------------------------------------------------------------------------------
-- Module Declaration
--

local mod, CL = BigWigs:NewBoss("Sylvestris and Stormwraith", 2981)
if not mod then return end
mod:RegisterEnableMob(257638, 250071) -- Sylvestris Dusksong, Stormwraith
mod:SetEncounterID(3340)
mod:SetAllowWin(true)

--------------------------------------------------------------------------------
-- Locals
--

local castCollector = {}
local castHandled = {}
local chargedShotCheckTimer = nil
local activeCastStart = nil
local activeCastUnits = {}
local activeCastHandled = nil
local activeCastBarMsg = nil
local chargedShotCount = 1
local ricochetCount = 1
local prevChargedShot = 0
local prevRicochet = 0
local prevChargedShotBeforeCast = nil
local activeChargedShotNextBarMsg = nil

--------------------------------------------------------------------------------
-- Localization
--

local L = mod:SetDefaultLocale({
	bossName = "Sylvestris and Stormwraith",
})
mod.displayName = L.bossName

--------------------------------------------------------------------------------
-- Renames
--

mod:SetRenames({
	[1272771] = {CL.tank_hit}, -- Charged Shot (Tank Hit)
	[1272758] = {1272758}, -- Ricochet
})

--------------------------------------------------------------------------------
-- Options
--

mod:SetAuraData({
	{1272606, soundOnApplied = "underyou", note = CL.debuffUnderYouNote}, -- Rain of Arrows
	{1272962, soundOnApplied = "alert"}, -- Storm Leap
	{1272973, soundOnApplied = "alert", dispel = "curse"}, -- Ruination
	{1272982, soundOnApplied = "warning", soundOnAppliedDose = "warning", note = CL.tank_debuff}, -- Rupture
})

function mod:GetOptions()
	return {
		{1272771, "TANK_HEALER", "CASTBAR"}, -- Charged Shot
		{1272758, "CASTBAR"}, -- Ricochet
	}
end

--------------------------------------------------------------------------------
-- Initialization
--

function mod:OnEncounterStart()
	castCollector = {}
	castHandled = {}
	chargedShotCheckTimer = nil
	activeCastStart = nil
	activeCastUnits = {}
	activeCastHandled = nil
	activeCastBarMsg = nil
	chargedShotCount = 1
	ricochetCount = 1
	prevChargedShot = 0
	prevRicochet = 0
	prevChargedShotBeforeCast = nil
	activeChargedShotNextBarMsg = nil

	local ricochetText = CL.count:format(self:GetRename(1272758), ricochetCount)
	self:CDBar(1272758, {8.2, nil, 10}, ricochetText) -- Ricochet
	local chargedShotText = CL.count:format(self:GetRename(1272771), chargedShotCount)
	self:CDBar(1272771, {10.8, nil, 10}, chargedShotText) -- Charged Shot

	self:RegisterEvent("UNIT_SPELLCAST_START")
	self:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
	self:RegisterEvent("UNIT_SPELLCAST_STOP")
	self:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")
end

--------------------------------------------------------------------------------
-- Event Handlers
--

local function clearCastEntry(castBarID)
	if not castBarID then return end
	local castStart = castCollector[castBarID]
	castCollector[castBarID] = nil
	castHandled[castBarID] = nil
	if activeCastUnits[castBarID] or (castStart and activeCastStart == castStart) then
		if chargedShotCheckTimer then
			mod:CancelTimer(chargedShotCheckTimer)
			chargedShotCheckTimer = nil
		end
		for cbID in pairs(activeCastUnits) do
			castCollector[cbID] = nil
			castHandled[cbID] = nil
		end
		if activeCastHandled == 1272771 and prevChargedShotBeforeCast then
			if activeChargedShotNextBarMsg then
				mod:StopBar(activeChargedShotNextBarMsg)
				activeChargedShotNextBarMsg = nil
			end
			prevChargedShot = prevChargedShotBeforeCast
			prevChargedShotBeforeCast = nil
			chargedShotCount = chargedShotCount - 1
		end
		activeCastStart = nil
		activeCastUnits = {}
		activeCastHandled = nil
		if activeCastBarMsg then
			mod:StopCastBar(activeCastBarMsg)
			activeCastBarMsg = nil
		end
	end
end

function mod:UNIT_SPELLCAST_START(_, unit, castGUID, _, castBarID)
	if not castBarID or castCollector[castBarID] or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end

	local now = GetTime()

	if not castGUID then
		if activeCastStart and now - activeCastStart < 4.5 then
			castCollector[castBarID] = activeCastStart
			castHandled[castBarID] = activeCastHandled
			activeCastUnits[castBarID] = unit
		end
		return
	end

	if activeCastStart then
		if now - activeCastStart < 1 then
			castCollector[castBarID] = activeCastStart
			castHandled[castBarID] = activeCastHandled
			activeCastUnits[castBarID] = unit
			return
		elseif activeCastHandled and ((prevChargedShot > 0 and now - prevChargedShot < 3.9) or (prevRicochet > 0 and now - prevRicochet < 1.9)) then
			return
		end
	end

	local staleCastBarID = next(activeCastUnits)
	if staleCastBarID then
		activeCastBarMsg = nil
		prevChargedShotBeforeCast = nil
		activeChargedShotNextBarMsg = nil
		clearCastEntry(staleCastBarID)
	end

	castCollector[castBarID] = now
	activeCastStart = now
	activeCastUnits = { [castBarID] = unit }
	activeCastHandled = nil
	activeCastBarMsg = nil

	if prevChargedShot > 0 and now - prevChargedShot < 13.5 then
		castHandled[castBarID] = 1272758
		activeCastHandled = 1272758
		self:Ricochet(0)
	else
		chargedShotCheckTimer = self:ScheduleTimer(function() self:CheckChargedShot() end, 2.2)
	end
end

function mod:CheckChargedShot()
	chargedShotCheckTimer = nil
	if not activeCastStart or activeCastHandled then return end
	local activeUnit = nil
	for cbID, unit in pairs(activeCastUnits) do
		local _, _, _, _, _, _, _, _, _, currentCastBarID = UnitCastingInfo(unit)
		if currentCastBarID == cbID then
			activeUnit = unit
			break
		else
			activeCastUnits[cbID] = nil
			castCollector[cbID] = nil
			castHandled[cbID] = nil
		end
	end
	if not activeUnit then
		activeCastStart = nil
		activeCastHandled = nil
		activeCastUnits = {}
		return
	end
	activeCastHandled = 1272771
	for cbID in pairs(activeCastUnits) do
		castHandled[cbID] = 1272771
	end
	local elapsed = GetTime() - activeCastStart
	self:ChargedShot(elapsed)
end

function mod:UNIT_SPELLCAST_SUCCEEDED(_, unit, _, _, castBarID)
	if not castBarID or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end
	local castStart = castCollector[castBarID]
	local wasHandled = castHandled[castBarID]
	if activeCastUnits[castBarID] or (castStart and activeCastStart == castStart) then
		activeCastBarMsg = nil
		prevChargedShotBeforeCast = nil
		activeChargedShotNextBarMsg = nil
	end
	clearCastEntry(castBarID)

	if castStart and not wasHandled then
		local castDuration = GetTime() - castStart
		if castDuration >= 3.2 then
			self:ChargedShot(castDuration)
		elseif castDuration >= 1.5 and castDuration < 2.8 then
			self:Ricochet(castDuration)
		end
	end
end

function mod:UNIT_SPELLCAST_STOP(_, _, _, _, castBarID)
	clearCastEntry(castBarID)
end

function mod:UNIT_SPELLCAST_INTERRUPTED(_, _, _, _, _, castBarID)
	clearCastEntry(castBarID)
end

function mod:ChargedShot(elapsed)
	elapsed = elapsed or 0
	local now = GetTime()
	if prevChargedShot > 0 and now - prevChargedShot < 12 then return end
	local savedPrev = prevChargedShot
	prevChargedShot = now - elapsed

	local msg = CL.count:format(self:GetRename(1272771), chargedShotCount)
	self:StopBar(msg)
	self:Message(1272771, "purple", msg)
	chargedShotCount = chargedShotCount + 1
	local nextText = CL.count:format(self:GetRename(1272771), chargedShotCount)
	self:CDBar(1272771, {14.1 - elapsed, nil, 10}, nextText)
	local remaining = 4 - elapsed
	if remaining > 0.3 then
		prevChargedShotBeforeCast = savedPrev
		activeCastBarMsg = msg
		activeChargedShotNextBarMsg = nextText
		self:CastBar(1272771, remaining, msg)
	end
	self:PlaySound(1272771, "warning")
end

function mod:Ricochet(elapsed)
	elapsed = elapsed or 0
	local now = GetTime()
	if prevRicochet > 0 and now - prevRicochet < 6 then return end
	prevRicochet = now - elapsed

	local msg = CL.count:format(self:GetRename(1272758), ricochetCount)
	self:StopBar(msg)
	self:Message(1272758, "red", msg)
	local remaining = 2 - elapsed
	if remaining > 0.3 then
		self:CastBar(1272758, remaining, msg)
		activeCastBarMsg = msg
	end
	ricochetCount = ricochetCount + 1
	local nextText = CL.count:format(self:GetRename(1272758), ricochetCount)
	self:CDBar(1272758, {8.1 - elapsed, nil, 10}, nextText)
	self:PlaySound(1272758, "alert")
end

end
FT.embedded.BigWigs:Add("BigWigs_Forever", Component, "BigWigs_Forever/HyjalSummit/SylvestrisAndStormwraith.lua")
