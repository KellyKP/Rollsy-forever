-- Settings access. Every change goes through Set so interested code hears about it.
local _, R = ...

local PER_CHARACTER = { autoRoll = true, skipAdvice = true, shareWishlist = true, spec = true, activePlan = true }

function R:Get(key)
    if PER_CHARACTER[key] then return self.char[key] end
    return self.db.settings[key]
end

function R:Set(key, value)
    local store = PER_CHARACTER[key] and self.char or self.db.settings
    if store[key] == value then return end
    store[key] = value
    for _, name in ipairs(self.socketOrder) do
        local s = self.sockets[name]
        if s.enabledBy == key then
            if value then self:EnableSocket(name) else self:DisableSocket(name) end
        end
    end
    self:Send("SETTING_CHANGED", key, value)
end
