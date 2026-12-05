--!strict
local Lantern = {}

local brass = Color3.fromRGB(184, 137, 70)
local gold = Color3.fromRGB(255, 193, 99)
local dark = Color3.fromRGB(52, 43, 38)

function Lantern.attach(root: BasePart)
	if root:FindFirstChild("LanternProp") then
		return
	end
	local model = Instance.new("Model")
	model.Name = "LanternProp"
	local origin = root.CFrame * CFrame.new(1.1, -0.55, -0.25)
	local function piece(
		name: string,
		size: Vector3,
		offset: Vector3,
		color: Color3,
		material: Enum.Material
	)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.CFrame = origin * CFrame.new(offset)
		p.Color = color
		p.Material = material
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.Massless = true
		p.CastShadow = false
		p.Parent = model
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = root
		weld.Part1 = p
		weld.Parent = p
	end
	piece(
		"Base",
		Vector3.new(0.65, 0.13, 0.65),
		Vector3.new(0, -0.42, 0),
		brass,
		Enum.Material.Metal
	)
	piece("Glass", Vector3.new(0.43, 0.65, 0.43), Vector3.zero, gold, Enum.Material.Neon)
	piece("Cap", Vector3.new(0.65, 0.15, 0.65), Vector3.new(0, 0.42, 0), brass, Enum.Material.Metal)
	for _, x in { -0.25, 0.25 } do
		for _, z in { -0.25, 0.25 } do
			piece(
				"Cage",
				Vector3.new(0.065, 0.76, 0.065),
				Vector3.new(x, 0, z),
				dark,
				Enum.Material.Metal
			)
		end
	end
	piece(
		"Handle",
		Vector3.new(0.4, 0.08, 0.1),
		Vector3.new(0, 0.58, 0),
		brass,
		Enum.Material.Metal
	)
	model.Parent = root
end

return Lantern
