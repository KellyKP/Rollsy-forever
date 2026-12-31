-- One event frame for the whole addon, plus internal messages.
local _, R = ...

local frame = CreateFrame("Frame")
local handlers, listeners = {}, {}

local function call(owner, fn, ...)
    local ok, err = pcall(fn, owner, ...)
    if not ok then R:Error(owner and owner.name or "?", err) end
end

local function add(store, owner, key, fn)
    store[key] = store[key] or {}
    for _, h in ipairs(store[key]) do
        if h.owner == owner then h.fn = fn return end
    end
    table.insert(store[key], { owner = owner, fn = fn })
end

-- Handlers may unsubscribe while running, so dispatch walks a copy.
local function fire(store, key, ...)
    local list = store[key]
    if not list then return end
    if #list == 1 then return call(list[1].owner, list[1].fn, ...) end
    local copy = {}
    for i, h in ipairs(list) do copy[i] = h end
    for _, h in ipairs(copy) do call(h.owner, h.fn, ...) end
end

function R:On(owner, event, fn)
    if not handlers[event] then
        -- An event this client does not know raises an error; the feature then stays quiet.
        local ok = pcall(frame.RegisterEvent, frame, event)
        if not ok then
            R:Log("event", "not available: " .. event)
            return false
        end
    end
    add(handlers, owner, event, fn)
    return true
end

function R:Listen(owner, message, fn)
    add(listeners, owner, message, fn)
end

function R:OffAll(owner)
    for _, store in ipairs({ handlers, listeners }) do
        for key, list in pairs(store) do
            for i = #list, 1, -1 do
                if list[i].owner == owner then table.remove(list, i) end
            end
            if #list == 0 then
                store[key] = nil
                if store == handlers then frame:UnregisterEvent(key) end
            end
        end
    end
end

function R:Send(message, ...)
    R:Log("message", message)
    fire(listeners, message, ...)
end

frame:SetScript("OnEvent", function(_, event, ...)
    fire(handlers, event, ...)
end)
R.eventFrame = frame
