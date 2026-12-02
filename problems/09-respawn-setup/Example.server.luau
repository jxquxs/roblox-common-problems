local ServerScriptService = game:GetService("ServerScriptService")

local Lifecycle = require(ServerScriptService:WaitForChild("Lifecycle"))

Lifecycle.onPlayer(function(player, track)
    track(player.Chatted:Connect(function(message)
        print(player.Name .. " said: " .. message)
    end))
end)

Lifecycle.onCharacter(function(player, character, humanoid, root, track)
    humanoid.WalkSpeed = 20

    local light = Instance.new("PointLight")
    light.Range = 12
    light.Parent = root
    track(light)

    track(humanoid.Died:Connect(function()
        print(player.Name .. " died")
    end))

    track(root.Touched:Connect(function(other)
        if other.Name == "KillBrick" then
            humanoid.Health = 0
        end
    end))
end)
