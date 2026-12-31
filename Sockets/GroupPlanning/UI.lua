-- The Planning tab: create, choose a place, pick loot, agree, finalize.
local _, R = ...
local G = R.sockets.GroupPlanning
local popup

local view, draft, loot = "plan", {}, { kind = "dungeon", filter = "me" }
local views = {}

local function go(name)
    view = name
    R.Window:Refresh("planning")
    if R.Window.current == "planning" then R.UI.Pad:NewPage() end
end

function G:ShowInvite(inv)
    local UI, C = R.UI, R.UI.color
    if not popup then
        popup = CreateFrame("Frame", nil, UIParent)
        popup:SetSize(330, 116)
        popup:SetPoint("TOP", 0, -200)
        popup:SetFrameStrata("DIALOG")
        popup:EnableMouse(true)
        UI.Dialog(popup)
        local die = popup:CreateTexture(nil, "ARTWORK")
        die:SetTexture(UI.asset .. "Mascot") die:SetSize(52, 52) die:SetPoint("TOPLEFT", 12, -10)
        popup.title = UI.Text(popup, "title", 17)
        popup.title:SetPoint("TOPLEFT", 74, -18) popup.title:SetPoint("RIGHT", -12, 0)
        popup.text = UI.Text(popup, "body", 13.5, C.dim)
        popup.text:SetPoint("TOPLEFT", 74, -40) popup.text:SetPoint("RIGHT", -12, 0)
        local no = UI.Button(popup, "Decline", "plain", function() popup:Hide() G:Answer(popup.id, false) end, 148)
        no:SetPoint("BOTTOMLEFT", 12, 12)
        local yes = UI.Button(popup, "Join plan", "primary", function() popup:Hide() G:Answer(popup.id, true) go("plan") R.Window:Open("planning") R.Window:Splash("planning", "You're In", popup.name, "write") end, 148)
        yes:SetPoint("BOTTOMRIGHT", -12, 12)
        popup:Hide()
        -- B puts it away without an answer; the Planning tab still offers it.
        UI.Pad:Scope({ frame = popup, rank = 2, back = function() popup:Hide() end })
    end
    popup.id, popup.name = inv.id, inv.name
    popup.title:SetText("Join " .. inv.name .. "?")
    popup.text:SetText(inv.from .. " invited you to plan loot together.")
    UI.Sound("invite")
    popup:Show()
end

local function placeName(id)
    local p = R:Service("LootLibrary"):Place(id)
    return p and p.name or "No dungeon chosen"
end

-- With `back`, the page gets an arrow at its top left that runs it.
local function heading(parent, text, sub, back)
    local x = back and 42 or 2
    if back then parent.back = R.UI.Back(parent, back) end
    local t = R.UI.Text(parent, "title", 19)
    t:SetPoint("TOPLEFT", x, back and not sub and -7 or 0)
    t:SetText(text or "")
    local s = R.UI.Text(parent, "body", 13.5, R.UI.color.dim)
    s:SetPoint("TOPLEFT", x, -23)
    s:SetText(sub or "")
    return t, s
end

-- The plan ---------------------------------------------------------------------------
local STATE = { AGREED = { "Agreed", "gold" }, PROPOSED = { "Proposed", "GREED" }, UNRESOLVED = { "Unresolved", "REVIEW" } }

local function you(name) return name == G.Me() and "You" or name end
local function picker(item, name) return you(name) .. (item.greed[name] and " (Greed)" or "") end

views.plan = {
    build = function(f)
        local UI, C = R.UI, R.UI.color
        f.title, f.sub = heading(f)
        f.add = UI.Button(f, "Add loot", "primary", function() loot.place = G:Active().place go(loot.place and "loot" or "place") end, 90)
        f.add:SetPoint("TOPRIGHT", 0, -2)
        f.invite = UI.Button(f, "Invite", "plain", function()
            local n = 0
            for _, name in ipairs(R:Service("Roster").order) do if G:Invite(G:Active(), name) then n = n + 1 end end
            R.Print(n > 0 and (n .. " invited.") or "nobody else here has Rollsy and is missing from the plan.")
        end, 70)
        f.invite:SetPoint("RIGHT", f.add, "LEFT", -6, 0)
        for _, h in ipairs({ { "Item", 6 }, { "Picked by", 216 }, { "Agreed recipient", 330 } }) do
            local t = UI.Text(f, "bold", 12.5, C.dim)
            t:SetPoint("TOPLEFT", h[2], -48)
            t:SetText(h[1])
        end
        f.list = UI.List(f, 40, function(row)
            row.icon = UI.Icon(row, 26) row.icon:SetPoint("LEFT", 4, 0)
            row.name = UI.Text(row, "body", 13) row.name:SetPoint("TOPLEFT", 36, -6) row.name:SetWidth(174)
            row.source = UI.Text(row, "body", 11.5, C.dim) row.source:SetPoint("BOTTOMLEFT", 36, 6) row.source:SetWidth(174)
            row.who = UI.Text(row, "body", 12.5) row.who:SetPoint("LEFT", 216, 0) row.who:SetWidth(108)
            row.to = UI.Text(row, "bold", 13) row.to:SetPoint("TOPLEFT", 330, -6) row.to:SetWidth(90)
            row.state = UI.Text(row, "bold", 11.5) row.state:SetPoint("BOTTOMLEFT", 330, 6)
            row.yes = UI.Button(row, "Agree", "primary", function() R:API("Agreements").Answer(G:Active(), row.entry.id, true) end, 50)
            row.no = UI.Button(row, "No", "plain", function() R:API("Agreements").Answer(G:Active(), row.entry.id, false) end, 32)
            row.pick = UI.Button(row, "Propose", "plain", function(self)
                local item = row.entry
                local entries = {}
                for i, name in ipairs(item.interested) do
                    entries[i] = { picker(item, name), function() R:API("Agreements").Propose(G:Active(), item.id, name) end }
                end
                entries[#entries + 1] = { "Not decided", function() R:API("Agreements").Propose(G:Active(), item.id, nil) end }
                UI.OpenMenu(self, "Who should get it?", entries)
            end, 64)
            row.no:SetPoint("RIGHT", -2, 0) row.yes:SetPoint("RIGHT", row.no, "LEFT", -3, 0) row.pick:SetPoint("RIGHT", -2, 0)
            row:EnableMouse(true)
            UI.ItemTooltip(row, function() return row.entry and row.entry.id end)
        end, function(row, item)
            local plan = G:Active()
            local info = R:Service("ItemInformation"):Get(item.id)
            local place, boss = R:Service("LootLibrary"):Source(item.id, plan.place)
            row.icon:SetItem(info and info.icon, info and info.quality)
            row.name:SetText(info and info.name or "Item " .. item.id)
            row.name:SetTextColor(UI.QualityColor(info and info.quality))
            row.source:SetText(place == plan.place and boss or "Extra item")
            local who = {}
            for i, name in ipairs(item.interested) do who[i] = picker(item, name) end
            row.who:SetText(table.concat(who, ", "))
            local state, recipient, waiting = R:API("Agreements").Status(plan, item)
            row.to:SetText(recipient and (you(recipient) .. (state == "AGREED" and "" or "?")) or "Not decided")
            row.state:SetText(STATE[state][1])
            row.state:SetTextColor(unpack(C[STATE[state][2]]))
            local mine = false
            for _, name in ipairs(waiting or {}) do if name == G.Me() then mine = true end end
            local open = not G:Finalized(plan)
            row.yes:SetShown(open and mine and state == "PROPOSED") row.no:SetShown(open and mine and state == "PROPOSED")
            row.pick:SetShown(open and not row.yes:IsShown() and G:Lootmaster(plan) == G.Me())
        end)
        f.list:SetPoint("TOPLEFT", 0, -66) f.list:SetPoint("BOTTOMRIGHT", 0, 62)
        f.note = UI.Text(f, "body", 12.5, C.dim)
        f.note:SetPoint("BOTTOMLEFT", 2, 38) f.note:SetPoint("RIGHT", -2, 0)
        f.vote = UI.Button(f, "Lootmaster", "plain", function() go("vote") end, 92) f.vote:SetPoint("BOTTOMLEFT", 0, 0)
        f.new = UI.Button(f, "New plan", "plain", function() draft = {} go("create") end, 80) f.new:SetPoint("LEFT", f.vote, "RIGHT", 6, 0)
        f.switch = UI.Button(f, "Switch plan", "plain", function(self)
            local entries = {}
            for i, plan in ipairs(G:Plans()) do
                entries[i] = { plan.name, function() R:Set("activePlan", plan.id) go("plan") end }
            end
            -- Leaving can't be undone alone, so ask. The last one out deletes the plan.
            local plan = G:Active()
            local last = #G:Members(plan) <= 1
            entries[#entries + 1] = { last and "|cffff8060Delete this plan|r" or "|cffff8060Leave this plan|r", function()
                UI.OpenMenu(self, (last and "Delete %s?" or "Leave %s?"):format(plan.name), {
                    { "Keep it", function() end },
                    { last and "|cffff8060Delete|r" or "|cffff8060Leave|r", function()
                        local empty = #G:Members(plan) <= 1
                        G:Leave(plan)
                        go("plan")
                        R.Window:Splash("planning", empty and "Plan Deleted" or "You Left", plan.name, "abandon")
                    end },
                })
            end }
            UI.OpenMenu(self, "Switch plan", entries)
        end, 92)
        f.switch:SetPoint("LEFT", f.new, "RIGHT", 6, 0)
        f.auto = UI.Button(f, "Auto-roll: on", "plain", function(self)
            local plan = G:Active()
            local off = G:NoAutoRoll(plan)
            local function pick(allowed)
                return function()
                    if G:SetAutoRoll(plan, allowed) then
                        R.Window:Splash("planning", allowed and "Auto-Rolling Allowed" or "Auto-Rolling Off", allowed and "Everyone chooses for themselves" or "For everyone in this plan", "write")
                    end
                end
            end
            UI.OpenMenu(self, "Automatic rolling in this plan", {
                { "Everyone chooses" .. (off and "" or "  (now)"), pick(true) }, { "Off for everyone" .. (off and "  (now)" or ""), pick(false) },
            })
        end, 112)
        f.auto:SetPoint("LEFT", f.switch, "RIGHT", 6, 0)
        f.final = UI.Button(f, "Finalize plan", "primary", function(self)
            local plan = G:Active()
            local left = G:Undecided(plan)
            local function lock()
                if not G:Finalize(plan) then return end
                go("plan")
                R.Window:Splash("planning", "Plan Finalized", "It's locked until you reopen it", "complete")
            end
            if left == 0 then return lock() end
            UI.OpenMenu(self, left == 1 and "1 item isn't agreed yet" or left .. " items aren't agreed yet", {
                { "Keep editing", function() end }, { "Finalize anyway", lock },
            })
        end, 108)
        f.reopen = UI.Button(f, "Reopen plan", "plain", function()
            if G:Reopen(G:Active()) then R.Window:Splash("planning", "Plan Reopened", "You can change it again", "write") end
        end, 108)
        f.reopen:SetPoint("BOTTOMRIGHT", 0, 0)
        f.again = UI.Button(f, "Send again", "plain", function() G:Resend(G:Active()) end, 94)
        f.again:SetPoint("TOPRIGHT", 0, -2)
        f.again.padTip = function(self)
            local _, _, missing = G:Delivery(G:Active())
            UI.ShowTip(self, { { "Not confirmed yet", nil, C.title }, { table.concat(missing, ", ") } }, "BOTTOM")
        end
        f.again:HookScript("OnEnter", f.again.padTip)
        f.again:HookScript("OnLeave", UI.HideTip)
        f.final:SetPoint("BOTTOMRIGHT", 0, 0)
    end,
    refresh = function(f)
        local plan = G:Active()
        local master = G:Lootmaster(plan)
        f.title:SetText(plan.name)
        local members = #G:Members(plan)
        f.sub:SetText(("%s  -  %s  -  Lootmaster: %s"):format(placeName(plan.place), members == 1 and "1 member" or members .. " members", master and you(master) or "not chosen"))
        local items = G:Items(plan)
        table.sort(items, function(a, b) return a.id < b.id end)
        f.list:SetData(items, "Press Add loot and pick what you're after. Everyone's picks show up here.", true)
        -- A finalized plan is locked, so nothing that edits it is offered.
        local locked, mine = G:Finalized(plan), master == G.Me()
        f.add:SetShown(not locked) f.invite:SetShown(not locked)
        f.final:SetShown(not locked) f.final:SetEnabled(mine)
        f.reopen:SetShown(locked and mine)
        local have, others = G:Delivery(plan)
        f.again:SetShown(locked and mine and have < others)
        local off = G:NoAutoRoll(plan) and master ~= nil
        f.auto:SetShown(mine) f.auto:SetLabel(off and "Auto-roll: off" or "Auto-roll: on")
        local voting = not G:Locked(plan, "V")
        f.vote:SetShown(voting)
        f.new:ClearAllPoints()
        if voting then f.new:SetPoint("LEFT", f.vote, "RIGHT", 6, 0) else f.new:SetPoint("BOTTOMLEFT", 0, 0) end
        local ends = off and "Automatic rolling is off." or "Everyone still rolls for themselves."
        local note = off and "Agreements are advice. The Lootmaster turned automatic rolling off." or "Agreements are advice. Everyone still makes their own roll."
        if G:IsStale(plan) then note = "|cfff0a27cThis copy may be outdated. It updates when you meet the group outside an instance.|r"
        elseif locked and not master then note = "|cffe9b44cLocked.|r The Lootmaster left. Choose a new one, who can reopen the plan."
        elseif locked then note = "|cffe9b44cFinalized and locked.|r " .. (mine and (others > 0 and ("%d of %d others have it."):format(have, others) or "Reopen it to make changes.") or "Only the Lootmaster can reopen it.") .. " " .. ends
        elseif not master then note = "Pick a Lootmaster next. They suggest who gets what." end
        f.note:SetText(note)
    end,
}

-- No plan yet ------------------------------------------------------------------------
views.none = {
    build = function(f)
        heading(f, "Plan loot with your group", "Agree on who gets what before the pull.")
        f.new = R.UI.Button(f, "Create a plan", "primary", function() draft = {} go("create") end, 130)
        f.new:SetPoint("TOPLEFT", 0, -56)
        f.wait = R.UI.Button(f, "Join", "plain", function() for id, inv in pairs(G.invites) do G:Answer(id, true) go("plan") R.Window:Splash("planning", "You're In", inv.name, "write") break end end, 260)
        f.wait:SetPoint("TOPLEFT", 0, -94)
    end,
    refresh = function(f)
        local _, inv = next(G.invites)
        f.wait:SetShown(inv ~= nil)
        if inv then f.wait:SetLabel("Join " .. inv.name) end
    end,
}

-- Create -----------------------------------------------------------------------------
views.create = {
    build = function(f)
        local UI, C = R.UI, R.UI.color
        heading(f, "Create a plan", nil, function() go("plan") end)
        local a = UI.Text(f, "bold", 13) a:SetPoint("TOPLEFT", 2, -42) a:SetText("Group name")
        f.name = UI.Input(f, "Optional", 256) f.name:SetPoint("TOPLEFT", 0, -60)
        f.name.onChange = function(t) draft.name = t end
        local b = UI.Text(f, "bold", 13) b:SetPoint("TOPLEFT", 270, -42) b:SetText("Dungeon or raid")
        f.place = UI.Button(f, "Choose", "plain", function() loot.from = "create" go("place") end, 256)
        f.place:SetPoint("TOPLEFT", 268, -60)
        local c = UI.Text(f, "bold", 13) c:SetPoint("TOPLEFT", 2, -98) c:SetText("Invite from your group")
        f.list = UI.List(f, 32, function(row)
            row.name = UI.Text(row, "bold", 14) row.name:SetPoint("LEFT", 6, 0)
            row.info = UI.Text(row, "body", 13, C.dim, "RIGHT") row.info:SetPoint("RIGHT", -72, 0)
            row.pick = UI.Button(row, "Invite", "plain", function()
                draft.skip = draft.skip or {}
                draft.skip[row.entry.name] = not draft.skip[row.entry.name]
                R.Window:Refresh("planning")
            end, 62)
            row.pick:SetPoint("RIGHT", -2, 0)
        end, function(row, e)
            row.name:SetText(e.name)
            row.info:SetText(e.has and "" or "No Rollsy found")
            row.pick:SetShown(e.has)
            local on = not (draft.skip and draft.skip[e.name])
            row.pick:SetKind(on and "primary" or "plain")
            row.pick:SetLabel(on and "Invited" or "Invite")
        end)
        f.list:SetPoint("TOPLEFT", 0, -118) f.list:SetPoint("BOTTOMRIGHT", 0, 40)
        f.ok = UI.Button(f, "Create", "primary", function()
            -- A name is optional: typing is slow with a controller.
            local name = strtrim(draft.name or "")
            if name == "" then name = draft.place and placeName(draft.place) or G.Me() .. "'s plan" end
            local plan, why = G:NewPlan(name, draft.place)
            if not plan then return R.Print(why) end
            for _, name in ipairs(R:Service("Roster").order) do
                if not (draft.skip and draft.skip[name]) then G:Invite(plan, name) end
            end
            G:ShareWishlist(plan)
            f.name:SetText("")
            draft = {}
            go("plan")
            R.Window:Splash("planning", "Plan Created", plan.name, "write")
        end, 100)
        f.ok:SetPoint("BOTTOMRIGHT")
    end,
    refresh = function(f)
        f.place:SetLabel(draft.place and placeName(draft.place) or "Choose")
        local rows = {}
        for _, name in ipairs(R:Service("Roster").order) do
            rows[#rows + 1] = { name = name, has = R:Service("Communication").peers[name] ~= nil }
        end
        f.list:SetData(rows, IsInInstance() and "Invitations work outside instances." or "Join a group to invite people. You can also start alone and invite later.", true)
    end,
}

-- Choose a place ---------------------------------------------------------------------
views.place = {
    build = function(f)
        local UI, C = R.UI, R.UI.color
        heading(f, "Where are you going?", nil, function()
            go(loot.from == "create" and "create" or loot.place and "loot" or "plan")
        end)
        f.kind = UI.Segment(f, { { "dungeon", "Dungeons" }, { "raid", "Raids" } }, function() return loot.kind end, function(v) loot.kind = v R.Window:Refresh("planning") end)
        f.kind:SetPoint("TOPLEFT", 0, -40)
        f.find = UI.Input(f, "Find by name", 250) f.find:SetPoint("TOPRIGHT", 0, -40)
        f.find.onChange = function() R.Window:Refresh("planning") end
        f.list = UI.List(f, 34, function(row)
            row.head = UI.Text(row, "bold", 13, C.dim) row.head:SetPoint("BOTTOMLEFT", 2, 6)
            row.b = {}
            for i = 1, 2 do
                local b = UI.Button(row, "", "plain", function(self)
                    if loot.from == "create" then draft.place = self.place go("create")
                    else loot.place = self.place go("loot") end
                end, 252)
                b:SetHeight(30)
                b:SetPoint("LEFT", (i - 1) * 258, 0)
                b.label:ClearAllPoints() b.label:SetPoint("LEFT", 9, 0)
                b.level = UI.Text(b, "body", 13, C.dim, "RIGHT") b.level:SetPoint("RIGHT", -9, 0)
                row.b[i] = b
            end
        end, function(row, e)
            row.rule:Hide()
            row.head:SetText(e.head or "")
            for i, b in ipairs(row.b) do
                local p = e[i]
                b:SetShown(p ~= nil)
                if p then
                    b.place = p.id
                    b.label:SetText(p.name)
                    b.level:SetText(p.size and p.size .. " players" or p.minLevel .. "-" .. p.maxLevel)
                end
            end
        end)
        f.list:SetPoint("TOPLEFT", 0, -76) f.list:SetPoint("BOTTOMRIGHT")
    end,
    refresh = function(f)
        f.kind:Refresh()
        local text, level = strtrim(f.find:GetText()):lower(), R:Service("Character").level
        local near, far = {}, {}
        for _, p in ipairs(R:Service("LootLibrary"):Places(loot.kind)) do
            if p.name:lower():find(text, 1, true) then
                local t = loot.kind == "dungeon" and level >= p.minLevel and level <= p.maxLevel and near or far
                t[#t + 1] = p
            end
        end
        local rows = {}
        local function put(head, list)
            if #list == 0 then return end
            rows[#rows + 1] = { head = head }
            for i = 1, #list, 2 do rows[#rows + 1] = { list[i], list[i + 1] } end
        end
        put(("Around your level (%d)"):format(level), near)
        put(loot.kind == "raid" and "Raids" or (#near > 0 and "Other dungeons" or "Dungeons"), far)
        f.list:SetData(rows, "No match.", true)
    end,
}

-- Pick loot --------------------------------------------------------------------------
views.loot = {
    build = function(f)
        local UI, C = R.UI, R.UI.color
        f.place = UI.Button(f, "", "plain", function() loot.from = nil go("place") end, 214) f.place:SetPoint("TOPLEFT", 38, -1) f.place:SetHeight(32)
        f.back = UI.Back(f, function() f.find:SetText("") go("plan") end)
        f.filter = UI.Segment(f, { { "me", "For me" }, { "gear", "All gear" }, { "recipes", "Recipes" } }, function() return loot.filter end, function(v)
            loot.filter = v R.Window:Refresh("planning")
        end)
        f.filter:SetPoint("TOPRIGHT", 0, -3)
        f.list = UI.List(f, 36, function(row)
            row.head = UI.Text(row, "title", 15, C.title) row.head:SetPoint("BOTTOMLEFT", 2, 7)
            row.icon = UI.Icon(row, 26) row.icon:SetPoint("LEFT", 4, 0)
            row.name = UI.Text(row, "bold", 13.5) row.name:SetPoint("TOPLEFT", 38, -4) row.name:SetWidth(232)
            row.sub = UI.Text(row, "body", 12, C.dim) row.sub:SetPoint("BOTTOMLEFT", 38, 4) row.sub:SetWidth(180)
            row.also = UI.Text(row, "body", 12, C.dim, "RIGHT") row.also:SetPoint("BOTTOMRIGHT", -166, 4) row.also:SetWidth(130)
            row.want = UI.Segment(row, { { "NEED", "Need" }, { "GREED", "Greed" } }, function()
                return row.entry and row.entry.id and G:Active() and G:Preference(G:Active(), G.Me(), row.entry.id)
            end, function(v) G:SetWant(G:Active(), row.entry.id, v) end)
            row.want:SetPoint("RIGHT", -34, 0)
            row.remove = UI.Button(row, "x", "plain", function() G:SetWant(G:Active(), row.entry.id, nil) end, 28)
            row.remove:SetPoint("RIGHT", -2, 0)
            UI.Tooltip(row.remove, "Remove")
            row:EnableMouse(true)
            UI.ItemTooltip(row, function() return row.entry and row.entry.id end)
        end, function(row, e)
            local plan, item = G:Active(), e.id ~= nil
            row.head:SetText(e.head or "")
            for _, k in ipairs({ "icon", "name", "sub", "also", "want", "remove" }) do row[k]:SetShown(item) end
            if not item then return end
            local info = R:Service("ItemInformation"):Get(e.id)
            row.icon:SetItem(info and info.icon, info and info.quality)
            row.name:SetText(info and info.name or "Loading...")
            row.name:SetTextColor(UI.QualityColor(info and info.quality))
            local slot = info and info.equippable and _G[info.equipLoc] or info and "Recipe or other" or ""
            row.sub:SetText(slot .. (e.from and " from " .. e.from or ""))
            local others = {}
            for _, name in ipairs(G:Members(plan)) do if name ~= G.Me() and G:Wants(plan, name, e.id) then others[#others + 1] = name .. (G:Preference(plan, name, e.id) == "GREED" and " (Greed)" or "") end end
            row.also:SetText(#others > 0 and "Also " .. table.concat(others, ", ") or "")
            row.want:Refresh()
            row.remove:SetShown(G:Wants(plan, G.Me(), e.id))
        end)
        f.list:SetPoint("TOPLEFT", 0, -38) f.list:SetPoint("BOTTOMRIGHT", 0, 52)
        local t = UI.Text(f, "bold", 12.5) t:SetPoint("BOTTOMLEFT", 2, 32) t:SetText("Add an item from anywhere else")
        f.find = UI.Input(f, "Search by name, or shift-click a link", 524) f.find:SetPoint("BOTTOMLEFT")
        f.find.onChange = function() R.Window:Refresh("planning") end
        f.find.onEnter = function(text)
            local id = R.ItemID(text)
            if id and G:Active() and not G:Wants(G:Active(), G.Me(), id) then G:SetWant(G:Active(), id, R:API("Advisor") and R:API("Advisor").Prefer(id) or "NEED") end
            if id then f.find:SetText("") end
            R.Window:Refresh("planning")
        end
        R.LinkInput(f.find)
    end,
    refresh = function(f)
        local plan, lib, items = G:Active(), R:Service("LootLibrary"), R:Service("ItemInformation")
        if not plan.place and loot.place then plan.place = loot.place end
        local place = lib:Place(loot.place)
        f.place:SetLabel(placeName(loot.place))
        f.filter:Refresh()
        local rows, text = {}, strtrim(f.find:GetText())
        local empty = "Nothing here for this filter."
        if #text >= 3 and not R.ItemID(text) then
            local hits, count, learning = lib:Search(text)
            empty = lib:SearchText(count, #hits, learning)
            for _, id in ipairs(hits) do
                local from = lib:Source(id, loot.place)
                rows[#rows + 1] = { id = id, from = from ~= loot.place and placeName(from) or nil }
            end
        elseif place then
            local char, suit = R:Service("Character"), R:Service("Suitability")
            local function fits(id)
                if loot.filter ~= "me" then return true end
                local info = items:Get(id)
                if not info then return true end -- still loading; shown until known
                if not suit:ClassCanUse(char.class, char.level, info) then return false end
                if R:Service("WeaponPreferences"):Refusal(info, char.spec) then return false end
                return not char.spec or info.effect or suit:Suits(char.class, char.spec, info)
            end
            local extra = {}
            for _, item in ipairs((G:Items(plan))) do
                if lib:Source(item.id, plan.place) ~= plan.place then extra[#extra + 1] = item.id end
            end
            local function group(head, ids, all)
                local first = true
                for _, id in ipairs(ids or {}) do
                    if all or fits(id) then
                        if first then rows[#rows + 1] = { head = head } first = false end
                        rows[#rows + 1] = { id = id }
                    end
                end
            end
            group("Extra items", extra, true)
            for _, boss in ipairs(place.bosses) do
                group(boss.name .. (boss.rare and " (rare spawn)" or ""), loot.filter == "recipes" and boss.recipes or loot.filter ~= "recipes" and boss.gear or nil)
            end
            if loot.filter ~= "recipes" then group("Trash", place.trash) end
        end
        f.list:SetData(rows, empty, true)
    end,
}

-- Lootmaster vote --------------------------------------------------------------------
views.vote = {
    build = function(f)
        local UI, C = R.UI, R.UI.color
        heading(f, "Choose a Lootmaster", "They keep the plan and suggest recipients. They can't roll for anyone.", function() go("plan") end)
        f.list = UI.List(f, 40, function(row)
            row.name = UI.Text(row, "bold", 15) row.name:SetPoint("LEFT", 8, 0)
            row.votes = UI.Text(row, "body", 13.5, C.dim, "RIGHT") row.votes:SetPoint("RIGHT", -84, 0)
            row.vote = UI.Button(row, "Vote", "plain", function()
                local name = row.entry.name
                if not row.entry.mine then R:API("Lootmaster").Vote(G:Active(), name) end
                go("plan")
                R.Window:Splash("planning", "Vote Counted", "You voted for " .. (name == G.Me() and "yourself" or name))
            end, 74)
            row.vote:SetPoint("RIGHT", -2, 0)
        end, function(row, e)
            row.name:SetText(you(e.name) .. (e.master and "  (Lootmaster)" or ""))
            row.name:SetTextColor(unpack(e.master and C.title or C.cream))
            row.votes:SetText(e.votes == 1 and "1 vote" or e.votes .. " votes")
            row.vote:SetKind(e.mine and "primary" or "plain") row.vote:SetLabel(e.mine and "Your vote" or "Vote")
        end)
        f.list:SetPoint("TOPLEFT", 0, -48) f.list:SetPoint("BOTTOMRIGHT", 0, 30)
        f.note = UI.Text(f, "body", 13, C.dim) f.note:SetPoint("BOTTOMLEFT", 2, 7)
    end,
    refresh = function(f)
        local plan, api = G:Active(), R:API("Lootmaster")
        local votes, cast = api.Tally(plan)
        local rows, master, mine = {}, api.Of(plan), api.MyVote(plan)
        for _, name in ipairs(G:Members(plan)) do
            rows[#rows + 1] = { name = name, votes = votes[name] or 0, master = name == master, mine = name == mine }
        end
        f.list:SetData(rows, "", true)
        f.note:SetText(("%d of %d have voted. More than half decides."):format(cast, #rows))
    end,
}

R.Window:AddTab("planning", "Planning", 3, function(panel)
    panel.views = {}
end, function(panel)
    local plan = G:Active()
    if not plan and view ~= "create" and not (view == "place" and loot.from == "create") then view = "none"
    elseif plan and view == "none" then view = "plan" end
    -- Someone may have locked or reopened the plan while one of its pages was open.
    if plan and ((G:Finalized(plan) and (view == "loot" or (view == "place" and loot.from ~= "create") or (view == "vote" and G:Locked(plan, "V"))))) then view = "plan" end
    if view == "loot" and not loot.place then loot.place = plan.place end
    local f = panel.views[view]
    if not f then
        f = CreateFrame("Frame", nil, panel)
        f:SetAllPoints()
        panel.views[view] = f
        views[view].build(f)
    end
    for name, other in pairs(panel.views) do other:SetShown(name == view) end
    views[view].refresh(f)
end)
G.Views = { Go = go, Loot = loot, Draft = function() return draft end }
