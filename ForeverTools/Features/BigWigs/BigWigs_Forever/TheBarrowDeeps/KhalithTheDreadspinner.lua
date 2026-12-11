-- Local adaptation; see ../NOTICE.txt.
local _, FT = ...
local function Component(...)
--------------------------------------------------------------------------------
-- Module Declaration
--

local mod, CL = BigWigs:NewBoss("Khalith the Dreadspinner", 3052)
if not mod then return end
mod:RegisterEnableMob(259902, 271308) -- Khalith the Dreadspinner, Broodweaver Arrax
mod:SetEncounterID(3489)
mod:SetAllowWin(true)

--------------------------------------------------------------------------------
-- Locals
--

local castCollector = {}
local castHandled = {}
local gallowsCheckTimers = {}
local activeCastBarMsgs = {}
local dreadfulPierceCount = 1
local fixateCount = 1
local coiledGallowsCount = 1
local prevDreadfulPierce = 0
local prevFixate = 0
local prevCoiledGallows = 0
local lastCastStartByUnit = {}

--------------------------------------------------------------------------------
-- Localization
--

local L = mod:SetDefaultLocale({
	bossName = "Khalith the Dreadspinner",
})
mod.displayName = L.bossName

--------------------------------------------------------------------------------
-- Renames
--

mod:SetRenames({
	[1292327] = {CL.tank_hit}, -- Dreadful Pierce (Tank Hit)
	[1292328] = {CL.poison}, -- Ruinous Blight (Poison)
	[1308207] = {CL.fixate}, -- Fixate (Fixate)
	[1308194] = {1308194}, -- Coiled Gallows
})

--------------------------------------------------------------------------------
-- Options
--

mod:SetAuraData({
	{1292328, soundOnApplied = "alert", dispel = "poison"}, -- Ruinous Blight
	{1308207, soundOnApplied = "warning"}, -- Fixate
})

function mod:GetOptions()
	return {
		{1292327, "TANK_HEALER"}, -- Dreadful Pierce
		1292328, -- Ruinous Blight
		1308207, -- Fixate
		{1308194, "CASTBAR"}, -- Coiled Gallows
	}
end

--------------------------------------------------------------------------------
-- Initialization
--

function mod:OnEncounterStart()
	castCollector = {}
	castHandled = {}
	gallowsCheckTimers = {}
	activeCastBarMsgs = {}
	dreadfulPierceCount = 1
	fixateCount = 1
	coiledGallowsCount = 1
	prevDreadfulPierce = 0
	prevFixate = 0
	prevCoiledGallows = 0
	lastCastStartByUnit = {}

	self:CDBar(1292327, {10.0, nil, 10}, CL.count:format(self:GetRename(1292327), dreadfulPierceCount)) -- Dreadful Pierce
	self:Bar(1292328, 20.5, CL.count:format(self:GetRename(1292328), 1)) -- Ruinous Blight

	self:RegisterEvent("UNIT_SPELLCAST_START")
	self:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
	self:RegisterEvent("UNIT_SPELLCAST_STOP")
	self:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")
	self:RegisterEvent("UNIT_SPELLCAST_CHANNEL_START")
	self:RegisterEvent("PLAYER_TARGET_CHANGED")
	self:RegisterEvent("PLAYER_FOCUS_CHANGED")
end

--------------------------------------------------------------------------------
-- Event Handlers
--

local function clearCastEntry(castBarID)
	if not castBarID then return end
	if gallowsCheckTimers[castBarID] then
		mod:CancelTimer(gallowsCheckTimers[castBarID])
		gallowsCheckTimers[castBarID] = nil
	end
	castCollector[castBarID] = nil
	castHandled[castBarID] = nil
	local barMsg = activeCastBarMsgs[castBarID]
	if barMsg then
		activeCastBarMsgs[castBarID] = nil
		mod:StopCastBar(barMsg)
	end
end

function mod:PLAYER_TARGET_CHANGED()
	lastCastStartByUnit["target"] = nil
end

function mod:PLAYER_FOCUS_CHANGED()
	lastCastStartByUnit["focus"] = nil
end

function mod:UNIT_SPELLCAST_CHANNEL_START(_, unit, _, _, castBarID)
	if not castBarID or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end
	local now = GetTime()
	local castStart = lastCastStartByUnit[unit]
	lastCastStartByUnit[unit] = nil
	if (prevFixate == 0 or now - prevFixate >= 20.0) or (castStart and now - castStart <= 1.5 and now - prevFixate >= 1.0) then
		self:Fixate()
	end
end

function mod:UNIT_SPELLCAST_START(_, unit, castGUID, _, castBarID)
	if not castBarID or not castGUID or castCollector[castBarID] or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end

	local now = GetTime()
	castCollector[castBarID] = now
	lastCastStartByUnit[unit] = now
	gallowsCheckTimers[castBarID] = self:ScheduleTimer(function() self:CheckCoiledGallows(castBarID, unit) end, 2.6)
end

function mod:CheckCoiledGallows(castBarID, unit)
	gallowsCheckTimers[castBarID] = nil
	local castStart = castCollector[castBarID]
	if not castStart or castHandled[castBarID] then return end
	local _, _, _, _, _, _, _, _, _, currentCastBarID = UnitCastingInfo(unit)
	if currentCastBarID ~= castBarID then
		clearCastEntry(castBarID)
		return
	end
	castHandled[castBarID] = 1308194
	self:CoiledGallows(castBarID, GetTime() - castStart)
end

function mod:UNIT_SPELLCAST_SUCCEEDED(_, unit, _, _, castBarID)
	if not castBarID or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end
	local castStart = castCollector[castBarID]
	local handled = castHandled[castBarID]
	if castStart then
		lastCastStartByUnit[unit] = nil
	end
	activeCastBarMsgs[castBarID] = nil
	clearCastEntry(castBarID)
	if not castStart or handled then return end

	local now = GetTime()
	local castDuration = now - castStart
	if castDuration >= 2.6 then
		if prevCoiledGallows == 0 or now - prevCoiledGallows > 2 then
			self:CoiledGallows(nil, castDuration)
		end
	elseif castDuration >= 1.5 then
		if prevDreadfulPierce == 0 or now - prevDreadfulPierce > 10 then
			self:DreadfulPierce(castDuration)
		end
	elseif castDuration >= 0.4 and castDuration < 1.3 then
		if prevCoiledGallows == 0 or now - prevCoiledGallows > 2 then
			self:CoiledGallows(nil, castDuration)
		end
	end
end

function mod:UNIT_SPELLCAST_STOP(_, unit, _, _, castBarID)
	if castBarID and castCollector[castBarID] then
		lastCastStartByUnit[unit] = nil
	end
	clearCastEntry(castBarID)
end

function mod:UNIT_SPELLCAST_INTERRUPTED(_, unit, _, _, _, castBarID)
	if castBarID and castCollector[castBarID] then
		lastCastStartByUnit[unit] = nil
	end
	clearCastEntry(castBarID)
end

function mod:DreadfulPierce(offset)
	offset = offset or 0
	local now = GetTime()
	if prevDreadfulPierce > 0 and now - prevDreadfulPierce < 10 then return end
	prevDreadfulPierce = now - offset

	local rename = self:GetRename(1292327)
	local msg = CL.count:format(rename, dreadfulPierceCount)
	self:StopBar(msg)
	self:Message(1292327, "purple", msg)
	dreadfulPierceCount = dreadfulPierceCount + 1
	local nextText = CL.count:format(rename, dreadfulPierceCount)
	self:CDBar(1292327, {12.1 - offset, nil, 10}, nextText)
	self:PlaySound(1292327, "info")
end

function mod:Fixate()
	prevFixate = GetTime()

	local rename = self:GetRename(1308207)
	local msg = CL.count:format(rename, fixateCount)
	self:StopBar(msg)
	self:Message(1308207, "yellow", msg)
	fixateCount = fixateCount + 1
	local nextText = CL.count:format(rename, fixateCount)
	self:CDBar(1308207, {21.0, nil, 10}, nextText)
	self:PlaySound(1308207, "info")
end

function mod:CoiledGallows(castBarID, offset)
	offset = offset or 0
	local now = GetTime()
	if prevCoiledGallows > 0 and now - prevCoiledGallows < 2 then return end
	prevCoiledGallows = now - offset

	local rename = self:GetRename(1308194)
	local msg = CL.count:format(rename, coiledGallowsCount)
	self:Message(1308194, "red", msg)
	if castBarID then
		local remaining = 4 - offset
		if remaining > 0.3 then
			self:CastBar(1308194, remaining, msg)
			activeCastBarMsgs[castBarID] = msg
		end
	end
	coiledGallowsCount = coiledGallowsCount + 1
	self:PlaySound(1308194, "alarm")
end

end
FT.embedded.BigWigs:Add("BigWigs_Forever", Component, "BigWigs_Forever/TheBarrowDeeps/KhalithTheDreadspinner.lua")
