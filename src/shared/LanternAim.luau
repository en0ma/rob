--!strict
local Aim = {}

Aim.RANGE = 12
Aim.CARRY_RANGE = 8
Aim.MIN_DOT = 0.5

local function finite(n: number): boolean
	return n == n and math.abs(n) < math.huge
end

function Aim.canIlluminate(
	dx: number,
	dy: number,
	dz: number,
	fx: number,
	fz: number,
	range: number
): boolean
	if
		not (
			finite(dx)
			and finite(dy)
			and finite(dz)
			and finite(fx)
			and finite(fz)
			and finite(range)
		)
	then
		return false
	end
	if range <= 0 or range > Aim.RANGE then
		return false
	end
	local distance = math.sqrt(dx * dx + dy * dy + dz * dz)
	if distance > range then
		return false
	end
	local horizontal = math.sqrt(dx * dx + dz * dz)
	local facing = math.sqrt(fx * fx + fz * fz)
	if horizontal < 0.01 or facing < 0.01 then
		return false
	end
	local dot = (dx * fx + dz * fz) / (horizontal * facing)
	return dot >= Aim.MIN_DOT
end

return Aim
