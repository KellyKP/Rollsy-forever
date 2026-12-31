-- Rollsy's small face on items from the wishlist, in the game's own loot window and its roll
-- windows. A picture on the corner of the item's icon and nothing else: it takes no clicks, and
-- nothing is written into the game's windows.
local _, R = ...
local M = { name = "LootMarks", marks = setmetatable({}, { __mode = "k" }) }
R.LootMarks = M
local SIZE = 20

local function wished(id)
    local wishlist = R:API("Wishlist")
    return id and wishlist and wishlist.State(id) ~= nil or false
end

-- host: the row or window the item is in. icon: its picture.
local function mark(host, icon, id)
    local m = M.marks[host]
    if not m then
        if not wished(id) then return end
        m = CreateFrame("Frame", nil, host)
        m:SetSize(SIZE, SIZE)
        m:EnableMouse(false)
        m.face = m:CreateTexture(nil, "OVERLAY")
        m.face:SetTexture(R.UI.asset .. "Face")
        m.face:SetAllPoints()
        M.marks[host] = m
    end
    m.id = id
    -- Top left: how many there are is written at the bottom right.
    m:ClearAllPoints()
    m:SetPoint("CENTER", icon, "TOPLEFT", 4, -4)
    m:SetFrameLevel(host:GetFrameLevel() + 10)
    m:SetShown(wished(id))
end

local function guard(fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then R:Error("LootMarks", err) end
    end
end

-- A line of the loot window. Lines are reused, so every one is looked at each time it is filled.
local function row(_, frame, data)
    if not frame.Item then return end
    local slot = data and data.slotIndex
    mark(frame, frame.Item, slot and R.ItemID(R.Str(GetLootSlotLink(slot))))
end

function M:Rolls()
    local rolls = R:Service("Rolls")
    for id, roll in pairs(rolls.active) do
        local frame = not roll.test and rolls:NativeFrame(id)
        if frame and frame.IconFrame then mark(frame, frame.IconFrame, R.ItemID(roll.link)) end
    end
end

R:Listen(M, "READY", function()
    if LootFrame and LootFrame.ScrollBox and ScrollUtil and ScrollUtil.AddInitializedFrameCallback then
        ScrollUtil.AddInitializedFrameCallback(LootFrame.ScrollBox, guard(row), M)
    end
end)
R:Listen(M, "ROLLS_MOVED", guard(M.Rolls))
R:Listen(M, "WISHLIST_CHANGED", function() for _, m in pairs(M.marks) do m:SetShown(wished(m.id)) end M:Rolls() end)
