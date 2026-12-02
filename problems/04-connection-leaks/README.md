# 04 - Memory leaks from connections and leftovers

## The problem

Memory climbs the longer a server runs, and old rounds keep running code. The usual causes:

- A connection to a long-lived object (`RunService`, `workspace`, a service) is made per round or per player and never disconnected.
- Instances created for a round are never destroyed.
- Tables keyed by player keep the player after they leave.

## The fix

`Maid.luau` collects everything a unit of work creates and disposes of all of it with one call. It accepts connections, instances, functions, threads and any table with `Destroy` or `Disconnect`. Items are cleaned in reverse order and one failing item does not stop the others.

## Files

- `Maid.luau` - ModuleScript, put it in ReplicatedStorage if you need it on both sides, otherwise ServerScriptService.
- `Example.server.luau` - a round object that connects to Heartbeat and workspace, creates a part, and cleans all of it when the timer ends.

## Usage

```lua
local Maid = require(path.to.Maid)

local maid = Maid.new()
maid:GiveTask(RunService.Heartbeat:Connect(update))
maid:GiveTask(workspace.ChildAdded:Connect(onChild))
local part = maid:GiveTask(Instance.new("Part"))
maid:GiveTask(function() print("cleaned") end)

maid:Clean()   -- disconnects, destroys, runs the function
```

`maid:Remove(item)` stops tracking an item without disposing of it. A maid has a `Destroy` method, so it can be given to another maid.

## Notes

Make one maid per owner (a round, a player, a character), and clean it where that owner ends.
