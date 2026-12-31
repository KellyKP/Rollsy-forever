-- The group picks its Lootmaster by vote: whoever has more than half of the members' votes.
-- Votes stay on record, so changing Lootmaster just means voting again, and the role
-- survives a disconnect. The role can propose recipients. It cannot roll for anyone.
local _, R = ...
local L = R:RegisterSocket("Lootmaster", { services = { "Character" }, optional = { "GroupPlanning" } })

local function planning() return R.sockets.GroupPlanning end

function L:Tally(plan)
    local G = planning()
    local votes, cast = {}, 0
    for voter, r in pairs(plan.rec.V or {}) do
        if G:IsMember(plan, voter) and G:IsMember(plan, r[1]) then
            votes[r[1]] = (votes[r[1]] or 0) + 1
            cast = cast + 1
        end
    end
    return votes, cast
end

function L:Of(plan)
    local keeper = planning():Keeper(plan)
    if keeper then return keeper end
    local votes = self:Tally(plan)
    local need = #planning():Members(plan) / 2
    for name, n in pairs(votes) do if n > need then return name end end
end

function L:Initialize()
    planning():Kind("V", {
        message = "LOOTMASTER",
        owner = function(key) return key end,
        valid = function(key, r) return #key >= 2 and type(r[1]) == "string" and #r[1] >= 2 end,
        allow = function(plan, key, sender) return key == sender and planning():IsMember(plan, sender) end,
    })
end

L.api = {
    Of = function(plan) return L:Of(plan) end,
    Tally = function(plan) return L:Tally(plan) end,
    MyVote = function(plan)
        local r = planning():Record(plan, "V", planning().Me())
        return r and r[1]
    end,
    Vote = function(plan, name) return planning():Write(plan, "V", planning().Me(), name) end,
}
