# 08 - Lag from loops that run everywhere

## The problem

A script creates its own `while true do task.wait() end` loop, or its own Heartbeat connection, for every pickup, NPC or UI element. Hundreds of loops run on their own schedules, one slow or erroring loop is hard to find, and none of them can be stopped cleanly.

## The fix

`Scheduler.luau` runs every repeating job from one shared Heartbeat connection.

- `every(seconds, fn)` runs a job at its own interval.
- `everyFrame(fn)` runs it each frame.
- `fn` receives the time since its last run.
- An error in one job is caught and printed, the others keep running.
- Each call returns a function that cancels the job. When no jobs are left the Heartbeat connection is dropped.

Work on many objects belongs in one job that loops over a table, not in one job per object.

## Files

- `Scheduler.luau` - ModuleScript, put it in ReplicatedStorage to use on both client and server.
- `Example.server.luau` - health regeneration for all players in one job per second.
- `Example.client.luau` - spinning tagged parts in one per-frame job.

## Usage

```lua
local Scheduler = require(game.ReplicatedStorage.Scheduler)

local stop = Scheduler.every(0.5, function(elapsed)
    -- runs twice a second
end)

stop()
```

## Notes

Jobs run on the frame that first passes their interval, so the real gap can be a little longer than requested. Do not yield inside a job.
