--!nonstrict
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local NOT_YET = Enum.ProductPurchaseDecision.NotProcessedYet
local GRANTED = Enum.ProductPurchaseDecision.PurchaseGranted

local Purchases = {}

function Purchases.init(config)
    local handlers = config.handlers
    local inFlight = {}

    MarketplaceService.ProcessReceipt = function(receipt)
        local purchaseId = tostring(receipt.PurchaseId)
        if inFlight[purchaseId] then
            return NOT_YET
        end

        local player = Players:GetPlayerByUserId(receipt.PlayerId)
        if not player then
            return NOT_YET
        end

        local data = config.getData(player)
        if not data then
            return NOT_YET
        end

        local handler = handlers[receipt.ProductId]
        if not handler then
            warn("no handler for product " .. tostring(receipt.ProductId))
            return NOT_YET
        end

        inFlight[purchaseId] = true

        data.Receipts = data.Receipts or {}
        if not data.Receipts[purchaseId] then
            local ok, result = pcall(handler, player, data, receipt)
            if not ok or result == false then
                warn(string.format("product %d handler failed: %s", receipt.ProductId, tostring(result)))
                inFlight[purchaseId] = nil
                return NOT_YET
            end
            data.Receipts[purchaseId] = true
        end

        local saved = config.save(player)
        inFlight[purchaseId] = nil

        if not saved then
            return NOT_YET
        end
        return GRANTED
    end
end

return Purchases
