# Services

A Luau library for Roblox executors. Get a service once, keep it cached, and hide the reference from anti-cheat scanners that look for loaded services.

### Loading

```lua
local Services = loadstring(game:HttpGet('https://raw.githubusercontent.com/viitals/Projects/refs/heads/main/Libraries/Services/Services.lua'))()
```

### Usage

Two ways to pull a service out. They both go through the same cache.

```lua
local Players = Services.Players
local VIM = Services:Get('VirtualInputManager')
```

First access resolves the service, wraps it with `cloneref` when the executor exposes one, and stores it. Every access after that is a plain table lookup.

### Why `cloneref`

Calling `game:GetService('VirtualInputManager')` parents the service to `game`, so a scanner that iterates `game:GetChildren()` or calls `game:FindService('VirtualInputManager')` can tell it was loaded. `cloneref` returns a clone that still works for calls on the service, but reference-equality checks and parent iteration don't see it.

On executors without `cloneref`, the library falls back to the real reference. Calls still work; the hiding is gone.

### API

| Method | Returns | What it does |
| --- | --- | --- |
| `Services.Name` | `Instance` | Metatable sugar for `Services:Get('Name')` |
| `:Get(Name)` | `Instance` | Returns the cached service for `Name`, resolving and cloning it on first access |
| `:Clear()` | nothing | Wipes the cache. The next access resolves fresh |
