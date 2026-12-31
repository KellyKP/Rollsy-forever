-- Who received what this session. Two columns, newest first. A reload keeps it, logging in
-- starts a new one.
local _, R = ...
local H = R:RegisterSocket("LootHistory", { services = { "LootResults", "ItemInformation", "Earnings" } })
local MAX = 500

function H:Enable()
    R:On(self, "PLAYER_ENTERING_WORLD", function(_, login)
        if login == true then wipe(R.char.history) R.Window:Refresh("history") end
    end)
    R:Listen(self, "LOOT_AWARDED", function(_, award)
        local list = R.char.history
        table.insert(list, 1, { player = award.player, class = award.class, link = award.link, time = award.time })
        while #list > MAX do table.remove(list) end
        R.Window:Refresh("history")
    end)
    R:Listen(self, "ITEM_LOADED", function() R.Window:Refresh("history") end)
end

R.Window:AddTab("history", "History", 1, function(panel)
    local UI, C = R.UI, R.UI.color
    local title = UI.Text(panel, "title", 18)
    title:SetPoint("TOPLEFT", 6, 0)
    title:SetText("Who received what")
    -- What the game already reported stays remembered, so cleared results don't come back.
    panel.clear = UI.Button(panel, "Clear", "plain", function(self)
        UI.OpenMenu(self, "Clear the loot history?", {
            { "Keep it", function() end },
            { "|cffff8060Clear it|r", function()
                wipe(R.char.history)
                R.Window:Refresh("history")
                R.Window:Splash("history", "History Cleared", nil, "abandon")
            end },
        })
    end, 74)
    panel.clear:SetPoint("TOPRIGHT", 0, 3)
    for _, h in ipairs({ { "Player", 6 }, { "Item", 180 } }) do
        local t = UI.Text(panel, "bold", 13, C.dim)
        t:SetPoint("TOPLEFT", h[2], -28)
        t:SetText(h[1])
    end
    panel.list = UI.List(panel, 32, function(row)
        row.player = UI.Text(row, "bold", 14)
        row.player:SetPoint("LEFT", 6, 0) row.player:SetWidth(166)
        row.icon = UI.Icon(row, 24)
        row.icon:SetPoint("LEFT", 180, 0)
        row.item = UI.Text(row, "body", 14)
        row.item:SetPoint("LEFT", 212, 0) row.item:SetPoint("RIGHT", -6, 0)
        row:EnableMouse(true)
        UI.ItemTooltip(row, function() return row.entry and row.entry.link end)
    end, function(row, e)
        row.player:SetText(e.player)
        local info = R:Service("ItemInformation"):Get(e.link)
        row.icon:SetItem(info and info.icon, info and info.quality)
        row.item:SetText(info and info.name or e.link:match("%[(.-)%]") or "Item")
        row.item:SetTextColor(UI.QualityColor(info and info.quality))
    end)
    panel.list:SetPoint("TOPLEFT", 0, -48)
    panel.list:SetPoint("BOTTOMRIGHT", 0, 46)
    panel.money = UI.Text(panel, "bold", 14.5, C.title)
    panel.money:SetPoint("BOTTOMLEFT", 6, 21)
    panel.worth = UI.Text(panel, "bold", 14.5, C.title, "RIGHT")
    panel.worth:SetPoint("BOTTOMRIGHT", -6, 21)
    panel.sources = UI.Text(panel, "body", 12.5, C.dim)
    panel.sources:SetPoint("BOTTOMLEFT", 6, 4)
end, function(panel)
    panel.clear:SetShown(#R.char.history > 0)
    local earned = R:Service("Earnings")
    local m = earned:Get()
    local function short(n) return math.abs(n) >= 10000 and n - math.fmod(n, 100) or n end -- no copper beside gold
    panel.money:SetText("Money earned this session: " .. earned:Text(short(earned:Net())))
    local worth = earned:LootValue()
    panel.worth:SetText("Estimated loot value: " .. earned:Text(short(worth)))
    panel.sources:SetText(("Looted %s   Quests %s   Sold %s   Spent %s"):format(earned:Text(math.max(0, m.looted)), earned:Text(m.quests), earned:Text(m.sold), earned:Text(m.spent)))
    local good = {}
    for _, e in ipairs(R.char.history) do
        if type(e) == "table" and type(e.player) == "string" and type(e.link) == "string" then good[#good + 1] = e end
    end
    panel.list:SetData(good, "Nothing yet. Items your group rolls for will show up here.", true)
end)
