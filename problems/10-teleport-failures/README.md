# 10 - Teleports fail and players get stuck

## The problem

`TeleportAsync` can throw, or can return fine and then fail later, firing `TeleportInitFailed` while the player stays in the server. If nothing handles that, the player sits in the old place or is told to rejoin. Two common mistakes make it worse: retrying from both a `pcall` loop and the event, which teleports the same player twice, and retrying a failure that can never succeed.

## The fix

`SafeTeleport.luau` has one retry path for both kinds of failure.

- A thrown error and a `TeleportInitFailed` event both go through the same handler.
- `Failure` is retried with a growing delay, `Flooded` waits 15 seconds, anything else is final.
- Retries are tied to the group, so players teleported together are retried together, and only one retry can be scheduled at a time.
- Players who left in the meantime are dropped from the retry.
- After the last attempt a `Failed` event fires with the players, the result name and the message, and your code decides what to tell the player.

## Files

- `SafeTeleport.luau` - ModuleScript, put it in ServerScriptService.
- `Example.server.luau` - a portal part that sends the player who touches it and kicks them with a message if the teleport finally fails.

## Usage

```lua
local SafeTeleport = require(game.ServerScriptService.SafeTeleport)

SafeTeleport.teleport(placeId, { player }, { level = 3 })

SafeTeleport.Failed:Connect(function(players, result, message)
    warn(result, message)
end)

-- in the destination place
local data = SafeTeleport.getTeleportData(player)
```

Set `DESTINATION_PLACE_ID` in the example to a place in the same experience.

## Notes

Teleports only work in a published game, not in Studio. `Failed` passes the players through a BindableEvent, so the table you receive is a copy of the list.

## Sources

- https://devforum.roblox.com/t/failed-teleport-attempts-multiple-times/3373497
- https://devforum.roblox.com/t/simplified-teleport-error-handling/1652500
- https://devforum.roblox.com/t/players-getting-stuck-infinitely-mid-teleport/3780072
