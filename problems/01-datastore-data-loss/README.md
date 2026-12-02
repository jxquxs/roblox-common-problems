# 01 - Players lose their data

## The problem

Players report that coins, levels or items disappeared. Almost every thread about this on the DevForum ends in one of the same causes:

- The load failed (throttling, an outage) and the script treated that as "new player", then saved default data over the real data on leave or autosave.
- The same player was loaded on two servers at once and the older copy was saved last.
- The server shut down before the final save finished.
- `SetAsync` was used, which overwrites without looking at what was there.

## The fix

`SessionData.luau` keeps each player's data in memory and only touches the DataStore to load, autosave and release.

- A failed load never produces default data. After the retries run out the player is kicked with a message and nothing is written.
- Each record carries a lock with the server's job id. A second server cannot claim the data until the first releases it, or until the lock has gone 30 minutes without a refresh.
- All writes go through `UpdateAsync` and are skipped if this server no longer owns the lock.
- Failed calls are retried with exponential backoff.
- `BindToClose` saves and releases every session in parallel before the server dies.
- A player who leaves and rejoins the same server quickly waits for the previous save to finish before loading.

## Files

- `SessionData.luau` - ModuleScript, put it in ServerScriptService.
- `Example.server.luau` - Script that builds a `leaderstats` folder from the loaded data and pays coins every minute.

## Usage

```lua
local SessionData = require(game.ServerScriptService.SessionData)

local data = SessionData.WaitFor(player)   -- yields until loaded, nil if the player left or failed to load
data.Coins += 10                           -- mutate the table, it is saved automatically

SessionData.Get(player)                    -- the table, or nil if not loaded yet
SessionData.Save(player, false)            -- force a save and wait for it, returns true or false
```

Edit `TEMPLATE` at the top of the module to define your fields. New fields added later are filled in for existing players on load.

Enable "Enable Studio Access to API Services" in Game Settings to test in Studio.

## Notes

The returned table is shared, not a copy. Do not pass it through a BindableEvent or RemoteEvent and expect to mutate the original.

## Sources

- https://devforum.roblox.com/t/data-store-issue/243422
- https://devforum.roblox.com/t/causes-of-player-data-loss/286399
- https://devforum.roblox.com/t/implementing-player-data-and-purchasing-systems/2839941
