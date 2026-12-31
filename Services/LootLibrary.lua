-- Read access to the loot tables: places, their bosses, and item search.
local _, R = ...
local S = R:RegisterService("LootLibrary", { requires = { "ItemInformation", "ItemNames" } })

function S:Place(id) return id and R.LootTables[id] end

-- { { id, name, kind, minLevel, maxLevel, size }, ... } in level order
function S:Places(kind)
    self.sorted = self.sorted or {}
    if not self.sorted[kind] then
        local list = {}
        for id, t in pairs(R.LootTables) do
            if t.kind == kind then list[#list + 1] = { id = id, name = t.name, kind = kind, minLevel = t.minLevel, maxLevel = t.maxLevel, size = t.size } end
        end
        table.sort(list, function(a, b)
            if (a.size or 0) ~= (b.size or 0) then return (a.size or 0) < (b.size or 0) end
            if a.minLevel ~= b.minLevel then return a.minLevel < b.minLevel end
            if a.maxLevel ~= b.maxLevel then return a.maxLevel < b.maxLevel end
            return a.name < b.name
        end)
        self.sorted[kind] = list
    end
    return self.sorted[kind]
end

local function index(self)
    if self.sources then return end
    self.sources, self.ids, self.recipes = {}, {}, {}
    local function add(id, place, boss)
        if not self.sources[id] then self.sources[id] = {} self.ids[#self.ids + 1] = id end
        table.insert(self.sources[id], { place = place, boss = boss })
    end
    for _, kind in ipairs({ "dungeon", "raid" }) do
        for _, p in ipairs(self:Places(kind)) do
            local t = R.LootTables[p.id]
            for _, b in ipairs(t.bosses) do
                for _, id in ipairs(b.gear or {}) do add(id, p.id, b.name) end
                for _, id in ipairs(b.recipes or {}) do
                    if not self.sources[id] then self.recipes[#self.recipes + 1] = id end
                    add(id, p.id, b.name)
                end
            end
            for _, id in ipairs(t.trash or {}) do add(id, p.id, "Trash") end
        end
    end
end

-- Where an item drops, preferring the given place. Returns placeID, boss name.
function S:Source(itemID, prefer)
    index(self)
    local list = self.sources[itemID]
    if not list then return nil end
    for _, s in ipairs(list) do if s.place == prefer then return s.place, s.boss end end
    return list[1].place, list[1].boss
end

function S:Recipes() index(self) return self.recipes end

-- In words: "Place, Boss", or the place that suits the level and how many more there are.
function S:Where(itemID, level)
    index(self)
    local seen, places, bosses = {}, {}, {}
    for _, s in ipairs(self.sources[itemID] or {}) do
        bosses[#bosses + 1] = s.boss
        if not seen[s.place] then seen[s.place] = true places[#places + 1] = self:Place(s.place) end
    end
    if #places == 0 then return "" end
    local best = places[1]
    for _, p in ipairs(places) do
        if level >= p.minLevel and level <= p.maxLevel then best = p break end
    end
    if #places == 1 then return best.name .. (#bosses == 1 and ", " .. bosses[1] or "") end
    return ("%s and %d more"):format(best.name, #places - 1)
end

-- Any item in the game by name, with drops from these lists first among equals.
-- Returns the IDs, how many match, and whether Rollsy is still learning names.
function S:Search(text, limit)
    index(self)
    return R:Service("ItemNames"):Search(text, limit, function(id) return self.sources[id] ~= nil end)
end

-- What to show when a search finds nothing, or more than fits.
function S:SearchText(count, shown, learning)
    if count == 0 then return learning and "No match yet. Rollsy is still asking the game for the newest items..." or "No item has that name. You can also shift-click an item, or type its ID." end
    if count > shown then return ("Showing %d of %d matches. Type more to narrow it down."):format(shown, count) end
end

function S:Start() end
