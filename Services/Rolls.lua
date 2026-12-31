-- Active loot rolls, and where their native windows are. Never touches Blizzard's frames;
-- Rollsy panels only anchor to them.
local _, R = ...
local S = R:RegisterService("Rolls", { requires = { "ItemInformation" } })

S.active = {}

function S:Add(rollID, duration, test)
    if self.active[rollID] then return end
    local roll = { id = rollID, duration = duration, test = test }
    if test then
        for k, v in pairs(test) do roll[k] = v end
    else
        local _, name, _, quality, bop, canNeed, canGreed, _, _, _, _, _, canTransmog = GetLootRollItemInfo(rollID)
        if not R.Str(name) then return end
        roll.name, roll.quality, roll.bop = name, R.Num(quality), R.Bool(bop)
        roll.canNeed, roll.canGreed, roll.canTransmog = R.Bool(canNeed), R.Bool(canGreed), R.Bool(canTransmog)
        roll.link = R.Str(GetLootRollItemLink(rollID))
    end
    self.active[rollID] = roll
    R:Log("roll", ("started %s %s need=%s greed=%s"):format(tostring(rollID), tostring(roll.name), tostring(roll.canNeed), tostring(roll.canGreed)))
    R:Send("ROLL_STARTED", roll)
end

function S:Remove(rollID)
    local roll = self.active[rollID]
    if not roll then return end
    self.active[rollID] = nil
    roll.ended = true
    R:Log("roll", "ended " .. tostring(rollID))
    R:Send("ROLL_ENDED", roll)
end

function S:IsOpen(rollID)
    local roll = self.active[rollID]
    if not roll or roll.ended then return false end
    if roll.test then return true end
    return (R.Num(GetLootRollTimeLeft(rollID)) or 0) > 0
end

function S:NativeFrame(rollID)
    local roll = self.active[rollID]
    if roll and roll.frame then return roll.frame end
    for i = 1, 4 do
        local frame = _G["GroupLootFrame" .. i]
        if frame and frame:IsShown() and R.Num(frame.rollID) == rollID then return frame end
    end
end

-- The client opens its window in the same event, in no fixed order, and may hold a fifth
-- roll back until a window is free. So panels are placed on the next frame.
function S:Relayout()
    if self.pending then return end
    self.pending = true
    C_Timer.After(0, function()
        self.pending = nil
        R:Send("ROLLS_MOVED")
    end)
end

function S:Start()
    R:On(self, "START_LOOT_ROLL", function(_, rollID, duration)
        self:Add(rollID, duration)
        self:Relayout()
    end)
    R:On(self, "CANCEL_LOOT_ROLL", function(_, rollID) self:Remove(rollID) self:Relayout() end)
    R:On(self, "CANCEL_ALL_LOOT_ROLLS", function()
        for id, roll in pairs(self.active) do if not roll.test then self:Remove(id) end end
    end)
    if type(GroupLootContainer_AddFrame) == "function" then
        hooksecurefunc("GroupLootContainer_AddFrame", function() self:Relayout() end)
    end
    -- Rolls that were already open before a /reload.
    if GetActiveLootRollIDs then
        for _, id in ipairs(GetActiveLootRollIDs() or {}) do self:Add(id) end
        self:Relayout()
    end
end
