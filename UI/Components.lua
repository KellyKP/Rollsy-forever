-- Look and building blocks shared by every Rollsy window.
local ADDON, R = ...
local UI = {}
R.UI = UI

local ASSET = "Interface\\AddOns\\" .. ADDON .. "\\Media\\"
UI.asset = ASSET

UI.color = {
    ink = { 0.045, 0.04, 0.035 }, panel = { 0.08, 0.07, 0.06 }, raised = { 0.16, 0.14, 0.12 },
    line = { 0.62, 0.57, 0.48 }, soft = { 0.33, 0.29, 0.21 }, gold = { 1, 0.82, 0 },
    cream = { 1, 1, 1 }, dim = { 0.8, 0.77, 0.7 }, title = { 1, 0.82, 0 },
    NEED = { 1, 0.82, 0 }, GREED = { 0.56, 0.78, 1 }, PASS = { 0.72, 0.72, 0.72 },
    REVIEW = { 1, 0.6, 0.3 }, WAIT = { 0.8, 0.77, 0.7 },
}
local C = UI.color

-- The game's own font in every language. It runs wider than the sizes Rollsy was laid out
-- with, so sizes are taken down a step, never below 10.
UI.SCALE = 0.86
function UI.SetFont(region, size)
    region:SetFont(STANDARD_TEXT_FONT, math.max(10, math.floor(size * UI.SCALE * 2 + 0.5) / 2), "")
end

function UI.Text(parent, kind, size, color, justify)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    UI.SetFont(fs, size)
    fs:SetShadowColor(0, 0, 0, 1) fs:SetShadowOffset(1, -1)
    fs:SetTextColor(unpack(color or (kind == "title" and C.title) or C.cream))
    fs:SetJustifyH(justify or "LEFT")
    fs:SetWordWrap(false)
    return fs
end

-- Plain fallback border, for clients without the game art.
function UI.Slice(parent, file, layer, color, alpha, scale)
    local t = parent:CreateTexture(nil, layer)
    t:SetTexture(ASSET .. file)
    t:SetTextureSliceMargins(20, 20, 20, 20)
    t:SetTextureSliceMode(Enum.UITextureSliceMode.Stretched)
    t:SetScale(scale or 0.5)
    t:SetAllPoints()
    t:SetVertexColor(color[1], color[2], color[3], alpha or 1)
    return t
end

-- Row of choices where one is selected. options = { { value, label }, ... }
function UI.Segment(parent, options, get, set, height)
    local s = CreateFrame("Frame", nil, parent)
    s:SetHeight(height or 28)
    s.buttons = {}
    local x = 0
    for i, o in ipairs(options) do
        local b = UI.Button(s, o[2], "plain", function() set(o[1]) s:Refresh() end)
        b:SetHeight(height or 28)
        b:SetPoint("LEFT", x, 0)
        x = x + b:GetWidth() + 2
        b.value = o[1]
        if o[1] == false then b.sound = "off" end
        s.buttons[i] = b
    end
    s:SetWidth(math.max(x - 2, 1))
    function s:Refresh()
        local now = get()
        for _, b in ipairs(self.buttons) do b:SetKind(b.value == now and "primary" or "plain") end
    end
    s:Refresh()
    return s
end

-- A box with the game's own check mark.
function UI.Check(parent, get, set)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(28, 28)
    local box = b:CreateTexture(nil, "ARTWORK")
    box:SetTexture("Interface\\Buttons\\UI-CheckBox-Up")
    box:SetAllPoints()
    b.mark = b:CreateTexture(nil, "OVERLAY")
    b.mark:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
    b.mark:SetAllPoints()
    local light = b:CreateTexture(nil, "HIGHLIGHT")
    light:SetTexture("Interface\\Buttons\\UI-CheckBox-Highlight")
    light:SetBlendMode("ADD")
    light:SetAllPoints()
    function b:Refresh() self.mark:SetShown(get() and true or false) end
    b:SetScript("OnClick", function(self)
        local on = not get()
        UI.Sound(on and "click" or "off")
        set(on)
        self:Refresh()
    end)
    UI.Pad:Add(b, "button")
    b:Refresh()
    return b
end

function UI.Input(parent, placeholder, width)
    local e = CreateFrame("EditBox", nil, parent)
    e:SetSize(width, 28)
    e:SetAutoFocus(false)
    UI.SetFont(e, 14)
    e:SetTextColor(unpack(C.cream))
    e:SetTextInsets(9, 9, 0, 0)
    UI.Skin(e, C.ink, C.line)
    e.hint = UI.Text(e, "body", 14, C.dim)
    e.hint:SetPoint("LEFT", 9, 0)
    e.hint:SetPoint("RIGHT", -9, 0)
    e.hint:SetAlpha(0.7)
    e.hint:SetText(placeholder or "")
    e:HookScript("OnTextChanged", function(self, user)
        self.hint:SetShown(self:GetText() == "")
        if self.onChange and user then self.onChange(self:GetText()) end
    end)
    e:SetScript("OnEscapePressed", e.ClearFocus)
    e:SetScript("OnEnterPressed", function(self) if self.onEnter then self.onEnter(self:GetText()) end self:ClearFocus() end)
    UI.Pad:Add(e, "input")
    return e
end

-- Scrolling list that only creates the rows it can show.
-- make(row) builds a row once; fill(row, data) shows one entry.
function UI.List(parent, rowHeight, make, fill)
    local list = CreateFrame("Frame", nil, parent)
    list.rows, list.data, list.offset = {}, {}, 0
    list:EnableMouseWheel(true)
    list.track = list:CreateTexture(nil, "BACKGROUND")
    list.track:SetColorTexture(C.ink[1], C.ink[2], C.ink[3], 1)
    list.track:SetPoint("TOPRIGHT") list.track:SetPoint("BOTTOMRIGHT") list.track:SetWidth(5)
    list.thumb = CreateFrame("Button", nil, list)
    list.thumb:SetWidth(9)
    local tex = list.thumb:CreateTexture(nil, "ARTWORK")
    tex:SetPoint("TOPRIGHT") tex:SetPoint("BOTTOMRIGHT") tex:SetWidth(5)
    tex:SetColorTexture(C.line[1], C.line[2], C.line[3], 1)
    list.empty = UI.Text(list, "body", 14, C.dim, "CENTER")
    list.empty:SetPoint("TOPLEFT", 20, -26) list.empty:SetPoint("TOPRIGHT", -20, -26)
    list.empty:SetWordWrap(true)

    function list:Visible() return math.max(1, math.floor((self:GetHeight() + 1) / rowHeight)) end
    function list:Scroll(to)
        self.offset = math.max(0, math.min(to, #self.data - self:Visible()))
        self:Draw()
    end
    function list:Draw()
        local n = self:Visible()
        for i = 1, n do
            local entry = self.data[self.offset + i]
            local row = self.rows[i]
            if entry and not row then
                row = CreateFrame("Frame", nil, self)
                row:SetHeight(rowHeight)
                row:SetPoint("TOPLEFT", 0, -(i - 1) * rowHeight)
                row:SetPoint("RIGHT", -12, 0)
                row.rule = row:CreateTexture(nil, "ARTWORK")
                row.rule:SetColorTexture(C.soft[1], C.soft[2], C.soft[3], 1)
                row.rule:SetPoint("BOTTOMLEFT") row.rule:SetPoint("BOTTOMRIGHT") row.rule:SetHeight(1)
                row.padList = self
                make(row)
                if row.padTip then UI.Pad:Add(row, "row") end
                self.rows[i] = row
            end
            if row then
                row:SetShown(entry ~= nil)
                row.entry = entry
                if entry then fill(row, entry) end
            end
        end
        for i = n + 1, #self.rows do self.rows[i]:Hide() end
        local more = #self.data > n
        self.track:SetShown(more) self.thumb:SetShown(more)
        if more then
            local h = self:GetHeight()
            local size = math.max(24, h * n / #self.data)
            self.thumb:SetHeight(size)
            self.thumb:SetPoint("TOPRIGHT", 0, -(h - size) * self.offset / (#self.data - n))
        end
        self.empty:SetShown(#self.data == 0)
    end
    function list:SetData(data, emptyText, keep)
        self.data = data
        self.empty:SetText(emptyText or "")
        self:Scroll(keep and self.offset or 0)
    end
    list:SetScript("OnMouseWheel", function(self, delta) self:Scroll(self.offset - delta * 2) end)
    list:SetScript("OnSizeChanged", function(self) self:Scroll(self.offset) end)
    list.thumb:SetScript("OnMouseDown", function()
        local _, start = GetCursorPosition()
        local from = list.offset
        list.thumb:SetScript("OnUpdate", function()
            local _, now = GetCursorPosition()
            local room = list:GetHeight() - list.thumb:GetHeight()
            if room > 0 then
                local moved = (start - now) / list:GetEffectiveScale() / room * (#list.data - list:Visible())
                local to = math.floor(from + moved + 0.5)
                if to ~= list.offset then list:Scroll(to) end
            end
        end)
    end)
    list.thumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    list.thumb:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    return list
end

function UI.Icon(parent, size)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(size, size)
    f.border = f:CreateTexture(nil, "BACKGROUND")
    f.border:SetAllPoints()
    f.tex = f:CreateTexture(nil, "ARTWORK")
    f.tex:SetPoint("TOPLEFT", 1.5, -1.5) f.tex:SetPoint("BOTTOMRIGHT", -1.5, 1.5)
    f.tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    function f:SetItem(icon, quality)
        self.tex:SetTexture(icon or 134400)
        self.border:SetColorTexture(UI.QualityColor(quality))
    end
    return f
end

function UI.QualityColor(quality)
    local r, g, b = C_Item.GetItemQualityColor(quality or 1)
    if not r then return 1, 1, 1 end
    -- Rare blue and epic purple are dim on dark blue, so lift them a little.
    if quality == 3 then return 0.42, 0.68, 1 elseif quality == 4 then return 0.81, 0.61, 1 end
    return r, g, b
end

-- Let the player drag a frame and remember where it was left.
function UI.Movable(frame, key, point, x, y, withShift)
    function frame:Restore()
        local p = R.db.positions[key]
        self:ClearAllPoints()
        if p and type(p.point) == "string" and type(p.x) == "number" and type(p.y) == "number" then
            self:SetPoint(p.point, UIParent, p.point, p.x, p.y)
        else
            self:SetPoint(point, UIParent, point, x, y)
        end
    end
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(self) if not self.locked and (not withShift or IsShiftKeyDown()) then self:StartMoving() self.moving = true end end)
    frame:SetScript("OnDragStop", function(self)
        if not self.moving then return end
        self.moving = nil
        self:StopMovingOrSizing()
        local p, _, _, px, py = self:GetPoint()
        if p and px then R.db.positions[key] = { point = p, x = px, y = py } end
        self:Restore()
    end)
    frame:Restore()
end

-- Entrance and exit fades that follow the animation setting. Each frame has its own
-- animation, so nothing is shared with the game's fades.
local function fade(frame, seconds, from, to)
    local g = frame.fades
    if not g then
        g = frame:CreateAnimationGroup()
        g.alpha = g:CreateAnimation("Alpha")
        frame.fades, frame.fadeCount = g, 0
    end
    g:Stop()
    frame.fadeCount = frame.fadeCount + 1
    frame:SetAlpha(to) -- where it stays once the animation is over
    g.alpha:SetFromAlpha(from) g.alpha:SetToAlpha(to) g.alpha:SetDuration(seconds)
    g:Play()
end

function UI.FadeIn(frame, seconds)
    frame:Show()
    if R:Get("animation") == "Off" then
        if frame.fades then frame.fades:Stop() frame.fadeCount = frame.fadeCount + 1 end
        return frame:SetAlpha(1)
    end
    fade(frame, seconds or 0.25, 0, 1)
end

function UI.FadeOut(frame, seconds)
    if R:Get("animation") == "Off" then return frame:Hide() end
    fade(frame, seconds, 1, 0)
    local mine = frame.fadeCount
    C_Timer.After(seconds, function() if frame.fadeCount == mine then frame:Hide() end end)
end

-- Shift-clicking an item anywhere puts its link into the Rollsy box that has focus, or the
-- one that is visible.
local linkInputs = {}
function R.LinkInput(input)
    linkInputs[#linkInputs + 1] = input
    if #linkInputs > 1 then return end
    local function insert(link)
        if not (type(link) == "string" and link:find("item:")) then return end
        for _, box in ipairs(linkInputs) do
            if box:IsVisible() then
                if box.onEnter then box.onEnter(link) end
                return
            end
        end
    end
    if ChatFrameUtil and ChatFrameUtil.InsertLink then
        hooksecurefunc(ChatFrameUtil, "InsertLink", insert)
    elseif ChatEdit_InsertLink then
        hooksecurefunc("ChatEdit_InsertLink", insert)
    end
end
