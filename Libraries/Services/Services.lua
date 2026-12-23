-- // Variables
local CloneRef = cloneref or function(X) return X end
local Cache = {}

local Services = {}

-- // Core
function Services:Get(Name)
	local Cached = Cache[Name]
	if Cached then return Cached end
	local Service = CloneRef(game:GetService(Name))
	Cache[Name] = Service
	return Service
end

function Services:Clear()
	table.clear(Cache)
end

-- // Return
return setmetatable(Services, {
	__index = function(Self, Name)
		return rawget(Self, Name) or Self:Get(Name)
	end
})
