-- Which weapons the player likes, and how they fight. Saved per character and per
-- specialization. With nothing set, Rollsy behaves as if this file did not exist.
local _, R = ...
local S = R:RegisterService("WeaponPreferences", { requires = { "Character", "Suitability", "ItemInformation" } })

-- One- and two-handed versions share a type; the fighting style covers the difference.
local TYPES = {
    { "bow", "Bows", ranged = true, 2 }, { "gun", "Guns", ranged = true, 3 }, { "crossbow", "Crossbows", ranged = true, 18 },
    { "thrown", "Thrown", ranged = true, 16 }, { "wand", "Wands", ranged = true, 19 },
    { "sword", "Swords", 7, 8 }, { "axe", "Axes", 0, 1 }, { "mace", "Maces", 4, 5 }, { "dagger", "Daggers", 15 },
    { "fist", "Fist weapons", 13 }, { "polearm", "Polearms", 6 }, { "staff", "Staves", 10 },
}
local bySubclass, byKey = {}, {}
for _, t in ipairs(TYPES) do
    byKey[t[1]] = t
    for i = 3, #t do bySubclass[t[i]] = t end
end

local ANY, TWO, DUAL = { "ANY", "Any" }, { "TWOHAND", "Two-hander" }, { "DUAL", "Dual wield" }
local SHIELD, OFFHAND = { "ONEHAND", "With shield" }, { "ONEHAND", "With off-hand" }
local STYLES = {
    WARRIOR = { ANY, TWO, DUAL, SHIELD }, PALADIN = { ANY, TWO, SHIELD }, SHAMAN = { ANY, TWO, DUAL, SHIELD },
    HUNTER = { ANY, TWO, DUAL }, DRUID = { ANY, TWO, OFFHAND }, PRIEST = { ANY, TWO, OFFHAND },
    MAGE = { ANY, TWO, OFFHAND }, WARLOCK = { ANY, TWO, OFFHAND },
}
local STYLE_REASON = { TWOHAND = "You fight with a two-hander.", DUAL = "You dual wield.", ONEHAND = "You fight one-handed." }
-- What each style has no use for.
local NOT_WITH = {
    TWOHAND = { INVTYPE_WEAPON = true, INVTYPE_WEAPONMAINHAND = true, INVTYPE_WEAPONOFFHAND = true, INVTYPE_SHIELD = true, INVTYPE_HOLDABLE = true },
    DUAL = { INVTYPE_2HWEAPON = true, INVTYPE_SHIELD = true, INVTYPE_HOLDABLE = true },
    ONEHAND = { INVTYPE_2HWEAPON = true, INVTYPE_WEAPONOFFHAND = true },
}

local HANDS = { { "MAIN", "Main hand" }, { "OFF", "Off hand" }, { "RANGED", "Ranged" } }
local ONE_HANDED = { [0] = true, [4] = true, [7] = true, [13] = true, [15] = true }
-- Types that only exist as one- or two-handers, so a fighting style can rule them out.
local ONLY_TWO, ONLY_ONE = { polearm = true, staff = true }, { dagger = true, fist = true }
local DUAL_WIELDERS = { WARRIOR = true, HUNTER = true, ROGUE = true, SHAMAN = true }

local function currentSpec() return R:Service("Character").spec end

-- A spec without its own choices follows the current one, so "never bows" is not undone by
-- a spec the player has not set up.
local function saved(spec)
    local all = R.char.weapons
    local own = all[spec]
    if type(own) ~= "table" then own = all[currentSpec() or 0] end
    return type(own) == "table" and own or nil
end

local function writable(spec)
    local all = R.char.weapons
    if type(all[spec]) ~= "table" then all[spec] = {} end
    if type(all[spec].types) ~= "table" then all[spec].types = {} end
    if type(all[spec].off) ~= "table" then all[spec].off = {} end
    return all[spec]
end

-- Can this character ever hold a second weapon? Asks the game first, in case a talent allows it.
local function canDual()
    return DUAL_WIELDERS[R:Service("Character").class] or (CanDualWield and CanDualWield() == true) or false
end

function S:Styles(class) return STYLES[class] end

function S:Style(spec)
    local s = saved(spec or currentSpec())
    return s and STYLE_REASON[s.style] and s.style or "ANY"
end

-- The lists worth showing for the current class and style: { { hand, label }, ... }
function S:Hands()
    local out, style = {}, self:Style()
    for _, h in ipairs(HANDS) do
        local fits = h[1] ~= "OFF" or (canDual() and (style == "ANY" or style == "DUAL"))
        if fits and #self:Types(R:Service("Character").class, h[1]) > 0 then out[#out + 1] = h end
    end
    return out
end

-- Weapon types this class can train for a hand: { { key, label }, ... }
function S:Types(class, hand, spec)
    local out, style = {}, self:Style(spec)
    for _, t in ipairs(TYPES) do
        local fits = (t.ranged or false) == (hand == "RANGED")
        if style == "TWOHAND" and ONLY_ONE[t[1]] then fits = false end
        if (style == "DUAL" or style == "ONEHAND") and ONLY_TWO[t[1]] then fits = false end
        for i = 3, #t do
            if fits and (hand ~= "OFF" or ONE_HANDED[t[i]]) and R:Service("Suitability"):CanTrain(class, t[i]) then
                out[#out + 1] = { t[1], t[2] }
                break
            end
        end
    end
    return out
end

function S:Rating(key, hand, spec)
    local s = saved(spec or currentSpec())
    local list = s and s[hand == "OFF" and "off" or "types"]
    local v = type(list) == "table" and list[key]
    return (v == "PREFER" or v == "NEVER") and v or "FINE"
end

function S:SetRating(key, hand, value)
    local spec = currentSpec()
    if not spec or not byKey[key] then return end
    writable(spec)[hand == "OFF" and "off" or "types"][key] = value ~= "FINE" and value or nil
    R:Send("WEAPONS_CHANGED")
end

function S:SetStyle(value)
    local spec = currentSpec()
    if not spec then return end
    writable(spec).style = value ~= "ANY" and value or nil
    R:Send("WEAPONS_CHANGED")
end

-- Does the player fight with a second weapon in this spec?
function S:UsesOffHand(spec)
    if not canDual() or (CanDualWield and CanDualWield() == false) then return false end
    local char, style = R:Service("Character"), self:Style(spec)
    if style ~= "ANY" then return style == "DUAL" end
    if char.class == "ROGUE" then return true end
    for key in pairs(byKey) do
        if self:Rating(key, "OFF", spec) == "PREFER" then return true end
    end
    local link = char:Equipped(17)
    if not link then return false end
    local worn = R:Service("ItemInformation"):Get(link)
    return not worn or worn.classID == 2 -- still loading: don't rule anything out yet
end

function S:HandFor(slot, info)
    local t = info.classID == 2 and bySubclass[info.subclassID]
    if not t then return nil end
    return t.ranged and "RANGED" or slot == 17 and "OFF" or "MAIN"
end

-- Reason the player has ruled this item out, or nil.
function S:Refusal(info, spec)
    local style, loc = self:Style(spec), info.equipLoc
    if NOT_WITH[style] and NOT_WITH[style][loc] then return STYLE_REASON[style] end
    local t = info.classID == 2 and bySubclass[info.subclassID]
    if not t then return nil end
    if loc == "INVTYPE_WEAPONOFFHAND" then
        if not canDual() then return "Your class can't dual wield." end
        return self:Rating(t[1], "OFF", spec) == "NEVER" and ("You don't use %s in your off hand."):format(t[2]:lower()) or nil
    end
    if self:Rating(t[1], "MAIN", spec) ~= "NEVER" then return nil end
    if not t.ranged and self:UsesOffHand(spec) then
        if loc == "INVTYPE_WEAPON" then
            if self:Rating(t[1], "OFF", spec) ~= "NEVER" then return nil end
        elseif loc == "INVTYPE_WEAPONMAINHAND" then
            return ("You don't use %s in your main hand."):format(t[2]:lower())
        end
    end
    return ("You don't use %s."):format(t[2]:lower())
end

function S:IsPreferred(info, hand, spec)
    local t = info.classID == 2 and bySubclass[info.subclassID]
    return t and self:Rating(t[1], hand, spec) == "PREFER" or false
end

function S:IsRefused(info, hand, spec)
    local t = info.classID == 2 and bySubclass[info.subclassID]
    return t and self:Rating(t[1], hand, spec) == "NEVER" or false
end

-- "guns" or "guns or bows": what the player prefers over this weapon in that hand, or nil.
function S:PreferredInstead(info, hand, spec)
    local t = info.classID == 2 and bySubclass[info.subclassID]
    if not t or self:Rating(t[1], hand, spec) == "PREFER" then return nil end
    local names = {}
    for _, other in ipairs(self:Types(R:Service("Character").class, hand, spec)) do
        if self:Rating(other[1], hand, spec) == "PREFER" then names[#names + 1] = other[2]:lower() end
    end
    return #names > 0 and table.concat(names, " or ") or nil
end

-- Version 0.2.0 had one list for both hands. Carry it over so nothing changes by itself.
function S:Start()
    for _, s in pairs(R.char.weapons) do
        if type(s) == "table" and type(s.types) == "table" and s.off == nil then
            s.off = {}
            for key, v in pairs(s.types) do
                local t = byKey[key]
                if t and not t.ranged and not ONLY_TWO[key] then s.off[key] = v end
            end
        end
    end
end
