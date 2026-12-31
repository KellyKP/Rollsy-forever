-- A small banner when the game confirms who won.
local _, R = ...
local N = R:RegisterSocket("WinnerNotifications", { enabledBy = "winner", services = { "LootResults", "Notifications", "ItemInformation" } })
local banner

local function create()
    local UI, C = R.UI, R.UI.color
    local f = CreateFrame("Frame", nil, UIParent)
    f:SetSize(320, 56)
    f:SetFrameStrata("HIGH")
    UI.Skin(f, C.panel, C.line)
    f.icon = UI.Icon(f, 38)
    f.icon:SetPoint("TOPLEFT", 9, -9)
    f.who = UI.Text(f, "title", 16)
    f.who:SetPoint("TOPLEFT", 56, -10)
    f.item = UI.Text(f, "title", 16)
    f.item:SetPoint("LEFT", f.who, "RIGHT", 5, 0)
    f.how = UI.Text(f, "body", 13, C.dim)
    f.how:SetPoint("TOPLEFT", 56, -32)
    f.dice = UI.DiceRow(f)
    f.dice:SetPoint("BOTTOM", 0, 5)
    -- Rollsy looks over the edge when you win.
    f.pal = f:CreateTexture(nil, "ARTWORK")
    f.pal:SetTexture(UI.asset .. "Stars")
    f.pal:SetSize(64, 64)
    f.pal:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", -12, -6)
    f.pal:Hide()
    f.locked = true
    UI.Movable(f, "banner", "TOP", 0, -150)
    f:EnableMouse(false)
    f:Hide()
    return f
end

-- Dice are worth showing when more than one player answered and somebody rolled.
local function contest(rolls)
    return R:Get("dice") and rolls and #rolls > 1 and rolls[1].roll and rolls or nil
end

function N:Show(award, rolls)
    banner = banner or create()
    local UI = R.UI
    local info = R:Service("ItemInformation"):Get(award.link)
    local quality = info and info.quality
    local r, g, b = UI.QualityColor(quality)
    banner.icon:SetItem(info and info.icon, quality)
    banner.edge:SetVertexColor(r, g, b, 1)
    banner.item:SetText(info and info.name or award.link:match("%[(.-)%]") or "an item")
    banner.item:SetTextColor(r, g, b)
    rolls = contest(rolls)

    local won, how = (award.isSelf and "You" or award.player) .. " won", award.rollType or ""
    if award.roll then how = (how ~= "" and how .. " - " or "") .. award.roll end
    -- Wide enough for the result from the start, so nothing jumps when the dice land.
    banner.who:SetText(won)
    local width = math.max(280, banner.who:GetStringWidth() + banner.item:GetStringWidth() + 84)
    local function reveal()
        banner.who:SetText(won)
        banner.how:SetText(how)
        if not award.isSelf then return end
        UI.Sound("chime")
        banner.pal:Show()
        -- Your own win gets the sparkle, in the colour of the item.
        banner:SetWidth(math.min(520, width))
        UI.Sparkle(banner, { color = { r, g, b }, sparks = 18, glow = true })
    end
    UI.StopSparkle(banner)
    banner.pal:Hide()
    banner.dice:SetShown(rolls ~= nil)
    banner:SetHeight(rolls and 126 or 56)
    if rolls then
        banner.who:SetText("Rolling for")
        banner.how:SetText(#rolls > 8 and ("%d players, 8 shown"):format(#rolls) or ("%d players"):format(#rolls))
        banner.dice:Play(rolls, reveal)
        width = math.max(width, banner.dice:GetWidth() + 24)
    else
        reveal()
    end
    banner:SetWidth(math.min(520, width))
    UI.FadeIn(banner)
end

function N:Duration(rolls)
    rolls = contest(rolls)
    return 4 + (rolls and R.UI.DiceTime(rolls) or 0)
end

function N:Hide()
    if not banner then return end
    R.UI.FadeOut(banner, 0.3)
end

function N:Enable()
    R:Listen(self, "LOOT_AWARDED", function(_, award, rolls)
        R:Service("ItemInformation"):Get(award.link)
        R:Service("Notifications"):Push({ duration = self:Duration(rolls), show = function() self:Show(award, rolls) end, hide = function() self:Hide() end })
    end)
end

N.api = {
    -- Shows a sample that can be dragged; press again to lock it in place.
    ToggleMover = function()
        banner = banner or create()
        if not banner.locked then
            banner.locked = true banner:EnableMouse(false) banner:Hide()
            return false
        end
        banner.locked = false
        banner:EnableMouse(true)
        banner:SetAlpha(1)
        banner.icon:SetItem(133460, 3)
        banner.who:SetText("Drag me")
        banner.item:SetText("")
        banner.how:SetText("Winner banners appear here")
        banner:SetSize(280, 56)
        banner.dice:Hide()
        R.UI.StopSparkle(banner)
        banner.pal:Hide()
        banner:Show()
        return true
    end,
}
