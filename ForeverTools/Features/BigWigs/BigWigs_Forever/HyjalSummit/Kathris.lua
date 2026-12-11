-- Local adaptation; see ../NOTICE.txt.
local _, FT = ...
local function Component(...)
--------------------------------------------------------------------------------
-- Module Declaration
--

local mod, CL = BigWigs:NewBoss("Kathris the Haunted", 2981)
if not mod then return end
mod:RegisterEnableMob(250077) -- Kathris
mod:SetEncounterID(3346)
mod:SetAllowWin(true)

--------------------------------------------------------------------------------
-- Locals
--

local castCollector = {}
local castHandled = {}
local shroudingBoltCount = 1
local shriekCount = 1
local hauntCount = 1
local soulTetherCount = 1
local prevShroudingBolt = 0
local prevShriek = 0
local prevHaunt = 0
local prevSoulTether = 0
local activeCastStart = nil
local activeCastHandled = nil
local activeCastHasTarget = false
local inSoulTether = false
local soulTetherEndTimer = nil

--------------------------------------------------------------------------------
-- Localization
--

local L = mod:SetDefaultLocale({
	bossName = "Kathris the Haunted",
})
mod.displayName = L.bossName

--------------------------------------------------------------------------------
-- Renames
--

mod:SetRenames({
	[1269404] = {CL.tank_hit}, -- Shrouding Bolt (Tank Hit)
	[1269546] = {CL.kick}, -- Shriek (Kick)
	[1269872] = {1269872}, -- Haunt
	[1270498] = {1270498}, -- Soul Tether
})

--------------------------------------------------------------------------------
-- Options
--

mod:SetAuraData({
	{1269555, 1286298, 1286299, soundOnApplied = "warning"}, -- Soul Rip
	{1289433, soundOnApplied = "underyou"}, -- Shadow Vent
	{1289435, soundOnApplied = "alarm", dispel = "curse"}, -- Tortured Mind
	{1289434, soundOnApplied = "alarm", mechanic = "charmed", note = CL.postDebuffNote:format(mod:SpellName(1289435))}, -- Cause Insanity
	{1294620, soundOnApplied = "alarm", mechanic = "fleeing"}, -- Aura of Fear
	{1269404, soundOnApplied = "warning", soundOnAppliedDose = "warning", note = CL.tank_debuff}, -- Shrouding Bolt
	{1269546, soundOnApplied = "none", note = CL.debuffFailureInterruptNote:format(mod:SpellName(1269546))}, -- Shriek
	{1270427, soundOnApplied = "none", soundOnAppliedDose = "none"}, -- Malady
})

function mod:GetOptions()
	return {
		{1269404, "TANK_HEALER"}, -- Shrouding Bolt
		1269546, -- Shriek
		{1269872, "CASTBAR"}, -- Haunt
		{1270498, "CASTBAR"}, -- Soul Tether
	}
end

--------------------------------------------------------------------------------
-- Initialization
--

function mod:OnEncounterStart()
	castCollector = {}
	castHandled = {}
	shroudingBoltCount = 1
	shriekCount = 1
	hauntCount = 1
	soulTetherCount = 1
	prevShroudingBolt = 0
	prevShriek = 0
	prevHaunt = 0
	prevSoulTether = 0
	activeCastStart = nil
	activeCastHandled = nil
	activeCastHasTarget = false
	inSoulTether = false
	soulTetherEndTimer = nil

	local shroudingBoltText = CL.count:format(self:GetRename(1269404), shroudingBoltCount)
	local shriekText = CL.count:format(self:GetRename(1269546), shriekCount)
	local hauntText = CL.count:format(self:GetRename(1269872), hauntCount)

	self:CDBar(1269404, {4.5, nil, 10}, shroudingBoltText) -- Shrouding Bolt
	self:CDBar(1269546, {5.7, nil, 10}, shriekText) -- Shriek
	self:CDBar(1269872, {20.2, nil, 10}, hauntText) -- Haunt

	self:RegisterEvent("UNIT_SPELLCAST_START")
	self:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
	self:RegisterEvent("UNIT_SPELLCAST_STOP")
	self:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")
	self:RegisterEvent("UNIT_SPELLCAST_CHANNEL_START")
	self:RegisterEvent("UNIT_SPELLCAST_CHANNEL_STOP")
	self:RegisterEvent("CHAT_MSG_MONSTER_YELL")
end

--------------------------------------------------------------------------------
-- Event Handlers
--

local function clearCastEntry(castBarID)
	if not castBarID then return end
	local castStart = castCollector[castBarID]
	castCollector[castBarID] = nil
	castHandled[castBarID] = nil
	if castStart and activeCastStart == castStart then
		activeCastStart = nil
		activeCastHandled = nil
		activeCastHasTarget = false
	end
end

function mod:CHAT_MSG_MONSTER_YELL()
	if inSoulTether or not activeCastStart or activeCastHandled or activeCastHasTarget then return end

	local now = GetTime()
	local castElapsed = now - activeCastStart
	if castElapsed >= 0 and castElapsed < 0.5 and now - prevSoulTether > 34 then
		activeCastHandled = 1270498
		self:SoulTether(castElapsed)
	end
end

function mod:UNIT_SPELLCAST_CHANNEL_START(_, unit, _, _, castBarID)
	if not castBarID or castCollector[castBarID] or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end

	local now = GetTime()
	castCollector[castBarID] = now

	if not activeCastStart then return end
	local castDuration = now - activeCastStart
	local handled = activeCastHandled

	if castDuration >= 2.5 and castDuration < 3.6 then -- Soul Tether (3.0s cast -> 30s channel)
		activeCastStart = nil
		activeCastHandled = nil
		activeCastHasTarget = false
		if not inSoulTether and handled ~= 1270498 and now - prevSoulTether > 34 then
			self:SoulTether(castDuration)
		end
	elseif castDuration >= 1.2 and castDuration < 2.0 then -- Haunt (1.5s cast -> 5s channel)
		if not inSoulTether and not handled and (activeCastHasTarget or now - prevSoulTether <= 35) and now - prevHaunt > 15 then
			activeCastStart = nil
			activeCastHandled = nil
			activeCastHasTarget = false
			self:Haunt(castDuration)
		end
	end
end

function mod:UNIT_SPELLCAST_CHANNEL_STOP(_, unit, _, _, _, castBarID)
	if not castBarID or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end
	castCollector[castBarID] = nil
	castHandled[castBarID] = nil

	local now = GetTime()
	if inSoulTether and now - prevSoulTether >= 30 then
		self:SoulTetherOver()
	end
end

function mod:UNIT_SPELLCAST_START(_, unit, castGUID, _, castBarID)
	if not castBarID or castCollector[castBarID] or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end

	local now = GetTime()
	if not castGUID then
		if activeCastStart and now - activeCastStart < 3.5 then
			castCollector[castBarID] = activeCastStart
			castHandled[castBarID] = activeCastHandled
		end
		return
	end

	if activeCastStart and now - activeCastStart < 1 then
		castCollector[castBarID] = activeCastStart
		castHandled[castBarID] = activeCastHandled
		return
	end

	activeCastStart = now
	activeCastHandled = nil
	activeCastHasTarget = UnitExists(unit .. "target") and true or false
	castCollector[castBarID] = now
end

function mod:UNIT_SPELLCAST_INTERRUPTED(_, unit, _, _, _, castBarID)
	if not castBarID or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end
	local castStart = castCollector[castBarID]
	if not castStart then return end
	local handled = castHandled[castBarID]
	clearCastEntry(castBarID)
	if handled then return end

	local now = GetTime()
	local castDuration = now - castStart
	if not inSoulTether and castDuration < 2.4 and now - prevShriek > 4 then
		self:Shriek(castDuration, true)
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED(_, unit, _, _, castBarID)
	if not castBarID or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end
	local castStart = castCollector[castBarID]
	if not castStart then return end
	local handled = castHandled[castBarID]
	clearCastEntry(castBarID)
	if handled or inSoulTether then return end

	local now = GetTime()
	local castDuration = now - castStart
	if castDuration >= 1.8 and castDuration < 2.4 then -- Shriek (2.0s)
		if now - prevShriek > 4 then
			self:Shriek(castDuration)
		end
	elseif castDuration >= 1.2 and castDuration < 1.8 then -- Shrouding Bolt (1.5s)
		if now - prevShroudingBolt > 12 then
			self:ShroudingBolt(castDuration)
		end
	end
end

function mod:UNIT_SPELLCAST_STOP(_, _, _, _, castBarID)
	clearCastEntry(castBarID)
end

function mod:ShroudingBolt(offset)
	offset = offset or 0
	prevShroudingBolt = GetTime() - offset

	local msg = CL.count:format(self:GetRename(1269404), shroudingBoltCount)
	self:StopBar(msg)
	self:Message(1269404, "purple", msg)
	shroudingBoltCount = shroudingBoltCount + 1
	self:PlaySound(1269404, "info")
end

function mod:Shriek(offset, interrupted)
	offset = offset or 0
	prevShriek = GetTime() - offset

	local msg = CL.count:format(self:GetRename(1269546), shriekCount)
	self:StopBar(msg)
	if interrupted then
		self:Message(1269546, "red", CL.interrupted:format(msg))
	else
		self:Message(1269546, "red", msg)
		self:PlaySound(1269546, "warning")
	end
	shriekCount = shriekCount + 1
end

function mod:Haunt(offset)
	offset = offset or 0
	prevHaunt = GetTime() - offset

	local msg = CL.count:format(self:GetRename(1269872), hauntCount)
	self:StopBar(msg)
	self:Message(1269872, "orange", msg)
	self:CastBar(1269872, 5, msg)
	hauntCount = hauntCount + 1
	local nextHauntText = CL.count:format(self:GetRename(1269872), hauntCount)
	self:CDBar(1269872, {26.6 - offset, nil, 12}, nextHauntText)
	self:PlaySound(1269872, "alert")
end

function mod:SoulTether(offset)
	offset = offset or 0
	prevSoulTether = GetTime() - offset
	inSoulTether = true
	if soulTetherEndTimer then
		self:CancelTimer(soulTetherEndTimer)
		soulTetherEndTimer = nil
	end

	local shroudingBoltText = CL.count:format(self:GetRename(1269404), shroudingBoltCount)
	local shriekText = CL.count:format(self:GetRename(1269546), shriekCount)
	local hauntText = CL.count:format(self:GetRename(1269872), hauntCount)
	self:StopBar(shroudingBoltText)
	self:StopBar(shriekText)
	self:StopBar(hauntText)

	local soulTetherName = self:GetRename(1270498)
	local msg = CL.count:format(soulTetherName, soulTetherCount)
	self:StopBar(msg)
	self:Message(1270498, "cyan", msg)
	if offset < 2.5 then
		self:CastBar(1270498, 3 - offset, msg)
	end
	soulTetherCount = soulTetherCount + 1

	local overText = CL.over:format(soulTetherName)
	self:Bar(1270498, 33 - offset, overText)
	soulTetherEndTimer = self:ScheduleTimer(function() self:SoulTetherOver() end, 33 - offset)
	self:PlaySound(1270498, "long")
end

function mod:SoulTetherOver()
	if not inSoulTether then return end
	inSoulTether = false
	activeCastStart = nil
	activeCastHandled = nil
	activeCastHasTarget = false
	if soulTetherEndTimer then
		self:CancelTimer(soulTetherEndTimer)
		soulTetherEndTimer = nil
	end

	local soulTetherName = self:GetRename(1270498)
	local overText = CL.over:format(soulTetherName)
	self:StopBar(overText)
	self:Message(1270498, "cyan", overText)
	self:PlaySound(1270498, "info")
end

end
FT.embedded.BigWigs:Add("BigWigs_Forever", Component, "BigWigs_Forever/HyjalSummit/Kathris.lua")
