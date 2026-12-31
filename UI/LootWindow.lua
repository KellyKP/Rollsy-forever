-- Keeps the game's loot window out of sight while Auto Loot empties it. The window still opens
-- and works as always; it is only moved off the screen, and comes back if the bags are full, an
-- item needs an answer, or something is still there after a moment. Off unless switched on.
--
-- Only the plain frame calls are used, never the window's own versions of them, so nothing is
-- written into the game's window or its Edit Mode settings.
local _, R = ...
local W = { name = "LootWindow" }
R.LootWindow = W
local WAIT = 1 -- seconds Auto Loot gets before the window comes back
local plain = CreateFrame("Frame") -- lends its unaltered calls
local point -- where the game had put it, while it is away
local opened = 0

local function call(method, ...) return plain[method](LootFrame, ...) end

local function back()
    if not point then return end
    local p = point
    point = nil
    call("ClearAllPoints")
    call("SetPoint", unpack(p, 1, 5))
    call("SetClampedToScreen", true)
end

local function away()
    if point then return end
    local p = { call("GetPoint", 1) }
    if not p[1] then return end
    point = p
    call("SetClampedToScreen", false)
    call("ClearAllPoints")
    call("SetPoint", "TOPRIGHT", UIParent, "BOTTOMLEFT", -2000, -2000)
end

local function guard(fn)
    return function()
        local ok, err = pcall(fn)
        if not ok then R:Error("LootWindow", err) end
    end
end

local function onOpen()
    point = nil -- the game has just placed it again
    opened = opened + 1
    local this = opened
    if not R:Get("hideLoot") or not LootFrame.isAutoLoot or LootFrame.isInEditMode or LootFrame:IsProtected() then return call("SetClampedToScreen", true) end
    away()
    C_Timer.After(WAIT, guard(function() if this == opened then back() end end))
end

local function autoLoot() return GetCVarBool == nil or GetCVarBool("autoLootDefault") and true or false end

-- For the settings page: does it have what it needs?
function W:Text() return autoLoot() and "While Auto Loot empties it" or "|cffff6b5eOnly works with Auto Loot, which is off|r" end

R:Listen(W, "SETTING_CHANGED", function(_, key)
    if key == "hideLoot" and R:Get("hideLoot") and not autoLoot() then
        R.Print("hiding the loot window only works with the game's Auto Loot, and that is off. Turn it on in Options, Controls.")
    end
end)

R:Listen(W, "READY", function()
    if not LootFrame or type(LootFrame.Open) ~= "function" then return end
    hooksecurefunc(LootFrame, "Open", guard(onOpen))
    LootFrame:HookScript("OnHide", guard(back))
    R:On(W, "UI_ERROR_MESSAGE", function(_, _, text)
        if point and R.Str(text) == ERR_INV_FULL then back() end
    end)
    R:On(W, "LOOT_BIND_CONFIRM", back)
end)
