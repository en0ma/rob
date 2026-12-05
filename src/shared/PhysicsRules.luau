--!strict
local Physics = {}

function Physics.inRange(distance: number, limit: number): boolean
	return distance == distance and distance >= 0 and distance <= limit and limit < math.huge
end

return Physics
