# 05 - Developer products granted twice, or not at all

## The problem

`ProcessReceipt` is called again for any receipt that has not returned `PurchaseGranted`. If the callback yields while saving, a second purchase or a rejoin can run the same receipt again while the first is still working, and the player gets the product twice. If the callback errors or returns early, the player is charged and gets nothing.

## The fix

`Purchases.luau` sets `ProcessReceipt` and follows these rules:

- The purchase id is stored in the player's own data, in the same table as the reward, so the grant and the record are one change.
- A receipt that is already running is answered with `NotProcessedYet` instead of being run again.
- A receipt whose id is already stored is not granted again, only confirmed.
- `PurchaseGranted` is returned only after the data has been saved successfully.
- A missing player, missing data, missing handler or a failing handler returns `NotProcessedYet`, so Roblox calls it again later.

## Files

- `Purchases.luau` - ModuleScript, put it in ServerScriptService.
- `Example.server.luau` - wires it to the session data module from problem 01 with a coin pack.

## Usage

```lua
Purchases.init({
    getData = SessionData.Get,
    save = function(player) return SessionData.Save(player, false) end,
    handlers = {
        [123456789] = function(player, data, receipt)
            data.Coins += 500
        end,
    },
})
```

A handler must not yield. Return `false` to refuse the purchase for now.

## Notes

Only one script can set `ProcessReceipt`. The `Receipts` table gains one entry per purchase. That is fine for most games, prune old ids if you sell consumables at very high volume.

`getData` and `save` can be any functions, so this works with a different data module too. `save` must return true only when the data is stored.

## Sources

- https://devforum.roblox.com/t/purchasing-the-same-developer-product-calls-processreceipt-one-more-time-each-time-it-is-purchased/67892
- https://devforum.roblox.com/t/example-code-on-developer-product-purchase-handling-misses-a-key-point-that-can-cause-devs-to-lose-revenue/268980
- https://devforum.roblox.com/t/false-alarm-was-developer-products-processing-extra-receipts-when-purchased-quickly/36854
