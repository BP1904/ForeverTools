-- Local adaptation; see ../NOTICE.txt.
local _, FT = ...
local function Component(...)
--------------------------------------------------------------------------------
-- Module Declaration
--

local mod, CL = BigWigs:NewBoss("Old Gloomlurker", 2981)
if not mod then return end
mod:RegisterEnableMob(250070, 265113) -- Old Gloomlurker, Foglurker
mod:SetEncounterID(3338)
mod:SetAllowWin(true)

--------------------------------------------------------------------------------
-- Locals
--

local castCollector = {}
local castHandled = {}
local gruesomeWailCount = 1
local beseechTheMistsCount = 1
local mournfulBlowCount = 1
local prevGruesomeWail = 0
local prevCastStart = 0
local prevBeseechTheMists = 0
local prevBeseechTheMistsWasFallback = false
local beseechTheMistsTimer = nil
local mournfulBlowTimer = nil

--------------------------------------------------------------------------------
-- Localization
--

local L = mod:SetDefaultLocale({
	bossName = "Old Gloomlurker",
})
mod.displayName = L.bossName

--------------------------------------------------------------------------------
-- Renames
--

mod:SetRenames({
	[1271848] = {1271848}, -- Gruesome Wail
	[1315307] = {CL.add}, -- Beseech the Mists (Add)
	[1306438] = {CL.tank_knockback}, -- Mournful Blow (Tank Knockback)
})

--------------------------------------------------------------------------------
-- Options
--

function mod:GetOptions()
	return {
		1271848, -- Gruesome Wail
		{1315307, "CASTBAR"}, -- Beseech the Mists
		{1306438, "TANK_HEALER"}, -- Mournful Blow
	}
end

--------------------------------------------------------------------------------
-- Initialization
--

function mod:OnEncounterStart()
	castCollector = {}
	castHandled = {}
	gruesomeWailCount = 1
	beseechTheMistsCount = 1
	mournfulBlowCount = 1
	prevGruesomeWail = 0
	prevCastStart = 0
	prevBeseechTheMists = 0
	prevBeseechTheMistsWasFallback = false
	beseechTheMistsTimer = nil
	mournfulBlowTimer = nil

	local gruesomeWailText = CL.count:format(self:GetRename(1271848), gruesomeWailCount)
	local beseechTheMistsText = CL.count:format(self:GetRename(1315307), beseechTheMistsCount)
	local mournfulBlowText = CL.count:format(self:GetRename(1306438), mournfulBlowCount)

	self:CDBar(1271848, 15.4, gruesomeWailText) -- Gruesome Wail
	self:Bar(1315307, 30.3, beseechTheMistsText) -- Beseech the Mists
	self:Bar(1306438, 35.2, mournfulBlowText) -- Mournful Blow

	beseechTheMistsTimer = self:ScheduleTimer(function() self:BeseechTheMists(2.3, false, true) end, 32.7)
	mournfulBlowTimer = self:ScheduleTimer(function() self:MournfulBlow() end, 35.2)

	self:RegisterEvent("UNIT_SPELLCAST_START")
	self:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
	self:RegisterEvent("UNIT_SPELLCAST_STOP")
	self:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")
	self:RegisterEvent("UNIT_TARGET")
end

--------------------------------------------------------------------------------
-- Event Handlers
--

function mod:UNIT_SPELLCAST_START(_, unit, castGUID, _, castBarID)
	if not castBarID or not castGUID or castCollector[castBarID] or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end

	local now = GetTime()
	if now - prevCastStart < 0.5 then return end
	prevCastStart = now
	castCollector[castBarID] = now

	if now - prevBeseechTheMists > 20 then
		castHandled[castBarID] = 1315307
		self:BeseechTheMists(0)
	elseif prevBeseechTheMistsWasFallback and now - prevBeseechTheMists < 10 then
		castHandled[castBarID] = 1315307
		self:BeseechTheMists(0, true)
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
	if castTime == 3 then -- Beseech the Mists (3.0s)
		if now - prevBeseechTheMists > 20 then
			self:BeseechTheMists(castDuration)
		elseif prevBeseechTheMistsWasFallback and now - prevBeseechTheMists < 10 then
			self:BeseechTheMists(castDuration, true)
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

function mod:UNIT_TARGET(_, unit)
	if self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) or UnitExists(unit.."target") then return end

	local now = GetTime()
	if now - prevGruesomeWail > 14 then
		self:GruesomeWail(0.4)
	end
end

function mod:GruesomeWail(offset)
	offset = offset or 0
	prevGruesomeWail = GetTime() - offset

	local msg = CL.count:format(self:GetRename(1271848), gruesomeWailCount)
	self:StopBar(msg)
	self:Message(1271848, "orange", msg)
	gruesomeWailCount = gruesomeWailCount + 1
	local nextGruesomeWailText = CL.count:format(self:GetRename(1271848), gruesomeWailCount)
	self:CDBar(1271848, 15.4 - offset, nextGruesomeWailText)
	self:PlaySound(1271848, "alert")
end

function mod:BeseechTheMists(offset, silent, isFallback)
	offset = offset or 0
	local now = GetTime()
	prevBeseechTheMists = now - offset
	prevBeseechTheMistsWasFallback = isFallback and true or false
	if beseechTheMistsTimer then
		self:CancelTimer(beseechTheMistsTimer)
		beseechTheMistsTimer = nil
	end

	if not silent then
		local msg = CL.count:format(self:GetRename(1315307), beseechTheMistsCount)
		self:StopBar(msg)
		self:Message(1315307, "yellow", msg)
		if not isFallback and offset < 2.5 then
			self:CastBar(1315307, 3 - offset, msg)
		end
		beseechTheMistsCount = beseechTheMistsCount + 1
		self:PlaySound(1315307, "long")
	end

	local nextBeseechTheMistsText = CL.count:format(self:GetRename(1315307), beseechTheMistsCount)
	self:Bar(1315307, 43.7 - offset, nextBeseechTheMistsText)
	beseechTheMistsTimer = self:ScheduleTimer(function() self:BeseechTheMists(3.9, false, true) end, 47.6 - offset)
end

function mod:MournfulBlow()
	if mournfulBlowTimer then
		self:CancelTimer(mournfulBlowTimer)
		mournfulBlowTimer = nil
	end

	local msg = CL.count:format(self:GetRename(1306438), mournfulBlowCount)
	self:StopBar(msg)
	mournfulBlowCount = mournfulBlowCount + 1
	local nextMournfulBlowText = CL.count:format(self:GetRename(1306438), mournfulBlowCount)
	self:Bar(1306438, 35.2, nextMournfulBlowText)
	mournfulBlowTimer = self:ScheduleTimer(function() self:MournfulBlow() end, 35.2)
end

end
FT.embedded.BigWigs:Add("BigWigs_Forever", Component, "BigWigs_Forever/HyjalSummit/OldGloomlurker.lua")
