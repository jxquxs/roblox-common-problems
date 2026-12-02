# 06 - Infinite yield and things that are not loaded yet

## The problem

Output fills with "Infinite yield possible on ...", scripts silently stop, or code runs before the character, PlayerGui or a part exists. Causes seen in the threads:

- `WaitForChild` with no timeout on something that never arrives, so the script hangs forever.
- Waiting for `"Character"` as if it were a child instead of using `player.Character` and `CharacterAdded`.
- Reading `player.Character` before it exists, or after it was replaced on respawn.
- Streaming or custom characters that do not have the part the script assumes.

## The fix

`Await.luau` gives each of these a bounded wait. Every function returns `nil` after the timeout and prints which instance was missing, so the script can stop cleanly or fall back.

## Files

- `Await.luau` - ModuleScript, put it in ReplicatedStorage so both sides can use it.
- `Example.client.luau` - a LocalScript that waits for PlayerGui, a nested UI path and the humanoid, and stops if any is missing.

## Usage

```lua
local Await = require(game.ReplicatedStorage.Await)

local playerGui = Await.child(player, "PlayerGui", 15)
local button = Await.path(playerGui, { "Shop", "Main", "BuyButton" }, 15)
local character = Await.character(player, 15)
local humanoid = Await.humanoid(player, 15)
```

The timeout is optional and defaults to 10 seconds.

## Notes

If the object is supposed to exist and the wait times out, that is a bug in the setup, not something to hide. The warning tells you the full path.

## Sources

- https://devforum.roblox.com/t/infinite-yield-possible-not-breaking-anything-but-messes-with-stuff-in-the-future/1672543
- https://devforum.roblox.com/t/infinite-yield-on-something-already-loaded/3594597
- https://devforum.roblox.com/t/infinite-yield-possible-on-waitforchild/2975790
