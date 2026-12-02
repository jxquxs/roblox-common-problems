local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local RemoteGuard = require(ServerScriptService:WaitForChild("RemoteGuard"))
local Check = RemoteGuard.Check

local buyRemote = ReplicatedStorage:WaitForChild("BuyItem")
local items = ServerStorage:WaitForChild("Items")

local PRICES = {
    Sword = 100,
    Shield = 75,
}

RemoteGuard.connectEvent(buyRemote, {
    schema = { Check.oneOf({ "Sword", "Shield" }), Check.integer(1, 10) },
    perSecond = 2,
    burst = 4,
    handler = function(player, itemId, quantity)
        local stats = player:FindFirstChild("leaderstats")
        local coins = stats and stats:FindFirstChild("Coins")
        if not coins then
            return
        end

        local total = PRICES[itemId] * quantity
        if coins.Value < total then
            return
        end

        coins.Value -= total
        for _ = 1, quantity do
            items[itemId]:Clone().Parent = player.Backpack
        end
    end,
})
