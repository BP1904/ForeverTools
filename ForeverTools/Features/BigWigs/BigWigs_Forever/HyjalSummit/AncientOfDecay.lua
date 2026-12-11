-- Local adaptation; see ../NOTICE.txt.
local _, FT = ...
local function Component(...)
--------------------------------------------------------------------------------
-- Module Declaration
--

local mod, CL = BigWigs:NewBoss("Ancient of Decay", 2981)
if not mod then return end
mod:RegisterEnableMob(250076) -- Ancient of Decay
mod:SetEncounterID(3344)
mod:SetAllowWin(true)

--------------------------------------------------------------------------------
-- Locals
--

local putrefactionCount = 1
local prevPutrefaction = 0
local prevPutrefactionWasFallback = false
local putrefactionTimer = nil
local activePutrefactionCastBarMsg = nil

--------------------------------------------------------------------------------
-- Localization
--

local L = mod:SetDefaultLocale({
	bossName = "Ancient of Decay",
})
mod.displayName = L.bossName

--------------------------------------------------------------------------------
-- Renames
--

mod:SetRenames({
	[1258572] = {CL.breath}, -- Rotting Breath (Breath)
	[1258747] = {CL.disease}, -- Mycosis (Disease)
	[1258974] = {CL.explosions}, -- Putrefaction (Explosions)
})

--------------------------------------------------------------------------------
-- Options
--

mod:SetAuraData({
	{1258971, soundOnApplied = "alert", soundOnAppliedDose = "alert", dispel = "disease"}, -- Mycosis
	{1258753, soundOnApplied = "info", soundOnAppliedDose = "info", note = CL.postDebuffNote:format(mod:SpellName(1258971))}, -- Spore-Scarred
	{1258572, soundOnApplied = "warning", soundOnAppliedDose = "warning", note = CL.tank_debuff}, -- Rotting Breath
})

function mod:GetOptions()
	return {
		{1258572, "TANK_HEALER"}, -- Rotting Breath
		1258747, -- Mycosis
		{1258974, "CASTBAR"}, -- Putrefaction
	}
end

--------------------------------------------------------------------------------
-- Initialization
--

function mod:OnEncounterStart()
	putrefactionCount = 1
	prevPutrefaction = 0
	prevPutrefactionWasFallback = false
	putrefactionTimer = nil
	activePutrefactionCastBarMsg = nil

	local rottingBreathText = self:GetRename(1258572)
	local putrefactionText = CL.count:format(self:GetRename(1258974), putrefactionCount)

	self:Bar(1258572, 15.3, rottingBreathText) -- Rotting Breath
	self:CDBar(1258974, 23.5, putrefactionText) -- Putrefaction

	putrefactionTimer = self:ScheduleTimer(function() self:Putrefaction(5.0, true) end, 30.0)

	self:RegisterEvent("UNIT_SPELLCAST_CHANNEL_START")
	self:RegisterEvent("UNIT_SPELLCAST_CHANNEL_STOP")
end

--------------------------------------------------------------------------------
-- Event Handlers
--

function mod:UNIT_SPELLCAST_CHANNEL_START(_, unit)
	if self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end
	local now = GetTime()
	if prevPutrefaction > 0 and now - prevPutrefaction < 20 then return end
	self:Putrefaction(0, false)
end

function mod:UNIT_SPELLCAST_CHANNEL_STOP(_, unit)
	if not prevPutrefactionWasFallback or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end
	local now = GetTime()
	if prevPutrefaction > 0 and now - prevPutrefaction < 20 then
		self:Putrefaction(8.0, false)
	end
end

function mod:Putrefaction(offset, isFallback)
	offset = offset or 0
	local now = GetTime()
	if isFallback then
		if prevPutrefaction > 0 and now - prevPutrefaction < 20 then return end
	elseif not prevPutrefactionWasFallback and prevPutrefaction > 0 and now - prevPutrefaction < 20 then
		return
	end
	local isResyncAfterFallback = prevPutrefactionWasFallback and not isFallback and prevPutrefaction > 0 and now - prevPutrefaction < 20
	prevPutrefaction = now - offset
	prevPutrefactionWasFallback = isFallback and true or false

	if putrefactionTimer then
		self:CancelTimer(putrefactionTimer)
		putrefactionTimer = nil
	end

	local msg
	if isResyncAfterFallback then
		if activePutrefactionCastBarMsg then
			self:StopCastBar(activePutrefactionCastBarMsg)
			activePutrefactionCastBarMsg = nil
		end
		self:StopBar(CL.count:format(self:GetRename(1258974), putrefactionCount))
		msg = CL.count:format(self:GetRename(1258974), putrefactionCount - 1)
	else
		msg = CL.count:format(self:GetRename(1258974), putrefactionCount)
		self:StopBar(msg)
		self:Message(1258974, "red", msg)
		putrefactionCount = putrefactionCount + 1
		self:PlaySound(1258974, "warning")
	end
	local remainingCast = 8 - offset
	if remainingCast > 0.5 then
		self:CastBar(1258974, remainingCast, msg)
		activePutrefactionCastBarMsg = msg
	else
		activePutrefactionCastBarMsg = nil
	end
	local nextText = CL.count:format(self:GetRename(1258974), putrefactionCount)
	local cd = 48.5 - offset
	self:CDBar(1258974, cd, nextText)
	putrefactionTimer = self:ScheduleTimer(function() self:Putrefaction(5.0, true) end, cd + 7.5)

	-- Single anchored Mycosis bar (+0.3s after 8.0s channel)
	local mycosisDelay = 8.3 - offset
	if mycosisDelay > 0 then
		local mycosisText = self:GetRename(1258747)
		self:StopBar(mycosisText)
		self:Bar(1258747, mycosisDelay, mycosisText)
	end
end

end
FT.embedded.BigWigs:Add("BigWigs_Forever", Component, "BigWigs_Forever/HyjalSummit/AncientOfDecay.lua")
