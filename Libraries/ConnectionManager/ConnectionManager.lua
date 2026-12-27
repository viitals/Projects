-- // Variables
local ConnectionManager = {}

-- // Helpers
local function DisableConnection(Connection)
    if Connection.Disable then
        Connection:Disable()
        return true
    end
    Connection:Disconnect()
    return false
end

-- // Core
function ConnectionManager:Disable(Target, Filter)
    local Disabled = {}
    if typeof(Target) == 'RBXScriptSignal' then
        for _, Connection in getconnections(Target) do
            if (not Filter or Filter(Connection)) and DisableConnection(Connection) then
                table.insert(Disabled, Connection)
            end
        end
    elseif DisableConnection(Target) then
        table.insert(Disabled, Target)
    end
    return function()
        for _, Connection in Disabled do
            Connection:Enable()
        end
    end
end

-- // Return
return ConnectionManager
