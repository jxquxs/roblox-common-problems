local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local Scheduler = require(ServerScriptService:WaitForChild("Scheduler"))

local REGEN_PER_SECOND = 2

Scheduler.every(1, function()
    for _, player in Players:GetPlayers() do
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid and humanoid.Health > 0 and humanoid.Health < humanoid.MaxHealth then
            humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + REGEN_PER_SECOND)
        end
    end
end)
