--!nonstrict
local Players = game:GetService("Players")

local Cooldown = {}
Cooldown.__index = Cooldown

function Cooldown.new(duration)
    local self = setmetatable({
        _duration = duration,
        _last = {},
    }, Cooldown)

    self._connection = Players.PlayerRemoving:Connect(function(player)
        self._last[player] = nil
    end)

    return self
end

function Cooldown:TryUse(player, key)
    key = key or "default"
    local now = os.clock()

    local times = self._last[player]
    if not times then
        times = {}
        self._last[player] = times
    end

    local last = times[key]
    if last and now - last < self._duration then
        return false
    end

    times[key] = now
    return true
end

function Cooldown:Remaining(player, key)
    local times = self._last[player]
    local last = times and times[key or "default"]
    if not last then
        return 0
    end
    return math.max(0, self._duration - (os.clock() - last))
end

function Cooldown:Reset(player, key)
    local times = self._last[player]
    if times then
        times[key or "default"] = nil
    end
end

function Cooldown:Destroy()
    self._connection:Disconnect()
    table.clear(self._last)
end

return Cooldown
