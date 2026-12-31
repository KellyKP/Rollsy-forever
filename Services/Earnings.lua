-- Money earned this session: what came in minus what went out, since logging in, and where it
-- came from (loot, quests, selling to vendors). A reload keeps it. Mail, trades, banks and the auction house only move money around, so they don't
-- count.
local _, R = ...
local S = R:RegisterService("Earnings", { requires = { "ItemInformation" } })

local kinds = Enum and Enum.PlayerInteractionType or {}
local MOVES = {}
for _, name in ipairs({ "TradePartner", "Banker", "GuildBanker", "CharacterBanker", "AccountBanker", "MailInfo", "Auctioneer", "BlackMarketAuctioneer" }) do
    if kinds[name] then MOVES[kinds[name]] = true end
end
local MERCHANT = kinds.Merchant
local GRACE = 2 -- money from a trade can arrive just after the window closed
local last
local open = {} -- interaction -> true, or the time until which it still counts

local function active(kind)
    local v = kind and open[kind]
    return v == true or (v ~= nil and GetTime() < v)
end

local function moving()
    for kind in pairs(MOVES) do if active(kind) then return true end end
    return false
end

function S:Count()
    local now = R.Num(GetMoney())
    if not now then return end
    local change = last and now - last or 0
    last = now
    if change == 0 or moving() then return end
    local m = R.char.money
    local part = change < 0 and "spent" or active(MERCHANT) and "sold" or "looted"
    m[part] = m[part] + math.abs(change)
    if part == "looted" then R:Send("MONEY_LOOTED", change) end
    R.Window:Refresh("history")
end

local COIN = "|TInterface\\MoneyFrame\\UI-%sIcon:12:12:1:0|t"
-- looted, quests, sold, spent
function S:Get() return R.char.money end

function S:Net()
    local m = R.char.money
    return m.looted + m.quests + m.sold - m.spent
end

function S:Text(amount)
    local copper, out = math.abs(amount), {}
    for _, c in ipairs({ { 10000, "Gold" }, { 100, "Silver" }, { 1, "Copper" } }) do
        local n = math.floor(copper / c[1])
        copper = copper - n * c[1]
        if n > 0 or (c[1] == 1 and #out == 0) then out[#out + 1] = n .. COIN:format(c[2]) end
    end
    return (amount < 0 and "-" or "") .. table.concat(out, " ")
end

-- What the loot is worth ------------------------------------------------------------------
-- Everything the player looted this session, from the game's "You receive loot" line. Items
-- that can be sold are worth the newest auction price BootyBayBroker or Auctionator has (each
-- through the calls it offers to other addons). Without one, or when a vendor pays more, it is
-- the vendor's price. An estimate, before the auction house's cut.
local function pattern(text)
    if type(text) ~= "string" then return nil end
    text = text:gsub("%%%d%$", "%%"):gsub("[%(%)%.%+%-%*%?%[%]%^%$]", "%%%0")
    return "^" .. text:gsub("%%s", "(.+)"):gsub("%%d", "(%%d+)") .. "$"
end
local SEVERAL, ONE = pattern(LOOT_ITEM_SELF_MULTIPLE), pattern(LOOT_ITEM_SELF)

function S:Loot(text)
    text = R.Str(text)
    if not text or not ONE then return end
    local what, count
    if SEVERAL then what, count = text:match(SEVERAL) end
    if not what then what, count = text:match(ONE), 1 end
    local link = what and what:match("|H(item:[^|]+)|h")
    if not link then return end
    count = tonumber(count) or 1
    R.char.looted[link] = (R.char.looted[link] or 0) + count
    R:Send("LOOTED", link, count)
    R.Window:Refresh("history")
end

local function ask(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, copper = pcall(fn, ...)
    copper = ok and R.Num(copper)
    return copper and copper > 0 and copper or nil
end

-- One item's auction price in copper, or nil: the newest one any installed addon has, however
-- old. The same day counts as equally new, and then BootyBayBroker's goes first.
local DAY, UNKNOWN = 86400, 22 -- Auctionator gives no age beyond 21 days
function S:AuctionPrice(link)
    local broker, api = BootyBayBrokerAPI, Auctionator and Auctionator.API and Auctionator.API.v1
    if not R:Get("bootyBay") or broker and broker.VERSION ~= 1 then broker = nil end
    if not R:Get("auctionator") then api = nil end
    local price, age
    if broker then
        price = ask(broker.GetItemPrice, link)
        local ok, _, _, seconds = pcall(broker.GetItemPrice, link)
        seconds = ok and R.Num(seconds)
        age = seconds and math.floor(seconds / DAY) or UNKNOWN
    end
    local other = api and ask(api.GetAuctionPriceByItemLink, "Rollsy", link)
    if other and (not price or (tonumber((select(2, pcall(api.GetAuctionAgeByItemLink, "Rollsy", link)))) or UNKNOWN) < age) then price = other end
    -- BootyBayBroker may know the item, but not this version of it ("of the Bear").
    return price or broker and ask(broker.GetItemPrice, R.ItemID(link)) or nil
end

local SOULBOUND = { [1] = true, [4] = true } -- picked up, quest
-- One of this item, in copper.
function S:Worth(info)
    local auction = not SOULBOUND[info.bind] and self:AuctionPrice(info.link) or 0
    return math.max(info.sellPrice or 0, auction)
end

function S:InBags(id)
    return C_Item.GetItemCount and R.Num(C_Item.GetItemCount(id)) or 0
end

function S:LootValue()
    local total, items = 0, R:Service("ItemInformation")
    for link, count in pairs(R.char.looted) do
        local info = items:Get(link)
        if info then total = total + self:Worth(info) * count end
    end
    return total
end

function S:Start()
    for link, n in pairs(R.char.looted) do if type(link) ~= "string" or type(n) ~= "number" then R.char.looted[link] = nil end end
    R:On(self, "CHAT_MSG_LOOT", self.Loot)
    if BootyBayBrokerAPI and BootyBayBrokerAPI.RegisterForPriceUpdate then
        pcall(BootyBayBrokerAPI.RegisterForPriceUpdate, "Rollsy", function() R.Window:Refresh("history") end)
    end
    local m = R.char.money
    R.char.money = { looted = m.looted, quests = m.quests, sold = m.sold, spent = m.spent } -- drops what older versions kept
    R:On(self, "PLAYER_ENTERING_WORLD", function(_, login)
        last = GetMoney and R.Num(GetMoney())
        if login == true then wipe(R.char.looted) R.char.money = { looted = 0, quests = 0, sold = 0, spent = 0 } R.Window:Refresh("history") end
    end)
    if not GetMoney then return end
    R:On(self, "PLAYER_MONEY", self.Count)
    -- Quest money is counted as looted above, before or after this; here it changes column.
    R:On(self, "QUEST_TURNED_IN", function(_, _, _, money)
        money = R.Num(money)
        if not money or money <= 0 then return end
        local m = R.char.money
        m.quests, m.looted = m.quests + money, m.looted - money
        R.Window:Refresh("history")
    end)
    R:On(self, "PLAYER_INTERACTION_MANAGER_FRAME_SHOW", function(_, kind) open[kind] = true end)
    R:On(self, "PLAYER_INTERACTION_MANAGER_FRAME_HIDE", function(_, kind) if open[kind] then open[kind] = GetTime() + GRACE end end)
    R:On(self, "TRADE_SHOW", function() if kinds.TradePartner then open[kinds.TradePartner] = true end end)
    R:On(self, "TRADE_CLOSED", function() if kinds.TradePartner then open[kinds.TradePartner] = GetTime() + GRACE end end)
end
