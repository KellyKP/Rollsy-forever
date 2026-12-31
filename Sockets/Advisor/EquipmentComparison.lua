-- Compares a dropped item with what the player wears.
local _, R = ...
local A = R:RegisterSocket("Advisor", {
    enabledBy = "advisor",
    services = { "Character", "ItemInformation", "Suitability", "Rolls", "WeaponPreferences", "Professions" },
    optional = { "Wishlist", "Agreements", "AutoRoll" },
})
A.results = {}

local RANGED = { 18, 16 } -- shared, so a bow can be compared with a gun
local SLOTS = {
    INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 }, INVTYPE_CHEST = { 5 }, INVTYPE_ROBE = { 5 },
    INVTYPE_WAIST = { 6 }, INVTYPE_LEGS = { 7 }, INVTYPE_FEET = { 8 }, INVTYPE_WRIST = { 9 }, INVTYPE_HAND = { 10 },
    INVTYPE_FINGER = { 11, 12 }, INVTYPE_TRINKET = { 13, 14 }, INVTYPE_CLOAK = { 15 },
    INVTYPE_WEAPON = { 16, 17 }, INVTYPE_WEAPONMAINHAND = { 16 }, INVTYPE_WEAPONOFFHAND = { 17 },
    INVTYPE_HOLDABLE = { 17 }, INVTYPE_SHIELD = { 17 }, INVTYPE_2HWEAPON = { 16 },
    INVTYPE_RANGED = RANGED, INVTYPE_RANGEDRIGHT = RANGED, INVTYPE_THROWN = { 18 }, INVTYPE_RELIC = { 18 },
}
local TWO_HAND = { INVTYPE_2HWEAPON = true }

-- Returns a table describing the best swap, or a reason it cannot be judged:
--   { gain, old, new, slot, equipped, stat } or { wait = true } or { unsure = "text" }
function A:Compare(info, spec)
    local char, items, suit = R:Service("Character"), R:Service("ItemInformation"), R:Service("Suitability")
    local slots = SLOTS[info.equipLoc]
    if not slots then return { unsure = "Rollsy doesn't know this equipment slot." } end
    local new, newParts = suit:Score(char.class, spec, info)
    if not new then return { unsure = "Choose your specialization in Rollsy's settings." } end

    local function worn(slot)
        local link = char:Equipped(slot)
        if not link then return nil end
        local got = items:Get(link)
        if not got then return "wait" end
        return got
    end

    local prefs = R:Service("WeaponPreferences")
    local mainHand = worn(16)
    if mainHand == "wait" then return { wait = true } end
    local mainIsTwoHand = mainHand and TWO_HAND[mainHand.equipLoc]
    local best, same
    for _, slot in ipairs(slots) do
        local current = worn(slot)
        if current == "wait" then return { wait = true } end
        -- Forever has no separate ranged slot on every class; only compare like with like.
        local comparable = true
        if #slots == 2 and slots[1] == 18 and current and SLOTS[current.equipLoc] ~= slots then comparable = false end
        if slots[1] == 18 and slots[2] and slot == 16 and not current then comparable = false end
        if info.equipLoc == "INVTYPE_WEAPON" and slot == 17 then
            -- An off-hand swap only makes sense for someone already using a second weapon.
            comparable = prefs:UsesOffHand(spec) and (not current or current.classID == 2 or prefs:Style(spec) == "DUAL")
        end
        local hand = prefs:HandFor(slot, info)
        if info.equipLoc == "INVTYPE_WEAPON" and prefs:IsRefused(info, hand, spec) then comparable = false end
        if comparable and current and current.id == info.id then
            if info.equipLoc ~= "INVTYPE_WEAPON" then return { same = true } end
            same, comparable = true, false -- a second copy may still suit the other hand
        end
        if comparable then
            local old, oldParts = 0, {}
            local gear = { current }
            if TWO_HAND[info.equipLoc] then
                local off = worn(17)
                if off == "wait" then return { wait = true } end
                gear[#gear + 1] = off
            elseif mainIsTwoHand and (slot == 16 or slot == 17) and not TWO_HAND[info.equipLoc] then
                return { unsure = "You have a two-hander equipped. Compare it yourself." }
            end
            for _, g in pairs(gear) do
                if g.effect or #g.odd > 0 then return { unsure = "Your " .. g.name .. " has an effect Rollsy can't compare." } end
                local score, parts = suit:Score(char.class, spec, g)
                old = old + score
                for k, v in pairs(parts) do oldParts[k] = (oldParts[k] or 0) + v end
                if g.setID and self:SetPieces(g.setID) >= 2 then
                    return { unsure = "Replacing " .. g.name .. " could break a set bonus." }
                end
            end
            local stat, top
            for k, v in pairs(newParts) do
                local d = v - (oldParts[k] or 0)
                if d > 0 and (not top or d > top) then stat, top = k, d end
            end
            local r = { gain = new - old, old = old, new = new, slot = slot, equipped = current, stat = stat }
            self:Judge(r, info, hand, spec)
            if not best or r.rank > best.rank or (r.rank == best.rank and r.gain > best.gain) then best = r end
        end
    end
    if same then
        if best and best.rank > 0 then return { unsure = "You already use one. Check if you can use two." } end
        return { same = true }
    end
    return best or { unsure = "Rollsy can't compare this with your current gear." }
end

-- Ranks a swap, so the hand where the item serves the player best is the one that counts:
-- 4 upgrade, 3 a preferred type about as good, 2 upgrade of a less liked type, 1 very close, 0 worse.
function A:Judge(r, info, hand, spec)
    local prefs, margin = R:Service("WeaponPreferences"), math.max(r.old * 0.05, 0.5)
    r.hand = hand
    r.rather = hand and r.equipped and prefs:PreferredInstead(info, hand, spec) or nil
    if r.gain > margin and r.stat then
        r.rank = r.rather and 2 or 4
    elseif r.gain >= -margin then
        local liked = hand and r.equipped and info.minLevel <= R:Service("Character").level
            and prefs:IsPreferred(info, hand, spec) and not prefs:IsPreferred(r.equipped, hand, spec)
        r.rank = liked and 3 or 1
    else
        r.rank = 0
    end
end

function A:SetPieces(setID)
    local n = 0
    for slot = 1, 18 do
        local link = R:Service("Character"):Equipped(slot)
        local g = link and R:Service("ItemInformation"):Peek(link)
        if g and g.setID == setID then n = n + 1 end
    end
    return n
end
