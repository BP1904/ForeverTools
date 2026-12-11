-- Local adaptation; see ../NOTICE.txt.
local _, FT = ...
local function Component(...)
--------------------------------------------------------------------------------
-- Module Declaration
--

local mod, CL = BigWigs:NewBoss("Chillhowl", 3052)
if not mod then return end
mod:RegisterEnableMob(259867) -- Chillhowl
mod:SetEncounterID(3491)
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
local snowlderCheckTimer = nil
local pullTime = 0
local rimeSlamCount = 1
local snowlderTossCount = 1
local frigidSquallCount = 1
local furiousSmashCount = 1
local prevRimeSlam = 0
local prevSnowlderToss = 0
local prevFrigidSquall = 0
local prevFrigidSquallEnd = 0
local prevFuriousSmash = 0

--------------------------------------------------------------------------------
-- Localization
--

local L = mod:SetDefaultLocale({
	bossName = "Chillhowl",
})
mod.displayName = L.bossName

--------------------------------------------------------------------------------
-- Renames
--

mod:SetRenames({
	[1302623] = {CL.tank_hit}, -- Rime Slam (Tank Hit)
	[1302770] = {1302770}, -- Snowlder Toss
	[1302882] = {CL.pull_in}, -- Frigid Squall (Pull In)
	[1304936] = {CL.smash}, -- Furious Smash (Smash)
})

--------------------------------------------------------------------------------
-- Options
--

mod:SetAuraData({
	{1302609, soundOnApplied = "info", soundOnAppliedDose = "none", note = CL.tank_debuff}, -- Bitter Cold
	{1305338, soundOnApplied = "underyou", note = CL.debuffUnderYouNote}, -- Snowdrift
	{1311628, soundOnApplied = "none"}, -- Blizzard
})

function mod:GetOptions()
	return {
		{1302623, "TANK_HEALER"}, -- Rime Slam
		1302770, -- Snowlder Toss
		{1302882, "CASTBAR"}, -- Frigid Squall
		{1304936, "CASTBAR"}, -- Furious Smash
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
	snowlderCheckTimer = nil
	rimeSlamCount = 1
	snowlderTossCount = 1
	frigidSquallCount = 1
	furiousSmashCount = 1
	prevRimeSlam = 0
	prevSnowlderToss = 0
	prevFrigidSquall = 0
	prevFrigidSquallEnd = 0
	prevFuriousSmash = 0

	pullTime = GetTime()

	self:CDBar(1302623, 8.0, CL.count:format(self:GetRename(1302623), rimeSlamCount)) -- Rime Slam
	self:CDBar(1302770, 15.1, CL.count:format(self:GetRename(1302770), snowlderTossCount)) -- Snowlder Toss
	self:CDBar(1302882, 31.5, CL.count:format(self:GetRename(1302882), frigidSquallCount)) -- Frigid Squall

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
		if snowlderCheckTimer then
			mod:CancelTimer(snowlderCheckTimer)
			snowlderCheckTimer = nil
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

function mod:UNIT_SPELLCAST_CHANNEL_START(_, unit, _, _, castBarID)
	if not castBarID or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end
	local now = GetTime()
	if prevFrigidSquall > 0 and now - prevFrigidSquall < 40 then return end
	self:FrigidSquall()
end

function mod:UNIT_SPELLCAST_CHANNEL_STOP(_, unit, _, _, _, castBarID)
	if not castBarID or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end
	local now = GetTime()
	if prevFrigidSquall > 0 and now - prevFrigidSquall >= 8.5 and (prevFrigidSquallEnd == 0 or now - prevFrigidSquallEnd > 40) then
		prevFrigidSquallEnd = now
		local snowlderText = CL.count:format(self:GetRename(1302770), snowlderTossCount)
		self:CDBar(1302770, 8.1, snowlderText)
	end
end

function mod:UNIT_SPELLCAST_START(_, unit, castGUID, _, castBarID)
	if not castBarID or castCollector[castBarID] or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end

	local now = GetTime()
	if not castGUID then
		if activeCastStart and now - activeCastStart < 2.0 then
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

	local nearSquallEnd = (prevFrigidSquallEnd > 0 and now - prevFrigidSquallEnd < 1.5) or (prevFrigidSquall > 0 and now - prevFrigidSquall >= 9.0 and now - prevFrigidSquall <= 11.5)
	if nearSquallEnd and (prevFuriousSmash == 0 or now - prevFuriousSmash > 40) then
		castHandled[castBarID] = 1304936
		activeCastHandled = 1304936
		self:FuriousSmash(0)
	elseif (prevSnowlderToss == 0 and now - pullTime < 13.0) or (prevSnowlderToss > 0 and now - prevSnowlderToss < 18.0) or (prevFrigidSquallEnd > 0 and now - prevFrigidSquallEnd < 6.5) then
		castHandled[castBarID] = 1302623
		activeCastHandled = 1302623
		self:RimeSlam(0)
	else
		snowlderCheckTimer = self:ScheduleTimer(function() self:CheckSnowlder() end, 1.25)
	end
end

function mod:CheckSnowlder()
	snowlderCheckTimer = nil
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
	activeCastHandled = 1302770
	for cbID in pairs(activeCastUnits) do
		castHandled[cbID] = 1302770
	end
	self:SnowlderToss(GetTime() - activeCastStart)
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
		if castDuration >= 1.25 then
			if prevSnowlderToss == 0 or now - prevSnowlderToss > 15 then
				self:SnowlderToss(castDuration)
			end
		else
			if prevRimeSlam == 0 or now - prevRimeSlam > 6 then
				self:RimeSlam(castDuration)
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

function mod:RimeSlam(offset)
	offset = offset or 0
	local now = GetTime()
	if prevRimeSlam > 0 and now - prevRimeSlam < 6 then return end
	prevRimeSlam = now - offset

	local rename = self:GetRename(1302623)
	local msg = CL.count:format(rename, rimeSlamCount)
	self:StopBar(msg)
	self:Message(1302623, "purple", msg)
	rimeSlamCount = rimeSlamCount + 1
	local nextText = CL.count:format(rename, rimeSlamCount)
	self:CDBar(1302623, 9.4 - offset, nextText)
	self:PlaySound(1302623, "info")
end

function mod:SnowlderToss(offset)
	offset = offset or 0
	local now = GetTime()
	if prevSnowlderToss > 0 and now - prevSnowlderToss < 15 then return end
	prevSnowlderToss = now - offset

	local rename = self:GetRename(1302770)
	local msg = CL.count:format(rename, snowlderTossCount)
	self:StopBar(msg)
	self:Message(1302770, "orange", msg)
	snowlderTossCount = snowlderTossCount + 1
	local nextText = CL.count:format(rename, snowlderTossCount)
	self:CDBar(1302770, 20.6 - offset, nextText)
	self:PlaySound(1302770, "alert")
end

function mod:FrigidSquall()
	prevFrigidSquall = GetTime()

	self:StopBar(CL.count:format(self:GetRename(1302623), rimeSlamCount))
	self:StopBar(CL.count:format(self:GetRename(1302770), snowlderTossCount))

	local rename = self:GetRename(1302882)
	local msg = CL.count:format(rename, frigidSquallCount)
	self:StopBar(msg)
	self:Message(1302882, "cyan", msg)
	self:CastBar(1302882, 10, msg)

	local smashText = CL.count:format(self:GetRename(1304936), furiousSmashCount)
	self:Bar(1304936, 10, smashText)

	frigidSquallCount = frigidSquallCount + 1
	local nextText = CL.count:format(rename, frigidSquallCount)
	self:CDBar(1302882, 50.5, nextText)
	self:PlaySound(1302882, "long")
end

function mod:FuriousSmash(offset)
	offset = offset or 0
	local now = GetTime()
	if prevFuriousSmash > 0 and now - prevFuriousSmash < 40 then return end
	prevFuriousSmash = now - offset

	local rename = self:GetRename(1304936)
	local msg = CL.count:format(rename, furiousSmashCount)
	self:StopBar(msg)
	self:Message(1304936, "red", msg)
	local remaining = 1 - offset
	if remaining > 0.3 then
		self:CastBar(1304936, remaining, msg)
		activeCastBarMsg = msg
	end
	furiousSmashCount = furiousSmashCount + 1
	self:PlaySound(1304936, "alarm")
end

end
FT.embedded.BigWigs:Add("BigWigs_Forever", Component, "BigWigs_Forever/TheBarrowDeeps/Chillhowl.lua")
