-- Local adaptation; see ../NOTICE.txt.
local _, FT = ...
local function Component(...)
--------------------------------------------------------------------------------
-- Module Declaration
--

local mod, CL = BigWigs:NewBoss("Time-Lost Battalion", 2981)
if not mod then return end
mod:RegisterEnableMob(250081, 250080, 261790) -- Vaelorian, Basaltus, Astraea
mod:SetEncounterID(3339)
mod:SetAllowWin(true)

--------------------------------------------------------------------------------
-- Locals
--

local castCollector = {}
local castHandled = {}
local boulderCheckTimer = nil
local longCastCheckTimer = nil
local avalancheCheckTimer = nil
local prismaticAegisCastBarIDs = {}
local activeCastStart = nil
local activeCastUnits = {}
local activeCastHandled = nil
local activeCastBarMsg = nil
local activeBoss = "vaelorian"
local addsCount = 1
local felKindlingCount = 1
local metamorphosisCount = 1
local boulderTossCount = 1
local avalancheWaveCount = 1
local prismaticAegisCount = 1
local prevFelKindling = 0
local prevMetamorphosis = 0
local prevBoulderToss = 0
local prevAvalancheWave = 0
local prevPrismaticAegis = 0

--------------------------------------------------------------------------------
-- Localization
--

local L = mod:SetDefaultLocale({
	bossName = "Time-Lost Battalion",
})
mod.displayName = L.bossName

--------------------------------------------------------------------------------
-- Renames
--

mod:SetRenames({
	["adds"] = {CL.adds, original = false, notes = {CL.adds}}, -- Adds
	[1290729] = {CL.dispels}, -- Fel Kindling (Dispels)
	[1291019] = {1291019}, -- Metamorphosis
	[1291080] = {1291080}, -- Boulder Toss
	[1291107] = {CL.knockback}, -- Avalanche Wave (Knockback)
	[1291148] = {CL.shield}, -- Prismatic Aegis (Shield)
})

--------------------------------------------------------------------------------
-- Options
--

mod:SetAuraData({
	{1290729, soundOnApplied = "alert", dispel = "magic"}, -- Fel Kindling
	{1290793, soundOnApplied = "warning", note = CL.tank_debuff}, -- Chaos Brand
	{1313148, soundOnApplied = "underyou", note = CL.debuffUnderYouNote}, -- Fel Fire
	{1313152, soundOnApplied = "alert", dispel = "curse"}, -- Curse of the Mountain
	{1313153, soundOnApplied = "alert", dispel = "curse", mechanic = "rooted", note = CL.postDebuffNote:format(mod:SpellName(1313152))}, -- Curse of the Mountain
	{1291147, soundOnApplied = "warning", soundOnAppliedDose = "warning", note = CL.tank_debuff}, -- Phasic Rend
	{1313330, soundOnApplied = "alert", soundOnAppliedDose = "alert", dispel = "magic"}, -- Arcane Bloom
	{1291383, soundOnApplied = "underyou", note = CL.debuffUnderYouNote}, -- Arcane Bloom
	{1294208, soundOnApplied = "info", dispel = "poison", mechanic = "snared", note = CL.debuffHitByCastNote:format(mod:SpellName(1294189))}, -- Slow Poison
})

function mod:GetOptions()
	return {
		"adds",
		1290729, -- Fel Kindling
		{1291019, "CASTBAR"}, -- Metamorphosis
		{1291080, "CASTBAR"}, -- Boulder Toss
		{1291107, "CASTBAR"}, -- Avalanche Wave
		1291148, -- Prismatic Aegis
	}
end

--------------------------------------------------------------------------------
-- Initialization
--

function mod:OnEncounterStart()
	castCollector = {}
	castHandled = {}
	boulderCheckTimer = nil
	longCastCheckTimer = nil
	avalancheCheckTimer = nil
	prismaticAegisCastBarIDs = {}
	activeCastStart = nil
	activeCastUnits = {}
	activeCastHandled = nil
	activeCastBarMsg = nil
	activeBoss = "vaelorian"
	addsCount = 1
	felKindlingCount = 1
	metamorphosisCount = 1
	boulderTossCount = 1
	avalancheWaveCount = 1
	prismaticAegisCount = 1
	prevFelKindling = 0
	prevMetamorphosis = 0
	prevBoulderToss = 0
	prevAvalancheWave = 0
	prevPrismaticAegis = 0

	self:Bar("adds", 20, CL.count:format(self:GetRename("adds", 1), addsCount), 1289449)
	self:CDBar(1290729, {10.6, nil, 15}, CL.count:format(self:GetRename(1290729), felKindlingCount)) -- Fel Kindling
	self:CDBar(1291019, {30.1, nil, 10}, CL.count:format(self:GetRename(1291019), metamorphosisCount)) -- Metamorphosis

	self:ScheduleTimer(function() self:AddsWave() end, 20)

	self:RegisterEvent("UNIT_SPELLCAST_START")
	self:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
	self:RegisterEvent("UNIT_SPELLCAST_STOP")
	self:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")
	self:RegisterEvent("UNIT_SPELLCAST_CHANNEL_START")
	self:RegisterEvent("UNIT_SPELLCAST_CHANNEL_STOP")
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
		if boulderCheckTimer then
			mod:CancelTimer(boulderCheckTimer)
			boulderCheckTimer = nil
		end
		if longCastCheckTimer then
			mod:CancelTimer(longCastCheckTimer)
			longCastCheckTimer = nil
		end
		if avalancheCheckTimer then
			mod:CancelTimer(avalancheCheckTimer)
			avalancheCheckTimer = nil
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

local function stopVaelorianBars()
	mod:StopBar(CL.count:format(mod:GetRename(1290729), felKindlingCount))
	mod:StopBar(CL.count:format(mod:GetRename(1291019), metamorphosisCount))
end

local function stopBasaltusBars()
	mod:StopBar(CL.count:format(mod:GetRename(1291080), boulderTossCount))
	mod:StopBar(CL.count:format(mod:GetRename(1291107), avalancheWaveCount))
end

local function stopAstraeaBars()
	prismaticAegisCastBarIDs = {}
	mod:StopBar(CL.count:format(mod:GetRename(1291148), prismaticAegisCount))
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
		elseif activeCastHandled and ((prevMetamorphosis > 0 and now - prevMetamorphosis < 2.9)
			or (prevAvalancheWave > 0 and now - prevAvalancheWave < 3.9)
			or (prevBoulderToss > 0 and now - prevBoulderToss < 1.9)
			or (prevFelKindling > 0 and now - prevFelKindling < 1.4)) then
			return
		end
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

	boulderCheckTimer = self:ScheduleTimer(function() self:CheckBoulderToss() end, 0.15)
	longCastCheckTimer = self:ScheduleTimer(function() self:CheckLongCast() end, 2.3)
end

function mod:CheckBoulderToss()
	boulderCheckTimer = nil
	if not activeCastStart or activeCastHandled then return end
	local activeUnit = getActiveCastUnit()
	if not activeUnit then
		if longCastCheckTimer then
			self:CancelTimer(longCastCheckTimer)
			longCastCheckTimer = nil
		end
		if avalancheCheckTimer then
			self:CancelTimer(avalancheCheckTimer)
			avalancheCheckTimer = nil
		end
		activeCastStart = nil
		activeCastHandled = nil
		activeCastUnits = {}
		return
	end
	if self:UnitLevel(activeUnit) == -1 and UnitCanAttack("player", activeUnit) and not UnitExists(activeUnit .. "target") then
		activeCastHandled = true
		for cbID in pairs(activeCastUnits) do
			castHandled[cbID] = true
		end
		if longCastCheckTimer then
			self:CancelTimer(longCastCheckTimer)
			longCastCheckTimer = nil
		end
		local elapsed = GetTime() - activeCastStart
		self:BoulderToss(elapsed)
	end
end

function mod:CheckLongCast()
	longCastCheckTimer = nil
	if not activeCastStart or activeCastHandled then return end
	if not getActiveCastUnit() then
		if boulderCheckTimer then
			self:CancelTimer(boulderCheckTimer)
			boulderCheckTimer = nil
		end
		if avalancheCheckTimer then
			self:CancelTimer(avalancheCheckTimer)
			avalancheCheckTimer = nil
		end
		activeCastStart = nil
		activeCastHandled = nil
		activeCastUnits = {}
		return
	end
	if activeBoss == "basaltus" then
		activeCastHandled = true
		for cbID in pairs(activeCastUnits) do
			castHandled[cbID] = true
		end
		local elapsed = GetTime() - activeCastStart
		self:AvalancheWave(elapsed)
	elseif activeBoss == "vaelorian" and prevMetamorphosis == 0 then
		activeCastHandled = true
		for cbID in pairs(activeCastUnits) do
			castHandled[cbID] = true
		end
		local elapsed = GetTime() - activeCastStart
		self:Metamorphosis(elapsed)
	else
		avalancheCheckTimer = self:ScheduleTimer(function() self:CheckAvalancheCast() end, 0.95)
	end
end

function mod:CheckAvalancheCast()
	avalancheCheckTimer = nil
	if not activeCastStart or activeCastHandled then return end
	if not getActiveCastUnit() then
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
	self:AvalancheWave(elapsed)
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
		if castDuration >= 3.5 then
			self:AvalancheWave(castDuration)
		elseif castDuration >= 2.5 then
			self:Metamorphosis(castDuration)
		elseif castDuration >= 1.75 then
			self:BoulderToss(castDuration)
		elseif castDuration >= 1.2 then
			self:FelKindling(castDuration)
		end
	end
end

function mod:UNIT_SPELLCAST_STOP(_, _, _, _, castBarID)
	clearCastEntry(castBarID)
end

function mod:UNIT_SPELLCAST_INTERRUPTED(_, _, _, _, _, castBarID)
	clearCastEntry(castBarID)
end

function mod:UNIT_SPELLCAST_CHANNEL_START(_, unit, _, _, castBarID)
	if not castBarID or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end
	local now = GetTime()
	if not (prevFelKindling > 0 and now - prevFelKindling < 15) then
		if prevPrismaticAegis == 0 or now - prevPrismaticAegis >= 20 then
			prismaticAegisCastBarIDs = {}
		end
		prismaticAegisCastBarIDs[castBarID] = true
	end
	self:PrismaticAegis()
end

function mod:UNIT_SPELLCAST_CHANNEL_STOP(_, _, _, _, _, castBarID)
	if not castBarID or not prismaticAegisCastBarIDs[castBarID] then return end
	local now = GetTime()
	if now - prevPrismaticAegis < 0.5 then return end
	prismaticAegisCastBarIDs = {}
	if activeBoss == "astraea" then
		local nextText = CL.count:format(self:GetRename(1291148), prismaticAegisCount)
		self:CDBar(1291148, {30.2, nil, 15}, nextText)
	end
end

function mod:AddsWave()
	local msg = CL.count:format(self:GetRename("adds", 1), addsCount)
	self:StopBar(msg)
	self:Message("adds", "yellow", msg, 1289449)
	addsCount = addsCount + 1
	local nextText = CL.count:format(self:GetRename("adds", 1), addsCount)
	self:Bar("adds", 60, nextText, 1289449)
	self:ScheduleTimer(function() self:AddsWave() end, 60)
	self:PlaySound("adds", "info")
end

function mod:FelKindling(elapsed)
	elapsed = elapsed or 0
	local now = GetTime()
	if prevFelKindling > 0 and now - prevFelKindling < 8 then return end
	prevFelKindling = now - elapsed
	activeBoss = "vaelorian"
	stopBasaltusBars()
	stopAstraeaBars()

	local msg = CL.count:format(self:GetRename(1290729), felKindlingCount)
	self:StopBar(msg)
	self:Message(1290729, "yellow", msg)
	felKindlingCount = felKindlingCount + 1
	local nextText = CL.count:format(self:GetRename(1290729), felKindlingCount)
	self:CDBar(1290729, {47.8 - elapsed, nil, 15}, nextText)
	self:PlaySound(1290729, "alert")
end

function mod:Metamorphosis(elapsed)
	elapsed = elapsed or 0
	local now = GetTime()
	if prevMetamorphosis > 0 and now - prevMetamorphosis < 15 then return end
	prevMetamorphosis = now - elapsed
	activeBoss = "vaelorian"
	stopBasaltusBars()
	stopAstraeaBars()

	local msg = CL.count:format(self:GetRename(1291019), metamorphosisCount)
	self:StopBar(msg)
	self:Message(1291019, "red", msg)
	local remaining = 3 - elapsed
	if remaining > 0.3 then
		self:CastBar(1291019, remaining, msg)
		activeCastBarMsg = msg
	end
	metamorphosisCount = metamorphosisCount + 1
	local nextText = CL.count:format(self:GetRename(1291019), metamorphosisCount)
	self:CDBar(1291019, {54.6 - elapsed, nil, 10}, nextText)
	self:PlaySound(1291019, "long")
end

function mod:BoulderToss(elapsed)
	elapsed = elapsed or 0
	local now = GetTime()
	if prevBoulderToss > 0 and now - prevBoulderToss < 8 then return end
	prevBoulderToss = now - elapsed
	activeBoss = "basaltus"
	stopVaelorianBars()
	stopAstraeaBars()

	local msg = CL.count:format(self:GetRename(1291080), boulderTossCount)
	self:StopBar(msg)
	self:Message(1291080, "orange", msg)
	local remaining = 2 - elapsed
	if remaining > 0.3 then
		self:CastBar(1291080, remaining, msg)
		activeCastBarMsg = msg
	end
	boulderTossCount = boulderTossCount + 1
	local nextText = CL.count:format(self:GetRename(1291080), boulderTossCount)
	self:CDBar(1291080, {15.4 - elapsed, nil, 15}, nextText)
	self:PlaySound(1291080, "alert")
end

function mod:AvalancheWave(elapsed)
	elapsed = elapsed or 0
	local now = GetTime()
	if prevAvalancheWave > 0 and now - prevAvalancheWave < 15 then return end
	prevAvalancheWave = now - elapsed
	activeBoss = "basaltus"
	stopVaelorianBars()
	stopAstraeaBars()

	local msg = CL.count:format(self:GetRename(1291107), avalancheWaveCount)
	self:StopBar(msg)
	self:Message(1291107, "red", msg)
	local remaining = 4 - elapsed
	if remaining > 0.3 then
		self:CastBar(1291107, remaining, msg)
		activeCastBarMsg = msg
	end
	avalancheWaveCount = avalancheWaveCount + 1
	local nextText = CL.count:format(self:GetRename(1291107), avalancheWaveCount)
	self:CDBar(1291107, {25.1 - elapsed, nil, 15}, nextText)
	self:PlaySound(1291107, "warning")
end

function mod:PrismaticAegis()
	local now = GetTime()
	if prevPrismaticAegis > 0 and now - prevPrismaticAegis < 20 then return end
	prevPrismaticAegis = now
	if not (prevFelKindling > 0 and now - prevFelKindling < 15) then
		activeBoss = "astraea"
		stopVaelorianBars()
		stopBasaltusBars()
	end

	local msg = CL.count:format(self:GetRename(1291148), prismaticAegisCount)
	self:StopBar(msg)
	self:Message(1291148, "cyan", msg)
	prismaticAegisCount = prismaticAegisCount + 1
	self:PlaySound(1291148, "info")
end

end
FT.embedded.BigWigs:Add("BigWigs_Forever", Component, "BigWigs_Forever/HyjalSummit/TimeLostBattalion.lua")
