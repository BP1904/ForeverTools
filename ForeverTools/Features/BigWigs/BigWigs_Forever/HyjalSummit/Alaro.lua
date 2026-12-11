-- Local adaptation; see ../NOTICE.txt.
local _, FT = ...
local function Component(...)
--------------------------------------------------------------------------------
-- Module Declaration
--

local mod, CL = BigWigs:NewBoss("The Restoration of Ala'ro", 2981)
if not mod then return end
mod:RegisterEnableMob(253861, 250073, 254160, 254161) -- Elder Minderel, Ala'ro, Huntress Aelandra, Huntress Sylandris
mod:SetEncounterID(3342)
mod:SetAllowWin(true)
mod:SetStage(1)

--------------------------------------------------------------------------------
-- Locals
--

local castCollector = {}
local castHandled = {}
local lunarRageCheckTimers = {}
local activeStage2CastStart = nil
local activeStage2CastUnits = {}
local activeStage2CastHandled = nil
local activeStage2CastBarMsg = nil
local pullTime = 0
local sentinelWaveCount = 1
local bigAddWaveCount = 1
local debilitateCount = 1
local lucentBeamCount = 1
local lunarRageCount = 1
local crystallizeCount = 1
local cycloneCount = 1
local prismaticAfflictionCount = 1
local prevLucentBeam = 0
local prevLunarRage = 0
local prevLunarRageChannel = 0
local prevCyclone = 0
local prevCycloneWasFallback = false
local prevPrismaticAffliction = 0
local prevPrismaticBeforeCast = nil
local activePrismaticNextBarMsg = nil
local nextCrystallizeTime = 0
local debilitateTimer = nil
local lucentBeamTimer = nil
local cycloneTimer = nil
local stage2CheckTimer = nil

--------------------------------------------------------------------------------
-- Localization
--

local L = mod:SetDefaultLocale({
	bossName = "The Restoration of Ala'ro",
})
mod.displayName = L.bossName

--------------------------------------------------------------------------------
-- Renames
--

mod:SetRenames({
	["stages"] = {CL.stage:format(2), original = false, notes = {CL.stage:format(2)}}, -- Stages
	["adds"] = {CL.small_adds, CL.big_add, original = false, notes = {CL.small_adds, CL.big_add}}, -- Adds
	[1288490] = {CL.beams}, -- Lucent Beam (Beams)
	[1306794] = {1306794}, -- Lunar Rage
	[1307882] = {1307882}, -- Debilitate
	[1293889] = {1293889}, -- Crystallize
	[1289916] = {CL.tornadoes}, -- Cyclone (Tornadoes)
	[1286043] = {CL.dispels}, -- Prismatic Affliction (Dispels)
})

--------------------------------------------------------------------------------
-- Options
--

mod:SetAuraData({
	{1300821, soundOnApplied = "alarm", soundOnAppliedDose = "alarm", dispel = "magic"}, -- Lucent Beam
	{1288558, soundOnApplied = "warning", dispel = "curse"}, -- Enfeeble
	{1290040, soundOnApplied = "none", note = CL.postDebuffNote:format(mod:SpellName(1288558))}, -- Enfeeble (Post-Expiration)
	{1288559, soundOnApplied = "warning", dispel = "poison"}, -- Bloom
	{1288560, soundOnApplied = "warning", dispel = "disease", mechanic = "snared"}, -- Wither
	{1289941, soundOnApplied = "alarm", mechanic = "stunned", note = CL.debuffHitByCastNote:format(mod:SpellName(1289916))}, -- Cyclonic Winds
	{1288561, soundOnApplied = "warning", note = CL.tank_debuff}, -- Faerie Fire (Elder Minderel)
	{1289452, soundOnApplied = "info", dispel = "magic"}, -- Faerie Fire (Druid of the Talon)
	{1331079, soundOnApplied = "none"}, -- Moonfire
})

function mod:GetOptions()
	return {
		"stages",
		"adds",
		-- Stage 1
		{1288490, "CASTBAR"}, -- Lucent Beam
		{1306794, "CASTBAR"}, -- Lunar Rage
		1307882, -- Debilitate
		-- Stage 2
		{1293889, "CASTBAR"}, -- Crystallize
		{1289916, "CASTBAR"}, -- Cyclone
		{1286043, "CASTBAR"}, -- Prismatic Affliction
	}, {
		[1288490] = CL.stage:format(1),
		[1293889] = CL.stage:format(2),
	}
end

--------------------------------------------------------------------------------
-- Initialization
--

function mod:OnEncounterStart()
	castCollector = {}
	castHandled = {}
	lunarRageCheckTimers = {}
	activeStage2CastStart = nil
	activeStage2CastUnits = {}
	activeStage2CastHandled = nil
	activeStage2CastBarMsg = nil
	pullTime = GetTime()
	sentinelWaveCount = 1
	bigAddWaveCount = 1
	debilitateCount = 1
	lucentBeamCount = 1
	lunarRageCount = 1
	crystallizeCount = 1
	cycloneCount = 1
	prismaticAfflictionCount = 1
	prevLucentBeam = 0
	prevLunarRage = 0
	prevLunarRageChannel = 0
	prevCyclone = 0
	prevCycloneWasFallback = false
	prevPrismaticAffliction = 0
	prevPrismaticBeforeCast = nil
	activePrismaticNextBarMsg = nil
	nextCrystallizeTime = 0
	debilitateTimer = nil
	lucentBeamTimer = nil
	cycloneTimer = nil
	stage2CheckTimer = nil

	self:SetStage(1)

	local smallAddsText = CL.count:format(self:GetRename("adds", 1), sentinelWaveCount)
	local bigAddText = CL.count:format(self:GetRename("adds", 2), bigAddWaveCount)
	local debilitateText = CL.count:format(self:GetRename(1307882), debilitateCount)
	local lucentBeamText = CL.count:format(self:GetRename(1288490), lucentBeamCount)

	self:Bar("adds", 20, smallAddsText, 1315286)
	self:Bar(1307882, 35, debilitateText) -- Debilitate
	self:Bar("adds", 60, bigAddText, 1331089)
	self:Bar(1288490, 15.5, lucentBeamText) -- Lucent Beam

	self:ScheduleTimer(function() self:SentinelWave() end, 20)
	debilitateTimer = self:ScheduleTimer(function() self:Debilitate() end, 35)
	self:ScheduleTimer(function() self:BigAddWave() end, 60)
	lucentBeamTimer = self:ScheduleTimer(function() self:LucentBeam(2.0, true) end, 18.0)

	self:RegisterEvent("UNIT_SPELLCAST_START")
	self:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
	self:RegisterEvent("UNIT_SPELLCAST_STOP")
	self:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")
	self:RegisterEvent("UNIT_SPELLCAST_CHANNEL_START")
	self:RegisterEvent("CHAT_MSG_MONSTER_YELL")
end

--------------------------------------------------------------------------------
-- Event Handlers
--

local function clearCastEntry(castBarID)
	if not castBarID then return end
	if lunarRageCheckTimers[castBarID] then
		mod:CancelTimer(lunarRageCheckTimers[castBarID])
		lunarRageCheckTimers[castBarID] = nil
	end
	local castStart = castCollector[castBarID]
	castCollector[castBarID] = nil
	castHandled[castBarID] = nil
	if activeStage2CastUnits[castBarID] or (castStart and activeStage2CastStart == castStart) then
		if stage2CheckTimer then
			mod:CancelTimer(stage2CheckTimer)
			stage2CheckTimer = nil
		end
		if activeStage2CastBarMsg then
			mod:StopCastBar(activeStage2CastBarMsg)
			activeStage2CastBarMsg = nil
		end
		if activeStage2CastHandled == 1286043 and prevPrismaticBeforeCast then
			if activePrismaticNextBarMsg then
				mod:StopBar(activePrismaticNextBarMsg)
				activePrismaticNextBarMsg = nil
			end
			prevPrismaticAffliction = prevPrismaticBeforeCast
			prevPrismaticBeforeCast = nil
			prismaticAfflictionCount = prismaticAfflictionCount - 1
		end
		for cbID in pairs(activeStage2CastUnits) do
			castCollector[cbID] = nil
			castHandled[cbID] = nil
		end
		activeStage2CastStart = nil
		activeStage2CastUnits = {}
		activeStage2CastHandled = nil
	end
end

function mod:CHAT_MSG_MONSTER_YELL()
	if self:GetStage() ~= 1 then return end
	if GetTime() - pullTime < 10 then return end
	self:Stage2()
end

function mod:UNIT_SPELLCAST_START(_, unit, castGUID, _, castBarID)
	if not castBarID or castCollector[castBarID] or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end

	local now = GetTime()
	if self:GetStage() == 1 then
		if not castGUID then return end
		castCollector[castBarID] = now
		local elapsed = now - pullTime
		if now - prevLucentBeam < 0.5 then return end
		if lucentBeamCount == 1 and elapsed >= 13 and elapsed < 20 then
			castHandled[castBarID] = 1288490
			self:LucentBeam(0, false)
		else
			lunarRageCheckTimers[castBarID] = self:ScheduleTimer(function() self:CheckLunarRageCast(castBarID, unit) end, 1.4)
		end
	else
		if not castGUID then
			if activeStage2CastStart and now - activeStage2CastStart < 2.5 then
				castCollector[castBarID] = activeStage2CastStart
				castHandled[castBarID] = activeStage2CastHandled
				activeStage2CastUnits[castBarID] = unit
			end
			return
		end
		if activeStage2CastStart and now - activeStage2CastStart < 1 then
			castCollector[castBarID] = activeStage2CastStart
			castHandled[castBarID] = activeStage2CastHandled
			activeStage2CastUnits[castBarID] = unit
			return
		end
		local staleCastBarID = next(activeStage2CastUnits)
		if staleCastBarID then
			activeStage2CastBarMsg = nil
			prevPrismaticBeforeCast = nil
			activePrismaticNextBarMsg = nil
			clearCastEntry(staleCastBarID)
		end
		activeStage2CastStart = now
		activeStage2CastUnits = { [castBarID] = unit }
		activeStage2CastHandled = nil
		castCollector[castBarID] = now
		stage2CheckTimer = self:ScheduleTimer(function() self:CheckStage2Cast() end, 0.6)
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED(_, unit, _, _, castBarID)
	if not castBarID or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end

	local castStart = castCollector[castBarID]
	if not castStart then return end
	local handled = castHandled[castBarID]
	if activeStage2CastUnits[castBarID] or activeStage2CastStart == castStart then
		activeStage2CastBarMsg = nil
		prevPrismaticBeforeCast = nil
		activePrismaticNextBarMsg = nil
	end
	clearCastEntry(castBarID)
	if handled then return end

	local now = GetTime()
	local castDuration = now - castStart
	if self:GetStage() == 1 then
		if castDuration >= 0.7 and castDuration < 1.3 then -- Lucent Beam (1.0s)
			if now - prevLucentBeam > 3 then
				self:LucentBeam(castDuration, false)
			end
		elseif castDuration >= 4.0 and castDuration < 6.0 then -- Lunar Rage (5.0s)
			if now - prevLunarRage > 3 then
				self:LunarRage(castDuration)
			end
		end
	else
		if castDuration >= 1.7 and castDuration < 2.3 then -- Cyclone (drops target) or Prismatic Affliction (2.0s)
			if not UnitExists(unit.."target") then
				if now - prevCyclone > 15 or prevCycloneWasFallback then
					self:Cyclone(castDuration, false)
				end
			else
				if now - prevPrismaticAffliction > 15 then
					self:PrismaticAffliction(castDuration)
				end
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

function mod:UNIT_SPELLCAST_CHANNEL_START(_, unit)
	if self:GetStage() ~= 1 or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end

	local now = GetTime()
	local sinceLunarRage = now - prevLunarRage
	if sinceLunarRage > 20 then
		self:LunarRage(5.0)
		sinceLunarRage = 5.0
	end
	if sinceLunarRage >= 4.0 and sinceLunarRage <= 6.5 and now - prevLunarRageChannel > 3 then
		prevLunarRageChannel = now
		local msg = CL.count:format(self:GetRename(1306794), lunarRageCount - 1)
		self:CastBar(1306794, 15, msg)
	end
end

function mod:SentinelWave()
	local msg = CL.count:format(self:GetRename("adds", 1), sentinelWaveCount)
	self:StopBar(msg)
	sentinelWaveCount = sentinelWaveCount + 1
	local nextText = CL.count:format(self:GetRename("adds", 1), sentinelWaveCount)
	self:Bar("adds", 20, nextText, 1315286)
	self:ScheduleTimer(function() self:SentinelWave() end, 20)
end

function mod:BigAddWave()
	local msg = CL.count:format(self:GetRename("adds", 2), bigAddWaveCount)
	self:StopBar(msg)
	self:Message("adds", "yellow", msg, 1331089)
	bigAddWaveCount = bigAddWaveCount + 1
	local nextText = CL.count:format(self:GetRename("adds", 2), bigAddWaveCount)
	self:Bar("adds", 60, nextText, 1331089)
	self:ScheduleTimer(function() self:BigAddWave() end, 60)
	self:PlaySound("adds", "info")
end

function mod:Debilitate()
	if self:GetStage() ~= 1 then return end
	local msg = CL.count:format(self:GetRename(1307882), debilitateCount)
	self:StopBar(msg)
	self:Message(1307882, "orange", msg)
	debilitateCount = debilitateCount + 1
	local nextText = CL.count:format(self:GetRename(1307882), debilitateCount)
	self:Bar(1307882, 30, nextText)
	debilitateTimer = self:ScheduleTimer(function() self:Debilitate() end, 30)
	self:PlaySound(1307882, "alert")
end

function mod:CheckLunarRageCast(castBarID, unit)
	lunarRageCheckTimers[castBarID] = nil
	local castStart = castCollector[castBarID]
	if not castStart or castHandled[castBarID] or self:GetStage() ~= 1 then return end
	local _, _, _, _, _, _, _, _, _, currentCastBarID = UnitCastingInfo(unit)
	if currentCastBarID ~= castBarID then
		clearCastEntry(castBarID)
		return
	end
	castHandled[castBarID] = 1306794
	local now = GetTime()
	self:LunarRage(now - castStart)
end

function mod:CheckStage2Cast()
	stage2CheckTimer = nil
	if not activeStage2CastStart or activeStage2CastHandled or self:GetStage() ~= 2 then return end
	local activeUnit = nil
	for cbID, unit in pairs(activeStage2CastUnits) do
		local _, _, _, _, _, _, _, _, _, currentCastBarID = UnitCastingInfo(unit)
		if currentCastBarID == cbID then
			activeUnit = unit
			break
		else
			activeStage2CastUnits[cbID] = nil
			castCollector[cbID] = nil
			castHandled[cbID] = nil
		end
	end
	if not activeUnit then
		activeStage2CastStart = nil
		activeStage2CastHandled = nil
		activeStage2CastUnits = {}
		return
	end
	local elapsed = GetTime() - activeStage2CastStart
	if not UnitExists(activeUnit .. "target") then
		activeStage2CastHandled = 1289916
		for cbID in pairs(activeStage2CastUnits) do
			castHandled[cbID] = activeStage2CastHandled
		end
		self:Cyclone(elapsed, false)
	else
		activeStage2CastHandled = 1286043
		for cbID in pairs(activeStage2CastUnits) do
			castHandled[cbID] = activeStage2CastHandled
		end
		self:PrismaticAffliction(elapsed)
	end
end

function mod:LucentBeam(elapsedCast, isFallback)
	elapsedCast = elapsedCast or 0
	if lucentBeamTimer then
		self:CancelTimer(lucentBeamTimer)
		lucentBeamTimer = nil
	end
	local now = GetTime()
	if now - prevLucentBeam < 3 then return end
	prevLucentBeam = now - elapsedCast

	local msg = CL.count:format(self:GetRename(1288490), lucentBeamCount)
	self:StopBar(msg)
	self:Message(1288490, "orange", msg)
	if not isFallback and elapsedCast < 0.8 then
		self:CastBar(1288490, 1.0 - elapsedCast, msg)
	end
	lucentBeamCount = lucentBeamCount + 1
	local nextText = CL.count:format(self:GetRename(1288490), lucentBeamCount)
	self:CDBar(1288490, {31.1 - elapsedCast, nil, 10}, nextText)
	self:PlaySound(1288490, "alert")
end

function mod:LunarRage(elapsedCast)
	elapsedCast = elapsedCast or 0
	local now = GetTime()
	if now - prevLunarRage < 3 then return end
	prevLunarRage = now - elapsedCast

	local msg = CL.count:format(self:GetRename(1306794), lunarRageCount)
	self:Message(1306794, "red", msg)
	if elapsedCast < 4.5 then
		self:CastBar(1306794, 5.0 - elapsedCast, msg)
	end
	lunarRageCount = lunarRageCount + 1
	self:PlaySound(1306794, "warning")
end

function mod:Stage2()
	if self:GetStage() == 2 then return end
	self:SetStage(2)
	self:UnregisterEvent("CHAT_MSG_MONSTER_YELL")
	self:UnregisterEvent("UNIT_SPELLCAST_CHANNEL_START")

	if debilitateTimer then
		self:CancelTimer(debilitateTimer)
		debilitateTimer = nil
	end
	if lucentBeamTimer then
		self:CancelTimer(lucentBeamTimer)
		lucentBeamTimer = nil
	end
	for _, timer in pairs(lunarRageCheckTimers) do
		self:CancelTimer(timer)
	end
	lunarRageCheckTimers = {}
	castCollector = {}
	castHandled = {}
	activeStage2CastStart = nil
	activeStage2CastUnits = {}
	activeStage2CastHandled = nil
	activeStage2CastBarMsg = nil
	prevPrismaticBeforeCast = nil
	activePrismaticNextBarMsg = nil
	prevCycloneWasFallback = false
	stage2CheckTimer = nil

	local lucentBeamText = CL.count:format(self:GetRename(1288490), lucentBeamCount)
	local debilitateText = CL.count:format(self:GetRename(1307882), debilitateCount)
	self:StopBar(lucentBeamText)
	self:StopBar(debilitateText)

	local now = GetTime()
	local stageText = self:GetRename("stages", 1)
	self:Message("stages", "cyan", stageText, false)
	self:PlaySound("stages", "long")

	local crystallizeText = CL.count:format(self:GetRename(1293889), crystallizeCount)
	local cycloneText = CL.count:format(self:GetRename(1289916), cycloneCount)

	nextCrystallizeTime = now + 3.6
	self:Bar(1293889, 3.6, crystallizeText) -- Crystallize
	self:ScheduleTimer(function() self:Crystallize() end, 3.6)

	self:Bar(1289916, 13.6, cycloneText) -- Cyclone
	cycloneTimer = self:ScheduleTimer(function() self:Cyclone(2.4, true) end, 16.0)
end

function mod:Crystallize()
	local msg = CL.count:format(self:GetRename(1293889), crystallizeCount)
	self:StopBar(msg)
	self:Message(1293889, "cyan", msg)
	self:CastBar(1293889, 10, msg)

	local nextDelay = crystallizeCount == 1 and 41.4 or 45.0
	crystallizeCount = crystallizeCount + 1
	local nextText = CL.count:format(self:GetRename(1293889), crystallizeCount)
	nextCrystallizeTime = GetTime() + nextDelay
	self:Bar(1293889, nextDelay, nextText)
	self:ScheduleTimer(function() self:Crystallize() end, nextDelay)
	self:PlaySound(1293889, "info")
end

function mod:Cyclone(elapsedCast, isFallback)
	elapsedCast = elapsedCast or 0
	if cycloneTimer then
		self:CancelTimer(cycloneTimer)
		cycloneTimer = nil
	end
	local now = GetTime()
	local isResync = now - prevCyclone < 15
	if isResync and (isFallback or not prevCycloneWasFallback) then return end
	prevCyclone = now - elapsedCast
	prevCycloneWasFallback = isFallback and true or false

	local msg = CL.count:format(self:GetRename(1289916), isResync and (cycloneCount - 1) or cycloneCount)
	if not isResync then
		self:StopBar(msg)
		self:Message(1289916, "yellow", msg)
		cycloneCount = cycloneCount + 1
	end
	if not isFallback and elapsedCast < 1.8 then
		activeStage2CastBarMsg = msg
		self:CastBar(1289916, 2.0 - elapsedCast, msg)
	end
	local nextText = CL.count:format(self:GetRename(1289916), cycloneCount)
	local targetTime = prevCyclone + 23.0
	local barDuration = 22.1 - elapsedCast
	if nextCrystallizeTime > 0 and targetTime >= nextCrystallizeTime - 0.5 and targetTime <= nextCrystallizeTime + 10.2 then
		targetTime = nextCrystallizeTime + 10.6
		barDuration = targetTime - now
	end
	self:CDBar(1289916, barDuration, nextText)
	cycloneTimer = self:ScheduleTimer(function() self:Cyclone(3.5, true) end, (targetTime - now) + 3.5)
	if not isResync then
		self:PlaySound(1289916, "warning")
	end
end

function mod:PrismaticAffliction(elapsedCast)
	elapsedCast = elapsedCast or 0
	local now = GetTime()
	if now - prevPrismaticAffliction < 15 then return end
	local savedPrev = prevPrismaticAffliction
	prevPrismaticAffliction = now - elapsedCast

	local msg = CL.count:format(self:GetRename(1286043), prismaticAfflictionCount)
	self:StopBar(msg)
	self:Message(1286043, "red", msg)
	prismaticAfflictionCount = prismaticAfflictionCount + 1
	local nextText = CL.count:format(self:GetRename(1286043), prismaticAfflictionCount)
	local targetTime = prevPrismaticAffliction + 47.3
	local barDuration = 47.3 - elapsedCast
	if nextCrystallizeTime > 0 then
		local checkCrystallize = nextCrystallizeTime
		if targetTime > checkCrystallize + 10.2 then
			checkCrystallize = checkCrystallize + 45.0
		end
		if targetTime >= checkCrystallize - 0.5 and targetTime <= checkCrystallize + 10.2 then
			targetTime = checkCrystallize + 10.6
			barDuration = targetTime - now
		end
	end
	self:Bar(1286043, barDuration, nextText)
	if elapsedCast < 1.8 then
		prevPrismaticBeforeCast = savedPrev
		activeStage2CastBarMsg = msg
		activePrismaticNextBarMsg = nextText
		self:CastBar(1286043, 2.0 - elapsedCast, msg)
	end
	self:PlaySound(1286043, "alarm")
end

end
FT.embedded.BigWigs:Add("BigWigs_Forever", Component, "BigWigs_Forever/HyjalSummit/Alaro.lua")
