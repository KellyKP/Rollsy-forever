-- Rollsy button on the minimap. Left-click history, right-click settings, drag to move.
local _, R = ...
local M = { name = "Minimap" }
R.Minimap = M
local button

local function place()
    local a = math.rad(R:Get("minimapAngle"))
    local r = Minimap:GetWidth() / 2 + 6
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * r, math.sin(a) * r)
end

local function create()
    local b = CreateFrame("Button", nil, Minimap)
    b:SetSize(30, 30)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(8)
    local t = b:CreateTexture(nil, "ARTWORK")
    t:SetTexture(R.UI.asset .. "Minimap")
    t:SetAllPoints()
    b:SetHighlightTexture(R.UI.asset .. "Minimap")
    b:GetHighlightTexture():SetBlendMode("ADD")
    b:GetHighlightTexture():SetAlpha(0.25)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:RegisterForDrag("LeftButton")
    b:SetScript("OnClick", function(_, mouse) R.Window:Toggle(mouse == "RightButton" and "settings" or "history") end)
    b:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local x, y = GetCursorPosition()
            local s = Minimap:GetEffectiveScale()
            R.db.settings.minimapAngle = math.deg(math.atan2(y / s - my, x / s - mx))
            place()
        end)
    end)
    b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    b:SetScript("OnEnter", function(self)
        R.UI.ShowTip(self, { { "Rollsy", nil, R.UI.color.title }, { "Left-click: loot history" }, { "Right-click: settings" } }, "BOTTOM")
    end)
    b:SetScript("OnLeave", R.UI.HideTip)
    return b
end

local function update()
    if R:Get("minimap") then
        button = button or create()
        M.button = button
        place()
        button:Show()
    elseif button then
        button:Hide()
    end
end
R:Listen(M, "READY", update)
R:Listen({ name = "MinimapSetting" }, "SETTING_CHANGED", function(_, key) if key == "minimap" then update() end end)

-- Entry in the game's addon menu next to the minimap.
function Rollsy_OnAddonCompartmentClick(_, mouse)
    if mouse == "RightButton" then R.Window:Toggle("settings") else Rollsy_Toggle() end
end

-- Key Bindings, Rollsy: a key or controller button that opens and closes the window.
BINDING_NAME_ROLLSY_TOGGLE = "Open or close Rollsy"
function Rollsy_Toggle()
    local W = R.Window
    if W.frame and W.frame:IsShown() then W.frame:Hide() else W:Open() end
end
