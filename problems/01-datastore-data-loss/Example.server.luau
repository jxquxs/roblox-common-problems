local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local SessionData = require(ServerScriptService:WaitForChild("SessionData"))

local function setup(player)
    local data = SessionData.WaitFor(player)
    if not data then
        return
    end

    local stats = Instance.new("Folder")
    stats.Name = "leaderstats"

    local coins = Instance.new("IntValue")
    coins.Name = "Coins"
    coins.Value = data.Coins
    coins.Parent = stats

    coins:GetPropertyChangedSignal("Value"):Connect(function()
        data.Coins = coins.Value
    end)

    stats.Parent = player
end

Players.PlayerAdded:Connect(setup)
for _, player in Players:GetPlayers() do
    task.spawn(setup, player)
end

local function giveCoins(player, amount)
    local data = SessionData.Get(player)
    if not data then
        return
    end
    data.Coins += amount
    local coins = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Coins")
    if coins then
        coins.Value = data.Coins
    end
end

while true do
    task.wait(60)
    for _, player in Players:GetPlayers() do
        giveCoins(player, 10)
    end
end
