-- Local adaptation; see ../NOTICE.txt.
local _, FT = ...
local function Component(...)
--------------------------------------------------------------------------------
-- Module Declaration
--

local mod, CL = BigWigs:NewBoss("Well of Sorrow", 3052)
if not mod then return end
mod:RegisterEnableMob(259866) -- Well of Sorrow
mod:SetEncounterID(3483)
mod:SetAllowWin(true)

--------------------------------------------------------------------------------
-- Locals
--

local castCollector = {}
local castHandled = {}
local activeCastStart = nil
local activeCastUnits = {}
local activeCastHandled = nil
local activeCastBarMsg = nil
local powerCheckTimer = nil
local pullTime = 0
local powerOverwhelmingCount = 1
local mercilessFloodCount = 1
local summonTearsCount = 1
local prevPowerOverwhelming = 0
local prevMercilessFlood = 0
local prevSummonTears = 0

--------------------------------------------------------------------------------
-- Localization
--

local L = mod:SetDefaultLocale({
	bossName = "Well of Sorrow",
})
mod.displayName = L.bossName

--------------------------------------------------------------------------------
-- Renames
--

mod:SetRenames({
	[1311134] = {1311134}, -- Power Overwhelming
	[1293569] = {CL.raid_damage}, -- Merciless Flood (Raid Damage)
	[1293400] = {CL.adds}, -- Summon Tears (Adds)
})

--------------------------------------------------------------------------------
-- Options
--

mod:SetAuraData({
	{1293537, soundOnApplied = "info", soundOnAppliedDose = "none"}, -- Power Overwhelming
})

function mod:GetOptions()
	return {
		"berserk",
		{1311134, "CASTBAR"}, -- Power Overwhelming
		{1293569, "CASTBAR"}, -- Merciless Flood
		1293400, -- Summon Tears
	}
end

--------------------------------------------------------------------------------
-- Initialization
--

function mod:OnEncounterStart()
	castCollector = {}
	castHandled = {}
	activeCastStart = nil
	activeCastUnits = {}
	activeCastHandled = nil
	activeCastBarMsg = nil
	powerCheckTimer = nil
	powerOverwhelmingCount = 1
	mercilessFloodCount = 1
	summonTearsCount = 1
	prevPowerOverwhelming = 0
	prevMercilessFlood = 0
	prevSummonTears = 0

	pullTime = GetTime()

	self:Berserk(240)
	self:CDBar(1311134, 10.0, CL.count:format(self:GetRename(1311134), powerOverwhelmingCount)) -- Power Overwhelming
	self:CDBar(1293569, 20.3, CL.count:format(self:GetRename(1293569), mercilessFloodCount)) -- Merciless Flood
	self:CDBar(1293400, 30.0, CL.count:format(self:GetRename(1293400), summonTearsCount)) -- Summon Tears

	self:RegisterEvent("UNIT_SPELLCAST_START")
	self:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
	self:RegisterEvent("UNIT_SPELLCAST_STOP")
	self:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")
	self:RegisterEvent("CHAT_MSG_MONSTER_YELL")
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
		if powerCheckTimer then
			mod:CancelTimer(powerCheckTimer)
			powerCheckTimer = nil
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
		if activeCastStart and now - activeCastStart < 3.5 then
			castCollector[castBarID] = activeCastStart
			castHandled[castBarID] = activeCastHandled
			activeCastUnits[castBarID] = unit
		end
		return
	end

	if activeCastStart and now - activeCastStart < 0.8 then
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

	if prevPowerOverwhelming > 0 and now - prevPowerOverwhelming < 28.0 then
		castHandled[castBarID] = 1293569
		activeCastHandled = 1293569
		self:MercilessFlood(0)
	else
		powerCheckTimer = self:ScheduleTimer(function() self:CheckPowerOverwhelming() end, 2.3)
	end
end

function mod:CHAT_MSG_MONSTER_YELL()
	local now = GetTime()
	local inPowerWindow = (prevPowerOverwhelming == 0 and now - pullTime >= 9.5 and now - pullTime <= 12.5) or (prevPowerOverwhelming > 0 and now - prevPowerOverwhelming >= 29.5)
	if not inPowerWindow then return end

	if activeCastStart then
		if activeCastHandled then return end
		local castElapsed = now - activeCastStart
		if castElapsed >= 0 and castElapsed < 0.5 then
			if powerCheckTimer then
				self:CancelTimer(powerCheckTimer)
				powerCheckTimer = nil
			end
			activeCastHandled = 1311134
			for cbID in pairs(activeCastUnits) do
				castHandled[cbID] = 1311134
			end
			self:PowerOverwhelming(castElapsed)
		end
	else
		self:PowerOverwhelming(0.2)
	end
end

function mod:CheckPowerOverwhelming()
	powerCheckTimer = nil
	if not activeCastStart or activeCastHandled then return end
	if not getActiveCastUnit() then
		if activeCastBarMsg then
			self:StopCastBar(activeCastBarMsg)
			activeCastBarMsg = nil
		end
		activeCastStart = nil
		activeCastHandled = nil
		activeCastUnits = {}
		return
	end
	activeCastHandled = 1311134
	for cbID in pairs(activeCastUnits) do
		castHandled[cbID] = 1311134
	end
	self:PowerOverwhelming(GetTime() - activeCastStart)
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
		local now = GetTime()
		local castDuration = now - castStart
		if castDuration >= 2.3 then
			if prevPowerOverwhelming == 0 or now - prevPowerOverwhelming > 20 then
				self:PowerOverwhelming(castDuration)
			end
		elseif castDuration >= 1.5 then
			if prevMercilessFlood == 0 or now - prevMercilessFlood > 18 then
				self:MercilessFlood(castDuration)
			end
		end
	end
end

function mod:UNIT_SPELLCAST_STOP(_, _, _, _, castBarID)
	clearCastEntry(castBarID)
end

function mod:UNIT_SPELLCAST_INTERRUPTED(_, _, _, _, _, castBarID)
	clearCastEntry(castBarID)
end

function mod:NAME_PLATE_UNIT_ADDED(_, unit)
	if self:UnitLevel(unit) == 62 and UnitCanAttack("player", unit) then
		local now = GetTime()
		if prevSummonTears == 0 or now - prevSummonTears > 30 then
			self:SummonTears()
		end
	end
end

function mod:PowerOverwhelming(offset)
	offset = offset or 0
	local now = GetTime()
	if prevPowerOverwhelming > 0 and now - prevPowerOverwhelming < 20 then return end
	prevPowerOverwhelming = now - offset

	local rename = self:GetRename(1311134)
	local msg = CL.count:format(rename, powerOverwhelmingCount)
	self:StopBar(msg)
	self:Message(1311134, "red", msg)
	local remaining = 3 - offset
	if remaining > 0.3 then
		self:CastBar(1311134, remaining, msg)
		activeCastBarMsg = msg
	end
	powerOverwhelmingCount = powerOverwhelmingCount + 1
	local nextText = CL.count:format(rename, powerOverwhelmingCount)
	self:CDBar(1311134, 30.2 - offset, nextText)
	self:PlaySound(1311134, "warning")
end

function mod:MercilessFlood(offset)
	offset = offset or 0
	local now = GetTime()
	if prevMercilessFlood > 0 and now - prevMercilessFlood < 18 then return end
	prevMercilessFlood = now - offset

	local rename = self:GetRename(1293569)
	local msg = CL.count:format(rename, mercilessFloodCount)
	self:StopBar(msg)
	self:Message(1293569, "orange", msg)
	local remaining = 2 - offset
	if remaining > 0.3 then
		self:CastBar(1293569, remaining, msg)
		activeCastBarMsg = msg
	end
	mercilessFloodCount = mercilessFloodCount + 1
	local nextText = CL.count:format(rename, mercilessFloodCount)
	self:CDBar(1293569, 23.0 - offset, nextText)
	self:PlaySound(1293569, "alert")
end

function mod:SummonTears()
	prevSummonTears = GetTime()

	local rename = self:GetRename(1293400)
	local msg = CL.count:format(rename, summonTearsCount)
	self:StopBar(msg)
	self:Message(1293400, "yellow", msg)
	summonTearsCount = summonTearsCount + 1
	local nextText = CL.count:format(rename, summonTearsCount)
	self:CDBar(1293400, 40.0, nextText)
	self:PlaySound(1293400, "long")
end

end
FT.embedded.BigWigs:Add("BigWigs_Forever", Component, "BigWigs_Forever/TheBarrowDeeps/WellOfSorrow.lua")
