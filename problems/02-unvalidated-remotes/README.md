# 02 - Exploiters abuse RemoteEvents

## The problem

The server trusts what the client sends. The cases that show up again and again:

- A number from the client goes straight into a damage or price formula.
- A buy or sell remote accepts a negative quantity.
- An equip remote accepts an item that belongs to another player.
- A reward remote never checks whether the reward was already claimed.
- A client fires a remote hundreds of times per second.

## The fix

`RemoteGuard.luau` wraps a remote so every call goes through the same three steps before your code runs:

1. Rate limit per player (token bucket).
2. Argument count and type check against a schema.
3. Range check on values (finite numbers, integer bounds, allowed strings, Vector3 magnitude).

Your handler only runs with arguments that already passed. It still has to check ownership, price and state itself, using data the server holds.

## Files

- `RemoteGuard.luau` - ModuleScript, put it in ServerScriptService.
- `Example.server.luau` - a shop purchase with server-side prices and a quantity cap.

## Usage

```lua
local RemoteGuard = require(game.ServerScriptService.RemoteGuard)
local Check = RemoteGuard.Check

RemoteGuard.connectEvent(remote, {
    schema = { Check.oneOf({ "Sword", "Shield" }), Check.integer(1, 10) },
    perSecond = 2,
    burst = 4,
    handler = function(player, itemId, quantity)
        -- arguments are valid here
    end,
})
```

Available checks: `number(min, max)`, `integer(min, max)`, `string(maxLength)`, `boolean()`, `oneOf(list)`, `instance(className)`, `vector3(maxMagnitude)`. A check is any function that takes the value and returns a boolean, so you can write your own.

`connectFunction` does the same for a RemoteFunction and returns nil to the client when a call is rejected.

## Notes

The argument count must match the schema exactly. For optional arguments, make two remotes or pass an explicit value.

## Sources

- https://devforum.roblox.com/t/developers-are-not-equipped-to-deal-with-exploiters/1770356
- https://devforum.roblox.com/t/best-practices-for-preventing-common-exploits/180873
