--!strict
local Catalog = {}

export type Skin = {
	id: string,
	name: string,
	requirement: string,
	rgb: { number },
}

Catalog.skins = {
	{ id = "brass", name = "Courier Brass", requirement = "free", rgb = { 184, 137, 70 } },
	{ id = "slate", name = "Memory Slate", requirement = "memory", rgb = { 78, 134, 145 } },
	{ id = "ivory", name = "Archive Ivory", requirement = "resonance", rgb = { 221, 210, 177 } },
	{ id = "rose", name = "Rose Gilt", requirement = "pass", rgb = { 191, 111, 106 } },
}

function Catalog.find(id: string): Skin?
	for _, skin in Catalog.skins do
		if skin.id == id then
			return skin
		end
	end
	return nil
end

function Catalog.allowed(id: string, memory: boolean, resonance: boolean, pass: boolean): boolean
	local skin = Catalog.find(id)
	if not skin then
		return false
	end
	return skin.requirement == "free"
		or (skin.requirement == "memory" and memory)
		or (skin.requirement == "resonance" and resonance)
		or (skin.requirement == "pass" and pass)
end

return Catalog
