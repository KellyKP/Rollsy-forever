-- Item facts from the client: loaded on demand, cached, never requested twice at once.
local _, R = ...
local S = R:RegisterService("ItemInformation", {})

local cache, waiting = {}, {}

-- Client stat keys to Rollsy's short names.
local STAT = {
    ITEM_MOD_STRENGTH_SHORT = "STR", ITEM_MOD_AGILITY_SHORT = "AGI", ITEM_MOD_STAMINA_SHORT = "STA",
    ITEM_MOD_INTELLECT_SHORT = "INT", ITEM_MOD_SPIRIT_SHORT = "SPI",
    ITEM_MOD_ATTACK_POWER_SHORT = "AP", ITEM_MOD_MELEE_ATTACK_POWER_SHORT = "AP",
    ITEM_MOD_RANGED_ATTACK_POWER_SHORT = "RAP", ITEM_MOD_FERAL_ATTACK_POWER_SHORT = "FAP",
    ITEM_MOD_SPELL_POWER_SHORT = "SP", ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = "SP",
    ITEM_MOD_SPELL_HEALING_DONE_SHORT = "HEAL",
    ITEM_MOD_HIT_RATING_SHORT = "HIT", ITEM_MOD_HIT_MELEE_RATING_SHORT = "HIT",
    ITEM_MOD_HIT_RANGED_RATING_SHORT = "HIT", ITEM_MOD_HIT_SPELL_RATING_SHORT = "HIT",
    ITEM_MOD_CRIT_RATING_SHORT = "CRIT", ITEM_MOD_CRIT_MELEE_RATING_SHORT = "CRIT",
    ITEM_MOD_CRIT_RANGED_RATING_SHORT = "CRIT", ITEM_MOD_CRIT_SPELL_RATING_SHORT = "CRIT",
    ITEM_MOD_HASTE_RATING_SHORT = "HASTE", ITEM_MOD_EXPERTISE_RATING_SHORT = "EXP",
    ITEM_MOD_DEFENSE_SKILL_RATING_SHORT = "DEF", ITEM_MOD_DODGE_RATING_SHORT = "DODGE",
    ITEM_MOD_PARRY_RATING_SHORT = "PARRY", ITEM_MOD_BLOCK_RATING_SHORT = "BLOCK",
    ITEM_MOD_BLOCK_VALUE_SHORT = "BLOCKV", ITEM_MOD_MANA_REGENERATION_SHORT = "MP5",
    ITEM_MOD_POWER_REGEN0_SHORT = "MP5", ITEM_MOD_SPELL_PENETRATION_SHORT = "SPEN",
    ITEM_MOD_DAMAGE_PER_SECOND_SHORT = "DPS", RESISTANCE0_NAME = "ARMOR", ITEM_MOD_EXTRA_ARMOR_SHORT = "ARMOR",
}
local PERCENT = { HIT = true, CRIT = true, HASTE = true, EXP = true }

-- "Equip:", "Use:" and "Chance on hit:" lines whose number is not one of the known stats
-- are effects Rollsy cannot value.
local USE, PROC, EQUIP = ITEM_SPELL_TRIGGER_ONUSE or "Use:", ITEM_SPELL_TRIGGER_ONPROC or "Chance on hit:", ITEM_SPELL_TRIGGER_ONEQUIP or "Equip:"

local function specialEffect(link, stats)
    if not (C_TooltipInfo and C_TooltipInfo.GetHyperlink) then return true end
    local tip = C_TooltipInfo.GetHyperlink(link)
    if not tip or not tip.lines then return true end
    for _, line in ipairs(tip.lines) do
        local text = R.Str(line.leftText)
        if text then
            for _, mark in ipairs({ USE, PROC, EQUIP }) do
                if text:sub(1, #mark) == mark then
                    if mark ~= EQUIP then return true end
                    local known = false
                    for number in text:sub(#mark + 1):gmatch("%d+") do
                        for _, value in pairs(stats) do
                            if value == tonumber(number) then known = true end
                        end
                    end
                    if not known then return true end
                end
            end
        end
    end
    return false
end

local function build(key, link)
    local name, fullLink, quality, level, minLevel, _, _, stack, equipLoc, icon, sellPrice, classID, subclassID, bind, _, setID =
        C_Item.GetItemInfo(link)
    if not name then return nil end
    link = type(link) == "string" and link:find("item:") and link or fullLink
    local info = {
        id = R.ItemID(link) or R.ItemID(fullLink), name = name, link = link, quality = quality, level = level,
        minLevel = minLevel or 0, equipLoc = equipLoc or "", icon = icon, classID = classID,
        subclassID = subclassID, bind = bind, stack = stack or 1, sellPrice = sellPrice, setID = setID, stats = {}, odd = {},
    }
    info.equippable = info.equipLoc ~= "" and info.equipLoc ~= "INVTYPE_NON_EQUIP_IGNORE"
        and info.equipLoc ~= "INVTYPE_NON_EQUIP" and info.equipLoc ~= "INVTYPE_BAG"
    if info.equippable then
        for stat, value in pairs(C_Item.GetItemStats(link) or {}) do
            local short = STAT[stat]
            if short then
                info.stats[short] = (info.stats[short] or 0) + value
                -- These should be percentages. A large number would be a rating we cannot price.
                if PERCENT[short] and value > 5 then info.odd[#info.odd + 1] = stat end
            elseif not stat:find("^RESISTANCE%d_NAME$") and not stat:find("SOCKET") then
                info.odd[#info.odd + 1] = stat
            end
        end
        info.effect = specialEffect(link, info.stats)
    end
    cache[key] = info
    return info
end

-- Returns cached info or nil. With a callback, the callback runs once when data is ready
-- (immediately if it already is), or with nil if the client cannot load the item.
function S:Get(item, callback)
    if not item then return nil end
    local info = cache[item] or build(item, item)
    if info then
        if callback then callback(info) end
        return info
    end
    local id = R.ItemID(item)
    if not id then
        if callback then callback(nil) end
        return nil
    end
    if not waiting[id] then
        waiting[id] = {}
        C_Item.RequestLoadItemDataByID(id)
    end
    if callback then table.insert(waiting[id], { item = item, fn = callback }) end
end

function S:Peek(item) return cache[item] end

function S:Start()
    R:On(self, "ITEM_DATA_LOAD_RESULT", function(_, id, success)
        local list = waiting[id]
        if not list then return end
        waiting[id] = nil
        for _, w in ipairs(list) do w.fn(success and build(w.item, w.item) or nil) end
        R:Send("ITEM_LOADED", id)
    end)
end
