-- Local adaptation; see ../NOTICE.txt.
local _, FT = ...
local function Component(...)
--------------------------------------------------------------------------------
-- Module Declaration
--

local mod, CL = BigWigs:NewBoss("The Wild King", 2981)
if not mod then return end
mod:RegisterEnableMob(250079) -- Valdrus Blackthorne
mod:SetEncounterID(3349)
mod:SetAllowWin(true)
mod:SetStage(1)

--------------------------------------------------------------------------------
-- Locals
--

local castCollector = {}
local castHandled = {}
local humanCastCheckTimer = nil
local wildFormCheckTimer = nil
local activeCastStart = nil
local activeCastUnits = {}
local activeCastHandled = nil
local inBeastForm = false
local beastFormStartTime = 0
local beastFormEndTimer = nil
local stage2Timer = nil
local prevBeastFormEnd = 0
local prevModelChange = 0
local dreamfallDone = false
local convokeDone = false
local wildFormPending = false
local wildFormStarted = false
local savageSlamCount = 1
local prevSavageSlam = 0
local prevDreamfall = 0
local prevConvoke = 0
local savageSlamName = mod:SpellName(1269868)
local activeSavageSlamCastBarMsg = nil
local pendingSavageSlamBarMsg = nil

--------------------------------------------------------------------------------
-- Localization
--

local L = mod:SetDefaultLocale({
	bossName = "The Wild King",
})
mod.displayName = L.bossName

--------------------------------------------------------------------------------
-- Renames
--

mod:SetRenames({
	["stages"] = {CL.stage:format(2), original = false, notes = {CL.stage:format(2)}}, -- Stages
	[1269045] = {1269045}, -- Dreamfall
	[1269047] = {CL.adds}, -- Convoke the Spirits (Adds)
	[1269868] = {1269868}, -- Savage Slam
	[1269150] = {1269150}, -- Wild Form
	[1269585] = {CL.fear}, -- Dreadful Screech (Fear)
	--[1269048] = {CL.pools}, -- Assimilation (Pools)
})

--------------------------------------------------------------------------------
-- Options
--

mod:SetAuraData({
	{1269585, soundOnApplied = "alert", dispel = "magic", mechanic = "fleeing"}, -- Dreadful Screech
	{1269624, soundOnApplied = "alert", dispel = "poison"}, -- Malignancy
	{1269603, soundOnApplied = "warning", soundOnAppliedDose = "warning", note = CL.tank_debuff}, -- Dire Laceration
	{1269877, soundOnApplied = "alarm", mechanic = "stunned", note = CL.debuffHitByCastNote:format(savageSlamName)}, -- Savage Slam
	{1327341, soundOnApplied = "info"}, -- Dreamfall
	{1327369, soundOnApplied = "alarm"}, -- Fixate
	{1269532, soundOnApplied = "underyou", note = CL.debuffUnderYouNote}, -- Assimilation
})

function mod:GetOptions()
	return {
		"stages",
		-- Stage 1
		{1269045, "CASTBAR"}, -- Dreamfall
		{1269047, "CASTBAR"}, -- Convoke the Spirits
		{1269868, "CASTBAR"}, -- Savage Slam
		-- Stage 2
		{1269150, "CASTBAR"}, -- Wild Form
		1269585, -- Dreadful Screech
		--1269048, -- Assimilation
	}, {
		[1269045] = CL.stage:format(1),
		[1269150] = CL.stage:format(2),
	}
end

--------------------------------------------------------------------------------
-- Initialization
--

function mod:OnEncounterStart()
	castCollector = {}
	castHandled = {}
	humanCastCheckTimer = nil
	wildFormCheckTimer = nil
	activeCastStart = nil
	activeCastUnits = {}
	activeCastHandled = nil
	inBeastForm = false
	beastFormStartTime = 0
	beastFormEndTimer = nil
	stage2Timer = nil
	prevBeastFormEnd = 0
	prevModelChange = 0
	dreamfallDone = false
	convokeDone = false
	wildFormPending = false
	wildFormStarted = false
	savageSlamCount = 1
	prevSavageSlam = 0
	prevDreamfall = 0
	prevConvoke = 0
	activeSavageSlamCastBarMsg = nil
	pendingSavageSlamBarMsg = nil

	self:SetStage(1)

	self:RegisterEvent("UNIT_SPELLCAST_START")
	self:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
	self:RegisterEvent("UNIT_SPELLCAST_STOP")
	self:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")
	self:RegisterEvent("UNIT_MODEL_CHANGED")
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
		if humanCastCheckTimer then
			mod:CancelTimer(humanCastCheckTimer)
			humanCastCheckTimer = nil
		end
		if wildFormCheckTimer then
			mod:CancelTimer(wildFormCheckTimer)
			wildFormCheckTimer = nil
		end
		if activeSavageSlamCastBarMsg then
			mod:StopCastBar(activeSavageSlamCastBarMsg)
			activeSavageSlamCastBarMsg = nil
		end
		for cbID in pairs(activeCastUnits) do
			castCollector[cbID] = nil
			castHandled[cbID] = nil
		end
		activeCastStart = nil
		activeCastUnits = {}
		activeCastHandled = nil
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

function mod:BeastFormEnded()
	beastFormEndTimer = nil
	inBeastForm = false
	prevBeastFormEnd = GetTime()
	if pendingSavageSlamBarMsg then
		self:StopBar(pendingSavageSlamBarMsg)
		pendingSavageSlamBarMsg = nil
	end
end

function mod:UNIT_MODEL_CHANGED(_, unit)
	if self:GetStage() ~= 1 or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end
	local now = GetTime()
	if now - prevModelChange < 0.5 then return end
	prevModelChange = now

	if not inBeastForm then
		if wildFormPending or wildFormStarted then
			self:Stage2()
			return
		end
		if prevBeastFormEnd > 0 and now - prevBeastFormEnd < 3 then return end
		if not UnitExists(unit.."target") then
			inBeastForm = true
			beastFormStartTime = now
			if beastFormEndTimer then
				self:CancelTimer(beastFormEndTimer)
			end
			beastFormEndTimer = self:ScheduleTimer(function() self:BeastFormEnded() end, 31.0)
		end
	else
		local formElapsed = now - beastFormStartTime
		if beastFormEndTimer then
			self:CancelTimer(beastFormEndTimer)
			beastFormEndTimer = nil
		end
		inBeastForm = false
		prevBeastFormEnd = now
		if pendingSavageSlamBarMsg then
			self:StopBar(pendingSavageSlamBarMsg)
			pendingSavageSlamBarMsg = nil
		end
		if activeSavageSlamCastBarMsg then
			self:StopCastBar(activeSavageSlamCastBarMsg)
			activeSavageSlamCastBarMsg = nil
		end
		if convokeDone and formElapsed < 27.0 and not wildFormPending and not wildFormStarted then
			wildFormPending = true
			local wildRename = self:GetRename(1269150)
			self:Bar(1269150, 6.1, wildRename)
		end
	end
end

function mod:UNIT_SPELLCAST_START(_, unit, castGUID, _, castBarID)
	if self:GetStage() ~= 1 or not castBarID or castCollector[castBarID] or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end

	local now = GetTime()
	if not castGUID then
		if activeCastStart and now - activeCastStart < 15.5 then
			castCollector[castBarID] = activeCastStart
			castHandled[castBarID] = activeCastHandled
			activeCastUnits[castBarID] = unit
		end
		return
	end

	if wildFormStarted or (prevSavageSlam > 0 and now - prevSavageSlam < 2.9) or (prevDreamfall > 0 and now - prevDreamfall < 2.9) or (prevConvoke > 0 and now - prevConvoke < 2.9) then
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
		activeSavageSlamCastBarMsg = nil
		clearCastEntry(staleCastBarID)
	end

	castCollector[castBarID] = now
	activeCastStart = now
	activeCastUnits = { [castBarID] = unit }
	activeCastHandled = nil

	if wildFormPending then
		castHandled[castBarID] = true
		activeCastHandled = true
		self:WildForm(0)
	elseif inBeastForm and now - beastFormStartTime >= 8.0 and now - beastFormStartTime < 28.0 and UnitExists(unit.."target") then
		castHandled[castBarID] = true
		activeCastHandled = true
		self:SavageSlam(0)
	else
		humanCastCheckTimer = self:ScheduleTimer(function() self:CheckHumanCast() end, 2.3)
		wildFormCheckTimer = self:ScheduleTimer(function() self:CheckWildForm() end, 3.2)
	end
end

function mod:CheckHumanCast()
	humanCastCheckTimer = nil
	if not activeCastStart or activeCastHandled or self:GetStage() ~= 1 then return end
	local activeUnit = getActiveCastUnit()
	if not activeUnit then
		if wildFormCheckTimer then
			self:CancelTimer(wildFormCheckTimer)
			wildFormCheckTimer = nil
		end
		activeCastStart = nil
		activeCastHandled = nil
		activeCastUnits = {}
		return
	end
	if self:UnitLevel(activeUnit) ~= -1 then return end

	if UnitExists(activeUnit .. "target") then
		if not dreamfallDone or not convokeDone then
			activeCastHandled = true
			for cbID in pairs(activeCastUnits) do
				castHandled[cbID] = true
			end
			if wildFormCheckTimer then
				self:CancelTimer(wildFormCheckTimer)
				wildFormCheckTimer = nil
			end
			local elapsed = GetTime() - activeCastStart
			if not dreamfallDone then
				self:Dreamfall(elapsed)
			else
				self:ConvokeTheSpirits(elapsed)
			end
		end
	end
end

function mod:CheckWildForm()
	wildFormCheckTimer = nil
	if not activeCastStart or self:GetStage() ~= 1 or wildFormStarted then return end
	if not getActiveCastUnit() then
		if humanCastCheckTimer then
			self:CancelTimer(humanCastCheckTimer)
			humanCastCheckTimer = nil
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
	self:WildForm(elapsed)
end

function mod:UNIT_SPELLCAST_SUCCEEDED(_, unit, _, _, castBarID)
	if not castBarID or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end
	local castStart = castCollector[castBarID]
	local wasHandled = castHandled[castBarID]
	if activeCastUnits[castBarID] or (castStart and activeCastStart == castStart) then
		activeSavageSlamCastBarMsg = nil
	end
	clearCastEntry(castBarID)

	if castStart and not wasHandled and self:GetStage() == 1 then
		local now = GetTime()
		local castDuration = now - castStart
		if castDuration >= 10.0 then
			self:WildForm(castDuration)
		elseif castDuration >= 2.5 then
			if inBeastForm and now - beastFormStartTime >= 8.0 and now - beastFormStartTime < 28.0 and UnitExists(unit) and UnitExists(unit.."target") then
				self:SavageSlam(castDuration)
			elseif UnitExists(unit) and UnitExists(unit.."target") then
				if not dreamfallDone then
					self:Dreamfall(castDuration)
				elseif not convokeDone then
					self:ConvokeTheSpirits(castDuration)
				end
			elseif UnitExists(unit) and not UnitExists(unit.."target") and not inBeastForm then
				inBeastForm = true
				beastFormStartTime = now
				prevModelChange = now
				if beastFormEndTimer then
					self:CancelTimer(beastFormEndTimer)
				end
				beastFormEndTimer = self:ScheduleTimer(function() self:BeastFormEnded() end, 31.0)
			end
		elseif castDuration >= 1.7 and castDuration < 2.3 and inBeastForm then
			if beastFormEndTimer then
				self:CancelTimer(beastFormEndTimer)
				beastFormEndTimer = nil
			end
			inBeastForm = false
			prevBeastFormEnd = now
			if pendingSavageSlamBarMsg then
				self:StopBar(pendingSavageSlamBarMsg)
				pendingSavageSlamBarMsg = nil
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

function mod:Dreamfall(elapsed)
	if dreamfallDone then return end
	elapsed = elapsed or 0
	dreamfallDone = true
	prevDreamfall = GetTime() - elapsed

	local rename = self:GetRename(1269045)
	self:Message(1269045, "orange", rename)
	local remaining = 3 - elapsed
	if remaining > 0.3 then
		self:CastBar(1269045, remaining, rename)
	end
	self:PlaySound(1269045, "alarm")
end

function mod:ConvokeTheSpirits(elapsed)
	if convokeDone then return end
	elapsed = elapsed or 0
	convokeDone = true
	prevConvoke = GetTime() - elapsed

	local rename = self:GetRename(1269047)
	self:Message(1269047, "yellow", rename)
	local remaining = 3 - elapsed
	if remaining > 0.3 then
		self:CastBar(1269047, remaining, rename)
	end
	self:PlaySound(1269047, "long")
end

function mod:SavageSlam(elapsed)
	elapsed = elapsed or 0
	local now = GetTime()
	if prevSavageSlam > 0 and now - prevSavageSlam < 5 then return end
	prevSavageSlam = now - elapsed

	local rename = self:GetRename(1269868)
	local msg = CL.count:format(rename, savageSlamCount)
	if pendingSavageSlamBarMsg then
		self:StopBar(pendingSavageSlamBarMsg)
		pendingSavageSlamBarMsg = nil
	end
	self:StopBar(msg)
	self:Message(1269868, "red", msg)
	local remaining = 3 - elapsed
	if remaining > 0.3 then
		self:CastBar(1269868, remaining, msg)
		activeSavageSlamCastBarMsg = msg
	end
	savageSlamCount = savageSlamCount + 1
	self:PlaySound(1269868, "warning")

	if inBeastForm and prevSavageSlam - beastFormStartTime < 17.0 then
		local nextRemaining = 8.4 - elapsed
		if nextRemaining > 0.3 then
			pendingSavageSlamBarMsg = CL.count:format(rename, savageSlamCount)
			self:CDBar(1269868, nextRemaining, pendingSavageSlamBarMsg)
		end
	end
end

function mod:WildForm(elapsed)
	if wildFormStarted then return end
	elapsed = elapsed or 0
	wildFormStarted = true
	wildFormPending = false
	if beastFormEndTimer then
		self:CancelTimer(beastFormEndTimer)
		beastFormEndTimer = nil
	end
	inBeastForm = false
	if pendingSavageSlamBarMsg then
		self:StopBar(pendingSavageSlamBarMsg)
		pendingSavageSlamBarMsg = nil
	end
	if activeSavageSlamCastBarMsg then
		self:StopCastBar(activeSavageSlamCastBarMsg)
		activeSavageSlamCastBarMsg = nil
	end

	local rename = self:GetRename(1269150)
	self:StopBar(rename)
	self:Message(1269150, "cyan", rename)
	self:PlaySound(1269150, "long")

	local remaining = 15 - elapsed
	if remaining > 0.3 then
		self:CastBar(1269150, remaining, rename)
		local screechRename = self:GetRename(1269585)
		self:Bar(1269585, remaining + 0.8, screechRename) -- Dreadful Screech
		stage2Timer = self:ScheduleTimer(function() self:Stage2() end, remaining)
	else
		self:Stage2()
	end
end

function mod:Stage2()
	if self:GetStage() == 2 then return end
	if stage2Timer then
		self:CancelTimer(stage2Timer)
		stage2Timer = nil
	end
	self:SetStage(2)

	local stage2Text = self:GetRename("stages", 1)
	self:Message("stages", "cyan", stage2Text, 1269150)
	self:PlaySound("stages", "long")

	local screechRename = self:GetRename(1269585)
	self:Bar(1269585, 0.8, screechRename) -- Dreadful Screech
	self:ScheduleTimer(function() self:DreadfulScreech() end, 0.8)

	--local assimRename = self:GetRename(1269048)
	--self:CDBar(1269048, 6.8, assimRename) -- Assimilation
	--self:ScheduleTimer(function() self:Assimilation() end, 6.8)
end

function mod:DreadfulScreech()
	local rename = self:GetRename(1269585)
	self:StopBar(rename)
	self:Message(1269585, "red", rename)
	self:PlaySound(1269585, "alarm")
end

--function mod:Assimilation()
--	local rename = self:GetRename(1269048)
--	self:StopBar(rename)
--	self:Message(1269048, "purple", rename)
--	self:PlaySound(1269048, "warning")
--end

end
FT.embedded.BigWigs:Add("BigWigs_Forever", Component, "BigWigs_Forever/HyjalSummit/TheWildKing.lua")
