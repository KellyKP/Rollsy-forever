-- Who the group agreed should get an item.
--   UNRESOLVED  nobody proposed yet, or someone said no
--   PROPOSED    the Lootmaster suggested someone and answers are missing
--   AGREED      everyone who wants the item said yes to that exact proposal
-- Advice only. Nothing here can roll or hand out loot.
local _, R = ...
local A = R:RegisterSocket("Agreements", { services = { "Character", "Roster" }, optional = { "GroupPlanning", "Lootmaster" } })

local function planning() return R.sockets.GroupPlanning end

-- An answer counts only for the proposal it was given to.
local function answer(plan, itemID, name, proposal)
    local r = planning():Record(plan, "K", itemID .. ":" .. name)
    if not r or r[1] ~= tostring(proposal.v) or r[2] ~= proposal[1] then return nil end
    return r[3] == "1"
end

function A:Status(plan, item)
    local proposal = planning():Record(plan, "A", tostring(item.id))
    if not proposal or proposal[1] == "" or not planning():IsMember(plan, proposal[1]) then return "UNRESOLVED" end
    local waiting = {}
    for _, name in ipairs(item.interested) do
        local yes = answer(plan, item.id, name, proposal)
        if yes == false then return "UNRESOLVED", proposal[1], waiting, name end
        if yes == nil then waiting[#waiting + 1] = name end
    end
    return #waiting == 0 and "AGREED" or "PROPOSED", proposal[1], waiting
end

function A:Propose(plan, itemID, name)
    if not planning():Write(plan, "A", tostring(itemID), name or "") then return false end
    if name and planning():Wants(plan, planning().Me(), itemID) then self:Answer(plan, itemID, true) end
    return true
end

function A:Answer(plan, itemID, yes)
    local proposal = planning():Record(plan, "A", tostring(itemID))
    if not proposal then return end
    planning():Write(plan, "K", itemID .. ":" .. planning().Me(), tostring(proposal.v), proposal[1], yes and "1" or "0")
end

-- The agreement that applies to a drop right now, or nil.
function A:ForItem(itemID)
    local plan = planning():Active()
    if not plan or not IsInGroup() then return nil end
    local _, byItem = planning():Items(plan)
    local item = byItem[itemID]
    if not item then return nil end
    local state, recipient = self:Status(plan, item)
    if state ~= "AGREED" then return nil end
    local mine = recipient == planning().Me()
    if not mine and not R:Service("Roster"):Has(recipient) then return nil end -- not here today
    return { recipient = recipient, isMe = mine, stale = planning():IsStale(plan) }
end

function A:Initialize()
    local G = planning()
    G:Kind("A", {
        message = "ASSIGNMENT",
        valid = function(key, r) return key:find("^%d+$") ~= nil and type(r[1]) == "string" end,
        allow = function(plan, _, sender) return G:Lootmaster(plan) == sender end,
    })
    G:Kind("K", {
        message = "AGREEMENT",
        owner = function(key) return key:match("^%d+:(.+)$") end,
        valid = function(key, r) return key:find("^%d+:..") ~= nil and tonumber(r[1]) ~= nil and r[2] ~= nil and (r[3] == "1" or r[3] == "0") end,
        allow = function(plan, key, sender) return key:match("^%d+:(.+)$") == sender and G:IsMember(plan, sender) end,
    })
end

A.api = {
    ForItem = function(itemID) return A:ForItem(itemID) end,
    Status = function(plan, item) return A:Status(plan, item) end,
    Propose = function(plan, itemID, name) return A:Propose(plan, itemID, name) end,
    Answer = function(plan, itemID, yes) return A:Answer(plan, itemID, yes) end,
}
