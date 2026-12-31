-- Loot pop-ups: a short list on the screen of what the player just picked up, how many, and
-- what it is worth. Items from the wishlist stand out and show how many are in the bags, so the
-- wishlist works as a farming list. Drawing only: Rollsy doesn't loot anything.
local _, R = ...
local F = R:RegisterSocket("LootFeed", { services = { "Earnings", "ItemInformation" }, optional = { "Wishlist" } })
local WIDTH, ROW, MOST = 330, 34, 6
local STAY, STAY_WISHED, FADE = 4, 7, 0.5 -- seconds
local COIN = 133784
local holder
local rows, spare = {}, {} -- newest first

local function wished(id)
    local wishlist = R:API("Wishlist")
    return id and wishlist and wishlist.State(id) ~= nil or false
end

-- Where it starts until the player moves it: halfway between the character in the middle of the
-- screen and the quest log on the right, whatever the size of the screen.
local CHARACTER, QUESTS = 110, 270 -- half the character's room, and the width of the quest log
local function between()
    local half = (R.Num(UIParent:GetWidth()) or 0) / 2
    if half <= 0 then half = 800 end
    return math.max(CHARACTER + WIDTH / 2, (CHARACTER + half - QUESTS) / 2)
end

local function create()
    local UI, C = R.UI, R.UI.color
    local f = CreateFrame("Frame", nil, UIParent)
    f:SetSize(WIDTH, ROW * MOST) -- always the whole list, so it stays put when there is little in it
    f:SetFrameStrata("MEDIUM")
    -- The handle: blue, as in the game's Edit Mode, over all the room the list can take.
    f.handle = CreateFrame("Frame", nil, f)
    f.handle:SetAllPoints()
    for i, c in ipairs({ { 0.35, 0.65, 1, 0.9 }, { 0.05, 0.16, 0.32, 0.85 } }) do
        local t = f.handle:CreateTexture(nil, "BACKGROUND", nil, i)
        t:SetPoint("TOPLEFT", i - 1, 1 - i) t:SetPoint("BOTTOMRIGHT", 1 - i, i - 1)
        t:SetColorTexture(c[1], c[2], c[3], c[4])
    end
    local title = UI.Text(f.handle, "title", 17, nil, "CENTER")
    title:SetPoint("CENTER", 0, 11)
    title:SetText("Rollsy loot pop-ups")
    local hint = UI.Text(f.handle, "body", 13, C.cream, "CENTER")
    hint:SetPoint("CENTER", 0, -11)
    hint:SetText("Drag to move. Right-click to put it back.")
    f.handle:Hide()
    f.locked = true
    UI.Movable(f, "lootFeed", "CENTER", between(), 40)
    f:SetScript("OnMouseUp", function(self, button)
        if button ~= "RightButton" or self.locked then return end
        R.db.positions.lootFeed = nil
        self:Restore()
    end)
    f:EnableMouse(false)
    return f
end

local function setHandle(on)
    if not on and not holder then return end
    holder = holder or create()
    holder.locked = not on
    holder:EnableMouse(on)
    holder:SetFrameStrata(on and "HIGH" or "MEDIUM")
    holder.handle:SetShown(on)
end

local function createRow()
    local UI, C = R.UI, R.UI.color
    local r = CreateFrame("Frame", nil, holder)
    r:SetSize(WIDTH, ROW - 4)
    local shade = r:CreateTexture(nil, "BACKGROUND")
    shade:SetAllPoints()
    shade:SetColorTexture(0, 0, 0, 0.55)
    r.mark = r:CreateTexture(nil, "BORDER") -- gold, for the wishlist
    r.mark:SetAllPoints()
    r.mark:SetColorTexture(1, 0.78, 0.25, 0.16)
    r.edge = r:CreateTexture(nil, "ARTWORK")
    r.edge:SetPoint("TOPLEFT") r.edge:SetPoint("BOTTOMLEFT")
    r.edge:SetWidth(3)
    r.edge:SetColorTexture(unpack(C.title))
    r.icon = UI.Icon(r, 24)
    r.icon:SetPoint("LEFT", 7, 0)
    r.worth = UI.Text(r, "body", 12.5, C.cream, "RIGHT")
    r.worth:SetPoint("RIGHT", -8, 0)
    r.bags = UI.Text(r, "body", 12.5, C.title, "RIGHT")
    r.bags:SetPoint("RIGHT", r.worth, "LEFT", -8, 0)
    r.name = UI.Text(r, "bold", 14)
    r.name:SetPoint("LEFT", 38, 0)
    r.name:SetPoint("RIGHT", r.bags, "LEFT", -8, 0)
    return r
end

local function paint(r)
    local UI, E = R.UI, R:Service("Earnings")
    r.mark:SetShown(r.wish) r.edge:SetShown(r.wish)
    if r.key == "money" then
        r.icon:SetItem(COIN, 1)
        r.name:SetText(E:Text(r.count))
        r.name:SetTextColor(1, 1, 1)
        r.worth:SetText("") r.bags:SetText("")
        return
    end
    local info = r.info
    r.icon:SetItem(info.icon, info.quality)
    r.name:SetText(r.count > 1 and ("%s x%d"):format(info.name, r.count) or info.name)
    r.name:SetTextColor(UI.QualityColor(info.quality))
    local worth = E:Worth(info) * r.count
    r.worth:SetText(worth > 0 and E:Text(worth) or "")
    local bags = r.wish and E:InBags(info.id) or 0
    r.bags:SetText(bags > 0 and bags .. " in bags" or "")
end

local function drop(i)
    local r = table.remove(rows, i)
    R.UI.StopSparkle(r)
    r:Hide()
    r.info, r.key = nil, nil
    spare[#spare + 1] = r
end

local function update(_, elapsed)
    for i = #rows, 1, -1 do
        local r = rows[i]
        r.left = r.left - elapsed
        if r.left <= 0 then drop(i) else r:SetAlpha(math.min(1, r.left / FADE)) end
    end
    if #rows == 0 then return holder:SetScript("OnUpdate", nil) end
    local jump = R:Get("animation") == "Off"
    for i, r in ipairs(rows) do
        local goal = -(i - 1) * ROW
        r.y = (jump or not r.y or math.abs(goal - r.y) < 0.5) and goal or r.y + (goal - r.y) * math.min(1, elapsed * 14)
        r:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, r.y)
    end
end

-- The same thing again adds to its line instead of making a new one.
local function add(key, count, info)
    holder = holder or create()
    local r
    for _, old in ipairs(rows) do if old.key == key then r = old end end
    if not r then
        if #rows >= MOST then
            -- Make room, but keep wishlist items if anything else can go.
            local out = #rows
            for i = #rows, 1, -1 do if not rows[i].wish then out = i break end end
            drop(out)
        end
        r = table.remove(spare) or createRow()
        r.key, r.count, r.info, r.wish, r.y = key, 0, info, wished(info and info.id), nil
        table.insert(rows, 1, r)
        r:Show()
        if r.wish then R.UI.Sparkle(r, { sparks = 6 }) end
    end
    r.count = r.count + count
    r.left = (r.wish and STAY_WISHED or STAY) + FADE
    paint(r)
    update(nil, 0)
    holder:SetScript("OnUpdate", update)
end

function F:Item(link, count)
    local mode = R:Get("lootFeed")
    if mode == "OFF" or mode ~= "ALL" and not wished(R.ItemID(link)) then return end
    R:Service("ItemInformation"):Get(link, function(info) if info then add(link, count, info) end end)
end

function F:Money(amount)
    if R:Get("lootFeed") == "ALL" then add("money", amount) end
end

-- The game's Edit Mode shows the handle too. It tells everyone who asks when it opens and closes.
function F:Initialize()
    if not (EventRegistry and EventRegistry.RegisterCallback) then return end
    EventRegistry:RegisterCallback("EditMode.Enter", function() if R:Get("lootFeed") ~= "OFF" then setHandle(true) end end, self)
    EventRegistry:RegisterCallback("EditMode.Exit", function() setHandle(false) end, self)
end

function F:Enable()
    R:Listen(self, "LOOTED", function(_, link, count) self:Item(link, count) end)
    R:Listen(self, "MONEY_LOOTED", function(_, amount) self:Money(amount) end)
    -- The bags change a moment after the message.
    R:On(self, "BAG_UPDATE_DELAYED", function()
        for _, r in ipairs(rows) do if r.wish then paint(r) end end
        if #R.char.wishlist > 0 then R.Window:Refresh("wishlist") end
    end)
    R:Listen(self, "SETTING_CHANGED", function(_, key)
        if key == "lootFeed" and R:Get("lootFeed") ~= "ALL" then for i = #rows, 1, -1 do drop(i) end end
    end)
end

F.api = {
    -- Shows where the list starts, to drag it; press again to lock it in place.
    ToggleMover = function()
        local on = not holder or holder.locked
        setHandle(on)
        return on
    end,
    Rows = function() return rows end,
}
