-- Shows on the screen that Rollsy is rolling by itself, so nobody forgets it is on: as loose
-- text, or as a small bar in the style of the minimap header, in three sizes.
-- Click it to change the mode, hold Shift to drag it. Gone in Manual mode.
local _, R = ...
local M = { name = "ModeText" }
local MODES = { { false, "Manual" }, { true, "Auto-Roll" }, { "GREEDY", "Greedy" } }
local text

local function modeName()
    local now = R:Get("autoRoll")
    for _, m in ipairs(MODES) do if m[1] == now then return m[2] .. (R:Get("skipAdvice") and ", Farm Mode" or "") end end
end

local function choose(self)
    local entries = {}
    for i, m in ipairs(MODES) do
        entries[i] = { m[2] .. (m[1] == R:Get("autoRoll") and "  (now)" or ""), function() R:Set("autoRoll", m[1]) end }
    end
    local skip = R:Get("skipAdvice")
    entries[#entries + 1] = { skip and "Turn off Farm Mode" or "Turn on Farm Mode", function() R:Set("skipAdvice", not skip) end }
    R.UI.OpenMenu(self, "Automatic rolling", entries)
end

local function create()
    local UI, C = R.UI, R.UI.color
    text = CreateFrame("Button", nil, UIParent)
    text:SetFrameStrata("MEDIUM")
    -- The bar: a thin bronze line around near-black, like the one above the minimap.
    text.bar = {}
    for i, c in ipairs({ { 0, 0, 0, 0.9 }, { 0.5, 0.39, 0.22, 1 }, { 0.05, 0.04, 0.03, 0.9 } }) do
        local t = text:CreateTexture(nil, "BACKGROUND", nil, i)
        t:SetPoint("TOPLEFT", i - 1, 1 - i) t:SetPoint("BOTTOMRIGHT", 1 - i, i - 1)
        t:SetColorTexture(c[1], c[2], c[3], c[4])
        text.bar[i] = t
    end
    text.die = text:CreateTexture(nil, "ARTWORK")
    text.die:SetTexture(UI.asset .. "DieRolling")
    text.name = UI.Text(text, "bold", 13, { 0.1, 1, 0.1 })
    text.name:SetText("Rollsy")
    text.bar[4], text.bar[5] = text.die, text.name
    local glow = text:CreateTexture(nil, "HIGHLIGHT")
    glow:SetPoint("TOPLEFT", 2, -2) glow:SetPoint("BOTTOMRIGHT", -2, 2)
    glow:SetColorTexture(1, 0.85, 0.5, 0.12)
    text.label = UI.Text(text, "bold", 13)
    text:SetScript("OnClick", function(self) UI.Sound("click") UI.HideTip() choose(self) end)
    text:SetScript("OnEnter", function(self)
        local auto = R:API("AutoRoll")
        local master = auto and auto.OffBy()
        UI.ShowTip(self, { { master and "Automatic rolling is off in this plan" or "Rollsy is rolling for you", nil, C.title }, { master and "Decided by the Lootmaster, " .. master or "Your mode: " .. modeName() }, { "Click to change or stop it" }, { "Shift-drag to move this" }, { "It never rolls Need", nil, C.dim } }, "BOTTOM")
    end)
    text:SetScript("OnLeave", UI.HideTip)
    UI.Movable(text, "modeText", "TOP", 0, -40, true)
end

-- Is an open roll waiting for the player?
local function waiting()
    local auto, advisor = R:API("AutoRoll"), R:API("Advisor")
    if not auto or not advisor then return false end
    for id, roll in pairs(R:Service("Rolls").active) do
        local result = advisor.Result(id)
        if result and auto.Paused(roll, result) then return true end
    end
    return false
end

-- Sizes change the font, not the scale, so the place on the screen stays the same.
local SIZE = { SMALL = 1, MEDIUM = 1.25, LARGE = 1.6 }
local function update()
    local UI, C, style = R.UI, R.UI.color, R:Get("modeStyle")
    if not R:Get("autoRoll") or style == "OFF" then
        if text then text:Hide() end
        return
    end
    if not text then create() end
    local auto = R:API("AutoRoll")
    local off = auto and auto.OffBy() ~= nil
    local bar, k, paused = style == "BAR", SIZE[R:Get("modeSize")] or SIZE.MEDIUM, not off and waiting()
    for _, part in ipairs(text.bar) do part:SetShown(bar) end
    UI.SetFont(text.label, 13 * k)
    text.label:ClearAllPoints()
    if bar then
        text:SetSize(((off or R:Get("skipAdvice")) and 212 or 150) * k, 19 * k)
        UI.SetFont(text.name, 13 * k)
        text.die:SetSize(14 * k, 14 * k)
        text.die:SetPoint("LEFT", 5 * k, 0) text.name:SetPoint("LEFT", 23 * k, 0)
        text.label:SetPoint("RIGHT", -7 * k, 0)
        text.label:SetText(off and "Off by Lootmaster" or paused and "Your call" or modeName())
    else
        text.label:SetPoint("CENTER")
        text.label:SetText("Rollsy: " .. (off and "Off by Lootmaster" or modeName() .. (paused and " (your call)" or "")))
        text:SetSize(text.label:GetStringWidth() + 12, 13 * k + 8)
    end
    text.label:SetTextColor(unpack((paused or off) and C.REVIEW or bar and C.cream or C.title))
    text:Show()
end

R:Listen(M, "READY", update)
R:Listen(M, "SETTING_CHANGED", function(_, key) if key == "autoRoll" or key == "skipAdvice" or key == "modeStyle" or key == "modeSize" then update() R.Window:Refresh("settings") end end)
for _, m in ipairs({ "PLAN_CHANGED", "ROSTER_CHANGED" }) do R:Listen(M, m, update) end
R:Listen(M, "ADVICE", update)
R:Listen(M, "ROLL_ENDED", update)

-- For the tests.
function M:Frame() return text end
R.ModeText = M
