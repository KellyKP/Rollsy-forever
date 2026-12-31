-- REGISTER > INITIALIZE > ENABLE <> DISABLE > SHUTDOWN
local _, R = ...

local function guarded(owner, method, ...)
    if not owner[method] then return true end
    local ok, err = pcall(owner[method], owner, ...)
    if not ok then R:Error(owner.name .. "." .. method, err) end
    return ok
end

local function startService(name, trail)
    local s = R.services[name]
    if not s then return false, "missing service " .. name end
    if s.started then return true end
    if trail[name] then return false, "circular service dependency at " .. name end
    trail[name] = true
    for _, dep in ipairs(s.requires) do
        local ok, why = startService(dep, trail)
        if not ok then return false, why end
    end
    trail[name] = nil
    if not guarded(s, "Start") then return false, "service failed: " .. name end
    s.started = true
    return true
end

function R:EnableSocket(name)
    local s = self.sockets[name]
    if not s or s.state == "ENABLED" or s.state == "FAILED" then return end
    if s.state == "REGISTERED" then
        for _, service in ipairs(s.services) do
            local ok, why = startService(service, {})
            if not ok then
                s.state = "FAILED"
                return self:Error(name, why)
            end
        end
        if not guarded(s, "Initialize") then s.state = "FAILED" return end
        s.state = "INITIALIZED"
    end
    s.state = "ENABLED"
    if not guarded(s, "Enable") then
        R:OffAll(s)
        s.state = "FAILED"
    end
end

function R:DisableSocket(name)
    local s = self.sockets[name]
    if not s or s.state ~= "ENABLED" then return end
    guarded(s, "Disable")
    self:OffAll(s)
    s.state = "DISABLED"
end

function R:Boot()
    if self.booted then return end
    self.booted = true
    self:LoadDatabase()
    for _, name in ipairs(self.socketOrder) do
        local key = self.sockets[name].enabledBy
        if not key or self:Get(key) then self:EnableSocket(name) end
    end
    self:Send("READY")
end

local boot = { name = "Core" }
R:On(boot, "PLAYER_LOGIN", function() R:Boot() end)
R:On(boot, "PLAYER_LOGOUT", function()
    for _, name in ipairs(R.socketOrder) do
        local s = R.sockets[name]
        if s.state == "ENABLED" then guarded(s, "Shutdown") end
    end
end)
