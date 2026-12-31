-- Group members by name. Rebuilt only when the roster changes.
local _, R = ...
local S = R:RegisterService("Roster", { requires = { "Character" } })

S.members, S.order = {}, {}

function S:Refresh()
    local old, members, order = self.members, {}, {}
    local n = GetNumGroupMembers() or 0
    local raid = IsInRaid()
    for i = 1, raid and n or math.max(n - 1, 0) do
        local unit = (raid and "raid" or "party") .. i
        local name = R.ShortName((UnitName(unit)))
        local _, class = UnitClass(unit)
        class = R.Str(class)
        if name and name ~= UNKNOWNOBJECT and name ~= R:Service("Character").playerName then
            -- Keep what we knew when the client hides a class behind a secret value.
            members[name] = { name = name, unit = unit, class = class or (old[name] and old[name].class), online = R.Bool(UnitIsConnected(unit)) }
            order[#order + 1] = name
        end
    end
    -- Names can be secret inside instances. Then the last readable roster stands.
    if n > 1 and #order == 0 and next(old) then return end
    self.members, self.order = members, order
    local joined
    for name in pairs(members) do if not old[name] then joined = true end end
    R:Send("ROSTER_CHANGED", joined)
end

function S:Has(name) return self.members[name] ~= nil end

function S:Describe()
    local out = {}
    for _, name in ipairs(self.order) do out[#out + 1] = name .. " (" .. tostring(self.members[name].class) .. ")" end
    return "group: " .. (#out > 0 and table.concat(out, ", ") or "solo")
end

function S:Start()
    self:Refresh()
    R:On(self, "GROUP_ROSTER_UPDATE", function()
        if self.pending then return end
        self.pending = true
        C_Timer.After(0.3, function() self.pending = nil self:Refresh() end)
    end)
end
