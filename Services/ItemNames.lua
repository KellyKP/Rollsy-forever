-- Finds any item in the game by name. The list ships with Rollsy (Data/ItemNames.lua). Items
-- it lacks, and every name on clients in another language, are learned from the game the first
-- time someone searches, and kept until the next game build.
local _, R = ...
local S = R:RegisterService("ItemNames", {})
local LAST, PER_STEP, ASK = 300000, 4000, 20 -- highest ID to look for; IDs checked per step; names asked for per step
local JUNK = { "^OLDMonster", "^Monster %- ", "^Deprecated ", "^%[PH%]", "^OLD ", "^QA", "%f[%a]TEST%f[%A]", "DEBUG" }

-- Lower case, no apostrophes, and every other sign becomes a space, so "cookies feast"
-- finds "Blueprint: Cookie's Feast".
local function plain(text)
    text = text:lower():gsub("\226\128[\152\153]", ""):gsub("['`]", "")
    return (text:gsub("[%p%s]+", " "):gsub("^ ", ""):gsub(" $", ""))
end
S.Plain = plain

local ids, names, texts, at -- parallel lists, and where each ID is in them

local function add(id, name)
    if at[id] then names[at[id]], texts[at[id]] = name, plain(name) return end
    local n = #ids + 1
    ids[n], names[n], texts[n], at[id] = id, name, plain(name), n
end

local function build()
    if ids then return end
    ids, names, texts, at = {}, {}, {}, {}
    local locale = GetLocale()
    if locale == "enUS" or locale == "enGB" then
        for id, name in R.ItemNames:gmatch("(%d+) ([^\n]+)") do add(tonumber(id), name) end
    end
    R.ItemNames = nil
    local game, build = GetBuildInfo()
    local key = tostring(game) .. "." .. tostring(build) .. " " .. locale
    local saved = R.db.itemNames
    if saved.key ~= key then saved.key, saved.done, saved.list = key, nil, {} end
    for id, name in pairs(saved.list) do if name then add(id, name) end end
end

function S:Name(id) return at and at[id] and names[at[id]] end

-- Best first: the exact name, then names starting with the text, containing it, having every
-- word at the start of one of theirs, and having every word anywhere. Within each, items
-- from the loot lists come first. Returns the IDs, how many match, and whether Rollsy is still learning names.
function S:Search(text, limit, listed)
    build()
    self:Learn()
    text = plain(text)
    local words, found = {}, {}
    for word in text:gmatch("%S+") do words[#words + 1] = word end
    if #words == 0 then return {}, 0, self.learning end
    table.sort(words, function(a, b) return #a > #b end)
    for i = 1, #ids do
        local name, hit = texts[i], true
        for _, word in ipairs(words) do if not name:find(word, 1, true) then hit = false break end end
        if hit then
            local rank = 5
            if name == text then rank = 1
            elseif name:sub(1, #text) == text then rank = 2
            elseif name:find(text, 1, true) then rank = 3
            else
                rank = 4
                for _, word in ipairs(words) do if not (" " .. name):find(" " .. word, 1, true) then rank = 5 break end end
            end
            found[#found + 1] = { id = ids[i], name = name, rank = rank * 2 + (listed and listed(ids[i]) and 0 or 1) }
        end
    end
    table.sort(found, function(a, b)
        if a.rank ~= b.rank then return a.rank < b.rank end
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    local out = {}
    for i = 1, math.min(#found, limit or 60) do out[i] = found[i].id end
    return out, #found, self.learning
end

-- The item with exactly this name, if there is one.
function S:Exact(text)
    local hits = self:Search(text, 1)
    return hits[1] and texts[at[hits[1]]] == plain(text) and hits[1] or nil
end

-- Names Rollsy doesn't have yet: first see which IDs the game knows, then ask for them a few
-- at a time, never during a fight.
function S:Learn()
    local saved = R.db.itemNames
    if self.learning or saved.done or not (C_Item.GetItemInfoInstant and C_Item.GetItemNameByID) then return end
    self.learning = true
    local waiting, asked, new = {}, 0, 0
    local function keep(id, ok)
        if not waiting[id] then return end
        waiting[id] = nil
        local name = ok and R.Str(C_Item.GetItemNameByID(id)) or false
        for _, junk in ipairs(JUNK) do if name and name:find(junk) then name = false end end
        saved.list[id] = name
        if name then add(id, name) new = new + 1 end
    end
    R:On(self, "ITEM_DATA_LOAD_RESULT", function(_, id, ok) keep(id, ok) end)
    local todo, from, next = {}, 1, 1
    local function finish()
        saved.done, self.learning = true, nil
        R:OffAll(self)
        R:Log("names", ("learned %d of %d names"):format(new, #todo))
        R:Send("SEARCH_READY")
    end
    local function ask()
        if InCombatLockdown() then return C_Timer.After(2, ask) end
        for i = next, math.min(next + ASK - 1, #todo) do
            waiting[todo[i]] = true
            C_Item.RequestLoadItemDataByID(todo[i])
        end
        next, asked = next + ASK, asked + 1
        if next > #todo then return C_Timer.After(5, finish) end
        if asked % 20 == 0 then R:Send("SEARCH_READY") end
        C_Timer.After(0.2, ask)
    end
    local function look()
        if InCombatLockdown() then return C_Timer.After(2, look) end
        for id = from, math.min(from + PER_STEP - 1, LAST) do
            if not at[id] and saved.list[id] == nil and C_Item.GetItemInfoInstant(id) then todo[#todo + 1] = id end
        end
        from = from + PER_STEP
        C_Timer.After(0.05, from > LAST and ask or look)
    end
    look()
end

function S:Start() end
