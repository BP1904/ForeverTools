-- Local adaptation; see ../NOTICE.txt.
local _, FT = ...
local function Component(...)
--------------------------------------------------------------------------------
-- Module Declaration
--

local mod, CL = BigWigs:NewBoss("Nythus the Dreambound", 2981)
if not mod then return end
mod:RegisterEnableMob(250078) -- Nythus the Dreambound
mod:SetEncounterID(3348)
mod:SetAllowWin(true)

--------------------------------------------------------------------------------
-- Locals
--

local castCollector = {}
local castHandled = {}
local breathCheckTimer = nil
local dreamCheckTimer = nil
local activeCastStart = nil
local activeCastUnits = {}
local activeCastHandled = nil
local activeCastBarMsg = nil
local pullTime = 0
local emeraldLightningCount = 1
local breathOfDecayCount = 1
local crushingBramblesCount = 1
local unstableDreamCount = 1
local prevLightning = 0
local prevBreath = 0
local prevUnstableDream = 0
local prevDreamlessWaking = 0
local prevCrushingBrambles = 0
local prevModelChange = 0
local inUnstableDream = false
local unstableDreamAppliedTime = 0
local dreamlessWakingTimer = nil

--------------------------------------------------------------------------------
-- Localization
--

local L = mod:SetDefaultLocale({
	bossName = "Nythus the Dreambound",
})
mod.displayName = L.bossName

--------------------------------------------------------------------------------
-- Renames
--

mod:SetRenames({
	[1296416] = {1296416}, -- Emerald Lightning
	[1315237] = {CL.breath}, -- Breath of Decay (Breath)
	[1271000] = {CL.adds}, -- Crushing Brambles (Adds)
	[1270643] = {1270643}, -- Unstable Dream
	[1270648] = {CL.weakened}, -- Dreamless Waking (Weakened)
})

--------------------------------------------------------------------------------
-- Options
--

mod:SetAuraData({
	{1315237, soundOnApplied = "warning", soundOnAppliedDose = "warning", note = CL.tank_debuff}, -- Breath of Decay
	{1271000, soundOnApplied = "alert"}, -- Crushing Brambles
	{1334278, soundOnApplied = "alarm", mechanic = "stunned"}, -- Crushing Embrace
	{1270810, soundOnApplied = "info"}, -- Unstable Dream
})

function mod:GetOptions()
	return {
		{1296416, "CASTBAR"}, -- Emerald Lightning
		{1315237, "TANK_HEALER", "CASTBAR"}, -- Breath of Decay
		1271000, -- Crushing Brambles
		{1270643, "CASTBAR"}, -- Unstable Dream
		1270648, -- Dreamless Waking
	}
end

--------------------------------------------------------------------------------
-- Initialization
--

function mod:OnEncounterStart()
	castCollector = {}
	castHandled = {}
	breathCheckTimer = nil
	dreamCheckTimer = nil
	activeCastStart = nil
	activeCastUnits = {}
	activeCastHandled = nil
	activeCastBarMsg = nil
	emeraldLightningCount = 1
	breathOfDecayCount = 1
	crushingBramblesCount = 1
	unstableDreamCount = 1
	prevLightning = 0
	prevBreath = 0
	prevUnstableDream = 0
	prevDreamlessWaking = 0
	prevCrushingBrambles = 0
	prevModelChange = 0
	inUnstableDream = false
	unstableDreamAppliedTime = 0
	dreamlessWakingTimer = nil

	pullTime = GetTime()

	local lightningRename = self:GetRename(1296416)
	local lightningText = CL.count:format(lightningRename, emeraldLightningCount)
	self:CDBar(1296416, 8.3, lightningText) -- Emerald Lightning

	local breathRename = self:GetRename(1315237)
	local breathText = CL.count:format(breathRename, breathOfDecayCount)
	self:CDBar(1315237, 12.5, breathText) -- Breath of Decay

	local bramblesRename = self:GetRename(1271000)
	local bramblesText = CL.count:format(bramblesRename, crushingBramblesCount)
	self:CDBar(1271000, {30.1, nil, 10}, bramblesText) -- Crushing Brambles

	local dreamRename = self:GetRename(1270643)
	self:CDBar(1270643, 47.1, dreamRename) -- Unstable Dream

	self:RegisterEvent("UNIT_SPELLCAST_START")
	self:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
	self:RegisterEvent("UNIT_SPELLCAST_STOP")
	self:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")
	self:RegisterEvent("UNIT_MODEL_CHANGED")
	self:RegisterEvent("NAME_PLATE_UNIT_ADDED")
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
		if breathCheckTimer then
			mod:CancelTimer(breathCheckTimer)
			breathCheckTimer = nil
		end
		if dreamCheckTimer then
			mod:CancelTimer(dreamCheckTimer)
			dreamCheckTimer = nil
		end
		for cbID in pairs(activeCastUnits) do
			castCollector[cbID] = nil
			castHandled[cbID] = nil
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

local function getActiveCastUnit()
	for cbID, unit in pairs(activeCastUnits) do
		local _, _, _, _, _, _, _, _, _, currentCastBarID = UnitCastingInfo(unit)
		if currentCastBarID == cbID then
			return unit
		else
			activeCastUnits[cbID] = nil
			castCollector[cbID] = nil
			castHandled[cbID] = nil
		end
	end
end

function mod:UNIT_SPELLCAST_START(_, unit, castGUID, _, castBarID)
	if not castBarID or castCollector[castBarID] or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end

	local now = GetTime()
	if not castGUID then
		if activeCastStart and now - activeCastStart < 5.5 then
			castCollector[castBarID] = activeCastStart
			castHandled[castBarID] = activeCastHandled
			activeCastUnits[castBarID] = unit
		end
		return
	end

	if (prevLightning > 0 and now - prevLightning < 1.9) or (prevBreath > 0 and now - prevBreath < 2.9) or (prevUnstableDream > 0 and now - prevUnstableDream < 4.9) then
		return
	end

	if activeCastStart and now - activeCastStart < 1 then
		castCollector[castBarID] = activeCastStart
		castHandled[castBarID] = activeCastHandled
		activeCastUnits[castBarID] = unit
		return
	end

	local staleCastBarID = next(activeCastUnits)
	if staleCastBarID then
		activeCastBarMsg = nil
		clearCastEntry(staleCastBarID)
	end

	castCollector[castBarID] = now
	activeCastStart = now
	activeCastUnits = { [castBarID] = unit }
	activeCastHandled = nil
	activeCastBarMsg = nil

	local outsideDreamWindow = now - pullTime < 42 or unstableDreamCount > 1
	if outsideDreamWindow and prevLightning > 0 and now - prevLightning < 11.5 and (prevBreath == 0 or now - prevBreath >= 12.0) then
		castHandled[castBarID] = true
		activeCastHandled = true
		self:BreathOfDecay(0)
	elseif outsideDreamWindow and prevBreath > 0 and now - prevBreath < 12.0 then
		castHandled[castBarID] = true
		activeCastHandled = true
		self:EmeraldLightning(0)
	else
		if outsideDreamWindow then
			breathCheckTimer = self:ScheduleTimer(function() self:CheckBreath() end, 2.25)
		end
		dreamCheckTimer = self:ScheduleTimer(function() self:CheckUnstableDream() end, 3.35)
	end
end

function mod:CheckBreath()
	breathCheckTimer = nil
	if not activeCastStart or activeCastHandled then return end
	if not getActiveCastUnit() then
		if dreamCheckTimer then
			self:CancelTimer(dreamCheckTimer)
			dreamCheckTimer = nil
		end
		if activeCastBarMsg then
			self:StopCastBar(activeCastBarMsg)
			activeCastBarMsg = nil
		end
		activeCastStart = nil
		activeCastHandled = nil
		activeCastUnits = {}
		return
	end
	local now = GetTime()
	if prevBreath == 0 or now - prevBreath >= 12.0 then
		activeCastHandled = true
		for cbID in pairs(activeCastUnits) do
			castHandled[cbID] = true
		end
		self:BreathOfDecay(now - activeCastStart)
	end
end

function mod:CheckUnstableDream()
	dreamCheckTimer = nil
	if not activeCastStart then return end
	if not getActiveCastUnit() then
		if breathCheckTimer then
			self:CancelTimer(breathCheckTimer)
			breathCheckTimer = nil
		end
		if activeCastBarMsg then
			self:StopCastBar(activeCastBarMsg)
			activeCastBarMsg = nil
		end
		activeCastStart = nil
		activeCastHandled = nil
		activeCastUnits = {}
		return
	end
	activeCastHandled = true
	for cbID in pairs(activeCastUnits) do
		castHandled[cbID] = true
	end
	local elapsed = GetTime() - activeCastStart
	self:UnstableDream(elapsed)
end

function mod:UNIT_SPELLCAST_SUCCEEDED(_, unit, _, _, castBarID)
	if not castBarID or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end
	local castStart = castCollector[castBarID]
	local wasHandled = castHandled[castBarID]
	if activeCastUnits[castBarID] or (castStart and activeCastStart == castStart) then
		activeCastBarMsg = nil
	end
	clearCastEntry(castBarID)

	if castStart and not wasHandled then
		local castDuration = GetTime() - castStart
		if castDuration >= 4.0 then
			self:UnstableDream(castDuration)
		elseif castDuration >= 2.5 then
			self:BreathOfDecay(castDuration)
		elseif castDuration >= 1.6 then
			self:EmeraldLightning(castDuration)
		end
	end
end

function mod:UNIT_SPELLCAST_STOP(_, _, _, _, castBarID)
	clearCastEntry(castBarID)
end

function mod:UNIT_SPELLCAST_INTERRUPTED(_, _, _, _, _, castBarID)
	clearCastEntry(castBarID)
end

function mod:UNIT_MODEL_CHANGED(_, unit)
	if self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end
	local now = GetTime()
	if now - prevModelChange < 0.5 then return end
	prevModelChange = now

	if not inUnstableDream then
		if prevDreamlessWaking > 0 and now - prevDreamlessWaking < 5 then return end
		inUnstableDream = true
		unstableDreamAppliedTime = now
		if prevUnstableDream == 0 or now - prevUnstableDream > 15 then
			self:UnstableDream(5.0)
		end
		local dreamlessRename = self:GetRename(1270648)
		self:Bar(1270648, 30.0, dreamlessRename)
		if dreamlessWakingTimer then
			self:CancelTimer(dreamlessWakingTimer)
		end
		dreamlessWakingTimer = self:ScheduleTimer(function() self:DreamlessWaking(1.0) end, 31.0)
	elseif now - unstableDreamAppliedTime >= 20 then
		inUnstableDream = false
		self:DreamlessWaking()
	end
end

function mod:NAME_PLATE_UNIT_ADDED(_, unit)
	if self:UnitLevel(unit) == 60 and UnitCanAttack("player", unit) then
		local now = GetTime()
		if now - prevCrushingBrambles > 45 then
			self:CrushingBrambles()
		end
	end
end

function mod:EmeraldLightning(elapsed)
	elapsed = elapsed or 0
	local now = GetTime()
	if prevLightning > 0 and now - prevLightning < 10 then return end
	prevLightning = now - elapsed

	local rename = self:GetRename(1296416)
	local msg = CL.count:format(rename, emeraldLightningCount)
	self:StopBar(msg)
	self:Message(1296416, "orange", msg)
	local remaining = 2 - elapsed
	if remaining > 0.3 then
		self:CastBar(1296416, remaining, msg)
		activeCastBarMsg = msg
	end
	emeraldLightningCount = emeraldLightningCount + 1
	local nextText = CL.count:format(rename, emeraldLightningCount)
	self:CDBar(1296416, 13.3 - elapsed, nextText)
	self:PlaySound(1296416, "info")
end

function mod:BreathOfDecay(elapsed)
	elapsed = elapsed or 0
	local now = GetTime()
	if prevBreath > 0 and now - prevBreath < 12 then return end
	prevBreath = now - elapsed

	local rename = self:GetRename(1315237)
	local msg = CL.count:format(rename, breathOfDecayCount)
	self:StopBar(msg)
	self:Message(1315237, "purple", msg)
	local remaining = 3 - elapsed
	if remaining > 0.3 then
		self:CastBar(1315237, remaining, msg)
		activeCastBarMsg = msg
	end
	breathOfDecayCount = breathOfDecayCount + 1
	local nextText = CL.count:format(rename, breathOfDecayCount)
	self:CDBar(1315237, 16.2 - elapsed, nextText)
	self:PlaySound(1315237, "warning")
end

function mod:CrushingBrambles()
	prevCrushingBrambles = GetTime()
	local rename = self:GetRename(1271000)
	local msg = CL.count:format(rename, crushingBramblesCount)
	self:StopBar(msg)
	self:Message(1271000, "yellow", msg)
	crushingBramblesCount = crushingBramblesCount + 1
	local nextText = CL.count:format(rename, crushingBramblesCount)
	self:CDBar(1271000, {50.1, nil, 10}, nextText)
	self:PlaySound(1271000, "alert")
end

function mod:UnstableDream(elapsed)
	elapsed = elapsed or 0
	local now = GetTime()
	if prevUnstableDream > 0 and now - prevUnstableDream < 30 then return end
	prevUnstableDream = now - elapsed

	local rename = self:GetRename(1270643)
	self:StopBar(rename)
	self:Message(1270643, "cyan", rename)
	local remaining = 5 - elapsed
	if remaining > 0.3 then
		self:CastBar(1270643, remaining, rename)
		activeCastBarMsg = rename
	end
	unstableDreamCount = unstableDreamCount + 1

	local dreamlessRename = self:GetRename(1270648)
	self:Bar(1270648, 35.0 - elapsed, dreamlessRename)
	if dreamlessWakingTimer then
		self:CancelTimer(dreamlessWakingTimer)
	end
	dreamlessWakingTimer = self:ScheduleTimer(function() self:DreamlessWaking(1.0) end, 36.0 - elapsed)
	self:PlaySound(1270643, "long")
end

function mod:DreamlessWaking(offset)
	offset = offset or 0
	if dreamlessWakingTimer then
		self:CancelTimer(dreamlessWakingTimer)
		dreamlessWakingTimer = nil
	end
	inUnstableDream = false
	prevLightning = 0
	prevBreath = 0
	local staleCastBarID = next(activeCastUnits)
	if staleCastBarID then
		clearCastEntry(staleCastBarID)
	elseif activeCastBarMsg then
		self:StopCastBar(activeCastBarMsg)
		activeCastBarMsg = nil
	end
	local now = GetTime()
	prevDreamlessWaking = now - offset

	local rename = self:GetRename(1270648)
	self:StopBar(rename)
	self:Message(1270648, "green", rename)
	self:Bar(1270648, 10.0 - offset, rename)

	local lightningRename = self:GetRename(1296416)
	local lightningText = CL.count:format(lightningRename, emeraldLightningCount)
	self:CDBar(1296416, 10.0 - offset, lightningText)

	local breathRename = self:GetRename(1315237)
	local breathText = CL.count:format(breathRename, breathOfDecayCount)
	self:CDBar(1315237, 10.0 - offset, breathText)

	self:PlaySound(1270648, "info")
end

end
FT.embedded.BigWigs:Add("BigWigs_Forever", Component, "BigWigs_Forever/HyjalSummit/NythusTheDreambound.lua")
