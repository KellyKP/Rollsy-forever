-- Reads the client's loot history and reports each confirmed winner and each natural 100
-- once. History, banners and celebrations all listen to this instead of the raw events.
local _, R = ...
local S = R:RegisterService("LootResults", {})

local KEEP = 6 * 3600 -- seconds a result is remembered, so /reload does not repeat it
local TYPE = { [0] = "Need", [1] = "Need", [2] = "Transmog", [3] = "Greed" }

local function fresh(key)
    local seen, now = R.char.seen, time()
    if seen[key] and now - seen[key] < KEEP then return false end
    seen[key] = now
    return true
end

-- How everyone answered, best first: the winner, then Need before Greed, then whoever passed.
-- The client's order of states is also their rank, except that passing comes last.
local CHOICE = { [0] = "NEED", [1] = "OFFSPEC", [2] = "TRANSMOG", [3] = "GREED", [4] = "NONE", [5] = "PASS" }
local RANK = { NEED = 1, OFFSPEC = 2, TRANSMOG = 3, GREED = 4, PASS = 5, NONE = 6 }
function S:Contest(drop, winner)
    local list = {}
    for _, info in ipairs(drop.rollInfos or {}) do
        local name, choice, roll = R.ShortName(info.playerName), CHOICE[R.Num(info.state) or -1], R.Num(info.roll)
        local out = choice == "PASS" or choice == "NONE"
        if name and choice and (roll or out) then
            list[#list + 1] = {
                player = name, class = R.Str(info.playerClass), isSelf = R.Bool(info.isSelf),
                choice = choice, roll = not out and roll or nil, winner = name == winner,
            }
        end
    end
    table.sort(list, function(a, b)
        if a.winner ~= b.winner then return a.winner end
        if a.choice ~= b.choice then return RANK[a.choice] < RANK[b.choice] end
        if a.roll ~= b.roll then return (a.roll or 0) > (b.roll or 0) end
        return a.player < b.player
    end)
    return list
end

function S:Read(encounterID, lootKey)
    encounterID, lootKey = R.Num(encounterID), R.Num(lootKey)
    if not encounterID or not lootKey then return end
    local drop = C_LootHistory.GetSortedInfoForDrop(encounterID, lootKey)
    if not drop then return end
    local link = R.Str(drop.itemHyperlink)
    if not link then return end
    local base = ("%d:%d:%d"):format(encounterID, lootKey, R.ItemID(link) or 0)

    for _, info in ipairs(drop.rollInfos or {}) do
        local name = R.ShortName(info.playerName)
        if name and R.Num(info.roll) == 100 and fresh(base .. ":100:" .. name) then
            R:Send("PERFECT_ROLL", { player = name, isSelf = R.Bool(info.isSelf), link = link })
        end
    end

    local winner = drop.winner
    local name = winner and R.ShortName(winner.playerName)
    if name and fresh(base .. ":won:" .. name) then
        R:Send("LOOT_AWARDED", {
            player = name, isSelf = R.Bool(winner.isSelf), class = R.Str(winner.playerClass), link = link,
            itemID = R.ItemID(link), rollType = TYPE[R.Num(winner.state) or -1], roll = R.Num(winner.roll), time = time(),
        }, self:Contest(drop, name))
    end
end

function S:Start()
    for key, when in pairs(R.char.seen) do
        if type(when) ~= "number" or time() - when > KEEP then R.char.seen[key] = nil end
    end
    local read = function(_, encounterID, lootKey) self:Read(encounterID, lootKey) end
    R:On(self, "LOOT_HISTORY_UPDATE_DROP", read)
    R:On(self, "LOOT_HISTORY_ONE_HUNDRED_ROLL", read)
end
