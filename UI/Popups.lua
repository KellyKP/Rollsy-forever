-- Rollsy's own menu, tooltip and Escape key.
--
-- Rollsy never opens, reuses or writes to the game's own windows. When an addon opens a
-- Blizzard menu, everything that menu then does counts as the addon's doing, and the game
-- blocks it ("only available to the Blizzard UI"). So: no MenuUtil, no GameTooltip, no
-- UIFrameFade, no UISpecialFrames and no Blizzard templates anywhere in this addon.
local _, R = ...
local UI, C = R.UI, R.UI.color

-- Escape ------------------------------------------------------------------------------
-- Every key is passed on to the game except the Escape that closes a Rollsy window. The
-- game does not allow changing that in combat, so in combat the Escape is passed on too.
local waiting = {}
local function arm(frame)
    if InCombatLockdown() then
        frame:EnableKeyboard(false) -- otherwise it could swallow movement keys
        waiting[frame] = true
    else
        waiting[frame] = nil
        frame:SetPropagateKeyboardInput(true)
        frame:EnableKeyboard(true)
    end
end

function UI.CloseOnEscape(frame)
    frame:SetScript("OnKeyDown", function(self, key)
        if key ~= "ESCAPE" then return end
        if not InCombatLockdown() then
            self:SetPropagateKeyboardInput(false)
            C_Timer.After(0, function() arm(self) end)
        end
        self:Hide()
    end)
    arm(frame)
end

R:On({ name = "Escape" }, "PLAYER_REGEN_ENABLED", function()
    local list = {}
    for frame in pairs(waiting) do list[#list + 1] = frame end
    for _, frame in ipairs(list) do arm(frame) end
end)

-- Tooltip -----------------------------------------------------------------------------
local tip
local TIP_WIDTH, PAD = 300, 10

local function createTip()
    tip = CreateFrame("Frame", nil, UIParent)
    tip:SetFrameStrata("TOOLTIP")
    tip:SetClampedToScreen(true)
    tip:EnableMouse(false)
    UI.Skin(tip, C.ink, C.line)
    tip.lines = {}
    tip:Hide()
    tip:SetScript("OnUpdate", function(self)
        if not self.owner or not self.owner:IsVisible() then UI.HideTip() end
    end)
end

-- lines = { { left, right, color, rightColor }, ... }; side is "RIGHT" or "BOTTOM".
function UI.ShowTip(owner, lines, side)
    if not tip then createTip() end
    if #lines == 0 then return UI.HideTip() end
    local width, y = 0, -PAD
    for i, line in ipairs(lines) do
        local row = tip.lines[i]
        if not row then
            row = { left = UI.Text(tip, "body", 13), right = UI.Text(tip, "body", 13, nil, "RIGHT") }
            row.left:SetWordWrap(true)
            tip.lines[i] = row
        end
        row.left:SetWidth(0)
        row.left:SetText(line[1] or "")
        row.right:SetText(line[2] or "")
        row.left:SetTextColor(unpack(line[3] or C.cream))
        row.right:SetTextColor(unpack(line[4] or line[3] or C.cream))
        local right = row.right:GetStringWidth()
        local room = TIP_WIDTH - (right > 0 and right + 16 or 0)
        local left = math.min(row.left:GetStringWidth() + 1, room)
        row.left:SetWidth(left)
        width = math.max(width, left + (right > 0 and right + 16 or 0))
        row.left:ClearAllPoints() row.right:ClearAllPoints()
        row.left:SetPoint("TOPLEFT", PAD, y)
        row.right:SetPoint("TOPRIGHT", -PAD, y)
        row.left:Show() row.right:Show()
        y = y - math.max(14, row.left:GetStringHeight()) - 2
    end
    for i = #lines + 1, #tip.lines do tip.lines[i].left:Hide() tip.lines[i].right:Hide() end
    tip:SetSize(width + PAD * 2, -y + PAD - 2)
    tip.owner = owner
    tip:ClearAllPoints()
    if side == "BOTTOM" then tip:SetPoint("TOP", owner, "BOTTOM", 0, -4) else tip:SetPoint("LEFT", owner, "RIGHT", 6, 0) end
    tip:Show()
end

function UI.HideTip()
    if tip then tip.owner, tip.item = nil, nil tip:Hide() end
end

function UI.Tooltip(frame, title, text)
    local show = function(self) UI.ShowTip(self, { { title, nil, C.title }, text and { text } or nil }) end
    frame.padTip = show
    frame:HookScript("OnEnter", show)
    frame:HookScript("OnLeave", UI.HideTip)
end

local function color(c)
    local r, g, b = c and R.Num(c.r), c and R.Num(c.g), c and R.Num(c.b)
    return r and g and b and { r, g, b } or nil
end

-- The game supplies an item's tooltip as plain text lines; Rollsy draws them itself.
local function showItem(owner, link)
    local api, data = C_TooltipInfo, nil
    if type(link) == "number" then data = api and api.GetItemByID and api.GetItemByID(link) else data = api and api.GetHyperlink and api.GetHyperlink(link) end
    local lines = {}
    for _, l in ipairs(data and data.lines or {}) do
        local left, right = R.Str(l.leftText), R.Str(l.rightText)
        if (left and left ~= "") or (right and right ~= "") then
            lines[#lines + 1] = { left, right, color(l.leftColor), color(l.rightColor) }
        end
    end
    UI.ShowTip(owner, lines)
    if tip and tip.owner then tip.item = link end
end

function UI.ItemTooltip(frame, getLink)
    local show = function(self)
        local link = getLink()
        if link then showItem(self, link) else UI.HideTip() end
    end
    frame.padTip = show
    frame:HookScript("OnEnter", show)
    frame:HookScript("OnLeave", UI.HideTip)
    -- Show which row the mouse is on as well.
    local light = frame:CreateTexture(nil, "HIGHLIGHT")
    light:SetAllPoints()
    light:SetColorTexture(1, 0.8, 0.3, 0.14)
end

R:Listen({ name = "Tooltip" }, "ITEM_LOADED", function()
    if tip and tip.owner and tip.item then showItem(tip.owner, tip.item) end
end)

-- Menu --------------------------------------------------------------------------------
local menu
local ROW, MOST = 31, 10

local function createMenu()
    -- An invisible sheet behind the menu, so a click anywhere else closes it.
    menu = CreateFrame("Button", nil, UIParent)
    menu:SetAllPoints()
    menu:SetFrameStrata("FULLSCREEN_DIALOG")
    menu:RegisterForClicks("LeftButtonDown", "RightButtonDown")
    menu:SetScript("OnClick", UI.CloseMenu)
    menu:Hide()
    local box = CreateFrame("Frame", nil, menu)
    box:SetClampedToScreen(true)
    box:EnableMouse(true)
    UI.Skin(box, C.panel, C.line)
    box.title = UI.Text(box, "title", 15, C.title)
    box.title:SetPoint("TOPLEFT", 12, -10)
    box.list = UI.List(box, ROW, function(row)
        row.rule:Hide()
        row.button = UI.Button(row, "", "plain", function()
            local pick = row.entry[2]
            UI.CloseMenu()
            pick()
        end, 10)
        row.button:ClearAllPoints()
        row.button:SetPoint("TOPLEFT") row.button:SetPoint("RIGHT")
    end, function(row, entry) row.button.label:SetText(entry[1]) end)
    box.list:SetPoint("TOPLEFT", 10, -34)
    menu.box = box
    UI.CloseOnEscape(menu)
    UI.Pad:Scope({ frame = menu, anchor = box, rank = 3, back = UI.CloseMenu })
    menu:SetScript("OnUpdate", function(self)
        if not self.anchor or not self.anchor:IsVisible() then UI.CloseMenu() end
    end)
end

-- entries = { { text, onPick }, ... }
function UI.OpenMenu(anchor, title, entries)
    if not menu then createMenu() end
    local box = menu.box
    box.title:SetText(title)
    local width = math.max(140, box.title:GetStringWidth())
    local measure = box.measure or UI.Text(box, "bold", 14)
    box.measure = measure
    measure:Hide()
    for _, e in ipairs(entries) do measure:SetText(e[1]) width = math.max(width, measure:GetStringWidth() + 26) end
    local height = math.min(#entries, MOST) * ROW
    box.list:SetSize(width + 12, height)
    box:SetSize(width + 26, height + 42)
    box:ClearAllPoints()
    box:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, -4)
    menu.anchor, menu.entries = anchor, entries
    UI.HideTip()
    UI.Sound("menu")
    box.list:SetData(entries)
    menu:Show()
    UI.Pad:NewPage()
end

function UI.CloseMenu()
    if menu then menu.anchor = nil menu:Hide() end
end

-- What the open menu offers, for the tests.
function UI.MenuEntries()
    return menu and menu:IsShown() and menu.entries or nil
end
