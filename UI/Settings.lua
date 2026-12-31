-- Settings tab: categories on the left, options on the right.
local _, R = ...

local function specs()
    local out = { { "auto", "Detect" } }
    for i, s in ipairs(R:Service("Character").specs or {}) do out[#out + 1] = { i, s.name } end
    return out
end

local RATINGS = { { "PREFER", "Prefer" }, { "FINE", "Fine" }, { "NEVER", "Never" } }

-- Fighting style, then a list of weapon types for each hand. What is listed depends on the
-- class and style, so the page lays itself out again after every change.
local function weaponPage(body)
    local UI, C = R.UI, R.UI.color
    local prefs, class = R:Service("WeaponPreferences"), R:Service("Character").class
    local hand, layout, rows, pickers = "MAIN", nil, {}, {}
    local note = UI.Text(body, "body", 13, C.dim)
    note:SetPoint("TOPLEFT", 0, -25)
    local list = CreateFrame("Frame", nil, body)
    list:SetPoint("TOPLEFT", 0, -46) list:SetPoint("BOTTOMRIGHT")

    local function row(text, options, get, set, height)
        local f = CreateFrame("Frame", nil, list)
        f:SetHeight(height)
        local label = UI.Text(f, "bold", 14)
        label:SetPoint("LEFT")
        label:SetText(text)
        f.segment = UI.Segment(f, options, get, function(v) set(v) layout() end, height)
        f.segment:SetPoint("RIGHT")
        return f
    end
    local function place(f, y)
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", 0, y) f:SetPoint("TOPRIGHT", 0, y)
        f.segment:Refresh()
        f:Show()
    end

    local styles = prefs:Styles(class)
    local style = styles and row("I fight", styles, function() return prefs:Style() end, function(v) prefs:SetStyle(v) end, 24)

    function layout()
        local spec = R:Service("Character"):SpecName()
        note:SetText(spec and ("For %s. Each specialization keeps its own choices."):format(spec) or "Choose your specialization under General first.")
        list:SetShown(spec ~= nil)
        for _, f in pairs(rows) do f:Hide() end
        for _, f in pairs(pickers) do f:Hide() end
        local y, hands, known = 0, prefs:Hands(), false
        if style then place(style, y) y = y - 32 end
        for _, h in ipairs(hands) do known = known or h[1] == hand end
        if not known then hand = "MAIN" end
        if #hands > 1 then
            local id = #hands .. hands[2][1]
            pickers[id] = pickers[id] or row("Weapons for", hands, function() return hand end, function(v) hand = v end, 24)
            place(pickers[id], y)
            y = y - 38
        end
        for _, t in ipairs(prefs:Types(class, hand)) do
            local h, id = hand, hand .. t[1]
            rows[id] = rows[id] or row(t[2], RATINGS, function() return prefs:Rating(t[1], h) end, function(v) prefs:SetRating(t[1], h, v) end, 23)
            place(rows[id], y)
            y = y - 27
        end
    end
    return { { Refresh = layout } }
end

-- What an addon is used for, or that it isn't there.
local function plugin(found, text)
    return function() return found() and text or "Not installed. " .. text end
end

local PAGES = {
    { "General", {
        { "toggle", "advisor", "Roll advisor", "Show advice beside loot windows" },
        { "choice", "spec", "Specialization", function() return R:Service("Character"):DetectText() end, specs },
        { "choice", "reagents", "Reagents my professions use", function() return R:Service("Professions"):Text() end,
            function() return { { "NEED", "Need" }, { "GREED", "Greed" }, { "REVIEW", "Let me decide" } } end },
        { "toggle", "minimap", "Minimap button", "You can always type /rollsy" },
        { "toggle", "wheel", "Controller main menu", "Rollsy on the last page of the wheel" },
    } },
    { "Key bindings", {}, build = function(body) return R.Keybinds:Page(body) end },
    { "Weapons", {}, build = weaponPage },
    { "Automation", {
        { "choice", "autoRoll", "Rolling", function()
            local mode, auto = R:Get("autoRoll"), R:API("AutoRoll")
            if auto and auto.OffBy() then return "Off in this plan: the Lootmaster's choice" end
            return mode == "GREEDY" and "Greed on everything. Stops if you may need it" or mode and "Rolls clear Greed and Pass advice for you" or "You make every roll yourself"
        end, function() return { { false, "Manual" }, { true, "Auto-Roll" }, { "GREEDY", "Greedy" } } end },
        { "toggle", "skipAdvice", "Farm Mode", "No advice. Only stops for your wishlist" },
        { "choice", "modeStyle", "Show the mode on screen", "Click it to change mode, Shift-drag to move",
            function() return { { "OFF", "Off" }, { "TEXT", "Text" }, { "BAR", "Bar" } } end },
        { "choice", "modeSize", "Size on screen", nil, function() return { { "SMALL", "Small" }, { "MEDIUM", "Medium" }, { "LARGE", "Large" } } end },
    }, "Rollsy never rolls Need for you. Every mode waits for you on wishlist items and keeps any promise to pass. Plan items wait too, except in Farm Mode." },
    { "Notifications", {
        { "toggle", "winner", "Winner banners", "Shown for a few seconds" },
        { "toggle", "dice", "Roll the dice", "Each player's die lands before the winner shows" },
        { "toggle", "perfect", "Perfect 100 celebrations", "For anyone in the group" },
        { "toggle", "sounds", "Interface sounds", "The game's own clicks, pages and chimes" },
        { "choice", "animation", "Animation", "Full has the tumbling dice and the sparkles", function() return { { "Full", "Full" }, { "Subtle", "Subtle" }, { "Off", "Off" } } end },
        { "button", "Banner position", "Show the banner and drag it", function(self)
            local api = R:API("WinnerNotifications")
            if api then self:SetLabel(api.ToggleMover() and "Done" or "Move") end
        end, "Move" },
    } },
    { "Loot pop-ups", {
        { "choice", "lootFeed", "Show what I loot", "On screen for a few seconds, with its estimated value",
            function() return { { "ALL", "Everything" }, { "WISHLIST", "Wishlist only" }, { "OFF", "Off" } } end },
        { "button", "Position", "Also in the game's Edit Mode", function(self)
            local api = R:API("LootFeed")
            if api then self:SetLabel(api.ToggleMover() and "Done" or "Move") end
        end, "Move" },
        { "toggle", "hideLoot", "Hide the loot window", function() return R.LootWindow:Text() end },
    }, "Hiding the window only works with the game's Auto Loot, in Options, Controls. It still comes up if something can't be looted. The pop-ups show anything you loot. Wishlist items are marked in gold and show how many you have. Add materials to your wishlist to use it as a farming list." },
    { "Party awareness", {
        { "toggle", "partyPanel", "Party panel", "Shown beside the loot window" },
        { "toggle", "shareSpec", "Share my specialization", "With Rollsy users in your group" },
        { "toggle", "shareInterest", "Share my item interest", "With Rollsy users in your group" },
    } },
    { "Planning", {
        { "toggle", "shareWishlist", "Share my wishlist", "Adds your wishlist items to the active plan" },
        { "button", "Active plan", "Choose which plan is in use", function() R.Window:Open("planning") end, "Open" },
        { "toggle", "planInvites", "Allow plan invitations", "From your party or raid" },
        { "toggle", "planSync", "Sync when we regroup", "Outside instances only" },
    } },
    { "Plug-ins", {
        { "check", "journal", "Dungeon Journal", plugin(function() return R.DungeonJournal:Found() end, "Wishlist buttons and a shortcut") },
        { "check", "bootyBay", "BootyBayBroker", plugin(function() return BootyBayBrokerAPI end, "Prices for the loot value") },
        { "check", "auctionator", "Auctionator", plugin(function() return Auctionator end, "Prices for the loot value") },
    }, "Other addons Rollsy works with. Unticking one only stops Rollsy from using it; the addon itself keeps working." },
}

local BODY_WIDTH = 378 -- window 560, less its margins and the category list

local function option(parent, y, def)
    local UI, C = R.UI, R.UI.color
    local kind = def[1]
    local shift = kind == "button" and 0 or 1
    local label = UI.Text(parent, "bold", 15)
    label:SetPoint("TOPLEFT", 0, y)
    label:SetText(def[2 + shift])
    local hint, text = nil, def[3 + shift]
    if text then
        hint = UI.Text(parent, "body", 12.5, C.dim)
        hint:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -2)
        hint:SetText(type(text) == "function" and text() or text)
    end
    local key, control, height = def[2], nil, 48
    if kind == "toggle" then
        control = UI.Segment(parent, { { true, "On" }, { false, "Off" } }, function() return R:Get(key) end, function(v) R:Set(key, v) end)
    elseif kind == "check" then
        control = UI.Check(parent, function() return R:Get(key) end, function(v) R:Set(key, v) end)
    elseif kind == "choice" then
        control = UI.Segment(parent, def[5](), function()
            local v = R:Get(key)
            if key == "spec" and type(v) ~= "number" then return "auto" end
            return v
        end, function(v)
            if v == "auto" then v = nil end
            R:Set(key, v)
        end)
    else
        control = UI.Button(parent, def[5], "plain", def[4], 84)
    end
    -- Wide choices go on their own line so nothing overlaps.
    local textWidth = math.max(label:GetStringWidth(), hint and hint:GetStringWidth() or 0)
    if control:GetWidth() > 190 or control:GetWidth() + textWidth + 12 > BODY_WIDTH then
        control:SetPoint("TOPLEFT", 0, y - 36)
        height = 78
    else
        control:SetPoint("TOPRIGHT", 0, y - 2)
    end
    if type(text) == "function" then
        local refresh = control.Refresh
        function control:Refresh() hint:SetText(text()) refresh(self) end
    end
    local rule = parent:CreateTexture(nil, "ARTWORK")
    rule:SetColorTexture(C.soft[1], C.soft[2], C.soft[3], 1)
    rule:SetPoint("TOPLEFT", 0, y - height + 6) rule:SetPoint("RIGHT") rule:SetHeight(1)
    return height + 4, control
end

R.Window:AddTab("settings", "Settings", 4, function(panel)
    local UI, C = R.UI, R.UI.color
    panel.pages = {}
    for i, page in ipairs(PAGES) do
        local nav = UI.Button(panel, page[1], "plain", function() panel.page = i R.Window:Refresh("settings") end, 132)
        nav:SetHeight(32)
        nav:SetPoint("TOPLEFT", 0, -(i - 1) * 36)
        local body = CreateFrame("Frame", nil, panel)
        body:SetPoint("TOPLEFT", 150, 0)
        body:SetPoint("BOTTOMRIGHT")
        local title = UI.Text(body, "title", 18)
        title:SetPoint("TOPLEFT")
        title:SetText(page[1])
        local y, controls = -32, {}
        for _, def in ipairs(page[2]) do
            local h, control = option(body, y, def)
            controls[#controls + 1] = control
            y = y - h
        end
        if page.build then controls = page.build(body) end
        if page[3] then
            local note = UI.Text(body, "body", 13.5, C.title)
            note:SetWordWrap(true)
            note:SetPoint("TOPLEFT", 0, y - 6) note:SetPoint("RIGHT")
            note:SetText(page[3])
        end
        panel.pages[i] = { nav = nav, body = body, controls = controls }
    end
    panel.page = 1
end, function(panel)
    for i, p in ipairs(panel.pages) do
        p.nav:SetKind(i == panel.page and "primary" or "plain")
        p.body:SetShown(i == panel.page)
        for _, c in ipairs(p.controls) do if c.Refresh then c:Refresh() end end
    end
end)
