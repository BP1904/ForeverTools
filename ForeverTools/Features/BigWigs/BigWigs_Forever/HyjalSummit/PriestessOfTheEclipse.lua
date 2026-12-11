-- Local adaptation; see ../NOTICE.txt.
local _, FT = ...
local function Component(...)
--------------------------------------------------------------------------------
-- Module Declaration
--

local mod, CL = BigWigs:NewBoss("Priestess of the Eclipse", 2981)
if not mod then return end
mod:RegisterEnableMob(249787) -- Anara Chillwind
mod:SetEncounterID(3341)
mod:SetAllowWin(true)
mod:SetStage(1)

--------------------------------------------------------------------------------
-- Locals
--

local castCollector = {}
local castHandled = {}
local activeCastStart = nil
local activeCastHandled = nil
local prevLunarMarkWasFallback = false
local prevLunarFireWasFallback = false
local prevStarfallWasFallback = false
local prevUmbralMarkWasFallback = false
local prevUmbralFireWasFallback = false
local stage1StartTime = 0
local stage2StartTime = 0
local lunarMarkCount = 1
local lunarFireCount = 1
local starfallCount = 1
local astralBulwarkCount = 1
local lunarCascadeCount = 1
local umbralMarkCount = 1
local umbralFireCount = 1
local singularityCount = 1
local lunarMarkInStage = 0
local lunarFireInStage = 0
local starfallInStage = 0
local astralBulwarkInStage = 0
local lunarCascadeInStage = 0
local umbralMarkInStage = 0
local umbralFireInStage = 0
local prevLunarMark = 0
local prevLunarFire = 0
local prevStarfall = 0
local prevAstralBulwark = 0
local prevLunarCascade = 0
local prevUmbralMark = 0
local prevUmbralFire = 0
local prevSingularity = 0
local lunarMarkTimer = nil
local lunarFireTimer = nil
local starfallTimer = nil
local astralBulwarkTimer = nil
local lunarCascadeTimer = nil
local stage2Timer = nil
local umbralMarkTimer = nil
local umbralFireTimer = nil
local singularityTimer = nil
local stage1Timer = nil

--------------------------------------------------------------------------------
-- Localization
--

local L = mod:SetDefaultLocale({
	bossName = "Priestess of the Eclipse",
})
mod.displayName = L.bossName

--------------------------------------------------------------------------------
-- Renames
--

mod:SetRenames({
	["stages"] = {CL.stage:format(1), CL.stage:format(2), original = false, notes = {CL.stage:format(1), CL.stage:format(2)}}, -- Stages
	[1271351] = {CL.marks}, -- Lunar Mark (Marks)
	[1270650] = {CL.tank_bomb}, -- Lunar Fire (Tank Bomb)
	[1286114] = {1286114}, -- Starfall
	[1271632] = {1271632}, -- Astral Bulwark
	[1288388] = {CL.knockbacks}, -- Lunar Cascade (Knockbacks)
	[1271352] = {CL.marks}, -- Umbral Mark (Marks)
	[1270651] = {CL.tank_bomb}, -- Umbral Fire (Tank Bomb)
	[1293989] = {CL.pull_in}, -- Singularity (Pull In)
})

--------------------------------------------------------------------------------
-- Options
--

mod:SetAuraData({
	{1271351, soundOnApplied = "warning", dispel = "magic"}, -- Lunar Mark
	{1271352, soundOnApplied = "warning", dispel = "magic"}, -- Umbral Mark
	{1270650, soundOnApplied = "warning", dispel = "magic", note = CL.tank_debuff}, -- Lunar Fire
	{1270651, soundOnApplied = "warning", dispel = "magic", note = CL.tank_debuff}, -- Umbral Fire
	{1271414, soundOnApplied = "underyou", soundOnAppliedDose = "none", mechanic = "snared"}, -- Collapsing Star
	{1294914, soundOnApplied = "underyou", soundOnAppliedDose = "none"}, -- Umbral Collapse
	{1293991, soundOnApplied = "alarm"}, -- Singularity
})

function mod:GetOptions()
	return {
		"stages",
		-- Stage 1
		1271351, -- Lunar Mark
		{1270650, "TANK_HEALER"}, -- Lunar Fire
		{1286114, "CASTBAR"}, -- Starfall
		{1271632, "CASTBAR"}, -- Astral Bulwark
		{1288388, "CASTBAR"}, -- Lunar Cascade
		-- Stage 2
		1271352, -- Umbral Mark
		{1270651, "TANK_HEALER"}, -- Umbral Fire
		{1293989, "CASTBAR"}, -- Singularity
	}, {
		[1271351] = CL.stage:format(1),
		[1271352] = CL.stage:format(2),
	}
end

--------------------------------------------------------------------------------
-- Initialization
--

local function startStage1Timers(offset)
	local lunarMarkText = CL.count:format(mod:GetRename(1271351), lunarMarkCount)
	local lunarFireText = CL.count:format(mod:GetRename(1270650), lunarFireCount)
	local starfallText = CL.count:format(mod:GetRename(1286114), starfallCount)
	local astralBulwarkText = CL.count:format(mod:GetRename(1271632), astralBulwarkCount)

	mod:Bar(1271351, 5.9 - offset, lunarMarkText) -- Lunar Mark
	mod:Bar(1270650, 10.8 - offset, lunarFireText) -- Lunar Fire
	mod:Bar(1286114, 15.6 - offset, starfallText) -- Starfall
	mod:Bar(1271632, 60.6 - offset, astralBulwarkText) -- Astral Bulwark

	lunarMarkTimer = mod:ScheduleTimer(function() mod:LunarMark(1.5, true) end, 7.4 - offset)
	lunarFireTimer = mod:ScheduleTimer(function() mod:LunarFire(1.5, true) end, 12.3 - offset)
	starfallTimer = mod:ScheduleTimer(function() mod:Starfall(1.5, true) end, 17.1 - offset)
	astralBulwarkTimer = mod:ScheduleTimer(function() mod:AstralBulwark(1.5) end, 62.1 - offset)
end

function mod:OnEncounterStart()
	castCollector = {}
	castHandled = {}
	activeCastStart = nil
	activeCastHandled = nil
	stage1StartTime = GetTime()
	stage2StartTime = 0
	lunarMarkCount = 1
	lunarFireCount = 1
	starfallCount = 1
	astralBulwarkCount = 1
	lunarCascadeCount = 1
	umbralMarkCount = 1
	umbralFireCount = 1
	singularityCount = 1
	lunarMarkInStage = 0
	lunarFireInStage = 0
	starfallInStage = 0
	astralBulwarkInStage = 0
	lunarCascadeInStage = 0
	umbralMarkInStage = 0
	umbralFireInStage = 0
	prevLunarMark = 0
	prevLunarFire = 0
	prevStarfall = 0
	prevAstralBulwark = 0
	prevLunarCascade = 0
	prevUmbralMark = 0
	prevUmbralFire = 0
	prevSingularity = 0
	prevLunarMarkWasFallback = false
	prevLunarFireWasFallback = false
	prevStarfallWasFallback = false
	prevUmbralMarkWasFallback = false
	prevUmbralFireWasFallback = false
	lunarMarkTimer = nil
	lunarFireTimer = nil
	starfallTimer = nil
	astralBulwarkTimer = nil
	lunarCascadeTimer = nil
	stage2Timer = nil
	umbralMarkTimer = nil
	umbralFireTimer = nil
	singularityTimer = nil
	stage1Timer = nil
	self:SetStage(1)

	startStage1Timers(0)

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
	if castStart and activeCastStart == castStart then
		activeCastStart = nil
		activeCastHandled = nil
	end
end

function mod:UNIT_SPELLCAST_START(_, unit, castGUID, _, castBarID)
	if not castBarID or castCollector[castBarID] or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end

	local now = GetTime()
	if not castGUID then
		if activeCastStart and now - activeCastStart < 3.0 then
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

	local elapsed = now - stage1StartTime
	if self:GetStage() == 1 then
		if lunarMarkInStage == 0 and elapsed >= 3.5 and elapsed < 8.5 then
			activeCastHandled = 1271351
			castHandled[castBarID] = 1271351
			self:LunarMark(0)
		elseif lunarFireInStage == 0 and elapsed >= 8.5 and elapsed < 13.5 then
			activeCastHandled = 1270650
			castHandled[castBarID] = 1270650
			self:LunarFire(0)
		elseif starfallInStage == 0 and elapsed >= 13.5 and elapsed < 20 then
			activeCastHandled = 1286114
			castHandled[castBarID] = 1286114
			self:Starfall(0)
		elseif lunarMarkInStage == 1 and elapsed >= 24 and elapsed < 31 then
			activeCastHandled = 1271351
			castHandled[castBarID] = 1271351
			self:LunarMark(0)
		elseif starfallInStage == 1 and elapsed >= 31 and elapsed < 38 then
			activeCastHandled = 1286114
			castHandled[castBarID] = 1286114
			self:Starfall(0)
		elseif lunarFireInStage == 1 and elapsed >= 39 and elapsed < 46 then
			activeCastHandled = 1270650
			castHandled[castBarID] = 1270650
			self:LunarFire(0)
		elseif lunarMarkInStage == 2 and now - prevLunarMark >= 19.5 and now - prevLunarMark < 24 and now - prevStarfall < 17.5 then
			activeCastHandled = 1271351
			castHandled[castBarID] = 1271351
			self:LunarMark(0)
		elseif starfallInStage == 2 and now - prevStarfall >= 17.5 and now - prevStarfall < 21 then
			activeCastHandled = 1286114
			castHandled[castBarID] = 1286114
			self:Starfall(0)
		elseif astralBulwarkInStage == 0 and elapsed >= 57 and elapsed < 63 then
			activeCastHandled = 1271632
			castHandled[castBarID] = 1271632
			self:AstralBulwark(0)
		elseif lunarCascadeInStage == 0 and astralBulwarkInStage == 1 and now - prevAstralBulwark >= 2.5 and now - prevAstralBulwark < 6 then
			activeCastHandled = 1288388
			castHandled[castBarID] = 1288388
			self:LunarCascade(0)
		elseif prevLunarMarkWasFallback and lunarMarkInStage < 3 and now - prevLunarMark < 3.5 then
			activeCastHandled = 1271351
			castHandled[castBarID] = 1271351
			prevLunarMark = now
			prevLunarMarkWasFallback = false
			if lunarMarkTimer then
				self:CancelTimer(lunarMarkTimer)
				lunarMarkTimer = nil
			end
			local nextLunarMarkText = CL.count:format(self:GetRename(1271351), lunarMarkCount)
			self:Bar(1271351, 21.9, nextLunarMarkText)
			lunarMarkTimer = self:ScheduleTimer(function() self:LunarMark(1.5, true) end, 23.4)
		elseif prevLunarFireWasFallback and lunarFireInStage < 2 and now - prevLunarFire < 3.5 then
			activeCastHandled = 1270650
			castHandled[castBarID] = 1270650
			prevLunarFire = now
			prevLunarFireWasFallback = false
			if lunarFireTimer then
				self:CancelTimer(lunarFireTimer)
				lunarFireTimer = nil
			end
			local nextLunarFireText = CL.count:format(self:GetRename(1270650), lunarFireCount)
			self:Bar(1270650, 31.6, nextLunarFireText)
			lunarFireTimer = self:ScheduleTimer(function() self:LunarFire(1.5, true) end, 33.1)
		elseif prevStarfallWasFallback and starfallInStage < 3 and now - prevStarfall < 3.5 then
			activeCastHandled = 1286114
			castHandled[castBarID] = 1286114
			prevStarfall = now
			prevStarfallWasFallback = false
			if starfallTimer then
				self:CancelTimer(starfallTimer)
				starfallTimer = nil
			end
			local nextStarfallText = CL.count:format(self:GetRename(1286114), starfallCount)
			self:Bar(1286114, 18.2, nextStarfallText)
			starfallTimer = self:ScheduleTimer(function() self:Starfall(1.5, true) end, 19.7)
		end
	else
		if now - stage2StartTime >= 58 then
			activeCastHandled = 1293989
			castHandled[castBarID] = 1293989
			self:Singularity(0)
		elseif (umbralMarkInStage == 0 and now - stage2StartTime < 12) or (umbralMarkInStage == 1 and now - prevUmbralMark >= 28) then
			activeCastHandled = 1271352
			castHandled[castBarID] = 1271352
			self:UmbralMark(0)
		elseif umbralFireInStage < 2 and now - prevUmbralMark >= 7 and now - prevUmbralMark < 14 and now - prevUmbralFire > 25 then
			activeCastHandled = 1270651
			castHandled[castBarID] = 1270651
			self:UmbralFire(0)
		elseif prevUmbralMarkWasFallback and umbralMarkInStage < 2 and now - prevUmbralMark < 4 then
			activeCastHandled = 1271352
			castHandled[castBarID] = 1271352
			prevUmbralMark = now
			prevUmbralMarkWasFallback = false
			if umbralMarkTimer then
				self:CancelTimer(umbralMarkTimer)
				umbralMarkTimer = nil
			end
			local nextUmbralMarkText = CL.count:format(self:GetRename(1271352), umbralMarkCount)
			self:Bar(1271352, 31.6, nextUmbralMarkText)
			umbralMarkTimer = self:ScheduleTimer(function() self:UmbralMark(1.5, true) end, 33.1)
		elseif prevUmbralFireWasFallback and umbralFireInStage < 2 and now - prevUmbralFire < 4 then
			activeCastHandled = 1270651
			castHandled[castBarID] = 1270651
			prevUmbralFire = now
			prevUmbralFireWasFallback = false
			if umbralFireTimer then
				self:CancelTimer(umbralFireTimer)
				umbralFireTimer = nil
			end
			local nextUmbralFireText = CL.count:format(self:GetRename(1270651), umbralFireCount)
			self:Bar(1270651, 31.6, nextUmbralFireText)
			umbralFireTimer = self:ScheduleTimer(function() self:UmbralFire(1.5, true) end, 33.1)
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
	local castElapsed = castStart - stage1StartTime
	if castDuration >= 2.3 and castDuration < 2.8 then -- Starfall (2.5s)
		if now - prevStarfall > 14 then
			self:Starfall(castDuration)
		end
	elseif castDuration >= 1.8 and castDuration < 2.3 then -- Astral Bulwark or Singularity (2.0s)
		if self:GetStage() == 1 then
			if now - prevAstralBulwark > 30 then
				self:AstralBulwark(castDuration)
			end
		elseif now - prevSingularity > 30 then
			self:Singularity(castDuration)
		end
	elseif castDuration >= 1.2 and castDuration < 1.8 then -- Lunar/Umbral Mark or Fire (1.5s)
		if self:GetStage() == 1 then
			if lunarMarkInStage < 3 and now - prevLunarMark > 15 and ((lunarMarkInStage == 0 and castElapsed < 8.5) or (lunarMarkInStage == 1 and castElapsed >= 24 and castElapsed < 31) or (lunarMarkInStage == 2 and castStart - prevLunarMark >= 19.5 and castStart - prevLunarMark < 24 and castStart - prevStarfall < 17.5)) then
				self:LunarMark(castDuration)
			elseif lunarFireInStage < 2 and now - prevLunarFire > 25 and ((lunarFireInStage == 0 and castElapsed >= 8.5 and castElapsed < 13.5) or (lunarFireInStage == 1 and castElapsed >= 39 and castElapsed < 46)) then
				self:LunarFire(castDuration)
			end
		else
			if (umbralMarkInStage == 0 and castStart - stage2StartTime < 12) or (umbralMarkInStage == 1 and castStart - prevUmbralMark >= 28) then
				self:UmbralMark(castDuration)
			elseif umbralFireInStage < 2 and castStart - prevUmbralMark >= 7 and castStart - prevUmbralMark < 14 and castStart - prevUmbralFire > 25 then
				self:UmbralFire(castDuration)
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

function mod:UNIT_SPELLCAST_CHANNEL_START(_, unit, _, _, castBarID)
	if not castBarID or castCollector[castBarID] or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end

	local now = GetTime()
	castCollector[castBarID] = now

	if self:GetStage() == 1 and lunarCascadeInStage == 0 and now - stage1StartTime >= 60 and now - prevLunarCascade > 15 then
		castHandled[castBarID] = 1288388
		self:LunarCascade(1)
	end
end

function mod:UNIT_SPELLCAST_CHANNEL_STOP(_, unit, _, _, _, castBarID)
	if not castBarID or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end
	castCollector[castBarID] = nil
	castHandled[castBarID] = nil

	local now = GetTime()
	if self:GetStage() == 1 and prevLunarCascade > 0 and now - prevLunarCascade >= 8 then
		if stage2Timer then
			self:CancelTimer(stage2Timer)
		end
		stage2Timer = self:ScheduleTimer(function() self:StartStage2() end, 1.0)
	end
end

function mod:LunarMark(offset, isFallback)
	offset = offset or 0
	prevLunarMark = GetTime() - offset
	prevLunarMarkWasFallback = isFallback and true or false
	if lunarMarkTimer then
		self:CancelTimer(lunarMarkTimer)
		lunarMarkTimer = nil
	end

	local msg = CL.count:format(self:GetRename(1271351), lunarMarkCount)
	self:StopBar(msg)
	self:Message(1271351, "yellow", msg)
	lunarMarkCount = lunarMarkCount + 1
	lunarMarkInStage = lunarMarkInStage + 1
	if lunarMarkInStage < 3 then
		local nextLunarMarkText = CL.count:format(self:GetRename(1271351), lunarMarkCount)
		self:Bar(1271351, 21.9 - offset, nextLunarMarkText)
		lunarMarkTimer = self:ScheduleTimer(function() self:LunarMark(1.5, true) end, 23.4 - offset)
	end
	self:PlaySound(1271351, "alert")
end

function mod:LunarFire(offset, isFallback)
	offset = offset or 0
	prevLunarFire = GetTime() - offset
	prevLunarFireWasFallback = isFallback and true or false
	if lunarFireTimer then
		self:CancelTimer(lunarFireTimer)
		lunarFireTimer = nil
	end

	local msg = CL.count:format(self:GetRename(1270650), lunarFireCount)
	self:StopBar(msg)
	self:Message(1270650, "purple", msg)
	lunarFireCount = lunarFireCount + 1
	lunarFireInStage = lunarFireInStage + 1
	if lunarFireInStage < 2 then
		local nextLunarFireText = CL.count:format(self:GetRename(1270650), lunarFireCount)
		self:Bar(1270650, 31.6 - offset, nextLunarFireText)
		lunarFireTimer = self:ScheduleTimer(function() self:LunarFire(1.5, true) end, 33.1 - offset)
	end
	self:PlaySound(1270650, "info")
end

function mod:Starfall(offset, isFallback)
	offset = offset or 0
	prevStarfall = GetTime() - offset
	prevStarfallWasFallback = isFallback and true or false
	if starfallTimer then
		self:CancelTimer(starfallTimer)
		starfallTimer = nil
	end

	local msg = CL.count:format(self:GetRename(1286114), starfallCount)
	self:StopBar(msg)
	self:Message(1286114, "red", msg)
	if offset < 2 then
		self:CastBar(1286114, 2.5 - offset, msg)
	end
	starfallCount = starfallCount + 1
	starfallInStage = starfallInStage + 1
	if starfallInStage < 3 then
		local nextStarfallText = CL.count:format(self:GetRename(1286114), starfallCount)
		self:Bar(1286114, 18.2 - offset, nextStarfallText)
		starfallTimer = self:ScheduleTimer(function() self:Starfall(1.5, true) end, 19.7 - offset)
	end
	self:PlaySound(1286114, "alarm")
end

function mod:AstralBulwark(offset)
	offset = offset or 0
	prevAstralBulwark = GetTime() - offset
	if lunarMarkTimer then
		self:CancelTimer(lunarMarkTimer)
		lunarMarkTimer = nil
	end
	if lunarFireTimer then
		self:CancelTimer(lunarFireTimer)
		lunarFireTimer = nil
	end
	if starfallTimer then
		self:CancelTimer(starfallTimer)
		starfallTimer = nil
	end
	if astralBulwarkTimer then
		self:CancelTimer(astralBulwarkTimer)
		astralBulwarkTimer = nil
	end
	local lunarMarkText = CL.count:format(self:GetRename(1271351), lunarMarkCount)
	local lunarFireText = CL.count:format(self:GetRename(1270650), lunarFireCount)
	local starfallText = CL.count:format(self:GetRename(1286114), starfallCount)
	self:StopBar(lunarMarkText)
	self:StopBar(lunarFireText)
	self:StopBar(starfallText)

	local msg = CL.count:format(self:GetRename(1271632), astralBulwarkCount)
	self:StopBar(msg)
	self:Message(1271632, "cyan", msg)
	if offset < 1.5 then
		self:CastBar(1271632, 2 - offset, msg)
	end
	astralBulwarkCount = astralBulwarkCount + 1
	astralBulwarkInStage = astralBulwarkInStage + 1

	local lunarCascadeText = CL.count:format(self:GetRename(1288388), lunarCascadeCount)
	self:Bar(1288388, 3.6 - offset, lunarCascadeText)
	lunarCascadeTimer = self:ScheduleTimer(function() self:LunarCascade(1.5) end, 5.1 - offset)
	if stage2Timer then
		self:CancelTimer(stage2Timer)
	end
	stage2Timer = self:ScheduleTimer(function() self:StartStage2() end, 14.6 - offset)
	self:PlaySound(1271632, "long")
end

function mod:LunarCascade(offset)
	offset = offset or 0
	prevLunarCascade = GetTime() - offset
	if lunarCascadeTimer then
		self:CancelTimer(lunarCascadeTimer)
		lunarCascadeTimer = nil
	end

	local msg = CL.count:format(self:GetRename(1288388), lunarCascadeCount)
	self:StopBar(msg)
	self:Message(1288388, "orange", msg)
	if offset < 9 then
		self:CastBar(1288388, 10 - offset, msg)
	end
	lunarCascadeCount = lunarCascadeCount + 1
	lunarCascadeInStage = lunarCascadeInStage + 1
	self:PlaySound(1288388, "warning")
end

function mod:StartStage2()
	if self:GetStage() == 2 then return end
	if astralBulwarkTimer then
		self:CancelTimer(astralBulwarkTimer)
		astralBulwarkTimer = nil
	end
	if lunarCascadeTimer then
		self:CancelTimer(lunarCascadeTimer)
		lunarCascadeTimer = nil
	end
	if stage2Timer then
		self:CancelTimer(stage2Timer)
		stage2Timer = nil
	end
	activeCastStart = nil
	activeCastHandled = nil
	umbralMarkInStage = 0
	umbralFireInStage = 0
	prevUmbralMarkWasFallback = false
	prevUmbralFireWasFallback = false
	stage2StartTime = GetTime()

	self:SetStage(2)
	local stageText = self:GetRename("stages", 2)
	self:Message("stages", "cyan", stageText, false)
	self:PlaySound("stages", "long")

	local umbralMarkText = CL.count:format(self:GetRename(1271352), umbralMarkCount)
	local umbralFireText = CL.count:format(self:GetRename(1270651), umbralFireCount)
	local singularityText = CL.count:format(self:GetRename(1293989), singularityCount)
	self:Bar(1271352, 6.0, umbralMarkText) -- Umbral Mark
	self:Bar(1270651, 15.7, umbralFireText) -- Umbral Fire
	self:Bar(1293989, 64.3, singularityText) -- Singularity
	umbralMarkTimer = self:ScheduleTimer(function() self:UmbralMark(1.5, true) end, 7.5)
	umbralFireTimer = self:ScheduleTimer(function() self:UmbralFire(1.5, true) end, 17.2)
	singularityTimer = self:ScheduleTimer(function() self:Singularity(1.5) end, 65.8)
end

function mod:UmbralMark(offset, isFallback)
	offset = offset or 0
	prevUmbralMark = GetTime() - offset
	prevUmbralMarkWasFallback = isFallback and true or false
	if umbralMarkTimer then
		self:CancelTimer(umbralMarkTimer)
		umbralMarkTimer = nil
	end

	local msg = CL.count:format(self:GetRename(1271352), umbralMarkCount)
	self:StopBar(msg)
	self:Message(1271352, "yellow", msg)
	umbralMarkCount = umbralMarkCount + 1
	umbralMarkInStage = umbralMarkInStage + 1
	if umbralMarkInStage < 2 then
		local nextUmbralMarkText = CL.count:format(self:GetRename(1271352), umbralMarkCount)
		self:Bar(1271352, 31.6 - offset, nextUmbralMarkText)
		umbralMarkTimer = self:ScheduleTimer(function() self:UmbralMark(1.5, true) end, 33.1 - offset)
	end
	self:PlaySound(1271352, "alert")
end

function mod:UmbralFire(offset, isFallback)
	offset = offset or 0
	prevUmbralFire = GetTime() - offset
	prevUmbralFireWasFallback = isFallback and true or false
	if umbralFireTimer then
		self:CancelTimer(umbralFireTimer)
		umbralFireTimer = nil
	end

	local msg = CL.count:format(self:GetRename(1270651), umbralFireCount)
	self:StopBar(msg)
	self:Message(1270651, "purple", msg)
	umbralFireCount = umbralFireCount + 1
	umbralFireInStage = umbralFireInStage + 1
	if umbralFireInStage < 2 then
		local nextUmbralFireText = CL.count:format(self:GetRename(1270651), umbralFireCount)
		self:Bar(1270651, 31.6 - offset, nextUmbralFireText)
		umbralFireTimer = self:ScheduleTimer(function() self:UmbralFire(1.5, true) end, 33.1 - offset)
	end
	self:PlaySound(1270651, "info")
end

function mod:Singularity(offset)
	offset = offset or 0
	local now = GetTime()
	if prevSingularity > 0 and now - prevSingularity < 30 then return end
	prevSingularity = now - offset
	if umbralMarkTimer then
		self:CancelTimer(umbralMarkTimer)
		umbralMarkTimer = nil
	end
	if umbralFireTimer then
		self:CancelTimer(umbralFireTimer)
		umbralFireTimer = nil
	end
	if singularityTimer then
		self:CancelTimer(singularityTimer)
		singularityTimer = nil
	end
	if stage1Timer then
		self:CancelTimer(stage1Timer)
		stage1Timer = nil
	end
	local umbralMarkText = CL.count:format(self:GetRename(1271352), umbralMarkCount)
	local umbralFireText = CL.count:format(self:GetRename(1270651), umbralFireCount)
	self:StopBar(umbralMarkText)
	self:StopBar(umbralFireText)

	local msg = CL.count:format(self:GetRename(1293989), singularityCount)
	self:StopBar(msg)
	self:Message(1293989, "red", msg)
	if offset < 1.5 then
		self:CastBar(1293989, 2 - offset, msg)
	end
	singularityCount = singularityCount + 1
	self:PlaySound(1293989, "warning")

	local stage1Delay = 2.6 - offset
	if stage1Delay > 0.05 then
		stage1Timer = self:ScheduleTimer(function() self:StartStage1(0) end, stage1Delay)
	else
		self:StartStage1(-stage1Delay)
	end
end

function mod:StartStage1(offset)
	if self:GetStage() == 1 then return end
	offset = offset or 0
	if stage1Timer then
		self:CancelTimer(stage1Timer)
		stage1Timer = nil
	end
	activeCastStart = nil
	activeCastHandled = nil
	stage1StartTime = GetTime() - offset
	lunarMarkInStage = 0
	lunarFireInStage = 0
	starfallInStage = 0
	astralBulwarkInStage = 0
	lunarCascadeInStage = 0
	prevLunarMarkWasFallback = false
	prevLunarFireWasFallback = false
	prevStarfallWasFallback = false

	self:SetStage(1)
	local stageText = self:GetRename("stages", 1)
	self:Message("stages", "cyan", stageText, false)
	self:PlaySound("stages", "long")

	startStage1Timers(offset)
end

end
FT.embedded.BigWigs:Add("BigWigs_Forever", Component, "BigWigs_Forever/HyjalSummit/PriestessOfTheEclipse.lua")
