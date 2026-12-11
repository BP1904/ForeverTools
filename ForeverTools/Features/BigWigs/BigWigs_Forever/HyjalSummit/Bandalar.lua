-- Local adaptation; see ../NOTICE.txt.
local _, FT = ...
local function Component(...)
--------------------------------------------------------------------------------
-- Module Declaration
--

local mod, CL = BigWigs:NewBoss("Bandalar, Summit Guardian", 2981)
if not mod then return end
mod:RegisterEnableMob(249790) -- Bandalar, Summit Guardian
mod:SetEncounterID(3337)
mod:SetAllowWin(true)

--------------------------------------------------------------------------------
-- Locals
--

local castCollector = {}
local castHandled = {}
local wildSlashCount = 1
local forceOfNatureCount = 1
local entanglingRootsCount = 1
local heavensWrathCount = 1
local prevCastStart = 0
local prevWildSlash = 0
local prevForceOfNature = 0
local prevEntanglingRoots = 0
local prevHeavensWrath = 0
local prevForceOfNatureWasFallback = false
local prevEntanglingRootsWasFallback = false
local prevHeavensWrathWasFallback = false
local activeForceOfNatureCastBarMsg = nil
local forceOfNatureTimer = nil
local entanglingRootsTimer = nil
local heavensWrathTimer = nil

--------------------------------------------------------------------------------
-- Localization
--

local L = mod:SetDefaultLocale({
	bossName = "Bandalar, Summit Guardian",
})
mod.displayName = L.bossName

--------------------------------------------------------------------------------
-- Renames
--

mod:SetRenames({
	[1250494] = {CL.frontal_cone}, -- Wild Slash (Frontal Cone)
	[1250316] = {1250316}, -- Force of Nature
	[1250381] = {1250381}, -- Entangling Roots
	[1250387] = {CL.bombs}, -- Heaven's Wrath (Bombs)
})

--------------------------------------------------------------------------------
-- Options
--

mod:SetAuraData({
	{1250387, soundOnApplied = "warning"}, -- Heaven's Wrath
	{1250381, soundOnApplied = "alarm", dispel = "magic", mechanic = "rooted"}, -- Entangling Roots
})

function mod:GetOptions()
	return {
		1250494, -- Wild Slash
		{1250316, "CASTBAR"}, -- Force of Nature
		1250381, -- Entangling Roots
		1250387, -- Heaven's Wrath
	}
end

--------------------------------------------------------------------------------
-- Initialization
--

function mod:OnEncounterStart()
	castCollector = {}
	castHandled = {}
	wildSlashCount = 1
	forceOfNatureCount = 1
	entanglingRootsCount = 1
	heavensWrathCount = 1
	prevCastStart = 0
	prevWildSlash = 0
	prevForceOfNature = 0
	prevEntanglingRoots = 0
	prevHeavensWrath = 0
	prevForceOfNatureWasFallback = false
	prevEntanglingRootsWasFallback = false
	prevHeavensWrathWasFallback = false
	activeForceOfNatureCastBarMsg = nil
	forceOfNatureTimer = nil
	entanglingRootsTimer = nil
	heavensWrathTimer = nil

	local wildSlashText = CL.count:format(self:GetRename(1250494), wildSlashCount)
	local forceOfNatureText = CL.count:format(self:GetRename(1250316), forceOfNatureCount)
	local entanglingRootsText = CL.count:format(self:GetRename(1250381), entanglingRootsCount)
	local heavensWrathText = CL.count:format(self:GetRename(1250387), heavensWrathCount)

	self:CDBar(1250494, 10.9, wildSlashText) -- Wild Slash
	self:Bar(1250316, 20.6, forceOfNatureText) -- Force of Nature
	self:Bar(1250381, 45.9, entanglingRootsText) -- Entangling Roots
	self:Bar(1250387, 49.5, heavensWrathText) -- Heaven's Wrath

	forceOfNatureTimer = self:ScheduleTimer(function() self:ForceOfNature(2.0, false, true) end, 22.6)
	entanglingRootsTimer = self:ScheduleTimer(function() self:EntanglingRoots(2.0, false, true) end, 47.9)
	heavensWrathTimer = self:ScheduleTimer(function() self:HeavensWrath(1.9, false, true) end, 51.4)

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

function mod:UNIT_SPELLCAST_CHANNEL_START(_, unit, _, _, castBarID)
	if not castBarID or castCollector[castBarID] or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end

	local now = GetTime()
	castCollector[castBarID] = now

	if now - prevForceOfNature > 30 then
		castHandled[castBarID] = 1250316
		self:ForceOfNature(0)
	end
end

function mod:UNIT_SPELLCAST_CHANNEL_STOP(_, unit, _, _, _, castBarID)
	if not castBarID or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end

	local now = GetTime()
	local castStart = castCollector[castBarID]
	castCollector[castBarID] = nil

	local handled = castHandled[castBarID]
	castHandled[castBarID] = nil

	if prevForceOfNatureWasFallback and now - prevForceOfNature < 20 then
		self:ForceOfNature(10, true)
	elseif handled == 1250316 then
		activeForceOfNatureCastBarMsg = nil
	elseif castStart then
		local castDuration = now - castStart
		if castDuration >= 8 and now - prevForceOfNature > 30 then
			self:ForceOfNature(castDuration)
		end
	end
end

function mod:UNIT_SPELLCAST_START(_, unit, castGUID, _, castBarID)
	if not castBarID or not castGUID or castCollector[castBarID] or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end

	local now = GetTime()
	if now - prevCastStart < 0.5 then return end
	prevCastStart = now
	castCollector[castBarID] = now

	if prevForceOfNature == 0 then
		if now - prevWildSlash > 10 then
			castHandled[castBarID] = 1250494
			self:WildSlash(0)
		end
	else
		local sinceForceOfNature = now - prevForceOfNature
		if sinceForceOfNature <= 18 then
			if now - prevWildSlash > 10 then
				castHandled[castBarID] = 1250494
				self:WildSlash(0)
			end
		elseif prevEntanglingRoots < prevForceOfNature and sinceForceOfNature > 19 and sinceForceOfNature < 29 then
			if now - prevEntanglingRoots > 30 then
				castHandled[castBarID] = 1250381
				self:EntanglingRoots(0)
			end
		elseif prevHeavensWrath < prevForceOfNature and sinceForceOfNature > 25 and sinceForceOfNature < 33 then
			if now - prevHeavensWrath > 30 then
				castHandled[castBarID] = 1250387
				self:HeavensWrath(0)
			end
		elseif prevHeavensWrath > prevForceOfNature and sinceForceOfNature >= 29 then
			if now - prevWildSlash > 10 then
				castHandled[castBarID] = 1250494
				self:WildSlash(0)
			end
		end
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED(_, unit, _, _, castBarID)
	if not castBarID or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end
	local castStart = castCollector[castBarID]
	if not castStart then return end
	castCollector[castBarID] = nil

	local handled = castHandled[castBarID]
	castHandled[castBarID] = nil
	if handled then return end

	local now = GetTime()
	local castDuration = now - castStart
	local castTime = self:RoundNumber(castDuration, 0)
	if castTime == 1 then -- Wild Slash (1.0s)
		if now - prevWildSlash > 10 then
			self:WildSlash(castDuration)
		end
	elseif castTime == 2 then -- Heaven's Wrath (2.0s)
		if now - prevHeavensWrath > 30 then
			self:HeavensWrath(castDuration)
		elseif prevHeavensWrathWasFallback and now - prevHeavensWrath < 10 then
			self:HeavensWrath(castDuration, true)
		end
	elseif castTime == 3 then -- Entangling Roots (3.0s)
		if now - prevEntanglingRoots > 30 then
			self:EntanglingRoots(castDuration)
		elseif prevEntanglingRootsWasFallback and now - prevEntanglingRoots < 10 then
			self:EntanglingRoots(castDuration, true)
		end
	end
end

function mod:UNIT_SPELLCAST_STOP(_, _, _, _, castBarID)
	if not castBarID then return end
	castCollector[castBarID] = nil
	castHandled[castBarID] = nil
end

function mod:UNIT_SPELLCAST_INTERRUPTED(_, _, _, _, _, castBarID)
	if not castBarID then return end
	castCollector[castBarID] = nil
	castHandled[castBarID] = nil
end

function mod:WildSlash(offset)
	offset = offset or 0
	local now = GetTime()
	prevWildSlash = now - offset
	local msg = CL.count:format(self:GetRename(1250494), wildSlashCount)
	self:StopBar(msg)
	self:Message(1250494, "purple", msg)
	wildSlashCount = wildSlashCount + 1
	local nextWildSlashText = CL.count:format(self:GetRename(1250494), wildSlashCount)
	self:CDBar(1250494, 17.0 - offset, nextWildSlashText)
	self:PlaySound(1250494, "info")
end

function mod:ForceOfNature(offset, silent, isFallback)
	offset = offset or 0
	local now = GetTime()
	prevForceOfNature = now - offset
	prevForceOfNatureWasFallback = isFallback and true or false
	if forceOfNatureTimer then
		self:CancelTimer(forceOfNatureTimer)
		forceOfNatureTimer = nil
	end

	if silent then
		if activeForceOfNatureCastBarMsg then
			self:StopCastBar(activeForceOfNatureCastBarMsg)
			activeForceOfNatureCastBarMsg = nil
		end
	else
		local msg = CL.count:format(self:GetRename(1250316), forceOfNatureCount)
		self:StopBar(msg)
		self:Message(1250316, "yellow", msg)
		if offset < 9 then
			self:CastBar(1250316, 10 - offset, msg)
			activeForceOfNatureCastBarMsg = msg
		end
		forceOfNatureCount = forceOfNatureCount + 1
		self:PlaySound(1250316, "long")
	end

	local nextForceOfNatureText = CL.count:format(self:GetRename(1250316), forceOfNatureCount)
	self:Bar(1250316, 60.7 - offset, nextForceOfNatureText)
	forceOfNatureTimer = self:ScheduleTimer(function() self:ForceOfNature(2.0, false, true) end, 62.7 - offset)

	if not silent or now - prevWildSlash > 10 then
		local wildSlashRemaining = 10.5 - offset
		if wildSlashRemaining > 0 then
			local wildSlashText = CL.count:format(self:GetRename(1250494), wildSlashCount)
			self:CDBar(1250494, wildSlashRemaining, wildSlashText)
		end
	end
end

function mod:EntanglingRoots(offset, silent, isFallback)
	offset = offset or 0
	local now = GetTime()
	prevEntanglingRoots = now - offset
	prevEntanglingRootsWasFallback = isFallback and true or false
	if entanglingRootsTimer then
		self:CancelTimer(entanglingRootsTimer)
		entanglingRootsTimer = nil
	end

	if not silent then
		local msg = CL.count:format(self:GetRename(1250381), entanglingRootsCount)
		self:StopBar(msg)
		self:Message(1250381, "orange", msg)
		entanglingRootsCount = entanglingRootsCount + 1
		self:PlaySound(1250381, "alert")
	end

	local nextEntanglingRootsText = CL.count:format(self:GetRename(1250381), entanglingRootsCount)
	self:Bar(1250381, 60.7 - offset, nextEntanglingRootsText)
	entanglingRootsTimer = self:ScheduleTimer(function() self:EntanglingRoots(2.0, false, true) end, 62.7 - offset)

	if now - prevHeavensWrath > 10 then
		if heavensWrathTimer then
			self:CancelTimer(heavensWrathTimer)
			heavensWrathTimer = nil
		end
		local heavensWrathRemaining = 3.6 - offset
		if heavensWrathRemaining > 0 then
			local heavensWrathText = CL.count:format(self:GetRename(1250387), heavensWrathCount)
			self:Bar(1250387, heavensWrathRemaining, heavensWrathText)
		end
		heavensWrathTimer = self:ScheduleTimer(function() self:HeavensWrath(2.0, false, true) end, 5.6 - offset)
	end
end

function mod:HeavensWrath(offset, silent, isFallback)
	offset = offset or 0
	local now = GetTime()
	prevHeavensWrath = now - offset
	prevHeavensWrathWasFallback = isFallback and true or false
	if heavensWrathTimer then
		self:CancelTimer(heavensWrathTimer)
		heavensWrathTimer = nil
	end

	if not silent then
		local msg = CL.count:format(self:GetRename(1250387), heavensWrathCount)
		self:StopBar(msg)
		self:Message(1250387, "red", msg)
		heavensWrathCount = heavensWrathCount + 1
		self:PlaySound(1250387, "alarm")
	end

	local nextHeavensWrathText = CL.count:format(self:GetRename(1250387), heavensWrathCount)
	self:Bar(1250387, 60.7 - offset, nextHeavensWrathText)
	heavensWrathTimer = self:ScheduleTimer(function() self:HeavensWrath(2.0, false, true) end, 62.7 - offset)
end

end
FT.embedded.BigWigs:Add("BigWigs_Forever", Component, "BigWigs_Forever/HyjalSummit/Bandalar.lua")
