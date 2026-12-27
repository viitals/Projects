# ConnectionManager

Take a signal's connections with `getconnections` and shut them off, so the game's own listeners stop firing. Every call returns a restore you drop into a maid, so a feature puts them back when it's done. HookManager does the same for the game's functions.

### Loading

```lua
local ConnectionManager = loadstring(game:HttpGet('https://raw.githubusercontent.com/viitals/Projects/refs/heads/main/Libraries/ConnectionManager/ConnectionManager.lua'))()
```

### Usage

Switch off every connection on a signal and keep the restore. This is the usual move against a client anti-cheat that watches your character, where `Feature` is a maid holding the teardown:

```lua
local Players = game:GetService('Players')

local Character = Players.LocalPlayer.Character
Feature:Give(ConnectionManager:Disable(Character.DescendantAdded))

Feature:Clean()
```

### Filtering

Pass a filter and only the connections you pick get touched, so you can stop the anti-cheat's listener and leave the game's real ones alone. It runs for each connection and returns true to switch that one off:

```lua
Feature:Give(ConnectionManager:Disable(Character.DescendantAdded, function(Connection)
    return debug.info(Connection.Function, 's'):find('Anti') ~= nil
end))
```

You can also pass a single connection instead of a signal, for when you already hold the one you want gone:

```lua
Feature:Give(ConnectionManager:Disable(SomeConnection))
```

### Restoring

`:Disable()` and `:Enable()` are the path you want, because the connection still reads as connected, which gets past anti-cheats that check their own listeners are alive. The restore switches those back on.

Executors without `:Disable()` fall back to `:Disconnect()`, which is permanent. Those don't go in the restore, since a disconnected connection can't come back the same way, so treat that as one-way.

### Limits

This only reaches connections that live on a signal you can name. A scan that runs as a plain loop in its own thread, a `while` loop with a `task.wait`, has no connection to grab, so you can't switch it off this way. Hook the remote it reports through with HookManager instead.

A `Heartbeat` or `RenderStepped` scan is a connection, so you can reach it, but filter down to the anti-cheat's own one. Disabling everything on a signal that busy takes the game down with it.

### API

| Method | Returns | What it does |
| --- | --- | --- |
| `:Disable(Target, Filter)` | restore function | Switches off the connections on a signal, or a single connection you pass. With `Filter`, only the ones it returns true for |

Give the restore to a maid with `:Give`, and one `:Clean()` switches back on every connection that supported `:Disable()`.

### Requires

An executor with `getconnections`, plus `:Disable()` and `:Enable()` on the connection objects for a reversible result (`:Disconnect()` otherwise). Filtering by the connected function reads `Connection.Function`, which is also executor-dependent.
