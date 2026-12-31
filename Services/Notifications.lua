-- One queue for banners and celebrations, so they never talk over each other.
local _, R = ...
local S = R:RegisterService("Notifications", {})

local queue, busy = {}, false

-- show() must display the notice; hide() must remove it.
function S:Push(notice)
    if #queue >= 12 then table.remove(queue, 1) end
    if notice.first then table.insert(queue, 1, notice) else queue[#queue + 1] = notice end
    self:Next()
end

function S:Next()
    if busy or #queue == 0 then return end
    busy = true
    local n = table.remove(queue, 1)
    local ok, err = pcall(n.show)
    if not ok then R:Error("notice", err) end
    C_Timer.After(ok and n.duration or 0, function()
        pcall(n.hide)
        C_Timer.After(0.4, function() busy = false self:Next() end)
    end)
end

function S:Start() end
