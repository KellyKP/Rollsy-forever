-- Personal Wishlist, saved per character.
local _, R = ...
local L = R:RegisterSocket("Wishlist", { services = { "ItemInformation", "LootLibrary", "Character", "Professions" }, optional = { "GroupPlanning" } })
local STATES = { { "NEED", "Need" }, { "GREED", "Greed" } }
local VALID = { NEED = true, GREED = true }

local function find(id)
    for i, e in ipairs(R.char.wishlist) do if e.id == id then return i, e end end
end

local function changed()
    R:Send("WISHLIST_CHANGED")
    R.Window:Refresh("wishlist")
end

function L:Set(id, state)
    local i, e = find(id)
    if state == nil then
        if i then table.remove(R.char.wishlist, i) changed() end
    elseif VALID[state] then
        if e then e.state = state else table.insert(R.char.wishlist, { id = id, state = state }) end
        changed()
    end
end

-- A new item starts with what Rollsy recommends for it: Greed for a Greed or Pass, otherwise
-- Need. The details may still have to load; then it is corrected, unless the player chose first.
function L:Add(id)
    if find(id) then return end
    local function pick()
        local advisor = R:API("Advisor")
        return advisor and advisor.Prefer(id) or "NEED"
    end
    self:Set(id, pick())
    local _, mine = find(id)
    local items = R:Service("ItemInformation")
    if items:Get(id) then return end
    items:Get(id, function(info)
        local _, e = find(id)
        if info and e == mine and not e.chosen then self:Set(id, pick()) end
    end)
end

function L:Initialize()
    for i = #R.char.wishlist, 1, -1 do
        local e = R.char.wishlist[i]
        if type(e) == "table" and e.state == "WANT" then e.state = "GREED" end -- its name before 0.20.1
        if type(e) ~= "table" or type(e.id) ~= "number" or not VALID[e.state] then table.remove(R.char.wishlist, i) end
    end
end

function L:Enable()
    R:Listen(self, "ITEM_LOADED", function() R.Window:Refresh("wishlist") end)
    R:Listen(self, "SEARCH_READY", function() R.Window:Refresh("wishlist") end)
    -- An item you were after comes off the list when you win it. Things that stack stay: you may
    -- be farming them.
    R:Listen(self, "LOOT_AWARDED", function(_, award)
        local _, e = find(award.itemID)
        local info = award.itemID and R:Service("ItemInformation"):Get(award.itemID)
        if award.isSelf and e and not (info and info.stack > 1) then
            self:Set(award.itemID, nil)
            R.Print(("you got %s, so it's off your wishlist."):format(tostring(award.link or R:Service("ItemNames"):Name(award.itemID) or "an item")))
        end
    end)
end

L.api = {
    State = function(id) local _, e = find(id) return e and e.state end,
    Set = function(id, state) L:Set(id, state) end,
    Add = function(id) L:Add(id) end,
    Items = function() return R.char.wishlist end,
}

R.Window:AddTab("wishlist", "Wishlist", 2, function(panel)
    local UI, C = R.UI, R.UI.color
    panel.show = "MINE"
    panel.pick = UI.Segment(panel, { { "MINE", "My wishlist" }, { "RECIPES", "Missing recipes" } }, function() return panel.show end, function(v)
        panel.show = v
        R:Service("Professions"):Forget()
        R.Window:Refresh("wishlist")
    end)
    panel.pick:SetPoint("TOPLEFT", 0, 0)
    -- Only there if that addon is. Rollsy closes, so a controller has one window to work with.
    panel.journal = UI.Button(panel, "Dungeon Journal", "plain", function() R.DungeonJournal:Open() end)
    panel.journal:SetHeight(28)
    panel.journal:SetPoint("TOPRIGHT", 0, 0)
    local input = UI.Input(panel, "Shift-click an item, or type its name", 424)
    input:SetPoint("TOPLEFT", 0, -36)
    panel.input = input
    local add = UI.Button(panel, "Add", "primary", function() input.onEnter(input:GetText()) end, 92)
    add:SetPoint("TOPRIGHT", 0, -36)
    panel.add = add
    input.onEnter = function(text)
        local id = R.ItemID(text) or R:Service("ItemNames"):Exact(text)
        if id then L:Add(id) input:SetText("") end
        R.Window:Refresh("wishlist")
    end
    input.onChange = function() R.Window:Refresh("wishlist") end
    R.LinkInput(input)

    panel.list = UI.List(panel, 38, function(row)
        row.icon = UI.Icon(row, 26)
        row.icon:SetPoint("LEFT", 4, 0)
        row.name = UI.Text(row, "body", 14)
        row.name:SetPoint("LEFT", 38, 0)
        row.states = UI.Segment(row, STATES, function() return row.entry and L.api.State(row.entry.id) end, function(v)
            local id = row.entry.id
            L:Set(id, v)
            local _, e = find(id)
            e.chosen = true
        end)
        row.states:SetPoint("RIGHT", -36, 0)
        row.name:SetPoint("RIGHT", row.states, "LEFT", -8, 0)
        row.remove = UI.Button(row, "x", "plain", function() L:Set(row.entry.id, nil) end, 28)
        row.remove:SetPoint("RIGHT", -2, 0)
        UI.Tooltip(row.remove, "Remove")
        row:EnableMouse(true)
        UI.ItemTooltip(row, function() return row.entry and row.entry.id end)
    end, function(row, e)
        local info = R:Service("ItemInformation"):Get(e.id)
        row.icon:SetItem(info and info.icon, info and info.quality)
        local name = info and info.name or R:Service("ItemNames"):Name(e.id) or "Item " .. e.id
        local where = e.found and R:Service("LootLibrary"):Where(e.id, R:Service("Character").level) or ""
        local bags = not e.found and info and info.stack > 1 and R:Service("Earnings"):InBags(e.id) or 0
        if bags > 0 then where = bags .. " in bags" end
        row.name:SetText(where ~= "" and name .. "  |cffa89f8c" .. where .. "|r" or name)
        row.name:SetTextColor(UI.QualityColor(info and info.quality))
        row.states:Refresh()
        row.remove:SetShown(L.api.State(e.id) ~= nil)
    end)
    panel.list:SetPoint("TOPLEFT", 0, -74)
    panel.list:SetPoint("BOTTOMRIGHT", 0, 24)
    local note = UI.Text(panel, "body", 12.5, C.dim)
    note:SetPoint("BOTTOMLEFT", 2, 0)
    panel.note = note

    panel.recipes = UI.List(panel, 42, function(row)
        row.icon = UI.Icon(row, 28)
        row.icon:SetPoint("LEFT", 4, 0)
        row.name = UI.Text(row, "body", 14) row.name:SetPoint("TOPLEFT", 42, -6)
        row.where = UI.Text(row, "body", 12, C.dim) row.where:SetPoint("BOTTOMLEFT", 42, 6)
        row.add = UI.Button(row, "Add", "plain", function()
            local id = row.entry.id
            local on = L.api.State(id)
            if on then L:Set(id, nil) else L:Add(id) end
        end, 70)
        row.add:SetPoint("RIGHT", -2, 0)
        row.skill = UI.Text(row, "bold", 13, C.dim, "RIGHT") row.skill:SetPoint("RIGHT", row.add, "LEFT", -10, 0) row.skill:SetWidth(118)
        row.name:SetPoint("RIGHT", row.skill, "LEFT", -6, 0) row.where:SetPoint("RIGHT", row.skill, "LEFT", -6, 0)
        row:EnableMouse(true)
        UI.ItemTooltip(row, function() return row.entry and row.entry.id end)
    end, function(row, e)
        local info = R:Service("ItemInformation"):Get(e.id)
        row.icon:SetItem(info and info.icon, info and info.quality)
        row.name:SetText(e.name)
        row.name:SetTextColor(UI.QualityColor(info and info.quality))
        row.where:SetText(R:Service("LootLibrary"):Where(e.id, R:Service("Character").level))
        local ready = e.state == "LEARN"
        row.skill:SetText(ready and "Learn now" or e.needed and e.profession .. " " .. e.needed or e.profession)
        row.skill:SetTextColor(unpack(ready and C.title or C.dim))
        local on = L.api.State(e.id) ~= nil
        row.add:SetKind(on and "primary" or "plain") row.add:SetLabel(on and "Added" or "Add")
    end)
    panel.recipes:SetPoint("TOPLEFT", 0, -38)
    panel.recipes:SetPoint("BOTTOMRIGHT", 0, 24)
end, function(panel)
    local mine = panel.show == "MINE"
    panel.pick:Refresh()
    panel.journal:SetShown(R.DungeonJournal:CanOpen())
    for _, part in ipairs({ panel.input, panel.add, panel.list }) do part:SetShown(mine) end
    panel.recipes:SetShown(not mine)
    panel.note:SetText(mine and "Being on this list never makes Rollsy recommend Need by itself." or "Dungeon and raid drops only. Trainers, vendors and other enemies aren't listed.")
    if not mine then
        local prof = R:Service("Professions")
        local rows, loading = prof:Missing()
        return panel.recipes:SetData(rows, #prof:Names() == 0 and "No crafting professions found on this character."
            or loading and "Looking through the loot lists..." or "Nothing missing for your professions.", true)
    end
    local text = strtrim(panel.input:GetText())
    if #text >= 3 and not R.ItemID(text) then
        local lib = R:Service("LootLibrary")
        local hits, count, learning = lib:Search(text)
        local rows = {}
        for _, id in ipairs(hits) do rows[#rows + 1] = { id = id, found = true } end
        panel.list:SetData(rows, lib:SearchText(count, #rows, learning), true)
        if #rows > 0 then panel.note:SetText(lib:SearchText(count, #rows) or count == 1 and "1 match." or count .. " matches.") end
    else
        panel.list:SetData(R.char.wishlist, "Add an item you're after. Rollsy will remind you when it drops.", true)
    end
end)
