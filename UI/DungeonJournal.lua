-- A Rollsy button on the items of the DungeonJournal addon (ForeverDungeonJournal), when it is
-- installed: Rollsy's advice for the player, and under it a red "Wishlist" button like that
-- addon's own. Small rows only have room for Rollsy's face, on the corner of the item's icon.
--
-- That addon's files are never touched. It calls UpdateFavouriteIndicator for every item row it
-- draws; Rollsy listens in on that and puts its own button on the row. Its right-click menu
-- (Y on a controller) gets a Rollsy line below it, which its controller support can reach.
local _, R = ...
local UI, C = R.UI, R.UI.color
local J = { name = "DungeonJournal", buttons = {}, moved = {} }
R.DungeonJournal = J

local WORD = { NEED = "Need", GREED = "Greed", PASS = "Pass", REVIEW = "Review" }
local WIDTH, HEIGHT, SMALL = 92, 41, 18
local journal, line

local function wished(id)
    local list = R:API("Wishlist")
    return list and list.State(id) or nil
end

local function toggle(id)
    local list = R:API("Wishlist")
    if not list or not id then return end
    if wished(id) then list.Set(id, nil) else list.Add(id) end
end

-- What Rollsy thinks of the item itself, whatever is planned or wished for.
local function advice(id)
    local api = R:API("Advisor")
    return api and api.Judge(id) or nil
end

local function tip(b, owner)
    local result, on = advice(b.id), wished(b.id)
    local lines = { { "Rollsy", nil, C.title } }
    if result and not result.wait then
        lines[2] = { WORD[result.action] .. ": " .. result.reason, nil, C[result.action] or C.cream }
    end
    lines[#lines + 1] = { on and ("On your wishlist (%s). Click to take it off."):format(WORD[on]) or "Click to add it to your wishlist." }
    UI.ShowTip(owner, lines)
end

-- Red to add; grey once it's on the list, like the page that is open in that addon.
local function paint(b)
    local on = wished(b.id)
    b.tiny:SetAlpha(on and 1 or 0.7)
    b.ring:SetShown(on ~= nil)
    if b.small then return end
    local result = advice(b.id)
    local ready = result and not result.wait
    b.word:SetText(ready and WORD[result.action] or "...")
    b.word:SetTextColor(unpack(ready and C[result.action] or C.cream))
    b.face:ClearAllPoints()
    b.face:SetPoint("TOPLEFT", (WIDTH - 20 - b.word:GetStringWidth()) / 2, 0)
    b.press.sound = on and "off" or "click"
    b.press:SetKind(on and "plain" or "primary")
    b.press:SetLabel(on and "Wishlisted" or "Wishlist")
end

-- How far from the row's right edge its own things end: up to two columns of creature
-- portraits, or the favourite star.
local function taken(row)
    local columns = R.Num(row.fdjMobSpan) or 0
    local shown = 0
    for _, m in ipairs(type(row.fdjMobButtons) == "table" and row.fdjMobButtons or {}) do if m:IsShown() then shown = shown + 1 end end
    if shown == 0 then columns = 0 end
    return columns > 0 and 14 + columns * 38 or 10, columns > 0
end

-- Where the row's own text ends: before Rollsy's button, or where it was.
local function room(row, inset)
    row.name:SetPoint("RIGHT", row, "RIGHT", -inset, 0)
    row.slot:SetPoint("RIGHT", row, "RIGHT", -inset, 0)
end

local function place(row, b)
    local edge, portraits = taken(row)
    local right = portraits and edge or 28
    local wide = row.name and row.slot and row:GetHeight() >= HEIGHT + 2 and row:GetWidth() - right - WIDTH >= 190
    b:ClearAllPoints()
    b.face:SetShown(wide or false) b.word:SetShown(wide or false) b.press:SetShown(wide or false)
    b.tiny:SetShown(not wide)
    if wide then
        b:SetSize(WIDTH, HEIGHT)
        b:SetPoint("RIGHT", row, "RIGHT", -right, 0)
        room(row, right + WIDTH + 6)
    else
        b:SetSize(SMALL, SMALL)
        if row.icon then b:SetPoint("CENTER", row.icon, "BOTTOMRIGHT", -3, 4) else b:SetPoint("LEFT", row, "LEFT", 2, 0) end
        if b.small == false then room(row, edge) end
    end
    b.small = not wide
end

local function create(row)
    local b = CreateFrame("Frame", nil, row)
    b:SetFrameLevel(row:GetFrameLevel() + 8)
    b.face = b:CreateTexture(nil, "ARTWORK")
    b.face:SetTexture(UI.asset .. "Face")
    b.face:SetSize(16, 16)
    b.word = UI.Text(b, "bold", 13)
    b.word:SetPoint("LEFT", b.face, "RIGHT", 4, 0)
    b.press = UI.Button(b, "Wishlist", "primary", function(self) toggle(b.id) tip(b, self) end, WIDTH)
    b.press:SetHeight(23)
    b.press:SetPoint("BOTTOM")
    b.press:HookScript("OnEnter", function(self) tip(b, self) end)
    b.press:HookScript("OnLeave", UI.HideTip)

    b.tiny = CreateFrame("Button", nil, b)
    b.tiny:SetAllPoints()
    local face = b.tiny:CreateTexture(nil, "ARTWORK")
    face:SetTexture(UI.asset .. "Face")
    face:SetAllPoints()
    b.ring = b.tiny:CreateTexture(nil, "OVERLAY") -- a gold line when it's on the list
    b.ring:SetPoint("BOTTOMLEFT", 1, -2) b.ring:SetPoint("BOTTOMRIGHT", -1, -2)
    b.ring:SetHeight(2)
    b.ring:SetColorTexture(unpack(C.title))
    b.tiny:SetScript("OnClick", function(self) UI.Sound(wished(b.id) and "off" or "click") toggle(b.id) tip(b, self) end)
    b.tiny:SetScript("OnEnter", function(self) tip(b, self) end)
    b.tiny:SetScript("OnLeave", UI.HideTip)

    -- Rows are reused for things that aren't items, without a word to Rollsy.
    b.since = 0
    b:SetScript("OnUpdate", function(self, elapsed)
        self.since = self.since + elapsed
        if self.since < 0.2 then return end
        self.since = 0
        if row.fdjFavouriteItemID ~= self.id then self:Hide() end
    end)
    J.buttons[row] = b
    return b
end

function J:Row(row, itemID)
    local id, b = tonumber(itemID), row and self.buttons[row]
    if not row or not row.CreateTexture then return end
    if not id or id <= 0 or not R:Get("journal") then
        if b and b:IsShown() then b:Hide() if not b.small then room(row, (taken(row))) end end
        return
    end
    b = b or create(row)
    b.id, b.since = id, 0
    b:Show()
    self.moved[row] = b
    if self.placing then return end
    -- The row isn't finished yet when this runs, so look at it once it is.
    self.placing = true
    C_Timer.After(0, function()
        self.placing = nil
        local rows = self.moved
        self.moved = {}
        for r, button in pairs(rows) do if button:IsShown() then place(r, button) paint(button) end end
    end)
end

-- Below that addon's own right-click menu.
function J:Menu(item)
    local menu = journal.favouriteContextMenu
    local id = type(item) == "table" and tonumber(item[1])
    if not menu or not menu:IsShown() or not id or id <= 0 or not R:Get("journal") then
        if line then line:Hide() end
        return
    end
    if not line then
        line = CreateFrame("Button", nil, menu)
        line:SetPoint("TOPLEFT", menu, "BOTTOMLEFT", 0, -1)
        line:SetPoint("TOPRIGHT", menu, "BOTTOMRIGHT", 0, -1)
        line:SetHeight(30)
        UI.Skin(line, C.ink, C.line)
        line.face = line:CreateTexture(nil, "ARTWORK")
        line.face:SetTexture(UI.asset .. "Face")
        line.face:SetSize(18, 18)
        line.face:SetPoint("LEFT", 8, 0)
        line.text = UI.Text(line, "body", 13.5)
        line.text:SetPoint("LEFT", 31, 0)
        local light = line:CreateTexture(nil, "HIGHLIGHT")
        light:SetAllPoints()
        light:SetColorTexture(1, 0.8, 0.3, 0.16)
        line:SetScript("OnClick", function(self)
            UI.Sound("click")
            toggle(self.id)
            if journal.HideItemFavouriteMenu then journal.HideItemFavouriteMenu() else menu:Hide() end
        end)
        J.line = line
    end
    line.id = id
    line.text:SetText(wished(id) and "Remove from wishlist" or "Add to wishlist")
    line:Show()
end

-- Many things can change at once, so repaint once for all of them.
function J:Refresh()
    if self.waiting or not journal then return end
    self.waiting = true
    C_Timer.After(0.1, function()
        self.waiting = nil
        for _, b in pairs(self.buttons) do if b:IsVisible() and b.small ~= nil then paint(b) end end
    end)
end

function J:Found() return journal ~= nil end

function J:CanOpen() return journal ~= nil and R:Get("journal") and type(ForeverDungeonJournal_Toggle) == "function" end

function J:Open()
    if not self:CanOpen() then return end
    local window = journal.frame or ForeverDungeonJournalFrame
    if R.Window.frame then R.Window.frame:Hide() end
    if window and window:IsShown() then window:Raise() else ForeverDungeonJournal_Toggle() end
end

function J:Attach()
    if journal then return end
    local found = ForeverDungeonJournal_NS
    if type(found) ~= "table" or type(found.UpdateFavouriteIndicator) ~= "function" then return end
    journal = found
    hooksecurefunc(found, "UpdateFavouriteIndicator", function(row, id)
        local ok, err = pcall(J.Row, J, row, id)
        if not ok then R:Error("DungeonJournal", err) end
    end)
    if type(found.ShowItemFavouriteMenu) == "function" then
        hooksecurefunc(found, "ShowItemFavouriteMenu", function(_, item)
            local ok, err = pcall(J.Menu, J, item)
            if not ok then R:Error("DungeonJournal", err) end
        end)
    end
    R:Log("journal", "Dungeon Journal found")
end

R:Listen(J, "READY", J.Attach)
R:On(J, "ADDON_LOADED", function() if R.booted then J:Attach() end end)
for _, m in ipairs({ "WISHLIST_CHANGED", "ITEM_LOADED", "CHARACTER_CHANGED", "WEAPONS_CHANGED" }) do R:Listen(J, m, J.Refresh) end
R:Listen(J, "SETTING_CHANGED", function(_, key)
    if key ~= "journal" then return end
    for row, b in pairs(J.buttons) do
        if not R:Get("journal") then J:Row(row) elseif row.fdjFavouriteItemID == b.id then J:Row(row, b.id) end
    end
end)
