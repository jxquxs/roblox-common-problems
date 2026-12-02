local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local SafeTeleport = require(ServerScriptService:WaitForChild("SafeTeleport"))

local DESTINATION_PLACE_ID = 0
local portal = workspace:WaitForChild("Portal")

local busy = {}

portal.Touched:Connect(function(hit)
    local player = Players:GetPlayerFromCharacter(hit.Parent)
    if not player or busy[player] then
        return
    end
    busy[player] = true
    SafeTeleport.teleport(DESTINATION_PLACE_ID, { player }, { fromPlace = game.PlaceId })
end)

SafeTeleport.Failed:Connect(function(players, result, message)
    warn(string.format("teleport failed (%s): %s", result, message))
    for _, player in players do
        busy[player] = nil
        if player.Parent == Players then
            player:Kick("Teleport failed. Rejoin to try again.")
        end
    end
end)

Players.PlayerRemoving:Connect(function(player)
    busy[player] = nil
end)
