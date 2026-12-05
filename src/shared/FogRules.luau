--!strict
local Fog = {}

Fog.WINDUP = 1.25
Fog.RETREAT = 3
Fog.ATTACK_RANGE = 3.5
Fog.DETECT_RANGE = 22

export type State = {
	mode: string,
	elapsed: number,
}

function Fog.new(): State
	return { mode = "Patrol", elapsed = 0 }
end

function Fog.step(
	state: State,
	dt: number,
	active: boolean,
	lit: boolean,
	distance: number
): boolean
	dt = math.clamp(dt, 0, 0.25)
	if not active then
		state.mode = "Patrol"
		state.elapsed = 0
		return false
	end
	if lit then
		state.mode = "Retreat"
		state.elapsed = 0
		return false
	end
	if state.mode == "Retreat" then
		state.elapsed += dt
		if state.elapsed < Fog.RETREAT then
			return false
		end
		state.mode = "Patrol"
		state.elapsed = 0
	end
	if distance > Fog.DETECT_RANGE then
		state.mode = "Patrol"
		state.elapsed = 0
		return false
	end
	if distance > Fog.ATTACK_RANGE then
		state.mode = "Pursuit"
		state.elapsed = 0
		return false
	end
	if state.mode ~= "Warning" then
		state.mode = "Warning"
		state.elapsed = 0
		return false
	end
	state.elapsed += dt
	if state.elapsed < Fog.WINDUP then
		return false
	end
	state.mode = "Retreat"
	state.elapsed = 0
	return true
end

return Fog
