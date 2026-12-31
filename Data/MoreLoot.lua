-- Drops the main loot tables lack: camping blueprints, more recipes and some gear.
-- Rollsy stores item IDs only; the names in comments are there for maintainers.
--
-- Compiled 2026-12-28 from the loot lists of the DungeonJournal addon by Exehn.

local _, Rollsy = ...

local function add(place, boss, gear, recipes)
    local t, entry = Rollsy.LootTables[place], nil
    if not t then return end
    if boss == "Trash" then
        t.trash = t.trash or {}
        for _, list in ipairs({ gear, recipes }) do for _, id in ipairs(list) do t.trash[#t.trash + 1] = id end end
        return
    end
    for _, b in ipairs(t.bosses) do if b.name == boss then entry = b end end
    if not entry then entry = { name = boss } t.bosses[#t.bosses + 1] = entry end
    entry.gear, entry.recipes = entry.gear or {}, entry.recipes or {}
    for _, id in ipairs(gear) do entry.gear[#entry.gear + 1] = id end
    for _, id in ipairs(recipes) do entry.recipes[#entry.recipes + 1] = id end
end

add("blackfathom-deeps", "Ghamoo-Ra", {
}, {
    251345, -- Plans: Veteran's Chain Leggings
    251346, -- Plans: Guard's Chain Leggings
    251347, -- Plans: Protector's Chain Leggings
    251348, -- Plans: Acolyte's Chain Leggings
    251349, -- Plans: Crusader's Chain Leggings
    252792, -- Pattern: Brawler's Leather Pants
    252793, -- Pattern: Trapper's Leather Pants
    252794, -- Pattern: Defender's Leather Pants
    252795, -- Pattern: Totemic Leather Pants
    252796, -- Pattern: Stormrider's Leather Pants
    252797, -- Pattern: Wisdom's Leather Pants
    253948, -- Pattern: Filigreed Shining Leggings
})
add("blackfathom-deeps", "Lady Sarevess", {
}, {
    251345, -- Plans: Veteran's Chain Leggings
    251346, -- Plans: Guard's Chain Leggings
    251347, -- Plans: Protector's Chain Leggings
    251348, -- Plans: Acolyte's Chain Leggings
    251349, -- Plans: Crusader's Chain Leggings
    252792, -- Pattern: Brawler's Leather Pants
    252793, -- Pattern: Trapper's Leather Pants
    252794, -- Pattern: Defender's Leather Pants
    252795, -- Pattern: Totemic Leather Pants
    252796, -- Pattern: Stormrider's Leather Pants
    252797, -- Pattern: Wisdom's Leather Pants
})
add("blackfathom-deeps", "Gelihast", {
    6906, -- Algae Fists
    6905, -- Reef Axe
    1470, -- Murloc Skin Bag
}, {
    273141, -- Blueprint: Fishing Rack
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253984, -- Pattern: Filigreed Pearly Circlet
})
add("blackfathom-deeps", "Lorgus Jett", {
    273843, -- Fallenroot Longbow
    273841, -- Twilight Maul
    273842, -- Treacherous Treads
}, {
    253978, -- Pattern: Filigreed Silky Circlet
    253982, -- Pattern: Filigreed Shadow Circlet
    251377, -- Plans: Protector's Silvered Chain Leggings
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253976, -- Pattern: Filigreed Pristine Circlet
    253980, -- Pattern: Filigreed Flame Circlet
    253984, -- Pattern: Filigreed Pearly Circlet
    253986, -- Pattern: Filigreed Shining Circlet
})
add("blackfathom-deeps", "Old Serra'kis", {
}, {
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253980, -- Pattern: Filigreed Flame Circlet
    253984, -- Pattern: Filigreed Pearly Circlet
})
add("blackfathom-deeps", "Twilight Lord Kelris", {
}, {
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253978, -- Pattern: Filigreed Silky Circlet
})
add("blackfathom-deeps", "Aku'mai", {
}, {
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253976, -- Pattern: Filigreed Pristine Circlet
    253978, -- Pattern: Filigreed Silky Circlet
})
add("blackmaw-hold", "Trash", {
}, {
    251453, -- Plans: Breastplate of Salvation
    252893, -- Pattern: Timbermaw Tunic
})
add("blackrock-depths", "Grizzle", {
}, {
    11610, -- Plans: Dark Iron Pulverizer
})
add("blackrock-depths", "Fineous Darkvire", {
    11840, -- Master Builder's Shirt
}, {
})
add("blackrock-depths", "Warder Stilgiss", {
    276884, -- Verek's Loyal Wraps
}, {
})
add("blackrock-depths", "Lord Incendius", {
    11768, -- Incendic Bracers
}, {
})
add("blackrock-depths", "General Angerforge", {
    11810, -- Force of Will
}, {
})
add("blackrock-depths", "Golem Lord Argelmach", {
}, {
    273113, -- Blueprint: Master Forge
})
add("blackrock-depths", "Ribbly Screwspigot", {
    2662, -- Ribbly's Quiver
    2663, -- Ribbly's Bandolier
}, {
    11612, -- Plans: Dark Iron Plate
})
add("blackrock-depths", "Plugger Spazzring", {
}, {
    18653, -- Schematic: Goblin Jumper Cables XL
})
add("blackrock-depths", "Ambassador Flamelash", {
}, {
    273122, -- Blueprint: Molten Foundry
})
add("blackrock-depths", "Trash", {
}, {
    11611, -- Plans: Dark Iron Sunderer
    11614, -- Plans: Dark Iron Mail
    11615, -- Plans: Dark Iron Shoulders
    16049, -- Schematic: Dark Iron Bomb
    16048, -- Schematic: Dark Iron Rifle
    18654, -- Schematic: Gnomish Alarm-O-Bot
    16053, -- Schematic: Master Engineer's Goggles
    18661, -- Schematic: World Enlarger
    15781, -- Pattern: Black Dragonscale Leggings
    15770, -- Pattern: Black Dragonscale Shoulders
})
add("dire-maul-east", "Hydrospawn", {
}, {
    7091, -- Pattern: Truefaith Gloves
})
add("dire-maul-east", "Trash", {
    18298, -- Unbridled Leggings
}, {
})
add("dire-maul-north", "Guards Mol'dar, Fengus and Slip'kik", {
    18463, -- Ogre Pocket Knife
}, {
})
add("dire-maul-north", "Gordok Tribute Chest", {
}, {
    18655, -- Schematic: Major Recombobulator
})
add("dire-maul-north", "Knot Thimblejack's Cache", {
}, {
    18414, -- Pattern: Belt of the Archmage
    18517, -- Pattern: Chromatic Cloak
    18518, -- Pattern: Hide of the Wild
    18519, -- Pattern: Shifting Cloak
    18415, -- Pattern: Felcloth Gloves
    18416, -- Pattern: Inferno Gloves
    18417, -- Pattern: Mooncloth Gloves
    18418, -- Pattern: Cloak of Warding
    18514, -- Pattern: Girdle of Insight
    18515, -- Pattern: Mongoose Boots
    18516, -- Pattern: Swift Flight Bracers
})
add("dire-maul-north", "Trash", {
}, {
    251452, -- Plans: Martyr's Legplates
})
add("dire-maul-west", "Tendris Warpwood", {
}, {
    273120, -- Blueprint: Seed Hybridizer
})
add("dire-maul-west", "Magister Kalendris", {
}, {
    22309, -- Pattern: Big Bag of Enchantment
})
add("dire-maul-west", "Lord Hel'nurath", {
    18755, -- Xorothian Firestick
    18756, -- Dreadguard's Protector
    18754, -- Fel Hardened Bracers
    18757, -- Diabolic Mantle
}, {
})
add("dire-maul-west", "Trash", {
    18340, -- Eidolon Talisman
    18338, -- Wand of Arcane Potency
    18344, -- Stonebark Gauntlets
}, {
})
add("gnomeregan", "Grubbis", {
}, {
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253976, -- Pattern: Filigreed Pristine Circlet
    253978, -- Pattern: Filigreed Silky Circlet
    253980, -- Pattern: Filigreed Flame Circlet
    253982, -- Pattern: Filigreed Shadow Circlet
    253984, -- Pattern: Filigreed Pearly Circlet
    253986, -- Pattern: Filigreed Shining Circlet
})
add("gnomeregan", "Viscous Fallout", {
}, {
    7091, -- Pattern: Truefaith Gloves
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253976, -- Pattern: Filigreed Pristine Circlet
    253978, -- Pattern: Filigreed Silky Circlet
    253980, -- Pattern: Filigreed Flame Circlet
    253982, -- Pattern: Filigreed Shadow Circlet
    253984, -- Pattern: Filigreed Pearly Circlet
    253986, -- Pattern: Filigreed Shining Circlet
})
add("gnomeregan", "Electrocutioner 6000", {
}, {
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253976, -- Pattern: Filigreed Pristine Circlet
    253978, -- Pattern: Filigreed Silky Circlet
    253980, -- Pattern: Filigreed Flame Circlet
    253982, -- Pattern: Filigreed Shadow Circlet
    253984, -- Pattern: Filigreed Pearly Circlet
    253986, -- Pattern: Filigreed Shining Circlet
})
add("gnomeregan", "Crowd Pummeler 9-60", {
}, {
    274049, -- Schematic: 9-60 Battery Pack
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253976, -- Pattern: Filigreed Pristine Circlet
    253978, -- Pattern: Filigreed Silky Circlet
    253980, -- Pattern: Filigreed Flame Circlet
    253982, -- Pattern: Filigreed Shadow Circlet
    253984, -- Pattern: Filigreed Pearly Circlet
    253986, -- Pattern: Filigreed Shining Circlet
})
add("gnomeregan", "Mekgineer Thermaplugg", {
}, {
    4408, -- Schematic: Mechanical Squirrel
    4409, -- Schematic: Small Seaforium Charge
    4410, -- Schematic: Shadow Goggles
    4411, -- Schematic: Flame Deflector
    4412, -- Schematic: Moonsight Rifle
    4413, -- Schematic: Discombobulator Ray
    4414, -- Schematic: Portable Bronze Mortar
    4415, -- Schematic: Craftsman's Monocle
    4416, -- Schematic: Goblin Land Mine
    4417, -- Schematic: Large Seaforium Charge
    6672, -- Schematic: Flash Bomb
    6716, -- Schematic: EZ-Thro Dynamite
    7192, -- Schematic: Goblin Rocket Boots
    7742, -- Schematic: Gnomish Cloaking Device
    7560, -- Schematic: Gnomish Universal Remote
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253976, -- Pattern: Filigreed Pristine Circlet
    253978, -- Pattern: Filigreed Silky Circlet
    253980, -- Pattern: Filigreed Flame Circlet
    253982, -- Pattern: Filigreed Shadow Circlet
    253984, -- Pattern: Filigreed Pearly Circlet
    253986, -- Pattern: Filigreed Shining Circlet
})
add("gnomeregan", "Dark Iron Ambassador", {
}, {
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    253976, -- Pattern: Filigreed Pristine Circlet
    253980, -- Pattern: Filigreed Flame Circlet
    253984, -- Pattern: Filigreed Pearly Circlet
})
add("kroldok-stronghold", "Slavecrusher Grox", {
}, {
    273101, -- Blueprint: Expert Campfire
})
add("lower-blackrock-spire", "Mor Grayhoof", {
}, {
    249519, -- Formula: Frozen Heart of the Mountain
})
add("lower-blackrock-spire", "Mother Smolderweb", {
}, {
    249521, -- Formula: Dormant Heart of the Mountain
})
add("lower-blackrock-spire", "Bannok Grimaxe", {
}, {
    12838, -- Plans: Arcanite Reaper
})
add("lower-blackrock-spire", "Burning Felguard", {
    13181, -- Demonskin Gloves
    13182, -- Phase Blade
}, {
})
add("lower-blackrock-spire", "Quartermaster Zigris", {
}, {
    12835, -- Plans: Annihilator
    273115, -- Blueprint: Iron Oven
})
add("lower-blackrock-spire", "Trash", {
}, {
    14513, -- Pattern: Robe of the Archmage
    251451, -- Plans: Stalwart Helm
    15775, -- Pattern: Volcanic Shoulders
    16250, -- Formula: Enchant Weapon - Superior Striking
    16244, -- Formula: Enchant Gloves - Greater Strength
    15749, -- Pattern: Volcanic Breastplate
    13494, -- Recipe: Greater Fire Protection Potion
})
add("maraudon", "Noxxion", {
}, {
    254100, -- Pattern: Fiery Gloves
    254096, -- Pattern: Gilded Gloves
    252918, -- Pattern: Stalker's Mail Gauntlets
    251405, -- Plans: Warder's Gloves
})
add("maraudon", "Razorlash", {
}, {
    252869, -- Pattern: Warden's Leather Gauntlets
    254100, -- Pattern: Fiery Gloves
    254096, -- Pattern: Gilded Gloves
    252871, -- Pattern: Mender's Leather Gauntlets
    251407, -- Plans: Justicar's Gloves
})
add("maraudon", "Meshlok the Harvester", {
}, {
    251407, -- Plans: Justicar's Gloves
})
add("maraudon", "Celebras the Cursed", {
}, {
    251405, -- Plans: Warder's Gloves
    254098, -- Pattern: Frothing Gloves
    252920, -- Pattern: Skirmisher's Mail Gauntlets
    252868, -- Pattern: Skulker's Leather Gauntlets
})
add("maraudon", "Landslide", {
}, {
    252868, -- Pattern: Skulker's Leather Gauntlets
    252918, -- Pattern: Stalker's Mail Gauntlets
    254098, -- Pattern: Frothing Gloves
    252867, -- Pattern: Prowler's Leather Gauntlets
    254106, -- Pattern: Radiant Gloves
    252920, -- Pattern: Skirmisher's Mail Gauntlets
    252919, -- Pattern: Skycaller's Mail Gauntlets
    251404, -- Plans: Sentinel's Gloves
})
add("maraudon", "Tinkerer Gizlock", {
}, {
    254098, -- Pattern: Frothing Gloves
    252867, -- Pattern: Prowler's Leather Gauntlets
    254106, -- Pattern: Radiant Gloves
    252920, -- Pattern: Skirmisher's Mail Gauntlets
    252868, -- Pattern: Skulker's Leather Gauntlets
    251404, -- Plans: Sentinel's Gloves
})
add("maraudon", "Rotgrip", {
}, {
    252918, -- Pattern: Stalker's Mail Gauntlets
    254102, -- Pattern: Black Gloves
    254100, -- Pattern: Fiery Gloves
    252919, -- Pattern: Skycaller's Mail Gauntlets
})
add("maraudon", "Princess Theradras", {
}, {
    254100, -- Pattern: Fiery Gloves
    252868, -- Pattern: Skulker's Leather Gauntlets
    252869, -- Pattern: Warden's Leather Gauntlets
    251407, -- Plans: Justicar's Gloves
    251403, -- Plans: Officer's Gloves
})
add("razorfen-downs", "Tuten'kash", {
}, {
    251398, -- Plans: Officer's Boots
    254042, -- Pattern: Fiery Cord
    254040, -- Pattern: Frothing Cord
    251402, -- Plans: Justicar's Boots
    254038, -- Pattern: Gilded Cord
    254046, -- Pattern: Golden Cord
    252844, -- Pattern: Skulker's Leather Shoes
    252846, -- Pattern: Skycaller's Leather Shoes
    251401, -- Plans: Prefect's Boots
    252896, -- Pattern: Stalker's Mail Boots
    252847, -- Pattern: Mender's Leather Shoes
    252843, -- Pattern: Prowler's Leather Shoes
    254048, -- Pattern: Radiant Cord
    252845, -- Pattern: Warden's Leather Shoes
    251399, -- Plans: Sentinel's Boots
    251400, -- Plans: Warder's Boots
})
add("razorfen-downs", "Plaguemaw the Rotting", {
    10760, -- Swine Fists
    10766, -- Plaguerot Sprig
    274380, -- Decaying Flesh Bands
}, {
    254042, -- Pattern: Fiery Cord
    254038, -- Pattern: Gilded Cord
    252845, -- Pattern: Warden's Leather Shoes
    254044, -- Pattern: Black Cord
    254040, -- Pattern: Frothing Cord
    251398, -- Plans: Officer's Boots
    251401, -- Plans: Prefect's Boots
    252844, -- Pattern: Skulker's Leather Shoes
    252897, -- Pattern: Skycaller's Mail Boots
    252896, -- Pattern: Stalker's Mail Boots
    252847, -- Pattern: Mender's Leather Shoes
    252899, -- Pattern: Mender's Mail Boots
    252843, -- Pattern: Prowler's Leather Shoes
    252898, -- Pattern: Skirmisher's Mail Boots
    252846, -- Pattern: Skycaller's Leather Shoes
    251399, -- Plans: Sentinel's Boots
    251400, -- Plans: Warder's Boots
})
add("razorfen-downs", "Mordresh Fire Eye", {
}, {
    254044, -- Pattern: Black Cord
    254042, -- Pattern: Fiery Cord
    252843, -- Pattern: Prowler's Leather Shoes
    251402, -- Plans: Justicar's Boots
    254040, -- Pattern: Frothing Cord
    252847, -- Pattern: Mender's Leather Shoes
    254048, -- Pattern: Radiant Cord
    252898, -- Pattern: Skirmisher's Mail Boots
    252896, -- Pattern: Stalker's Mail Boots
    254046, -- Pattern: Golden Cord
    252897, -- Pattern: Skycaller's Mail Boots
    252845, -- Pattern: Warden's Leather Shoes
    251398, -- Plans: Officer's Boots
    251401, -- Plans: Prefect's Boots
    251399, -- Plans: Sentinel's Boots
    254038, -- Pattern: Gilded Cord
    252846, -- Pattern: Skycaller's Leather Shoes
    251400, -- Plans: Warder's Boots
})
add("razorfen-downs", "Glutton", {
    274385, -- Abomination Chain
}, {
    251402, -- Plans: Justicar's Boots
    252846, -- Pattern: Skycaller's Leather Shoes
    254038, -- Pattern: Gilded Cord
    252843, -- Pattern: Prowler's Leather Shoes
    252897, -- Pattern: Skycaller's Mail Boots
    252896, -- Pattern: Stalker's Mail Boots
    252845, -- Pattern: Warden's Leather Shoes
    254044, -- Pattern: Black Cord
    252847, -- Pattern: Mender's Leather Shoes
    254048, -- Pattern: Radiant Cord
    252844, -- Pattern: Skulker's Leather Shoes
    254042, -- Pattern: Fiery Cord
    254046, -- Pattern: Golden Cord
    252899, -- Pattern: Mender's Mail Boots
    251398, -- Plans: Officer's Boots
    251401, -- Plans: Prefect's Boots
    251400, -- Plans: Warder's Boots
})
add("razorfen-downs", "Ragglesnout", {
    10758, -- X'caliboar
    10767, -- Savage Boar's Guard
    10768, -- Boar Champion's Belt
}, {
    251399, -- Plans: Sentinel's Boots
    252897, -- Pattern: Skycaller's Mail Boots
    254038, -- Pattern: Gilded Cord
    252899, -- Pattern: Mender's Mail Boots
    252843, -- Pattern: Prowler's Leather Shoes
    252898, -- Pattern: Skirmisher's Mail Boots
    252845, -- Pattern: Warden's Leather Shoes
})
add("razorfen-downs", "Amnennar the Coldbringer", {
    10764, -- Deathchill Armor
    10765, -- Bonefingers
    10761, -- Coldrage Dagger
    274381, -- Coldbringer Spine
}, {
    252899, -- Pattern: Mender's Mail Boots
    252896, -- Pattern: Stalker's Mail Boots
    251402, -- Plans: Justicar's Boots
    254044, -- Pattern: Black Cord
    254042, -- Pattern: Fiery Cord
    252847, -- Pattern: Mender's Leather Shoes
    252843, -- Pattern: Prowler's Leather Shoes
    252845, -- Pattern: Warden's Leather Shoes
    251401, -- Plans: Prefect's Boots
    251400, -- Plans: Warder's Boots
    254040, -- Pattern: Frothing Cord
    252898, -- Pattern: Skirmisher's Mail Boots
    252846, -- Pattern: Skycaller's Leather Shoes
    252897, -- Pattern: Skycaller's Mail Boots
    251398, -- Plans: Officer's Boots
})
add("razorfen-downs", "Trash", {
    10581, -- Death's Head Vestment
}, {
})
add("razorfen-kraul", "Roogug", {
}, {
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253976, -- Pattern: Filigreed Pristine Circlet
    253980, -- Pattern: Filigreed Flame Circlet
    253984, -- Pattern: Filigreed Pearly Circlet
    253986, -- Pattern: Filigreed Shining Circlet
})
add("razorfen-kraul", "Aggem Thorncurse", {
}, {
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253978, -- Pattern: Filigreed Silky Circlet
})
add("razorfen-kraul", "Death Speaker Jargba", {
}, {
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253976, -- Pattern: Filigreed Pristine Circlet
})
add("razorfen-kraul", "Overlord Ramtusk", {
}, {
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
})
add("razorfen-kraul", "Agathelos the Raging", {
}, {
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253976, -- Pattern: Filigreed Pristine Circlet
})
add("razorfen-kraul", "Charlga Razorflank", {
}, {
    273103, -- Blueprint: Arcane Salvager
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253984, -- Pattern: Filigreed Pearly Circlet
})
add("razorfen-kraul", "Blind Hunter", {
}, {
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253978, -- Pattern: Filigreed Silky Circlet
    253980, -- Pattern: Filigreed Flame Circlet
    253982, -- Pattern: Filigreed Shadow Circlet
})
add("razorfen-kraul", "Earthcaller Halmgar", {
}, {
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    252815, -- Pattern: Trapper's Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253976, -- Pattern: Filigreed Pristine Circlet
    253980, -- Pattern: Filigreed Flame Circlet
    253984, -- Pattern: Filigreed Pearly Circlet
})
add("razorfen-kraul", "Trash", {
    6679, -- Armor Piercer
}, {
})
add("scarlet-monastery-armory", "Herod, The Scarlet Champion", {
    274295, -- Band of Crimson Light
}, {
    251398, -- Plans: Officer's Boots
    251399, -- Plans: Sentinel's Boots
    251400, -- Plans: Warder's Boots
    251401, -- Plans: Prefect's Boots
    251402, -- Plans: Justicar's Boots
    252843, -- Pattern: Prowler's Leather Shoes
    252844, -- Pattern: Skulker's Leather Shoes
    252845, -- Pattern: Warden's Leather Shoes
    252846, -- Pattern: Skycaller's Leather Shoes
    252847, -- Pattern: Mender's Leather Shoes
    252896, -- Pattern: Stalker's Mail Boots
    252897, -- Pattern: Skycaller's Mail Boots
    252898, -- Pattern: Skirmisher's Mail Boots
    252899, -- Pattern: Mender's Mail Boots
    254038, -- Pattern: Gilded Cord
    254040, -- Pattern: Frothing Cord
    254042, -- Pattern: Fiery Cord
    254044, -- Pattern: Black Cord
    254046, -- Pattern: Golden Cord
    254048, -- Pattern: Radiant Cord
})
add("scarlet-monastery-armory", "Trash", {
    10332, -- Scarlet Boots
    5819, -- Sunblaze Coif
    5756, -- Sliverblade
    7757, -- Windweaver Staff
    2262, -- Mark of Kern
    7729, -- Chesterfall Musket
    7736, -- Fight Club
    7755, -- Flintrock Shoulders
    7758, -- Ruthless Shiv
    7759, -- Archon Chestpiece
    7760, -- Warchief Kilt
    8225, -- Tainted Pierce
    1992, -- Swampchill Fetish
}, {
    255730, -- Manual: Surgical Tourniquet
})
add("scarlet-monastery-cathedral", "High Inquisitor Fairbanks", {
}, {
    251398, -- Plans: Officer's Boots
    251399, -- Plans: Sentinel's Boots
    251400, -- Plans: Warder's Boots
    251401, -- Plans: Prefect's Boots
    251402, -- Plans: Justicar's Boots
    252843, -- Pattern: Prowler's Leather Shoes
    252844, -- Pattern: Skulker's Leather Shoes
    252845, -- Pattern: Warden's Leather Shoes
    252846, -- Pattern: Skycaller's Leather Shoes
    252847, -- Pattern: Mender's Leather Shoes
    252896, -- Pattern: Stalker's Mail Boots
    252897, -- Pattern: Skycaller's Mail Boots
    252898, -- Pattern: Skirmisher's Mail Boots
    252899, -- Pattern: Mender's Mail Boots
    254038, -- Pattern: Gilded Cord
    254040, -- Pattern: Frothing Cord
    254042, -- Pattern: Fiery Cord
    254046, -- Pattern: Golden Cord
    254048, -- Pattern: Radiant Cord
})
add("scarlet-monastery-cathedral", "Scarlet Commander Mograine & High Inquisitor Whitemane", {
    7723, -- Mograine's Might
}, {
    251398, -- Plans: Officer's Boots
    251399, -- Plans: Sentinel's Boots
    251400, -- Plans: Warder's Boots
    251401, -- Plans: Prefect's Boots
    251402, -- Plans: Justicar's Boots
    252843, -- Pattern: Prowler's Leather Shoes
    252844, -- Pattern: Skulker's Leather Shoes
    252845, -- Pattern: Warden's Leather Shoes
    252846, -- Pattern: Skycaller's Leather Shoes
    252847, -- Pattern: Mender's Leather Shoes
    252896, -- Pattern: Stalker's Mail Boots
    252897, -- Pattern: Skycaller's Mail Boots
    252898, -- Pattern: Skirmisher's Mail Boots
    252899, -- Pattern: Mender's Mail Boots
    254038, -- Pattern: Gilded Cord
    254040, -- Pattern: Frothing Cord
    254042, -- Pattern: Fiery Cord
    254044, -- Pattern: Black Cord
    254046, -- Pattern: Golden Cord
    254048, -- Pattern: Radiant Cord
})
add("scarlet-monastery-cathedral", "Trash", {
    10328, -- Scarlet Chestpiece
    10332, -- Scarlet Boots
    5819, -- Sunblaze Coif
    5756, -- Sliverblade
    7757, -- Windweaver Staff
    2262, -- Mark of Kern
    7729, -- Chesterfall Musket
    7736, -- Fight Club
    7755, -- Flintrock Shoulders
    7758, -- Ruthless Shiv
    7759, -- Archon Chestpiece
    7760, -- Warchief Kilt
    8225, -- Tainted Pierce
    1992, -- Swampchill Fetish
}, {
})
add("scarlet-monastery-graveyard", "Interrogator Vishas", {
}, {
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
})
add("scarlet-monastery-graveyard", "Azshir the Sleepless", {
}, {
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253982, -- Pattern: Filigreed Shadow Circlet
})
add("scarlet-monastery-graveyard", "Fallen Champion", {
}, {
    251350, -- Plans: Veteran's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253976, -- Pattern: Filigreed Pristine Circlet
    253982, -- Pattern: Filigreed Shadow Circlet
    253986, -- Pattern: Filigreed Shining Circlet
})
add("scarlet-monastery-graveyard", "Ironspine", {
}, {
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    253978, -- Pattern: Filigreed Silky Circlet
    253980, -- Pattern: Filigreed Flame Circlet
    253984, -- Pattern: Filigreed Pearly Circlet
    253986, -- Pattern: Filigreed Shining Circlet
})
add("scarlet-monastery-graveyard", "Bloodmage Thalnos", {
}, {
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
})
add("scarlet-monastery-graveyard", "Trash", {
    10332, -- Scarlet Boots
    5819, -- Sunblaze Coif
    5756, -- Sliverblade
    7729, -- Chesterfall Musket
}, {
})
add("scarlet-monastery-library", "Houndmaster Loksey", {
}, {
    273109, -- Blueprint: Trapper's Workbench
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253976, -- Pattern: Filigreed Pristine Circlet
    253978, -- Pattern: Filigreed Silky Circlet
    253980, -- Pattern: Filigreed Flame Circlet
    253982, -- Pattern: Filigreed Shadow Circlet
    253986, -- Pattern: Filigreed Shining Circlet
})
add("scarlet-monastery-library", "Arcanist Doan", {
    274294, -- Library Walkers
}, {
    251398, -- Plans: Officer's Boots
    251399, -- Plans: Sentinel's Boots
    251400, -- Plans: Warder's Boots
    251401, -- Plans: Prefect's Boots
    251402, -- Plans: Justicar's Boots
    252843, -- Pattern: Prowler's Leather Shoes
    252844, -- Pattern: Skulker's Leather Shoes
    252896, -- Pattern: Stalker's Mail Boots
    252897, -- Pattern: Skycaller's Mail Boots
    252898, -- Pattern: Skirmisher's Mail Boots
    254038, -- Pattern: Gilded Cord
    254040, -- Pattern: Frothing Cord
    254042, -- Pattern: Fiery Cord
    254044, -- Pattern: Black Cord
    254046, -- Pattern: Golden Cord
    254048, -- Pattern: Radiant Cord
})
add("scarlet-monastery-library", "Trash", {
    10332, -- Scarlet Boots
    5819, -- Sunblaze Coif
    5756, -- Sliverblade
    7757, -- Windweaver Staff
    2262, -- Mark of Kern
    7729, -- Chesterfall Musket
    7736, -- Fight Club
    7755, -- Flintrock Shoulders
    7759, -- Archon Chestpiece
    8225, -- Tainted Pierce
    1992, -- Swampchill Fetish
}, {
})
add("scholomance", "Vectus", {
}, {
    273121, -- Blueprint: Sewing Machine
})
add("scholomance", "Ras Frostwhisper", {
}, {
    13521, -- Recipe: Flask of Supreme Power
    273112, -- Blueprint: Alchemy Laboratory
})
add("scholomance", "Doctor Theolen Krastinov", {
}, {
    273118, -- Blueprint: Plague Doctor's Laboratory
})
add("scholomance", "Darkmaster Gandling", {
}, {
    14514, -- Pattern: Robe of the Void
    13501, -- Recipe: Major Mana Potion
})
add("scholomance", "Death Knight Darkreaver", {
    18758, -- Specter's Blade
    18759, -- Malicious Axe
    18760, -- Necromantic Band
    18761, -- Oblivion's Touch
}, {
})
add("scholomance", "Trash", {
    16685, -- Magister's Belt
    16702, -- Dreadmist Belt
    16714, -- Wildheart Bracers
    16671, -- Bindings of Elements
    18697, -- Coldstone Slippers
    18698, -- Tattered Leather Hood
    18699, -- Icy Tomb Spaulders
    18700, -- Malefic Bracers
    18701, -- Innervating Band
    18702, -- Belt of the Ordained
    14536, -- Bonebrace Hauberk
}, {
    16254, -- Formula: Enchant Weapon - Lifestealing
    16255, -- Formula: Enchant 2H Weapon - Major Spirit
    15776, -- Pattern: Runic Leather Armor
    15773, -- Pattern: Wicked Leather Armor
    252940, -- Pattern: Pristine Scorpid Leggings
})
add("shadowfang-keep", "Fel Steeds / Shadow Charger", {
}, {
    251341, -- Plans: Guard's Chain Shirt
    251362, -- Plans: Protector's Gloves
    251363, -- Plans: Acolyte's Gloves
    251364, -- Plans: Crusader's Gloves
    252781, -- Pattern: Stormrider's Leather Gloves
    252782, -- Pattern: Wisdom's Leather Gloves
    253902, -- Pattern: Filigreed Pristine Gown
    253904, -- Pattern: Filigreed Silky Gown
    253906, -- Pattern: Filigreed Flame Gown
    253908, -- Pattern: Filigreed Shadow Gown
    253910, -- Pattern: Filigreed Pearly Gown
    253912, -- Pattern: Filigreed Shining Gown
    251381, -- Plans: Guard's Silvered Chain Helm
    251382, -- Plans: Protector's Silvered Chain Helm
    252799, -- Pattern: Trapper's Leather Hood
    252801, -- Pattern: Totemic Leather Hood
    252803, -- Pattern: Wisdom's Leather Hood
    253940, -- Pattern: Filigreed Silky Leggings
    253946, -- Pattern: Filigreed Pearly Leggings
    253948, -- Pattern: Filigreed Shining Leggings
})
add("shadowfang-keep", "Razorclaw the Butcher", {
}, {
    273096, -- Blueprint: Tanning Rack
    253938, -- Pattern: Filigreed Pristine Leggings
    253942, -- Pattern: Filigreed Flame Leggings
    253944, -- Pattern: Filigreed Shadow Leggings
})
add("shadowfang-keep", "Commander Springvale", {
}, {
    273105, -- Blueprint: Toxin Study
})
add("shadowfang-keep", "Arugal's Voidwalker", {
    5943, -- Rift Bracers
}, {
})
add("shadowfang-keep", "Fenrus the Devourer", {
}, {
    251380, -- Plans: Veteran's Silvered Chain Helm
})
add("stratholme-live", "Ezra Grimm", {
}, {
    273117, -- Blueprint: Anarchist's Workbench
})
add("stratholme-live", "Cannon Master Willey", {
}, {
    12839, -- Plans: Heartseeker
})
add("stratholme-live", "Balnazzar", {
}, {
    14512, -- Pattern: Truefaith Vestments
    13520, -- Recipe: Flask of Distilled Wisdom
})
add("stratholme-live", "Trash", {
    16685, -- Magister's Belt
    16702, -- Dreadmist Belt
    16697, -- Devout Bracers
    16714, -- Wildheart Bracers
    16710, -- Shadowcraft Bracers
    16681, -- Beaststalker's Bindings
    16671, -- Bindings of Elements
    16723, -- Lightforge Belt
}, {
    16249, -- Formula: Enchant 2H Weapon - Major Intellect
    15777, -- Pattern: Runic Leather Shoulders
    18658, -- Schematic: Ultra-Flash Shadow Reflector
    16052, -- Schematic: Voice Amplification Modulator
    12827, -- Plans: Serenity
})
add("stratholme-undead", "Baroness Anastari", {
}, {
    273124, -- Blueprint: Loom
})
add("stratholme-undead", "Maleki the Pallid", {
}, {
    12833, -- Plans: Hammer of the Titans
})
add("stratholme-undead", "Baron Rivendare", {
    22410, -- Gauntlets of Deftness
}, {
})
add("stratholme-undead", "Trash", {
    16685, -- Magister's Belt
    16702, -- Dreadmist Belt
    16697, -- Devout Bracers
    16714, -- Wildheart Bracers
    16710, -- Shadowcraft Bracers
    16681, -- Beaststalker's Bindings
    16671, -- Bindings of Elements
    16723, -- Lightforge Belt
    16736, -- Belt of Valor
}, {
    16248, -- Formula: Enchant Weapon - Unholy Weapon
    14495, -- Pattern: Ghostweave Pants
    15768, -- Pattern: Wicked Leather Belt
    254140, -- Pattern: Bottomless Reagent Bag
    12830, -- Plans: Corruption
})
add("the-deadmines", "Sneed's Shredder", {
}, {
    273092, -- Blueprint: Repair Bot
})
add("the-deadmines", "Gilnid", {
}, {
    273086, -- Blueprint: Anvil
    251340, -- Plans: Veteran's Chain Shirt
    251342, -- Plans: Protector's Chain Shirt
    251343, -- Plans: Acolyte's Chain Shirt
    251344, -- Plans: Crusader's Chain Shirt
    252771, -- Pattern: Brawler's Leather Armor
    252772, -- Pattern: Trapper's Leather Armor
    252773, -- Pattern: Defender's Leather Armor
    252774, -- Pattern: Totemic Leather Armor
    252775, -- Pattern: Stormrider's Leather Armor
    252776, -- Pattern: Wisdom's Leather Armor
})
add("the-deadmines", "Edwin VanCleef", {
}, {
    253948, -- Pattern: Filigreed Shining Leggings
    251345, -- Plans: Veteran's Chain Leggings
    251346, -- Plans: Guard's Chain Leggings
    251347, -- Plans: Protector's Chain Leggings
    251348, -- Plans: Acolyte's Chain Leggings
    251349, -- Plans: Crusader's Chain Leggings
    252792, -- Pattern: Brawler's Leather Pants
    252793, -- Pattern: Trapper's Leather Pants
    252794, -- Pattern: Defender's Leather Pants
    252795, -- Pattern: Totemic Leather Pants
    252796, -- Pattern: Stormrider's Leather Pants
    252797, -- Pattern: Wisdom's Leather Pants
    253940, -- Pattern: Filigreed Silky Leggings
    253942, -- Pattern: Filigreed Flame Leggings
    253944, -- Pattern: Filigreed Shadow Leggings
    253946, -- Pattern: Filigreed Pearly Leggings
})
add("the-deadmines", "Cookie", {
    8490, -- Cat Carrier (Siamese)
}, {
    273102, -- Blueprint: Cookie's Feast
})
add("the-deadmines", "Trash", {
    1943, -- Goblin Mail Leggings
}, {
})
add("the-drowned-city", "Trash", {
    286998, -- Deep Flora Bindings
    286999, -- Deathcrawler's Chest
    287000, -- Skin-Flayed Footguards
    287001, -- Waterlogged Shoulderpads
    287003, -- Corroded Handguards
    287004, -- Touch of the Depths
    287006, -- Resurged Axe
}, {
})
add("the-shapers-terrace", "Nanaya", {
}, {
    273116, -- Blueprint: Arcane Forge
})
add("the-shapers-terrace", "Trash", {
}, {
    252938, -- Pattern: Blue Dragonscale Helm
})
add("the-stockade", "Targorr the Dread", {
}, {
    251345, -- Plans: Veteran's Chain Leggings
    251346, -- Plans: Guard's Chain Leggings
    251347, -- Plans: Protector's Chain Leggings
    251348, -- Plans: Acolyte's Chain Leggings
    251349, -- Plans: Crusader's Chain Leggings
    252792, -- Pattern: Brawler's Leather Pants
    252793, -- Pattern: Trapper's Leather Pants
    252794, -- Pattern: Defender's Leather Pants
    252795, -- Pattern: Totemic Leather Pants
    252796, -- Pattern: Stormrider's Leather Pants
    252797, -- Pattern: Wisdom's Leather Pants
    253940, -- Pattern: Filigreed Silky Leggings
    253946, -- Pattern: Filigreed Pearly Leggings
})
add("the-stockade", "Kam Deepfury", {
}, {
    252815, -- Pattern: Trapper's Leather Helm
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253980, -- Pattern: Filigreed Flame Circlet
    253984, -- Pattern: Filigreed Pearly Circlet
})
add("the-stockade", "Hamhock", {
}, {
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
})
add("the-stockade", "Dextren Ward", {
    273817, -- Graverobber's Shovel
    273819, -- Boneslicer
    273820, -- Nightskulker Ring
}, {
    251375, -- Plans: Veteran's Silvered Chain Leggings
    251376, -- Plans: Guard's Silvered Chain Leggings
    252820, -- Pattern: Brawler's Leather Legguards
    252821, -- Pattern: Trapper's Leather Legguards
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253976, -- Pattern: Filigreed Pristine Circlet
    253978, -- Pattern: Filigreed Silky Circlet
    253980, -- Pattern: Filigreed Flame Circlet
    253982, -- Pattern: Filigreed Shadow Circlet
    253984, -- Pattern: Filigreed Pearly Circlet
    253986, -- Pattern: Filigreed Shining Circlet
})
add("the-stockade", "Bazil Thredd", {
}, {
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252815, -- Pattern: Trapper's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253978, -- Pattern: Filigreed Silky Circlet
    253980, -- Pattern: Filigreed Flame Circlet
    253982, -- Pattern: Filigreed Shadow Circlet
})
add("the-stockade", "Bruegal Ironknuckle", {
}, {
    251350, -- Plans: Veteran's Chain Helm
    251351, -- Plans: Guard's Chain Helm
    251352, -- Plans: Protector's Chain Helm
    251353, -- Plans: Acolyte's Chain Helm
    251354, -- Plans: Crusader's Chain Helm
    252814, -- Pattern: Brawler's Leather Helm
    252816, -- Pattern: Defender's Leather Helm
    252817, -- Pattern: Totemic Leather Helm
    252818, -- Pattern: Stormrider's Leather Helm
    252819, -- Pattern: Wisdom's Leather Helm
    253976, -- Pattern: Filigreed Pristine Circlet
    253978, -- Pattern: Filigreed Silky Circlet
    253980, -- Pattern: Filigreed Flame Circlet
    253984, -- Pattern: Filigreed Pearly Circlet
    253986, -- Pattern: Filigreed Shining Circlet
})
add("the-temple-of-atalhakkar", "Jammal'an the Prophet", {
}, {
    254102, -- Pattern: Black Gloves
    252919, -- Pattern: Skycaller's Mail Gauntlets
    252918, -- Pattern: Stalker's Mail Gauntlets
    252869, -- Pattern: Warden's Leather Gauntlets
    251405, -- Plans: Warder's Gloves
    273119, -- Blueprint: Fishing Hut
})
add("the-temple-of-atalhakkar", "Shade of Eranikus", {
}, {
    254106, -- Pattern: Radiant Gloves
    252919, -- Pattern: Skycaller's Mail Gauntlets
    251403, -- Plans: Officer's Gloves
})
add("the-temple-of-atalhakkar", "Avatar of Hakkar", {
}, {
    252871, -- Pattern: Mender's Leather Gauntlets
})
add("the-temple-of-atalhakkar", "Trash", {
}, {
    15733, -- Pattern: Green Dragonscale Leggings
    16216, -- Formula: Enchant Cloak - Greater Resistance
})
add("uldaman", "The Lost Dwarves", {
}, {
    251400, -- Plans: Warder's Boots
    252896, -- Pattern: Stalker's Mail Boots
})
add("uldaman", "Ironaya", {
    274484, -- Axe of Inevitable Ruin
}, {
})
add("uldaman", "Obsidian Sentinel", {
    274430, -- Rock Sentinel Slicer
    274428, -- Dark Golem Breastplate
    274425, -- White Obsidian Wand
    274485, -- Axe of Lingering Dread
}, {
    251400, -- Plans: Warder's Boots
})
add("uldaman", "Ancient Stone Keeper", {
    274431, -- Sandstorm Staff
}, {
})
add("uldaman", "Galgann Firehammer", {
}, {
    251402, -- Plans: Justicar's Boots
})
add("uldaman", "Archaedas", {
    9413, -- The Rockpounder
    9418, -- Stoneslayer
    274432, -- Stone Keeper Spire
}, {
    252868, -- Pattern: Skulker's Leather Gauntlets
    254100, -- Pattern: Fiery Gloves
    252871, -- Pattern: Mender's Leather Gauntlets
    254096, -- Pattern: Gilded Gloves
    254106, -- Pattern: Radiant Gloves
    252870, -- Pattern: Skycaller's Leather Gauntlets
    252919, -- Pattern: Skycaller's Mail Gauntlets
    251404, -- Plans: Sentinel's Gloves
    251405, -- Plans: Warder's Gloves
})
add("uldaman", "Trash", {
    9425, -- Pendulum of Doom
    9431, -- Papal Fez
    9429, -- Miner's Hat of the Deep
    9424, -- Ginn-su Sword
    9427, -- Stonevault Bonebreaker
    9426, -- Monolithic Bow
    9422, -- Shadowforge Bushmaster
    9465, -- Digmaster 5000
    9423, -- The Jackhammer
    9430, -- Spaulders of a Lost Age
    9432, -- Skullplate Bracers
}, {
})
add("upper-blackrock-spire", "Pyroguard Emberseer", {
}, {
    249520, -- Formula: Molten Heart of the Mountain
})
add("upper-blackrock-spire", "Solakar Flamewreath", {
}, {
    18657, -- Schematic: Hyper-Radiant Flame Reflector
})
add("upper-blackrock-spire", "Goraluk Anvilcrack", {
}, {
    12834, -- Plans: Arcanite Champion
    12837, -- Plans: Masterwork Stormhammer
    12728, -- Pattern: Invulnerable Mail
})
add("upper-blackrock-spire", "Gyth", {
}, {
    13522, -- Recipe: Flask of Chromatic Resistance
})
add("upper-blackrock-spire", "The Beast", {
}, {
    273109, -- Blueprint: Trapper's Workbench
})
add("upper-blackrock-spire", "General Drakkisath", {
}, {
    15730, -- Pattern: Red Dragonscale Breastplate
    13519, -- Recipe: Flask of the Titans
})
add("upper-blackrock-spire", "Trash", {
    16696, -- Devout Belt
    16713, -- Shadowcraft Belt
    16735, -- Bracers of Valor
    16717, -- Wildheart Gloves
    16673, -- Cord of Elements
    16680, -- Beaststalker's Belt
    16703, -- Dreadmist Bracers
    16683, -- Magister's Bindings
    16685, -- Magister's Belt
    16736, -- Belt of Valor
    16681, -- Beaststalker's Bindings
    16710, -- Shadowcraft Bracers
    16716, -- Wildheart Belt
    13260, -- Wind Dancer Boots
}, {
    16247, -- Formula: Enchant 2H Weapon - Superior Impact
})
add("wailing-caverns", "Lord Cobrahn", {
}, {
    252782, -- Pattern: Wisdom's Leather Gloves
})
add("wailing-caverns", "Lady Anacondra", {
    6446, -- Snakeskin Bag
}, {
    273098, -- Blueprint: Field Guide
})
add("wailing-caverns", "Lord Pythas", {
}, {
    253938, -- Pattern: Filigreed Pristine Leggings
    253940, -- Pattern: Filigreed Silky Leggings
    253946, -- Pattern: Filigreed Pearly Leggings
})
add("wailing-caverns", "Skum", {
}, {
    253944, -- Pattern: Filigreed Shadow Leggings
})
add("wailing-caverns", "Lord Serpentis", {
}, {
    273087, -- Blueprint: Journeyman Campfire
    253942, -- Pattern: Filigreed Flame Leggings
})
add("wailing-caverns", "Verdan the Everliving", {
}, {
    253948, -- Pattern: Filigreed Shining Leggings
})
add("wailing-caverns", "Mutanus the Devourer", {
}, {
    252798, -- Pattern: Brawler's Leather Hood
})
add("wailing-caverns", "Deviate Faerie Dragon", {
}, {
    252781, -- Pattern: Stormrider's Leather Gloves
})
add("zulfarrak", "Theka the Martyr", {
}, {
    254098, -- Pattern: Frothing Gloves
    254096, -- Pattern: Gilded Gloves
    252920, -- Pattern: Skirmisher's Mail Gauntlets
    251403, -- Plans: Officer's Gloves
})
add("zulfarrak", "Antu'sul", {
}, {
    251407, -- Plans: Justicar's Gloves
    252920, -- Pattern: Skirmisher's Mail Gauntlets
    252869, -- Pattern: Warden's Leather Gauntlets
    252868, -- Pattern: Skulker's Leather Gauntlets
    252870, -- Pattern: Skycaller's Leather Gauntlets
    251403, -- Plans: Officer's Gloves
    251405, -- Plans: Warder's Gloves
})
add("zulfarrak", "Witch Doctor Zum'rah", {
}, {
    252868, -- Pattern: Skulker's Leather Gauntlets
    252918, -- Pattern: Stalker's Mail Gauntlets
    252869, -- Pattern: Warden's Leather Gauntlets
    251403, -- Plans: Officer's Gloves
    252871, -- Pattern: Mender's Leather Gauntlets
    254106, -- Pattern: Radiant Gloves
    252870, -- Pattern: Skycaller's Leather Gauntlets
    251404, -- Plans: Sentinel's Gloves
    251405, -- Plans: Warder's Gloves
})
add("zulfarrak", "Nekrum Gutchewer", {
}, {
    252871, -- Pattern: Mender's Leather Gauntlets
    252868, -- Pattern: Skulker's Leather Gauntlets
    251400, -- Plans: Warder's Boots
})
add("zulfarrak", "Shadowpriest Sezz'ziz", {
}, {
    254102, -- Pattern: Black Gloves
    251404, -- Plans: Sentinel's Gloves
    254098, -- Pattern: Frothing Gloves
    252919, -- Pattern: Skycaller's Mail Gauntlets
    252918, -- Pattern: Stalker's Mail Gauntlets
    251407, -- Plans: Justicar's Gloves
    251403, -- Plans: Officer's Gloves
})
add("zulfarrak", "Sergeant Bly", {
}, {
    252896, -- Pattern: Stalker's Mail Boots
    251399, -- Plans: Sentinel's Boots
    251400, -- Plans: Warder's Boots
    251402, -- Plans: Justicar's Boots
})
add("zulfarrak", "Gahz'rilla", {
    9467, -- Gahz'rilla Fang
}, {
    254096, -- Pattern: Gilded Gloves
    252871, -- Pattern: Mender's Leather Gauntlets
    254106, -- Pattern: Radiant Gloves
    254098, -- Pattern: Frothing Gloves
    252867, -- Pattern: Prowler's Leather Gauntlets
    252868, -- Pattern: Skulker's Leather Gauntlets
    252869, -- Pattern: Warden's Leather Gauntlets
})
add("zulfarrak", "Zerillis", {
}, {
    251400, -- Plans: Warder's Boots
})
add("zulfarrak", "Dustwraith", {
}, {
    251399, -- Plans: Sentinel's Boots
})
add("zulfarrak", "Ruuzlu", {
}, {
    252919, -- Pattern: Skycaller's Mail Gauntlets
    254100, -- Pattern: Fiery Gloves
    252869, -- Pattern: Warden's Leather Gauntlets
    254102, -- Pattern: Black Gloves
    254096, -- Pattern: Gilded Gloves
    252870, -- Pattern: Skycaller's Leather Gauntlets
    252918, -- Pattern: Stalker's Mail Gauntlets
    251407, -- Plans: Justicar's Gloves
    251405, -- Plans: Warder's Gloves
})
add("zulfarrak", "Chief Ukorz Sandscalp", {
}, {
    254100, -- Pattern: Fiery Gloves
    254096, -- Pattern: Gilded Gloves
    254102, -- Pattern: Black Gloves
    251407, -- Plans: Justicar's Gloves
    254098, -- Pattern: Frothing Gloves
    252871, -- Pattern: Mender's Leather Gauntlets
    252867, -- Pattern: Prowler's Leather Gauntlets
    254106, -- Pattern: Radiant Gloves
    251404, -- Plans: Sentinel's Gloves
    251405, -- Plans: Warder's Gloves
})
