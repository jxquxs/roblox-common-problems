local ServerScriptService = game:GetService("ServerScriptService")

local SessionData = require(ServerScriptService:WaitForChild("SessionData"))
local Purchases = require(ServerScriptService:WaitForChild("Purchases"))

local COINS_PACK_PRODUCT_ID = 0

Purchases.init({
    getData = SessionData.Get,
    save = function(player)
        return SessionData.Save(player, false)
    end,
    handlers = {
        [COINS_PACK_PRODUCT_ID] = function(player, data)
            data.Coins += 500
            local stats = player:FindFirstChild("leaderstats")
            local coins = stats and stats:FindFirstChild("Coins")
            if coins then
                coins.Value = data.Coins
            end
        end,
    },
})
