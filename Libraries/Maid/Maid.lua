-- // Variables
local Maid = {}
Maid.__index = Maid

-- // Cleanup
local function CleanTask(Task)
    local Kind = typeof(Task)
    if Kind == 'RBXScriptConnection' then
        Task:Disconnect()
    elseif Kind == 'Instance' then
        Task:Destroy()
    elseif Kind == 'function' then
        Task()
    elseif Kind == 'thread' then
        task.cancel(Task)
    elseif Kind == 'table' then
        if Task.Destroy then
            Task:Destroy()
        elseif Task.Disconnect then
            Task:Disconnect()
        end
    end
end

-- // Core
function Maid.new()
    return setmetatable({ ['Tasks'] = {} }, Maid)
end

function Maid:Give(Task)
    table.insert(self['Tasks'], Task)
    return Task
end

function Maid:Remove(Task)
    local Tasks = self['Tasks']
    for Index = #Tasks, 1, -1 do
        if Tasks[Index] == Task then
            table.remove(Tasks, Index)
            pcall(CleanTask, Task)
            break
        end
    end
end

function Maid:Clean()
    local Tasks = self['Tasks']
    self['Tasks'] = {}
    for Index = #Tasks, 1, -1 do
        pcall(CleanTask, Tasks[Index])
    end
end

Maid.Destroy = Maid.Clean

-- // Return
return Maid
