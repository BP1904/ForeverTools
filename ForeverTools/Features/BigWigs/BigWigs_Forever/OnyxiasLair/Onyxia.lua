-- Local adaptation; see ../NOTICE.txt.
local _, FT = ...
local function Component(...)
--------------------------------------------------------------------------------
-- Module Declaration
--

local mod, CL = BigWigs:NewBoss("Onyxia", 249, 1651)
if not mod then return end
mod:RegisterEnableMob(10184, 12129) -- Onyxia, Onyxian Warder
mod:SetEncounterID(1084)
mod:SetStage(1)

--------------------------------------------------------------------------------
-- Locals
--

--local castCollector = {}

--------------------------------------------------------------------------------
-- Localization
--

--local L = mod:GetLocale()
--if L then

--end

--------------------------------------------------------------------------------
-- Options
--

mod:SetAuraData({
	{1297589, soundOnApplied = "alarm", note = CL.debuffHitByCastNote:format(mod:SpellName(1297517))}, -- Engulfing Flames
	{22686, soundOnApplied = "none", mechanic = "fleeing"}, -- Bellowing Roar
})

function mod:GetOptions()
	return {
		"stages",
	}
end

--------------------------------------------------------------------------------
-- Initialization
--

function mod:OnBossEnable()

end

function mod:OnEncounterStart()
	--castCollector = {}
	self:SetStage(1)
	self:Message("stages", "cyan", CL.stage:format(1), false)
	self:PlaySound("stages", "long")
end

--------------------------------------------------------------------------------
-- Event Handlers
--



end
FT.embedded.BigWigs:Add("BigWigs_Forever", Component, "BigWigs_Forever/OnyxiasLair/Onyxia.lua")
