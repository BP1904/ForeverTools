-- Local adaptation; see ../NOTICE.txt.
local _, FT = ...
local function Component(...)
--------------------------------------------------------------------------------
-- Module Declaration
--

local mod, CL = BigWigs:NewBoss("Elder Tangleclaw", 3052)
if not mod then return end
mod:RegisterEnableMob(259904) -- Elder Tangleclaw
mod:SetEncounterID(3486)
mod:SetAllowWin(true)

--------------------------------------------------------------------------------
-- Locals
--

local castCollector = {}
local activeCastStart = nil
local activeCastBarMsg = nil
local chainLightningCount = 1
local summonTotemCount = 1
local prevChainLightning = 0
local prevChainLightningBackup = 0
local prevSummonTotem = 0
local prevYell = 0
local pullTime = 0

--------------------------------------------------------------------------------
-- Localization
--

local L = mod:SetDefaultLocale({
	bossName = "Elder Tangleclaw",
})
mod.displayName = L.bossName

--------------------------------------------------------------------------------
-- Renames
--

mod:SetRenames({
	[1302131] = {1302131}, -- Chain Lightning
	[1298801] = {CL.totems}, -- Summon Totem (Totems)
})

--------------------------------------------------------------------------------
-- Options
--

mod:SetAuraData({
	{1301177, soundOnApplied = "alarm", mechanic = "incapacitated"}, -- Crushing Waters
})

function mod:GetOptions()
	return {
		{1302131, "CASTBAR"}, -- Chain Lightning
		1298801, -- Summon Totem
	}
end

--------------------------------------------------------------------------------
-- Initialization
--

function mod:OnEncounterStart()
	castCollector = {}
	activeCastStart = nil
	activeCastBarMsg = nil
	chainLightningCount = 1
	summonTotemCount = 1
	prevChainLightning = 0
	prevChainLightningBackup = 0
	prevSummonTotem = 0
	prevYell = 0

	pullTime = GetTime()

	self:CDBar(1302131, 4.8, CL.count:format(self:GetRename(1302131), chainLightningCount)) -- Chain Lightning
	self:CDBar(1298801, 13.4, CL.count:format(self:GetRename(1298801), summonTotemCount)) -- Summon Totem

	self:RegisterEvent("UNIT_SPELLCAST_START")
	self:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
	self:RegisterEvent("UNIT_SPELLCAST_STOP")
	self:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")
	self:RegisterEvent("CHAT_MSG_MONSTER_YELL")
end

--------------------------------------------------------------------------------
-- Event Handlers
--

local function clearCastEntry(castBarID)
	if not castBarID then return end
	local castStart = castCollector[castBarID]
	castCollector[castBarID] = nil
	if castStart and activeCastStart == castStart then
		activeCastStart = nil
		if activeCastBarMsg then
			mod:StopCastBar(activeCastBarMsg)
			activeCastBarMsg = nil
			mod:StopBar(CL.count:format(mod:GetRename(1302131), chainLightningCount))
			if chainLightningCount > 1 then
				chainLightningCount = chainLightningCount - 1
			end
			prevChainLightning = prevChainLightningBackup
		end
	end
end

function mod:UNIT_SPELLCAST_START(_, unit, castGUID, _, castBarID)
	if not castBarID or castCollector[castBarID] or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end

	local now = GetTime()
	if not castGUID then
		if activeCastStart and now - activeCastStart < 3.5 then
			castCollector[castBarID] = activeCastStart
		end
		return
	end

	if activeCastStart and now - activeCastStart < 1 then
		castCollector[castBarID] = activeCastStart
		return
	end

	activeCastStart = now
	activeCastBarMsg = nil
	castCollector[castBarID] = now

	if prevChainLightning == 0 or now - prevChainLightning > 8 then
		self:ChainLightning(0)
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED(_, unit, _, _, castBarID)
	if not castBarID or self:UnitLevel(unit) ~= -1 or not UnitCanAttack("player", unit) then return end
	local castStart = castCollector[castBarID]
	if castStart and activeCastStart == castStart then
		activeCastBarMsg = nil
	end
	clearCastEntry(castBarID)

	if castStart then
		local now = GetTime()
		if prevChainLightning == 0 or now - prevChainLightning > 8 then
			self:ChainLightning(now - castStart)
		end
	end
end

function mod:UNIT_SPELLCAST_STOP(_, _, _, _, castBarID)
	clearCastEntry(castBarID)
end

function mod:UNIT_SPELLCAST_INTERRUPTED(_, _, _, _, _, castBarID)
	clearCastEntry(castBarID)
end

function mod:CHAT_MSG_MONSTER_YELL()
	local now = GetTime()
	if now - pullTime < 5 then return end

	if prevYell > 0 and now - prevYell >= 0.4 and now - prevYell <= 1.5 and (prevSummonTotem == 0 or now - prevSummonTotem >= 35) then
		local offset = now - prevYell
		prevYell = 0
		self:SummonTotem(offset)
	else
		prevYell = now
	end
end

function mod:ChainLightning(offset)
	offset = offset or 0
	local now = GetTime()
	if prevChainLightning > 0 and now - prevChainLightning < 8 then return end
	prevChainLightningBackup = prevChainLightning
	prevChainLightning = now - offset

	local rename = self:GetRename(1302131)
	local msg = CL.count:format(rename, chainLightningCount)
	self:StopBar(msg)
	self:Message(1302131, "orange", msg)
	local remaining = 3 - offset
	if remaining > 0.3 then
		self:CastBar(1302131, remaining, msg)
		activeCastBarMsg = msg
	end
	chainLightningCount = chainLightningCount + 1
	local nextText = CL.count:format(rename, chainLightningCount)
	self:CDBar(1302131, 12.1 - offset, nextText)
	self:PlaySound(1302131, "alert")
end

function mod:SummonTotem(offset)
	offset = offset or 0
	prevSummonTotem = GetTime() - offset

	local rename = self:GetRename(1298801)
	local msg = CL.count:format(rename, summonTotemCount)
	self:StopBar(msg)
	self:Message(1298801, "yellow", msg)
	summonTotemCount = summonTotemCount + 1
	local nextText = CL.count:format(rename, summonTotemCount)
	self:CDBar(1298801, {42.4 - offset, nil, 15}, nextText)
	self:PlaySound(1298801, "long")
end

end
FT.embedded.BigWigs:Add("BigWigs_Forever", Component, "BigWigs_Forever/TheBarrowDeeps/ElderTangleclaw.lua")
