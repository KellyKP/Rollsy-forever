-- The World of Warcraft look: metal frames, stone, red buttons and the game's font.
--
-- Everything here only shows the game's own textures on Rollsy's own frames. No Blizzard
-- frame, template or function is used, so nothing can be blocked in Rollsy's name. If a
-- texture is missing from the client, a plain Rollsy border takes its place.
local _, R = ...
local UI, C = R.UI, R.UI.color
local DARK, ROCK, MARBLE = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark", "Interface\\FrameGeneral\\UI-Background-Rock", "Interface\\FrameGeneral\\UI-Background-Marble"

local function has(atlas)
    return C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas) or nil
end

local function piece(frame, atlas, layer, level)
    local t = frame:CreateTexture(nil, layer, nil, level)
    local info = has(atlas)
    t:SetHorizTile(info and info.tilesHorizontally or false)
    t:SetVertTile(info and info.tilesVertically or false)
    t:SetAtlas(atlas, true)
    return t
end

-- Four corners and four edges. art = { TL, TR, BL, BR, T, B, L, R }; at = corner offsets.
local function border(frame, art, layer, at, level)
    if not has(art[1]) then
        local t = UI.Slice(frame, "Border", layer, C.line)
        return { t }
    end
    local tl, tr, bl, br = piece(frame, art[1], layer, level), piece(frame, art[2], layer, level), piece(frame, art[3], layer, level), piece(frame, art[4], layer, level)
    at = at or { 0, 0, 0, 0, 0, 0, 0, 0 }
    tl:SetPoint("TOPLEFT", at[1], at[2]) tr:SetPoint("TOPRIGHT", at[3], at[4])
    bl:SetPoint("BOTTOMLEFT", at[5], at[6]) br:SetPoint("BOTTOMRIGHT", at[7], at[8])
    local t, b, l, r = piece(frame, art[5], layer, level), piece(frame, art[6], layer, level), piece(frame, art[7], layer, level), piece(frame, art[8], layer, level)
    t:SetPoint("TOPLEFT", tl, "TOPRIGHT") t:SetPoint("TOPRIGHT", tr, "TOPLEFT")
    b:SetPoint("BOTTOMLEFT", bl, "BOTTOMRIGHT") b:SetPoint("BOTTOMRIGHT", br, "BOTTOMLEFT")
    l:SetPoint("TOPLEFT", tl, "BOTTOMLEFT") l:SetPoint("BOTTOMLEFT", bl, "TOPLEFT")
    r:SetPoint("TOPRIGHT", tr, "BOTTOMRIGHT") r:SetPoint("BOTTOMRIGHT", br, "TOPRIGHT")
    return { tl, tr, bl, br, t, b, l, r }
end

local function tiled(frame, file, level, x1, y1, x2, y2)
    local t = frame:CreateTexture(nil, "BACKGROUND", nil, level)
    t:SetTexture(file, "REPEAT", "REPEAT")
    t:SetHorizTile(true) t:SetVertTile(true)
    t:SetPoint("TOPLEFT", x1, y1) t:SetPoint("BOTTOMRIGHT", x2, y2)
    return t
end

-- Several textures that are coloured and shown as one.
local function group(list)
    return {
        SetVertexColor = function(_, r, g, b, a) for _, t in ipairs(list) do t:SetVertexColor(r, g, b, a or 1) end end,
        SetShown = function(_, on) for _, t in ipairs(list) do t:SetShown(on) end end,
    }
end

-- Small panels, strips, menus and boxes: the game's tooltip border around a dark fill.
local TOOLTIP = {
    "Tooltip-NineSlice-CornerTopLeft", "Tooltip-NineSlice-CornerTopRight", "Tooltip-NineSlice-CornerBottomLeft", "Tooltip-NineSlice-CornerBottomRight",
    "_Tooltip-NineSlice-EdgeTop", "_Tooltip-NineSlice-EdgeBottom", "!Tooltip-NineSlice-EdgeLeft", "!Tooltip-NineSlice-EdgeRight",
}
function UI.Skin(frame, fill, edge, alpha)
    if not frame.fill then
        frame.fill = frame:CreateTexture(nil, "BACKGROUND")
        frame.fill:SetPoint("TOPLEFT", 3, -3) frame.fill:SetPoint("BOTTOMRIGHT", -3, 3)
        frame.edge = group(border(frame, TOOLTIP, "BORDER"))
    end
    frame.fill:SetColorTexture(fill[1], fill[2], fill[3], alpha or 0.95)
    if edge then frame.edge:SetVertexColor(edge[1], edge[2], edge[3], 1) end
    frame.edge:SetShown(edge ~= nil)
    return frame
end

-- Dialogs: the heavier metal border the game uses for its questions.
local DIALOG = {
    "UI-Frame-DiamondMetal-CornerTopLeft", "UI-Frame-DiamondMetal-CornerTopRight", "UI-Frame-DiamondMetal-CornerBottomLeft", "UI-Frame-DiamondMetal-CornerBottomRight",
    "_UI-Frame-DiamondMetal-EdgeTop", "_UI-Frame-DiamondMetal-EdgeBottom", "!UI-Frame-DiamondMetal-EdgeLeft", "!UI-Frame-DiamondMetal-EdgeRight",
}
function UI.Dialog(frame)
    local base = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
    base:SetPoint("TOPLEFT", 7, -7) base:SetPoint("BOTTOMRIGHT", -7, 7)
    base:SetColorTexture(C.ink[1], C.ink[2], C.ink[3], 0.88)
    tiled(frame, DARK, -7, 7, -7, -7, 7)
    border(frame, DIALOG, "BORDER")
    return frame
end

-- A recessed marble area, as inside the game's panels.
local INSET = {
    "UI-Frame-InnerTopLeft", "UI-Frame-InnerTopRight", "UI-Frame-InnerBotLeftCorner", "UI-Frame-InnerBotRight",
    "_UI-Frame-InnerTopTile", "_UI-Frame-InnerBotTile", "!UI-Frame-InnerLeftTile", "!UI-Frame-InnerRightTile",
}
local function inset(parent, x1, y1, x2, y2)
    local f = CreateFrame("Frame", nil, parent)
    f:SetPoint("TOPLEFT", x1, y1) f:SetPoint("BOTTOMRIGHT", x2, y2)
    f:SetFrameLevel(parent:GetFrameLevel())
    tiled(f, MARBLE, -4, 0, 0, 0, 0)
    local shade = f:CreateTexture(nil, "BACKGROUND", nil, -3) -- keeps small text readable
    shade:SetAllPoints() shade:SetColorTexture(0, 0, 0, 0.45)
    border(f, INSET, "BORDER", { 0, 0, 0, 0, 0, -1, 0, -1 }, -5)
    return f
end

-- A full window like the character or guild panel: metal, title bar, round portrait.
local METAL = {
    "UI-Frame-PortraitMetal-CornerTopLeft", "UI-Frame-Metal-CornerTopRight", "UI-Frame-Metal-CornerBottomLeft", "UI-Frame-Metal-CornerBottomRight",
    "_UI-Frame-Metal-EdgeTop", "_UI-Frame-Metal-EdgeBottom", "!UI-Frame-Metal-EdgeLeft", "!UI-Frame-Metal-EdgeRight",
}
UI.HEADER = 66 -- where the content of a window starts
function UI.Panel(f, title, onClose)
    local level = f:GetFrameLevel()
    tiled(f, ROCK, -6, 2, -21, -2, 2)
    if has("_UI-Frame-TopTileStreaks") then
        local streaks = piece(f, "_UI-Frame-TopTileStreaks", "BACKGROUND", -5)
        streaks:SetPoint("TOPLEFT", 0, -21) streaks:SetPoint("TOPRIGHT", -2, -21)
    end
    inset(f, 4, -(UI.HEADER - 6), -6, 4)

    local face = CreateFrame("Frame", nil, f)
    face:SetAllPoints() face:SetFrameLevel(level + 10)
    local portrait = face:CreateTexture(nil, "ARTWORK")
    portrait:SetTexture(UI.asset .. "PortraitParty")
    f.portrait = portrait
    portrait:SetSize(54, 54) portrait:SetPoint("TOPLEFT", -1, 4.5) -- ends under the ring

    local metal = CreateFrame("Frame", nil, f)
    metal:SetAllPoints() metal:SetFrameLevel(level + 20)
    -- Offsets of the Forever art, which is a little larger than the retail art.
    border(metal, METAL, "OVERLAY", { -13, 16, 2, 16, -13, -8, 2, -8 })

    local top = CreateFrame("Frame", nil, f)
    top:SetPoint("TOPLEFT", 58, -1) top:SetPoint("TOPRIGHT", -28, -1)
    top:SetHeight(20) top:SetFrameLevel(level + 30)
    f.title = UI.Text(top, "title", 14, C.title, "CENTER")
    f.title:SetPoint("TOP", 0, -4)
    f.title:SetText(title)
    f.section = UI.Text(f, "title", 19, C.title)
    f.section:SetPoint("TOPLEFT", 64, -32)

    local close = CreateFrame("Button", nil, f)
    close:SetSize(28, 28) close:SetPoint("TOPRIGHT", 0, 3) close:SetFrameLevel(level + 40)
    if has("RedButton-Exit") then
        close:SetNormalAtlas("RedButton-Exit") close:SetPushedAtlas("RedButton-exit-pressed")
        close:SetHighlightAtlas("RedButton-Highlight", "ADD")
    else
        local x = close:CreateTexture(nil, "ARTWORK")
        x:SetTexture(UI.asset .. "Close") x:SetSize(14, 14) x:SetPoint("CENTER")
    end
    close:SetScript("OnClick", onClose)
end

-- Tabs that hang from the bottom of a window.
function UI.Tab(parent, text, onClick)
    local b = CreateFrame("Button", nil, parent)
    b.label = UI.Text(b, "body", 13, C.title, "CENTER")
    b.label:SetText(text)
    b:SetSize(math.max(70, b.label:GetStringWidth() + 36), 32)
    local art = has("uiframe-tab-left") and has("uiframe-activetab-left")
    local function row(prefix, left, right)
        local l, r = piece(b, "uiframe-" .. prefix .. "-left", "BACKGROUND"), piece(b, "uiframe-" .. prefix .. "-right", "BACKGROUND")
        local m = piece(b, "_uiframe-" .. prefix .. "-center", "BACKGROUND")
        l:SetPoint("TOPLEFT", left, 0) r:SetPoint("TOPRIGHT", right, 0)
        m:SetPoint("TOPLEFT", l, "TOPRIGHT") m:SetPoint("TOPRIGHT", r, "TOPLEFT")
        return group({ l, r, m })
    end
    local normal, active
    if art then normal, active = row("tab", -3, 7), row("activetab", -1, 8) else UI.Skin(b, C.raised, C.line) end
    function b:SetActive(on)
        self.active = on
        if art then normal:SetShown(not on) active:SetShown(on) end
        self.label:SetTextColor(unpack(on and C.cream or C.title))
        self.label:ClearAllPoints()
        self.label:SetPoint("CENTER", 0, on and -3 or 2)
    end
    b:SetScript("OnEnter", function(self) self.label:SetTextColor(unpack(C.cream)) end)
    b:SetScript("OnLeave", function(self) self:SetActive(self.active) end)
    b:SetScript("OnClick", function(...) UI.Sound("tab") onClick(...) end)
    b:SetActive(false)
    return b
end

-- Red for the main action and for what is selected, stone grey for the rest.
local BUTTON = "Interface\\Buttons\\UI-Panel-Button-"
function UI.Button(parent, text, kind, onClick, width)
    local b = CreateFrame("Button", nil, parent)
    b:SetHeight(26)
    local parts = {}
    for i, uv in ipairs({ { 0, 0.09375 }, { 0.53125, 0.625 }, { 0.09375, 0.53125 } }) do
        parts[i] = b:CreateTexture(nil, "BACKGROUND")
        parts[i].uv = uv
    end
    parts[1]:SetPoint("TOPLEFT") parts[1]:SetPoint("BOTTOMLEFT") parts[1]:SetWidth(12)
    parts[2]:SetPoint("TOPRIGHT") parts[2]:SetPoint("BOTTOMRIGHT") parts[2]:SetWidth(12)
    parts[3]:SetPoint("TOPLEFT", parts[1], "TOPRIGHT") parts[3]:SetPoint("BOTTOMRIGHT", parts[2], "BOTTOMLEFT")
    b.glow = b:CreateTexture(nil, "HIGHLIGHT")
    b.glow:SetAllPoints()
    b.glow:SetTexture(BUTTON .. "Highlight")
    b.glow:SetTexCoord(0, 0.625, 0, 0.6875)
    b.glow:SetBlendMode("ADD")
    b.label = UI.Text(b, "bold", 14, C.title, "CENTER")
    b.label:SetPoint("CENTER")
    local function paint(state)
        local on = b.kind == "primary"
        for _, t in ipairs(parts) do
            t:SetTexture(BUTTON .. state)
            t:SetTexCoord(t.uv[1], t.uv[2], 0, 0.6875)
            t:SetDesaturated(not on)
            local v = on and 1 or 0.8
            t:SetVertexColor(v, v, v)
        end
        if state == "Disabled" then b.label:SetTextColor(0.5, 0.5, 0.5) else b.label:SetTextColor(unpack(on and C.title or C.cream)) end
    end
    function b:SetKind(k)
        self.kind = k
        paint(self.off and "Disabled" or "Up")
    end
    function b:SetLabel(t)
        self.label:SetText(t)
        self:SetWidth(width or math.max(56, self.label:GetStringWidth() + 26))
    end
    b:SetKind(kind or "plain")
    b:SetLabel(text)
    b:SetScript("OnClick", function(self, ...) UI.Sound(self.sound or "click") onClick(self, ...) end)
    b:SetScript("OnMouseDown", function(self) if not self.off then paint("Down") end end)
    b:SetScript("OnMouseUp", function(self) if not self.off then paint("Up") end end)
    b:SetScript("OnHide", function(self) if not self.off then paint("Up") end end)
    b:SetScript("OnEnable", function(self) self.off = nil paint("Up") end)
    b:SetScript("OnDisable", function(self) self.off = true paint("Disabled") end)
    UI.Pad:Add(b, "button")
    return b
end

-- The way out of a page, at its top left like a browser or a folder: the page-turning
-- arrow from the spellbook.
function UI.Back(parent, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(32, 32)
    b:SetPoint("TOPLEFT", 0, -1)
    local file = "Interface\\Buttons\\UI-SpellbookIcon-PrevPage-"
    b:SetNormalTexture(file .. "Up") b:SetPushedTexture(file .. "Down")
    b:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    b:SetScript("OnClick", function(...) UI.Sound("page") onClick(...) end)
    b.padBack = true
    UI.Pad:Add(b, "button")
    return b
end

-- The icons from the game's own roll window; a quest question mark when it's up to you.
local ICON = { NEED = "lootroll-toast-icon-need-up", GREED = "lootroll-toast-icon-greed-up", PASS = "lootroll-toast-icon-pass-up" }
function UI.ActionIcon(texture, kind) -- without a roll icon of its own, Rollsy is thinking
    if ICON[kind] and has(ICON[kind]) then return texture:SetAtlas(ICON[kind]) end
    texture:SetTexture(ICON[kind] and UI.asset .. "Icon" .. kind or UI.asset .. "Think")
    texture:SetTexCoord(0, 1, 0, 1)
end
