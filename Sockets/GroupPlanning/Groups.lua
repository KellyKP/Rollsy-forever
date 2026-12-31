-- Planning groups. A plan is a set of small records, each owned by one member and carrying
-- a version number. The higher version wins, so every copy ends up the same whatever order
-- messages arrive in, and nobody can edit a record that is not theirs.
--
--   M member     key = player             owner: that player (others may only invite)
--   I interest   key = itemID:player      owner: that player ("1" for Need, "1","G" for Greed, "0" for off)
--   F finalized  key = "final"            owner: the Lootmaster ("0" once reopened)
--   R rule       key = "auto"             owner: the Lootmaster ("0": no automatic rolling)
--   V vote       (Lootmaster socket)      owner: the voter
--   A assignment (Agreements socket)      owner: the Lootmaster
--   K answer     (Agreements socket)      owner: the answering player
--
-- A finalized plan is locked: picks, votes, proposals and answers are refused, on every
-- copy, until the Lootmaster reopens it. Leaving is always possible.
local _, R = ...
local G = R:RegisterSocket("GroupPlanning", {
    services = { "Character", "Roster", "Communication", "ItemInformation", "LootLibrary", "WeaponPreferences" },
    optional = { "Lootmaster", "Agreements", "Wishlist" },
})
G.kinds = {}

local function me() return R:Service("Character").playerName end
G.Me = me

function G:Kind(kind, def) self.kinds[kind] = def end

function G:Plan(id) return id and R.char.plans[id] and R.db.plans[id] or nil end

function G:Active()
    return self:Plan(R:Get("activePlan"))
end

function G:Plans()
    local list = {}
    for id in pairs(R.char.plans) do if R.db.plans[id] then list[#list + 1] = R.db.plans[id] end end
    table.sort(list, function(a, b) return (a.created or 0) > (b.created or 0) end)
    return list
end

function G:Record(plan, kind, key)
    return plan.rec[kind] and plan.rec[kind][key]
end

function G:IsMember(plan, name, orInvited)
    local m = self:Record(plan, "M", name)
    return m and (m[1] == "accepted" or (orInvited and m[1] == "invited")) or false
end

function G:Members(plan)
    local list = {}
    for name, m in pairs(plan.rec.M or {}) do if m[1] == "accepted" then list[#list + 1] = name end end
    table.sort(list)
    return list
end

function G:Finalized(plan)
    local f = self:Record(plan, "F", "final")
    return f ~= nil and f[1] ~= "0"
end

-- The Lootmaster who finalized the plan, while it is locked and they are still in it.
-- Fixed, so that someone joining late cannot change the vote and leave nobody in charge.
function G:Keeper(plan)
    local f = self:Finalized(plan) and self:Record(plan, "F", "final")
    return f and f[3] and self:IsMember(plan, f[3]) and f[3] or nil
end

-- May this kind of record change right now?
function G:Locked(plan, kind, values)
    if not self:Finalized(plan) or kind == "F" or kind == "R" then return false end
    if kind == "M" then return values ~= nil and values[1] == "invited" end
    -- If the Lootmaster left, the group can still vote for a new one, who can reopen the plan.
    if kind == "V" then return self:Lootmaster(plan) ~= nil end
    return true
end

function G:Changed(plan)
    plan.sum = nil
    R:Send("PLAN_CHANGED", plan)
    R.Window:Refresh("planning")
end

-- Write one of the player's own records and tell the other members.
function G:Write(plan, kind, key, ...)
    local def = self.kinds[kind]
    local old = self:Record(plan, kind, key)
    local rec = { v = (old and old.v or 0) + 1, ... }
    if not def or self:Locked(plan, kind, rec) or not def.allow(plan, key, me(), rec) then return false end
    plan.rec[kind] = plan.rec[kind] or {}
    plan.rec[kind][key] = rec
    self:Changed(plan)
    self:Broadcast(plan, def.message, { { plan.id, kind, key, rec.v, unpack(rec) } }, plan.id .. kind .. key)
    return true
end

local function wellFormed(def, key, version, values)
    if not def or not version or version < 1 or version > 1e6 or version % 1 ~= 0 then return false end
    if type(key) ~= "string" or #key > 80 or #values > 4 then return false end
    for _, v in ipairs(values) do if #v > 80 then return false end end
    values.v = version
    return def.valid(key, values) and true or false
end

-- The Lootmaster's finalized copy replaces what this copy holds, including edits that were
-- still on their way when the plan was locked. Returns nil if it is not such a copy.
function G:Adopt(plan, sender, rows)
    local new, final = { I = {}, V = {}, A = {}, K = {} }, nil
    for _, row in ipairs(rows) do
        local kind, key, values = row[1], row[2], {}
        for i = 4, #row do values[#values + 1] = row[i] end
        if wellFormed(self.kinds[kind], key, tonumber(row[3]), values) then
            if kind == "F" then final = values elseif new[kind] then new[kind][key] = values end
        end
    end
    local have = self:Record(plan, "F", "final")
    if not final or final[1] == "0" or final[3] ~= sender or self:Lootmaster(plan) ~= sender or (have and have.v > final.v) then return nil end
    plan.sum = nil
    local before = self:Checksum(plan)
    for kind, list in pairs(new) do plan.rec[kind] = list end
    plan.rec.F = { final = final }
    plan.sum = nil
    return self:Checksum(plan) ~= before
end

-- Take in a record from someone else. `trusted` is set for a full copy from the Lootmaster,
-- or from the person whose invitation was accepted.
function G:Apply(plan, sender, kind, key, version, values, trusted)
    local def = self.kinds[kind]
    version = tonumber(version)
    if not wellFormed(def, key, version, values) then return false end
    if self:Locked(plan, kind, values) and not trusted then
        R:Log("plan", ("locked, refused %s %s from %s"):format(kind, key, sender))
        return false
    end
    if not def.allow(plan, key, sender, values) and not (trusted and (not def.owner or def.owner(key) ~= me())) then
        R:Log("plan", ("refused %s %s from %s"):format(kind, key, sender))
        return false
    end
    plan.rec[kind] = plan.rec[kind] or {}
    local old = plan.rec[kind][key]
    if old then
        if old.v > version then return false end
        if old.v == version then
            -- Same version, different content: pick the same winner on every client.
            local a, b = table.concat(old, "\1"), table.concat(values, "\1")
            if a >= b then return false end
            R:Log("plan", "conflict settled for " .. kind .. " " .. key)
        end
    end
    plan.rec[kind][key] = values
    return true
end

local function sum(plan, skip)
    local lines = {}
    for kind, list in pairs(plan.rec) do
        if not skip[kind] then
            for key, r in pairs(list) do lines[#lines + 1] = kind .. key .. "\1" .. r.v .. "\1" .. table.concat(r, "\1") end
        end
    end
    table.sort(lines)
    local h = 5381
    local text = table.concat(lines, "\2")
    for i = 1, #text do h = (h * 33 + text:byte(i)) % 4294967291 end
    return ("%.0f"):format(h)
end

-- A number that is equal when two copies are the same.
function G:Checksum(plan)
    plan.sum = plan.sum or sum(plan, {})
    return plan.sum
end

-- The same for what was agreed. Members may still leave a locked plan and the Lootmaster may
-- change the rolling rule, so those don't count.
function G:FinalSum(plan)
    local f = self:Record(plan, "F", "final")
    -- Plans finalized before 0.4.0 did count them.
    return sum(plan, f and not f[3] and { F = true, R = true } or { F = true, R = true, M = true })
end

function G:NewPlan(name, place)
    name = strtrim(name or ""):sub(1, 40)
    if name == "" then return nil, "Give the plan a name first." end
    local count = 0
    for _ in pairs(R.char.plans) do count = count + 1 end
    if count >= 20 then return nil, "You have 20 plans. Leave one before you add another." end
    local id = ("%x%04x%04x"):format(time(), math.random(0, 65535), math.random(0, 65535))
    local plan = { id = id, name = name, place = place, creator = me(), created = time(), rec = {}, holders = { [me()] = true } }
    R.db.plans[id] = plan
    R.char.plans[id] = true
    self:Write(plan, "M", me(), "accepted", R:Service("Character").class or "")
    R:Set("activePlan", id)
    self:Changed(plan)
    return plan
end

function G:Leave(plan)
    self:Write(plan, "M", me(), "left", R:Service("Character").class or "")
    R.char.plans[plan.id] = nil
    -- Plans are saved for the whole account. Delete this one when nobody is in it any more, or
    -- when none of the player's own characters is. Older plans don't list the characters, so
    -- those stay until they are empty.
    if plan.holders then plan.holders[me()] = nil end
    if #self:Members(plan) == 0 or (plan.holders and not next(plan.holders)) then
        R.db.plans[plan.id] = nil
        self.receipts[plan.id] = nil
    end
    if R:Get("activePlan") == plan.id then
        local other = self:Plans()[1]
        R:Set("activePlan", other and other.id or nil)
    end
    R:Send("PLAN_CHANGED", plan)
    R.Window:Refresh("planning")
end

-- Items somebody wants, with who wants them.
function G:Items(plan)
    local byItem, list = {}, {}
    for key, r in pairs(plan.rec.I or {}) do
        local id, name = key:match("^(%d+):(.+)$")
        id = tonumber(id)
        if id and r[1] == "1" and self:IsMember(plan, name) then
            if not byItem[id] then
                byItem[id] = { id = id, interested = {}, greed = {} }
                list[#list + 1] = byItem[id]
            end
            table.insert(byItem[id].interested, name)
            byItem[id].greed[name] = r[2] == "G" or nil
        end
    end
    -- Need comes before Greed.
    for _, item in ipairs(list) do
        table.sort(item.interested, function(a, b)
            if item.greed[a] ~= item.greed[b] then return not item.greed[a] end
            return a < b
        end)
    end
    return list, byItem
end

function G:Wants(plan, name, itemID)
    local r = self:Record(plan, "I", itemID .. ":" .. name)
    return r and r[1] == "1" or false
end

-- "NEED", "GREED" or nil.
function G:Preference(plan, name, itemID)
    local r = self:Record(plan, "I", itemID .. ":" .. name)
    return r and r[1] == "1" and (r[2] == "G" and "GREED" or "NEED") or nil
end

-- how: "NEED" (or true), "GREED", or nil (or false) to take it off.
function G:SetWant(plan, itemID, how)
    if how == true then how = "NEED" end
    how = how or nil
    if self:Preference(plan, me(), itemID) == how then return end
    if how == "GREED" then return self:Write(plan, "I", itemID .. ":" .. me(), "1", "G") end
    self:Write(plan, "I", itemID .. ":" .. me(), how and "1" or "0")
end

-- With wishlist sharing on, wished-for items that drop in the plan's place are added.
function G:ShareWishlist(plan)
    local wishlist = R:API("Wishlist")
    if not R:Get("shareWishlist") or not wishlist or not plan or self:Finalized(plan) or not self:IsMember(plan, me()) then return end
    for _, e in ipairs(wishlist.Items()) do
        if R:Service("LootLibrary"):Source(e.id, plan.place) == plan.place
            and not self:Record(plan, "I", e.id .. ":" .. me()) then
            self:SetWant(plan, e.id, e.state)
        end
    end
end

-- Drop anything damaged in saved plans instead of failing on it later.
function G:Repair()
    for id, plan in pairs(R.db.plans) do
        if type(plan) ~= "table" or plan.id ~= id or type(plan.name) ~= "string" or type(plan.rec) ~= "table" then
            R.db.plans[id] = nil
        else
            plan.sum = nil
            for kind, list in pairs(plan.rec) do
                if type(list) ~= "table" then plan.rec[kind] = nil else
                    for key, r in pairs(list) do
                        if type(key) ~= "string" or type(r) ~= "table" or type(r.v) ~= "number" then list[key] = nil end
                    end
                end
            end
            if type(plan.holders) ~= "table" then plan.holders = nil end
            if #self:Members(plan) == 0 then R.db.plans[id] = nil end -- everyone left
        end
    end
    for id in pairs(R.char.plans) do if not R.db.plans[id] then R.char.plans[id] = nil end end
end

-- Pick the plan that fits the current group when there is exactly one.
function G:ChooseActive()
    local function here(plan)
        for _, name in ipairs(R:Service("Roster").order) do if self:IsMember(plan, name) then return true end end
    end
    local active = self:Active()
    if active and (here(active) or #R:Service("Roster").order == 0) then return end
    local match
    for _, plan in ipairs(self:Plans()) do
        if here(plan) then
            if match then return end
            match = plan
        end
    end
    if match then
        R:Set("activePlan", match.id)
        R.Print("using the plan " .. match.name .. " for this group.")
        self:Changed(match)
    end
end

local function isPlayer(name) return type(name) == "string" and #name >= 2 and #name <= 48 end

function G:Initialize()
    self:Repair()
    self:Kind("M", {
        message = "PLAN_ACCEPT",
        owner = function(key) return key end,
        valid = function(key, r) return isPlayer(key) and (r[1] == "accepted" or r[1] == "invited" or r[1] == "declined" or r[1] == "left") end,
        allow = function(plan, key, sender, r)
            if sender == key then
                -- Joining needs an invitation (or a fresh plan).
                return r[1] ~= "accepted" or not next(plan.rec.M or {}) or self:Record(plan, "M", key) ~= nil
            end
            return r[1] == "invited" and self:IsMember(plan, sender) and not self:IsMember(plan, key)
        end,
    })
    self:Kind("I", {
        message = "WISHLIST",
        owner = function(key) return key:match("^%d+:(.+)$") end,
        valid = function(key, r) return key:find("^%d+:..") ~= nil and (r[1] == "1" or r[1] == "0") and (r[2] == nil or r[2] == "G") end,
        allow = function(plan, key, sender) return key:match("^%d+:(.+)$") == sender and self:IsMember(plan, sender) end,
    })
    self:Kind("R", {
        message = "ASSIGNMENT",
        valid = function(key, r) return key == "auto" and (r[1] == "0" or r[1] == "1") end,
        allow = function(plan, _, sender) return self:Lootmaster(plan) == sender end,
    })
    self:Kind("F", {
        message = "PLAN_SYNC",
        valid = function(key, r) return key == "final" and tonumber(r[1]) ~= nil and tonumber(r[2]) ~= nil end,
        allow = function(plan, _, sender, r) return self:Lootmaster(plan) == sender and (r[3] == nil or r[3] == sender) end,
    })
end

function G:Lootmaster(plan)
    local api = R:API("Lootmaster")
    return api and api.Of(plan)
end

function G:NoAutoRoll(plan)
    local r = self:Record(plan, "R", "auto")
    return r ~= nil and r[1] == "0"
end

function G:SetAutoRoll(plan, allowed)
    if self:NoAutoRoll(plan) == not allowed then return false end
    return self:Write(plan, "R", "auto", allowed and "1" or "0")
end

G.api = {
    -- The Lootmaster who switched automatic rolling off for the player right now, or nil. Counts
    -- only in a group with that Lootmaster.
    AutoRollOffBy = function()
        local plan = G:Active()
        if not plan or not IsInGroup() or not G:NoAutoRoll(plan) or not G:IsMember(plan, me()) then return nil end
        local master = G:Lootmaster(plan)
        return master and (master == me() or R:Service("Roster"):Has(master)) and master or nil
    end,
    Socket = G, -- for Lootmaster and Agreements, which add their own record kinds
    Active = function() return G:Active() end,
    Wants = function(name, itemID)
        local plan = G:Active()
        return plan and G:IsMember(plan, name) and G:Wants(plan, name, itemID) or false
    end,
    Preference = function(name, itemID)
        local plan = G:Active()
        return plan and G:IsMember(plan, name) and G:Preference(plan, name, itemID) or nil
    end,
}
