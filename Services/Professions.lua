-- The player's professions, and which reagents and recipes they have a use for.
--
-- Two sources: the kind of trade good (cloth, herb, ...), which always works, and the exact
-- reagents of the player's own recipes, which the game only shows while a profession window
-- is open. Rollsy reads them then and remembers them for this character.
local _, R = ...
local S = R:RegisterService("Professions", { requires = { "ItemInformation", "LootLibrary" } })

local BLACKSMITHING, LEATHERWORKING, ALCHEMY, COOKING, MINING, TAILORING = 164, 165, 171, 185, 186, 197
local ENGINEERING, ENCHANTING, FIRST_AID, JEWELCRAFTING, INSCRIPTION = 202, 333, 129, 755, 773
local ALL = { BLACKSMITHING, LEATHERWORKING, ALCHEMY, COOKING, MINING, TAILORING, ENGINEERING, ENCHANTING, FIRST_AID, JEWELCRAFTING, INSCRIPTION }

-- Trade good subclass -> what it is, and the professions that live off it.
local GOODS = {
    [1] = { "Parts", ENGINEERING }, [5] = { "Cloth", TAILORING, FIRST_AID }, [6] = { "Leather", LEATHERWORKING },
    [7] = { "Metal and stone", BLACKSMITHING, ENGINEERING, JEWELCRAFTING, MINING }, [8] = { "Cooking supplies", COOKING },
    [9] = { "Herbs", ALCHEMY, INSCRIPTION }, [12] = { "Enchanting materials", ENCHANTING },
}
-- Kinds that many professions use now and then. Without the exact recipe Rollsy won't judge.
local TRADE_GOODS, REAGENT, GEM, RECIPE = 7, 5, 3, 9
local RECIPES = {
    [1] = LEATHERWORKING, [2] = TAILORING, [3] = ENGINEERING, [4] = BLACKSMITHING, [5] = COOKING, [6] = ALCHEMY,
    [7] = FIRST_AID, [8] = ENCHANTING, [10] = JEWELCRAFTING, [11] = INSCRIPTION,
}
S.known = {} -- skill line -> { name, rank }

function S:Read()
    local get = C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID
    local before, now = {}, {}
    for id in pairs(self.known) do before[id] = true end
    local changed = false
    for _, id in ipairs(ALL) do
        local info = get and get(id)
        local rank = info and R.Num(info.rank) or 0
        if rank > 0 then
            now[id] = { name = R.Str(info.name) or "profession", rank = rank }
            if not before[id] then changed = true end
        end
    end
    for id in pairs(before) do
        if not now[id] then
            changed = true
            R.char.reagents[id] = nil
        end
    end
    self.readable = get ~= nil
    self.known = now
    if changed then R:Send("CHARACTER_CHANGED") end
end

function S:Names()
    local list = {}
    for _, p in pairs(self.known) do list[#list + 1] = p.name end
    table.sort(list)
    return list
end

function S:Text()
    local names = self:Names()
    if #names == 0 then return "No crafting professions found on this character" end
    return "Found " .. table.concat(names, ", ")
end

-- Remember the reagents of every learned recipe in the profession window that is open.
function S:Scan()
    local api = C_TradeSkillUI
    if not (api and api.GetAllRecipeIDs and api.GetRecipeInfo and api.GetRecipeSchematic and api.GetBaseProfessionInfo) then return end
    -- Someone else's window, opened from a link or in the guild, says nothing about us.
    for _, other in ipairs({ "IsTradeSkillLinked", "IsTradeSkillGuild", "IsTradeSkillGuildMember", "IsNPCCrafting" }) do
        if api[other] and api[other]() then return end
    end
    local base = api.GetBaseProfessionInfo()
    local id = base and base.professionID
    if not id or not self.known[id] then return end
    local found, any = {}, false
    for _, recipeID in ipairs(api.GetAllRecipeIDs() or {}) do
        local recipe = api.GetRecipeInfo(recipeID)
        local plan = recipe and recipe.learned and api.GetRecipeSchematic(recipeID, false)
        for _, slot in ipairs(plan and plan.reagentSlotSchematics or {}) do
            for _, reagent in ipairs(slot.reagents or {}) do
                if reagent.itemID then found[reagent.itemID], any = true, true end
            end
        end
    end
    if any then
        R.char.reagents[id] = found
        R:Send("CHARACTER_CHANGED")
    end
end

-- "USED", profession name, exact?     one of the player's professions uses it
-- "MAYBE", profession names           a kind that several professions use now and then
-- "UNUSED", what it is                no profession of the player lives off it
-- nil                                 not a reagent, or professions can't be read
function S:Reagent(info)
    for id, items in pairs(R.char.reagents) do
        if self.known[id] and type(items) == "table" and items[info.id] then return "USED", self.known[id].name, true end
    end
    if not self.readable or (info.classID ~= TRADE_GOODS and info.classID ~= REAGENT and info.classID ~= GEM) then return nil end
    local kind = info.classID == TRADE_GOODS and GOODS[info.subclassID]
    if kind then
        for i = 2, #kind do
            if self.known[kind[i]] then return "USED", self.known[kind[i]].name, false, kind[1] end
        end
        return "UNUSED", kind[1]
    end
    local names = self:Names()
    if #names > 0 then return "MAYBE", table.concat(names, " or ") end
    return "UNUSED", "Crafting material"
end

-- "LEARN", name | "KNOWN" | "SKILL", name, needed, have | "OTHER" | nil when it can't be told
function S:Recipe(info)
    local id = info.classID == RECIPE and RECIPES[info.subclassID]
    if not id or not self.readable then return nil end
    local mine = self.known[id]
    if not mine then return "OTHER" end
    local tip = C_TooltipInfo and C_TooltipInfo.GetHyperlink and C_TooltipInfo.GetHyperlink(info.link)
    if not tip or not tip.lines then return nil end
    local needed
    for _, line in ipairs(tip.lines) do
        local text = R.Str(line.leftText)
        if text and ITEM_SPELL_KNOWN and text == ITEM_SPELL_KNOWN then return "KNOWN" end
        if text and text:find(mine.name, 1, true) then needed = needed or tonumber(text:match("%((%d+)%)")) end
    end
    if not needed then return nil end
    if needed > mine.rank then return "SKILL", mine.name, needed, mine.rank end
    return "LEARN", mine.name
end

-- Recipes from the loot lists that the player's professions could still learn: ones they can
-- learn now first, then by the skill they need. Second result: true while items are loading.
local judged = {}
function S:Forget() wipe(judged) end
function S:Missing()
    local items, list, loading = R:Service("ItemInformation"), {}, false
    for _, id in ipairs(next(self.known) and R:Service("LootLibrary"):Recipes() or {}) do
        local info = items:Get(id)
        if not info then loading = true
        elseif info.classID == RECIPE and self.known[RECIPES[info.subclassID] or 0] then
            local j = judged[id]
            if not j then
                local state, _, needed = self:Recipe(info)
                j = { id = id, state = state, needed = needed, name = info.name, profession = self.known[RECIPES[info.subclassID]].name }
                if state then judged[id] = j end
            end
            if j.state ~= "KNOWN" then list[#list + 1] = j end
        end
    end
    local function rank(j) return j.state == "LEARN" and 0 or j.needed or 1000 end
    table.sort(list, function(a, b)
        if rank(a) ~= rank(b) then return rank(a) < rank(b) end
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    return list, loading
end

function S:Describe()
    local list = {}
    for id, p in pairs(self.known) do
        local n = 0
        for _ in pairs(R.char.reagents[id] or {}) do n = n + 1 end
        list[#list + 1] = ("%s %d (%d reagents read)"):format(p.name, p.rank, n)
    end
    table.sort(list)
    return "professions: " .. (#list > 0 and table.concat(list, ", ") or "none")
end

function S:Start()
    for id, items in pairs(R.char.reagents) do if type(items) ~= "table" then R.char.reagents[id] = nil end end
    self:Read()
    R:On(self, "SKILL_LINES_CHANGED", self.Read)
    R:On(self, "PLAYER_ENTERING_WORLD", self.Read)
    local function later()
        if self.scanning then return end
        self.scanning = true
        C_Timer.After(1, function() self.scanning = nil self:Scan() end) -- the list fills in after it opens
    end
    R:On(self, "TRADE_SKILL_SHOW", later)
    R:On(self, "NEW_RECIPE_LEARNED", later)
    local again = function() self:Forget() R.Window:Refresh("wishlist") end
    local page = { name = "MissingRecipes" } -- one handler per owner and event
    R:On(page, "NEW_RECIPE_LEARNED", again)
    R:On(page, "SKILL_LINES_CHANGED", again)
    R:Listen(self, "SETTING_CHANGED", function(_, key) if key == "reagents" then R:Send("CHARACTER_CHANGED") end end)
end
