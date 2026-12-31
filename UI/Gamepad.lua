-- Controller support for Rollsy's own windows, with a bar of button prompts below them.
--
--   D-pad move (hold to repeat)    A select    B back or close    LB / RB change tab
--
-- Used only with the game's controller interface. Rollsy listens on its own frames and uses
-- none of the game's navigation, so nothing is blocked in its name. Every other button goes
-- on to the game. In combat all of them do: Rollsy lets go before the fight starts. It also
-- lets go while the game's own loot roll window is open, which uses the same buttons.
local _, R = ...
local UI, C = R.UI, R.UI.color
local Pad = { widgets = {}, scopes = {} }
UI.Pad = Pad

local SELECT, BACK, LEFT_TAB, RIGHT_TAB = "PAD1", "PAD2", "PADLSHOULDER", "PADRSHOULDER"
local MOVE = { PADDUP = "UP", PADDDOWN = "DOWN", PADDLEFT = "LEFT", PADDRIGHT = "RIGHT" }
local HOLD, REPEAT = 0.4, 0.1 -- seconds until a held D-pad repeats, and between repeats
local fighting = false

function Pad:Available()
    return InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled() or false
end

-- What can be reached -----------------------------------------------------------------
-- kind: "button", "input", or "row" (a list row that only has something to read).
function Pad:Add(widget, kind)
    widget.padKind = kind
    self.widgets[#self.widgets + 1] = widget
end

-- Windows that take the controller. The highest one on screen has it.
--   scope = { frame, anchor?, rank, back = function, tab = function(step)?, backLabel = function? }
function Pad:Scope(scope)
    self.scopes[#self.scopes + 1] = scope
    table.sort(self.scopes, function(a, b) return a.rank > b.rank end)
    scope.frame:HookScript("OnShow", function() self:Refresh() end)
    scope.frame:HookScript("OnHide", function() self:Refresh() end)
    scope.frame:SetScript("OnGamePadButtonDown", function(_, button) self:Down(button) end)
    scope.frame:SetScript("OnGamePadButtonUp", function(_, button) self:Up(button) end)
end

local function inside(widget, frame)
    local p = widget
    while p do
        if p == frame then return true end
        p = p:GetParent()
    end
    return false
end

local function rowOf(widget)
    local p = widget
    while p do
        if p.padList then return p, p.padList end
        p = p:GetParent()
    end
end

local function rect(widget)
    local l, r, t, b = R.Num(widget:GetLeft()), R.Num(widget:GetRight()), R.Num(widget:GetTop()), R.Num(widget:GetBottom())
    if l and r and t and b then return { l = l, r = r, t = t, b = b, x = (l + r) / 2, y = (t + b) / 2 } end
end

function Pad:Reachable()
    local scope, list, busy = self.active, {}, {}
    if not scope then return list end
    for _, w in ipairs(self.widgets) do
        if not w.off and w:IsVisible() and inside(w, scope.frame) then
            local at = rect(w)
            if at then
                list[#list + 1] = { widget = w, at = at }
                local row = w.padKind ~= "row" and rowOf(w)
                if row then busy[row] = true end
            end
        end
    end
    -- A row with buttons is reached through them.
    for i = #list, 1, -1 do
        if list[i].widget.padKind == "row" and busy[list[i].widget] then table.remove(list, i) end
    end
    return list
end

-- The nearest thing in a direction. Being in line counts for more than being close.
local function gap(a1, a2, b1, b2) return math.max(0, a1 - b2, b1 - a2) end
function Pad.Pick(from, list, way)
    local best, cost
    for _, c in ipairs(list) do
        local to, ahead, side, drift = c.at, nil, nil, nil
        if way == "UP" or way == "DOWN" then
            if (way == "DOWN" and to.y < from.y - 2) or (way == "UP" and to.y > from.y + 2) then
                ahead = math.max(0, way == "DOWN" and from.b - to.t or to.b - from.t)
                side, drift = gap(from.l, from.r, to.l, to.r), math.abs(from.x - to.x)
            end
        elseif (way == "RIGHT" and to.x > from.x + 2) or (way == "LEFT" and to.x < from.x - 2) then
            ahead = math.max(0, way == "RIGHT" and to.l - from.r or from.l - to.r)
            side, drift = gap(from.b, from.t, to.b, to.t) * 1.5, math.abs(from.y - to.y)
        end
        if ahead then
            local total = ahead + side * 2 + drift * 0.15
            if not cost or total < cost then best, cost = c, total end
        end
    end
    return best and best.widget
end

-- Focus -------------------------------------------------------------------------------
-- The outline is part of the selected thing itself, so nothing can cover it.
local function outline(widget)
    local list, out = {}, widget.padKind == "row" and 0 or 3
    local function add(layer, level)
        local t = widget:CreateTexture(nil, layer, nil, level)
        list[#list + 1] = t
        return t
    end
    local fill = add("ARTWORK", -8)
    fill:SetPoint("TOPLEFT", -out, out) fill:SetPoint("BOTTOMRIGHT", out, -out)
    fill:SetColorTexture(1, 0.75, 0.1, 0.28)
    for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
        local t = add("OVERLAY", 6)
        for _, point in ipairs({ side[1], side[2] }) do
            t:SetPoint(point, point:find("LEFT") and -out or out, point:find("TOP") and out or -out)
        end
        if side[3] then t:SetHeight(2) else t:SetWidth(2) end
        t:SetColorTexture(1, 0.82, 0, 1)
    end
    -- The game's gauntlet.
    local hand = add("OVERLAY", 7)
    hand:SetTexture("Interface\\CURSOR\\Point") hand:SetSize(28, 28)
    hand:SetPoint("TOPLEFT", widget, "BOTTOMRIGHT", -20, 18)
    return list
end

local marked
local function mark(widget)
    if marked and marked ~= widget then for _, t in ipairs(marked.padMark) do t:Hide() end end
    marked = widget
    if not widget then return end
    widget.padMark = widget.padMark or outline(widget)
    for _, t in ipairs(widget.padMark) do t:Show() end
end

local function tipFor(widget)
    if widget.padTip then return widget.padTip(widget) end
    local row = rowOf(widget)
    if row and row.padTip then return row.padTip(row) end
    UI.HideTip()
end

function Pad:Focus(widget)
    self.current = widget
    mark(widget)
    if widget then
        self.last = rect(widget)
        tipFor(widget)
    else
        UI.HideTip()
    end
    self:Prompts()
end

-- After anything may have changed: keep the focus if it is still there, or move it to what
-- is now nearest. On a new page that is the first thing below the back arrow.
function Pad:Settle(fresh)
    if not self.active then return self:Focus(nil) end
    local list, found = self:Reachable(), nil
    for _, c in ipairs(list) do if c.widget == self.current then found = c end end
    if found and not fresh then
        self.last = found.at
        return self:Prompts()
    end
    local best, cost
    for _, c in ipairs(list) do
        local total
        if fresh or not self.last then total = (c.widget.padBack and 1e6 or 0) - c.at.t * 10 + c.at.l
        else total = math.abs(c.at.x - self.last.x) + math.abs(c.at.y - self.last.y) + (c.widget.padBack and 60 or 0) end
        if not cost or total < cost then best, cost = c, total end
    end
    self:Focus(best and best.widget)
end

function Pad:Move(way)
    local list = self:Reachable()
    local from = self.current and rect(self.current) or self.last
    if not from or not self.current then return self:Settle(true) end
    local _, scroller = rowOf(self.current)
    if scroller and (way == "UP" or way == "DOWN") then
        -- Stay in the list as long as it has more to show.
        local function within()
            local mine = {}
            for _, c in ipairs(self:Reachable()) do
                local _, l = rowOf(c.widget)
                if l == scroller then mine[#mine + 1] = c end
            end
            return mine
        end
        local next = Pad.Pick(from, within(), way)
        if next then return self:Focus(next) end
        for _ = 1, 6 do -- headings in between have nothing to select
            local before = scroller.offset
            scroller:Scroll(before + (way == "DOWN" and 1 or -1))
            if scroller.offset == before then break end
            local mine, still = within(), false
            for _, c in ipairs(mine) do still = still or c.widget == self.current end
            if still then return self:Focus(self.current) end
            next = Pad.Pick(from, mine, way)
            if next then return self:Focus(next) end
        end
        list = self:Reachable()
    end
    local next = Pad.Pick(from, list, way)
    if next then self:Focus(next) else self:Settle() end
end

function Pad:Select()
    local w = self.current
    if not w or not w:IsVisible() then return self:Settle(true) end
    if w.padKind == "input" then
        if w:HasFocus() then
            if w.onEnter then w.onEnter(w:GetText()) end
            w:ClearFocus()
        else
            w:SetFocus()
        end
    elseif w.padKind == "button" then
        w:Click()
    end
end

function Pad:Back()
    local w = self.current
    if w and w.padKind == "input" and w:HasFocus() then return w:ClearFocus() end
    -- A page with a back arrow goes back; otherwise the window closes.
    for _, c in ipairs(self:Reachable()) do
        if c.widget.padBack then return c.widget:Click() end
    end
    self.active.back()
end

-- Input -------------------------------------------------------------------------------
local held
function Pad:Down(button)
    local scope = self.active
    if not scope or fighting or InCombatLockdown() then return end
    local way, act = MOVE[button], nil
    if way then act = function() self:Move(way) end
    elseif button == SELECT then act = function() self:Select() end
    elseif button == BACK then act = function() self:Back() end
    elseif scope.tab and (button == LEFT_TAB or button == RIGHT_TAB) then act = function() scope.tab(button == LEFT_TAB and -1 or 1) end end
    if not act then return end -- the game gets it

    -- Keep this one press from also doing something in the game.
    local frame = scope.frame
    frame:SetPropagateKeyboardInput(false)
    C_Timer.After(0, function() if not InCombatLockdown() then frame:SetPropagateKeyboardInput(true) end end)
    act()
    if way then
        local mine = {}
        held = mine
        local function again()
            if held ~= mine or self.active ~= scope then return end
            self:Move(way)
            C_Timer.After(REPEAT, again)
        end
        C_Timer.After(HOLD, again)
    end
    self:Refresh()
end

function Pad:Up(button)
    if MOVE[button] then held = nil end
end

local function rolling()
    local list = GamepadGroupLootRollFrame
    return list ~= nil and list:IsShown() or false
end

-- Which window has the controller now.
function Pad:Refresh()
    local now
    if self:Available() then
        for _, scope in ipairs(self.scopes) do
            if scope.frame:IsVisible() then now = scope break end
        end
    end
    local before = self.active
    local busy, wheel = rolling(), R.Wheel and R.Wheel:Busy()
    local live = now and not busy and not wheel and not fighting and not InCombatLockdown() and now or nil
    self.why = busy and "Answer the loot roll first" or wheel and "Press B to close the main menu" or "Controller returns after combat"
    for _, scope in ipairs(self.scopes) do
        if scope ~= live and scope.pad then
            scope.pad = nil
            scope.frame:EnableGamePadButton(false)
        end
    end
    self.shown = now
    self.active = live
    if live and not live.pad then
        live.pad = true
        live.frame:SetPropagateKeyboardInput(true)
        live.frame:EnableGamePadButton(true)
    end
    if not live then held = nil end
    if live ~= before then
        -- Closing a menu returns to the button that opened it.
        if before then before.kept = self.current end
        self.current = nil
        local kept = live and live.kept
        if live then live.kept = nil end
        if kept and kept:IsVisible() then self:Focus(kept) else self.last = nil self:Settle(true) end
    else
        self:Settle()
    end
end

function Pad:NewPage()
    if self.active then self.last = nil self:Settle(true) end
end

for _, message in ipairs({ "ROLL_STARTED", "ROLL_ENDED", "ROLLS_MOVED" }) do R:Listen({ name = "PadRolls" }, message, function() Pad:Refresh() end) end
R:On({ name = "PadCombat" }, "PLAYER_REGEN_DISABLED", function()
    fighting = true
    -- A press in this very frame may have kept its key from the game. Once the fight has begun
    -- that can't be undone any more, so undo it now.
    if not InCombatLockdown() then
        for _, scope in ipairs(Pad.scopes) do scope.frame:SetPropagateKeyboardInput(true) end
    end
    Pad:Refresh()
end)
R:On({ name = "PadCombat" }, "PLAYER_REGEN_ENABLED", function() fighting = false Pad:Refresh() end)

-- The bar of prompts ------------------------------------------------------------------
local ART = {
    Shapes = { A = "gamepad-ps-buttoncrox-normal", B = "gamepad-ps-buttoncircle-normal", LB = "gamepad-ps-triggerl1-normal", RB = "gamepad-ps-triggerr1-normal", PAD = "gamepad-ps-dpadall-normal" },
    Reverse = { A = "gamepad-switch-128x-face-b-normal", B = "gamepad-switch-128x-face-a-normal", LB = "gamepad-switch-128x-shoulder-l-normal", RB = "gamepad-switch-128x-shoulder-r-normal", PAD = "gamepad-switch-128x-dpad-all-normal" },
    Letters = { A = "gamepad-xbox1-buttona-normal", B = "gamepad-xbox1-buttonb-normal", LB = "gamepad-xbox1-trigger-lb-normal", RB = "gamepad-xbox1-trigger-rb-normal", PAD = "gamepad-xbox1-dpadall-normal" },
}
local function artSet()
    local api = C_GamePad
    local state = api and api.GetActiveDeviceID and api.GetDeviceMappedState and api.GetDeviceMappedState(api.GetActiveDeviceID())
    return ART[state and state.labelStyle] or ART.Letters
end

local bar
local function createBar()
    bar = CreateFrame("Frame", nil, UIParent)
    bar:SetHeight(36)
    bar:SetClampedToScreen(true)
    UI.Skin(bar, C.ink, C.line)
    bar.parts = {}
    bar.note = UI.Text(bar, "body", 14, C.dim, "CENTER")
    bar.note:SetPoint("CENTER")
end

-- list = { { icons, label }, ... }
local function fillBar(list)
    local art, x = artSet(), 14
    for i = 1, math.max(#list, #bar.parts) do
        local part, want = bar.parts[i], list[i]
        if not part then
            part = { icons = {}, label = UI.Text(bar, "body", 14.5, C.title) }
            for n = 1, 2 do
                part.icons[n] = bar:CreateTexture(nil, "ARTWORK")
                part.icons[n]:SetSize(26, 26)
            end
            bar.parts[i] = part
        end
        for n, icon in ipairs(part.icons) do
            local key = want and want[1][n]
            icon:SetShown(key ~= nil)
            if key then
                icon:SetAtlas(art[key])
                icon:ClearAllPoints()
                icon:SetPoint("LEFT", x, 0)
                x = x + 28
            end
        end
        part.label:SetShown(want ~= nil)
        if want then
            part.label:SetText(want[2])
            part.label:ClearAllPoints()
            part.label:SetPoint("LEFT", x + 3, 0)
            x = x + 3 + part.label:GetStringWidth() + 20
        end
    end
    bar:SetWidth(x - 6)
end

function Pad:Prompts()
    local scope = self.shown
    if not scope then
        if bar then bar:Hide() end
        return
    end
    if not bar then createBar() end
    local anchor = scope.anchor or scope.frame
    bar:ClearAllPoints()
    bar:SetPoint("TOP", anchor, "BOTTOM", 0, scope.below or -4)
    bar:SetFrameStrata(scope.frame:GetFrameStrata())
    local note = scope.note and scope.note() or not self.active and self.why or nil
    bar.note:SetText(note or "")
    if note then
        fillBar({})
        bar:SetWidth(bar.note:GetStringWidth() + 40)
    else
        local w, list = self.current, {}
        if w and w.padKind == "button" then list[1] = { { "A" }, "Select" }
        elseif w and w.padKind == "input" then list[1] = { { "A" }, w:HasFocus() and "Done" or "Type" } end
        local page = false
        for _, c in ipairs(self:Reachable()) do page = page or c.widget.padBack end
        list[#list + 1] = { { "B" }, page and "Back" or "Close" }
        if scope.tab then list[#list + 1] = { { "LB", "RB" }, "Tab" } end
        list[#list + 1] = { { "PAD" }, "Move" }
        fillBar(list)
        self.prompts = list
    end
    bar:Show()
end

function Pad:Bar() return bar end

-- For the debug export.
function Pad:Describe()
    local w = self.current
    return ("controller: interface %s, window %s, selected %s, %d within reach"):format(self:Available() and "on" or "off",
        self.active and "in use" or self.shown and "waiting" or "closed", w and w.padKind or "nothing", #self:Reachable()) .. "\nmain menu wheel: " .. (R:Get("wheelCloses") and "closes itself" or "closed by the player") .. ", last time " .. (R.char.wheelResult or "not used")
end
