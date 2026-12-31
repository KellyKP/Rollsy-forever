-- Sending plans between members. Only outside instances, only to accepted members who are
-- in the group and run Rollsy, always as whispers so nobody else receives plan data.
local _, R = ...
local G = R.sockets.GroupPlanning
G.receipts = {} -- plan id -> { [name] = "sent" | "ok" | "different" }
G.invites = {}

local function comm() return R:Service("Communication") end

function G:Reachable(plan)
    local out = {}
    for _, name in ipairs(self:Members(plan)) do
        if name ~= self.Me() and R:Service("Roster"):Has(name) and comm().peers[name] then out[#out + 1] = name end
    end
    return out
end

function G:Broadcast(plan, message, rows, key)
    for _, name in ipairs(self:Reachable(plan)) do comm():SendMessage(message, rows, name, key) end
end

-- Rows for a full copy. Without `all`, only the player's own records and open invitations.
function G:Rows(plan, op, all)
    local rows = { { op, plan.id, plan.name, plan.place or "", plan.creator or "" } }
    for kind, list in pairs(plan.rec) do
        local def = self.kinds[kind]
        for key, r in pairs(list) do
            local mine = def and def.owner and def.owner(key) == self.Me()
            if all or mine or (kind == "M" and r[1] == "invited") then rows[#rows + 1] = { kind, key, r.v, unpack(r) } end
        end
    end
    return rows
end

function G:SendCopy(plan, name, op)
    local all = self:Lootmaster(plan) == self.Me() or (not self:Lootmaster(plan) and plan.creator == self.Me()) or plan.vouched == name
    comm():SendMessage("PLAN_SYNC", self:Rows(plan, op or "DATA", all), name, plan.id .. "copy")
end

function G:Invite(plan, name)
    if not R:Service("Roster"):Has(name) or not comm().peers[name] then return false end
    if self:Finalized(plan) then return false end
    local r = self:Record(plan, "M", name)
    if r and r[1] == "accepted" then return false end
    local member = R:Service("Roster").members[name]
    self:Write(plan, "M", name, "invited", member.class or "")
    return comm():SendMessage("PLAN_INVITE", { { plan.id, plan.name, plan.place or "", plan.creator or "", self:Record(plan, "M", name).v } }, name, plan.id)
end

function G:Answer(id, yes)
    local inv = self.invites[id]
    if not inv then return end
    self.invites[id] = nil
    if not yes then
        comm():SendMessage("PLAN_ACCEPT", { { id, "M", self.Me(), inv.v + 1, "declined", R:Service("Character").class or "" } }, inv.from)
        R.Window:Refresh("planning")
        return
    end
    local plan = R.db.plans[id] or { id = id, name = inv.name, place = inv.place, creator = inv.creator, created = time(), rec = {}, holders = {} }
    if plan.holders then plan.holders[self.Me()] = true end
    plan.joinedVia = inv.from
    plan.fresh = true
    R.db.plans[id] = plan
    R.char.plans[id] = true
    plan.rec.M = plan.rec.M or {}
    plan.rec.M[inv.from] = plan.rec.M[inv.from] or { v = 1, "accepted", (R:Service("Roster").members[inv.from] or {}).class or "" }
    local before = plan.rec.M[self.Me()]
    plan.rec.M[self.Me()] = { v = math.max(inv.v, before and before.v or 0) + 1, "accepted", R:Service("Character").class or "" }
    R:Set("activePlan", id)
    self:Changed(plan)
    local m = plan.rec.M[self.Me()]
    comm():SendMessage("PLAN_ACCEPT", { { id, "M", self.Me(), m.v, m[1], m[2] } }, inv.from)
    self:ShareWishlist(plan)
end

-- Tell a member which version we hold; whoever differs answers with their records.
function G:Compare(name)
    if not R:Get("planSync") then return end
    for _, plan in ipairs(self:Plans()) do
        if self:IsMember(plan, self.Me()) and self:IsMember(plan, name, true) then
            comm():SendMessage("PLAN_SYNC", { { "HAVE", plan.id, self:Checksum(plan) } }, name, plan.id .. "have")
        end
    end
end

-- Items that would be locked without everyone's yes.
function G:Undecided(plan)
    local n = 0
    for _, item in ipairs((self:Items(plan))) do
        if R:API("Agreements").Status(plan, item) ~= "AGREED" then n = n + 1 end
    end
    return n
end

function G:Finalize(plan)
    if self:Lootmaster(plan) ~= self.Me() or self:Finalized(plan) then return false end
    -- The sum depends on who may still leave, so an old mark must not be in the way.
    if plan.rec.F and plan.rec.F.final then plan.rec.F.final[3] = self.Me() end
    self:Write(plan, "F", "final", self:FinalSum(plan), tostring(time()), self.Me())
    self.receipts[plan.id] = {}
    self:Resend(plan)
    return true
end

-- Everything agreed so far stays; it can just be changed again.
function G:Reopen(plan)
    if not self:Finalized(plan) or self:Lootmaster(plan) ~= self.Me() then return false end
    self.receipts[plan.id] = nil
    return self:Write(plan, "F", "final", "0", tostring(time()), self.Me())
end

-- How many other members confirmed the locked plan, and who has not.
function G:Delivery(plan)
    local got, missing, others = self.receipts[plan.id] or {}, {}, 0
    for _, name in ipairs(self:Members(plan)) do
        if name ~= self.Me() then
            others = others + 1
            if got[name] ~= "ok" then missing[#missing + 1] = name end
        end
    end
    return others - #missing, others, missing
end

function G:Resend(plan)
    if not self:Finalized(plan) then return end
    local got = self.receipts[plan.id] or {}
    self.receipts[plan.id] = got
    for _, name in ipairs(self:Reachable(plan)) do
        if got[name] ~= "ok" and comm():SendMessage("PLAN_SYNC", self:Rows(plan, "FINAL", true), name, plan.id .. "copy") then
            got[name] = "sent"
        end
    end
    R.Window:Refresh("planning")
end

-- True once the finalized version no longer matches what this copy holds.
function G:IsStale(plan)
    if plan.outdated then return true end
    return self:Finalized(plan) and self:Record(plan, "F", "final")[1] ~= self:FinalSum(plan)
end

-- Run fn, then tell the player if it locked or reopened the plan. If it showed us a new
-- Lootmaster, check with them: they may have finalized while we were away.
local function watch(self, plan, sender, fn)
    local locked, master, off = self:Finalized(plan), self:Lootmaster(plan), self:NoAutoRoll(plan)
    fn()
    local now = self:Finalized(plan)
    if now ~= locked then
        R.Window:Splash("planning", now and "Plan Finalized" or "Plan Reopened", now and "Locked by " .. sender or "You can change it again", now and "complete" or "write")
        R.Print(now and ("%s finalized %s. It's locked now."):format(sender, plan.name) or ("%s reopened %s. You can change it again."):format(sender, plan.name))
    end
    if self:NoAutoRoll(plan) ~= off then
        R.Print(("%s turned automatic rolling %s for %s."):format(sender, off and "back on" or "off", plan.name))
    end
    local after = self:Lootmaster(plan)
    if after and after ~= master and after ~= self.Me() and R:Service("Roster"):Has(after) and comm().peers[after] then
        comm():SendMessage("PLAN_SYNC", { { "HAVE", plan.id, self:Checksum(plan) } }, after, plan.id .. "have")
    end
end

local function record(self, sender, rows)
    for _, row in ipairs(rows) do
        local plan = self:Plan(row[1])
        if plan and row[2] then
            local values = {}
            for i = 5, #row do values[#values + 1] = row[i] end
            local knew = self:IsMember(plan, sender)
            local applied
            watch(self, plan, sender, function() applied = self:Apply(plan, sender, row[2], row[3], row[4], values) plan.sum = nil end)
            if applied then
                self:Changed(plan)
                -- A new member needs a copy; the person who invited them sends it.
                if row[2] == "M" and row[3] == sender and values[1] == "accepted" and not knew then
                    R.Print(sender .. " joined " .. plan.name .. ".")
                    plan.vouched = sender
                    self:SendCopy(plan, sender)
                    plan.vouched = nil
                elseif row[2] == "M" and row[3] == sender and values[1] == "declined" then
                    R.Print(sender .. " declined " .. plan.name .. ".")
                end
            end
        end
    end
end

local function copy(self, sender, rows)
    if not rows[1] then return end
    -- A single record sent on its own: the finalized or reopened mark.
    if rows[1][2] == "F" then return record(self, sender, rows) end
    local head = table.remove(rows, 1)
    local op, plan = head[1], self:Plan(head[2])
    if not plan then return end
    if op == "ACK" then
        local got = self.receipts[plan.id]
        if got and self:IsMember(plan, sender) then
            local f = self:Record(plan, "F", "final")
            got[sender] = f and self:Finalized(plan) and f[1] == head[3] and "ok" or "different"
            R.Window:Refresh("planning")
        end
        return
    elseif op == "HAVE" then
        if self:IsMember(plan, sender, true) and head[3] ~= self:Checksum(plan) then
            if self:Lootmaster(plan) == sender then plan.outdated = true end
            self:SendCopy(plan, sender)
        end
        return
    end

    if not self:IsMember(plan, sender, true) and plan.joinedVia ~= sender then return end
    local fresh = plan.fresh and plan.joinedVia == sender
    -- Members and votes first: they decide who the Lootmaster is, and so what is trusted. The
    -- rolling rule comes before a finalized copy, which it is not part of.
    local order = { M = 1, V = 2, R = 3, I = 4, A = 5, K = 6, F = 7 }
    table.sort(rows, function(a, b) return (order[a[1]] or 9) < (order[b[1]] or 9) end)
    local changed = false
    watch(self, plan, sender, function()
        local adopted
        for _, row in ipairs(rows) do
            -- Members and votes are in by now, so we know whether this is the Lootmaster.
            if adopted == nil and (order[row[1]] or 9) > 3 then
                adopted = false
                local result = self:Adopt(plan, sender, rows)
                if result ~= nil then
                    adopted = true
                    changed = changed or result
                end
            end
            if adopted then break end
            local trusted = fresh or self:Lootmaster(plan) == sender
            local values = {}
            for i = 4, #row do values[#values + 1] = row[i] end
            if self:Apply(plan, sender, row[1], row[2], row[3], values, trusted) then changed = true end
            plan.sum = nil
        end
    end)
    if fresh then plan.fresh = nil end
    if self:Lootmaster(plan) == sender then plan.outdated = nil end
    if changed then self:Changed(plan) end
    if op == "FINAL" and self:Lootmaster(plan) == sender then
        comm():SendMessage("PLAN_SYNC", { { "ACK", plan.id, self:FinalSum(plan) } }, sender, plan.id .. "ack")
    end
    if fresh then
        -- Introduce ourselves to members the inviter told us about.
        for _, name in ipairs(self:Reachable(plan)) do
            if name ~= sender then self:SendCopy(plan, name) end
        end
        self:ShareWishlist(plan)
    end
end

function G:Enable()
    local c = comm()
    for _, kind in ipairs({ "PLAN_ACCEPT", "WISHLIST", "ASSIGNMENT", "AGREEMENT", "LOOTMASTER" }) do c:OnMessage(kind, self, record) end
    c:OnMessage("PLAN_SYNC", self, copy)
    c:OnMessage("PLAN_INVITE", self, function(_, sender, rows)
        local id, name, place, creator, version = unpack(rows[1] or {})
        version = tonumber(version)
        if not R:Get("planInvites") or type(id) ~= "string" or not id:find("^%x+$") or #id > 24 or type(name) ~= "string" or #name > 40
            or not version or version < 1 or version > 1e6 or version % 1 ~= 0 then return end
        if self:Plan(id) and self:IsMember(self:Plan(id), self.Me()) then return end
        if not R.LootTables[place] then place = nil end
        self.invites[id] = { id = id, name = name:gsub("|", ""), place = place, creator = creator, from = sender, v = version }
        self:ShowInvite(self.invites[id])
        R.Window:Refresh("planning")
    end)
    R:Listen(self, "PEER_FOUND", function(_, name) self:Compare(name) R.Window:Refresh("planning") end)
    R:Listen(self, "ROSTER_CHANGED", function() self:ChooseActive() R.Window:Refresh("planning") end)
    R:Listen(self, "WISHLIST_CHANGED", function() self:ShareWishlist(self:Active()) end)
    R:Listen(self, "SETTING_CHANGED", function(_, key)
        if key == "shareWishlist" then self:ShareWishlist(self:Active()) end
        if key == "activePlan" then R:Send("PLAN_CHANGED") end
    end)
    R:Listen(self, "ITEM_LOADED", function() R.Window:Refresh("planning") end)
    R:Listen(self, "SEARCH_READY", function() R.Window:Refresh("planning") end)
    self:ChooseActive()
end

function G:Disable() comm():Forget(self) end
