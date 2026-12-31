-- Turns facts into Need, Greed, Pass or Review with one plain reason.
-- Rule of thumb: if anything is unknown, say so and leave it to the player.
local _, R = ...
local A = R.sockets.Advisor

local STAT_NAME = {
    STR = "Strength", AGI = "Agility", STA = "Stamina", INT = "Intellect", SPI = "Spirit", AP = "Attack power",
    RAP = "Attack power", FAP = "Attack power", SP = "Spell power", HEAL = "Healing", HIT = "Hit", CRIT = "Critical strike",
    HASTE = "Haste", EXP = "Expertise", DEF = "Defense", DODGE = "Dodge", PARRY = "Parry", BLOCK = "Block",
    BLOCKV = "Block", MP5 = "Mana regen", ARMOR = "Armor", DPS = "Weapon damage", RDPS = "Ranged damage", SPEN = "Spell piercing",
}

local function answer(action, reason, sure, extra)
    local r = { action = action, reason = reason, sure = sure or false }
    for k, v in pairs(extra or {}) do r[k] = v end
    return r
end

-- roll: { link, canNeed, canGreed }
function A:Evaluate(roll)
    local result, info = self:Decide(roll)
    -- The board on the Party tab. What the group agreed on goes before it, and so does the
    -- player's own wishlist. Only the player's own picks are sure enough to pass on their own.
    local requests = R:API("Requests")
    if not info or not requests or result.agreed or result.deal then return result end
    local planned, own = requests.PlannedFor(info.id)
    if requests.ForMe(info.id) then
        if planned then return answer("REVIEW", ("You and %s are down for this."):format(planned), false, { compare = result.compare }) end
        if roll.canNeed == false then return answer("REVIEW", "You're down for this, but you can't Need it.") end
        return answer("NEED", "You're down for this.", true, { compare = result.compare })
    end
    if planned then
        local text = (own and "You planned this for %s." or "Planned for %s."):format(planned)
        local claim = self:Claim(info.id) or (not own and result.action == "NEED" and result.reason)
        if claim then return answer("REVIEW", text .. " " .. claim, false, { compare = result.compare }) end
        return answer("PASS", text, own, { planned = own })
    end
    -- Somebody asked for this kind of gear. Never Need over that without a look.
    local asked = requests.For(info)
    if not asked then return result end
    local need = result.action == "NEED"
    result.reason = asked .. " " .. result.reason
    if need then result.action, result.sure = "REVIEW", false end
    return result
end

function A:Decide(roll)
    local info = roll.link and R:Service("ItemInformation"):Get(roll.link)
    if not info then return answer("REVIEW", "Item details are still loading.", false, { wait = true }) end

    -- Agreements come first: the group already talked about this item.
    local agreements = R:API("Agreements")
    local deal = agreements and agreements.ForItem(info.id)
    if deal then
        if deal.stale then
            return answer("REVIEW", ("Plan has %s down for this, but your copy may be outdated."):format(deal.isMe and "you" or deal.recipient))
        elseif not deal.isMe then
            return answer("PASS", ("You agreed to pass this item to %s."):format(deal.recipient), true, { agreed = deal.recipient })
        elseif roll.canNeed ~= false then
            return answer("NEED", "Your group agreed this goes to you.", true, { deal = true }), info
        end
    end

    -- Anything the player asked for is never passed or greeded on without them: every answer
    -- goes through here, and Review is what makes automatic rolling stop.
    local result = self:Weigh(roll, info)
    if result.wait or result.action == "NEED" then return result, info end
    local claim = deal and "Your group agreed this goes to you." or self:Claim(info.id)
    if not claim then return result, info end
    if result.action == "REVIEW" then
        result.minor = nil
        return result, info
    end
    return answer("REVIEW", claim .. " " .. result.reason, false, { compare = result.compare }), info
end

-- Did the player ask for this item, on the wishlist or in the active plan?
function A:Claim(itemID)
    local wishlist, plans = R:API("Wishlist"), R:API("GroupPlanning")
    local wish = wishlist and wishlist.State(itemID)
    if wish then return ("On your wishlist (%s)."):format(wish == "NEED" and "Need" or "Greed") end
    local how = plans and plans.Preference(plans.Socket.Me(), itemID)
    if how then return how == "NEED" and "You need this in the plan." or "You picked Greed for this in the plan." end
end

-- The item on its own merits.
function A:Weigh(roll, info)
    local char, suit = R:Service("Character"), R:Service("Suitability")
    if not info.equippable then
        local crafted = self:Craft(info, roll)
        if crafted then return crafted end
        if info.classID == 9 then return answer("REVIEW", "Recipe. Check whether you can learn it.") end
        return answer("REVIEW", "Not gear. This one is up to you.", false, { minor = true })
    end
    if roll.canNeed == false or not suit:ClassCanUse(char.class, char.level, info) then
        if roll.canNeed and info.classID == 4 then return answer("REVIEW", "Check the armor type before you roll.") end
        return answer("PASS", "Your class can't use this.", roll.canNeed == false)
    end
    if not char.spec then return answer("REVIEW", "Choose your specialization in Rollsy's settings.") end
    -- Weapons and styles the player ruled out in settings.
    local weapons = R:Service("WeaponPreferences")
    local refused = weapons:Refusal(info, char.spec)
    if refused then return self:OffSpec(info) or answer("PASS", refused, true) end
    if info.effect then return answer("REVIEW", "Special item effect requires manual evaluation.") end
    if #info.odd > 0 then return answer("REVIEW", "Has a stat Rollsy can't value. Check it yourself.") end

    local specName = char:SpecName() or "your specialization"
    if suit:Suits(char.class, char.spec, info) then
        local c = self:Compare(info, char.spec)
        if c.wait then return answer("REVIEW", "Checking your equipped gear.", false, { wait = true }) end
        if c.same then return answer("PASS", "You already have this equipped.", true) end
        if c.unsure then return answer("REVIEW", c.unsure) end
        if c.rank == 4 or c.rank == 2 then
            if info.minLevel > char.level then
                return answer("REVIEW", ("Looks good for %s, but needs level %d."):format(specName, info.minLevel))
            end
            -- Say which hand when the item could go in either.
            local off = c.hand == "OFF" and info.equipLoc == "INVTYPE_WEAPON"
            if not c.equipped then
                return answer("NEED", off and "Fills your empty off hand." or ("Fills an empty slot for %s."):format(specName), true, { compare = c })
            end
            if c.rather then
                return answer("REVIEW", ("Upgrade, but you prefer %s%s."):format(c.rather, c.hand == "OFF" and " in your off hand" or ""), false, { compare = c })
            end
            return answer("NEED", ("%s upgrade for %s."):format(STAT_NAME[c.stat] or "Good", off and "your off hand" or specName), true, { compare = c })
        elseif c.rank == 3 then
            return answer("NEED", "About as good as yours, and a type you prefer.", true, { compare = c })
        elseif c.rank == 1 then
            return answer("REVIEW", ("Very close to your %s."):format(c.equipped and c.equipped.name or "current gear"), false, { compare = c })
        end
        local off = self:OffSpec(info)
        if off then return off end
        return answer("PASS", ("Your %s is better."):format(c.equipped and c.equipped.name or "current gear"), true, { compare = c })
    end
    return self:OffSpec(info) or answer("PASS", "Not suitable for your specialization.", true)
end

-- Reagents and recipes, judged by the player's own professions.
function A:Craft(info, roll)
    local prof = R:Service("Professions")
    local function need(reason)
        if roll.canNeed == false then return answer("GREED", reason, true) end
        return answer("NEED", reason, true)
    end
    if info.classID == 9 then
        local state, name, needed, have = prof:Recipe(info)
        if state == "LEARN" then return need(("A %s recipe you can learn."):format(name)) end
        if state == "KNOWN" then return answer("GREED", "You already know this recipe.", true) end
        if state == "SKILL" then return answer("REVIEW", ("Needs %s %d. You have %d."):format(name, needed, have)) end
        if state == "OTHER" then return answer("GREED", "A recipe for a profession you don't have.", true) end
        return nil
    end
    local state, what, exact, kind = prof:Reagent(info)
    if not state then return nil end
    if state == "UNUSED" then return answer("GREED", what .. ". Your professions don't need it.", true) end
    if state == "MAYBE" then return answer("REVIEW", ("Crafting material. %s might use it."):format(what)) end
    local reason = exact and ("Your %s recipes use this."):format(what) or ("%s for your %s."):format(kind, what)
    local choice = R:Get("reagents")
    if choice == "GREED" then return answer("GREED", reason, true) end
    if choice == "REVIEW" then return answer("REVIEW", reason) end
    return need(reason)
end

function A:OffSpec(info)
    local char, suit = R:Service("Character"), R:Service("Suitability")
    for spec = 1, suit:SpecCount(char.class) do
        if spec ~= char.spec and suit:Suits(char.class, spec, info) and not R:Service("WeaponPreferences"):Refusal(info, spec) then
            -- Same look as the main spec (for example all three rogue trees) is not a second use.
            local a, b = suit:Profile(char.class, spec), suit:Profile(char.class, char.spec)
            if a[1] ~= b[1] then
                local c = self:Compare(info, spec)
                if c.gain and c.gain > 0 then
                    return answer("GREED", "Useful for your off-spec.", true, { off = spec })
                end
            end
        end
    end
end

function A:Update(roll)
    if roll.ended then return end
    local result = self:Evaluate(roll)
    self.results[roll.id] = result
    R:Log("advice", ("%s: %s, %s (sure=%s)"):format(tostring(roll.name), result.action, result.reason, tostring(result.sure)))
    self:ShowPanel(roll, result)
    R:Send("ADVICE", roll, result)
end

function A:Refresh()
    if self.refreshing then return end
    self.refreshing = true
    C_Timer.After(0.1, function()
        self.refreshing = nil
        if self.state ~= "ENABLED" then return end
        for _, roll in pairs(R:Service("Rolls").active) do self:Update(roll) end
    end)
end

function A:Enable()
    local again = function() self:Refresh() end
    R:Listen(self, "ROLL_STARTED", self.Update)
    R:Listen(self, "ROLL_ENDED", function(_, roll) self.results[roll.id] = nil self:HidePanel(roll.id) end)
    R:Listen(self, "ROLLS_MOVED", self.PlacePanels)
    for _, m in ipairs({ "ITEM_LOADED", "CHARACTER_CHANGED", "WEAPONS_CHANGED", "WISHLIST_CHANGED", "PLAN_CHANGED", "REQUESTS_CHANGED" }) do
        R:Listen(self, m, again)
    end
    for _, roll in pairs(R:Service("Rolls").active) do self:Update(roll) end
end

function A:Disable()
    for id in pairs(self.panels or {}) do self:HidePanel(id) end
end

A.api = {
    Result = function(rollID) return A.results[rollID] end,
    -- What a newly picked item starts with: Greed for a Greed or Pass, otherwise Need.
    Prefer = function(itemID)
        local action = A.api.Judge(itemID).action
        return (action == "GREED" or action == "PASS") and "GREED" or "NEED"
    end,
    -- The item on its own merits, when nobody is rolling on it.
    Judge = function(itemID)
        local info = R:Service("ItemInformation"):Get(itemID)
        return info and A:Weigh({ link = itemID }, info) or answer("REVIEW", "Item details are still loading.", false, { wait = true })
    end,
}
