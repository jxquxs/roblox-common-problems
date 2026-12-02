# 03 - Cooldowns that players can skip

## The problem

The cooldown lives in a LocalScript, or only one of several remotes that trigger the same ability checks it. An exploiter fires the remote directly and the ability goes off as fast as they like.

## The fix

Keep the timer on the server, in one object, and call it from every entry point to the ability. The client can show a cooldown bar for the player, but that is only display.

`Cooldown.luau` stores the last use time per player and per optional key, and drops a player's entry when they leave.

## Files

- `Cooldown.luau` - ModuleScript, put it in ServerScriptService.
- `Example.server.luau` - a fireball handler that validates the target, checks the cooldown, then raycasts and damages on the server.

## Usage

```lua
local Cooldown = require(game.ServerScriptService.Cooldown)

local dash = Cooldown.new(2)

if dash:TryUse(player) then
    -- allowed, the timer has started
end

dash:Remaining(player)   -- seconds left
dash:Reset(player)       -- for example when a round restarts
```

Pass a key as the second argument to `TryUse` to track separate timers on one object, for example one per tool.

## Notes

Call `TryUse` after the cheap validity checks, so a malformed request does not start the timer, and before any expensive work. If two remotes lead to the same ability, share one `Cooldown` object between them.

## Sources

- https://devforum.roblox.com/t/developers-are-not-equipped-to-deal-with-exploiters/1770356
- https://devforum.roblox.com/t/common-beginner-client-server-mistakes/2426194
