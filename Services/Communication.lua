-- Versioned, throttled messages between Rollsy users in the same group.
-- Wire format: protocol TAB type TAB id TAB part TAB parts TAB chunk
local _, R = ...
local S = R:RegisterService("Communication", { requires = { "Roster" } })

local PREFIX, PROTOCOL = "ROLLSY", 1
local CHUNK, MAX_PARTS, MAX_OPEN = 200, 60, 12
local BURST, REFILL, TIMEOUT = 8, 1.1, 60
local TYPES = {}
for t in ("HELLO SPEC INTEREST PLAN_INVITE PLAN_ACCEPT PLAN_SYNC WISHLIST ASSIGNMENT AGREEMENT LOOTMASTER PARTY"):gmatch("%S+") do TYPES[t] = true end

S.peers = {}     -- group members known to run Rollsy: name -> version
S.queue = {}
local tokens, nextID, partial, done, doneOrder = BURST, 0, {}, {}, {}
local receivers = {}

local function escape(v)
    return (tostring(v):gsub("[%%\t\n]", function(c) return ("%%%02X"):format(c:byte()) end))
end
local function unescape(v)
    return (v:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
end

-- A payload is a list of rows, each row a list of values.
function S.Encode(rows)
    local out = {}
    for i, row in ipairs(rows) do
        local cells = {}
        for j = 1, #row do cells[j] = escape(row[j]) end
        out[i] = table.concat(cells, "\t")
    end
    return table.concat(out, "\n")
end

function S.Decode(text)
    local rows = {}
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        if line ~= "" then
            local row = {}
            for cell in (line .. "\t"):gmatch("([^\t]*)\t") do row[#row + 1] = unescape(cell) end
            rows[#rows + 1] = row
        end
    end
    return rows
end

-- The game can block addon messages, above all inside instances, and says whether it does so
-- right now. The Party tab is about the run at hand, so it goes by that answer everywhere.
-- Everything else stays outside instances.
local INSIDE = { HELLO = true, PARTY = true }
function S:Allowed(kind)
    if not IsInGroup() then return false end
    local ask = C_ChatInfo.InChatMessagingLockdown
    if IsInInstance() and not (INSIDE[kind or ""] and ask) then return false end
    if ask and R.Bool(ask()) ~= false then return false end
    return true
end

function S:OnMessage(kind, owner, fn)
    assert(TYPES[kind], "unknown message type " .. tostring(kind))
    receivers[kind] = receivers[kind] or {}
    receivers[kind][owner.name] = { owner = owner, fn = fn }
end

function S:Forget(owner)
    for _, list in pairs(receivers) do list[owner.name] = nil end
end

-- target: a group member's name, or nil for the whole group. A message with the same key
-- that has not left yet is replaced, so rapid edits cost one message.
function S:SendMessage(kind, rows, target, key)
    if not self:Allowed(kind) then return false end
    if target and not R:Service("Roster"):Has(target) then return false end
    local text = S.Encode(rows)
    local parts = math.max(1, math.ceil(#text / CHUNK))
    if parts > MAX_PARTS then R:Log("comm", "too large: " .. kind) return false end
    if key then
        key = kind .. ":" .. key .. ":" .. (target or "*")
        for i = #self.queue, 1, -1 do
            if self.queue[i].key == key and not self.queue[i].started then table.remove(self.queue, i) end
        end
    end
    nextID = nextID % 9999 + 1
    local group = { sent = false }
    for part = 1, parts do
        self.queue[#self.queue + 1] = {
            key = key, group = group, target = target, kind = kind,
            text = ("%d\t%s\t%d\t%d\t%d\t%s"):format(PROTOCOL, kind, nextID, part, parts, text:sub((part - 1) * CHUNK + 1, part * CHUNK)),
        }
    end
    self:Pump()
    return true
end

function S:Pump()
    while tokens > 0 and #self.queue > 0 do
        if not self:Allowed(self.queue[1].kind) then return self:Clear() end
        local m = table.remove(self.queue, 1)
        for _, q in ipairs(self.queue) do if q.group == m.group then q.started = true end end
        local result
        if m.target then
            result = C_ChatInfo.SendAddonMessage(PREFIX, m.text, "WHISPER", m.target)
        else
            result = C_ChatInfo.SendAddonMessage(PREFIX, m.text, IsInRaid() and "RAID" or "PARTY")
        end
        tokens = tokens - 1
        if result == 3 then -- throttled by the client: wait and try the same part again
            table.insert(self.queue, 1, m)
            m.started = true
            tokens = 0
        elseif result and result ~= 0 then
            R:Log("comm", ("send %s failed (%s)"):format(m.kind, tostring(result)))
            R:Send("SEND_FAILED", m.kind)
        else
            R:Log("comm", ("sent %s to %s"):format(m.kind, m.target or "group"))
        end
    end
    if tokens < BURST and not self.refilling then
        self.refilling = true
        C_Timer.After(REFILL, function()
            self.refilling = nil
            tokens = math.min(BURST, tokens + 1)
            self:Pump()
        end)
    end
end

function S:Clear()
    local lost = {}
    for _, m in ipairs(self.queue) do lost[m.kind] = true end
    wipe(self.queue)
    for kind in pairs(lost) do R:Send("SEND_FAILED", kind) end
end

function S:Receive(prefix, text, _, sender)
    if R.Readable(prefix) ~= PREFIX then return end
    text, sender = R.Str(text), R.ShortName(sender)
    if not text or not sender or sender == R:Service("Character").playerName then return end
    if not R:Service("Roster"):Has(sender) then R:Log("comm", "ignored, not in group: " .. sender) return end
    if #text > 255 then return end
    local proto, kind, id, part, parts, chunk = text:match("^(%d+)\t([%u_]+)\t(%d+)\t(%d+)\t(%d+)\t(.*)$")
    proto, part, parts = tonumber(proto), tonumber(part), tonumber(parts)
    if proto ~= PROTOCOL then
        if proto and proto > PROTOCOL and not self.warned then
            self.warned = true
            R.Print(sender .. " has a newer Rollsy. Update yours to plan together.")
        end
        return
    end
    if not TYPES[kind] or part < 1 or parts < 1 or part > parts or parts > MAX_PARTS then return end

    local mid = sender .. ":" .. id
    if done[mid] and GetTime() - done[mid] < TIMEOUT then return end
    local p = partial[mid]
    if p and (p.parts ~= parts or p.kind ~= kind or GetTime() - p.time > TIMEOUT) then p = nil end
    if not p then
        local open = 0
        for key, other in pairs(partial) do
            if GetTime() - other.time > TIMEOUT then partial[key] = nil
            elseif other.sender == sender then open = open + 1 end
        end
        if open >= MAX_OPEN then return end
        p = { parts = parts, kind = kind, sender = sender, time = GetTime(), n = 0 }
        partial[mid] = p
    end
    if p[part] then return end
    p[part], p.n = chunk, p.n + 1
    if p.n < parts then return end

    partial[mid] = nil
    done[mid] = GetTime()
    doneOrder[#doneOrder + 1] = mid
    if #doneOrder > 300 then done[table.remove(doneOrder, 1)] = nil end
    R:Log("comm", ("got %s from %s"):format(kind, sender))
    local rows = S.Decode(table.concat(p))
    for _, r in pairs(receivers[kind] or {}) do
        local ok, err = pcall(r.fn, r.owner, sender, rows)
        if not ok then R:Error("message " .. kind, err) end
    end
end

-- Say hello, asking others to answer.
function S:Hello(target)
    self:SendMessage("HELLO", { { R.version, target and 0 or 1 } }, target, "hello")
end

function S:HelloSoon()
    if self.helloPending then return end
    self.helloPending = true
    C_Timer.After(2, function() self.helloPending = nil self:Hello() end)
end

function S:Describe()
    local out = {}
    for name, v in pairs(self.peers) do out[#out + 1] = name .. " " .. v end
    return ("messages: allowed %s, waiting %d, Rollsy users: %s"):format(tostring(self:Allowed("PARTY")), #self.queue, table.concat(out, ", "))
end

function S:Start()
    C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
    self:OnMessage("HELLO", self, function(_, sender, rows)
        local version, ask = rows[1] and rows[1][1], rows[1] and rows[1][2]
        if type(version) ~= "string" or #version > 20 then return end
        self.peers[sender] = version
        if ask == "1" then self:Hello(sender) end
        R:Send("PEER_FOUND", sender)
    end)
    R:On(self, "CHAT_MSG_ADDON", self.Receive)
    R:Listen(self, "ROSTER_CHANGED", function(_, joined)
        for name in pairs(self.peers) do
            if not R:Service("Roster"):Has(name) then self.peers[name] = nil end
        end
        if joined then self:HelloSoon() end
    end)
    R:On(self, "PLAYER_ENTERING_WORLD", function()
        local inside = IsInInstance() and true or false
        if inside then self:Clear() end
        if inside ~= self.inside then
            self.inside = inside
            R:Send(inside and "COMMS_PAUSED" or "COMMS_RESUMED")
        end
        if self:Allowed("HELLO") then self:HelloSoon() end
    end)
end
