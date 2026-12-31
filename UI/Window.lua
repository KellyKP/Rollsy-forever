-- The one Rollsy window. Sockets add their own tabs; this file only hosts them.
local _, R = ...
local W = { name = "Window", tabs = {} }
R.Window = W

function W:AddTab(key, label, order, build, refresh)
    self.tabs[#self.tabs + 1] = { key = key, label = label, order = order, build = build, refresh = refresh }
    table.sort(self.tabs, function(a, b) return a.order < b.order end)
end

local function create()
    local UI = R.UI
    local f = CreateFrame("Frame", nil, UIParent)
    f:SetSize(560, UI.HEADER + 402)
    f:SetFrameStrata("HIGH")
    f:SetToplevel(true)
    f:EnableMouse(true)
    UI.Panel(f, "Rollsy", function() f:Hide() end)
    UI.Movable(f, "window", "CENTER", 0, 40)
    UI.CloseOnEscape(f)

    local last
    for _, tab in ipairs(W.tabs) do
        tab.button = UI.Tab(f, tab.label, function() W:Open(tab.key) end)
        if last then tab.button:SetPoint("LEFT", last, "RIGHT", 3, 0) else tab.button:SetPoint("TOPLEFT", f, "BOTTOMLEFT", 12, -3) end
        last = tab.button
        tab.panel = CreateFrame("Frame", nil, f)
        tab.panel:SetPoint("TOPLEFT", 16, -UI.HEADER)
        tab.panel:SetPoint("BOTTOMRIGHT", -16, 12)
        tab.panel:Hide()
    end
    f:Hide()
    f:SetScript("OnShow", function() UI.Sound("open") end)
    f:SetScript("OnHide", function() UI.Sound("close") end)
    -- The tabs hang below the window, so the controller's prompts go under them.
    UI.Pad:Scope({ frame = f, rank = 1, below = -38, back = function() f:Hide() end, tab = function(step)
        local at = 1
        for i, tab in ipairs(W.tabs) do if tab.key == W.current then at = i end end
        UI.Sound("tab")
        W:Open(W.tabs[(at - 1 + step) % #W.tabs + 1].key)
    end })
    return f
end

-- News that needs no answer: a card over the current page that leaves by itself. Clicks go
-- through it, so it never holds anyone up. Shown only while that tab is open.
local splash
function W:Splash(tab, title, text, sound)
    if not self.frame or not self.frame:IsShown() or self.current ~= tab then return end
    local UI, C = R.UI, R.UI.color
    if not splash then
        splash = CreateFrame("Frame", nil, self.frame)
        splash:SetPoint("CENTER", 0, -30)
        splash:SetFrameLevel(self.frame:GetFrameLevel() + 60)
        UI.Dialog(splash)
        local die = splash:CreateTexture(nil, "ARTWORK")
        die:SetSize(68, 68) die:SetPoint("TOP", 0, -12)
        splash.die = die
        splash.title = UI.Text(splash, "title", 24, C.title, "CENTER") splash.title:SetPoint("TOP", 0, -82)
        splash.text = UI.Text(splash, "body", 14, C.cream, "CENTER") splash.text:SetPoint("TOP", 0, -114)
        splash.count = 0
        splash:Hide()
    end
    UI.Sound(sound or "select")
    splash.die:SetTexture(UI.asset .. (sound == "complete" and "Cheer" or "Mascot"))
    splash.title:SetText(title)
    splash.text:SetText(text or "")
    splash:SetSize(math.min(500, math.max(280, splash.title:GetStringWidth() + 60, splash.text:GetStringWidth() + 60)), text and 146 or 122)
    splash.count = splash.count + 1
    splash.tab = tab
    local mine = splash.count
    UI.FadeIn(splash, 0.2)
    C_Timer.After(2, function() if splash.count == mine then UI.FadeOut(splash, 0.35) end end)
end

-- For the tests.
function W:SplashText() return splash and splash:IsShown() and splash.title:GetText() or nil end

function W:Refresh(key)
    if not self.frame or not self.frame:IsShown() or (key and key ~= self.current) then return end
    for _, tab in ipairs(self.tabs) do
        if tab.key == self.current and tab.refresh then
            local ok, err = pcall(tab.refresh, tab.panel)
            if not ok then R:Error("window " .. tab.key, err) end
        end
    end
    R.UI.Pad:Refresh()
end

function W:Open(key)
    self.frame = self.frame or create()
    R.UI.CloseMenu()
    self.current = key or self.current or "history"
    if splash and splash.tab ~= self.current then splash.count = splash.count + 1 splash:Hide() end
    for _, tab in ipairs(self.tabs) do
        local on = tab.key == self.current
        tab.button:SetActive(on)
        if on then
            self.frame.section:SetText(tab.label)
            self.frame.portrait:SetTexture(R.UI.asset .. "Portrait" .. tab.label) -- each page has its own Rollsy
        end
        if on and not tab.built then
            tab.built = true
            local ok, err = pcall(tab.build, tab.panel)
            if not ok then R:Error("window " .. tab.key, err) end
        end
        tab.panel:SetShown(on)
    end
    self.frame:Show()
    self:Refresh()
    R.UI.Pad:NewPage()
end

function W:Toggle(key)
    if self.frame and self.frame:IsShown() and self.current == key then self.frame:Hide() else self:Open(key) end
end
