-- Optional automatic rolling. Off until the player turns it on.
--   Auto-Roll    follows confident Greed and Pass advice, leaves the rest to the player
--   Greedy       rolls Greed on everything, but stops for anything the player may need
-- With Farm Mode (the setting "skipAdvice") neither stops for an upgrade or a doubt: it is
-- Greed instead. The wishlist is the one thing they still stop for; plans and the Party tab
-- don't count. What was given away is still passed. Advice cards show only for those.
--
-- ROLLSY NEVER ROLLS NEED. This file holds the addon's only call to RollOnLoot, and the
-- table below is the only source of roll types. It has no entry for Need, and Submit
-- refuses anything that is not in it.
local _, R = ...
local ROLL_TYPE = { PASS = 0, GREED = 2 }

local A = R:RegisterSocket("AutoRoll", {
    services = { "Rolls" },
    optional = { "Advisor", "GroupPlanning", "Wishlist" },
})
A.sent = {}
local DELAY, QUICK = 1.5, 0.4 -- time to see the advice, and to press something else

local function advice(rollID)
    local advisor = R:API("Advisor")
    return advisor and advisor.Result(rollID)
end

local function submit(roll, action)
    local kind = ROLL_TYPE[action]
    if kind == nil or A.sent[roll.id] then return false end
    if action == "GREED" and not roll.canGreed then return false end
    A.sent[roll.id] = true
    if roll.test then
        R.Print("[Test] would roll " .. action:lower() .. " on " .. tostring(roll.name))
        R:Service("Rolls"):Remove(roll.id)
        return true
    end
    RollOnLoot(roll.id, kind)
    return true
end

-- The Lootmaster of the active plan may switch automatic rolling off for the group.
local function offBy()
    local plans = R:API("GroupPlanning")
    return R:Get("autoRoll") and plans and plans.AutoRollOffBy() or nil
end

-- Is the player still after this item? An unknown item counts as yes.
local function wished(roll)
    local id, wishlist = R.ItemID(roll.link), R:API("Wishlist")
    return not id or (wishlist and wishlist.State(id) ~= nil) or false
end

-- What to do about a roll in the current mode: "GREED", "PASS" or nil to leave it alone.
function A:Plan(roll, result)
    local mode = R:Get("autoRoll")
    if not mode or not result or offBy() then return nil end
    local clearPass = result.action == "PASS" and result.sure
    if R:Get("skipAdvice") then
        if result.agreed or result.planned then return "PASS" end
        -- Auto-Roll needs the item's details to know a clear Pass, Greedy does not.
        if wished(roll) or (result.wait and mode ~= "GREEDY") then return nil end
        if clearPass and (mode ~= "GREEDY" or (not roll.canGreed and not roll.canTransmog)) then return "PASS" end
        return roll.canGreed and "GREED" or nil
    end
    if result.wait then return nil end
    if mode ~= "GREEDY" then return result.sure and ROLL_TYPE[result.action] and result.action or nil end
    if result.agreed or result.planned then return "PASS" end -- giving it to somebody beats greed
    -- Need, or any doubt about it, is the player's call. Things that are neither gear nor
    -- crafting goods are not worth stopping for.
    if result.action == "NEED" or (result.action == "REVIEW" and not result.minor) then return nil end
    if roll.canGreed then return "GREED" end
    return clearPass and not roll.canTransmog and "PASS" or nil
end

function A:Check(roll)
    local result = advice(roll.id)
    local action = self:Plan(roll, result)
    if not action then return end
    if self.sent[roll.id] or not R:Service("Rolls"):IsOpen(roll.id) then return end
    local label = action == "GREED" and "Greed" or "Pass"
    if self.blocked then
        local advisor = R:API("Advisor")
        if advisor then advisor.OfferButton(roll.id, label) end
        return
    end
    self.attempt = roll
    if submit(roll, action) then
        self.done = { link = roll.link, label = label, reason = action == result.action and result.reason or R:Get("skipAdvice") and "Farm Mode." or "Greedy mode." }
        C_Timer.After(0.2, function()
            local d = self.done
            self.done, self.attempt = nil, nil
            if not d or self.blocked or roll.test then return end
            if roll.bop and not roll.ended then
                -- The game asks before binding an item. Rollsy never presses OK for you.
                R.Print(("press OK in the game's pop-up to Greed on %s."):format(tostring(d.link)))
            else
                R.Print(("%s on %s. %s"):format(d.label == "Greed" and "Greed" or "Passed", tostring(d.link), d.reason))
            end
        end)
    end
end

function A:Enable()
    R:Listen(self, "ADVICE", function(_, roll, result)
        if roll.autoTimer or not self:Plan(roll, result) then return end
        roll.autoTimer = true
        C_Timer.After(R:Get("skipAdvice") and QUICK or DELAY, function()
            roll.autoTimer = nil
            if self.state == "ENABLED" and not roll.ended then self:Check(roll) end
        end)
    end)
    R:Listen(self, "ROLL_ENDED", function(_, roll) self.sent[roll.id] = nil end)
    -- Changing the mode counts for rolls that are already open.
    R:Listen(self, "SETTING_CHANGED", function(_, key) if key == "autoRoll" or key == "skipAdvice" then R:Send("CHARACTER_CHANGED") end end)
    -- If the client does not let addons roll by themselves, fall back to a button to press.
    local refused = function(_, addon, func)
        if addon == R.name and tostring(func):find("RollOnLoot") then
            self.blocked = true
            local roll = self.attempt
            R:Send("CHARACTER_CHANGED") -- shows the cards that were skipped: they carry the button
            if roll then self.sent[roll.id] = nil self:Check(roll) end
            R.Print("the game only accepts rolls you press yourself. Rollsy will show a button instead.")
        end
    end
    R:On(self, "ADDON_ACTION_BLOCKED", refused)
    R:On(self, "ADDON_ACTION_FORBIDDEN", refused)
end

A.api = {
    -- With recommendations skipped, only the wishlist and promises are worth a card.
    -- If the game wants the player to press, the card stays: it carries the button.
    Quiet = function(roll, result)
        if not R:Get("skipAdvice") or result.agreed or result.planned or wished(roll) then return false end
        return not (R:Get("autoRoll") and A.blocked)
    end,
    OffBy = offBy,
    -- Runs from a button press on the advice strip. Same limits: Greed or Pass only.
    Confirm = function(rollID)
        local roll, result = R:Service("Rolls").active[rollID], advice(rollID)
        if roll and result and R:Service("Rolls"):IsOpen(rollID) then submit(roll, A:Plan(roll, result) or result.action) end
    end,
    -- Is rolling switched on, but waiting for the player on this one?
    Paused = function(roll, result) return R:Get("autoRoll") and not result.wait and A:Plan(roll, result) == nil or false end,
}
