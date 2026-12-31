-- A row of little dice, one per player. Each tumbles and lands on the number that player
-- really rolled: Greed before Need, low before high, so the winner is the last to land.
-- Above each die is what the player chose; whoever passed has the word instead of a die.
local _, R = ...
local UI, C = R.UI, R.UI.color
local MOST, WIDE, SIZE, HIGH = 8, 58, 30, 66
local TOP = 14 -- room for the label above the die
local LABEL = {
    NEED = { "Need", C.NEED }, OFFSPEC = { "Off-spec", C.NEED }, TRANSMOG = { "Transmog", { 0.85, 0.6, 1 } }, GREED = { "Greed", C.GREED },
}
local FIRST, STEP = 0.8, 0.22 -- seconds until the first die lands, and between dice

local function create(row)
    local d = CreateFrame("Frame", nil, row)
    d:SetSize(WIDE, HIGH)
    d.label = UI.Text(d, "body", 11.5, nil, "CENTER")
    d.label:SetPoint("TOP", 0, 0)
    d.out = UI.Text(d, "body", 12.5, { 0.6, 0.6, 0.6 }, "CENTER")
    d.out:SetPoint("CENTER", d, "TOP", 0, -TOP - SIZE / 2 - 1)
    d.face = d:CreateTexture(nil, "ARTWORK")
    d.face:SetSize(SIZE, SIZE)
    d.shine = CreateFrame("Frame", nil, d) -- where the winner's die sparkles
    d.shine:SetSize(SIZE + 4, SIZE + 4)
    d.shine:SetPoint("CENTER", d, "TOP", 0, -TOP - SIZE / 2 - 1)
    d.number = UI.Text(d, "bold", 15, nil, "CENTER")
    d.number:SetPoint("CENTER", d, "TOP", 0, -TOP - SIZE / 2 - 1)
    d.number:SetShadowOffset(0, 0)
    d.name = UI.Text(d, "body", 11, nil, "CENTER")
    d.name:SetPoint("BOTTOM", 0, 2) d.name:SetWidth(WIDE - 4)
    return d
end

local function pose(d, angle, hop)
    d.face:SetRotation(angle)
    d.face:SetPoint("TOP", 0, hop - TOP - 1)
end

local function land(d)
    d.landed = true
    pose(d, 0, 0)
    d.face:SetTexture(UI.asset .. "Die")
    d.number:SetText(d.roll)
    d.number:SetTextColor(0.23, 0.12, 0.05)
    d.number:Show()
    if d.winner then UI.Sparkle(d.shine, { sparks = 10, light = false }) end
end

-- How long Play will take for these rolls.
local function diceIn(rolls)
    local n = 0
    for i = 1, math.min(#rolls, MOST) do if rolls[i].roll then n = n + 1 end end
    return n
end
function UI.DiceTime(rolls)
    local n = diceIn(rolls)
    if n == 0 or R:Get("animation") ~= "Full" then return 0 end
    return FIRST + STEP * (n - 1) + 0.25
end

function UI.DiceRow(parent)
    local row = CreateFrame("Frame", nil, parent)
    row:SetHeight(HIGH)
    row.dice = {}

    local function finish()
        row:SetScript("OnUpdate", nil)
        for i = 1, row.count do
            local d = row.dice[i]
            if d.roll and not d.landed then land(d) end
            d:SetAlpha(d.winner and 1 or 0.6)
            d.face:SetVertexColor(1, d.winner and 0.86 or 1, d.winner and 0.45 or 1)
        end
        local done = row.done
        row.done = nil
        if done then done() end
    end

    -- rolls = { { player, class, isSelf, choice, roll or nil, winner }, ... }, best first. done() runs once
    -- every die has landed.
    function row:Play(rolls, done)
        self.count, self.done, self.time = math.min(#rolls, MOST), done, 0
        local dice = diceIn(rolls) -- always the first ones in the list
        self:SetWidth(self.count * WIDE)
        for i = 1, math.max(self.count, #self.dice) do
            local d, r = self.dice[i], i <= self.count and rolls[i] or nil
            if r then
                d = d or create(self)
                self.dice[i] = d
                d:SetPoint("LEFT", (i - 1) * WIDE, 0)
                d.roll, d.winner, d.landed = r.roll, r.winner, nil
                d.lands = FIRST + STEP * (dice - i)
                d.name:SetText(r.isSelf and "You" or r.player)
                local class = r.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[r.class]
                if class then d.name:SetTextColor(class.r, class.g, class.b) else d.name:SetTextColor(unpack(C.cream)) end
                d.face:SetTexture(UI.asset .. "DieRolling")
                d.face:SetVertexColor(1, 1, 1)
                d.number:Hide()
                UI.StopSparkle(d.shine)
                local label = r.roll and LABEL[r.choice]
                d.label:SetText(label and label[1] or "")
                if label then d.label:SetTextColor(unpack(label[2])) end
                d.face:SetShown(r.roll ~= nil)
                d.out:SetText(r.roll and "" or r.choice == "PASS" and "Passed" or "No roll")
                d:SetAlpha(r.roll and 1 or 0.6)
                pose(d, 0, 0)
                d:Show()
            elseif d then
                d:Hide()
            end
        end
        if R:Get("animation") ~= "Full" then return finish() end
        self:SetScript("OnUpdate", function(_, elapsed)
            self.time = self.time + elapsed
            local rolling = false
            for i = 1, dice do
                local d = self.dice[i]
                local left = d.lands - self.time
                if left > 0 then
                    rolling = true
                    -- Fast at first, slowing into a few last bounces.
                    pose(d, left * left * 7 + left * 4, math.abs(math.sin(left * 9)) * math.min(9, left * 12))
                elseif not d.landed then
                    land(d)
                    -- In a big group only the winner's die is heard.
                    if dice <= 5 or d.winner then UI.Sound("drop") end
                end
            end
            if not rolling then finish() end
        end)
    end
    return row
end
