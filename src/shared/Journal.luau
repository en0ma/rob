--!strict
local Journal = {}

export type Record = {
	clock: boolean,
	memory: boolean,
	resonance: boolean,
}

function Journal.new(): Record
	return { clock = false, memory = false, resonance = false }
end

function Journal.normalize(value: any): Record
	if type(value) ~= "table" then
		return Journal.new()
	end
	return {
		clock = value.clock == true,
		memory = value.memory == true,
		resonance = value.resonance == true,
	}
end

function Journal.merge(a: Record, b: Record): Record
	return {
		clock = a.clock or b.clock,
		memory = a.memory or b.memory,
		resonance = a.resonance or b.resonance,
	}
end

function Journal.count(record: Record): number
	return (if record.clock then 1 else 0)
		+ (if record.memory then 1 else 0)
		+ (if record.resonance then 1 else 0)
end

return Journal
