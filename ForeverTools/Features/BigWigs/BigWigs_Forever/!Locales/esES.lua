-- Local adaptation; see ../NOTICE.txt.
local _, FT = ...
local function Component(...)
if GetLocale() ~= "esES" then return end
-- Hyjal Summit

BigWigsAPI.SetBossModuleLocale("Bandalar, Summit Guardian", {
	--bossName = "Bandalar, Summit Guardian",
})

BigWigsAPI.SetBossModuleLocale("Old Gloomlurker", {
	--bossName = "Old Gloomlurker",
})

BigWigsAPI.SetBossModuleLocale("Gharalis the Abyssal", {
	--bossName = "Gharalis the Abyssal",
})

BigWigsAPI.SetBossModuleLocale("Kathris the Haunted", {
	--bossName = "Kathris the Haunted",
})

BigWigsAPI.SetBossModuleLocale("Priestess of the Eclipse", {
	--bossName = "Priestess of the Eclipse",
})

BigWigsAPI.SetBossModuleLocale("The Restoration of Ala'ro", {
	--bossName = "The Restoration of Ala'ro",
})

BigWigsAPI.SetBossModuleLocale("Tracker Stillwind", {
	--bossName = "Tracker Stillwind",
})

BigWigsAPI.SetBossModuleLocale("Ancient of Decay", {
	--bossName = "Ancient of Decay",
})

BigWigsAPI.SetBossModuleLocale("Time-Lost Battalion", {
	--bossName = "Time-Lost Battalion",
})

BigWigsAPI.SetBossModuleLocale("Sylvestris and Stormwraith", {
	--bossName = "Sylvestris and Stormwraith",
})

BigWigsAPI.SetBossModuleLocale("Council of Thorns", {
	--bossName = "Council of Thorns",
})

BigWigsAPI.SetBossModuleLocale("Nythus the Dreambound", {
	--bossName = "Nythus the Dreambound",
})

BigWigsAPI.SetBossModuleLocale("The Wild King", {
	--bossName = "The Wild King",
})

-- The Barrow Deeps

BigWigsAPI.SetBossModuleLocale("Chillhowl", {
	--bossName = "Chillhowl",
})

BigWigsAPI.SetBossModuleLocale("Khalith the Dreadspinner", {
	--bossName = "Khalith the Dreadspinner",
})

BigWigsAPI.SetBossModuleLocale("Amethrax", {
	--bossName = "Amethrax",
})

BigWigsAPI.SetBossModuleLocale("Elder Tangleclaw", {
	--bossName = "Elder Tangleclaw",
})

BigWigsAPI.SetBossModuleLocale("Well of Sorrow", {
	--bossName = "Well of Sorrow",
})

BigWigsAPI.SetBossModuleLocale("Ravus and Darlissa", {
	--bossName = "Ravus and Darlissa",
})

BigWigsAPI.SetBossModuleLocale("Del'lynar Songwood", {
	--bossName = "Del'lynar Songwood",
})

BigWigsAPI.SetBossModuleLocale("Sonya Darkhollow", {
	--bossName = "Sonya Darkhollow",
})

end
FT.embedded.BigWigs:Add("BigWigs_Forever", Component, "BigWigs_Forever/!Locales/esES.lua")
