-- Services (shared) and sockets (features) register here. Core knows nothing about
-- what any of them do.
local _, R = ...

R.services, R.sockets, R.socketOrder = {}, {}, {}

function R:RegisterService(name, service)
    assert(not self.services[name], "service registered twice: " .. name)
    service.name, service.requires = name, service.requires or {}
    self.services[name] = service
    return service
end

-- socket.services  = required service names
-- socket.optional  = sockets whose public API is used when present
-- socket.enabledBy = settings path; the socket is off while it is false
function R:RegisterSocket(name, socket)
    assert(not self.sockets[name], "socket registered twice: " .. name)
    socket.name, socket.services, socket.optional = name, socket.services or {}, socket.optional or {}
    socket.state = "REGISTERED"
    self.sockets[name] = socket
    self.socketOrder[#self.socketOrder + 1] = name
    return socket
end

function R:Service(name)
    return self.services[name]
end

-- Public API of an enabled socket, or nil. Sockets never touch each other's internals.
function R:API(name)
    local s = self.sockets[name]
    if s and s.state == "ENABLED" then return s.api end
end
