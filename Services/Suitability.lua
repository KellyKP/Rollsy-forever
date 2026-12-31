-- What each class can wear and what each specialization looks for.
--
-- Weights are relative values built from the WoW: Forever stat priorities published on
-- Wowhead (December 2026). They rank items; they are not simulation results. Physical specs
-- are measured in points of Strength or Agility, casters in points of spell power, and
-- HIT, CRIT, HASTE and EXP per 1%. Anything Rollsy cannot price is sent to Review instead.
local _, R = ...
local S = R:RegisterService("Suitability", { requires = { "ItemInformation" } })

local function mix(base, extra)
    local t = {}
    for k, v in pairs(base) do t[k] = v end
    for k, v in pairs(extra or {}) do t[k] = v end
    return t
end

local MELEE = { STR = 1, AGI = 0.8, AP = 0.45, HIT = 28, EXP = 20, CRIT = 16, HASTE = 15, DPS = 6, STA = 0.15, ARMOR = 0.005 }
local AGILE = mix(MELEE, { STR = 0.6, AGI = 1 })
local RANGED = { AGI = 1, INT = 0.45, AP = 0.4, RAP = 0.4, STR = 0.3, HIT = 26, CRIT = 18, HASTE = 14, RDPS = 6, SPI = 0.1, STA = 0.1 }
local CASTER = { SP = 1, HIT = 11.7, CRIT = 10.5, HASTE = 9.5, SPEN = 1, INT = 0.3, SPI = 0.12, MP5 = 0.6, STA = 0.05, RDPS = 0.3 }
local HEALER = { HEAL = 1, SP = 1, INT = 0.6, SPI = 0.5, MP5 = 2, CRIT = 8, HASTE = 6, STA = 0.05 }
local TANK = { STA = 1, ARMOR = 0.04, AGI = 0.6, STR = 0.6, DEF = 1.2, HIT = 14, EXP = 16, CRIT = 6, DODGE = 1, PARRY = 1, BLOCK = 0.8, BLOCKV = 0.4, AP = 0.2, DPS = 3 }

-- `core` lists the stats that make an item belong to the spec at all.
local P = {
    WARRIOR = { { MELEE, "STR AGI AP HIT CRIT EXP" }, { MELEE, "STR AGI AP HIT CRIT EXP" }, { TANK, "STA DEF DODGE PARRY BLOCK BLOCKV" } },
    PALADIN = { { HEALER, "HEAL SP INT MP5" }, { mix(TANK, { SP = 0.7, INT = 0.1 }), "STA DEF DODGE PARRY BLOCK BLOCKV" },
        { mix(MELEE, { SP = 0.8, INT = 0.6 }), "STR AP HIT CRIT EXP" } },
    HUNTER = { { RANGED, "AGI AP RAP HIT CRIT" }, { RANGED, "AGI AP RAP HIT CRIT" }, { mix(RANGED, { DPS = 2 }), "AGI AP RAP HIT CRIT" } },
    ROGUE = { { AGILE, "AGI AP HIT CRIT EXP" }, { AGILE, "AGI AP HIT CRIT EXP" }, { AGILE, "AGI AP HIT CRIT EXP" } },
    PRIEST = { { HEALER, "HEAL SP INT SPI MP5" }, { mix(HEALER, { SPI = 0.6 }), "HEAL SP INT SPI MP5" }, { CASTER, "SP INT CRIT HIT" } },
    SHAMAN = { { CASTER, "SP INT CRIT HIT" }, { mix(MELEE, { INT = 0.9, SP = 0.5 }), "STR AGI AP HIT CRIT EXP" }, { HEALER, "HEAL SP INT MP5" } },
    MAGE = { { CASTER, "SP INT CRIT HIT" }, { CASTER, "SP INT CRIT HIT" }, { mix(CASTER, { SPI = 0.15 }), "SP INT CRIT HIT" } },
    WARLOCK = { { CASTER, "SP INT CRIT HIT" }, { CASTER, "SP INT CRIT HIT" }, { CASTER, "SP INT CRIT HIT" } },
    DRUID = { { CASTER, "SP INT CRIT HIT" }, { mix(AGILE, { STR = 1, FAP = 0.45, STA = 0.4, ARMOR = 0.02, DPS = 3 }), "STR AGI AP FAP HIT CRIT EXP" },
        { mix(HEALER, { SPI = 1 }), "HEAL SP INT SPI MP5" } },
}
R.Profiles = { names = {
    WARRIOR = { "Arms", "Fury", "Protection" }, PALADIN = { "Holy", "Protection", "Retribution" },
    HUNTER = { "Beast Mastery", "Marksmanship", "Survival" }, ROGUE = { "Assassination", "Combat", "Subtlety" },
    PRIEST = { "Discipline", "Holy", "Shadow" }, SHAMAN = { "Elemental", "Enhancement", "Restoration" },
    MAGE = { "Arcane", "Fire", "Frost" }, WARLOCK = { "Affliction", "Demonology", "Destruction" },
    DRUID = { "Balance", "Feral", "Restoration" },
} }

-- Weapon subclass ids each class can train.
local WEAPONS = {
    WARRIOR = "0 1 2 3 4 5 6 7 8 10 13 15 16 18", PALADIN = "0 1 4 5 6 7 8", HUNTER = "0 1 2 3 6 7 8 10 13 15 16 18",
    ROGUE = "2 3 4 7 13 15 16 18", PRIEST = "4 10 15 19", SHAMAN = "0 1 4 5 10 13 15", MAGE = "7 10 15 19",
    WARLOCK = "7 10 15 19", DRUID = "4 5 10 13 15",
}
-- Highest armor class (1 cloth, 2 leather, 3 mail, 4 plate) before and from level 40.
local ARMOR = {
    WARRIOR = { 3, 4 }, PALADIN = { 3, 4 }, HUNTER = { 2, 3 }, SHAMAN = { 2, 3 }, ROGUE = { 2, 2 }, DRUID = { 2, 2 },
    PRIEST = { 1, 1 }, MAGE = { 1, 1 }, WARLOCK = { 1, 1 },
}
local SHIELD = { WARRIOR = true, PALADIN = true, SHAMAN = true }
local RELIC = { [7] = "PALADIN", [8] = "DRUID", [9] = "SHAMAN" }

local function set(text)
    local t = {}
    for word in text:gmatch("%S+") do t[tonumber(word) or word] = true end
    return t
end
for class, list in pairs(WEAPONS) do WEAPONS[class] = set(list) end
for _, specs in pairs(P) do for _, spec in ipairs(specs) do spec[2] = set(spec[2]) end end

function S:Profile(class, spec)
    return P[class] and P[class][spec]
end

function S:CanTrain(class, subclassID) return WEAPONS[class] ~= nil and WEAPONS[class][subclassID] == true end

function S:SpecCount(class) return P[class] and #P[class] or 0 end

-- Can this class ever use the item? Used for party members; for the player's own rolls the
-- client's answer (canNeed) comes first.
function S:ClassCanUse(class, level, info)
    if not info.equippable or not ARMOR[class] then return false end
    if info.classID == 2 then return WEAPONS[class][info.subclassID] == true end
    if info.classID == 4 then
        local sub = info.subclassID
        if sub == 6 then return SHIELD[class] == true end
        if RELIC[sub] then return RELIC[sub] == class end
        if sub >= 1 and sub <= 4 and info.equipLoc ~= "INVTYPE_CLOAK" then
            return sub <= ARMOR[class][(level or 60) >= 40 and 2 or 1]
        end
        return true
    end
    return false
end

local RANGED_SLOT = { INVTYPE_RANGED = true, INVTYPE_RANGEDRIGHT = true, INVTYPE_THROWN = true }

-- Worth of an item's stats for a spec, plus the value each stat contributes.
function S:Score(class, spec, info)
    local profile = self:Profile(class, spec)
    if not profile then return nil end
    local total, parts = 0, {}
    for stat, value in pairs(info.stats) do
        if stat == "DPS" and RANGED_SLOT[info.equipLoc] then stat = "RDPS" end
        local worth = (profile[1][stat] or 0) * value
        if worth > 0 then parts[stat] = worth total = total + worth end
    end
    return total, parts
end

-- Does the item belong to this spec? Needs one of its core stats, or, for a weapon with no
-- such stats, damage the spec cares about.
function S:Suits(class, spec, info)
    local profile = self:Profile(class, spec)
    if not profile then return false end
    for stat in pairs(profile[2]) do
        if (info.stats[stat] or 0) > 0 then return true end
    end
    if info.classID == 2 then
        for stat in pairs(info.stats) do
            if stat ~= "DPS" and stat ~= "STA" and stat ~= "ARMOR" then return false end
        end
        local key = RANGED_SLOT[info.equipLoc] and "RDPS" or "DPS"
        return (profile[1][key] or 0) >= 2
    end
    return false
end

function S:Start() end
