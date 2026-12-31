-- Who else in the group may want the item. Works without anyone else running Rollsy:
-- then it only claims what a class can use, never a spec or an upgrade.
local _, R = ...
local P = R:RegisterSocket("PartyAwareness", {
    enabledBy = "partyPanel",
    services = { "Rolls", "Roster", "ItemInformation", "Suitability", "Communication", "Character" },
    optional = { "Agreements", "GroupPlanning", "Advisor" },
})
P.specs, P.interest = {}, {}
local panels, pool = {}, {}
local MAX_ROWS = 6
local ORDER = { ["Agreed recipient"] = 1, ["Planned for them"] = 1.3, ["Asked for this"] = 1.5, ["Main-spec upgrade"] = 2, ["Wishlist item"] = 3, ["Main-spec suitable"] = 4, ["Off-spec suitable"] = 5, ["Class compatible"] = 6 }

-- Reason a group member may want this item, or nil.
function P:Reason(member, info)
    local suit, requests = R:Service("Suitability"), R:API("Requests")
    if requests and requests.Has(member.name, info.id) then return "Planned for them" end
    if requests and requests.Fits(member.name, info) then return "Asked for this" end
    if not info.equippable then return nil end
    local told = self.interest[info.id] and self.interest[info.id][member.name]
    if told == "MAIN" then return "Main-spec upgrade" elseif told == "NONE" then return nil end
    local planning = R:API("GroupPlanning")
    if planning and planning.Wants(member.name, info.id) then return "Wishlist item" end
    if told == "OFF" then return "Off-spec suitable" end
    if not member.class or not suit:ClassCanUse(member.class, UnitLevel and R.Num(UnitLevel(member.unit)), info) then return nil end
    local spec = self.specs[member.name]
    local other
    for i = 1, suit:SpecCount(member.class) do
        if suit:Suits(member.class, i, info) then
            if spec == i then return "Main-spec suitable" end
            other = true
        end
    end
    if other then return spec and "Off-spec suitable" or "Class compatible" end
end

function P:Evaluate(info)
    local rows = {}
    local agreements = R:API("Agreements")
    local deal = agreements and agreements.ForItem(info.id)
    for _, name in ipairs(R:Service("Roster").order) do
        local member = R:Service("Roster").members[name]
        local reason = deal and deal.recipient == name and "Agreed recipient" or self:Reason(member, info)
        if reason then rows[#rows + 1] = { name = name, reason = reason, class = member.class } end
    end
    table.sort(rows, function(a, b)
        if ORDER[a.reason] ~= ORDER[b.reason] then return ORDER[a.reason] < ORDER[b.reason] end
        return a.name < b.name
    end)
    return rows
end

local function create()
    local UI = R.UI
    local p = CreateFrame("Frame", nil, UIParent)
    p:SetFrameStrata("DIALOG")
    UI.Skin(p, UI.color.panel, UI.color.line, 0.95, 0.4)
    p.lines = {}
    return p
end

function P:Show(roll)
    local info = roll.link and R:Service("ItemInformation"):Peek(roll.link)
    local rows = info and self:Evaluate(info) or {}
    local p = panels[roll.id]
    if #rows == 0 then
        if p then p:Hide() p.hasRows = false end
        return
    end
    if not p then p = table.remove(pool) or create() panels[roll.id] = p end
    local n = math.min(#rows, MAX_ROWS)
    local nameWidth = 40
    for i = 1, math.max(n, #p.lines) do
        local line, row = p.lines[i], rows[i]
        if row and i <= n then
            if not line then
                line = { name = R.UI.Text(p, "bold", 12), why = R.UI.Text(p, "body", 12, R.UI.color.dim) }
                line.name:SetPoint("TOPLEFT", 8, -5 - (i - 1) * 14)
                p.lines[i] = line
            end
            line.name:SetWidth(0)
            line.name:SetText(row.name)
            local color = row.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[row.class]
            if color then line.name:SetTextColor(color.r, color.g, color.b) else line.name:SetTextColor(unpack(R.UI.color.cream)) end
            local why = row.reason
            if i == n and #rows > n then why = why .. "  (+" .. (#rows - n) .. " more)" end
            line.why:SetText(why)
            nameWidth = math.max(nameWidth, math.min(92, line.name:GetStringWidth()))
            line.name:Show() line.why:Show()
        elseif line then
            line.name:Hide() line.why:Hide()
        end
    end
    local width = 0
    for i = 1, n do
        local line = p.lines[i]
        line.name:SetWidth(nameWidth + 2)
        line.why:ClearAllPoints()
        line.why:SetPoint("LEFT", line.name, "RIGHT", 8, 0)
        width = math.max(width, line.why:GetStringWidth())
    end
    p:SetSize(nameWidth + width + 28, n * 14 + 10)
    p.hasRows = true
    self:Place(roll.id)
end

function P:Place(rollID)
    local p = panels[rollID]
    if not p or not p.hasRows then return end
    local frame = R:Service("Rolls"):NativeFrame(rollID)
    if not frame then p:Hide() return end
    p:SetScale(frame:GetEffectiveScale() / UIParent:GetEffectiveScale())
    p:ClearAllPoints()
    -- Right of the window; on the left if that would leave the screen.
    local right = R.Num(frame:GetRight())
    if right and (right + 6 + p:GetWidth()) * frame:GetEffectiveScale() > GetScreenWidth() * UIParent:GetEffectiveScale() then
        p:SetPoint("TOPRIGHT", frame, "TOPLEFT", -6, 0)
    else
        p:SetPoint("TOPLEFT", frame, "TOPRIGHT", 6, 0)
    end
    p:Show()
end

function P:ShareSpec(target)
    local spec = R:Service("Character").spec
    if R:Get("shareSpec") and spec then
        R:Service("Communication"):SendMessage("SPEC", { { spec } }, target, "spec")
    end
end

function P:Refresh()
    for _, roll in pairs(R:Service("Rolls").active) do self:Show(roll) end
end

function P:Enable()
    local comm = R:Service("Communication")
    comm:OnMessage("SPEC", self, function(_, sender, rows)
        local spec = tonumber(rows[1] and rows[1][1])
        local member = R:Service("Roster").members[sender]
        if spec and member and spec >= 1 and spec <= math.max(3, R:Service("Suitability"):SpecCount(member.class)) and spec % 1 == 0 then
            self.specs[sender] = spec
            self:Refresh()
        end
    end)
    comm:OnMessage("INTEREST", self, function(_, sender, rows)
        local id, level = tonumber(rows[1] and rows[1][1]), rows[1] and rows[1][2]
        if id and (level == "MAIN" or level == "OFF" or level == "NONE") then
            self.interest[id] = self.interest[id] or {}
            self.interest[id][sender] = level
            self:Refresh()
        end
    end)
    local show = function(_, roll) self:Show(roll) end
    R:Listen(self, "ROLL_STARTED", show)
    R:Listen(self, "ADVICE", function(_, roll, result)
        self:Show(roll)
        -- Outside instances, tell other Rollsy users whether this is an upgrade.
        if not roll.test and result.sure and R:Get("shareInterest") and roll.link then
            local level = result.action == "NEED" and "MAIN" or result.action == "GREED" and "OFF" or "NONE"
            if roll.told ~= level then
                roll.told = level
                comm:SendMessage("INTEREST", { { R.ItemID(roll.link), level } }, nil, "interest" .. roll.id)
            end
        end
    end)
    R:Listen(self, "ROLL_ENDED", function(_, roll)
        local p = panels[roll.id]
        if p then p:Hide() p.hasRows = false panels[roll.id] = nil pool[#pool + 1] = p end
        local id = R.ItemID(roll.link)
        if id then self.interest[id] = nil end
    end)
    R:Listen(self, "ROLLS_MOVED", function() for id in pairs(panels) do self:Place(id) end end)
    R:Listen(self, "ITEM_LOADED", self.Refresh)
    R:Listen(self, "PLAN_CHANGED", self.Refresh)
    R:Listen(self, "REQUESTS_CHANGED", self.Refresh)
    R:Listen(self, "PEER_FOUND", function(_, name) self:ShareSpec(name) end)
    R:Listen(self, "CHARACTER_CHANGED", function()
        if self.sharedSpec ~= R:Service("Character").spec then
            self.sharedSpec = R:Service("Character").spec
            self:ShareSpec()
        end
    end)
    R:Listen(self, "ROSTER_CHANGED", function()
        for name in pairs(self.specs) do if not R:Service("Roster"):Has(name) then self.specs[name] = nil end end
        self:Refresh()
    end)
    self.sharedSpec = R:Service("Character").spec
    self:Refresh()
end

function P:Disable()
    R:Service("Communication"):Forget(self)
    for id, p in pairs(panels) do p:Hide() panels[id] = nil pool[#pool + 1] = p end
end
P.api = {}
