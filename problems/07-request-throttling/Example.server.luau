local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local RequestQueue = require(ServerScriptService:WaitForChild("RequestQueue"))

local store = DataStoreService:GetDataStore("Leaderboard_v1")

local dataQueue = RequestQueue.new(60)

local function updateBudget()
    dataQueue:SetRate(60 + #Players:GetPlayers() * 10)
end

Players.PlayerAdded:Connect(updateBudget)
Players.PlayerRemoving:Connect(function()
    task.defer(updateBudget)
end)
updateBudget()

local function addScore(userId, amount)
    local ok, result = dataQueue:Run(store.UpdateAsync, store, "Score_" .. userId, function(old)
        return (old or 0) + amount
    end)
    if not ok then
        warn("score update failed: " .. tostring(result))
    end
    return ok
end

Players.PlayerAdded:Connect(function(player)
    addScore(player.UserId, 1)
end)
