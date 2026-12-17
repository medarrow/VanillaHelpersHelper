-- VanillaHelpersHelper data: race display IDs (from the client's ChrRaces.dbc, Turtle patch-9) and the
-- creature displays the real Orb of Deception (spell 16739) transforms into.

VHH = {}

-- male / female native display IDs
VHH.RACES = {
	{ key = "Human",    name = "Human",     side = "Alliance", m = 49,    f = 50 },
	{ key = "Dwarf",    name = "Dwarf",     side = "Alliance", m = 53,    f = 54 },
	{ key = "NightElf", name = "Night Elf", side = "Alliance", m = 55,    f = 56 },
	{ key = "Gnome",    name = "Gnome",     side = "Alliance", m = 1563,  f = 1564 },
	{ key = "HighElf",  name = "High Elf",  side = "Alliance", m = 15476, f = 15475 },
	{ key = "Orc",      name = "Orc",       side = "Horde",    m = 51,    f = 52 },
	{ key = "Undead",   name = "Undead",    side = "Horde",    m = 57,    f = 58 },
	{ key = "Tauren",   name = "Tauren",    side = "Horde",    m = 59,    f = 60 },
	{ key = "Troll",    name = "Troll",     side = "Horde",    m = 1478,  f = 1479 },
	{ key = "Goblin",   name = "Goblin",    side = "Horde",    m = 6894,  f = 6895 },
}

VHH.RACE_ALIASES = {
	he = "HighElf", highelf = "HighElf", ne = "NightElf", nelf = "NightElf", nightelf = "NightElf",
	ud = "Undead", scourge = "Undead", forsaken = "Undead", gob = "Goblin",
}

-- Orb of Deception creature display -> race and sex (2 male, 3 female), from creatures 10783-10798
VHH.ORB_DISPLAYS = {
	[1877] = { "Orc", 2 },      [9886] = { "Orc", 3 },
	[7626] = { "Tauren", 2 },   [10052] = { "Tauren", 3 },
	[9715] = { "Troll", 2 },    [9718] = { "Troll", 3 },
	[2860] = { "Undead", 2 },   [6058] = { "Undead", 3 },
	[1891] = { "Dwarf", 2 },    [10134] = { "Dwarf", 3 },
	[4493] = { "Gnome", 2 },    [7138] = { "Gnome", 3 },
	[2517] = { "Human", 2 },    [3143] = { "Human", 3 },
	[4180] = { "NightElf", 2 }, [2227] = { "NightElf", 3 },
}
VHH.ORB_SPELL = 16739

-- inventory slots VanillaHelpers takes (1-19); visible = shows on the character model
VHH.SLOTS = {
	{ id = 1,  name = "Head",      visible = true },
	{ id = 2,  name = "Neck" },
	{ id = 3,  name = "Shoulder",  visible = true },
	{ id = 4,  name = "Shirt",     visible = true },
	{ id = 5,  name = "Chest",     visible = true },
	{ id = 6,  name = "Waist",     visible = true },
	{ id = 7,  name = "Legs",      visible = true },
	{ id = 8,  name = "Feet",      visible = true },
	{ id = 9,  name = "Wrist",     visible = true },
	{ id = 10, name = "Hands",     visible = true },
	{ id = 11, name = "Finger1" },
	{ id = 12, name = "Finger2" },
	{ id = 13, name = "Trinket1" },
	{ id = 14, name = "Trinket2" },
	{ id = 15, name = "Back",      visible = true },
	{ id = 16, name = "MainHand",  visible = true },
	{ id = 17, name = "OffHand",   visible = true },
	{ id = 18, name = "Ranged",    visible = true },
	{ id = 19, name = "Tabard",    visible = true },
}

VHH.SLOT_ALIASES = {
	helm = 1, helmet = 1, shoulders = 3, robe = 5, belt = 6, pants = 7, boots = 8, bracers = 9,
	gloves = 10, cloak = 15, cape = 15, mh = 16, weapon = 16, oh = 17, shield = 17, bow = 18, wand = 18,
}

-- SetObjectTypeBlip types (VanillaHelpers takes the spaced names; one-word aliases for slash commands)
VHH.BLIP_TYPES = {
	auctioneer = "auctioneer", banker = "banker", flightmaster = "flight master", innkeeper = "innkeeper",
	repair = "repair", summoningunit = "summoning ritual unit", trainer = "trainer", vendor = "vendor",
	brainwashing = "brainwashing", mailbox = "mailbox", summoningobject = "summoning ritual object",
}
