--!nonstrict
local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")

local MAX_ATTEMPTS = 5
local RETRY_DELAY = 1
local FLOOD_DELAY = 15

local pending = {}
local failedEvent = Instance.new("BindableEvent")

local SafeTeleport = {}
SafeTeleport.Failed = failedEvent.Event

local launch

local function handleFailure(group, result, message)
    if group.retrying then
        return
    end

    local retryable = result == Enum.TeleportResult.Failure or result == Enum.TeleportResult.Flooded
    if retryable and group.attempts < MAX_ATTEMPTS then
        group.retrying = true
        local delay = if result == Enum.TeleportResult.Flooded then FLOOD_DELAY else RETRY_DELAY * group.attempts
        task.delay(delay, launch, group)
        return
    end

    local players = group.players
    for _, player in players do
        pending[player] = nil
    end
    failedEvent:Fire(players, result.Name, message)
end

launch = function(group)
    group.retrying = false

    local remaining = {}
    for _, player in group.players do
        if player.Parent == Players then
            table.insert(remaining, player)
        end
    end
    group.players = remaining
    if #remaining == 0 then
        return
    end

    group.attempts += 1
    local ok, err = pcall(function()
        TeleportService:TeleportAsync(group.placeId, remaining, group.options)
    end)
    if not ok then
        handleFailure(group, Enum.TeleportResult.Failure, tostring(err))
    end
end

function SafeTeleport.teleport(placeId, players, teleportData)
    local options = Instance.new("TeleportOptions")
    if teleportData then
        options:SetTeleportData(teleportData)
    end

    local group = {
        placeId = placeId,
        players = table.clone(players),
        options = options,
        attempts = 0,
        retrying = false,
    }
    for _, player in group.players do
        pending[player] = group
    end

    launch(group)
end

function SafeTeleport.getTeleportData(player)
    local joinData = player:GetJoinData()
    return joinData and joinData.TeleportData
end

TeleportService.TeleportInitFailed:Connect(function(player, result, message)
    local group = pending[player]
    if group then
        handleFailure(group, result, message)
    end
end)

Players.PlayerRemoving:Connect(function(player)
    pending[player] = nil
end)

return SafeTeleport
