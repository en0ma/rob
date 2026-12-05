--!strict
local Rules = {}

Rules.START_LIGHT = 60
Rules.BRIDGE_COST = 40
Rules.MEMORY_COST = 30

export type State = {
	light: number,
	bridge: boolean,
	memory: boolean,
	carrier: number?,
	complete: boolean,
}

function Rules.new(): State
	return {
		light = Rules.START_LIGHT,
		bridge = false,
		memory = false,
		carrier = nil,
		complete = false,
	}
end

function Rules.illuminate(state: State, target: string): boolean
	if state.complete then
		return false
	end
	if target == "bridge" and not state.bridge and state.light >= Rules.BRIDGE_COST then
		state.light -= Rules.BRIDGE_COST
		state.bridge = true
		return true
	end
	if target == "memory" and not state.memory and state.light >= Rules.MEMORY_COST then
		state.light -= Rules.MEMORY_COST
		state.memory = true
		return true
	end
	return false
end

function Rules.claim(state: State, userId: number): boolean
	if state.complete or state.carrier ~= nil then
		return false
	end
	state.carrier = userId
	return true
end

function Rules.drop(state: State, userId: number): boolean
	if state.complete or state.carrier ~= userId then
		return false
	end
	state.carrier = nil
	return true
end

function Rules.extract(state: State, userId: number): boolean
	if state.complete or state.carrier ~= userId then
		return false
	end
	state.carrier = nil
	state.complete = true
	return true
end

return Rules
