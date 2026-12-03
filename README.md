# roblox-common-problems

<p>
  <img src="https://img.shields.io/github/stars/jxquxs/roblox-common-problems?style=social" alt="Stars">
  <img src="https://img.shields.io/github/issues/jxquxs/roblox-common-problems" alt="Issues">
  <img src="https://img.shields.io/github/issues-closed/jxquxs/roblox-common-problems" alt="Closed Issues">
</p>

<p>
  <img src="https://api.star-history.com/svg?repos=jxquxs/roblox-common-problems&type=Date" alt="Star History">
</p>

Ten problems that keep coming up on the Roblox DevForum, each with a short write-up of why it happens and a Luau module you can drop into your game. Open the folder for the problem you have, read its README, copy the module.

Every problem folder has the same layout:

- `README.md` - what goes wrong, why, and how the module fixes it.
- A ModuleScript with the fix.
- An example script that uses it.

## Requirements

- Roblox Studio.
- Nothing else. There are no external packages and no build step. If you use Rojo or Wally, the `.luau` files can be mapped like any other source file.
- `stylua.toml` is included if you format with StyLua.

## Installation

1. Clone the repository or download it as a zip.
2. Pick a problem folder from the table below.
3. In Studio, create a ModuleScript where the problem's README says to put it (ServerScriptService or ReplicatedStorage), name it after the file, and paste the contents of the `.luau` module.
4. Create a Script or LocalScript from the example if you want to see it run, or write your own code against the module's API.

The `.server.luau` and `.client.luau` suffixes tell you which kind of script the example is.

## The problems

| # | Problem | Module |
|---|---------|--------|
| 01 | Players lose their data | `SessionData` |
| 02 | Exploiters abuse RemoteEvents | `RemoteGuard` |
| 03 | Cooldowns that players can skip | `Cooldown` |
| 04 | Memory leaks from connections and leftovers | `Maid` |
| 05 | Developer products granted twice, or not at all | `Purchases` |
| 06 | Infinite yield and things that are not loaded yet | `Await` |
| 07 | DataStore and HTTP requests get throttled | `RequestQueue` |
| 08 | Lag from loops that run everywhere | `Scheduler` |
| 09 | Setup that breaks on respawn or for players who joined early | `Lifecycle` |
| 10 | Teleports fail and players get stuck | `SafeTeleport` |

## Usage

Most modules are a single `require` and a few calls. This is a complete server script that protects a remote against bad input and spam, using problem 02:

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local RemoteGuard = require(ServerScriptService.RemoteGuard)
local Check = RemoteGuard.Check

local pickupRemote = ReplicatedStorage:WaitForChild("Pickup")

RemoteGuard.connectEvent(pickupRemote, {
    schema = { Check.instance("BasePart") },
    perSecond = 3,
    burst = 6,
    handler = function(player, part)
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not root or (root.Position - part.Position).Magnitude > 15 then
            return
        end
        part:Destroy()
    end,
})
```

The client can fire `pickupRemote:FireServer(part)` as often as it likes. Calls past the limit are dropped, anything that is not a BasePart is rejected, and the range check uses the server's view of the player.

## How they fit together

The modules are independent, but a few were written to work as a set:

- 05 saves through the data module from 01.
- 01 and 07 both deal with DataStore limits. 01 keeps requests low by saving on an interval, 07 limits whatever is left.
- 02 and 03 cover the two halves of remote security: what the client may send, and how often.
- 06 and 09 cover the same family of bugs: code that runs before the character or UI is ready.

## Testing

Each example is meant to be run in Studio before you rely on the module:

- For 01, 05 and 07, turn on API access in Game Settings and test with two players in a local server.
- For 10, publish the game, since `TeleportService` does not work in Studio.
- For 02 and 03, fire the remotes from the command bar on the client with bad values and with rapid repeats, and check the server rejects them.

## How the list was chosen

The list comes from reading DevForum threads about data loss, exploits, developer product receipts, infinite yield warnings and teleport failures. The sources are linked at the bottom of each problem's README. Memory leaks (04), request throttling (07) and per-object loops (08) are patterns that appear across many threads without a single canonical one, so those READMEs link only what applies.

## License

MIT. See `LICENSE`.
