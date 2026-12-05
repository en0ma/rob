--!strict
local Finish = {}

local stone = Color3.fromRGB(68, 85, 91)
local moss = Color3.fromRGB(98, 119, 99)
local dark = Color3.fromRGB(48, 67, 72)

local function rock(parent: Instance, position: Vector3, size: Vector3, rotation: number)
	local p = Instance.new("Part")
	p.Name = "CliffFacet"
	p.Size = size
	p.CFrame = CFrame.new(position) * CFrame.Angles(0, rotation, 0)
	p.Color = stone:Lerp(dark, math.abs(math.sin(rotation)) * 0.6)
	p.Material = Enum.Material.Slate
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Parent = parent
end

local function cliff(parent: Instance, center: Vector3, width: number, depth: number)
	for i = 0, 11 do
		local angle = i * math.pi / 6
		local x = math.cos(angle) * (width / 2 - 3)
		local z = math.sin(angle) * (depth / 2 - 3)
		local h = 6 + 2 * math.sin(i * 2.4)
		local offset = Vector3.new(x, -2 - h / 2, z)
		rock(parent, center + offset, Vector3.new(8, h, 8), angle)
	end
	rock(parent, center + Vector3.new(0, -6, 0), Vector3.new(width - 9, 8, depth - 8), 0)
	rock(parent, center + Vector3.new(0, -12, 0), Vector3.new(width - 15, 5, depth - 14), 0)
end

function Finish.create(parent: Instance)
	local group = Instance.new("Model")
	group.Name = "IslandSilhouettes"
	group.Parent = parent
	cliff(group, Vector3.zero, 56, 44)
	cliff(group, Vector3.new(64, 0, 0), 32, 44)
	for i = 0, 7 do
		local p = Instance.new("Part")
		p.Name = "MossCluster"
		p.Shape = Enum.PartType.Ball
		p.Size = Vector3.new(1.4, 0.45, 1.1)
		p.Position = Vector3.new(49.5 + i % 2, 0.12, -18 + i * 5)
		p.Color = moss
		p.Material = Enum.Material.Grass
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Parent = group
	end
end

return Finish
