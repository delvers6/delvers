--!strict
-- Race definitions: Id, Name, Realm, Theme, and Traits.
local Races = {}

local RACES_LIST = {
	{
		Id = "Human",
		Name = "Human",
		Realm = "Kingdom of Aldren",
		Theme = "Plains",
		Traits = { "6% XP from monster kills" },
	},
	{
		Id = "Elf",
		Name = "Elf",
		Realm = "Silverwood Court",
		Theme = "Forest",
		Traits = { "3% move speed", "3% attack speed" },
	},
	{
		Id = "Sylvan",
		Name = "Sylvan",
		Realm = "Mossveil Wilds",
		Theme = "Forest",
		Traits = { "5% gather speed", "3% potion and food strength" },
	},
	{
		Id = "Dwarf",
		Name = "Dwarf",
		Realm = "Ironpeak Hold",
		Theme = "Mountain",
		Traits = { "5% mining speed", "4% carry weight" },
	},
	{
		Id = "Merfolk",
		Name = "Merfolk",
		Realm = "Tidehaven League",
		Theme = "Coast",
		Traits = { "5% fishing", "3% energy and mana regen" },
	},
	{
		Id = "Orc",
		Name = "Orc",
		Realm = "Grimtusk Clans",
		Theme = "Mountain",
		Traits = { "3% attack power", "5% stun duration reduction" },
	},
	{
		Id = "Halfling",
		Name = "Halfling",
		Realm = "Hearthlands",
		Theme = "Plains",
		Traits = { "4% mount speed", "3% dodge-roll distance" },
	},
	{
		Id = "Goblin",
		Name = "Goblin",
		Realm = "Gloamroot Warrens",
		Theme = "Forest",
		Traits = { "3% crit chance", "3% skill cooldown reduction" },
	},
	{
		Id = "Gnome",
		Name = "Gnome",
		Realm = "Cogspire Workshops",
		Theme = "Mountain",
		Traits = { "5% crafting speed", "5% repair cost reduction" },
	},
	{
		Id = "Aven",
		Name = "Aven",
		Realm = "Skyreach Aeries",
		Theme = "Sky",
		Traits = { "3% dodge chance", "4% ranged attack speed" },
	},
	{
		Id = "Wolfkin",
		Name = "Wolfkin",
		Realm = "Moonfang Pact",
		Theme = "Sky",
		Traits = { "Blood drop: 10% chance on hit, heals 5% max HP, 15s cooldown, halved against players" },
	},
	{
		Id = "Minotaur",
		Name = "Minotaur",
		Realm = "Stonehorn Marches",
		Theme = "Mountain",
		Traits = { "4% max HP", "3% out-of-combat HP regen" },
	},
}

-- Lookup by Id
local racesById = {}
for _, race in ipairs(RACES_LIST) do
	racesById[race.Id] = race
end

Races.List = RACES_LIST
Races.ById = racesById

return Races
