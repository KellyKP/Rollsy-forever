-- The advice card. It is as tall as its text needs. Normal roll windows are stacked too close
-- to fit it between them, so it stands to their left. With a controller, the game lists all
-- rolls in one window with a button bar below it, and the cards go under that bar.
local _, R = ...
local A = R.sockets.Advisor

local WIDTH, PAD, ICON, GAP = 330, 14, 38, 6
local BAR = 48 -- how far the button bar reaches below that window, at least
local TITLE = { NEED = "Need recommended", GREED = "Greed recommended", PASS = "Pass recommended", REVIEW = "Review" }
local pool = {}
A.panels = {}

local function create()
    local UI = R.UI
    local p = CreateFrame("Frame", nil, UIParent)
    p:SetSize(WIDTH, PAD * 2 + ICON)
    p:SetClampedToScreen(true)
    p:SetFrameStrata("DIALOG")
    p.icon = p:CreateTexture(nil, "ARTWORK")
    p.icon:SetSize(ICON, ICON)
    p.icon:SetPoint("TOPLEFT", PAD + 4, -PAD)
    -- A stripe and a short flash in the colour of the advice, to catch the eye.
    p.stripe = p:CreateTexture(nil, "ARTWORK")
    p.stripe:SetPoint("TOPLEFT", 4, -4) p.stripe:SetPoint("BOTTOMLEFT", 4, 4)
    p.stripe:SetWidth(5)
    p.flash = p:CreateTexture(nil, "OVERLAY")
    p.flash:SetPoint("TOPLEFT", 3, -3) p.flash:SetPoint("BOTTOMRIGHT", -3, 3)
    p.flash:SetBlendMode("ADD")
    p.flash:SetAlpha(0)
    p.pulse = p.flash:CreateAnimationGroup()
    local fade = p.pulse:CreateAnimation("Alpha")
    fade:SetFromAlpha(0.45) fade:SetToAlpha(0) fade:SetDuration(0.9)
    p.title = UI.Text(p, "title", 19)
    p.title:SetPoint("TOPLEFT", PAD + 4 + ICON + 12, -PAD)
    p.reason = UI.Text(p, "body", 15.5)
    p.reason:SetWordWrap(true)
    p.reason:SetPoint("TOPLEFT", p.title, "BOTTOMLEFT", 0, -5)
    p.action = UI.Button(p, "Greed", "primary", function(self)
        local auto = R:API("AutoRoll")
        if auto and p.rollID then auto.Confirm(p.rollID) end
        self:Hide()
    end, 64)
    p.action:SetHeight(26)
    p.action:SetPoint("RIGHT", -PAD, 0)
    p.action:Hide()
    p:EnableMouse(true)
    p:SetScript("OnEnter", function(self)
        if not self.full then return end
        UI.ShowTip(self, { { self.title:GetText(), nil, UI.color.title }, { self.full }, self.detail and { self.detail, nil, UI.color.dim } or nil }, "BOTTOM")
    end)
    p:SetScript("OnLeave", UI.HideTip)
    return p
end

-- Fits the card to its text.
local function fit(p)
    local width = WIDTH - (PAD + 4 + ICON + 12) - PAD - (p.action:IsShown() and p.action:GetWidth() + 10 or 0)
    p.title:SetWidth(width)
    p.reason:SetWidth(width)
    p:SetHeight(PAD * 2 + math.max(ICON, p.title:GetStringHeight() + 5 + p.reason:GetStringHeight()))
end

-- The controller's roll window, when that is what the player sees.
local function rollList()
    if InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled() then return GamepadGroupLootRollFrame end
end

-- How far the window's button bar hangs below it right now. Only looks, never touches.
local function barDepth(list)
    local depth, bottom = BAR, R.Num(list:GetBottom())
    if not bottom then return depth end
    for _, child in ipairs({ list:GetChildren() }) do
        local low = child:IsShown() and R.Num(child:GetBottom())
        if low then depth = math.max(depth, bottom - low) end
    end
    return math.min(depth, 110)
end

function A:ShowPanel(roll, result)
    local rolling = R:API("AutoRoll")
    if rolling and rolling.Quiet(roll, result) then return self:HidePanel(roll.id) end
    local UI = R.UI
    local p = self.panels[roll.id]
    if not p then
        p = table.remove(pool) or create()
        self.panels[roll.id] = p
        p.rollID = roll.id
        p.action:Hide()
    end
    local kind = result.wait and "WAIT" or result.action
    local color = UI.color[kind]
    UI.Skin(p, UI.color.panel, result.wait and UI.color.line or color, 1)
    p.stripe:SetColorTexture(color[1], color[2], color[3], 1)
    if p.kind ~= kind then
        p.kind, p.fresh = kind, kind ~= "WAIT" or nil
        p.flash:SetColorTexture(color[1], color[2], color[3], 1)
        p.pulse:Stop()
        if kind ~= "WAIT" and R:Get("animation") ~= "Off" then p.pulse:Play() end
    end
    UI.ActionIcon(p.icon, kind)
    p.heading = (roll.test and "[Test] " or "") .. (result.wait and "Checking item" or TITLE[result.action])
    p.short, p.item = result.wait and "Checking" or result.action:sub(1, 1) .. result.action:sub(2):lower(), roll.name
    p.title:SetText(p.heading)
    p.title:SetTextColor(unpack(color))
    local auto = R:API("AutoRoll")
    local note = auto and auto.Paused(roll, result) and (auto.OffBy() and "Auto-rolling is off by the Lootmaster." or "Auto-rolling paused. Your call.")
    p.reason:SetText(result.reason .. (note and "\n|cffffd100" .. note .. "|r" or ""))
    p.full = result.reason
    local c = result.compare
    p.detail = c and c.equipped and ("Compared with " .. c.equipped.name .. ". Rollsy score " .. ("%.0f, was %.0f."):format(c.new, c.old)) or nil
    self:PlacePanel(roll.id)
    -- A little sparkle when it's something good: a Need, or an item from the wishlist.
    if p.fresh and p:IsShown() then
        p.fresh = nil
        local wishlist, id = R:API("Wishlist"), R.ItemID(roll.link)
        if kind == "NEED" or (wishlist and id and wishlist.State(id)) then UI.Sparkle(p, { color = color, sparks = 8 }) end
    end
end

function A:OfferButton(rollID, label)
    local p = self.panels[rollID]
    if not p then return end
    p.action:SetLabel(label)
    p.action:Show()
    self:PlacePanel(rollID)
end

function A:PlacePanel(rollID)
    local p = self.panels[rollID]
    if not p then return end
    local frame = R:Service("Rolls"):NativeFrame(rollID)
    if not frame and rollList() then return self:PlaceList() end
    p:ClearAllPoints()
    if frame then
        p.title:SetText(p.heading)
        fit(p)
        p:SetScale(frame:GetEffectiveScale() / UIParent:GetEffectiveScale())
        p:SetPoint("RIGHT", frame, "LEFT", -GAP, 0)
        p:SetFrameLevel(frame:GetFrameLevel() + 5)
        p:Show()
    else
        p:Hide() -- waiting for a free native window
    end
end

-- One card per roll, stacked below the controller window and its button bar.
function A:PlaceList()
    local list, ids = rollList(), {}
    for id in pairs(self.panels) do
        if not R:Service("Rolls"):NativeFrame(id) then ids[#ids + 1] = id end
    end
    table.sort(ids)
    local y = -(barDepth(list) + GAP)
    for _, id in ipairs(ids) do
        local p = self.panels[id]
        -- With several rolls, a card has to say which item it is about.
        p.title:SetText(#ids > 1 and p.item and ("%s: %s"):format(p.short, p.item) or p.heading)
        fit(p)
        p:ClearAllPoints()
        p:SetScale(list:GetEffectiveScale() / UIParent:GetEffectiveScale())
        p:SetPoint("TOP", list, "BOTTOM", 0, y)
        p:SetShown(list:IsShown())
        y = y - p:GetHeight() - GAP
    end
end

function A:PlacePanels()
    for id in pairs(self.panels) do
        if R:Service("Rolls"):NativeFrame(id) or not rollList() then self:PlacePanel(id) end
    end
    if rollList() then self:PlaceList() end
end

function A:HidePanel(rollID)
    local p = self.panels[rollID]
    if not p then return end
    self.panels[rollID] = nil
    p.rollID, p.kind, p.fresh = nil, nil, nil
    R.UI.StopSparkle(p)
    p:Hide()
    pool[#pool + 1] = p
    if rollList() then self:PlaceList() end
end

A.api.OfferButton = function(rollID, label) A:OfferButton(rollID, label) end
