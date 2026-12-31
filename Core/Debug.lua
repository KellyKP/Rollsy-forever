-- Debug log, copyable console and error capture. Quiet and cheap unless switched on.
local _, R = ...

local MAX = 400
local log, errors, first = {}, {}, 1
R.debugOn = false

function R:Log(topic, text)
    if self.debugOn then self:Record(topic, text) end
end

-- Kept even when the debug log is off.
function R:Record(topic, text)
    log[#log + 1] = ("%s  %-9s %s"):format(date("%H:%M:%S"), topic, tostring(text))
    if #log - first + 1 > MAX then log[first] = nil first = first + 1 end
end

function R:Error(where, err)
    local text = tostring(where) .. ": " .. tostring(err)
    if errors[text] then errors[text] = errors[text] + 1 return end
    errors[text] = 1
    log[#log + 1] = date("%H:%M:%S") .. "  ERROR     " .. text
    R.Print("something went wrong. Type /rollsy debug export to copy the details.")
end

function R:ClearLog()
    wipe(log) wipe(errors) first = 1
end

function R:ExportLog()
    local out = { "Rollsy " .. R.version .. ", interface " .. tostring((select(4, GetBuildInfo()))) }
    for _, name in ipairs(R.socketOrder) do
        out[#out + 1] = name .. ": " .. R.sockets[name].state
    end
    for _, name in ipairs({ "Character", "Professions", "Roster", "Communication" }) do
        local s = R.services[name]
        if s and s.Describe then out[#out + 1] = s:Describe() end
    end
    if R.UI and R.UI.Pad then out[#out + 1] = R.UI.Pad:Describe() end
    for i = first, #log do out[#out + 1] = log[i] end
    return table.concat(out, "\n")
end
