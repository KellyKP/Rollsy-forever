-- Celebrates every natural 100, winner or not. Only ever says who rolled it.
local _, R = ...
local P = R:RegisterSocket("PerfectRoll", { enabledBy = "perfect", services = { "LootResults", "Notifications" } })
local card
local SPARKS = { { -150, 70, 20 }, { 150, 84, 24 }, { -190, -10, 14 }, { 192, 0, 16 }, { -96, 116, 13 }, { 98, 120, 11 }, { -168, -80, 13 }, { 170, -76, 15 } }

local function create()
    local UI, C = R.UI, R.UI.color
    local f = CreateFrame("Frame", nil, UIParent)
    f:SetSize(300, 250)
    f:SetPoint("TOP", 0, -120)
    f:SetFrameStrata("HIGH")
    f.glow = f:CreateTexture(nil, "BACKGROUND")
    f.glow:SetTexture(UI.asset .. "Glow")
    f.glow:SetSize(420, 420)
    f.glow:SetPoint("CENTER", 0, 20)
    f.glow:SetBlendMode("ADD")
    f.glow:SetVertexColor(1, 0.8, 0.35)
    f.die = f:CreateTexture(nil, "ARTWORK")
    f.die:SetSize(150, 150)
    f.die:SetPoint("CENTER", f, "TOP", 0, -71)
    f.die:SetTexture(UI.asset .. "Cheer")
    f.wheel = f:CreateTexture(nil, "ARTWORK", nil, 1)
    f.wheel:SetSize(150, 150)
    f.wheel:SetTexture(UI.asset .. "Cartwheel")
    f.box = CreateFrame("Frame", nil, f)
    f.box:SetSize(270, 74)
    f.box:SetPoint("TOP", 0, -144)
    UI.Skin(f.box, C.panel, { 1, 0.835, 0.42 })
    f.title = UI.Text(f.box, "title", 28, { 1, 0.835, 0.42 }, "CENTER")
    f.title:SetPoint("TOP", 0, -9)
    f.title:SetText("PERFECT ROLL!")
    f.text = UI.Text(f.box, "bold", 18, C.cream, "CENTER")
    f.text:SetPoint("BOTTOM", 0, 11)

    f.sparks = {}
    for i, s in ipairs(SPARKS) do
        local t = f:CreateTexture(nil, "OVERLAY")
        t:SetTexture(UI.asset .. "Spark")
        t:SetSize(s[3] * 2, s[3] * 2)
        t:SetPoint("CENTER", s[1], s[2])
        t:SetVertexColor(1, 0.88, 0.54)
        t.twinkle = t:CreateAnimationGroup()
        t.twinkle:SetLooping("BOUNCE")
        local a = t.twinkle:CreateAnimation("Alpha")
        a:SetFromAlpha(0.25) a:SetToAlpha(1) a:SetDuration(0.5 + i * 0.07)
        f.sparks[i] = t
    end
    f:Hide()
    return f
end

-- Rollsy cartwheels in from the left and lands cheering. The two pictures blend while he is
-- still turning, both the same way up, and he hops as he lands, so one flows into the other.
local TIME, FROM, TURNS = 1.1, 260, 2
local BLEND, HOP = 0.88, 0.42 -- when the cheer starts to show, and how long the hop takes
local UPRIGHT = math.rad(145) -- the picture shows him upside down
local function part(now, from, length) return math.min(1, math.max(0, (now - from) / length)) end

local function land(f)
    f:SetScript("OnUpdate", nil)
    f.wheel:Hide()
    f.die:SetRotation(0)
    f.die:SetAlpha(1)
    f.die:SetSize(150, 150)
    f.die:SetPoint("CENTER", f, "TOP", 0, -71)
end
local function cartwheel(f)
    f.time = 0
    f.wheel:Show()
    local function step(self, elapsed)
        self.time = self.time + elapsed
        local now = self.time
        if now >= BLEND + HOP then return land(self) end
        local left = (1 - part(now, 0, TIME)) ^ 1.6 -- slows down as it arrives
        local x, turn = -left * FROM, left * TURNS * 2 * math.pi
        local p = part(now, BLEND, HOP)
        local y = -71 + math.abs(math.sin(turn)) * 14 * (1 - p) + math.sin(p * math.pi) * 16
        self.wheel:SetRotation(UPRIGHT + turn)
        self.wheel:SetPoint("CENTER", self, "TOP", x, y)
        self.wheel:SetAlpha(1 - part(now, BLEND + 0.05, 0.1))
        self.die:SetAlpha(part(now, BLEND, 0.1))
        self.die:SetRotation(turn)
        self.die:SetPoint("CENTER", self, "TOP", x, y)
        local size = 150 * (0.88 + 0.12 * p + 0.08 * math.sin(p * math.pi))
        self.die:SetSize(size, size)
    end
    step(f, 0)
    f:SetScript("OnUpdate", step)
end

function P:Show(roll)
    card = card or create()
    card.text:SetText((roll.isSelf and "You" or roll.player) .. " rolled 100!")
    local level = R:Get("animation")
    for _, s in ipairs(card.sparks) do
        s:SetShown(level ~= "Off")
        if level == "Full" then s.twinkle:Play() else s.twinkle:Stop() end
    end
    R.UI.Sound("complete")
    R.UI.FadeIn(card)
    if level == "Full" then cartwheel(card) else land(card) end
end

function P:Hide()
    if not card then return end
    for _, s in ipairs(card.sparks) do s.twinkle:Stop() end
    R.UI.FadeOut(card, 0.4)
end

function P:Enable()
    R:Listen(self, "PERFECT_ROLL", function(_, roll)
        R:Service("Notifications"):Push({ duration = 6, first = true, show = function() self:Show(roll) end, hide = function() self:Hide() end })
    end)
end
