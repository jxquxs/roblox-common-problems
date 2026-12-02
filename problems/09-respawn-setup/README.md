# 09 - Setup that breaks on respawn or for players who joined early

## The problem

- Code connected to `CharacterAdded` misses players and characters that already exist when the script starts.
- Per-player connections are made inside `CharacterAdded`, so they stack up one more time on every respawn.
- Code assumes `Humanoid` and `HumanoidRootPart` are there the moment the character appears.
- Things added to a character are not removed, or are removed at the wrong time.

## The fix

`Lifecycle.luau` has two entry points.

- `onPlayer(setup)` runs once for every player, including the ones already in the game, and cleans up when the player leaves.
- `onCharacter(setup)` runs for every character of every player, including the current one. It waits for the humanoid and root part, and cleans up when that character is destroyed.

Both give your setup function a `track` function. Pass it connections, instances or functions and they are disposed of at the right moment.

## Files

- `Lifecycle.luau` - ModuleScript, put it in ServerScriptService (or ReplicatedStorage for client use).
- `Example.server.luau` - a speed change, a light and a death handler per character, and a chat listener per player.

## Usage

```lua
local Lifecycle = require(game.ServerScriptService.Lifecycle)

Lifecycle.onPlayer(function(player, track)
    track(player.Chatted:Connect(print))
end)

Lifecycle.onCharacter(function(player, character, humanoid, root, track)
    track(humanoid.Died:Connect(function() end))
end)
```

## Notes

If the humanoid or root part does not appear within 10 seconds, the setup for that character is skipped. Change `CHARACTER_TIMEOUT` if you use slow custom characters.

## Sources

- https://devforum.roblox.com/t/infinite-yield-possible-on-waitforchild/2975790
- https://devforum.roblox.com/t/infinite-yield-possible-not-breaking-anything-but-messes-with-stuff-in-the-future/1672543
