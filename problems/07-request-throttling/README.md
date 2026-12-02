# 07 - DataStore and HTTP requests get throttled

## The problem

Calls start failing with throttling errors, or are dropped, because the server went over its request budget. It usually comes from saving on every change (every coin, every XP point) or from loops that call a service without counting.

## The fix

`RequestQueue.luau` is a token bucket in front of any yielding call. Calls are served in the order they arrive. When the budget is empty a call waits for its turn instead of failing. Results come back in `pcall` style.

## Files

- `RequestQueue.luau` - ModuleScript, put it in ServerScriptService.
- `Example.server.luau` - a DataStore update behind a queue whose rate follows the player count.

## Usage

```lua
local RequestQueue = require(game.ServerScriptService.RequestQueue)

local queue = RequestQueue.new(60)          -- requests per minute, optional burst as second argument
local ok, result = queue:Run(store.UpdateAsync, store, key, transform)

queue:SetRate(60 + #Players:GetPlayers() * 10)
queue:Pending()                              -- how many callers are waiting
```

## Notes

The numbers in the example are the DataStore limits at the time of writing: a base of 60 requests per minute plus 10 per player. HttpService has its own, separate limit. Check the Creator Hub documentation for the current values and set the rate to match.

Do not cancel a thread that is waiting in the queue, it would block the callers behind it.

Throttling is only half of the fix. Keep data in memory and save on an interval and on leave, as in problem 01, instead of on every change.

## Sources

- https://devforum.roblox.com/t/implementing-player-data-and-purchasing-systems/2839941
