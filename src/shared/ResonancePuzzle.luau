--!strict
local Puzzle = {}

Puzzle.WINDOW = 18

export type State = {
	first: string?,
	deadline: number,
	solved: boolean,
}

function Puzzle.new(): State
	return { first = nil, deadline = 0, solved = false }
end

function Puzzle.expire(state: State, now: number): boolean
	if not state.solved and state.first and now >= state.deadline then
		state.first = nil
		state.deadline = 0
		return true
	end
	return false
end

function Puzzle.activate(state: State, beacon: string, now: number): string
	if state.solved or (beacon ~= "west" and beacon ~= "east") then
		return "ignored"
	end
	Puzzle.expire(state, now)
	if not state.first then
		state.first = beacon
		state.deadline = now + Puzzle.WINDOW
		return "armed"
	end
	if state.first == beacon then
		return "ignored"
	end
	state.solved = true
	return "solved"
end

return Puzzle
