local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Await = require(ReplicatedStorage:WaitForChild("Await"))

local player = Players.LocalPlayer

local playerGui = Await.child(player, "PlayerGui", 15)
local sidebar = playerGui and Await.path(playerGui, { "SidebarUI", "Main" }, 15)
if not sidebar then
    return
end

local humanoid = Await.humanoid(player, 15)
if not humanoid then
    return
end

local sellButton = sidebar:FindFirstChild("SellButton")
if sellButton then
    sellButton.MouseButton1Click:Connect(function()
        print("sell clicked, health is " .. humanoid.Health)
    end)
end
