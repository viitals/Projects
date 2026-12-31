# Table of Contents

Luau libraries, utilities and scripts for Roblox executors.

## Libraries

Code you load into other scripts.

### [ConnectionManager](Libraries/ConnectionManager)

Find a signal's connections with getconnections and disable them, with a restore you hand to a maid.

```lua
local ConnectionManager = loadstring(game:HttpGet('https://raw.githubusercontent.com/viitals/Projects/refs/heads/main/Libraries/ConnectionManager/ConnectionManager.lua'))()
```

### [Drawing](Libraries/Drawing)

Lines, boxes, circles, text and images on screen, made of normal Roblox GUI objects and removed with one call.

```lua
local DrawingLibrary = loadstring(game:HttpGet('https://raw.githubusercontent.com/viitals/Projects/refs/heads/main/Libraries/Drawing/Drawing.lua'))()
```

### [Esp](Libraries/Esp)

Boxes, names, health bars, skeletons, tracers and more on every other player, each one turned on with a flag.

```lua
local ESP = loadstring(game:HttpGet('https://raw.githubusercontent.com/viitals/Projects/refs/heads/main/Libraries/Esp/Esp.lua'))()
```

### [HookManager](Libraries/HookManager)

Hook game metamethods and functions with one handler each, and turn them off or undo them whenever you want.

```lua
local HookManager = loadstring(game:HttpGet('https://raw.githubusercontent.com/viitals/Projects/refs/heads/main/Libraries/HookManager/HookManager.lua'))()
```

### [Maid](Libraries/Maid)

Hand it connections, instances, threads and functions, then clean them all with one call when a feature turns off.

```lua
local Maid = loadstring(game:HttpGet('https://raw.githubusercontent.com/viitals/Projects/refs/heads/main/Libraries/Maid/Maid.lua'))()
```

## Utilities

Standalone tools for development.

### [SaveInstancer](Utilities/SaveInstancer)

Dumps every client script and module in a Roblox place to disk, with a summary of the instances worth looking at.

```lua
local SaveInstancer = loadstring(game:HttpGet('https://raw.githubusercontent.com/viitals/Projects/refs/heads/main/Utilities/SaveInstancer/SaveInstancer.lua'))()
```

## Scripts

_To be added._
