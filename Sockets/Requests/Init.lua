-- The Party tab: who gets what on this run. Quick and temporary, unlike a plan.
--
-- Everyone in the group with Rollsy edits the same board, for themselves and for people
-- without Rollsy: exact items from the dungeon's loot list, or a kind of gear ("anything
-- shadow", "priest stuff"). The game can hide party chat from addons inside instances, so
-- reading what people ask for is left to the players. A person's picks go when they leave, and
-- the board goes with the group.
--
-- It only changes advice. Passing automatically takes the player's own pick: what somebody else
-- puts on the board can make Rollsy ask, never act.
local _, R = ...
local Q = R:RegisterSocket("Requests", { services = { "Roster", "Suitability", "ItemInformation", "LootLibrary", "Character", "Communication" } })
local ANY, WANT = "ANY", "want" -- a kind of gear: ANY or a specialization index
local MOST = 80 -- picks kept per person

-- R.char.party[name] = { class, rec = { [field] = { v, val, by } } }
-- field: "want", or an item id as text. val: "" when switched off again, so that the others
-- learn about it. The higher version wins; equal ones are settled the same way everywhere.
local pending = {} -- name -> field -> true: not sent yet

local function me() return R:Service("Character").playerName end
local function comm() return R:Service("Communication") end
local function board() return R.char.party end

local function className(class)
    return class and (LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[class] or class:sub(1, 1) .. class:sub(2):lower())
end

-- { class, want, items = { [id] = who picked it } }, or nil when nothing is picked.
function Q:Entry(name)
    local p = board()[name]
    if not p then return nil end
    local e = { class = p.class, items = {} }
    for field, r in pairs(p.rec) do
        if r.val ~= "" then
            if field == WANT then e.want = tonumber(r.val) or ANY else e.items[tonumber(field)] = r.by end
        end
    end
    return (e.want or next(e.items)) and e or nil
end

function Q:Text(entry)
    if not entry.want then return nil end
    if entry.want == ANY then return className(entry.class) .. " gear" end
    return (R.Profiles.names[entry.class][entry.want] or "?") .. " gear"
end

-- "Shadow gear, 2 items"
function Q:Summary(entry)
    local n, parts = 0, {}
    for _ in pairs(entry and entry.items or {}) do n = n + 1 end
    if entry and entry.want then parts[1] = self:Text(entry) end
    if n > 0 then parts[#parts + 1] = n == 1 and "1 item" or n .. " items" end
    return table.concat(parts, ", ")
end

-- The player first, then the group, and anyone on the board whose name the game hides now.
function Q:People()
    if not IsInGroup() then return {} end
    local roster, list, seen = R:Service("Roster"), {}, { [me()] = true }
    for _, name in ipairs(roster.order) do
        seen[name] = true
        list[#list + 1] = { name = name, class = roster.members[name].class }
    end
    for name, p in pairs(board()) do
        if not seen[name] then list[#list + 1] = { name = name, class = p.class } end
    end
    table.sort(list, function(a, b) return a.name < b.name end)
    table.insert(list, 1, { name = me(), class = R:Service("Character").class })
    return list
end

local function changed()
    R:Send("REQUESTS_CHANGED")
    R.Window:Refresh("party")
end

-- Editing and sharing ------------------------------------------------------------------
local function valid(class, field, val)
    local specs = R.Profiles.names[class]
    if not specs then return false end
    if field == WANT then return val == "" or val == ANY or specs[tonumber(val)] ~= nil end
    return (val == "" or val == "1") and field:find("^%d+$") ~= nil and #field < 8 and R:Service("LootLibrary"):Source(tonumber(field)) ~= nil
end

function Q:Flush()
    if not next(pending) or not next(comm().peers) or not comm():Allowed("PARTY") then return end
    local rows = {}
    for name, fields in pairs(pending) do
        local p = board()[name]
        for field in pairs(p and fields or {}) do
            local r = p.rec[field]
            if r then rows[#rows + 1] = { name, p.class, field, r.v, r.val, r.by } end
        end
    end
    wipe(pending)
    self:SendRows(rows)
end

function Q:SendRows(rows, target)
    for i = 1, #rows, 100 do
        local some = { unpack(rows, i, math.min(i + 99, #rows)) }
        comm():SendMessage("PARTY", some, target)
    end
end

local function later(seconds)
    if Q.waiting then return end
    Q.waiting = true
    C_Timer.After(seconds, function() Q.waiting = nil Q:Flush() end)
end

local function write(name, class, field, val)
    local p = board()[name] or { class = class, rec = {} }
    local old = p.rec[field]
    if (old and old.val or "") == val then return end
    board()[name] = p
    p.rec[field] = { v = (old and old.v or 0) + 1, val = val, by = me() }
    pending[name] = pending[name] or {}
    pending[name][field] = true
end

local function edit(...)
    write(...)
    changed()
    later(0.4)
end

-- A kind of gear: ANY, a specialization index, or nil for none.
function Q:Set(name, class, want) edit(name, class, WANT, want and tostring(want) or "") end

function Q:Has(name, itemID)
    local e = self:Entry(name)
    return e ~= nil and e.items[itemID] ~= nil
end

-- One exact item, on or off.
function Q:SetItem(name, class, itemID, on) edit(name, class, tostring(itemID), on and "1" or "") end

-- Everything off, for everyone.
function Q:Clear()
    for name, p in pairs(board()) do
        for field in pairs(p.rec) do write(name, p.class, field, "") end
    end
    changed()
    later(0.4)
end

function Q:Receive(sender, rows)
    local any = false
    for _, row in ipairs(rows) do
        local name, class, field, v, val, by = unpack(row)
        v = tonumber(v)
        if v and v >= 1 and v <= 1e6 and v % 1 == 0 and type(field) == "string" and type(val) == "string" and type(by) == "string" and #by <= 48
            and (name == me() or R:Service("Roster"):Has(name)) and valid(class, field, val) then
            -- Nobody else can speak for this player.
            if by == me() then by = sender end
            local p = board()[name] or { class = class, rec = {} }
            local old, n = p.rec[field], 0
            for _ in pairs(p.rec) do n = n + 1 end
            if (old and (v > old.v or (v == old.v and val > old.val))) or (not old and n < MOST) then
                board()[name] = p
                p.rec[field] = { v = v, val = val, by = by }
                if pending[name] then pending[name][field] = nil end
                any = true
            end
        end
    end
    if any then changed() end
end

-- Somebody with Rollsy turned up. One of us sends them the board: the first by name.
function Q:Welcome(name)
    for peer in pairs(comm().peers) do if peer ~= name and peer < me() then return later(0.4) end end
    local rows = {}
    for who, p in pairs(board()) do
        for field, r in pairs(p.rec) do rows[#rows + 1] = { who, p.class, field, r.v, r.val, r.by } end
    end
    self:SendRows(rows, name)
    later(0.4)
end

-- Does the item answer what this person asked for?
function Q:Fits(name, info)
    local entry, suit = Q:Entry(name), R:Service("Suitability")
    if not entry or not entry.want or not info.equippable then return false end
    local member = R:Service("Roster").members[name]
    if not suit:ClassCanUse(entry.class, member and R.Num(UnitLevel(member.unit)), info) then return false end
    if entry.want ~= ANY then return suit:Suits(entry.class, entry.want, info) end
    if info.effect then return true end
    for i = 1, suit:SpecCount(entry.class) do if suit:Suits(entry.class, i, info) then return true end end
    return false
end

local function join(names)
    table.sort(names)
    return #names == 1 and names[1] or table.concat(names, ", ", 1, #names - 1) .. " and " .. names[#names]
end

-- "Mira asked for Shadow gear.", or nil. Not about the player: their own gear speaks for them.
function Q:For(info)
    local names = {}
    for name in pairs(board()) do if name ~= me() and self:Fits(name, info) then names[#names + 1] = name end end
    if #names == 0 then return nil end
    return ("%s asked for %s."):format(join(names), #names == 1 and self:Text(self:Entry(names[1])) or "gear like this")
end

-- Who else this exact item is planned for, or nil. Second result: the player picked all of it.
function Q:PlannedFor(itemID)
    local names, own = {}, true
    for name in pairs(board()) do
        local e = name ~= me() and self:Entry(name)
        if e and e.items[itemID] then
            names[#names + 1] = name
            own = own and e.items[itemID] == me()
        end
    end
    if #names == 0 then return nil end
    return join(names), own
end

-- Gone with the person. An empty roster inside a group means the names are hidden.
function Q:Tidy()
    local roster, gone = R:Service("Roster"), false
    if IsInGroup() and #roster.order == 0 then return end
    for name in pairs(board()) do
        if not IsInGroup() or (name ~= me() and not roster:Has(name)) then board()[name], pending[name] = nil, nil gone = true end
    end
    if gone then R:Send("REQUESTS_CHANGED") end
end

function Q:Enable()
    R.char.requests = nil -- 0.15.0 and 0.15.1
    for name, p in pairs(board()) do
        if type(p) ~= "table" or not R.Profiles.names[p.class] or type(p.rec) ~= "table" then board()[name] = nil else
            for field, r in pairs(p.rec) do
                if type(field) ~= "string" or type(r) ~= "table" or type(r.v) ~= "number" or type(r.val) ~= "string" or type(r.by) ~= "string" or not valid(p.class, field, r.val) then p.rec[field] = nil end
            end
        end
    end
    comm():OnMessage("PARTY", self, function(_, sender, rows) self:Receive(sender, rows) end)
    R:Listen(self, "PEER_FOUND", function(_, name) self:Welcome(name) R.Window:Refresh("party") end)
    R:Listen(self, "SEND_FAILED", function(_, kind)
        if kind ~= "PARTY" then return end
        for name, p in pairs(board()) do
            pending[name] = pending[name] or {}
            for field in pairs(p.rec) do pending[name][field] = true end
        end
    end)
    -- Moments when a block on messages may have ended.
    local again = function()
        if comm():Allowed("HELLO") and not next(comm().peers) then comm():HelloSoon() end
        later(1)
        R.Window:Refresh("party")
    end
    for _, m in ipairs({ "COMMS_PAUSED", "COMMS_RESUMED" }) do R:Listen(self, m, again) end
    for _, e in ipairs({ "PLAYER_REGEN_ENABLED", "ENCOUNTER_END", "ADDON_RESTRICTION_STATE_CHANGED" }) do R:On(self, e, again) end
    R:Listen(self, "ROSTER_CHANGED", function() self:Tidy() R.Window:Refresh("party") end)
    R:Listen(self, "ITEM_LOADED", function() R.Window:Refresh("party") end)
    self:Tidy()
end

function Q:Disable() comm():Forget(self) end

Q.api = {
    For = function(info) return Q:For(info) end,
    PlannedFor = function(itemID) return Q:PlannedFor(itemID) end,
    ForMe = function(itemID) return Q:Has(me(), itemID) end,
    Fits = function(name, info) return Q:Fits(name, info) end,
    Has = function(name, itemID) return Q:Has(name, itemID) end,
}

-- The tab: everyone in the group, and a page to pick loot for one of them ---------------
local page = { filter = "FITS" } -- person { name, class }, place

-- The dungeon we are in, else the active plan's, else one for our level.
local function guessPlace()
    local lib = R:Service("LootLibrary")
    local function plain(s) return (s:lower():gsub("^the ", "")) end
    local here = IsInInstance() and GetInstanceInfo and R.Str((GetInstanceInfo()))
    if here then
        for id, p in pairs(R.LootTables) do if plain(p.name) == plain(here) then return id end end
    end
    local plans = R:API("GroupPlanning")
    local plan = plans and plans.Active()
    if plan and plan.place then return plan.place end
    local all, level = lib:Places("dungeon"), R:Service("Character").level
    for _, p in ipairs(all) do if level >= p.minLevel and level <= p.maxLevel then return p.id end end
    return all[1].id
end

local function you(name) return name == me() and "You" or name end

local function status()
    local peers = {}
    for name in pairs(comm().peers) do peers[#peers + 1] = name end
    if #peers == 0 then return "Nobody else here has Rollsy, so only you see this." end
    if not comm():Allowed("PARTY") then return "The game is blocking addon messages. Changes go out when it stops." end
    return "Shared with " .. (#peers > 4 and #peers .. " others" or join(peers)) .. ". Anyone can edit."
end

local function showPerson(e)
    page.person = e
    if e then page.place, page.filter = guessPlace(), "FITS" end
    R.Window:Refresh("party")
    R.UI.Pad:NewPage()
end

local function kindMenu(self)
    local e = page.person
    local entries = { { "Any " .. className(e.class) .. " gear", function() Q:Set(e.name, e.class, ANY) end } }
    for i, spec in ipairs(R.Profiles.names[e.class]) do entries[i + 1] = { "Any " .. spec .. " gear", function() Q:Set(e.name, e.class, i) end } end
    entries[#entries + 1] = { "Only the items I pick", function() Q:Set(e.name, e.class, nil) end }
    R.UI.OpenMenu(self, e.name == me() and "What you want" or e.name .. " asked for", entries)
end

local function placeMenu(self)
    local entries, later, level = {}, {}, R:Service("Character").level
    for _, kind in ipairs({ "dungeon", "raid" }) do
        for _, p in ipairs(R:Service("LootLibrary"):Places(kind)) do
            local near = kind == "dungeon" and level >= p.minLevel and level <= p.maxLevel
            table.insert(near and entries or later, { p.name, function() page.place = p.id R.Window:Refresh("party") end })
        end
    end
    for _, e in ipairs(later) do entries[#entries + 1] = e end
    R.UI.OpenMenu(self, "Dungeon or raid", entries)
end

local function buildPeople(f)
    local UI, C = R.UI, R.UI.color
    local title = UI.Text(f, "title", 18) title:SetPoint("TOPLEFT", 6, 0) title:SetText("Loot for this run")
    f.sub = UI.Text(f, "body", 13.5, C.dim) f.sub:SetPoint("TOPLEFT", 6, -23)
    f.clear = UI.Button(f, "Clear", "plain", function(self)
        UI.OpenMenu(self, "Clear it for everyone?", { { "Keep it", function() end }, { "|cffff8060Clear it|r", function() Q:Clear() end } })
    end, 74)
    f.clear:SetPoint("TOPRIGHT", 0, 3)
    f.list = UI.List(f, 42, function(row)
        row.name = UI.Text(row, "bold", 15) row.name:SetPoint("LEFT", 6, 0) row.name:SetWidth(150)
        row.class = UI.Text(row, "body", 13.5, C.dim) row.class:SetPoint("LEFT", 164, 0) row.class:SetWidth(90)
        row.pick = UI.Button(row, "Pick loot", "plain", function() showPerson({ name = row.entry.name, class = row.entry.class }) end, 86)
        row.pick:SetPoint("RIGHT", -2, 0)
        row.asked = UI.Text(row, "body", 13.5, C.title, "RIGHT") row.asked:SetPoint("LEFT", 258, 0) row.asked:SetPoint("RIGHT", row.pick, "LEFT", -10, 0)
    end, function(row, e)
        local color = e.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[e.class]
        row.name:SetText(you(e.name))
        if color then row.name:SetTextColor(color.r, color.g, color.b) else row.name:SetTextColor(unpack(C.cream)) end
        row.class:SetText(className(e.class) or "Class hidden")
        row.pick:SetShown(e.class ~= nil and R.Profiles.names[e.class] ~= nil)
        row.asked:SetText(Q:Summary(Q:Entry(e.name)))
    end)
    f.list:SetPoint("TOPLEFT", 0, -50) f.list:SetPoint("BOTTOMRIGHT")
end

local function buildLoot(f)
    local UI, C = R.UI, R.UI.color
    f.back = UI.Back(f, function() showPerson(nil) end)
    f.title = UI.Text(f, "title", 18) f.title:SetPoint("TOPLEFT", 42, -7) f.title:SetWidth(280)
    f.kind = UI.Button(f, "", "plain", kindMenu, 190) f.kind:SetPoint("TOPRIGHT", 0, -2)
    f.place = UI.Button(f, "", "plain", placeMenu, 214) f.place:SetPoint("TOPLEFT", 0, -40)
    f.filter = UI.Segment(f, { { "FITS", "Fits" }, { "ALL", "All gear" }, { "RECIPES", "Recipes" } }, function() return page.filter end, function(v)
        page.filter = v R.Window:Refresh("party")
    end)
    f.filter:SetPoint("TOPRIGHT", 0, -40)
    f.list = UI.List(f, 36, function(row)
        row.head = UI.Text(row, "title", 15, C.title) row.head:SetPoint("BOTTOMLEFT", 2, 7)
        row.icon = UI.Icon(row, 26) row.icon:SetPoint("LEFT", 4, 0)
        row.name = UI.Text(row, "bold", 13.5) row.name:SetPoint("TOPLEFT", 38, -4) row.name:SetWidth(270)
        row.sub = UI.Text(row, "body", 12, C.dim) row.sub:SetPoint("BOTTOMLEFT", 38, 4) row.sub:SetWidth(270)
        row.also = UI.Text(row, "body", 12, C.dim, "RIGHT") row.also:SetPoint("RIGHT", -84, 0) row.also:SetWidth(120)
        row.pick = UI.Button(row, "Pick", "plain", function()
            local e, id = page.person, row.entry.id
            Q:SetItem(e.name, e.class, id, not Q:Has(e.name, id))
        end, 74)
        row.pick:SetPoint("RIGHT", -2, 0)
        row:EnableMouse(true)
        UI.ItemTooltip(row, function() return row.entry and row.entry.id end)
    end, function(row, e)
        local item = e.id ~= nil
        row.head:SetText(e.head or "")
        for _, k in ipairs({ "icon", "name", "sub", "also", "pick" }) do row[k]:SetShown(item) end
        if not item then return end
        local info = R:Service("ItemInformation"):Get(e.id)
        row.icon:SetItem(info and info.icon, info and info.quality)
        row.name:SetText(info and info.name or "Loading...")
        row.name:SetTextColor(UI.QualityColor(info and info.quality))
        row.sub:SetText(info and info.equippable and _G[info.equipLoc] or info and "Recipe or other" or "")
        local others = {}
        for name in pairs(board()) do if name ~= page.person.name and Q:Has(name, e.id) then others[#others + 1] = you(name) end end
        row.also:SetText(#others > 0 and "Also " .. join(others) or "")
        local on = Q:Has(page.person.name, e.id)
        row.pick:SetKind(on and "primary" or "plain") row.pick:SetLabel(on and "Picked" or "Pick")
    end)
    f.list:SetPoint("TOPLEFT", 0, -78) f.list:SetPoint("BOTTOMRIGHT")
end

local function fillLoot(f)
    local e, lib = page.person, R:Service("LootLibrary")
    local place, entry = lib:Place(page.place), Q:Entry(e.name)
    f.title:SetText("Loot for " .. (e.name == me() and "you" or e.name))
    f.kind:SetLabel(entry and entry.want and "Any " .. Q:Text(entry) or "Any spec gear")
    f.kind:SetKind(entry and entry.want and "primary" or "plain")
    f.place:SetLabel(place.name)
    f.filter:Refresh()
    local suit, rows = R:Service("Suitability"), {}
    local member = R:Service("Roster").members[e.name]
    local level = e.name == me() and R:Service("Character").level or member and R.Num(UnitLevel(member.unit))
    local function fits(id)
        local info = R:Service("ItemInformation"):Get(id)
        if page.filter ~= "FITS" or not info or Q:Has(e.name, id) then return true end
        if not suit:ClassCanUse(e.class, level, info) then return false end
        if info.effect then return true end
        for i = 1, suit:SpecCount(e.class) do if suit:Suits(e.class, i, info) then return true end end
        return false
    end
    local function group(head, ids)
        local first = true
        for _, id in ipairs(ids or {}) do
            if fits(id) then
                if first then rows[#rows + 1] = { head = head } first = false end
                rows[#rows + 1] = { id = id }
            end
        end
    end
    for _, boss in ipairs(place.bosses) do
        group(boss.name .. (boss.rare and " (rare spawn)" or ""), page.filter == "RECIPES" and boss.recipes or page.filter ~= "RECIPES" and boss.gear or nil)
    end
    if page.filter ~= "RECIPES" then group("Trash", place.trash) end
    f.list:SetData(rows, "Nothing here for this filter.", true)
end

R.Window:AddTab("party", "Party", 3.5, function(panel)
    for key, build in pairs({ people = buildPeople, loot = buildLoot }) do
        local f = CreateFrame("Frame", nil, panel)
        f:SetAllPoints()
        panel[key] = f
        build(f)
    end
end, function(panel)
    -- Somebody who left has no page any more.
    local known = false
    for _, e in ipairs(Q:People()) do if page.person and e.name == page.person.name then known = true end end
    if not known then page.person = nil end
    panel.people:SetShown(not page.person) panel.loot:SetShown(page.person ~= nil)
    if page.person then return fillLoot(panel.loot) end
    local any = false
    for name in pairs(board()) do if Q:Entry(name) then any = true end end
    panel.people.clear:SetShown(any)
    panel.people.sub:SetText(IsInGroup() and status() or "")
    panel.people.list:SetData(Q:People(), "You're not in a group.", true)
end)
