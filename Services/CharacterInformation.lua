-- Who the player is: class, specialization, equipped gear.
local _, R = ...
local S = R:RegisterService("Character", { requires = { "ItemInformation" } })

S.gear = {}

-- Forever has one "specialization" per class, named after the class. What players call a
-- spec is a talent tree, and those are node groups inside the talent config. This reads them
-- the way the game's own talent window does. Returns { { name, icon, points }, ... } or nil.
local function readTrees()
    local info, traits = C_SpecializationInfo, C_Traits
    if not (info and info.GetCombatConfigIDForSpecGroup and traits and traits.GetGroupDisplayInfoByTreeID and traits.GetGroupCurrencyInfo) then return nil end
    local configID = info.GetCombatConfigIDForSpecGroup(info.GetActiveSpecGroup() or 1)
    local config = configID and traits.GetConfigInfo(configID)
    local treeID = config and config.treeIDs and config.treeIDs[1]
    local shown = treeID and traits.GetGroupDisplayInfoByTreeID(treeID)
    if not shown or #shown == 0 then return nil end
    local ids, points, out = {}, {}, {}
    for i, d in ipairs(shown) do ids[i] = d.groupID end
    for _, g in ipairs(traits.GetGroupCurrencyInfo(configID, ids) or {}) do
        local currency = g.currencyInfos and g.currencyInfos[1]
        points[g.traitNodeGroupID] = currency and R.Num(currency.spent) or 0
    end
    for _, d in ipairs(shown) do
        out[#out + 1] = { name = R.Str(d.displayName), icon = d.icon, points = points[d.groupID] or 0, order = R.Num(d.orderIndex) or 0 }
    end
    table.sort(out, function(x, y) return x.order < y.order end)
    return out
end

-- The tree with the most points is the spec. The player's own choice in settings always wins.
function S:ReadSpecs()
    local _, class = UnitClass("player")
    self.class = R.Str(class) or self.class
    self.level = R.Num(UnitLevel("player")) or self.level or 1
    self.playerName = R.Str((UnitName("player"))) or self.playerName
    self.specs = {}
    local names, index = R.Profiles.names[self.class] or {}, {}
    for i, name in ipairs(names) do
        self.specs[i] = { index = i, name = name, points = 0 }
        index[name] = i
    end
    local trees, matched = readTrees() or {}, 0
    for _, t in ipairs(trees) do if index[t.name] then matched = matched + 1 end end
    local best, most = nil, 0
    for position, t in ipairs(trees) do
        -- In other languages the names differ, so go by the order of the trees.
        local i = matched == #trees and index[t.name] or position
        if self.specs[i] then
            self.specs[i] = { index = i, name = t.name or names[i], icon = t.icon, points = t.points }
            if t.points > most then best, most = i, t.points end
        end
    end
    self.detected = best
    self:Apply()
end

-- What Detect found, for the settings page.
function S:DetectText()
    local d = self.detected and self.specs[self.detected]
    if not d then return "No talent points found yet. Choose one below." end
    return ("Detect found %s (%d %s)"):format(d.name, d.points, d.points == 1 and "point" or "points")
end

-- Up to 0.3.0 every character had a single spec named after its class. Forget that choice,
-- and give each tree the weapon preferences that were saved under it.
local function copy(t)
    if type(t) ~= "table" then return t end
    local out = {}
    for k, v in pairs(t) do out[k] = copy(v) end
    return out
end
local function upgrade()
    if R.char.treeSpecs then return end
    R.char.treeSpecs, R.char.spec = true, nil
    for i = 2, 3 do
        if R.char.weapons[i] == nil then R.char.weapons[i] = copy(R.char.weapons[1]) end
    end
end

function S:Apply()
    local chosen = R:Get("spec")
    local index = type(chosen) == "number" and self.specs[chosen] and chosen or self.detected
    if index ~= self.spec then
        self.spec = index
        R:Send("CHARACTER_CHANGED")
    end
end

function S:SpecName(index)
    index = index or self.spec
    return index and self.specs[index] and self.specs[index].name
end

function S:Equipped(slot)
    if self.gear[slot] == nil then self.gear[slot] = R.Str(GetInventoryItemLink("player", slot)) or false end
    return self.gear[slot] or nil
end

function S:Describe()
    local points = {}
    for i, t in ipairs(self.specs or {}) do points[i] = t.name .. " " .. t.points end
    return ("character: %s level %s, spec %s (detected %s, chosen %s), trees: %s"):format(tostring(self.class), tostring(self.level),
        tostring(self:SpecName()), tostring(self.detected), tostring(R:Get("spec")), table.concat(points, ", "))
end

function S:Start()
    upgrade()
    self:ReadSpecs()
    local reread = function() self:ReadSpecs() end
    R:On(self, "PLAYER_TALENT_UPDATE", reread)
    R:On(self, "ACTIVE_TALENT_GROUP_CHANGED", reread)
    R:On(self, "TRAIT_CONFIG_UPDATED", reread)
    R:On(self, "TRAIT_CONFIG_LIST_UPDATED", reread)
    R:On(self, "PLAYER_ENTERING_WORLD", reread) -- talents may not be ready at login
    R:On(self, "PLAYER_LEVEL_UP", function(_, level) self.level = level end)
    R:On(self, "PLAYER_EQUIPMENT_CHANGED", function(_, slot)
        self.gear[slot] = nil
        R:Send("CHARACTER_CHANGED")
    end)
    R:Listen(self, "SETTING_CHANGED", function(_, key) if key == "spec" then self:Apply() end end)
end
