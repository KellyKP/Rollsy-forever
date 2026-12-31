-- Rollsy core: shared namespace, constants and secret-value guards.
local ADDON, R = ...

R.name = ADDON
-- The packager writes the version into the TOC. A copy straight from the repo has none.
R.version = C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(ADDON, "Version") or "dev"
if R.version:find("@", 1, true) then R.version = "dev" end
R.schema = 1

-- Forever can hand addons "secret" values that look normal but must not be compared,
-- joined or used as table keys. Everything read from the client about units, rolls or
-- chat goes through these guards first.
local issecret = issecretvalue or function() return false end
local canaccess = canaccessvalue or function() return true end

function R.Readable(v)
    if v == nil then return nil end
    if issecret(v) and not canaccess(v) then return nil end
    return v
end

function R.Str(v)
    v = R.Readable(v)
    if type(v) == "string" and v ~= "" then return v end
end

function R.Num(v)
    v = R.Readable(v)
    if type(v) == "number" then return v end
end

function R.Bool(v)
    v = R.Readable(v)
    return v and true or false
end

-- "Name-Realm" to "Name". Forever surnames contain spaces, so only the realm is cut.
function R.ShortName(name)
    name = R.Str(name)
    if not name then return nil end
    return (name:match("^([^%-]+)")) or name
end

function R.ItemID(link)
    if type(link) == "number" then return link end
    link = R.Str(link)
    return link and tonumber(link:match("item:(%d+)") or link:match("^%s*(%d+)%s*$"))
end

function R.Print(text)
    print("|cffe9b44cRollsy|r: " .. tostring(text))
end
