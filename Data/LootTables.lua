-- Rollsy loot tables: every WoW: Forever dungeon and raid.
-- Rollsy stores item IDs only; names, icons, slots and quality come from the game client.
-- The item names in comments are there for maintainers.
--
-- Compiled 2026-12-23 from Wowhead (WoW: Forever dungeon journal) and Icy Veins.
-- `source` says which site each table follows. Quest items are left out.

local _, Rollsy = ...

Rollsy.LootTables = {
    ["ragefire-chasm"] = {
        name = "Ragefire Chasm",
        kind = "dungeon",
        minLevel = 13, maxLevel = 18,
        source = "Wowhead",
        bosses = {
            {
                name = "Oggleflint",
                gear = {
                    272996, -- Trogg Scepter
                    272999, -- Barbaric Crossbow
                    272998, -- Bone Knuckles
                },
                recipes = {
                    251360, -- Plans: Veteran's Gloves
                    252777, -- Pattern: Brawler's Leather Gloves
                    251364, -- Plans: Crusader's Gloves
                    251362, -- Plans: Protector's Gloves
                    252780, -- Pattern: Totemic Leather Gloves
                    253906, -- Pattern: Filigreed Flame Gown
                    252778, -- Pattern: Trapper's Leather Gloves
                    252781, -- Pattern: Stormrider's Leather Gloves
                    252782, -- Pattern: Wisdom's Leather Gloves
                    253912, -- Pattern: Filigreed Shining Gown
                    251341, -- Plans: Guard's Chain Shirt
                    251363, -- Plans: Acolyte's Gloves
                    253902, -- Pattern: Filigreed Pristine Gown
                    253908, -- Pattern: Filigreed Shadow Gown
                    253910, -- Pattern: Filigreed Pearly Gown
                },
            },
            {
                name = "Taragaman the Hungerer",
                gear = {
                    14148, -- Crystalline Cuffs
                    14149, -- Subterranean Cape
                    14145, -- Cursed Felblade
                    15508, -- Grunt's Cape
                },
                recipes = {
                    252779, -- Pattern: Defender's Leather Gloves
                    251361, -- Plans: Guard's Gloves
                    251364, -- Plans: Crusader's Gloves
                    251362, -- Plans: Protector's Gloves
                    252780, -- Pattern: Totemic Leather Gloves
                    253904, -- Pattern: Filigreed Silky Gown
                    252778, -- Pattern: Trapper's Leather Gloves
                    252781, -- Pattern: Stormrider's Leather Gloves
                    252782, -- Pattern: Wisdom's Leather Gloves
                    253912, -- Pattern: Filigreed Shining Gown
                    251341, -- Plans: Guard's Chain Shirt
                    251363, -- Plans: Acolyte's Gloves
                    253902, -- Pattern: Filigreed Pristine Gown
                    253908, -- Pattern: Filigreed Shadow Gown
                    253910, -- Pattern: Filigreed Pearly Gown
                },
            },
            {
                name = "Jergosh the Invoker",
                gear = {
                    14150, -- Robe of Evocation
                    14147, -- Cavedweller Bracers
                    14151, -- Chanting Blade
                },
                recipes = {
                    251360, -- Plans: Veteran's Gloves
                    252777, -- Pattern: Brawler's Leather Gloves
                    251361, -- Plans: Guard's Gloves
                    251364, -- Plans: Crusader's Gloves
                    253906, -- Pattern: Filigreed Flame Gown
                    253904, -- Pattern: Filigreed Silky Gown
                    252778, -- Pattern: Trapper's Leather Gloves
                    252781, -- Pattern: Stormrider's Leather Gloves
                    252782, -- Pattern: Wisdom's Leather Gloves
                    253912, -- Pattern: Filigreed Shining Gown
                    251341, -- Plans: Guard's Chain Shirt
                    251363, -- Plans: Acolyte's Gloves
                    253902, -- Pattern: Filigreed Pristine Gown
                    253908, -- Pattern: Filigreed Shadow Gown
                    253910, -- Pattern: Filigreed Pearly Gown
                },
            },
            {
                name = "Bazzalan",
                gear = {
                    273005, -- Satyrskin Cloak
                    273003, -- Searing Dagger
                    273007, -- Chasm Walkers
                },
                recipes = {
                    251362, -- Plans: Protector's Gloves
                    252780, -- Pattern: Totemic Leather Gloves
                    253906, -- Pattern: Filigreed Flame Gown
                    253904, -- Pattern: Filigreed Silky Gown
                    252778, -- Pattern: Trapper's Leather Gloves
                    252781, -- Pattern: Stormrider's Leather Gloves
                    252782, -- Pattern: Wisdom's Leather Gloves
                    253912, -- Pattern: Filigreed Shining Gown
                    251341, -- Plans: Guard's Chain Shirt
                    251363, -- Plans: Acolyte's Gloves
                    253902, -- Pattern: Filigreed Pristine Gown
                    253908, -- Pattern: Filigreed Shadow Gown
                    253910, -- Pattern: Filigreed Pearly Gown
                },
            },
        },
    },
    ["the-hall-of-thanes"] = {
        name = "Hall of Thanes",
        kind = "dungeon",
        minLevel = 13, maxLevel = 20,
        source = "Wowhead",
        bosses = {
            {
                name = "Faldrim Anvilmar",
                gear = {
                    271097, -- Spiritwraith Drape
                    270227, -- Ephemeral Choker
                    271096, -- Aetherwisp Bracers
                },
            },
            {
                name = "Magmatus",
                gear = {
                    270230, -- Kindlegem Girdle
                    271095, -- Fang of Magmatus
                    270231, -- Flamefist Grips
                },
            },
            {
                name = "Plunder",
                gear = {
                    270229, -- Treads of the Protector Golem
                    270228, -- Golemheart Stave
                    271098, -- Golemguard Chest
                },
            },
            {
                name = "Durgen Dirgehammer",
                gear = {
                    270256, -- Durgen's Crescent Axe
                    270260, -- Direhammer Leggings
                    270261, -- Robes of the Disgraced Thane
                },
            },
        },
    },
    ["ruins-of-lordaeron"] = {
        name = "Ruins of Lordaeron",
        kind = "dungeon",
        minLevel = 15, maxLevel = 22,
        source = "Wowhead",
        bosses = {
            {
                name = "Witherfang",
                gear = {
                    271203, -- Segmented Spider Leg
                    271202, -- Witherbite Bracers
                    271201, -- Atrophic Girdle
                },
            },
            {
                name = "The Baron",
                gear = {
                    280438, -- Abominable Head
                    271206, -- Leftover Abomination Skin
                    271204, -- Meathook Slicer
                    271205, -- Abomination Bones
                },
            },
            {
                name = "Viktor The Vile",
                gear = {
                    271211, -- Vilewalkers
                    271212, -- Bloodied Chestwraps
                    271218, -- Vileblood Scimitar
                },
            },
            {
                name = "The Abandoned",
                gear = {
                    271207, -- Rotmender's Leggings
                    271216, -- Scepter of the Abandoned
                    271208, -- Grip of Fear
                },
            },
            {
                name = "Bjork",
                gear = {
                    271210, -- Tuskwrap Belt
                    271217, -- Corpse Chopper
                    271209, -- Bonerust Leggings
                },
            },
            {
                name = "Rath'Mael",
                gear = {
                    271213, -- Mirror of Rath'mael
                    271215, -- Coldspire Staff
                    271214, -- Rotmender's Treads
                },
                recipes = {
                    273085, -- Blueprint: Fermenter
                    273103, -- Blueprint: Arcane Salvager
                },
            },
        },
        trash = {
            6641, -- Haunting Blade
            6642, -- Phantom Armor
            286978, -- Rotmender's Garb
            286979, -- Rotmender's Gloves
            286980, -- Rotmender's Sash
            286977, -- Sword of the Fallen
            286981, -- Death Bindings
        },
    },
    ["wailing-caverns"] = {
        name = "Wailing Caverns",
        kind = "dungeon",
        minLevel = 15, maxLevel = 24,
        source = "Wowhead",
        bosses = {
            {
                name = "Kresh",
                gear = {
                    6447, -- Worn Turtle Shell Shield
                    13245, -- Kresh's Back
                    273084, -- Cloak of Hermitic Bliss
                },
            },
            {
                name = "Lady Anacondra",
                gear = {
                    5404, -- Serpent's Shoulders
                    10412, -- Belt of the Fang
                    273088, -- Snake Eye Kaleidoscope
                },
            },
            {
                name = "Lord Cobrahn",
                gear = {
                    6465, -- Robe of the Moccasin
                    6460, -- Cobrahn's Grasp
                    10410, -- Leggings of the Fang
                },
            },
            {
                name = "Lord Pythas",
                gear = {
                    6473, -- Armor of the Fang
                    6472, -- Stinging Viper
                    273089, -- Slither Cord
                },
            },
            {
                name = "Skum",
                gear = {
                    6449, -- Glowing Lizardscale Cloak
                    6448, -- Tail Spike
                    273137, -- Skum's Bucket
                },
            },
            {
                name = "Lord Serpentis",
                gear = {
                    6459, -- Savage Trodders
                    10411, -- Footpads of the Fang
                    5970, -- Serpent Gloves
                    6469, -- Venomstrike
                },
            },
            {
                name = "Verdan the Everliving",
                gear = {
                    6630, -- Seedcloud Buckler
                    6631, -- Living Root
                    6629, -- Sporid Cape
                },
            },
            {
                name = "Mutanus the Devourer",
                gear = {
                    6461, -- Slime-encrusted Pads
                    6463, -- Deep Fathom Ring
                    6627, -- Mutant Scale Breastplate
                },
            },
        },
        trash = {
            6632, -- Feyscale Cloak
            5243, -- Firebelcher
            10413, -- Gloves of the Fang
        },
    },
    ["the-deadmines"] = {
        name = "The Deadmines",
        kind = "dungeon",
        minLevel = 17, maxLevel = 26,
        source = "Wowhead",
        bosses = {
            {
                name = "Rhahk'Zor",
                gear = {
                    5187, -- Rhahk'Zor's Hammer
                    872, -- Rockslicer
                    273289, -- Ogre Loincloth
                },
                recipes = {
                    251362, -- Plans: Protector's Gloves
                    251363, -- Plans: Acolyte's Gloves
                    251364, -- Plans: Crusader's Gloves
                    252780, -- Pattern: Totemic Leather Gloves
                    253912, -- Pattern: Filigreed Shining Gown
                    252782, -- Pattern: Wisdom's Leather Gloves
                    253906, -- Pattern: Filigreed Flame Gown
                    252781, -- Pattern: Stormrider's Leather Gloves
                    253908, -- Pattern: Filigreed Shadow Gown
                    253910, -- Pattern: Filigreed Pearly Gown
                    251360, -- Plans: Veteran's Gloves
                    253902, -- Pattern: Filigreed Pristine Gown
                    252778, -- Pattern: Trapper's Leather Gloves
                    252779, -- Pattern: Defender's Leather Gloves
                    251341, -- Plans: Guard's Chain Shirt
                },
            },
            {
                name = "Sneed's Shredder",
                gear = {
                    2169, -- Buzzer Blade
                    1937, -- Buzz Saw
                    285292, -- Dull Sawblade
                    5195, -- Gold-flecked Gloves
                    5194, -- Taskmaster Axe
                    273293, -- Bandsaw Wristbands
                },
                recipes = {
                    253904, -- Pattern: Filigreed Silky Gown
                    251361, -- Plans: Guard's Gloves
                    251363, -- Plans: Acolyte's Gloves
                    251364, -- Plans: Crusader's Gloves
                    252780, -- Pattern: Totemic Leather Gloves
                    253912, -- Pattern: Filigreed Shining Gown
                    252781, -- Pattern: Stormrider's Leather Gloves
                    253908, -- Pattern: Filigreed Shadow Gown
                    253910, -- Pattern: Filigreed Pearly Gown
                    251360, -- Plans: Veteran's Gloves
                    253902, -- Pattern: Filigreed Pristine Gown
                    252778, -- Pattern: Trapper's Leather Gloves
                    251341, -- Plans: Guard's Chain Shirt
                },
            },
            {
                name = "Gilnid",
                gear = {
                    5199, -- Smelting Pants
                    1156, -- Lavishly Jeweled Ring
                    273297, -- Goblin Hammer
                },
                recipes = {
                    253904, -- Pattern: Filigreed Silky Gown
                    252777, -- Pattern: Brawler's Leather Gloves
                    251363, -- Plans: Acolyte's Gloves
                    251364, -- Plans: Crusader's Gloves
                    252780, -- Pattern: Totemic Leather Gloves
                    252782, -- Pattern: Wisdom's Leather Gloves
                    253906, -- Pattern: Filigreed Flame Gown
                    253908, -- Pattern: Filigreed Shadow Gown
                    253910, -- Pattern: Filigreed Pearly Gown
                    251360, -- Plans: Veteran's Gloves
                    253902, -- Pattern: Filigreed Pristine Gown
                    252778, -- Pattern: Trapper's Leather Gloves
                    252779, -- Pattern: Defender's Leather Gloves
                    251341, -- Plans: Guard's Chain Shirt
                },
            },
            {
                name = "Mr. Smite",
                gear = {
                    5192, -- Thief's Blade
                    5196, -- Smite's Reaver
                    7230, -- Smite's Mighty Hammer
                    284715, -- First Mate Band
                },
                recipes = {
                    252777, -- Pattern: Brawler's Leather Gloves
                    251362, -- Plans: Protector's Gloves
                    251361, -- Plans: Guard's Gloves
                    251363, -- Plans: Acolyte's Gloves
                    252780, -- Pattern: Totemic Leather Gloves
                    252782, -- Pattern: Wisdom's Leather Gloves
                    253906, -- Pattern: Filigreed Flame Gown
                    252781, -- Pattern: Stormrider's Leather Gloves
                    253908, -- Pattern: Filigreed Shadow Gown
                    253910, -- Pattern: Filigreed Pearly Gown
                    253902, -- Pattern: Filigreed Pristine Gown
                    252778, -- Pattern: Trapper's Leather Gloves
                    252779, -- Pattern: Defender's Leather Gloves
                    251341, -- Plans: Guard's Chain Shirt
                },
            },
            {
                name = "Captain Greenskin",
                gear = {
                    5201, -- Emberstone Staff
                    5200, -- Impaling Harpoon
                    10403, -- Blackened Defias Belt
                },
                recipes = {
                    251361, -- Plans: Guard's Gloves
                    251364, -- Plans: Crusader's Gloves
                    253912, -- Pattern: Filigreed Shining Gown
                    253906, -- Pattern: Filigreed Flame Gown
                    252781, -- Pattern: Stormrider's Leather Gloves
                    251360, -- Plans: Veteran's Gloves
                    253902, -- Pattern: Filigreed Pristine Gown
                    252778, -- Pattern: Trapper's Leather Gloves
                    252779, -- Pattern: Defender's Leather Gloves
                    251341, -- Plans: Guard's Chain Shirt
                },
            },
            {
                name = "Edwin VanCleef",
                gear = {
                    5193, -- Cape of the Brotherhood
                    5202, -- Corsair's Overshirt
                    10399, -- Blackened Defias Armor
                    5191, -- Cruel Barb
                },
                recipes = {
                    253938, -- Pattern: Filigreed Pristine Leggings
                    251380, -- Plans: Veteran's Silvered Chain Helm
                    252801, -- Pattern: Totemic Leather Hood
                    252802, -- Pattern: Stormrider's Leather Hood
                    251382, -- Plans: Protector's Silvered Chain Helm
                    251383, -- Plans: Acolyte's Silvered Chain Helm
                    252798, -- Pattern: Brawler's Leather Hood
                    252799, -- Pattern: Trapper's Leather Hood
                    252800, -- Pattern: Defender's Leather Hood
                    252803, -- Pattern: Wisdom's Leather Hood
                },
            },
            {
                name = "Cookie",
                gear = {
                    5197, -- Cookie's Tenderizer
                    5198, -- Cookie's Stirring Rod
                    273298, -- Lookie's Spyglass
                },
                recipes = {
                    251362, -- Plans: Protector's Gloves
                    253912, -- Pattern: Filigreed Shining Gown
                    252782, -- Pattern: Wisdom's Leather Gloves
                    253906, -- Pattern: Filigreed Flame Gown
                    252781, -- Pattern: Stormrider's Leather Gloves
                    253908, -- Pattern: Filigreed Shadow Gown
                    253910, -- Pattern: Filigreed Pearly Gown
                    251360, -- Plans: Veteran's Gloves
                    252778, -- Pattern: Trapper's Leather Gloves
                    252779, -- Pattern: Defender's Leather Gloves
                    251341, -- Plans: Guard's Chain Shirt
                },
            },
            {
                name = "Miner Johnson",
                rare = true,
                gear = {
                    5444, -- Miner's Cape
                    5443, -- Gold-plated Buckler
                },
                recipes = {
                    252779, -- Pattern: Defender's Leather Gloves
                },
            },
        },
        trash = {
            1951, -- Blackwater Cutlass
            10402, -- Blackened Defias Boots
            10400, -- Blackened Defias Leggings
            10401, -- Blackened Defias Gloves
            1929, -- Silk-threaded Trousers
            1936, -- Goblin Screwdriver
            1934, -- Stonemason Trousers
        },
    },
    ["shadowfang-keep"] = {
        name = "Shadowfang Keep",
        kind = "dungeon",
        minLevel = 20, maxLevel = 30,
        source = "Wowhead",
        bosses = {
            {
                name = "Rethilgore",
                gear = {
                    5254, -- Rugged Spaulders
                    273457, -- Sorcerer Collar
                    273456, -- Cell Keeper's Claws
                },
            },
            {
                name = "Fel Steeds / Shadow Charger",
                gear = {
                    932, -- Fel Steed Saddlebags
                    6341, -- Eerie Stable Lantern
                },
            },
            {
                name = "Razorclaw the Butcher",
                gear = {
                    1292, -- Butcher's Cleaver
                    6633, -- Butcher's Slicer
                    6226, -- Bloody Apron
                },
            },
            {
                name = "Baron Silverlaine",
                gear = {
                    273637, -- Blade of Silverlaine
                    6323, -- Baron's Scepter
                    6321, -- Silverlaine's Family Seal
                },
            },
            {
                name = "Commander Springvale",
                gear = {
                    3191, -- Arced War Axe
                    6320, -- Commander's Crest
                    273643, -- Worgenbane Talisman
                    6341, -- Eerie Stable Lantern
                },
            },
            {
                name = "Odo the Blindwatcher",
                gear = {
                    6319, -- Girdle of the Blindwatcher
                    6318, -- Odo's Ley Staff
                    273645, -- Blindwatcher's Sight
                },
            },
            {
                name = "Fenrus the Devourer",
                gear = {
                    6340, -- Fenrus' Hide
                    3230, -- Black Wolf Bracers
                    273646, -- Half-Eaten Boots
                },
            },
            {
                name = "Wolf Master Nandos",
                gear = {
                    3748, -- Feline Mantle
                    6314, -- Wolfmaster Cape
                    273647, -- Worgpelt Leggings
                },
            },
            {
                name = "Archmage Arugal",
                gear = {
                    6392, -- Belt of Arugal
                    6324, -- Robes of Arugal
                    6220, -- Meteor Shard
                },
            },
            {
                name = "Deathsworn Captain",
                rare = true,
                gear = {
                    6641, -- Haunting Blade
                    6642, -- Phantom Armor
                },
            },
        },
        trash = {
            3194, -- Black Malice
            1483, -- Face Smasher
            1484, -- Witching Stave
            1974, -- Mindthrust Bracers
            1318, -- Night Reaver
            1935, -- Assassin's Blade
            2807, -- Guillotine Axe
            1482, -- Shadowfang
            2205, -- Duskbringer
            1489, -- Gloomshroud Armor
            2292, -- Necrology Robes
        },
    },
    ["blackfathom-deeps"] = {
        name = "Blackfathom Deeps",
        kind = "dungeon",
        minLevel = 24, maxLevel = 32,
        source = "Wowhead",
        bosses = {
            {
                name = "Ghamoo-Ra",
                gear = {
                    6908, -- Ghamoo-ra's Bind
                    6907, -- Tortoise Armor
                    273839, -- Spiked Shell Band
                },
                recipes = {
                    252801, -- Pattern: Totemic Leather Hood
                    251382, -- Plans: Protector's Silvered Chain Helm
                    253940, -- Pattern: Filigreed Silky Leggings
                    251384, -- Plans: Crusader's Silvered Chain Helm
                    252798, -- Pattern: Brawler's Leather Hood
                    253946, -- Pattern: Filigreed Pearly Leggings
                    251381, -- Plans: Guard's Silvered Chain Helm
                    252800, -- Pattern: Defender's Leather Hood
                    251380, -- Plans: Veteran's Silvered Chain Helm
                    252803, -- Pattern: Wisdom's Leather Hood
                    253938, -- Pattern: Filigreed Pristine Leggings
                    253942, -- Pattern: Filigreed Flame Leggings
                    253944, -- Pattern: Filigreed Shadow Leggings
                    251383, -- Plans: Acolyte's Silvered Chain Helm
                },
            },
            {
                name = "Lady Sarevess",
                gear = {
                    11121, -- Darkwater Talwar
                    888, -- Naga Battle Gloves
                    3078, -- Naga Heartpiercer
                },
                recipes = {
                    253948, -- Pattern: Filigreed Shining Leggings
                    252802, -- Pattern: Stormrider's Leather Hood
                    252799, -- Pattern: Trapper's Leather Hood
                    251382, -- Plans: Protector's Silvered Chain Helm
                    253940, -- Pattern: Filigreed Silky Leggings
                    251384, -- Plans: Crusader's Silvered Chain Helm
                    252798, -- Pattern: Brawler's Leather Hood
                    253946, -- Pattern: Filigreed Pearly Leggings
                    251381, -- Plans: Guard's Silvered Chain Helm
                    252800, -- Pattern: Defender's Leather Hood
                    251380, -- Plans: Veteran's Silvered Chain Helm
                    252803, -- Pattern: Wisdom's Leather Hood
                    253938, -- Pattern: Filigreed Pristine Leggings
                    253942, -- Pattern: Filigreed Flame Leggings
                    253944, -- Pattern: Filigreed Shadow Leggings
                    251383, -- Plans: Acolyte's Silvered Chain Helm
                },
            },
            {
                name = "Gelihast",
                gear = {
                    273840, -- Cursed Murloc Eye
                    252513, -- Trapper's Leather Helm
                    252514, -- Stormrider's Leather Helm
                    252512, -- Brawler's Leather Helm
                    252456, -- Totemic Leather Helm
                    252455, -- Defender's Leather Helm
                    252515, -- Wisdom's Leather Helm
                },
                recipes = {
                    253978, -- Pattern: Filigreed Silky Circlet
                    253980, -- Pattern: Filigreed Flame Circlet
                    252825, -- Pattern: Wisdom's Leather Leggings
                    253976, -- Pattern: Filigreed Pristine Circlet
                    252820, -- Pattern: Brawler's Leather Legguards
                    253982, -- Pattern: Filigreed Shadow Circlet
                    251375, -- Plans: Veteran's Silvered Chain Leggings
                    251376, -- Plans: Guard's Silvered Chain Leggings
                    252821, -- Pattern: Trapper's Leather Legguards
                    251377, -- Plans: Protector's Silvered Chain Leggings
                    251378, -- Plans: Acolyte's Silvered Chain Leggings
                    251379, -- Plans: Crusader's Silvered Chain Leggings
                    252822, -- Pattern: Defender's Leather Kilt
                    252823, -- Pattern: Totemic Leather Leggings
                    252824, -- Pattern: Stormrider's Leather Kilt
                    253986, -- Pattern: Filigreed Shining Circlet
                },
            },
            {
                name = "Twilight Lord Kelris",
                gear = {
                    1155, -- Rod of the Sleepwalker
                    6903, -- Gaze Dreamer Pants
                    273846, -- Twilight Lord Girdle
                    252513, -- Trapper's Leather Helm
                    252514, -- Stormrider's Leather Helm
                    252512, -- Brawler's Leather Helm
                    252456, -- Totemic Leather Helm
                    252455, -- Defender's Leather Helm
                    252515, -- Wisdom's Leather Helm
                },
                recipes = {
                    253984, -- Pattern: Filigreed Pearly Circlet
                    253980, -- Pattern: Filigreed Flame Circlet
                    252825, -- Pattern: Wisdom's Leather Leggings
                    253976, -- Pattern: Filigreed Pristine Circlet
                    252820, -- Pattern: Brawler's Leather Legguards
                    253982, -- Pattern: Filigreed Shadow Circlet
                    251375, -- Plans: Veteran's Silvered Chain Leggings
                    251376, -- Plans: Guard's Silvered Chain Leggings
                    252821, -- Pattern: Trapper's Leather Legguards
                    251377, -- Plans: Protector's Silvered Chain Leggings
                    251378, -- Plans: Acolyte's Silvered Chain Leggings
                    251379, -- Plans: Crusader's Silvered Chain Leggings
                    252822, -- Pattern: Defender's Leather Kilt
                    252823, -- Pattern: Totemic Leather Leggings
                    252824, -- Pattern: Stormrider's Leather Kilt
                    253986, -- Pattern: Filigreed Shining Circlet
                },
            },
            {
                name = "Old Serra'kis",
                gear = {
                    6901, -- Glowing Thresher Cape
                    6902, -- Bands of Serra'kis
                    6904, -- Bite of Serra'kis
                    252456, -- Totemic Leather Helm
                    252455, -- Defender's Leather Helm
                    252515, -- Wisdom's Leather Helm
                },
                recipes = {
                    253978, -- Pattern: Filigreed Silky Circlet
                    252825, -- Pattern: Wisdom's Leather Leggings
                    253976, -- Pattern: Filigreed Pristine Circlet
                    252820, -- Pattern: Brawler's Leather Legguards
                    253982, -- Pattern: Filigreed Shadow Circlet
                    251375, -- Plans: Veteran's Silvered Chain Leggings
                    251376, -- Plans: Guard's Silvered Chain Leggings
                    252821, -- Pattern: Trapper's Leather Legguards
                    251377, -- Plans: Protector's Silvered Chain Leggings
                    251378, -- Plans: Acolyte's Silvered Chain Leggings
                    251379, -- Plans: Crusader's Silvered Chain Leggings
                    252822, -- Pattern: Defender's Leather Kilt
                    252823, -- Pattern: Totemic Leather Leggings
                    252824, -- Pattern: Stormrider's Leather Kilt
                    253986, -- Pattern: Filigreed Shining Circlet
                },
            },
            {
                name = "Aku'mai",
                gear = {
                    6910, -- Leech Pants
                    6911, -- Moss Cinch
                    6909, -- Strike of the Hydra
                    252514, -- Stormrider's Leather Helm
                    252512, -- Brawler's Leather Helm
                    252456, -- Totemic Leather Helm
                    252455, -- Defender's Leather Helm
                    252515, -- Wisdom's Leather Helm
                },
                recipes = {
                    253984, -- Pattern: Filigreed Pearly Circlet
                    253980, -- Pattern: Filigreed Flame Circlet
                    252820, -- Pattern: Brawler's Leather Legguards
                    253982, -- Pattern: Filigreed Shadow Circlet
                    251375, -- Plans: Veteran's Silvered Chain Leggings
                    251376, -- Plans: Guard's Silvered Chain Leggings
                    252821, -- Pattern: Trapper's Leather Legguards
                    251377, -- Plans: Protector's Silvered Chain Leggings
                    251378, -- Plans: Acolyte's Silvered Chain Leggings
                    251379, -- Plans: Crusader's Silvered Chain Leggings
                    252822, -- Pattern: Defender's Leather Kilt
                    252823, -- Pattern: Totemic Leather Leggings
                    252824, -- Pattern: Stormrider's Leather Kilt
                    253986, -- Pattern: Filigreed Shining Circlet
                },
            },
        },
        trash = {
            2034, -- Scholarly Robes
            2567, -- Evocator's Blade
            2271, -- Staff of the Blessed Seer
            3415, -- Staff of the Friar
            1486, -- Tree Bark Jacket
            3416, -- Martyr's Chain
            3417, -- Onyx Claymore
            3413, -- Doomspike
            1481, -- Grimclaw
            1491, -- Ring of Precision
            1454, -- Axe of the Enforcer
            3414, -- Crested Scepter
        },
    },
    ["the-stockade"] = {
        name = "The Stockade",
        kind = "dungeon",
        minLevel = 24, maxLevel = 32,
        source = "Wowhead",
        bosses = {
            {
                name = "Targorr the Dread",
                gear = {
                    273805, -- Blackrock Harness
                    273806, -- Dark Horde Band
                    273804, -- Executioner Mantle
                },
                recipes = {
                    251380, -- Plans: Veteran's Silvered Chain Helm
                    252803, -- Pattern: Wisdom's Leather Hood
                    251383, -- Plans: Acolyte's Silvered Chain Helm
                    252802, -- Pattern: Stormrider's Leather Hood
                    253938, -- Pattern: Filigreed Pristine Leggings
                    253942, -- Pattern: Filigreed Flame Leggings
                    253944, -- Pattern: Filigreed Shadow Leggings
                    251381, -- Plans: Guard's Silvered Chain Helm
                    251382, -- Plans: Protector's Silvered Chain Helm
                    251384, -- Plans: Crusader's Silvered Chain Helm
                    252800, -- Pattern: Defender's Leather Hood
                    252801, -- Pattern: Totemic Leather Hood
                    253948, -- Pattern: Filigreed Shining Leggings
                },
            },
            {
                name = "Kam Deepfury",
                gear = {
                    2280, -- Kam's Walking Stick
                    273807, -- Demolition Girdle
                    273808, -- Bridgebreaker Bindings
                    252515, -- Wisdom's Leather Helm
                    252513, -- Trapper's Leather Helm
                    252514, -- Stormrider's Leather Helm
                    252455, -- Defender's Leather Helm
                },
                recipes = {
                    253982, -- Pattern: Filigreed Shadow Circlet
                    253978, -- Pattern: Filigreed Silky Circlet
                    251379, -- Plans: Crusader's Silvered Chain Leggings
                    252820, -- Pattern: Brawler's Leather Legguards
                    252823, -- Pattern: Totemic Leather Leggings
                    252824, -- Pattern: Stormrider's Leather Kilt
                    253976, -- Pattern: Filigreed Pristine Circlet
                    251375, -- Plans: Veteran's Silvered Chain Leggings
                    252822, -- Pattern: Defender's Leather Kilt
                    253986, -- Pattern: Filigreed Shining Circlet
                    252825, -- Pattern: Wisdom's Leather Leggings
                    251376, -- Plans: Guard's Silvered Chain Leggings
                    251378, -- Plans: Acolyte's Silvered Chain Leggings
                },
            },
            {
                name = "Hamhock",
                gear = {
                    273811, -- Repurposed Rack
                    273809, -- Hamhock's Cleaver
                    273810, -- Ogre Grips
                    252512, -- Brawler's Leather Helm
                    252513, -- Trapper's Leather Helm
                    252455, -- Defender's Leather Helm
                },
                recipes = {
                    251377, -- Plans: Protector's Silvered Chain Leggings
                    253980, -- Pattern: Filigreed Flame Circlet
                    253982, -- Pattern: Filigreed Shadow Circlet
                    253978, -- Pattern: Filigreed Silky Circlet
                    252823, -- Pattern: Totemic Leather Leggings
                    252821, -- Pattern: Trapper's Leather Legguards
                    253984, -- Pattern: Filigreed Pearly Circlet
                    253976, -- Pattern: Filigreed Pristine Circlet
                    251375, -- Plans: Veteran's Silvered Chain Leggings
                    252822, -- Pattern: Defender's Leather Kilt
                    253986, -- Pattern: Filigreed Shining Circlet
                    252825, -- Pattern: Wisdom's Leather Leggings
                    251376, -- Plans: Guard's Silvered Chain Leggings
                    251378, -- Plans: Acolyte's Silvered Chain Leggings
                },
            },
            {
                name = "Bazil Thredd",
                gear = {
                    273827, -- Debt Collector
                    273824, -- Defias Jailbreakers
                    273829, -- Concealed Hand Crossbow
                    273825, -- Red Wool Cloak
                    720, -- Brawler Gloves
                    252515, -- Wisdom's Leather Helm
                    252514, -- Stormrider's Leather Helm
                    252455, -- Defender's Leather Helm
                },
                recipes = {
                    251379, -- Plans: Crusader's Silvered Chain Leggings
                    252820, -- Pattern: Brawler's Leather Legguards
                    252824, -- Pattern: Stormrider's Leather Kilt
                    252821, -- Pattern: Trapper's Leather Legguards
                    253984, -- Pattern: Filigreed Pearly Circlet
                    253976, -- Pattern: Filigreed Pristine Circlet
                    251375, -- Plans: Veteran's Silvered Chain Leggings
                    252822, -- Pattern: Defender's Leather Kilt
                    253986, -- Pattern: Filigreed Shining Circlet
                    252825, -- Pattern: Wisdom's Leather Leggings
                    251376, -- Plans: Guard's Silvered Chain Leggings
                    251378, -- Plans: Acolyte's Silvered Chain Leggings
                },
            },
            {
                name = "Bruegal Ironknuckle",
                rare = true,
                gear = {
                    3228, -- Jimmied Handcuffs
                    2942, -- Iron Knuckles
                    2941, -- Prison Shank
                },
                recipes = {
                    251376, -- Plans: Guard's Silvered Chain Leggings
                    251378, -- Plans: Acolyte's Silvered Chain Leggings
                },
            },
        },
        trash = {
            1076, -- Defias Renegade Ring
            274092, -- Sharpened Cutlery
        },
    },
    ["excavation-site-wetlands"] = {
        name = "Excavation Site: Wetlands",
        kind = "dungeon",
        minLevel = 26, maxLevel = 33,
        source = "Wowhead",
        bosses = {
            {
                name = "Saltspine",
                gear = {
                    273022, -- Supple Bellyskin Leggings
                    273023, -- Saltscale Girdle
                    273024, -- Glinteye Slippers
                },
            },
            {
                name = "Shadetooth",
                gear = {
                    273027, -- Raptor's Gaze
                    273026, -- Garb of Florid Feathers
                    273025, -- Raptorclaw Greaves
                },
                recipes = {
                    273106, -- Blueprint: Greenhouse
                },
            },
            {
                name = "Relic Guardian",
                gear = {
                    273028, -- Reliquary Mantle
                    273029, -- Golemsight Long Gun
                    273030, -- Ring of Power Regulation
                },
                recipes = {
                    273097, -- Blueprint: Rock Garden
                },
            },
        },
        trash = {
            286986, -- Abandoned Leggings
            286985, -- Thicket Bindings
            287068, -- Excavated Dagger
            286982, -- Unearthed Barrier
            286984, -- Mark of the Marsh
            286983, -- Ancient Cleaver
        },
    },
    ["city-of-dalaran"] = {
        name = "City of Dalaran",
        kind = "dungeon",
        minLevel = 28, maxLevel = 35,
        source = "Wowhead",
        bosses = {
            {
                name = "Atrexis the Grave Knight",
                gear = {
                    273036, -- Graveweave Bindings
                    273032, -- Bonebinder's Signet
                    273033, -- Gravespike Repeater
                },
            },
            {
                name = "Arcane Anomaly",
                gear = {
                    273031, -- Runemender's Seal
                    273034, -- Ephemeral Grips
                    273035, -- Mana-Warped Chain Shirt
                },
            },
            {
                name = "Arcanic Enigma",
                gear = {
                    273045, -- Drape of Shifting Energy
                    273043, -- Wand of Mana Concentration
                    273044, -- Violet Sorcerer's Robes
                },
            },
            {
                name = "Unstable Sentinel",
                gear = {
                    273046, -- Guardian's Dualblade
                    273047, -- Unstable Crystalline Shoulderpads
                    273048, -- Refractory Scaleguards
                },
                recipes = {
                    273099, -- Blueprint: Spinning Wheel
                },
            },
            {
                name = "Mana Devourer",
                gear = {
                    273041, -- Slitherwrap Girdle
                    273042, -- Manascale Treads
                    273040, -- Spine of the Devourer
                },
            },
            {
                name = "Fel Ancient",
                gear = {
                    273038, -- Garb of Fallen Felbark
                    273039, -- Blightleaf Rope
                    273037, -- Felbough Arm
                },
            },
            {
                name = "Lyn the Ignored",
                gear = {
                    273054, -- Cartilage Shapers
                    273055, -- Bonepile Gaze
                    273053, -- Tendonscraper Dagger
                },
            },
            {
                name = "Shade of the Archmage",
                gear = {
                    273051, -- Violet Sorcerer's Mantle
                    273052, -- Ponderous Orb
                    273049, -- Archmagister's Faceted Pendant
                },
                recipes = {
                    273103, -- Blueprint: Arcane Salvager
                },
            },
        },
        trash = {
            286992, -- Construct's Grips
            286988, -- Violet Sorcerer's Leggings
            286989, -- Violet Sorcerer's Wraps
            286987, -- Violet Sorcerer's Sandals
            286995, -- Guardian's Emblem
            286993, -- Suffused Bindings
            286996, -- City Guard's Tarnished Blade
            286994, -- Tattered Kirin Tor Cloak
            286990, -- Arcane Remnant Leggings
            286991, -- Roused Nature Footwraps
        },
    },
    ["gnomeregan"] = {
        name = "Gnomeregan",
        kind = "dungeon",
        minLevel = 29, maxLevel = 38,
        source = "Wowhead",
        bosses = {
            {
                name = "Grubbis",
                gear = {
                    9445, -- Grubbis Paws
                    274043, -- Irradiated Shield
                    274042, -- Skullduggery Belt
                },
            },
            {
                name = "Viscous Fallout",
                gear = {
                    9454, -- Acidic Walkers
                    9452, -- Hydrocane
                    9453, -- Toxic Revenger
                },
            },
            {
                name = "Electrocutioner 6000",
                gear = {
                    9448, -- Spidertank Oilrag
                    9447, -- Electrocutioner Lagnut
                    9446, -- Electrocutioner Leg
                },
            },
            {
                name = "Crowd Pummeler 9-60",
                gear = {
                    9450, -- Gnomebot Operating Boots
                    274068, -- Thermaplugg Medal of Honor
                },
                recipes = {
                    9449, -- Manual Crowd Pummeler
                },
            },
            {
                name = "Mekgineer Thermaplugg",
                gear = {
                    9461, -- Charged Gear
                    9458, -- Thermaplugg's Central Core
                    9459, -- Thermaplugg's Left Arm
                    9492, -- Electromagnetic Gigaflux Reactivator
                },
            },
            {
                name = "Dark Iron Ambassador",
                rare = true,
                gear = {
                    9455, -- Emissary Cuffs
                    9456, -- Glass Shooter
                    9457, -- Royal Diplomatic Scepter
                    252514, -- Stormrider's Leather Helm
                },
                recipes = {
                    253978, -- Pattern: Filigreed Silky Circlet
                },
            },
        },
        trash = {
            9488, -- Oscillating Power Hammer
            9487, -- Hi-Tech Supergun
            9486, -- Supercharger Battle Axe
            9490, -- Gizmotron Megachopper
            9485, -- Vibroblade
            9509, -- Petrolspill Leggings
            9489, -- Gyromatic Icemaker
            9491, -- Hotshot Pilot's Gloves
            9508, -- Mechbuilder's Overalls
            9510, -- Caverndeep Trudgers
        },
    },
    ["razorfen-kraul"] = {
        name = "Razorfen Kraul",
        kind = "dungeon",
        minLevel = 29, maxLevel = 38,
        source = "Wowhead",
        bosses = {
            {
                name = "Roogug",
                gear = {
                    274155, -- Geomancer Headdress
                    274152, -- Roogug's Severed Head
                    274149, -- Thornweaver Drape
                    252455, -- Defender's Leather Helm
                    252512, -- Brawler's Leather Helm
                    252515, -- Wisdom's Leather Helm
                },
                recipes = {
                    251378, -- Plans: Acolyte's Silvered Chain Leggings
                    252821, -- Pattern: Trapper's Leather Legguards
                    252822, -- Pattern: Defender's Leather Kilt
                    253978, -- Pattern: Filigreed Silky Circlet
                    253982, -- Pattern: Filigreed Shadow Circlet
                    252824, -- Pattern: Stormrider's Leather Kilt
                    252820, -- Pattern: Brawler's Leather Legguards
                },
            },
            {
                name = "Aggem Thorncurse",
                gear = {
                    274159, -- Thorncursed Grips
                    6681, -- Thornspike
                    274158, -- Death Prophet Spine
                    252456, -- Totemic Leather Helm
                    252455, -- Defender's Leather Helm
                    252512, -- Brawler's Leather Helm
                    252515, -- Wisdom's Leather Helm
                },
                recipes = {
                    251375, -- Plans: Veteran's Silvered Chain Leggings
                    252823, -- Pattern: Totemic Leather Leggings
                    253976, -- Pattern: Filigreed Pristine Circlet
                    252821, -- Pattern: Trapper's Leather Legguards
                    252822, -- Pattern: Defender's Leather Kilt
                    251377, -- Plans: Protector's Silvered Chain Leggings
                    251379, -- Plans: Crusader's Silvered Chain Leggings
                    253980, -- Pattern: Filigreed Flame Circlet
                    253984, -- Pattern: Filigreed Pearly Circlet
                    253982, -- Pattern: Filigreed Shadow Circlet
                    252824, -- Pattern: Stormrider's Leather Kilt
                    253986, -- Pattern: Filigreed Shining Circlet
                    252820, -- Pattern: Brawler's Leather Legguards
                },
            },
            {
                name = "Death Speaker Jargba",
                gear = {
                    6685, -- Death Speaker Mantle
                    6682, -- Death Speaker Robes
                    2816, -- Death Speaker Scepter
                    252513, -- Trapper's Leather Helm
                    252455, -- Defender's Leather Helm
                    252512, -- Brawler's Leather Helm
                    252515, -- Wisdom's Leather Helm
                },
                recipes = {
                    252825, -- Pattern: Wisdom's Leather Leggings
                    251375, -- Plans: Veteran's Silvered Chain Leggings
                    252823, -- Pattern: Totemic Leather Leggings
                    251376, -- Plans: Guard's Silvered Chain Leggings
                    252822, -- Pattern: Defender's Leather Kilt
                    253978, -- Pattern: Filigreed Silky Circlet
                    251377, -- Plans: Protector's Silvered Chain Leggings
                    251379, -- Plans: Crusader's Silvered Chain Leggings
                    253980, -- Pattern: Filigreed Flame Circlet
                    253984, -- Pattern: Filigreed Pearly Circlet
                    253982, -- Pattern: Filigreed Shadow Circlet
                    252824, -- Pattern: Stormrider's Leather Kilt
                    253986, -- Pattern: Filigreed Shining Circlet
                    252820, -- Pattern: Brawler's Leather Legguards
                },
            },
            {
                name = "Overlord Ramtusk",
                gear = {
                    6686, -- Tusken Helm
                    6687, -- Corpsemaker
                    274161, -- Quillord Mail Leggings
                    252513, -- Trapper's Leather Helm
                    252514, -- Stormrider's Leather Helm
                    252515, -- Wisdom's Leather Helm
                },
                recipes = {
                    252825, -- Pattern: Wisdom's Leather Leggings
                    251378, -- Plans: Acolyte's Silvered Chain Leggings
                    251375, -- Plans: Veteran's Silvered Chain Leggings
                    252823, -- Pattern: Totemic Leather Leggings
                    253976, -- Pattern: Filigreed Pristine Circlet
                    251376, -- Plans: Guard's Silvered Chain Leggings
                    252821, -- Pattern: Trapper's Leather Legguards
                    252822, -- Pattern: Defender's Leather Kilt
                    253978, -- Pattern: Filigreed Silky Circlet
                    251377, -- Plans: Protector's Silvered Chain Leggings
                    251379, -- Plans: Crusader's Silvered Chain Leggings
                    253980, -- Pattern: Filigreed Flame Circlet
                    253984, -- Pattern: Filigreed Pearly Circlet
                    253982, -- Pattern: Filigreed Shadow Circlet
                    252824, -- Pattern: Stormrider's Leather Kilt
                    253986, -- Pattern: Filigreed Shining Circlet
                },
            },
            {
                name = "Agathelos the Raging",
                gear = {
                    6690, -- Ferine Leggings
                    6691, -- Swinetusk Shank
                    274160, -- Quilrager Throwing Axe
                    252456, -- Totemic Leather Helm
                    252513, -- Trapper's Leather Helm
                    252514, -- Stormrider's Leather Helm
                    252455, -- Defender's Leather Helm
                    252512, -- Brawler's Leather Helm
                    252515, -- Wisdom's Leather Helm
                },
                recipes = {
                    252825, -- Pattern: Wisdom's Leather Leggings
                    251378, -- Plans: Acolyte's Silvered Chain Leggings
                    251375, -- Plans: Veteran's Silvered Chain Leggings
                    251376, -- Plans: Guard's Silvered Chain Leggings
                    252821, -- Pattern: Trapper's Leather Legguards
                    252822, -- Pattern: Defender's Leather Kilt
                    253978, -- Pattern: Filigreed Silky Circlet
                    251377, -- Plans: Protector's Silvered Chain Leggings
                    251379, -- Plans: Crusader's Silvered Chain Leggings
                    253980, -- Pattern: Filigreed Flame Circlet
                    253984, -- Pattern: Filigreed Pearly Circlet
                    253982, -- Pattern: Filigreed Shadow Circlet
                    252824, -- Pattern: Stormrider's Leather Kilt
                    253986, -- Pattern: Filigreed Shining Circlet
                    252820, -- Pattern: Brawler's Leather Legguards
                },
            },
            {
                name = "Charlga Razorflank",
                gear = {
                    6694, -- Heart of Agamaggan
                    6693, -- Agamaggan's Clutch
                    6692, -- Pronged Reaver
                    252456, -- Totemic Leather Helm
                    252513, -- Trapper's Leather Helm
                    252514, -- Stormrider's Leather Helm
                    252455, -- Defender's Leather Helm
                    252512, -- Brawler's Leather Helm
                    252515, -- Wisdom's Leather Helm
                },
                recipes = {
                    251378, -- Plans: Acolyte's Silvered Chain Leggings
                    252823, -- Pattern: Totemic Leather Leggings
                    253976, -- Pattern: Filigreed Pristine Circlet
                    251376, -- Plans: Guard's Silvered Chain Leggings
                    253978, -- Pattern: Filigreed Silky Circlet
                    251377, -- Plans: Protector's Silvered Chain Leggings
                    253980, -- Pattern: Filigreed Flame Circlet
                    253982, -- Pattern: Filigreed Shadow Circlet
                    252824, -- Pattern: Stormrider's Leather Kilt
                    253986, -- Pattern: Filigreed Shining Circlet
                    252820, -- Pattern: Brawler's Leather Legguards
                },
            },
            {
                name = "Blind Hunter",
                rare = true,
                gear = {
                    6697, -- Batwing Mantle
                    6696, -- Nightstalker Bow
                    6695, -- Stygian Bone Amulet
                    252512, -- Brawler's Leather Helm
                },
                recipes = {
                    253976, -- Pattern: Filigreed Pristine Circlet
                    252821, -- Pattern: Trapper's Leather Legguards
                    253984, -- Pattern: Filigreed Pearly Circlet
                    253986, -- Pattern: Filigreed Shining Circlet
                    252820, -- Pattern: Brawler's Leather Legguards
                },
            },
            {
                name = "Earthcaller Halmgar",
                rare = true,
                gear = {
                    6688, -- Whisperwind Headdress
                    6689, -- Wind Spirit Staff
                    252514, -- Stormrider's Leather Helm
                    252455, -- Defender's Leather Helm
                },
                recipes = {
                    251379, -- Plans: Crusader's Silvered Chain Leggings
                    252820, -- Pattern: Brawler's Leather Legguards
                },
            },
        },
        trash = {
            1978, -- Wolfclaw Gloves
            2549, -- Staff of the Shade
            1975, -- Pysan's Old Greatsword
            1727, -- Sword of Decay
            1976, -- Slaghammer
            4438, -- Pugilist Bracers
            2039, -- Plains Ring
            2264, -- Mantle of Thieves
            776, -- Vendetta
            1488, -- Avenger's Armor
        },
    },
    ["scarlet-monastery-graveyard"] = {
        name = "Scarlet Monastery: Graveyard",
        kind = "dungeon",
        minLevel = 30, maxLevel = 38,
        source = "Wowhead",
        bosses = {
            {
                name = "Interrogator Vishas",
                gear = {
                    7683, -- Bloody Brass Knuckles
                    7682, -- Torturing Poker
                    274290, -- Painwalker Buckler
                    252515, -- Wisdom's Leather Helm
                    252514, -- Stormrider's Leather Helm
                    252455, -- Defender's Leather Helm
                    252456, -- Totemic Leather Helm
                    252513, -- Trapper's Leather Helm
                },
                recipes = {
                    251378, -- Plans: Acolyte's Silvered Chain Leggings
                    251376, -- Plans: Guard's Silvered Chain Leggings
                    251377, -- Plans: Protector's Silvered Chain Leggings
                    253982, -- Pattern: Filigreed Shadow Circlet
                    252822, -- Pattern: Defender's Leather Kilt
                    252821, -- Pattern: Trapper's Leather Legguards
                    251375, -- Plans: Veteran's Silvered Chain Leggings
                    251379, -- Plans: Crusader's Silvered Chain Leggings
                    253986, -- Pattern: Filigreed Shining Circlet
                    253980, -- Pattern: Filigreed Flame Circlet
                    252823, -- Pattern: Totemic Leather Leggings
                    252825, -- Pattern: Wisdom's Leather Leggings
                    252820, -- Pattern: Brawler's Leather Legguards
                    253978, -- Pattern: Filigreed Silky Circlet
                    253976, -- Pattern: Filigreed Pristine Circlet
                    253984, -- Pattern: Filigreed Pearly Circlet
                    252824, -- Pattern: Stormrider's Leather Kilt
                },
            },
            {
                name = "Bloodmage Thalnos",
                gear = {
                    7685, -- Orb of the Forgotten Seer
                    7684, -- Bloodmage Mantle
                    274291, -- Polished Skullcap
                    252514, -- Stormrider's Leather Helm
                    252455, -- Defender's Leather Helm
                    252456, -- Totemic Leather Helm
                    252513, -- Trapper's Leather Helm
                },
                recipes = {
                    251377, -- Plans: Protector's Silvered Chain Leggings
                    253982, -- Pattern: Filigreed Shadow Circlet
                    252822, -- Pattern: Defender's Leather Kilt
                    251375, -- Plans: Veteran's Silvered Chain Leggings
                    251379, -- Plans: Crusader's Silvered Chain Leggings
                    253986, -- Pattern: Filigreed Shining Circlet
                    253980, -- Pattern: Filigreed Flame Circlet
                    252823, -- Pattern: Totemic Leather Leggings
                    252825, -- Pattern: Wisdom's Leather Leggings
                    253978, -- Pattern: Filigreed Silky Circlet
                    253976, -- Pattern: Filigreed Pristine Circlet
                    253984, -- Pattern: Filigreed Pearly Circlet
                    252824, -- Pattern: Stormrider's Leather Kilt
                },
            },
            {
                name = "Azshir the Sleepless",
                rare = true,
                gear = {
                    7731, -- Ghostshard Talisman
                    7708, -- Necrotic Wand
                    7709, -- Blighted Leggings
                    252512, -- Brawler's Leather Helm
                    252456, -- Totemic Leather Helm
                    252513, -- Trapper's Leather Helm
                },
                recipes = {
                    251376, -- Plans: Guard's Silvered Chain Leggings
                    253986, -- Pattern: Filigreed Shining Circlet
                    253980, -- Pattern: Filigreed Flame Circlet
                    252823, -- Pattern: Totemic Leather Leggings
                    252825, -- Pattern: Wisdom's Leather Leggings
                    253978, -- Pattern: Filigreed Silky Circlet
                    253976, -- Pattern: Filigreed Pristine Circlet
                    253984, -- Pattern: Filigreed Pearly Circlet
                    252824, -- Pattern: Stormrider's Leather Kilt
                },
            },
            {
                name = "Fallen Champion",
                rare = true,
                gear = {
                    7691, -- Embalmed Shroud
                    7690, -- Ebon Vise
                    7689, -- Morbid Dawn
                    252512, -- Brawler's Leather Helm
                    252456, -- Totemic Leather Helm
                    252513, -- Trapper's Leather Helm
                },
                recipes = {
                    251378, -- Plans: Acolyte's Silvered Chain Leggings
                    252821, -- Pattern: Trapper's Leather Legguards
                    251375, -- Plans: Veteran's Silvered Chain Leggings
                    251379, -- Plans: Crusader's Silvered Chain Leggings
                    252820, -- Pattern: Brawler's Leather Legguards
                    253978, -- Pattern: Filigreed Silky Circlet
                    253984, -- Pattern: Filigreed Pearly Circlet
                },
            },
            {
                name = "Ironspine",
                rare = true,
                gear = {
                    7686, -- Ironspine's Eye
                    7688, -- Ironspine's Ribcage
                    7687, -- Ironspine's Fist
                    252455, -- Defender's Leather Helm
                    252512, -- Brawler's Leather Helm
                },
                recipes = {
                    252820, -- Pattern: Brawler's Leather Legguards
                    253976, -- Pattern: Filigreed Pristine Circlet
                    252824, -- Pattern: Stormrider's Leather Kilt
                },
            },
        },
        trash = {
            10329, -- Scarlet Belt
            10333, -- Scarlet Wristguards
            10331, -- Scarlet Gauntlets
            8226, -- The Butcher
            7727, -- Watchman Pauldrons
            7754, -- Harbinger Boots
            7753, -- Bloodspiller
            7787, -- Resplendent Guardian
            7728, -- Beguiler Robes
            7761, -- Steelclaw Reaver
            7786, -- Headsplitter
            7730, -- Cobalt Crusher
        },
    },
    ["scarlet-monastery-library"] = {
        name = "Scarlet Monastery: Library",
        kind = "dungeon",
        minLevel = 33, maxLevel = 41,
        source = "Wowhead",
        bosses = {
            {
                name = "Houndmaster Loksey",
                gear = {
                    7756, -- Dog Training Gloves
                    3456, -- Dog Whistle
                    7710, -- Loksey's Training Stick
                    274292, -- Houndmaster Boomerang
                    252512, -- Brawler's Leather Helm
                },
                recipes = {
                    251378, -- Plans: Acolyte's Silvered Chain Leggings
                    253984, -- Pattern: Filigreed Pearly Circlet
                },
            },
            {
                name = "Arcanist Doan",
                gear = {
                    7713, -- Illusionary Rod
                    7711, -- Robe of Doan
                    7714, -- Hypnotic Blade
                    7712, -- Mantle of Doan
                    274293, -- Spellsever Crossbow
                },
                recipes = {
                    252845, -- Pattern: Warden's Leather Shoes
                    252846, -- Pattern: Skycaller's Leather Shoes
                    252847, -- Pattern: Mender's Leather Shoes
                    252899, -- Pattern: Mender's Mail Boots
                },
            },
        },
        trash = {
            10329, -- Scarlet Belt
            10333, -- Scarlet Wristguards
            10331, -- Scarlet Gauntlets
            8226, -- The Butcher
            7727, -- Watchman Pauldrons
            7754, -- Harbinger Boots
            7753, -- Bloodspiller
            7787, -- Resplendent Guardian
            7728, -- Beguiler Robes
            7761, -- Steelclaw Reaver
            7786, -- Headsplitter
            7730, -- Cobalt Crusher
        },
    },
    ["the-drowned-city"] = {
        name = "The Drowned City",
        kind = "dungeon",
        minLevel = 35, maxLevel = 40,
        source = "Icy Veins",
        bosses = {
            {
                name = "Zul'Alai",
                gear = {
                    274599, -- Oathbound Bracers
                    274600, -- Berserker Shackles
                    274598, -- Bloodslash Axe
                },
            },
            {
                name = "Var'Taka",
                gear = {
                    274613, -- Priestess Cloak
                    274602, -- Brinebelly Leggings
                    274601, -- Harpoon of Command
                },
            },
            {
                name = "Captain Dreadrise",
                gear = {
                    274605, -- Briny Sash
                    274603, -- Dreadfrost Saber
                    274604, -- Frosty Blunderbuss
                },
            },
            {
                name = "Primeval Elemental",
                gear = {
                    274611, -- Robe of the Drowned
                    274612, -- Waterlogged Burial Shroud
                    274615, -- Heart of the Primeval
                },
            },
            {
                name = "Deathless Marrow",
                gear = {
                    274607, -- Viscera Spaulders
                    274614, -- Knucklebone Ring
                    274606, -- Bloodspine Staff
                },
            },
            {
                name = "Min'loth the Serpent",
                gear = {
                    274610, -- Ritual-Binder's Gloves
                    274609, -- Serpentbane Crown
                    274608, -- Maw of Min'loth
                },
            },
            {
                name = "Umbra",
                gear = {
                    286662, -- Deep-Dweller's Grips
                    286658, -- Umbral Scaled Belt
                },
            },
            {
                name = "Gill",
                gear = {
                    286649, -- Tidebound Dagger
                    286646, -- Gill's Gills
                },
            },
            {
                name = "\"Pyromancer\" Braxton",
                gear = {
                    286651, -- Flamestarter's Signet
                    286650, -- Pyromancer's Baton
                },
            },
        },
        trash = {
            271718, -- Linken's Boots of Iron
            286997, -- Depth-Risen Leggings
            287002, -- Risen Sentry's Links
            287005, -- Sword of Dismemberment
        },
    },
    ["scarlet-monastery-armory"] = {
        name = "Scarlet Monastery: Armory",
        kind = "dungeon",
        minLevel = 36, maxLevel = 44,
        source = "Wowhead",
        bosses = {
            {
                name = "Herod, The Scarlet Champion",
                gear = {
                    7717, -- Ravager
                    10330, -- Scarlet Leggings
                    7719, -- Raging Berserker's Helm
                    7718, -- Herod's Shoulder
                },
            },
        },
        trash = {
            10329, -- Scarlet Belt
            10333, -- Scarlet Wristguards
            10331, -- Scarlet Gauntlets
            8226, -- The Butcher
            7727, -- Watchman Pauldrons
            7754, -- Harbinger Boots
            7753, -- Bloodspiller
            7787, -- Resplendent Guardian
            7728, -- Beguiler Robes
            7761, -- Steelclaw Reaver
            7786, -- Headsplitter
            7730, -- Cobalt Crusher
        },
    },
    ["razorfen-downs"] = {
        name = "Razorfen Downs",
        kind = "dungeon",
        minLevel = 37, maxLevel = 46,
        source = "Wowhead",
        bosses = {
            {
                name = "Tuten'kash",
                gear = {
                    10776, -- Silky Spider Cape
                    10775, -- Carapace of Tuten'kash
                    10777, -- Arachnid Gloves
                },
            },
            {
                name = "Mordresh Fire Eye",
                gear = {
                    10771, -- Deathmage Sash
                    10770, -- Mordresh's Lifeless Skull
                    10769, -- Glowing Eye of Mordresh
                },
            },
            {
                name = "Glutton",
                gear = {
                    10772, -- Glutton's Cleaver
                    10774, -- Fleshhide Shoulders
                },
            },
            {
                name = "Amnennar the Coldbringer",
                gear = {
                    10762, -- Robes of the Lich
                    10763, -- Icemetal Barbute
                },
            },
        },
        trash = {
            10582, -- Briar Tredders
            10573, -- Boneslasher
            10571, -- Ebony Boneclub
            10578, -- Thoughtcast Boots
            10584, -- Stormgale Fists
            10567, -- Quillshooter
            10574, -- Corpseshroud
            10583, -- Quillward Harness
            10572, -- Freezing Shard
            10570, -- Manslayer
        },
    },
    ["scarlet-monastery-cathedral"] = {
        name = "Scarlet Monastery: Cathedral",
        kind = "dungeon",
        minLevel = 38, maxLevel = 46,
        source = "Wowhead",
        bosses = {
            {
                name = "Scarlet Commander Mograine & High Inquisitor Whitemane",
                gear = {
                    7726, -- Aegis of the Scarlet Commander
                    7722, -- Triune Amulet
                    7720, -- Whitemane's Chapeau
                    7721, -- Hand of Righteousness
                    7724, -- Gauntlets of Divinity
                    10330, -- Scarlet Leggings
                },
            },
            {
                name = "High Inquisitor Fairbanks",
                gear = {
                    19508, -- Branded Leather Bracers
                    19507, -- Inquisitor's Shawl
                    19509, -- Dusty Mail Boots
                },
            },
        },
        trash = {
            10329, -- Scarlet Belt
            10333, -- Scarlet Wristguards
            10331, -- Scarlet Gauntlets
            8226, -- The Butcher
            7727, -- Watchman Pauldrons
            7754, -- Harbinger Boots
            7753, -- Bloodspiller
            7787, -- Resplendent Guardian
            7728, -- Beguiler Robes
            7761, -- Steelclaw Reaver
            7786, -- Headsplitter
            7730, -- Cobalt Crusher
        },
    },
    ["kroldok-stronghold"] = {
        name = "Krol'dok Stronghold",
        kind = "dungeon",
        minLevel = 40, maxLevel = 45,
        source = "Icy Veins",
        bosses = {
            {
                name = "Slavecrusher Grox",
                gear = {
                    274996, -- Resistance Breaker Spaulder
                    274997, -- Chain of Binding
                    274995, -- Slavecrusher Scepter
                },
            },
            {
                name = "Twilight Commander Zarmok",
                gear = {
                    274999, -- Shadecaster's Leggings
                    274998, -- Shadowlight Athame
                    275000, -- Zarmok's Plated Signet
                },
            },
            {
                name = "War Handler Ashka",
                gear = {
                    275001, -- Bloodied Gutslicer
                    275002, -- War Handler's Gaze
                    275003, -- Worgbinder's Treads
                },
            },
            {
                name = "Nar'gurk",
                gear = {
                    275004, -- Chain of the Corruptor
                    275006, -- Krol'dok Warplate Helmet
                    275005, -- Krol'dok Warplate Chest
                },
            },
            {
                name = "Bossman Toof",
                gear = {
                    286428, -- Band of Bossman
                    286429, -- Big-Belly Belt
                    286430, -- Toofbreaker
                },
            },
            {
                name = "Overlord Mugg",
                gear = {
                    275010, -- Strongly Scented Hood
                    275008, -- Mugg's Crosser
                    275009, -- Emblem of Slamming
                    275007, -- Mugg's Jabber
                },
            },
            {
                name = "Kroog",
                gear = {
                    279857, -- Kroog's Backscratcher
                    279863, -- Black Horn Necklace
                },
            },
        },
        trash = {
            287007, -- Stretched Footpads
            287008, -- Ogre Magi's Mantle
            287009, -- Twilight Enforcer's Legs
            287010, -- Outrider's Gloves
            287011, -- Guise of Battle
            287012, -- Krol'dok Warplate Gauntlets
            287013, -- Krol'dok Warplate Legplates
            287014, -- Krol'dok Warplate Pauldrons
            287015, -- Supreme Smasher
            287016, -- Shadow-Seer Orb
        },
    },
    ["uldaman"] = {
        name = "Uldaman",
        kind = "dungeon",
        minLevel = 41, maxLevel = 51,
        source = "Wowhead",
        bosses = {
            {
                name = "The Lost Dwarves",
                gear = {
                    9398, -- Worn Running Boots
                    9403, -- Battered Viking Shield
                    9400, -- Baelog's Shortbow
                    9404, -- Olaf's All Purpose Shield
                    9401, -- Nordic Longshank
                    9394, -- Horned Viking Helmet
                },
            },
            {
                name = "Revelosh",
                gear = {
                    9390, -- Revelosh's Gloves
                    9387, -- Revelosh's Boots
                    9389, -- Revelosh's Spaulders
                    9388, -- Revelosh's Armguards
                },
            },
            {
                name = "Ironaya",
                gear = {
                    9408, -- Ironshod Bludgeon
                    9407, -- Stoneweaver Leggings
                    9409, -- Ironaya's Bracers
                },
            },
            {
                name = "Ancient Stone Keeper",
                gear = {
                    9411, -- Rockshard Pauldrons
                    9410, -- Cragfists
                },
            },
            {
                name = "Galgann Firehammer",
                gear = {
                    11311, -- Emberscale Cape
                    9419, -- Galgann's Firehammer
                    9412, -- Galgann's Fireblaster
                    11310, -- Flameseer Mantle
                },
            },
            {
                name = "Grimlok",
                gear = {
                    9415, -- Grimlok's Tribal Vestments
                    9414, -- Oilskin Leggings
                    9416, -- Grimlok's Charge
                },
            },
            {
                name = "Archaedas",
                gear = {
                    11118, -- Archaedic Stone
                },
            },
        },
        trash = {
            9386, -- Excavator's Brand
            9384, -- Stonevault Shiv
            9397, -- Energy Cloak
            9420, -- Adventurer's Pith Helmet
            9381, -- Earthen Rod
            9428, -- Unearthed Bands
            9391, -- The Shoveler
            9393, -- Beacon of Hope
            9396, -- Legguards of the Vault
            9406, -- Spirewind Fetter
            9383, -- Obsidian Cleaver
            9392, -- Annealed Blade
        },
    },
    ["zulfarrak"] = {
        name = "Zul'Farrak",
        kind = "dungeon",
        minLevel = 44, maxLevel = 54,
        source = "Icy Veins, Wowhead",
        bosses = {
            {
                name = "Theka the Martyr",
                gear = {
                    274639, -- Sacrificial Chain Vest
                    274638, -- Sandfury Pauldrons
                    274641, -- Theka's Last Breath
                },
            },
            {
                name = "Antu'sul",
                gear = {
                    9640, -- Vice Grips
                    9641, -- Lifeblood Amulet
                    9639, -- The Hand of Antu'sul
                    9379, -- Sang'thraze the Deflector
                },
            },
            {
                name = "Witch Doctor Zum'rah",
                gear = {
                    18083, -- Jumanza Grips
                    274642, -- Blood Ritual Ring
                    18082, -- Zum'rah's Vexing Cane
                },
            },
            {
                name = "Nekrum Gutchewer",
                gear = {
                    274645, -- Desert Ziggurat Drape
                    274644, -- Undying Headdress
                    274643, -- Gutcutter Hatchet
                },
            },
            {
                name = "Shadowpriest Sezz'ziz",
                gear = {
                    9470, -- Bad Mojo Mask
                    9473, -- Jinxed Hoodoo Skin
                    9474, -- Jinxed Hoodoo Kilt
                    9475, -- Diabolic Skiver
                },
            },
            {
                name = "Sergeant Bly",
                gear = {
                    274648, -- The Desert Rose
                    274646, -- Arch of the Covenant
                    274647, -- Farraki Kris
                    8548, -- Divino-matic Rod
                },
            },
            {
                name = "Hydromancer Velratha",
                gear = {
                    274653, -- Deep Ritual Girdle
                    274651, -- Zealot Plate
                    274652, -- Wall of Water
                },
            },
            {
                name = "Gahz'rilla",
                gear = {
                    274657, -- Hydra Leather Legs
                    9469, -- Gahz'rilla Scale Armor
                    3742, -- Gahz'rilla Fang
                },
            },
            {
                name = "Chief Ukorz Sandscalp",
                gear = {
                    9479, -- Embrace of the Lycan
                    9476, -- Big Bad Pauldrons
                    11086, -- Jang'thraze the Protector
                    9478, -- Ripsaw
                    9477, -- The Chief's Enforcer
                },
            },
            {
                name = "Ruuzlu",
                gear = {
                    274654, -- Sandfury Guillotine
                    274655, -- Peacekeeper Wand
                },
            },
            {
                name = "Zerillis",
                gear = {
                    12470, -- Sandstalker Ankleguards
                    274658, -- Dune Hacker
                },
            },
            {
                name = "Sandarr Dunereaver",
                gear = {
                    274660, -- Sandarr's Shoulders
                    274659, -- Bloodsand Belt
                    9512, -- Blackmetal Cape
                },
            },
            {
                name = "Dustwraith",
                gear = {
                    12471, -- Desertwalker Cane
                    12469, -- Mutilator
                },
            },
        },
        trash = {
            9484, -- Spellshock Leggings
            9512, -- Blackmetal Cape
            2040, -- Troll Protector
            6440, -- Brainlash
            862, -- Runed Ring
            9511, -- Bloodletter Scalpel
            5616, -- Gutwrencher
            9481, -- The Minotaur
            9480, -- Eyegouger
            9482, -- Witch Doctor's Cane
            9483, -- Flaming Incinerator
        },
    },
    ["maraudon"] = {
        name = "Maraudon",
        kind = "dungeon",
        minLevel = 46, maxLevel = 55,
        source = "Icy Veins",
        bosses = {
            {
                name = "Noxxion",
                gear = {
                    17746, -- Noxxion's Shackles
                    17744, -- Heart of Noxxion
                    17745, -- Noxious Shooter
                },
            },
            {
                name = "Razorlash",
                gear = {
                    17750, -- Chloromesh Girdle
                    17748, -- Vinerot Sandals
                    17749, -- Phytoskin Spaulders
                    17751, -- Brusslehide Leggings
                },
            },
            {
                name = "Lord Vyletongue",
                gear = {
                    17755, -- Satyrmane Sash
                    17754, -- Infernal Trickster Leggings
                    275864, -- Putridus Wall
                    17752, -- Satyr's Lash
                },
            },
            {
                name = "Meshlok the Harvester",
                gear = {
                    17741, -- Nature's Embrace
                    17742, -- Fungus Shroud Armor
                    17767, -- Bloomsprout Headpiece
                },
            },
            {
                name = "Celebras the Cursed",
                gear = {
                    17739, -- Grovekeeper's Drape
                    17740, -- Soothsayer's Headdress
                    17738, -- Claw of Celebras
                },
            },
            {
                name = "Landslide",
                gear = {
                    17736, -- Rockgrip Gauntlets
                    17734, -- Helm of the Mountain
                    17737, -- Cloud Stone
                    17943, -- Fist of Stone
                },
            },
            {
                name = "Tinkerer Gizlock",
                gear = {
                    17718, -- Gizlock's Hypertech Buckler
                    17717, -- Megashot Rifle
                    17719, -- Inventor's Focal Sword
                },
            },
            {
                name = "Rotgrip",
                gear = {
                    17732, -- Rotgrip Mantle
                    17728, -- Albino Crocscale Boots
                    17730, -- Gatorbite Axe
                },
            },
            {
                name = "Princess Theradras",
                gear = {
                    17715, -- Eye of Theradras
                    17714, -- Bracers of the Stone Princess
                    17711, -- Elemental Rockridge Leggings
                    17707, -- Gemshard Heart
                    17713, -- Blackstone Ring
                    17780, -- Blade of Eternal Darkness
                    17710, -- Charstone Dirk
                    17766, -- Princess Theradras' Scepter
                },
            },
        },
    },
    ["alcaz-prison"] = {
        name = "Alcaz Prison",
        kind = "dungeon",
        minLevel = 48, maxLevel = 53,
        source = "Icy Veins",
        bosses = {
            {
                name = "Tidemistress Ca'zass",
                gear = {
                    276737, -- Cloak of the Tidemistress
                    276736, -- Seascale Bracers
                    276735, -- Tidesong Wand
                },
            },
            {
                name = "Overseer Wrex",
                gear = {
                    276733, -- Grips of Control
                    276734, -- Wrex's Pinky Ring
                    276732, -- Alcaz Willcrusher
                },
            },
            {
                name = "The Questioner",
                gear = {
                    276741, -- Defias Enforcer's Shoulderpads
                    276742, -- Girdle of Extracted Answers
                    276743, -- Fingerbreaker Stamp
                },
            },
            {
                name = "Katerina the Cleaner",
                gear = {
                    276739, -- Cutthroat Chestguard
                    276740, -- Sentimental Locket
                    276738, -- Katerina's Shanker
                },
            },
            {
                name = "Blazeroar",
                gear = {
                    276745, -- Beastbond Robe
                    276746, -- Defias Enforcer's Legguards
                    276744, -- Zarla's Snack Pouch
                },
            },
        },
        trash = {
            287018, -- Compound Gloves
            287017, -- Chaplain's Mitre
            287020, -- Defias Enforcer's Chest
            287021, -- Defias Enforcer's Prowlers
            287019, -- Defias Enforcer's Mask
            287022, -- Spaulders of Containment
            287023, -- Iron-Wrought Cuffs
            287024, -- Mark of Captivity
            287025, -- Enchantresses' Spire
            287026, -- Escape Plan
        },
    },
    ["the-temple-of-atalhakkar"] = {
        name = "Sunken Temple",
        kind = "dungeon",
        minLevel = 50, maxLevel = 60,
        source = "Icy Veins, Wowhead",
        bosses = {
            {
                name = "Atal'ai Defenders",
                gear = {
                    10787, -- Atal'ai Gloves
                    10783, -- Atal'ai Spaulders
                    10785, -- Atal'ai Leggings
                    10784, -- Atal'ai Breastplate
                    10786, -- Atal'ai Boots
                    10788, -- Atal'ai Girdle
                },
            },
            {
                name = "Atal'alarion",
                gear = {
                    10800, -- Darkwater Bracers
                    10798, -- Atal'alarion's Tusk Ring
                    10799, -- Headspike
                },
            },
            {
                name = "Jammal'an the Prophet",
                gear = {
                    10808, -- Gloves of the Atal'ai Prophet
                    10807, -- Kilt of the Atal'ai Prophet
                    10806, -- Vestments of the Atal'ai Prophet
                },
            },
            {
                name = "Ogom the Wretched",
                gear = {
                    10804, -- Fist of the Damned
                    10803, -- Blade of the Wretched
                    10805, -- Eater of the Dead
                },
            },
            {
                name = "Hazzas, Morphaz, Weaver and Dreamscythe",
                gear = {
                    12465, -- Nightfall Drape
                    12466, -- Dawnspire Cord
                    12464, -- Bloodfire Talons
                    10795, -- Drakeclaw Band
                    10796, -- Drakestone
                    10797, -- Firebreather
                    12243, -- Smoldering Claw
                    12463, -- Drakefang Butcher
                },
            },
            {
                name = "Shade of Eranikus",
                gear = {
                    10833, -- Horns of Eranikus
                    10829, -- Dragon's Eye
                    10835, -- Crest of Supremacy
                    10836, -- Rod of Corrosion
                    10828, -- Dire Nail
                    10837, -- Tooth of Eranikus
                    10847, -- Dragon's Call
                },
            },
            {
                name = "Avatar of Hakkar",
                gear = {
                    10843, -- Featherskin Cape
                    12462, -- Embrace of the Wind Serpent
                    10842, -- Windscale Sarong
                    10846, -- Bloodshot Greaves
                    10845, -- Warrior's Embrace
                    10838, -- Might of Hakkar
                    10844, -- Spire of Hakkar
                    10663, -- Essence of Hakkar
                },
            },
        },
        trash = {
            10630, -- Soulcatcher Halo
            10629, -- Mistwalker Boots
            10782, -- Hakkari Shroud
            10781, -- Hakkari Breastplate
            10801, -- Slitherscale Boots
            10631, -- Murkwater Gauntlets
            10632, -- Slimescale Bracers
            10633, -- Silvershell Leggings
            10802, -- Wingveil Cloak
            10634, -- Mindseye Circle
            10780, -- Mark of Hakkar
            10624, -- Stinging Bow
            10623, -- Winter's Bite
            10625, -- Stealthblade
            10626, -- Ragehammer
            10628, -- Deathblow
            10627, -- Bludgeon of the Grinning Dog
        },
    },
    ["blackrock-depths"] = {
        name = "Blackrock Depths",
        kind = "dungeon",
        minLevel = 52, maxLevel = 60,
        source = "Icy Veins, Wowhead",
        bosses = {
            {
                name = "High Interrogator Gerstahn",
                gear = {
                    11626, -- Blackveil Cape
                    11624, -- Kentic Amice
                    22240, -- Greaves of Withering Despair
                    11625, -- Enthralled Sphere
                },
            },
            {
                name = "Lord Roccor",
                gear = {
                    22234, -- Mantle of Lost Hope
                    11632, -- Earthslag Shoulders
                    11631, -- Stoneshell Guard
                    22397, -- Idol of Ferocity
                    11630, -- Rockshard Pellets
                },
                recipes = {
                    11813, -- Formula: Smoking Heart of the Mountain
                },
            },
            {
                name = "Houndmaster Grebmar",
                gear = {
                    11623, -- Spritecaster Cape
                    11627, -- Fleetfoot Greaves
                    11628, -- Houndmaster's Bow
                    11629, -- Houndmaster's Rifle
                },
            },
            {
                name = "Gorosh the Dervish",
                gear = {
                    11726, -- Savage Gladiator Chain
                    22271, -- Leggings of Frenzied Magic
                    22257, -- Bloodclot Band
                    22266, -- Flarethorn
                },
            },
            {
                name = "Grizzle",
                gear = {
                    11722, -- Dregmetal Spaulders
                    277117, -- Savage Gladiator Shoulders
                    22270, -- Entrenching Boots
                    11703, -- Stonewall Girdle
                    11702, -- Grizzle's Skinner
                },
            },
            {
                name = "Eviscerator",
                gear = {
                    11685, -- Splinthide Shoulders
                    11686, -- Girdle of Beastial Fury
                    11730, -- Savage Gladiator Grips
                    11679, -- Rubicund Armguards
                },
            },
            {
                name = "Ok'thor the Breaker",
                gear = {
                    11662, -- Ban'thok Sash
                    11665, -- Ogreseer Fists
                    11728, -- Savage Gladiator Leggings
                    11824, -- Cyclopean Band
                },
            },
            {
                name = "Anub'shiah",
                gear = {
                    11675, -- Shadefiend Boots
                    11678, -- Carapace of Anub'shiah
                    11731, -- Savage Gladiator Greaves
                    11677, -- Graverot Cape
                },
            },
            {
                name = "Hedrum the Creeper",
                gear = {
                    11634, -- Silkweb Gloves
                    11633, -- Spiderfang Carapace
                    11729, -- Savage Gladiator Helm
                    11635, -- Hookfang Shanker
                },
            },
            {
                name = "Theldren",
                gear = {
                    22305, -- Ironweave Mantle
                    22330, -- Shroud of Arcane Mastery
                    22317, -- Lefty's Brass Knuckle
                    22318, -- Malgen's Long Bow
                },
            },
            {
                name = "Pyromancer Loregrain",
                gear = {
                    11747, -- Flamestrider Robes
                    11749, -- Searingscale Leggings
                    11748, -- Pyric Caduceus
                    11750, -- Kindling Stave
                },
                recipes = {
                    11207, -- Formula: Enchant Weapon - Fiery Weapon
                },
            },
            {
                name = "Fineous Darkvire",
                gear = {
                    11841, -- Senior Designer's Pantaloons
                    11839, -- Chief Architect's Monocle
                    11842, -- Lead Surveyor's Mantle
                    22223, -- Foreman's Head Protector
                },
            },
            {
                name = "Warder Stilgiss",
                gear = {
                    11782, -- Boreal Mantle
                    22241, -- Dark Warder's Pauldrons
                    11783, -- Chillsteel Girdle
                    22242, -- Verek's Leash
                    11755, -- Verek's Collar
                    11784, -- Arbiter's Blade
                },
            },
            {
                name = "Secret Safe",
                gear = {
                    22256, -- Mana Shaping Handwraps
                    22205, -- Black Steel Bindings
                    22255, -- Magma Forged Band
                    22254, -- Wand of Eternal Light
                },
            },
            {
                name = "Lord Incendius",
                gear = {
                    11766, -- Flameweave Cuffs
                    11764, -- Cinderhide Armsplints
                    11765, -- Pyremail Wristguards
                    11767, -- Emberplate Armguards
                },
            },
            {
                name = "Bael'Gar",
                gear = {
                    11807, -- Sash of the Burning Heart
                    11802, -- Lavacrest Leggings
                    11805, -- Rubidium Hammer
                    11803, -- Force of Magma
                },
            },
            {
                name = "General Angerforge",
                gear = {
                    11821, -- Warstrife Leggings
                    11820, -- Royal Decorated Armor
                    11816, -- Angerforge's Battle Axe
                    11817, -- Lord General's Sword
                    18550, -- Force of Will
                },
            },
            {
                name = "Golem Lord Argelmach",
                gear = {
                    11822, -- Omnicast Boots
                    11823, -- Luminary Kilt
                    11669, -- Naglering
                    11819, -- Second Wind
                },
            },
            {
                name = "Hurley Blackbreath",
                gear = {
                    18043, -- Coal Miner Boots
                    22275, -- Firemoss Boots
                    11735, -- Ragefury Eyepatch
                    18044, -- Hurley's Tankard
                },
            },
            {
                name = "Phalanx",
                gear = {
                    22212, -- Golem Fitted Pauldrons
                    11745, -- Fists of Phalanx
                    11746, -- Golem Skull Helm
                    276879, -- Backroom Bulwark
                    11744, -- Bloodfist
                },
            },
            {
                name = "Ribbly Screwspigot",
                gear = {
                    11742, -- Wayfarer's Knapsack
                },
            },
            {
                name = "Plugger Spazzring",
                gear = {
                    12793, -- Mixologist's Tunic
                    276877, -- Brewmancer Nightcap
                    12791, -- Barman Shanker
                },
            },
            {
                name = "Ambassador Flamelash",
                gear = {
                    11812, -- Cape of the Fire Salamander
                    11808, -- Circle of Flame
                    11814, -- Molten Fists
                    11832, -- Burst of Knowledge
                    11809, -- Flame Wrath
                },
            },
            {
                name = "Panzor the Invincible",
                gear = {
                    22245, -- Soot Encrusted Footwear
                    11787, -- Shalehusk Boots
                    11785, -- Rock Golem Bulwark
                    11786, -- Stone of the Earth
                },
            },
            {
                name = "The Seven",
                gear = {
                    11925, -- Ghostshroud
                    11929, -- Haunting Specter Leggings
                    11926, -- Deathdealer Breastplate
                    11927, -- Legplates of the Eternal Guardian
                    11920, -- Wraith Scythe
                    11922, -- Blood-etched Blade
                    11923, -- The Hammer of Grace
                    11921, -- Impervious Giant
                },
            },
            {
                name = "Magmus",
                gear = {
                    11746, -- Golem Skull Helm
                    11935, -- Magmus Stone
                    22208, -- Lavastone Hammer
                    22400, -- Libram of Truth
                    22395, -- Totem of Rage
                },
            },
            {
                name = "Princess Moira Bronzebeard",
                gear = {
                    12554, -- Hands of the Exalted Herald
                    12556, -- High Priestess Boots
                    12553, -- Swiftwalker Boots
                    12557, -- Ebonsteel Spaulders
                },
            },
            {
                name = "Emperor Dagran Thaurissan",
                gear = {
                    11924, -- Robes of the Royal Crown
                    22204, -- Wristguards of Renown
                    22207, -- Sash of the Grand Hunt
                    11930, -- The Emperor's New Cape
                    11933, -- Imperial Jewel
                    11934, -- Emperor's Seal
                    11815, -- Hand of Justice
                    11928, -- Thaurissan's Royal Scepter
                    11684, -- Ironfoe
                    11931, -- Dreadforge Retaliator
                    11932, -- Guiding Stave of Wisdom
                },
            },
        },
        trash = {
            12542, -- Funeral Pyre Vestment
            12546, -- Aristocratic Cuffs
            12549, -- Braincage
            12547, -- Mar Alom's Grip
            12555, -- Battlechaser's Greaves
            12550, -- Runed Golem Shackles
            12551, -- Stoneshield Cloak
            12552, -- Blisterbane Wrap
            12527, -- Ribsplitter
            12535, -- Doomforged Straightedge
            12531, -- Searing Needle
            12528, -- The Judge's Gavel
            12532, -- Spire of the Stoneshaper
        },
    },
    ["dire-maul-east"] = {
        name = "Dire Maul: East",
        kind = "dungeon",
        minLevel = 54, maxLevel = 60,
        source = "Icy Veins, Wowhead",
        bosses = {
            {
                name = "Pusillin",
                gear = {
                    18316, -- Obsidian Bauble
                    18320, -- Demondash Spaulders
                },
                recipes = {
                    18267, -- Recipe: Runn Tum Tuber Surprise
                },
            },
            {
                name = "Zevrim Thornhoof",
                gear = {
                    18308, -- Clever Hat
                    18319, -- Fervent Helm
                    18313, -- Helm of Awareness
                    18306, -- Gloves of Shadowy Mist
                    18323, -- Satyr's Bow
                },
            },
            {
                name = "Hydrospawn",
                gear = {
                    18307, -- Riptide Shoes
                    18322, -- Waterspout Boots
                    18305, -- Breakwater Legguards
                    18317, -- Tempest Talisman
                    18324, -- Waveslicer
                },
            },
            {
                name = "Lethtendris",
                gear = {
                    18325, -- Felhide Cap
                    18302, -- Band of Vigor
                    18311, -- Quel'dorai Channeling Rod
                    18301, -- Lethtendris's Wand
                    18354, -- Pimgib's Collar
                },
            },
            {
                name = "Alzzin the Wildshaper",
                gear = {
                    18328, -- Shadewood Cloak
                    18327, -- Whipvine Cord
                    18309, -- Gloves of Restoration
                    18318, -- Merciful Greaves
                    18312, -- Energized Chestplate
                    18326, -- Razor Gauntlets
                    18314, -- Ring of Demonic Guile
                    18315, -- Ring of Demonic Potency
                    18321, -- Energetic Rod
                    18310, -- Fiendish Machete
                },
            },
            {
                name = "Isalien",
                gear = {
                    22304, -- Ironweave Gloves
                    22472, -- Boots of Ferocity
                    22315, -- Hammer of Revitalization
                    22314, -- Huntsman's Harpoon
                    22401, -- Libram of Hope
                    22345, -- Totem of Tides
                },
            },
        },
        trash = {
            18295, -- Phasing Boots
            18344, -- Stonebark Gauntlets
            18296, -- Marksman Bands
            18289, -- Barbed Thorn Necklace
        },
    },
    ["blackmaw-hold"] = {
        name = "Blackmaw Hold",
        kind = "dungeon",
        minLevel = 55, maxLevel = 60,
        source = "Icy Veins",
        bosses = {
            {
                name = "Impaan the Imprisoner",
                gear = {
                    280057, -- Robes of Dark Summons
                    280058, -- Impish Chain Hood
                    280056, -- Flameslash Crescent
                },
            },
            {
                name = "Bonesnout the Unbroken",
                gear = {
                    280061, -- Spike Crested Bracers
                    280060, -- Lucky Shovelnose Tuft
                    280059, -- Tuskblade Halberd
                },
            },
            {
                name = "Moontouched Wanderer",
                gear = {
                    280079, -- Lunarlight Robe
                    280080, -- Claymore of Two Moons
                },
            },
            {
                name = "Gortek the Apprentice",
                gear = {
                    280078, -- Apprentice's Protective Treads
                    280077, -- Fist of Revelation
                },
            },
            {
                name = "Tunnelweb Matriarch",
                gear = {
                    280086, -- Octofinger Gauntlets
                    280085, -- Tunnelweb Pincer
                },
            },
            {
                name = "Sabella No-Eyes",
                gear = {
                    280084, -- Furbolg Rib Protector
                    280083, -- Truesight Rifle
                },
            },
            {
                name = "Mopes",
                gear = {
                    280081, -- Sad-Sack Sandals
                    280082, -- Staff of Sorrow
                },
            },
            {
                name = "Withermaw",
                gear = {
                    280064, -- Withering Grips
                    280062, -- Cloak of the Fleshborer
                    280063, -- Bloodfur Bulwark
                },
            },
            {
                name = "Elder Shaman Bloodmane",
                gear = {
                    280070, -- Veilpiercer Girdle
                    280069, -- Shamanic Wristguards
                    280068, -- Bloody Claws of Attack
                },
            },
            {
                name = "Clawbert and Blackmaw Behemoth",
                gear = {
                    280066, -- Trousers of the Ebon Giant
                    280067, -- Blackmaw Chain Belt
                    280065, -- Behemoth Bones
                },
            },
            {
                name = "Unbound Spirit",
                gear = {
                    280072, -- Cowl of Dark Ambition
                    280073, -- Burnished Pridescales
                    280071, -- Flamebreak Talisman
                },
            },
            {
                name = "Varrox Bleakhoof",
                gear = {
                    280076, -- Horns of Varrox
                    280075, -- Bleak Eye Shoulderplates
                    280074, -- Scalding Flamehoof
                },
            },
        },
        trash = {
            287028, -- Tormented Cuffs
            287029, -- Nature Guardian's Legguards
            287030, -- Blackmaw Bindings
            287031, -- Spearfisher's Waders
            287032, -- Den Champion's Binding
            287033, -- Furbolg Berserker's Boots
            287035, -- Demon Worshipper's Necklace
            287034, -- Grove Subjugator's Blade
            287036, -- Satyr's Touch
        },
    },
    ["lower-blackrock-spire"] = {
        name = "Lower Blackrock Spire",
        kind = "dungeon",
        minLevel = 55, maxLevel = 60,
        source = "Icy Veins",
        bosses = {
            {
                name = "Spirestone Butcher",
                gear = {
                    12608, -- Butcher's Apron
                    13286, -- Rivenspike
                },
            },
            {
                name = "Spirestone Battle Lord",
                gear = {
                    13284, -- Swiftdart Battleboots
                    13285, -- The Blackrock Slicer
                },
            },
            {
                name = "Spirestone Lord Magus",
                gear = {
                    13282, -- Ogreseer Tower Boots
                    13283, -- Magus Ring
                    13261, -- Globe of D'sak
                },
            },
            {
                name = "Highlord Omokk",
                gear = {
                    13170, -- Skyshroud Leggings
                    13169, -- Tressermane Leggings
                    16670, -- Boots of Elements
                    13166, -- Slamshot Shoulders
                    13168, -- Plate of the Shaman King
                    13167, -- Fist of Omokk
                    12336, -- Gemstone of Spirestone
                },
            },
            {
                name = "Shadow Hunter Vosh'gajin",
                gear = {
                    12626, -- Funeral Cuffs
                    13257, -- Demonic Runed Spaulders
                    16712, -- Shadowcraft Gloves
                    13255, -- Trueaim Gauntlets
                    12653, -- Riphook
                    12651, -- Blackcrow
                    12654, -- Doomshot
                },
            },
            {
                name = "War Master Voone",
                gear = {
                    22231, -- Kayser's Boots of Precision
                    13179, -- Brazecore Armguards
                    16676, -- Beaststalker's Gloves
                    13177, -- Talisman of Evasion
                    12582, -- Keris of Zul'Serak
                    13173, -- Flightblade Throwing Axe
                    12335, -- Gemstone of Smolderthorn
                },
            },
            {
                name = "Mor Grayhoof",
                gear = {
                    22306, -- Ironweave Belt
                    22325, -- Belt of the Trickster
                    22319, -- Tome of Divine Right
                    22322, -- The Jaw Breaker
                    22398, -- Idol of Rejuvenation
                },
            },
            {
                name = "Ghok Bashguud",
                gear = {
                    13203, -- Armswake Cloak
                    13198, -- Hurd Smasher
                    13204, -- Bashguuder
                },
            },
            {
                name = "Mother Smolderweb",
                gear = {
                    16715, -- Wildheart Boots
                    13244, -- Gilded Gauntlets
                    13213, -- Smolderweb's Eye
                    13183, -- Venomspitter
                },
            },
            {
                name = "Crystal Fang",
                gear = {
                    13185, -- Sunderseer Mantle
                    13184, -- Fallbrush Handgrips
                    13218, -- Fang of the Crystal Spider
                },
            },
            {
                name = "Urok Doomhowl",
                gear = {
                    13258, -- Slaghide Gauntlets
                    22232, -- Marksman's Girdle
                    13259, -- Ribsteel Footguards
                    13178, -- Rosewine Circle
                    13053, -- Doombringer
                },
            },
            {
                name = "Quartermaster Zigris",
                gear = {
                    13253, -- Hands of Power
                    13252, -- Cloudrunner Girdle
                },
            },
            {
                name = "Halycon",
                gear = {
                    22313, -- Ironweave Bracers
                    13210, -- Pads of the Dread Wolf
                    13211, -- Slashclaw Bracers
                    13212, -- Halycon's Spiked Collar
                },
            },
            {
                name = "Gizrul the Slavener",
                gear = {
                    13206, -- Wolfshear Leggings
                    13208, -- Bleak Howler Armguards
                    16718, -- Wildheart Spaulders
                    13205, -- Rhombeard Protector
                },
            },
            {
                name = "Bannok Grimaxe",
                gear = {
                    12634, -- Chiselbrand Girdle
                    12637, -- Backusarian Gauntlets
                    12621, -- Demonfork
                },
            },
            {
                name = "Overlord Wyrmthalak",
                gear = {
                    16679, -- Beaststalker's Mantle
                    13162, -- Reiver Claws
                    13143, -- Mark of the Dragon Lord
                    22321, -- Heart of Wyrmthalak
                    13164, -- Heart of the Scale
                    13163, -- Relentless Scythe
                    13161, -- Trindlehaven Staff
                    12337, -- Gemstone of Bloodaxe
                },
            },
        },
        trash = {
            16696, -- Devout Belt
            16685, -- Magister's Belt
            16683, -- Magister's Bindings
            16703, -- Dreadmist Bracers
            16713, -- Shadowcraft Belt
            16716, -- Wildheart Belt
            16680, -- Beaststalker's Belt
            16673, -- Cord of Elements
            16736, -- Belt of Valor
            16735, -- Bracers of Valor
            13260, -- Wind Dancer Boots
        },
    },
    ["dire-maul-west"] = {
        name = "Dire Maul: West",
        kind = "dungeon",
        minLevel = 56, maxLevel = 60,
        source = "Icy Veins",
        bosses = {
            {
                name = "Tendris Warpwood",
                gear = {
                    18390, -- Tanglemoss Leggings
                    18393, -- Warpwood Binding
                    18352, -- Petrified Bark Shield
                    18353, -- Stoneflower Staff
                },
            },
            {
                name = "Tsu'zee",
                gear = {
                    18387, -- Brightspark Gloves
                    18346, -- Threadbare Trousers
                    18345, -- Murmuring Ring
                },
            },
            {
                name = "Magister Kalendris",
                gear = {
                    18350, -- Amplifying Cloak
                    18374, -- Flamescarred Shoulders
                    18351, -- Magically Sealed Bracers
                    18397, -- Elder Magus Pendant
                    18371, -- Mindtap Talisman
                },
            },
            {
                name = "Illyanna Ravenoak",
                gear = {
                    18386, -- Padre's Trousers
                    18349, -- Gauntlets of Accuracy
                    18383, -- Force Imbued Gauntlets
                    18347, -- Well Balanced Axe
                },
            },
            {
                name = "Immol'thar",
                gear = {
                    18385, -- Robe of Everlasting Night
                    18391, -- Eyestalk Cord
                    18377, -- Quickdraw Gloves
                    18394, -- Demon Howl Wristguards
                    18379, -- Odious Greaves
                    18384, -- Bile-etched Spaulders
                    18389, -- Cloak of the Cosmos
                    18381, -- Evil Eye Pendant
                    18372, -- Blade of the New Moon
                    18370, -- Vigilance Charm
                },
            },
            {
                name = "Prince Tortheldrin",
                gear = {
                    18375, -- Bracers of the Eclipse
                    18373, -- Chestplate of Tranquility
                    18378, -- Silvermoon Leggings
                    18380, -- Eldritch Reinforced Legplates
                    18395, -- Emerald Flame Ring
                    18382, -- Fluctuating Cloak
                    18392, -- Distracting Dagger
                    18396, -- Mind Carver
                    18388, -- Stoneshatter
                    18376, -- Timeworn Mace
                },
            },
        },
    },
    ["dire-maul-north"] = {
        name = "Dire Maul: North",
        kind = "dungeon",
        minLevel = 56, maxLevel = 60,
        source = "Icy Veins",
        bosses = {
            {
                name = "Guards Mol'dar, Fengus and Slip'kik",
                gear = {
                    18497, -- Sublime Wristguards
                    18450, -- Robe of Combustion
                    18451, -- Hyena Hide Belt
                    18494, -- Denwatcher's Shoulders
                    18458, -- Modest Armguards
                    18493, -- Bulky Iron Spaulders
                    18459, -- Gallant's Wristguards
                    18496, -- Heliotrope Cloak
                    18464, -- Gordok Nose Ring
                    18498, -- Hedgecutter
                    18462, -- Jagged Bone Fist
                    18460, -- Unsophisticated Hand Cannon
                },
            },
            {
                name = "Stomper Kreeg",
                gear = {
                    18425, -- Kreeg's Mug
                },
            },
            {
                name = "Captain Kromcrush",
                gear = {
                    18507, -- Boots of the Full Moon
                    18503, -- Kromcrush's Chestplate
                    18505, -- Mugger's Belt
                    18502, -- Monstrous Glaive
                },
            },
            {
                name = "Cho'Rush the Observer",
                gear = {
                    18490, -- Insightful Hood
                    18483, -- Mana Channeling Wand
                    18485, -- Observer's Shield
                    18484, -- Cho'Rush's Blade
                },
            },
            {
                name = "King Gordok",
                gear = {
                    18526, -- Crown of the Ogre King
                    18525, -- Bracers of Prosperity
                    18521, -- Grimy Metal Boots
                    18527, -- Harmonious Gauntlets
                    18524, -- Leggings of Destruction
                    18522, -- Band of the Ogre King
                    18523, -- Brightly Glowing Stone
                    18520, -- Barbarous Blade
                },
            },
            {
                name = "Gordok Tribute Chest",
                gear = {
                    18538, -- Treant's Bane
                    18532, -- Mindsurge Robe
                    18475, -- Oddly Magical Belt
                    18528, -- Cyclone Spaulders
                    18478, -- Hyena Hide Jerkin
                    18477, -- Shaggy Leggings
                    18476, -- Mud Stained Boots
                    18479, -- Carrion Scorpid Helm
                    18530, -- Ogre Forged Hauberk
                    18480, -- Scarab Plate Helm
                    18533, -- Gordok Bracers of Power
                    18529, -- Elemental Plate Girdle
                    18500, -- Tarnished Elven Ring
                    18499, -- Barrier Shield
                    18537, -- Counterattack Lodestone
                    18495, -- Redoubt Cloak
                    18534, -- Rod of the Ogre Magi
                    18531, -- Unyielding Maul
                    18482, -- Ogre Toothpick Shooter
                    18481, -- Skullcracking Mace
                },
            },
        },
    },
    ["scholomance"] = {
        name = "Scholomance",
        kind = "dungeon",
        minLevel = 58, maxLevel = 60,
        source = "Icy Veins",
        bosses = {
            {
                name = "Kirtonos the Herald",
                gear = {
                    13956, -- Clutch of Andros
                    13957, -- Gargoyle Slashers
                    13969, -- Loomguard Armbraces
                    13967, -- Windreaver Greaves
                    13955, -- Stoneform Shoulders
                    16734, -- Boots of Valor
                    13960, -- Heart of the Fiend
                    14024, -- Frightalon
                    13983, -- Gravestone War Axe
                },
            },
            {
                name = "Jandice Barov",
                gear = {
                    16701, -- Dreadmist Mantle
                    14545, -- Ghostloom Leggings
                    14548, -- Royal Cap Spaulders
                    18690, -- Wraithplate Leggings
                    18689, -- Phantasmal Cloak
                    22394, -- Staff of Metanoia
                    14541, -- Barovian Family Sword
                },
            },
            {
                name = "Rattlegore",
                gear = {
                    14538, -- Deadwalker Mantle
                    14539, -- Bone Ring Helm
                    10256, -- Adventurer's Bracers
                    16711, -- Shadowcraft Boots
                    18686, -- Bone Golem Shoulders
                    14537, -- Corpselight Greaves
                    14528, -- Rattlecage Buckler
                    14531, -- Frightskull Shaft
                },
            },
            {
                name = "Marduk Blackpool",
                gear = {
                    276071, -- The Black Helm
                    18692, -- Death Knight Sabatons
                    14576, -- Ebon Hilt of Marduk
                    276069, -- Gravetoll Gavel
                },
            },
            {
                name = "Vectus",
                gear = {
                    14577, -- Skullsmoke Pants
                    276072, -- Soulwoven Drape
                    18691, -- Dark Advisor's Pendant
                    276073, -- Band of the Damned
                },
            },
            {
                name = "Ras Frostwhisper",
                gear = {
                    13314, -- Alanna's Embrace
                    16689, -- Magister's Mantle
                    14340, -- Freezing Lich Robes
                    18693, -- Shivery Handwraps
                    14503, -- Death's Clutch
                    14502, -- Frostbite Girdle
                    14522, -- Maelstrom Leggings
                    18694, -- Shadowy Mail Greaves
                    14525, -- Boneclenched Gauntlets
                    18696, -- Intricately Runed Shield
                    18695, -- Spellbound Tome
                    13952, -- Iceblade Hacker
                    14487, -- Bonechill Hammer
                },
            },
            {
                name = "Kormok",
                gear = {
                    22303, -- Ironweave Pants
                    22326, -- Amalgam's Band
                    22331, -- Band of the Steadfast Hero
                    22332, -- Blade of Necromancy
                    22333, -- Hammer of Divine Might
                },
            },
            {
                name = "Instructor Malicia",
                gear = {
                    16710, -- Shadowcraft Bracers
                },
            },
            {
                name = "Doctor Theolen Krastinov",
                gear = {
                    16684, -- Magister's Gloves
                    14617, -- Sawbones Shirt
                },
            },
            {
                name = "Lorekeeper Polkelt",
                gear = {
                    16705, -- Dreadmist Wraps
                },
            },
            {
                name = "The Ravenian",
                gear = {
                    16716, -- Wildheart Belt
                },
            },
            {
                name = "Lord Alexei Barov",
                gear = {
                    16722, -- Lightforge Bracers
                },
            },
            {
                name = "Darkmaster Gandling",
                gear = {
                    13937, -- Headmaster's Charge
                    13944, -- Tombstone Breastplate
                    13398, -- Boots of the Shrieker
                    13951, -- Vigorsteel Vambraces
                    22433, -- Don Mauricio's Band of Domination
                    13938, -- Bonecreeper Stylus
                    13953, -- Silent Fang
                    13964, -- Witchblade
                    16686, -- Magister's Crown
                    16693, -- Devout Crown
                    16698, -- Dreadmist Mask
                    16720, -- Wildheart Cowl
                    16707, -- Shadowcraft Cap
                    16677, -- Beaststalker's Cap
                    16667, -- Coif of Elements
                    16727, -- Lightforge Helm
                    16731, -- Helm of Valor
                },
            },
            {
                name = "Final area minibosses (shared)",
                gear = {
                    14633, -- Necropile Mantle
                    14626, -- Necropile Robe
                    14629, -- Necropile Cuffs
                    14632, -- Necropile Leggings
                    14631, -- Necropile Boots
                    14637, -- Cadaverous Armor
                    14640, -- Cadaverous Gloves
                    14636, -- Cadaverous Belt
                    14638, -- Cadaverous Leggings
                    14641, -- Cadaverous Walkers
                    14611, -- Bloodmail Hauberk
                    14615, -- Bloodmail Gauntlets
                    14612, -- Bloodmail Legguards
                    14614, -- Bloodmail Belt
                    14616, -- Bloodmail Boots
                    14624, -- Deathbone Chestplate
                    14622, -- Deathbone Gauntlets
                    14620, -- Deathbone Girdle
                    14621, -- Deathbone Sabatons
                    14623, -- Deathbone Legguards
                    18680, -- Ancient Bone Bow
                    18681, -- Burial Shawl
                    18682, -- Ghoul Skin Leggings
                    18684, -- Dimly Opalescent Ring
                    18683, -- Hammer of the Vesper
                    23201, -- Libram of Divinity
                    23200, -- Totem of Sustaining
                },
            },
        },
    },
    ["the-shapers-terrace"] = {
        name = "Shaper's Terrace",
        kind = "dungeon",
        minLevel = 58, maxLevel = 60,
        source = "Icy Veins",
        bosses = {
            {
                name = "Titanosaur",
                gear = {
                    280011, -- Deeproar Cord
                    280010, -- Gargantuan Wristguards
                    280009, -- Titanosaur Scale Pendant
                },
            },
            {
                name = "Venomridge",
                gear = {
                    280016, -- Spiderchitin Wrap
                    280017, -- Octoclaw Chain Boots
                    280015, -- Venomvessel Ring
                },
            },
            {
                name = "Thunderhoof",
                gear = {
                    280019, -- Dinofrill Casque
                    280020, -- Deep Jungle Rifle
                    280018, -- Hammer of Thundering Hooves
                },
            },
            {
                name = "Direhorn Matriarch",
                gear = {
                    280045, -- Regal Direhorn Drape
                    280022, -- Scaleguard Scimitar
                    280021, -- Tooth of the Matriarch
                },
            },
            {
                name = "Cinder",
                gear = {
                    280028, -- Heartflame Gauntlets
                    280029, -- Cinderedge Crescent
                },
            },
            {
                name = "Bolt",
                gear = {
                    280031, -- Sparklance Wand
                    280032, -- Bolt's Charged Eyeball
                },
            },
            {
                name = "Snowtalon",
                gear = {
                    280026, -- Albinofur Grips
                    280027, -- Crownroar Chestplate
                },
            },
            {
                name = "Vitrix",
                gear = {
                    280027, -- Crownroar Chestplate
                    280031, -- Sparklance Wand
                },
            },
            {
                name = "Izha'Rel and Tor'Rel",
                gear = {
                    280013, -- Frostfang Mail Vest
                    280014, -- Raptorscale Bulwark
                    280012, -- Talon of Tor'Rel
                },
            },
            {
                name = "Nanaya",
                gear = {
                    280025, -- Leggings of Curation
                    280024, -- Legplates of Reinforced Crystal
                    280023, -- Nanaya's Control Spire
                },
            },
        },
        trash = {
            287044, -- Predator's Shroud
            287037, -- Shaper's Robe
            287038, -- Naturopathy Footpads
            287039, -- Tattered Explorer's Cuffs
            287040, -- Dinosaur Hide Belt
            287041, -- Time-Forgotten Bindings
            287042, -- Pauldrons of the Stone Guardian
            287043, -- Predaceous Band
            287045, -- Ancient Mattock
            287046, -- Pylon Poker
        },
    },
    ["stratholme-live"] = {
        name = "Stratholme: Living",
        kind = "dungeon",
        minLevel = 58, maxLevel = 60,
        source = "Icy Veins",
        bosses = {
            {
                name = "Skul",
                gear = {
                    13395, -- Skul's Fingerbone Claws
                    13394, -- Skul's Cold Embrace
                    13396, -- Skul's Ghastly Touch
                },
            },
            {
                name = "Hearthsinger Forresten",
                gear = {
                    16682, -- Magister's Boots
                    13378, -- Songbird Blouse
                    13383, -- Woollies of the Prancing Minstrel
                    13384, -- Rainbow Girdle
                    13379, -- Piccolo of the Flaming Fire
                },
            },
            {
                name = "Ezra Grimm",
                gear = {
                    276394, -- Luxurious Smoking Jacket
                    276395, -- Grimm's Packing Gloves
                    276396, -- Ezra's Seal of Authenticity
                },
            },
            {
                name = "The Unforgiven",
                gear = {
                    13409, -- Tearfall Bracers
                    16717, -- Wildheart Gloves
                    13404, -- Mask of the Unforgiven
                    13405, -- Wailing Nightbane Pauldrons
                    13408, -- Soul Breaker
                },
            },
            {
                name = "Postmaster Malown",
                gear = {
                    13390, -- The Postmaster's Band
                    13388, -- The Postmaster's Tunic
                    13389, -- The Postmaster's Trousers
                    13391, -- The Postmaster's Treads
                    13392, -- The Postmaster's Seal
                    13393, -- Malown's Slam
                },
            },
            {
                name = "Timmy the Cruel",
                gear = {
                    13403, -- Grimgore Noose
                    13402, -- Timmy's Galoshes
                    16724, -- Lightforge Gauntlets
                    13400, -- Vambraces of the Sadist
                    13401, -- The Cruel Hand of Timmy
                },
            },
            {
                name = "Malor the Zealous",
                gear = {
                    276399, -- Plate of the Scarlet Bastion
                    276398, -- Scarlet Malice
                    276397, -- Hand of the Zealous
                },
            },
            {
                name = "Crimson Hammersmith",
                gear = {
                    276404, -- Masterwork Crimson Hammer
                    276419, -- Lightcrest Hammer
                    276403, -- Scarlet Bonebreaker
                },
            },
            {
                name = "Cannon Master Willey",
                gear = {
                    22405, -- Mantle of the Scarlet Crusade
                    22407, -- Helm of the New Moon
                    16708, -- Shadowcraft Spaulders
                    18721, -- Barrage Girdle
                    13381, -- Master Cannoneer Boots
                    22403, -- Nacreous Shell Necklace
                    22404, -- Willey's Back Scratcher
                    22406, -- Redemption
                    13380, -- Willey's Portable Howitzer
                    13382, -- Cannonball Runner
                    13377, -- Miniature Cannon Balls
                },
            },
            {
                name = "Archivist Galford",
                gear = {
                    13386, -- Archivist Cape
                    16692, -- Devout Gloves
                    18716, -- Ash Covered Boots
                    13387, -- Foresight Girdle
                    13385, -- Tome of Knowledge
                },
            },
            {
                name = "Balnazzar",
                gear = {
                    18720, -- Shroud of the Nathrezim
                    13369, -- Fire Striders
                    13358, -- Wyrmtongue Shoulders
                    13359, -- Crown of Tyranny
                    18718, -- Grand Crusader's Helm
                    16725, -- Lightforge Boots
                    12103, -- Star of Mystaria
                    13360, -- Gift of the Elven Magi
                    13348, -- Demonshear
                    18717, -- Hammer of the Grand Crusader
                },
                recipes = {
                    13353, -- Book of the Dead
                },
            },
            {
                name = "Jarien and Sothos",
                gear = {
                    22301, -- Ironweave Robe
                    22334, -- Band of Mending
                    22327, -- Amulet of the Redeemed
                    22329, -- Scepter of Interminable Focus
                    22328, -- Legplates of Vigilance
                },
            },
        },
        trash = {
            12811, -- Righteous Orb
            18743, -- Gracious Cape
            18745, -- Sacred Cloth Leggings
            18736, -- Plaguehound Leggings
            18741, -- Morlune's Bracer
            18742, -- Stratholme Militia Shoulderguard
            18744, -- Plaguebat Fur Gloves
            17061, -- Juno's Shadow
        },
    },
    ["stratholme-undead"] = {
        name = "Stratholme: Undead",
        kind = "dungeon",
        minLevel = 58, maxLevel = 60,
        source = "Icy Veins",
        bosses = {
            {
                name = "Stonespine",
                gear = {
                    13954, -- Verdant Footpads
                    13397, -- Stoneskin Gargoyle Cape
                    13399, -- Gargoyle Shredder Talons
                },
            },
            {
                name = "Nerub'enkan",
                gear = {
                    18740, -- Thuzadin Sash
                    13530, -- Fangdrip Runners
                    13531, -- Crypt Stalker Leggings
                    13532, -- Darkspinner Claws
                    16675, -- Beaststalker's Boots
                    13533, -- Acid-etched Pauldrons
                    18739, -- Chitinous Plate Legguards
                    13529, -- Husk of Nerub'enkan
                    18738, -- Carapace Spine Crossbow
                },
            },
            {
                name = "Black Guard Swordsmith",
                gear = {
                    276455, -- Swordsmith Mitts
                    276434, -- Black Guard Skullcap
                    276456, -- Plague Defiled Buckler
                },
            },
            {
                name = "Baroness Anastari",
                gear = {
                    13535, -- Coldtouch Phantom Wraps
                    18730, -- Shadowy Laced Handwraps
                    16704, -- Dreadmist Sandals
                    13537, -- Chillhide Bracers
                    13538, -- Windshrieker Pauldrons
                    13539, -- Banshee's Touch
                    18728, -- Anastari Heirloom
                    18729, -- Screeching Bow
                    13534, -- Banshee Finger
                },
            },
            {
                name = "Maleki the Pallid",
                gear = {
                    13525, -- Darkbind Fingers
                    16691, -- Devout Sandals
                    18735, -- Maleki's Footwraps
                    13526, -- Flamescarred Girdle
                    13528, -- Twilight Void Bracers
                    13527, -- Lavawalker Greaves
                    18734, -- Pale Moon Cloak
                    13524, -- Skull of Burning Shadows
                    18737, -- Bone Slicing Hatchet
                },
            },
            {
                name = "Magistrate Barthilas",
                gear = {
                    18727, -- Crimson Felt Hat
                    18726, -- Magistrate's Cuffs
                    18722, -- Death Grips
                    13376, -- Royal Tribunal Cloak
                    23198, -- Idol of Brutality
                    18725, -- Peacemaker
                },
            },
            {
                name = "Ramstein the Gorger",
                gear = {
                    13374, -- Soulstealer Mantle
                    16737, -- Gauntlets of Valor
                    18723, -- Animated Chain Necklace
                    13373, -- Band of Flesh
                    13375, -- Crest of Retribution
                    13515, -- Ramstein's Lightning Bolts
                    13372, -- Slavedriver's Cane
                },
            },
            {
                name = "Baron Rivendare",
                gear = {
                    13335, -- Deathcharger's Reins
                    13505, -- Runeblade of Baron Rivendare
                    22412, -- Thuzadin Mantle
                    13346, -- Robes of the Exalted
                    22409, -- Tunic of the Crescent Moon
                    13344, -- Dracorian Gauntlets
                    22411, -- Helm of the Executioner
                    13340, -- Cape of the Black Baron
                    13345, -- Seal of Rivendare
                    22408, -- Ritssyn's Wand of Bad Mojo
                    13349, -- Scepter of the Unholy
                    13361, -- Skullforge Reaver
                    13368, -- Bonescraper
                    16687, -- Magister's Leggings
                    16694, -- Devout Skirt
                    16699, -- Dreadmist Leggings
                    16719, -- Wildheart Kilt
                    16709, -- Shadowcraft Pants
                    16678, -- Beaststalker's Pants
                    16668, -- Kilt of Elements
                    16728, -- Lightforge Legplates
                    16732, -- Legplates of Valor
                },
            },
        },
        trash = {
            18743, -- Gracious Cape
            18745, -- Sacred Cloth Leggings
            18736, -- Plaguehound Leggings
            18741, -- Morlune's Bracer
            18742, -- Stratholme Militia Shoulderguard
            18744, -- Plaguebat Fur Gloves
            17061, -- Juno's Shadow
        },
    },
    ["upper-blackrock-spire"] = {
        name = "Upper Blackrock Spire",
        kind = "dungeon",
        minLevel = 59, maxLevel = 60,
        source = "Icy Veins",
        bosses = {
            {
                name = "Pyroguard Emberseer",
                gear = {
                    12905, -- Wildfire Cape
                    12927, -- Truestrike Shoulders
                    16672, -- Gauntlets of Elements
                    12929, -- Emberfury Talisman
                    12926, -- Flaming Band
                },
            },
            {
                name = "Solakar Flamewreath",
                gear = {
                    16695, -- Devout Mantle
                    12609, -- Polychromatic Visionwrap
                    12589, -- Dustfeather Sash
                    12603, -- Nightbrace Tunic
                    12606, -- Crystallized Girdle
                },
            },
            {
                name = "Goraluk Anvilcrack",
                gear = {
                    18047, -- Flame Walkers
                    13502, -- Handcrafted Mastersmith Girdle
                    13498, -- Handcrafted Mastersmith Leggings
                    18048, -- Mastersmith's Hammer
                },
            },
            {
                name = "Jed Runewatcher",
                gear = {
                    12604, -- Starfire Tiara
                    12605, -- Serpentine Skuller
                    12930, -- Briarwood Reed
                },
            },
            {
                name = "Gyth",
                gear = {
                    12871, -- Chromatic Carapace
                    22225, -- Dragonskin Cowl
                    12960, -- Tribal War Feathers
                    12953, -- Dragoneye Coif
                    16669, -- Pauldrons of Elements
                    12952, -- Gyth's Skull
                },
            },
            {
                name = "Warchief Rend Blackhand",
                gear = {
                    12590, -- Felstriker
                    18102, -- Dragonrider Boots
                    22247, -- Faith Healer's Boots
                    12587, -- Eye of Rend
                    18104, -- Feralsurge Girdle
                    16733, -- Spaulders of Valor
                    12936, -- Battleborn Armbraces
                    12935, -- Warmaster Legguards
                    18103, -- Band of Rumination
                    12940, -- Dal'Rend's Sacred Charge
                    12939, -- Dal'Rend's Tribal Guardian
                    12583, -- Blackhand Doomsaw
                },
            },
            {
                name = "The Beast",
                gear = {
                    12967, -- Bloodmoon Cloak
                    12968, -- Frostweaver Cape
                    12965, -- Spiritshroud Leggings
                    22311, -- Ironweave Boots
                    12966, -- Blackmist Armguards
                    12963, -- Blademaster Leggings
                    12964, -- Tristam Legguards
                    16729, -- Lightforge Spaulders
                    12709, -- Pip's Skinner
                    12969, -- Seeping Willow
                },
            },
            {
                name = "Lord Valthalak",
                gear = {
                    22337, -- Shroud of Domination
                    22302, -- Ironweave Cowl
                    22342, -- Leggings of Torment
                    22343, -- Handguards of Savagery
                    22340, -- Pendant of Celerity
                    22339, -- Rune Band of Wizardry
                    22336, -- Draconian Aegis of the Legion
                    22335, -- Lord Valthalak's Staff of Command
                },
            },
            {
                name = "General Drakkisath",
                gear = {
                    12592, -- Blackblade of Shahram
                    22269, -- Shadow Prowler's Cloak
                    22267, -- Spellweaver's Turban
                    13142, -- Brigam Girdle
                    13141, -- Tooth of Gnarr
                    13098, -- Painweaver Band
                    12602, -- Draconian Deflector
                    22253, -- Tome of the Lost
                    22268, -- Draconic Infused Emblem
                    16688, -- Magister's Robes
                    16690, -- Devout Robe
                    16700, -- Dreadmist Robe
                    16706, -- Wildheart Vest
                    16721, -- Shadowcraft Tunic
                    16674, -- Beaststalker's Tunic
                    16666, -- Vest of Elements
                    16726, -- Lightforge Breastplate
                    16730, -- Breastplate of Valor
                },
            },
        },
    },
    ["barrow-deeps"] = {
        name = "The Barrow Deeps",
        kind = "raid",
        minLevel = 60, maxLevel = 60,
        size = 10,
        source = "Icy Veins",
        bosses = {
            {
                name = "Chillhowl",
                gear = {
                    277172, -- Corrupted Chillhowl Shard
                    278666, -- Crystalstring Hornbow
                    278555, -- Deepscar Knucklebreaker
                    18204, -- Eskhandar's Pelt
                    278615, -- Crown of the Hollow Queen
                    278607, -- Auroral Epaulets
                    278616, -- Winterhide Cinch
                    278611, -- Legguards of Bitter Cold
                    278656, -- Snowrunners
                    279493, -- Chillhowl's Dominion
                    278657, -- Deepwell Armguards
                },
            },
            {
                name = "Elder Tangleclaw",
                gear = {
                    277175, -- Corrupted Tangleclaw Shard
                    278669, -- Blackmaw Chopper
                    278668, -- The Tangleclaw
                    278963, -- Totem of Elders
                    278962, -- Omenfur Pelt
                    278958, -- Greatbear Legguards
                    278947, -- Hands of the Ancestors
                    278959, -- Skyhowl Spaulder
                    279497, -- Warbelt of the Wildlord
                    278960, -- Crown of the Blackmaw
                    278961, -- Earthshaker Sabatons
                },
            },
            {
                name = "Khalith the Dreadspinner",
                gear = {
                    277174, -- Corrupted Dreadspinner Shard
                    278664, -- Gallowsbough
                    278939, -- The Hanging Thread
                    278934, -- Dreadspun Legwraps
                    278659, -- Webwoven Sash
                    278936, -- Mask of the Dreadmother
                    278935, -- Scarletfang Vest
                    278660, -- Twin Fang Mantle
                    278942, -- Gravesilk Mantle
                    279496, -- Broodweaver's Sabatons
                    278938, -- Venomclasp Gauntlets
                },
            },
            {
                name = "Well of Sorrow",
                gear = {
                    277178, -- Corrupted Sorrowful Shard
                    278661, -- Hexcalibur
                    278667, -- Sorrow's Reflection
                    278927, -- Purified Loop
                    278933, -- Riptide Pendant
                    279495, -- Leggings of Overwhelming Power
                    278928, -- Manaflow Bracers
                    278929, -- Moonmist Mask
                    278930, -- Stillwater Striders
                    278931, -- Breastplate of the Drowned Moon
                    278932, -- Undertow Legplates
                },
            },
            {
                name = "Amethrax",
                gear = {
                    277179, -- Corrupted Amethrax Shard
                    278658, -- Crystalline Rampart
                    278614, -- Strataspike
                    278921, -- Ring of Violet Diamonds
                    278662, -- Garb of Endless Gleam
                    278663, -- Cabochon-Stitched Leggings
                    278914, -- Crystalheart Skullcap
                    278918, -- Gemcutter's Grips
                    278919, -- Pulsewalker Boots
                    279494, -- Vambraces of Echoing Stone
                    278920, -- Talusguard Legplates
                },
            },
            {
                name = "Del'lynar Songwood",
                gear = {
                    278671, -- Parallax
                    278665, -- Riftbite
                    278975, -- Inverted Stopwatch
                    279499, -- Paradox Band
                    278945, -- The Uncertain Circle
                    278940, -- Circlet of Preserved Moments
                    278971, -- Gloves of Distant Self
                    278941, -- Songwood Grasps
                    278943, -- Bracers of Elsewhere
                    278937, -- Flickerstep Treads
                },
            },
            {
                name = "Ravus and Darlissa",
                gear = {
                    279036, -- Corrupted Gloves of the Harbinger
                    279035, -- Corrupted Gloves of the Sentinel
                    279034, -- Corrupted Gloves of the Warden
                    278670, -- Edge of Obsession
                    278969, -- Idol of Primal Attraction
                    279498, -- Locket of Forbidden Love
                    278964, -- Darlissa's Embrace
                    278556, -- Sayaadstep Sandals
                    278966, -- Footpads of Secret Trysts
                    278965, -- Lover's Guile
                    278967, -- Kilt of Eternal Devotion
                    278968, -- Mantle of Desire
                    278916, -- Waistguard of Hidden Splendor
                },
            },
            {
                name = "Sonya Darkhallow",
                gear = {
                    279039, -- Corrupted Leggings of the Harbinger
                    279038, -- Corrupted Leggings of the Sentinel
                    279037, -- Corrupted Leggings of the Warden
                    278957, -- Buriza-Do Kyanon
                    269027, -- Sonya's Darkened Glaive
                    278980, -- Hunter's Trophy
                    278981, -- Signet of Darkhallow
                    278976, -- Footpads of Final Judgment
                    278977, -- Nightwarden Bindings
                    279503, -- Talons of the Iron Raven
                    278978, -- Bracers of Unending Watch
                    278944, -- Waistguard of the Inexorable
                    278979, -- Warden's Resolve
                },
            },
            {
                name = "Umbrinoth",
                gear = {
                    278685, -- Armplates of Dominion
                    278986, -- Defiance Waistcord
                    278970, -- Legwraps of Gathering Flame
                    278951, -- Darklash Girdle
                    278988, -- Legionmaster's Handgrips
                    278973, -- Warhide Vest
                    278926, -- Fallen World Girdle
                },
            },
        },
    },
    ["hyjal-summit"] = {
        name = "Hyjal Summit",
        kind = "raid",
        minLevel = 60, maxLevel = 60,
        size = 20,
        source = "Icy Veins",
        bosses = {
            {
                name = "Bandalar",
                gear = {
                    278209, -- Bandalar's Grasp
                    278202, -- Dreampiercer
                    18202, -- Eskhandar's Left Claw
                    278215, -- Drape of the Black Thorn
                    278208, -- Seed of Eternity
                    278519, -- Votive Ring
                    278210, -- Moonwake Bands
                    278203, -- Moonwoven Leggings
                    278211, -- Grovewalker Treads
                    278212, -- Mantle of the Greatstag
                    278509, -- Vest of the Lightless Sky
                    278204, -- Wildkeeper's Cord
                    278206, -- Dreamcaller's Visage
                    278205, -- Longwatch Handguards
                    278496, -- Starbreaker Gauntlets
                    278213, -- Stormroot Bindings
                    278513, -- Belt of Fallen Kingdoms
                    278207, -- Ironoak Breastplate
                    278214, -- Rootbreaker Boots
                },
            },
            {
                name = "Ancient of Decay",
                gear = {
                    278216, -- Bulwark of Lost Seasons
                    278217, -- Wyr'raendor, the Rotcleaver
                    278270, -- Decayer's Drape
                    278271, -- Seed of Unreason
                    278247, -- Hood of Twisted Renewal
                    278236, -- Robe of Withered Boughs
                    279484, -- Shawl of the Seventh Vision
                    278497, -- Cord of Ancient Burden
                    279485, -- Gloves of Unbound Thought
                    278248, -- Leggings of Forgotten Duty
                    278237, -- Mask of Festering Madness
                    278250, -- Sporebloom Bracers
                    278251, -- Blightbark Hauberk
                    278511, -- Kaldorei Resistance Leggings
                    278238, -- Thornrot Treads
                    279486, -- Dynastic Breastplate
                    278253, -- Fallen Grove Sabatons
                    278239, -- Grips of Fading Life
                    278240, -- Rootbound Girdle
                    272403, -- Valiant's Waistguard
                },
            },
            {
                name = "Time-Lost Battalion",
                gear = {
                    278218, -- Rumination
                    278260, -- Wraithfang Knives
                    278498, -- Astraea's Promise
                    278539, -- Astral Veil
                    278269, -- Basaltus' Seal
                    278259, -- Phantom Commander Cloak
                    278254, -- Footwraps of the Fallen Watch
                    278520, -- Moonscribe Trousers
                    278263, -- Spritewing Mantle
                    278255, -- Echoesworn Brigandine
                    278264, -- Vaelorian's Clutches
                    278256, -- Belt of Endless Marches
                    278266, -- Legionstriders
                    278257, -- Spiritbound Wristguards
                    279489, -- Starcaller Cord
                    278268, -- Girdle of Living Granite
                    278258, -- Greathelm of the Colossus
                    278267, -- Legguards of the Last Stand
                    278526, -- Pauldrons of Zin-Azshari
                },
            },
            {
                name = "Sylvestris Dusksong",
                gear = {
                    266436, -- Undying Leaf
                    18203, -- Eskhandar's Right Claw
                    278219, -- Featherstorm Longbow
                    278278, -- Libram of the Wild Sky
                    278220, -- Stormwraith's Talon
                    278547, -- Nighthunt Signet
                    278546, -- Shockseed Amulet
                    278298, -- Skywarden Pendant
                    278272, -- Belt of Restorative Gales
                    278280, -- Tempestwing Circlet
                    278294, -- Dusksong Dungarees
                    278273, -- Roostkeeper's Visage
                    278274, -- Summitrider Footpads
                    278275, -- Cuirass of the Broken Oath
                    278295, -- Girdle of Soothing Winds
                    278499, -- Kindred Bands
                    278296, -- Aerieguard Breastplate
                    278537, -- Great-Horn Gauntlets
                    278277, -- Huntmaster's Gauntlets
                    278297, -- Thundercrest Pauldrons
                },
            },
            {
                name = "Old Gloomlurker",
                gear = {
                    278227, -- Dreadmire Hatchet
                    278226, -- Wand of Forgotten Wails
                    278426, -- Gloomrunner's Ring
                    278419, -- Old Gloomlurker Eye
                    278514, -- Shroud of Bygone Thrones
                    278508, -- Last Seer's Handwraps
                    278413, -- Mirewoven Mitts
                    278420, -- Robe of Unseen Whispers
                    278503, -- Boots of Hidden Tracks
                    278414, -- Miststalker Leggings
                    278421, -- Spaulders of Lost Paths
                    278416, -- Belt of Faded Steps
                    278422, -- Gloomhide Chestguard
                    278417, -- Helm of the Murkwatch
                    278510, -- Thunderwake Handguards
                    278424, -- Girdle of the Drowned
                    278425, -- Patient Terror Pauldrons
                    278418, -- Suffocating Gauntlets
                },
            },
            {
                name = "Gharalis the Abyssal",
                gear = {
                    280206, -- Abysswalker Greathammer
                    278228, -- Halberd of Regret
                    278440, -- Totem of The Undergrove
                    278504, -- Gharalis' Nightmare
                    278433, -- Loop of Lingering Echoes
                    278428, -- Cincture of Possession
                    278434, -- Specterskin Bracers
                    279491, -- Stagspeaker Sash
                    278435, -- Bands of the Abyss
                    278430, -- Rothide Handguards
                    278442, -- Sunken Spaulders
                    279492, -- Boots of Gentle Rain
                    278436, -- Leggings of Borrowed Flesh
                    278431, -- Pauldrons of the Hollow God
                    278438, -- Soulwake Gauntlets
                    278545, -- Dawnbloom Bracers
                    278432, -- Helm of the Empty Vessel
                    278439, -- Monolith Sabatons
                },
            },
            {
                name = "Kathris the Haunted",
                gear = {
                    279030, -- Corrupted Pauldrons of the Harbinger
                    279029, -- Corrupted Pauldrons of the Sentinel
                    279028, -- Corrupted Pauldrons of the Warden
                    278229, -- Soulrip Staff
                    278453, -- Whisperchain Amulet
                    278505, -- Shackles of Lost Sisters
                    278463, -- Shriekstep Slippers
                    278449, -- Tunic of the Restless
                    278450, -- Phantomspeaker Mask
                    278474, -- Legplates of Mourning
                    278445, -- Vambraces of Bound Spirit
                },
            },
            {
                name = "Anara Chillwind",
                gear = {
                    266436, -- Undying Leaf
                    278221, -- Eventide Blade
                    278540, -- Starlight Throwing Knives
                    278305, -- Wand of Pale Light
                    278538, -- Oath of Elune
                    278304, -- Prism of Duality
                    278311, -- Ring of Last Light
                    278306, -- Moonstep Slippers
                    278299, -- Robe of Veiled Stars
                    279487, -- Shoulders of the First Priestess
                    278300, -- Astral Bindings
                    278308, -- Moonsplitter Cord
                    278307, -- Starshaper Vestments
                    278302, -- Crown of the Crescent Hunt
                    278524, -- Moon Guard Warhelm
                    278301, -- Phasewalkers
                    278309, -- Starfall Leggings
                    278500, -- Convergence Plate
                    278310, -- Gauntlets of Lunar Resolve
                    278303, -- Shattering Star Girdle
                },
            },
            {
                name = "Elder Minderel",
                gear = {
                    266436, -- Undying Leaf
                    278222, -- Beastbreaker
                    278223, -- Fang of the Forlorn
                    278323, -- Great Bear's Mark
                    278317, -- Shroud of Vitality
                    278501, -- Blackthorne Boots
                    278312, -- Frozen Shoulderpads
                    278318, -- Headdress of Enduring Faith
                    278541, -- Vest of Unshackled Beasts
                    278313, -- Cowl of Winter's Grace
                    278542, -- Dreamsap Wristguards
                    278480, -- Foreststalker Treads
                    278319, -- Leggings of the White Summit
                    278314, -- Chain of the Dark Elder
                    278321, -- Snowdrift Bindings
                    278320, -- Waistband of Ala'ro
                    278544, -- Wildfang Chainmail
                    278322, -- Bearclaw Bracers
                    278316, -- Froststride Sabatons
                    278315, -- Helm of the Unbreakable
                },
            },
            {
                name = "Tracker Stillwind",
                gear = {
                    279042, -- Corrupted Boots of the Harbinger
                    279041, -- Corrupted Boots of the Sentinel
                    279040, -- Corrupted Boots of the Warden
                    16665, -- Tome of Tranquilizing Shot
                    278224, -- Yjn'raathma, Sword of the Still Wind
                    278412, -- Cloak of the Unerring
                    278389, -- Wildweave Pants
                    278390, -- Godhunter Grips
                    278502, -- Stillwind's Bindings
                    278410, -- Spaulders of the King's Hunt
                    278451, -- Crown of Vigilance
                    278393, -- Primeval Beast Girdle
                },
            },
            {
                name = "Council of Thorns",
                gear = {
                    278454, -- Astralthorn Dagger
                    278460, -- Idol of the Wild Court
                    278447, -- Sacred Glade Talwar
                    278446, -- Cloak of the Verdant Conclave
                    278506, -- Ring of Root and Star
                    278455, -- Footwraps of Serenity
                    278407, -- Gloves of Flourishing Grace
                    278409, -- Ashleaf Treads
                    278522, -- Footpads of the Sisterhood
                    279488, -- Nightsaber Leggings
                    278456, -- Rootbinder's Boots
                    278457, -- Starsong Circlet
                    278458, -- Bracers of Natural Order
                    278392, -- Grovemender's Cinch
                    278443, -- Leggings of Ancient Council
                    278459, -- Direclaw Greaves
                    278411, -- Legplates of Predatory Instinct
                    279490, -- Vanguard Greathelm
                },
            },
            {
                name = "Nythus the Dreambound",
                gear = {
                    266151, -- Twisted Bough of the World Tree
                    278405, -- Despair's End
                    278461, -- Secare'alas, Edge of Shattering Skies
                    278395, -- Band of the Bound Wyrm
                    278476, -- Bark of the Scale
                    278475, -- Gorget of Remorse
                    278441, -- Dreamless Sky Epaulets
                    278448, -- Lucid Slumber Leggings
                    278408, -- Chaps of Faded Reverie
                    278429, -- Dreambound Husk
                    278464, -- Gloves of Bitter Service
                    278444, -- Boots of Emerald Lightning
                    278473, -- Sky-Shorn Bracers
                    278394, -- Drake Root Pauldrons
                    278507, -- Dream Prison Shackles
                    278452, -- Warplate of Burden
                },
            },
            {
                name = "The Wild King",
                gear = {
                    279026, -- Corrupted Chestguard of the Harbinger
                    279025, -- Corrupted Chestguard of the Sentinel
                    279024, -- Corrupted Chestguard of the Warden
                    280603, -- Gray Druid Moose Mount
                    280207, -- Amalgamation Splitter
                    278477, -- Sorlandris, Branch of a Thousand Shapes
                    278478, -- Temerabor, Greatsword of Reckoning
                    278427, -- Worldspine Maul
                    280212, -- Band of Fallen Ambition
                    280205, -- Cloak of Wild Majesty
                    280213, -- Darkened Apotheosis Signet
                    278495, -- King's Covenant
                    291869, -- Wild God's Blessing
                    278487, -- Wild God's Favor
                    280208, -- Bracers of the Unmade King
                    280209, -- Gloves of Stolen Divinity
                    279482, -- Mantle of Malignant Ascension
                    278488, -- Thaloruun, Crown of the Wild King
                    278481, -- Final Bloom Spaulders
                    280210, -- Ritualforged Breastplate
                    280211, -- Bracers of Borrowed Power
                    278486, -- Mortal King Legguards
                },
            },
        },
    },
    ["onyxias-lair"] = {
        name = "Onyxia's Lair",
        kind = "raid",
        minLevel = 60, maxLevel = 60,
        size = 40,
        source = "Icy Veins",
        bosses = {
            {
                name = "Onyxia",
                gear = {
                    279047, -- Black Court Bindings
                    279033, -- Corrupted Helm of the Harbinger
                    279032, -- Corrupted Helm of the Sentinel
                    279031, -- Corrupted Helm of the Warden
                    18422, -- Head of Onyxia
                    17966, -- Onyxia Hide Backpack
                    17067, -- Ancient Cornerstone Grimoire
                    17068, -- Deathbringer
                    228162, -- Deceit
                    228165, -- Dragonslayer's Javelin
                    228166, -- Key to the Kingdom
                    278551, -- Matron's Call
                    17075, -- Vis'kag the Bloodletter
                    18205, -- Eskhandar's Collar
                    278550, -- Regent's Veil
                    18813, -- Ring of Binding
                    17078, -- Sapphiron Drape
                    17064, -- Shard of the Scale
                    278548, -- Sash of the Broodmother
                    278552, -- Grips of Influence
                    278553, -- Prestor's Stride
                    278549, -- Bracers of Royal Authority
                },
            },
        },
    },
}
