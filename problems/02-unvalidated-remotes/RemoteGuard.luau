--!nonstrict
local Players = game:GetService("Players")

local RemoteGuard = {}
local Check = {}
RemoteGuard.Check = Check

local function isFinite(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

function Check.number(min, max)
    return function(value)
        return isFinite(value) and value >= min and value <= max
    end
end

function Check.integer(min, max)
    return function(value)
        return isFinite(value) and value % 1 == 0 and value >= min and value <= max
    end
end

function Check.string(maxLength)
    return function(value)
        return type(value) == "string" and #value <= maxLength
    end
end

function Check.boolean()
    return function(value)
        return type(value) == "boolean"
    end
end

function Check.oneOf(allowed)
    local set = {}
    for _, item in allowed do
        set[item] = true
    end
    return function(value)
        return set[value] == true
    end
end

function Check.instance(className)
    return function(value)
        return typeof(value) == "Instance" and value:IsA(className)
    end
end

function Check.vector3(maxMagnitude)
    return function(value)
        return typeof(value) == "Vector3"
            and isFinite(value.X)
            and isFinite(value.Y)
            and isFinite(value.Z)
            and value.Magnitude <= maxMagnitude
    end
end

local function newLimiter(perSecond, burst)
    local buckets = {}

    Players.PlayerRemoving:Connect(function(player)
        buckets[player] = nil
    end)

    return function(player)
        local now = os.clock()
        local bucket = buckets[player]
        if not bucket then
            bucket = { tokens = burst, last = now }
            buckets[player] = bucket
        end
        bucket.tokens = math.min(burst, bucket.tokens + (now - bucket.last) * perSecond)
        bucket.last = now
        if bucket.tokens < 1 then
            return false
        end
        bucket.tokens -= 1
        return true
    end
end

local function validate(schema, ...)
    if select("#", ...) ~= #schema then
        return false
    end
    for index, check in schema do
        if not check((select(index, ...))) then
            return false
        end
    end
    return true
end

function RemoteGuard.connectEvent(remote, config)
    local allow = newLimiter(config.perSecond or 5, config.burst or 10)

    return remote.OnServerEvent:Connect(function(player, ...)
        if not allow(player) then
            return
        end
        if not validate(config.schema, ...) then
            warn(string.format("%s sent bad arguments to %s", player.Name, remote.Name))
            return
        end
        config.handler(player, ...)
    end)
end

function RemoteGuard.connectFunction(remote, config)
    local allow = newLimiter(config.perSecond or 5, config.burst or 10)

    remote.OnServerInvoke = function(player, ...)
        if not allow(player) or not validate(config.schema, ...) then
            return nil
        end
        local ok, result = pcall(config.handler, player, ...)
        if not ok then
            warn(string.format("%s handler failed: %s", remote.Name, tostring(result)))
            return nil
        end
        return result
    end
end

return RemoteGuard
