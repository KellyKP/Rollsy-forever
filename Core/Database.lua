-- SavedVariables. Account: settings, positions, plans. Character: spec, wishlist,
-- history, plan memberships.
local _, R = ...

local ACCOUNT = {
    schema = R.schema,
    settings = {
        advisor = true, partyPanel = true, shareSpec = true, shareInterest = true,
        reagents = "NEED", sounds = true, wheel = true, wheelCloses = true, modeStyle = "TEXT", modeSize = "MEDIUM", lootFeed = "OFF", hideLoot = false, dice = true, winner = true, perfect = true, animation = "Full",
        minimap = true, journal = true, bootyBay = true, auctionator = true, minimapAngle = 200,
        planInvites = true, planSync = true,
    },
    positions = {},
    itemNames = { list = {} },
    plans = {},
}
local CHARACTER = {
    schema = R.schema,
    shareWishlist = false,
    skipAdvice = false,
    wishlist = {},
    party = {},
    weapons = {},
    reagents = {},
    history = {},
    looted = {},
    money = { looted = 0, quests = 0, sold = 0, spent = 0 },
    seen = {},
    plans = {},
}

-- Fill gaps and replace values of the wrong type with the default.
local function repair(saved, defaults)
    if type(saved) ~= "table" then saved = {} end
    for k, d in pairs(defaults) do
        if type(d) == "table" then
            saved[k] = repair(saved[k], d)
        elseif type(saved[k]) ~= type(d) then
            saved[k] = d
        end
    end
    return saved
end
R.RepairTable = repair

function R:LoadDatabase()
    RollsyDB = repair(RollsyDB, ACCOUNT)
    RollsyCharDB = repair(RollsyCharDB, CHARACTER)
    if RollsyDB.schema > R.schema or RollsyCharDB.schema > R.schema then
        R.Print("your saved data comes from a newer Rollsy. Please update the addon.")
    end
    -- false, true (Auto-Roll) or "GREEDY". Anything else means off.
    local mode = RollsyCharDB.autoRoll
    if mode ~= true and mode ~= "GREEDY" then RollsyCharDB.autoRoll = false end
    RollsyDB.schema, RollsyCharDB.schema = R.schema, R.schema
    self.db, self.char = RollsyDB, RollsyCharDB
end
