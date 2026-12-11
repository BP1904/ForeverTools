-- Local adaptation; see ../NOTICE.txt.
local _, FT = ...
local function Component(...)
--------------------------------------------------------------------------------
-- Module Declaration
--

local mod, CL = BigWigs:NewBoss("Gharalis the Abyssal", 2981)
if not mod then return end
mod:RegisterEnableMob(250075, 254472) -- Gharalis the Abyssal, Kathris
mod:SetEncounterID(3345)
mod:SetAllowWin(true)
mod:SetStage(1)

--------------------------------------------------------------------------------
-- Locals
--

local castCollector = {}
local castHandled = {}
local rottingSpitCount = 1
local boilingScreamCount = 1
local prevRottingSpit = 0
local prevBoilingScream = 0
local stageStartTime = 0
local activeCastStart = nil
local activeCastHandled = nil

--------------------------------------------------------------------------------
-- Localization
--

local L = mod:SetDefaultLocale({
	bossName = "Gharalis the Abyssal",
})
mod.displayName = L.bossName

--------------------------------------------------------------------------------
-- Renames
--

mod:SetRenames({
	["stages"] = {CL.stage:format(1), CL.stage:format(2), original = false, notes = {CL.stage:format(1), CL.stage:format(2)}}, -- Stages
	[1263726] = {CL.pools}, -- Rotting Spit (Pools)
	[1263086] = {CL.raid_damage}, -- Boiling Scream (Raid Damage)
})

--------------------------------------------------------------------------------
-- Options
--

mod:SetAuraData({
	{1263738, soundOnApplied = "underyou"}, -- Rotting Spit
	{1298627, soundOnApplied = "alarm", mechanic = "snared"}, -- Reeking Miasma
	{1263129, soundOnApplied = "warning", dispel = "bleed", note = CL.tank_debuff}, -- Vicious Bite
	{1263086, soundOnApplied = "none", note = CL.debuffDotAfterCastNote:format(mod:SpellName(1263086))}, -- Boiling Scream
})

function mod:GetOptions()
	return {
		"stages",
		1263726, -- Rotting Spit
		{1263086, "CASTBAR"}, -- Boiling Scream
	}
end

--------------------------------------------------------------------------------
-- Initialization
--

function mod:OnEncounterStart()
	castCollector = {}
	castHandled = {}
	rottingSpitCount = 1
	boilingScreamCount = 1
	prevRottingSpit = 0
	prevBoilingScream = 0
	stageStartTime = GetTime()
	activeCastStart = nil
	activeCastHandled = nil
	self:SetStage(1)

	local rottingSpitText = CL.count:format(self:GetRename(1263726), rottingSpitCount)
	local boilingScreamText = CL.count:format(self:GetRename(1263086), boilingScreamCount)

	self:CDBar(1263726, 8.0, rottingSpitText) -- Rotting Spit
	self:CDBar(1263086, 11.6, boilingScreamText) -- Boiling Scream

	self:RegisterEvent("UNIT_SPELLCAST_START")
	self:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
	self:RegisterEvent("UNIT_SPELLCAST_STOP")
	self:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")
	self:RegisterEvent("UNIT_TARGETABLE_CHANGED")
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
	end
end

function mod:EnterStage2()
	if self:GetStage() == 2 then return end
	local rottingSpitText = CL.count:format(self:GetRename(1263726), rottingSpitCount)
	local boilingScreamText = CL.count:format(self:GetRename(1263086), boilingScreamCount)
	self:StopBar(rottingSpitText)
	self:StopBar(boilingScreamText)
	activeCastStart = nil
	activeCastHandled = nil
	self:SetStage(2)
	local stageText = self:GetRename("stages", 2)
	self:Message("stages", "cyan", stageText, false)
	self:PlaySound("stages", "long")
	self:CDBar("stages", 32.5, self:GetRename("stages", 1), 1287664)
end

function mod:EnterStage1()
	if self:GetStage() == 1 then return end
	stageStartTime = GetTime()
	self:SetStage(1)

	local stageText = self:GetRename("stages", 1)
	self:StopBar(stageText)
	self:Message("stages", "cyan", stageText, false)
	self:PlaySound("stages", "long")
end

function mod:UNIT_TARGETABLE_CHANGED(_, unit)
	if not unit or UnitCanAttack("player", unit) then return end
	if self:GetStage() == 1 then
		self:EnterStage2()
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
	castCollector[castBarID] = now

	if self:GetStage() == 2 then
		self:EnterStage1()
		return
	end

	if prevRottingSpit == 0 and prevBoilingScream == 0 then
		activeCastHandled = 1263726
		castHandled[castBarID] = 1263726
		self:RottingSpit(0)
	else
		local spitReady = prevRottingSpit < stageStartTime - 0.5 or now - prevRottingSpit >= 15.0
		local screamReady = prevBoilingScream < stageStartTime - 0.5 or now - prevBoilingScream >= 17.5
		if spitReady and not screamReady then
			activeCastHandled = 1263726
			castHandled[castBarID] = 1263726
			self:RottingSpit(0)
		elseif screamReady and not spitReady then
			activeCastHandled = 1263086
			castHandled[castBarID] = 1263086
			self:BoilingScream(0)
		end
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED(_, unit, _, _, castBarID)
	if not castBarID or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end
	local castStart = castCollector[castBarID]
	if not castStart then return end
	local handled = castHandled[castBarID]
	clearCastEntry(castBarID)
	if handled then return end

	local now = GetTime()
	local castDuration = now - castStart
	local castTime = self:RoundNumber(castDuration, 0)
	if castTime == 3 then -- Rotting Spit (3.0s)
		if now - prevRottingSpit > 10 then
			self:RottingSpit(castDuration)
		end
	elseif castTime == 2 then -- Boiling Scream (2.0s)
		if now - prevBoilingScream > 10 then
			self:BoilingScream(castDuration)
		end
	end
end

function mod:UNIT_SPELLCAST_STOP(_, _, _, _, castBarID)
	clearCastEntry(castBarID)
end

function mod:UNIT_SPELLCAST_INTERRUPTED(_, _, _, _, _, castBarID)
	clearCastEntry(castBarID)
end

function mod:RottingSpit(offset)
	offset = offset or 0
	prevRottingSpit = GetTime() - offset

	local msg = CL.count:format(self:GetRename(1263726), rottingSpitCount)
	self:StopBar(msg)
	self:Message(1263726, "orange", msg)
	rottingSpitCount = rottingSpitCount + 1
	local nextRottingSpitText = CL.count:format(self:GetRename(1263726), rottingSpitCount)
	self:CDBar(1263726, 15.4 - offset, nextRottingSpitText)
	self:PlaySound(1263726, "alert")
end

function mod:BoilingScream(offset)
	offset = offset or 0
	prevBoilingScream = GetTime() - offset

	local msg = CL.count:format(self:GetRename(1263086), boilingScreamCount)
	self:StopBar(msg)
	self:Message(1263086, "red", msg)
	if offset < 1.5 then
		self:CastBar(1263086, 2 - offset, msg)
	end
	boilingScreamCount = boilingScreamCount + 1
	self:PlaySound(1263086, "alarm")
end

end
FT.embedded.BigWigs:Add("BigWigs_Forever", Component, "BigWigs_Forever/HyjalSummit/Gharalis.lua")
