-- Rollsy on the controller's main menu wheel, in an empty slice of its last page.
--
-- The wheel has no way for addons to join in. Writing Rollsy into its list would make the game
-- treat the whole wheel as Rollsy's doing and block other entries. So Rollsy only reads the
-- wheel, draws its own icon over a free slice, and notices when that slice was picked.
--
-- Closing the wheel hands the controller's buttons back to the game, so that must not count as
-- Rollsy's doing either, or they could be blocked in a fight. Rollsy asks the game's own state
-- driver to hide it, which is made for this, and then checks that the buttons are still the
-- game's own. If they ever aren't, it stops closing the wheel. In combat the player presses B.
local _, R = ...
local UI, C = R.UI, R.UI.color
local M = { name = "Wheel" }
R.Wheel = M

local PAGE, RADIUS = 3, 130
local ORDER = { 3, 4, 6, 7, 8, 2, 1, 5 } -- slices to try, the top one first
local LABEL = { { 60, 0 }, { 30, 45 }, { 0, 52 }, { -30, 45 }, { -60, 0 }, { -30, -45 }, { 0, -52 }, { 30, -45 } }
local wheel, icon, over

-- The game may fill a slice in a later patch, so look for a free one each time.
local function slice()
    local page = wheel.mainMenuPages and wheel.mainMenuPages[PAGE]
    if not page or not page.buttons or not R:Get("wheel") then return nil end
    for _, i in ipairs(ORDER) do if page.buttons[i] == nil then return i end end
end

local function here() return wheel:IsShown() and wheel.currentMainMenuPageIndex == PAGE and slice() or nil end

local function create()
    icon = CreateFrame("Frame", nil, UIParent)
    icon:SetFrameStrata("DIALOG")
    icon:SetSize(46, 46)
    icon.face = icon:CreateTexture(nil, "ARTWORK")
    icon.face:SetTexture(UI.asset .. "Mascot")
    icon.face:SetAllPoints()
    icon.label = UI.Text(icon, "body", 14, C.title, "CENTER")
    icon:Hide()
end

function M:Update()
    local at = wheel and here()
    if not at then
        if icon then icon:Hide() end
        return
    end
    if not icon then create() end
    local turn = math.rad((at - 1) * 45)
    icon:SetFrameLevel(wheel:GetFrameLevel() + 20)
    icon:SetScale(wheel:GetEffectiveScale() / UIParent:GetEffectiveScale())
    icon:ClearAllPoints()
    icon:SetPoint("CENTER", wheel.Background, "CENTER", RADIUS * math.cos(turn), RADIUS * math.sin(turn))
    icon.label:ClearAllPoints()
    icon.label:SetPoint("CENTER", icon, "CENTER", LABEL[at][1], LABEL[at][2])
    icon.label:SetText(self.stays and "Press B" or "Rollsy")
    icon.label:SetTextColor(unpack((over == at or self.picked) and C.cream or C.title))
    icon:Show()
end

-- Who last wrote to the controller's button list: nil if the game, or an addon's name.
-- Second result: false if there was nothing to look at.
local function touchedBy()
    local shared = GamepadSharedUtility
    local manager = shared and shared.InputBindingManager
    if not manager or not issecurevariable or not manager.activeBindings then return nil, false end
    local function by(t, k)
        local ok, who = issecurevariable(t, k)
        return not ok and tostring(who) or nil
    end
    local found = by(manager, "currentCoreBindingActive")
    for key, binding in pairs(manager.activeBindings) do
        found = found or by(manager.activeBindings, key) or by(binding, "isActive")
    end
    return found, true
end

-- True if the wheel was closed.
local function close()
    if InCombatLockdown() or not R:Get("wheelCloses") or not RegisterStateDriver or not UnregisterStateDriver then return false end
    local before, readable = touchedBy()
    if not readable then
        R:Log("wheel", "left open: can't check the controller's buttons")
        return false
    end
    local ok, err = pcall(RegisterStateDriver, wheel, "visibility", "hide")
    pcall(UnregisterStateDriver, wheel, "visibility") -- or the wheel could never open again
    if not ok then R:Error("wheel", err) end
    local after = touchedBy()
    M.result = after and after ~= before and "touched by " .. after or "clean"
    R.char.wheelResult = M.result .. ", " .. date("%H:%M:%S") -- so a reload doesn't lose it
    R:Log("wheel", "closed, buttons " .. M.result .. (before and " (before: " .. before .. ")" or ""))
    if after == R.name and before ~= R.name then
        R:Set("wheelCloses", false)
        R.Print("closing the main menu for you isn't safe here, so from now on press B. Please type /reload once.")
    end
    return not wheel:IsShown()
end

local function pick()
    M.picked = true
    M:Update()
    -- Once the game is done with this press.
    C_Timer.After(0, function()
        M.stays = wheel:IsShown() and not close()
        M:Update()
        Rollsy_Toggle()
    end)
end

local function attach()
    if wheel or not GamepadRadial or not GamepadRadial.ActivateRadial then return end
    wheel = GamepadRadial
    local update = function() M:Update() end
    hooksecurefunc(wheel, "ActivateRadial", update)
    hooksecurefunc(wheel, "BeginSelection", function(self, index)
        over = index
        -- The game greys out an empty slice.
        if index == here() and self.SegmentHighlight then self.SegmentHighlight:SetDesaturated(false) end
        M:Update()
    end)
    -- Letting go of the stick picks the slice; clicking the stick cancels.
    hooksecurefunc(wheel, "EndSelection", function(self)
        local picked = over
        over = nil
        if picked and picked == here() and not self.isCancelled then return pick() end
        M:Update()
    end)
    wheel:HookScript("OnShow", function() over, M.picked, M.stays = nil, nil, nil M:Update() UI.Pad:Refresh() end)
    wheel:HookScript("OnHide", function() over, M.picked, M.stays = nil, nil, nil M:Update() UI.Pad:Refresh() end)
end

-- The wheel uses the same buttons, so Rollsy waits until it is closed.
function M:Busy() return wheel ~= nil and wheel:IsShown() or false end
function M:Icon() return icon end

R:Listen(M, "READY", attach)
R:On(M, "ADDON_LOADED", attach)
R:Listen(M, "SETTING_CHANGED", function(_, key) if key == "wheel" then M:Update() end end)
