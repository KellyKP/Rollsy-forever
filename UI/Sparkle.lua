-- A short celebration on one of Rollsy's own frames: a light that sweeps across it, sparks that
-- fly off its edge, and a soft glow behind it. Follows the Animation setting: Full shows
-- everything, Subtle only the glow, Off nothing. Drawing only, and it stops by itself.
local _, R = ...
local UI = R.UI
local GOLD = { 1, 0.88, 0.54 }
local SWEEP, REST = 0.7, 0.35 -- seconds the light takes; how strong the glow stays

local function create(frame)
    local s = CreateFrame("Frame", nil, frame)
    s:SetAllPoints()
    s:EnableMouse(false)
    s.sparks = {}
    s.back = CreateFrame("Frame", nil, frame)
    s.back:SetAllPoints()
    s.glow = s.back:CreateTexture(nil, "BACKGROUND")
    s.glow:SetTexture(UI.asset .. "Glow")
    s.glow:SetBlendMode("ADD")
    s.glow:SetPoint("CENTER")
    -- The light stays inside the frame.
    s.clip = CreateFrame("Frame", nil, s)
    s.clip:SetPoint("TOPLEFT", 4, -4) s.clip:SetPoint("BOTTOMRIGHT", -4, 4)
    s.clip:SetClipsChildren(true)
    s.light = s.clip:CreateTexture(nil, "OVERLAY")
    s.light:SetTexture(UI.asset .. "Glow")
    s.light:SetBlendMode("ADD")
    s:Hide()
    s.back:Hide()
    return s
end

local function spark(s, i)
    local t = s.sparks[i]
    if not t then
        t = s:CreateTexture(nil, "OVERLAY")
        t:SetTexture(UI.asset .. "Spark")
        t:SetBlendMode("ADD")
        s.sparks[i] = t
    end
    return t
end

local function stop(s)
    s:SetScript("OnUpdate", nil)
    s:Hide()
end

function UI.StopSparkle(frame)
    local s = frame.sparkle
    if s then stop(s) s.back:Hide() end
end

-- how = { color, sparks = how many, glow = true to light up behind the frame, light = false for no sweep }
function UI.Sparkle(frame, how)
    UI.StopSparkle(frame)
    local mode = R:Get("animation")
    if mode == "Off" then return end
    local s = frame.sparkle or create(frame)
    frame.sparkle = s
    local color, w, h = how.color or GOLD, frame:GetWidth(), frame:GetHeight()
    local level = frame:GetFrameLevel()
    if how.glow then
        s.back:SetFrameLevel(math.max(0, level - 1))
        s.glow:SetSize(w + 150, h + 120)
        s.glow:SetVertexColor(color[1], color[2], color[3])
        s.glow:SetAlpha(REST)
        s.back:Show()
    end
    if mode ~= "Full" then return end

    s:SetFrameLevel(level + 6)
    s.light:SetSize(90, h * 2.4)
    s.light:SetVertexColor(1, 0.95, 0.8)
    local count, longest = how.sparks or 0, how.light == false and 0 or SWEEP
    for i = 1, math.max(count, #s.sparks) do
        local t = spark(s, i)
        t:Hide()
        if i <= count then
            -- Spread around the edge, each a little different.
            local angle = (i - 1 + math.random() * 0.8) / count * 2 * math.pi
            t.x, t.y = math.cos(angle), math.sin(angle)
            t.far, t.size = 16 + math.random() * 34, 12 + math.random() * 16
            t.wait, t.life = math.random() * 0.45, 0.7 + math.random() * 0.6
            longest = math.max(longest, t.wait + t.life)
            local c = i % 2 == 0 and color or GOLD
            t:SetVertexColor(c[1], c[2], c[3])
        end
    end
    s.time = 0
    s:SetScript("OnUpdate", function(self, elapsed)
        self.time = self.time + elapsed
        local now = self.time
        if now >= longest then return stop(self) end
        local swept = now / SWEEP
        local sweeping = how.light ~= false and swept < 1
        self.light:SetShown(sweeping)
        if sweeping then
            self.light:SetPoint("CENTER", self.clip, "LEFT", -45 + swept * (w + 90), 0)
            self.light:SetAlpha(0.6 * math.sin(swept * math.pi))
        end
        if how.glow then s.glow:SetAlpha(REST + 0.5 * math.max(0, 1 - now / 0.9)) end
        for i = 1, count do
            local t = self.sparks[i]
            local p = (now - t.wait) / t.life
            t:SetShown(p > 0 and p < 1)
            if p > 0 and p < 1 then
                local out = t.far * (1 - (1 - p) * (1 - p)) -- quick at first, then drifting
                t:SetPoint("CENTER", self, "CENTER", t.x * (w / 2 + out - 8), t.y * (h / 2 + out - 8))
                local size = t.size * (1 - 0.5 * p)
                t:SetSize(size, size)
                t:SetAlpha(math.sin(p * math.pi))
            end
        end
    end)
    s:Show()
end
