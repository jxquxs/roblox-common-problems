--!nonstrict
local Maid = {}
Maid.__index = Maid

function Maid.new()
    return setmetatable({ _items = {} }, Maid)
end

local function dispose(item)
    local kind = typeof(item)
    if kind == "RBXScriptConnection" then
        item:Disconnect()
    elseif kind == "function" then
        item()
    elseif kind == "Instance" then
        item:Destroy()
    elseif kind == "thread" then
        if coroutine.status(item) ~= "running" then
            pcall(task.cancel, item)
        end
    elseif kind == "table" then
        if type(item.Destroy) == "function" then
            item:Destroy()
        elseif type(item.Disconnect) == "function" then
            item:Disconnect()
        end
    end
end

function Maid:GiveTask(item)
    assert(item ~= nil, "cannot give nil to a maid")
    table.insert(self._items, item)
    return item
end

function Maid:Remove(item)
    local index = table.find(self._items, item)
    if index then
        table.remove(self._items, index)
    end
end

function Maid:Clean()
    local items = self._items
    while #items > 0 do
        local ok, err = pcall(dispose, table.remove(items))
        if not ok then
            warn("maid cleanup failed: " .. tostring(err))
        end
    end
end

Maid.Destroy = Maid.Clean

return Maid
