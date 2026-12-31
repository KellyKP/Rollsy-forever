-- /rollsy commands, the copyable debug console, and clearly marked test rolls.
local _, R = ...
local console

local function showConsole()
    local UI, C = R.UI, R.UI.color
    if not console then
        console = CreateFrame("Frame", nil, UIParent)
        console:SetSize(620, 420)
        console:SetFrameStrata("DIALOG")
        console:EnableMouse(true)
        UI.Dialog(console)
        UI.Movable(console, "console", "CENTER", 0, 0)
        UI.CloseOnEscape(console)
        local t = UI.Text(console, "title", 18) t:SetPoint("TOPLEFT", 14, -12) t:SetText("Rollsy debug log")
        local hint = UI.Text(console, "body", 13, C.dim) hint:SetPoint("BOTTOMLEFT", 14, 14) hint:SetText("Press Ctrl+C to copy. Scroll with the mouse wheel.")
        local close = UI.Button(console, "Close", "plain", function() console:Hide() end, 80) close:SetPoint("BOTTOMRIGHT", -12, 10)
        local scroll = CreateFrame("ScrollFrame", nil, console)
        scroll:SetPoint("TOPLEFT", 14, -40) scroll:SetPoint("BOTTOMRIGHT", -14, 46)
        scroll:EnableMouseWheel(true)
        scroll:SetScript("OnMouseWheel", function(self, delta)
            self:SetVerticalScroll(math.max(0, math.min(self:GetVerticalScroll() - delta * 40, self:GetVerticalScrollRange())))
        end)
        console.box = CreateFrame("EditBox", nil, scroll)
        console.box:SetMultiLine(true)
        UI.SetFont(console.box, 13)
        console.box:SetTextColor(unpack(C.cream))
        console.box:SetWidth(588)
        console.box:SetAutoFocus(false)
        console.box:SetScript("OnEscapePressed", function() console:Hide() end)
        scroll:SetScrollChild(console.box)
    end
    console.box:SetText(R:ExportLog())
    console:Show()
    console.box:SetFocus()
    console.box:HighlightText()
end

-- Fake roll windows for trying the layout. Marked "[Test]" everywhere, never recorded,
-- and never sent to anyone.
local testID, testFrames = -1, {}
local function testRoll()
    local rolls = R:Service("Rolls")
    local ids = { 10399, 5193, 7230 }
    if next(testFrames) then
        for id, f in pairs(testFrames) do rolls:Remove(id) f:Hide() testFrames[id] = nil end
        return R.Print("test rolls cleared.")
    end
    for i, itemID in ipairs(ids) do
        R:Service("ItemInformation"):Get(itemID, function(info)
            if not info then return end
            local f = CreateFrame("Frame", nil, UIParent)
            f:SetSize(277, 67)
            f:SetPoint("BOTTOM", 0, 200 + (i - 1) * 100)
            f:SetFrameStrata("DIALOG")
            R.UI.Skin(f, { 0.12, 0.12, 0.14 }, { 0.42, 0.43, 0.46 })
            local icon = R.UI.Icon(f, 44) icon:SetPoint("LEFT", 10, 0) icon:SetItem(info.icon, info.quality)
            local t = R.UI.Text(f, "bold", 14) t:SetPoint("LEFT", 62, 0) t:SetText("[Test] " .. info.name)
            local id = testID
            testID = testID - 1
            testFrames[id] = f
            rolls:Add(id, 60000, { frame = f, name = info.name, link = info.link, quality = info.quality, canNeed = true, canGreed = true })
            rolls:Relayout()
        end)
    end
    R.Print("showing test rolls. Type /rollsy debug test again to clear them.")
end

local function testNotices()
    R:Service("ItemInformation"):Get(1482, function(info)
        if not info then return end
        local win, hundred = R.sockets.WinnerNotifications, R.sockets.PerfectRoll
        local q = R:Service("Notifications")
        if win.state == "ENABLED" then
            local rolls = {
                { player = "You", isSelf = true, class = "ROGUE", choice = "NEED", roll = 87, winner = true }, { player = "Thistle", class = "DRUID", choice = "NEED", roll = 64 },
                { player = "Cletus", class = "WARRIOR", choice = "GREED", roll = 98 }, { player = "Mirelle", class = "MAGE", choice = "PASS" },
            }
            q:Push({ duration = win:Duration(rolls), show = function() win:Show({ player = "You", isSelf = true, link = info.link, rollType = "[Test] Need", roll = 87 }, rolls) end, hide = function() win:Hide() end })
        end
        if hundred.state == "ENABLED" then
            q:Push({ duration = 6, show = function() hundred:Show({ player = "[Test] Sneaky" }) end, hide = function() hundred:Hide() end })
        end
    end)
end

-- If the game ever blocks something in Rollsy's name, keep what it was and what led to it.
local told = {}
local function blocked(_, addon, func)
    if addon ~= R.name then return end
    func = tostring(func)
    R:Record("BLOCKED", func .. (InCombatLockdown() and " (in combat)" or "") .. "\n" .. (debugstack and debugstack(2, 14, 0) or ""))
    if told[func] or func:find("RollOnLoot") then return end -- Auto-Roll explains that one itself
    told[func] = true
    R.Print("the game blocked an action. Type /rollsy debug export to copy the details.")
end
R:On({ name = "Blocked" }, "ADDON_ACTION_BLOCKED", blocked)
R:On({ name = "Blocked" }, "ADDON_ACTION_FORBIDDEN", blocked)

SLASH_ROLLSY1 = "/rollsy"
SlashCmdList.ROLLSY = function(text)
    local a, b = (text or ""):lower():match("^%s*(%S*)%s*(%S*)")
    if a == "" then Rollsy_Toggle()
    elseif a == "history" then R.Window:Open("history")
    elseif a == "config" or a == "settings" then R.Window:Open("settings")
    elseif a == "wants" or a == "wishlist" then R.Window:Open("wishlist")
    elseif a == "plan" or a == "planning" then R.Window:Open("planning")
    elseif a == "debug" and b == "" then
        R.debugOn = not R.debugOn
        R.Print("debug log " .. (R.debugOn and "on. Type /rollsy debug export to copy it." or "off."))
    elseif a == "debug" and b == "clear" then R:ClearLog() R.Print("debug log cleared.")
    elseif a == "debug" and b == "export" then showConsole()
    elseif a == "debug" and b == "test" then testRoll()
    elseif a == "debug" and b == "notices" then testNotices()
    elseif a == "debug" and b == "loot" then
        for _, id in ipairs({ 2589, 2592, 1482 }) do
            R:Service("ItemInformation"):Get(id, function(info) if info and R:API("LootFeed") then R.sockets.LootFeed:Item(info.link, id == 1482 and 1 or 3) end end)
        end
        if R:API("LootFeed") then R.sockets.LootFeed:Money(1234) end
    else
        R.Print("/rollsy opens or closes Rollsy. Also: history, config, wishlist, plan, debug, debug test, debug notices, debug loot, debug export, debug clear.")
    end
end
