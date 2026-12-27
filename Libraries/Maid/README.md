# Maid

Give a maid everything a feature creates, and one `:Clean()` call disconnects, destroys or cancels all of it. It takes connections, instances, threads and functions. Built for features that toggle a lot, so turning one off leaves nothing still running.

### Loading

```lua
local Maid = loadstring(game:HttpGet('https://raw.githubusercontent.com/viitals/Projects/refs/heads/main/Libraries/Maid/Maid.lua'))()
```

### Usage

Make one maid per feature. Hand it everything the feature sets up, and clean it when the feature turns off.

```lua
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')

local Feature = Maid.new()

Feature:Give(RunService.RenderStepped:Connect(function()
    -- // per frame work
end))

Feature:Give(Players.PlayerAdded:Connect(function(Player)
    -- // new player
end))

Feature:Clean()
```

`:Give` takes a connection, an instance, a function, a thread, or a table with a `Destroy` or `Disconnect` method. It hands the task back, so you can keep a reference.

### Putting properties back

This is what a maid saves you on a visuals feature. Store the old value, change it, and give the maid a function that restores it. The restore runs on `:Clean()` with everything else, so you never track originals by hand.

```lua
local function HideEffect(Effect)
    local Old = Effect.Enabled
    Effect.Enabled = false
    Feature:Give(function()
        Effect.Enabled = Old
    end)
end

Feature:Give(Character.DescendantAdded:Connect(function(Thing)
    if Thing:IsA('ParticleEmitter') or Thing:IsA('Trail') or Thing:IsA('Beam') then
        HideEffect(Thing)
    end
end))
```

One `Feature:Clean()` disconnects the watcher and re-enables every effect it touched.

### API

| Method | Returns | What it does |
| --- | --- | --- |
| `Maid.new()` | `Maid` | A fresh maid with no tasks |
| `:Give(Task)` | the task | Stores a connection, instance, function, thread or table to clean later |
| `:Remove(Task)` | nothing | Cleans one task now and drops it from the list |
| `:Clean()` | nothing | Cleans every task in reverse order and empties the list |
| `:Destroy()` | nothing | Same as `:Clean()`, so one maid can hold another |

Each task is cleaned in a `pcall`, so one that errors won't stop the rest.
