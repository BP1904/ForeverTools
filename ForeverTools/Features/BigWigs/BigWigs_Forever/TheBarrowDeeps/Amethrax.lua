-- Local adaptation; see ../NOTICE.txt.
local _, FT = ...
local function Component(...)
--------------------------------------------------------------------------------
-- Module Declaration
--

local mod, CL = BigWigs:NewBoss("Amethrax", 3052)
if not mod then return end
mod:RegisterEnableMob(259907) -- Amethrax
mod:SetEncounterID(3484)
mod:SetAllowWin(true)
mod:SetStage(1)

--------------------------------------------------------------------------------
-- Locals
--

local castCollector = {}
local castHandled = {}
local activeCastStart = nil
local activeCastUnits = {}
local activeCastHandled = nil
local activeCastBarMsg = nil
local transitionCheckTimer = nil
local stageStartTime = 0
local pullTime = 0
local geodePulseCount = 1
local crystalBreakerCount = 1
local attunementCount = 1
local expulsionCount = 1
local prevGeodePulse = 0
local prevCrystalBreaker = 0
local prevAttunement = 0
local prevExpulsion = 0

--------------------------------------------------------------------------------
-- Localization
--

local L = mod:SetDefaultLocale({
	bossName = "Amethrax",
})
mod.displayName = L.bossName

--------------------------------------------------------------------------------
-- Renames
--

mod:SetRenames({
	[1305867] = {CL.raid_damage}, -- Geode Pulse (Raid Damage)
	[1304518] = {1304518}, -- Amethyst Attunement
	[1322304] = {CL.frontal_cone}, -- Crystal Breaker (Frontal Cone)
	[1305127] = {1305127}, -- Amethyst Expulsion
})

--------------------------------------------------------------------------------
-- Options
--

mod:SetAuraData({
	{1305867, soundOnApplied = "none", note = CL.debuffDotAfterCastNote:format(mod:SpellName(1305867))}, -- Geode Pulse
	{1306262, soundOnApplied = "underyou", note = CL.debuffUnderYouNote}, -- Unstable Amethyst
	{1303673, soundOnApplied = "warning", soundOnAppliedDose = "warning", note = CL.debuffHitByCastNote:format(mod:SpellName(1322304))}, -- Jagged Wounds
})

function mod:GetOptions()
	return {
		-- Stage 1
		{1305867, "CASTBAR"}, -- Geode Pulse
		{1304518, "CASTBAR"}, -- Amethyst Attunement
		-- Stage 2
		{1322304, "TANK_HEALER", "CASTBAR"}, -- Crystal Breaker
		{1305127, "CASTBAR"}, -- Amethyst Expulsion
	}, {
		[1305867] = CL.stage:format(1),
		[1322304] = CL.stage:format(2),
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
	transitionCheckTimer = nil
	geodePulseCount = 1
	crystalBreakerCount = 1
	attunementCount = 1
	expulsionCount = 1
	prevGeodePulse = 0
	prevCrystalBreaker = 0
	prevAttunement = 0
	prevExpulsion = 0

	stageStartTime = GetTime()
	pullTime = stageStartTime
	self:SetStage(1)

	self:CDBar(1305867, 5.7, CL.count:format(self:GetRename(1305867), geodePulseCount)) -- Geode Pulse
	self:CDBar(1304518, 30.0, CL.count:format(self:GetRename(1304518), attunementCount)) -- Amethyst Attunement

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
		if transitionCheckTimer then
			mod:CancelTimer(transitionCheckTimer)
			transitionCheckTimer = nil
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

	if self:GetStage() == 1 then
		if now - stageStartTime < 26.5 then
			castHandled[castBarID] = 1305867
			activeCastHandled = 1305867
			self:GeodePulse(0)
		else
			transitionCheckTimer = self:ScheduleTimer(function() self:CheckStageTransition() end, 2.2)
		end
	else
		if now - stageStartTime < 25.5 then
			castHandled[castBarID] = 1322304
			activeCastHandled = 1322304
			self:CrystalBreaker(0)
		else
			transitionCheckTimer = self:ScheduleTimer(function() self:CheckStageTransition() end, 1.35)
		end
	end
end

function mod:CheckStageTransition()
	transitionCheckTimer = nil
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
	local elapsed = GetTime() - activeCastStart
	if self:GetStage() == 1 then
		activeCastHandled = 1304518
		for cbID in pairs(activeCastUnits) do
			castHandled[cbID] = 1304518
		end
		self:AmethystAttunement(elapsed)
	else
		activeCastHandled = 1305127
		for cbID in pairs(activeCastUnits) do
			castHandled[cbID] = 1305127
		end
		self:AmethystExpulsion(elapsed)
	end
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
		if castDuration >= 2.2 then
			if self:GetStage() == 1 then
				self:AmethystAttunement(castDuration)
			else
				self:AmethystExpulsion(castDuration)
			end
		elseif castDuration >= 1.5 then
			if self:GetStage() == 2 then
				self:SetStage(1)
				stageStartTime = now - 9.7
			end
			if prevGeodePulse == 0 or now - prevGeodePulse > 8 then
				self:GeodePulse(castDuration)
			end
		elseif castDuration >= 0.7 then
			if self:GetStage() == 1 then
				self:SetStage(2)
				stageStartTime = now - 9.7
			end
			if prevCrystalBreaker == 0 or now - prevCrystalBreaker > 6 then
				self:CrystalBreaker(castDuration)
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

function mod:GeodePulse(offset)
	offset = offset or 0
	local now = GetTime()
	if prevGeodePulse > 0 and now - prevGeodePulse < 8 then return end
	prevGeodePulse = now - offset

	local rename = self:GetRename(1305867)
	local msg = CL.count:format(rename, geodePulseCount)
	self:StopBar(msg)
	self:Message(1305867, "orange", msg)
	local remaining = 1.9 - offset
	if remaining > 0.3 then
		self:CastBar(1305867, remaining, msg)
		activeCastBarMsg = msg
	end
	geodePulseCount = geodePulseCount + 1
	local nextText = CL.count:format(rename, geodePulseCount)
	self:CDBar(1305867, {12.1 - offset, nil, 10}, nextText)
	self:PlaySound(1305867, "alert")
end

function mod:AmethystAttunement(offset)
	offset = offset or 0
	local now = GetTime()
	if prevAttunement > 0 and now - prevAttunement < 40 then return end
	prevAttunement = now - offset
	stageStartTime = prevAttunement
	self:SetStage(2)

	self:StopBar(CL.count:format(self:GetRename(1305867), geodePulseCount))

	local rename = self:GetRename(1304518)
	local msg = CL.count:format(rename, attunementCount)
	self:StopBar(msg)
	self:Message(1304518, "cyan", msg)
	local remaining = 3 - offset
	if remaining > 0.3 then
		self:CastBar(1304518, remaining, msg)
		activeCastBarMsg = msg
	end
	attunementCount = attunementCount + 1

	local nextBreakerText = CL.count:format(self:GetRename(1322304), crystalBreakerCount)
	self:CDBar(1322304, {9.3 - offset, nil, 10}, nextBreakerText)
	local nextExpulsionText = CL.count:format(self:GetRename(1305127), expulsionCount)
	local nextExpulsion = prevExpulsion > 0 and math.max(27.9 - offset, (prevExpulsion + 60.5) - now) or math.max(27.9 - offset, (pullTime + 60.2) - now)
	self:CDBar(1305127, nextExpulsion, nextExpulsionText)
	self:PlaySound(1304518, "long")
end

function mod:CrystalBreaker(offset)
	offset = offset or 0
	local now = GetTime()
	if prevCrystalBreaker > 0 and now - prevCrystalBreaker < 6 then return end
	prevCrystalBreaker = now - offset

	local rename = self:GetRename(1322304)
	local msg = CL.count:format(rename, crystalBreakerCount)
	self:StopBar(msg)
	self:Message(1322304, "purple", msg)
	local remaining = 1 - offset
	if remaining > 0.3 then
		self:CastBar(1322304, remaining, msg)
		activeCastBarMsg = msg
	end
	crystalBreakerCount = crystalBreakerCount + 1
	local nextText = CL.count:format(rename, crystalBreakerCount)
	self:CDBar(1322304, {9.7 - offset, nil, 10}, nextText)
	self:PlaySound(1322304, "warning")
end

function mod:AmethystExpulsion(offset)
	offset = offset or 0
	local now = GetTime()
	if prevExpulsion > 0 and now - prevExpulsion < 40 then return end
	prevExpulsion = now - offset
	stageStartTime = prevExpulsion
	self:SetStage(1)

	self:StopBar(CL.count:format(self:GetRename(1322304), crystalBreakerCount))

	local rename = self:GetRename(1305127)
	local msg = CL.count:format(rename, expulsionCount)
	self:StopBar(msg)
	self:Message(1305127, "cyan", msg)
	local remaining = 3 - offset
	if remaining > 0.3 then
		self:CastBar(1305127, remaining, msg)
		activeCastBarMsg = msg
	end
	expulsionCount = expulsionCount + 1

	local nextGeodeText = CL.count:format(self:GetRename(1305867), geodePulseCount)
	self:CDBar(1305867, {9.3 - offset, nil, 10}, nextGeodeText)
	local nextAttunementText = CL.count:format(self:GetRename(1304518), attunementCount)
	local nextAttunement = prevAttunement > 0 and math.max(28.8 - offset, (prevAttunement + 60.5) - now) or (30.3 - offset)
	self:CDBar(1304518, nextAttunement, nextAttunementText)
	self:PlaySound(1305127, "long")
end

end
FT.embedded.BigWigs:Add("BigWigs_Forever", Component, "BigWigs_Forever/TheBarrowDeeps/Amethrax.lua")
