-- The game's own interface sounds, each used for what the original UI used it for.
-- Advice strips stay silent on purpose: the game already makes a sound when a roll opens.
local _, R = ...
local KIT = {
    open = "IG_CHARACTER_INFO_OPEN", close = "IG_CHARACTER_INFO_CLOSE", tab = "IG_CHARACTER_INFO_TAB",
    click = "IG_MAINMENU_OPTION_CHECKBOX_ON", off = "IG_MAINMENU_OPTION_CHECKBOX_OFF",
    page = "IG_ABILITY_PAGE_TURN", menu = "U_CHAT_SCROLL_BUTTON",
    write = "IG_QUEST_LOG_OPEN", select = "IG_QUEST_LIST_SELECT", complete = "IG_QUEST_LIST_COMPLETE",
    abandon = "IG_QUEST_LOG_ABANDON_QUEST", invite = "IG_PLAYER_INVITE", coins = "LOOT_WINDOW_COIN_SOUND",
    drop = "IG_ABILITY_ICON_DROP",
    chime = 306222, -- your own win: 10.1.5 magic sweetener, chimes shimmer sparkle, short 01
}

function R.UI.Sound(name)
    if not R:Get("sounds") then return end
    local kit = KIT[name]
    local id = type(kit) == "number" and kit or SOUNDKIT and SOUNDKIT[kit]
    local played = id and PlaySound(id)
    -- If the game can't play that one, coins do.
    if not played and name == "chime" then R.UI.Sound("coins") end
end
