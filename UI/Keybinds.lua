-- Choosing the key or controller button that opens Rollsy.
--
-- These are the game's own key bindings, so a key set here also shows under Key Bindings,
-- Rollsy, and the other way round. Before a key is taken, Rollsy checks what uses it:
--   * another binding: says which one, and asks before replacing it
--   * the controller interface or another addon: refused, because theirs would win anyway
-- The game does not let addons change bindings in combat.
local _, R = ...
local UI, C = R.UI, R.UI.color
local K = {}
R.Keybinds = K

local ACTION = "ROLLSY_TOGGLE"
-- Held together with other keys. The triggers do that on a controller.
local MODIFIER = { LALT = true, RALT = true, LCTRL = true, RCTRL = true, LSHIFT = true, RSHIFT = true, LMETA = true, RMETA = true,
    ALT = true, CTRL = true, SHIFT = true, META = true, PADLTRIGGER = true, PADRTRIGGER = true }
local MOUSE = { MiddleButton = "BUTTON3" }
for i = 4, 31 do MOUSE["Button" .. i] = "BUTTON" .. i end

local function isPad(key) return (key:match("[^%-]+$") or key):find("^PAD[%u%d]") ~= nil end

local function context()
    return C_KeyBindings and C_KeyBindings.GetBindingContextForAction and C_KeyBindings.GetBindingContextForAction(ACTION) or nil
end

-- What people call a key, and what they call the thing it does.
function K:KeyText(key)
    local text = GetBindingText and GetBindingText(key)
    return text and text ~= "" and text or key
end

local function actionText(action)
    local name = _G["BINDING_NAME_" .. action]
    if type(name) == "string" and name ~= "" then return name end
    if action:find("InputFunctionBindingButton") then return "the controller interface" end
    local kind, what = action:match("^(%u+) (.+)$")
    if kind == "SPELL" or kind == "ITEM" or kind == "MACRO" then return what end
    if kind == "CLICK" then return "another addon (" .. what:gsub(":.*", "") .. ")" end
    return action
end

-- The first key of a kind ("pad" or "keys") that opens Rollsy.
function K:Get(kind)
    for _, key in ipairs({ GetBindingKey(ACTION, nil, context()) }) do
        if isPad(key) == (kind == "pad") then return key end
    end
end

-- What a key does now: nil if free, or name, whether it can be replaced, and the action.
function K:Used(key)
    local pad = Enum.BindingContext and Enum.BindingContext.GamepadModeInGameCore
    if pad and UI.Pad:Available() then
        local action = GetBindingAction(key, nil, pad)
        if action and action ~= "" and action ~= ACTION and action ~= GetBindingAction(key, nil, context()) then return actionText(action), false, action end
    end
    local action = GetBindingAction(key, nil, context())
    if action and action ~= "" and action ~= ACTION then return actionText(action), true, action end
    -- Laid over the normal bindings by the controller interface or an addon.
    local over = GetBindingAction(key, true)
    if over and over ~= "" and over ~= ACTION then return actionText(over), false, over end
end

-- Returns true, or false and why not.
function K:Set(key)
    if InCombatLockdown() then return false, "Key bindings can't be changed in combat." end
    local where, before = context(), GetBindingAction(key, nil, context())
    local old = self:Get(isPad(key) and "pad" or "keys")
    SetBinding(key, nil, where)
    if not SetBinding(key, ACTION, where) then
        if before and before ~= "" then SetBinding(key, before, where) end
        return false, "The game doesn't allow that key."
    end
    if old and old ~= key then SetBinding(old, nil, where) end
    SaveBindings(GetCurrentBindingSet())
    R:Log("keys", key .. " opens Rollsy" .. (before and before ~= "" and before ~= ACTION and ", was " .. before or ""))
    return true
end

function K:Clear(kind)
    local key = self:Get(kind)
    if not key or InCombatLockdown() then return end
    SetBinding(key, nil, context())
    SaveBindings(GetCurrentBindingSet())
end

-- "ALT-CTRL-SHIFT-META-key", the order the game uses.
local function chord(key)
    local out = ""
    if IsAltKeyDown() then out = out .. "ALT-" end
    if IsControlKeyDown() then out = out .. "CTRL-" end
    if IsShiftKeyDown() then out = out .. "SHIFT-" end
    if IsMetaKeyDown and IsMetaKeyDown() then out = out .. "META-" end
    return out .. key
end

-- The window that waits for a key ------------------------------------------------------
local ask
local function say(title, text, color)
    ask.title:SetText(title)
    ask.text:SetText(text)
    ask.text:SetTextColor(unpack(color or C.cream))
end

local function layout(replace)
    ask.replace:SetShown(replace)
    ask.again:SetShown(not ask.listening)
end

local function listen()
    ask.listening, ask.key = true, nil
    ask.from = GetTime() + 0.15 -- not the press that opened this
    layout(false)
    say("Press a key or button", "Hold Shift, Ctrl or Alt for a combination.\nOn a controller, hold a trigger.")
    ask:SetPropagateKeyboardInput(false)
    ask:EnableKeyboard(true)
    ask:EnableGamePadButton(true)
    UI.Pad:Prompts()
end

local function stop(replace)
    ask.listening = false
    layout(replace)
    -- After this press is over, so the game doesn't get it.
    C_Timer.After(0, function() if not InCombatLockdown() and not ask.listening then ask:SetPropagateKeyboardInput(true) end end)
    ask:EnableGamePadButton(UI.Pad.active ~= nil and UI.Pad.active.frame == ask)
    UI.Pad:NewPage()
end

local function take(key)
    local ok, why = K:Set(key)
    if ok then
        UI.Sound("click")
        ask:Hide()
        R.Print(K:KeyText(key) .. " now opens Rollsy.")
    else
        stop(false)
        say("That didn't work", why, C.title)
    end
end

local function pressed(raw)
    if GetTime() < ask.from then return end
    if raw == "ESCAPE" or raw == "PAD2" and chord("") == "" then return ask:Hide() end
    if MODIFIER[raw] or raw == "UNKNOWN" then return end
    local key = chord(raw)
    local name, free, action = K:Used(key)
    if not name then return take(key) end
    ask.key = free and key or nil
    stop(free)
    if free then
        local others = 0
        for _, k in ipairs({ GetBindingKey(action, nil, context()) }) do if k ~= key then others = others + 1 end end
        say(K:KeyText(key) .. " is already in use", ("It's set to: %s.%s"):format(name, others == 0 and "\nIf you replace it, that will have no key." or "\nThat has another key too."), C.title)
    else
        say(K:KeyText(key) .. " is already in use", ("It's used by: %s.\nRollsy can't share or replace it."):format(name), C.title)
    end
end

local function create()
    ask = CreateFrame("Frame", nil, UIParent)
    ask:SetAllPoints()
    ask:SetFrameStrata("FULLSCREEN_DIALOG")
    ask:EnableMouse(true)
    ask:Hide()
    local box = CreateFrame("Frame", nil, ask)
    box:SetSize(400, 170)
    box:SetPoint("CENTER", 0, 60)
    UI.Dialog(box)
    ask.title = UI.Text(box, "title", 19, C.title, "CENTER")
    ask.title:SetPoint("TOP", 0, -24) ask.title:SetWidth(360)
    ask.text = UI.Text(box, "body", 14.5, C.cream, "CENTER")
    ask.text:SetPoint("TOP", 0, -56) ask.text:SetWidth(360) ask.text:SetWordWrap(true)
    ask.replace = UI.Button(box, "Replace", "primary", function() if ask.key then take(ask.key) end end, 104)
    ask.replace:SetPoint("BOTTOMLEFT", 26, 22)
    ask.again = UI.Button(box, "Try another", "plain", listen, 112)
    ask.again:SetPoint("BOTTOM", 0, 22)
    ask.cancel = UI.Button(box, "Cancel", "plain", function() ask:Hide() end, 104)
    ask.cancel:SetPoint("BOTTOMRIGHT", -26, 22)
    UI.Pad:Scope({ frame = ask, anchor = box, rank = 4, back = function() ask:Hide() end,
        note = function() return ask.listening and "Press the button to use. B cancels" end })
    ask:SetScript("OnGamePadButtonDown", function(_, button)
        if ask.listening then pressed(button) else UI.Pad:Down(button) end
    end)
    ask:SetScript("OnKeyDown", function(self, key)
        if ask.listening then return pressed(key) end
        if key ~= "ESCAPE" then return end
        if not InCombatLockdown() then self:SetPropagateKeyboardInput(false) end
        self:Hide()
    end)
    ask:SetScript("OnMouseDown", function(_, button)
        if ask.listening and MOUSE[button] then pressed(MOUSE[button]) end
    end)
    ask:HookScript("OnHide", function() ask.listening, ask.key = false, nil R.Window:Refresh("settings") end)
end

function K:Ask()
    if InCombatLockdown() then return R.Print("key bindings can't be changed in combat.") end
    if not ask then create() end
    ask.listening = true
    ask:Show()
    listen()
end

function K:Dialog() return ask end

R:On(K, "PLAYER_REGEN_DISABLED", function() if ask then ask:Hide() end end)
R:On(K, "UPDATE_BINDINGS", function() R.Window:Refresh("settings") end)

-- The page in Settings -----------------------------------------------------------------
function K:Page(body)
    local rows = {}
    for i, def in ipairs({ { "keys", "Keyboard or mouse" }, { "pad", "Controller button" } }) do
        local kind, y = def[1], -40 - (i - 1) * 56
        local label = UI.Text(body, "bold", 15)
        label:SetPoint("TOPLEFT", 0, y) label:SetText(def[2])
        local hint = UI.Text(body, "body", 12.5, C.dim)
        hint:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -2)
        local clear = UI.Button(body, "Clear", "plain", function() K:Clear(kind) R.Window:Refresh("settings") end, 60)
        clear:SetPoint("TOPRIGHT", 0, y - 2)
        local set = UI.Button(body, "", "plain", function() K:Ask() end, 130)
        set:SetPoint("RIGHT", clear, "LEFT", -4, 0)
        rows[kind] = { set = set, clear = clear, hint = hint, Refresh = function()
            local key = K:Get(kind)
            local name = key and K:Used(key)
            set.label:SetText(key and K:KeyText(key) or "Set")
            clear:SetShown(key ~= nil)
            hint:SetText(name and "Also used by: " .. name or key and "Opens and closes Rollsy" or "Not set")
            hint:SetTextColor(unpack(name and C.title or C.dim))
        end }
    end
    local note = UI.Text(body, "body", 13.5, C.dim)
    note:SetWordWrap(true)
    note:SetPoint("TOPLEFT", 0, -160) note:SetPoint("RIGHT")
    note:SetText("Rollsy checks whether a key is in use before taking it. The controller interface keeps most buttons for itself, so a trigger combination or the main menu wheel may suit you better.")
    self.rows = rows
    return { rows.keys, rows.pad }
end
