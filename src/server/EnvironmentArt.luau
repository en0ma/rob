--!strict
local Art = {}

local wood = Color3.fromRGB(101, 70, 49)
local darkWood = Color3.fromRGB(52, 43, 38)
local brass = Color3.fromRGB(187, 143, 72)
local glow = Color3.fromRGB(255, 193, 99)
local stone = Color3.fromRGB(85, 106, 106)
local paper = Color3.fromRGB(218, 194, 151)
local roof = Color3.fromRGB(49, 83, 89)

local function detail(
	parent: Instance,
	name: string,
	size: Vector3,
	frame: CFrame,
	color: Color3,
	material: Enum.Material
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = frame
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function block(
	parent: Instance,
	name: string,
	size: Vector3,
	position: Vector3,
	color: Color3,
	material: Enum.Material
): Part
	return detail(parent, name, size, CFrame.new(position), color, material)
end

local function model(parent: Instance, name: string): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

local function lamp(parent: Instance, at: Vector3, lit: boolean)
	local m = model(parent, "SignalLantern")
	block(m, "Foot", Vector3.new(0.9, 0.25, 0.9), at, brass, Enum.Material.Metal)
	block(
		m,
		"Glass",
		Vector3.new(0.62, 1.05, 0.62),
		at + Vector3.new(0, 0.64, 0),
		glow,
		Enum.Material.Neon
	)
	block(
		m,
		"Cap",
		Vector3.new(0.9, 0.22, 0.9),
		at + Vector3.new(0, 1.28, 0),
		brass,
		Enum.Material.Metal
	)
	for _, x in { -0.35, 0.35 } do
		for _, z in { -0.35, 0.35 } do
			block(
				m,
				"Cage",
				Vector3.new(0.09, 1.2, 0.09),
				at + Vector3.new(x, 0.65, z),
				darkWood,
				Enum.Material.Metal
			)
		end
	end
	if lit then
		local light = Instance.new("PointLight")
		light.Color = glow
		light.Brightness = 1.6
		light.Range = 13
		light.Shadows = false
		light.Parent = m:FindFirstChild("Glass")
	end
end

local function cottage(parent: Instance, center: Vector3)
	local m = model(parent, "TimberCottage")
	local function b(
		name: string,
		size: Vector3,
		offset: Vector3,
		color: Color3,
		material: Enum.Material
	): Part
		return block(m, name, size, center + offset, color, material)
	end
	b("Foundation", Vector3.new(9, 0.8, 8), Vector3.new(0, 0.4, 0), stone, Enum.Material.Slate)
	local wall =
		b("Plaster", Vector3.new(8, 5.5, 7), Vector3.new(0, 3.55, 0), paper, Enum.Material.Concrete)
	wall.CanCollide = true
	wall.CanQuery = true
	for _, x in { -4, 4 } do
		for _, z in { -3.5, 3.5 } do
			b(
				"TimberPost",
				Vector3.new(0.35, 5.7, 0.35),
				Vector3.new(x, 3.55, z),
				wood,
				Enum.Material.Wood
			)
		end
	end
	for _, y in { 1, 3.5, 6.2 } do
		for _, z in { -3.55, 3.55 } do
			b(
				"CrossBeam",
				Vector3.new(8.2, 0.24, 0.26),
				Vector3.new(0, y, z),
				wood,
				Enum.Material.Wood
			)
		end
	end
	for _, side in { -1, 1 } do
		detail(
			m,
			"Roof",
			Vector3.new(5.4, 0.42, 8.5),
			CFrame.new(center + Vector3.new(side * 2.2, 7.55, 0))
				* CFrame.Angles(0, 0, -side * math.rad(32)),
			roof,
			Enum.Material.Slate
		)
	end
	b("Ridge", Vector3.new(0.5, 0.5, 8.7), Vector3.new(0, 8.9, 0), darkWood, Enum.Material.Wood)
	for _, side in { -1, 1 } do
		for row = 0, 3 do
			local x = side * (0.9 + row * 1.05)
			local y = 8.75 - math.abs(x) * 0.625
			detail(
				m,
				"RoofBatten",
				Vector3.new(0.16, 0.16, 8.65),
				CFrame.new(center + Vector3.new(x, y + 0.22, 0))
					* CFrame.Angles(0, 0, -side * math.rad(32)),
				darkWood,
				Enum.Material.Wood
			)
		end
	end
	b(
		"Chimney",
		Vector3.new(1.1, 3.1, 1.1),
		Vector3.new(-2.6, 8, -2.1),
		stone,
		Enum.Material.Brick
	)
	b(
		"ChimneyCap",
		Vector3.new(1.4, 0.28, 1.4),
		Vector3.new(-2.6, 9.6, -2.1),
		darkWood,
		Enum.Material.Slate
	)
	b(
		"Door",
		Vector3.new(2, 3.2, 0.18),
		Vector3.new(0, 2.4, 3.6),
		darkWood,
		Enum.Material.WoodPlanks
	)
	for _, x in { -2.6, 2.6 } do
		b(
			"WindowFrame",
			Vector3.new(1.65, 1.8, 0.22),
			Vector3.new(x, 4, 3.62),
			wood,
			Enum.Material.Wood
		)
		b("Window", Vector3.new(1.25, 1.4, 0.16), Vector3.new(x, 4, 3.78), glow, Enum.Material.Neon)
		b(
			"Mullion",
			Vector3.new(0.12, 1.55, 0.2),
			Vector3.new(x, 4, 3.91),
			wood,
			Enum.Material.Wood
		)
	end
	lamp(m, center + Vector3.new(1.6, 2.5, 3.85), false)
end

local function tree(parent: Instance, at: Vector3, scale: number)
	local m = model(parent, "FoldedPine")
	block(
		m,
		"Trunk",
		Vector3.new(0.8, 5, 0.8) * scale,
		at + Vector3.new(0, 2.5, 0) * scale,
		wood,
		Enum.Material.Wood
	)
	for i = 1, 3 do
		local width = (6 - i * 1.2) * scale
		local crown = block(
			m,
			"Crown",
			Vector3.new(width, 2.8 * scale, width),
			at + Vector3.new(0, 2 + i * 1.75, 0) * scale,
			Color3.fromRGB(42 + i * 12, 83 + i * 9, 79 + i * 5),
			Enum.Material.Grass
		)
		crown.Shape = Enum.PartType.Ball
	end
end

function Art.environment(parent: Instance)
	local group = model(parent, "HandcraftedEnvironment")
	for _, at in { Vector3.new(-19, 0, -16), Vector3.new(-6, 0, -16), Vector3.new(8, 0, -16) } do
		cottage(group, at)
	end
	for _, at in
		{
			Vector3.new(51, 0, -18),
			Vector3.new(77, 0, -17),
			Vector3.new(77, 0, 17),
			Vector3.new(52, 0, 17),
			Vector3.new(-25, 0, 17),
		}
	do
		tree(group, at, 1)
	end
	for i = 0, 16 do
		local x = -25 + i * 3
		block(
			group,
			"Cobble",
			Vector3.new(2.75, 0.12, 4),
			Vector3.new(x, 0.06, 2),
			stone,
			Enum.Material.Cobblestone
		)
	end
	for i = 0, 10 do
		local x = 17 + i * 4
		block(
			group,
			"WalkwayPlank",
			Vector3.new(3.8, 0.12, 7.8),
			Vector3.new(x, 0.06, 33),
			wood,
			Enum.Material.WoodPlanks
		)
		for _, z in { 29.4, 36.6 } do
			block(
				group,
				"RailPost",
				Vector3.new(0.3, 2, 0.3),
				Vector3.new(x, 1, z),
				darkWood,
				Enum.Material.Wood
			)
		end
	end
	for _, z in { 29.4, 36.6 } do
		-- Rail only on the central span; leave the two access paths open.
		local rail = block(
			group,
			"GuardRail",
			Vector3.new(27, 0.65, 0.32),
			Vector3.new(37, 1.35, z),
			wood,
			Enum.Material.Wood
		)
		rail.CanCollide = true
		rail.CanQuery = true
	end
	for _, at in
		{
			Vector3.new(-9, 0, -5),
			Vector3.new(19, 0, 19),
			Vector3.new(55, 0, 19),
			Vector3.new(67, 0, 1),
		}
	do
		block(
			group,
			"LanternPedestal",
			Vector3.new(0.45, 3, 0.45),
			at + Vector3.new(0, 1.5, 0),
			darkWood,
			Enum.Material.Wood
		)
		lamp(group, at + Vector3.new(0, 3, 0), true)
	end
end

function Art.bridge(parent: Instance, center: Vector3): Model
	local m = model(parent, "RestoredBridgeArt")
	for i = 0, 9 do
		block(
			m,
			"Plank",
			Vector3.new(1.92, 0.16, 9.8),
			center + Vector3.new(-9 + i * 2, 0.58, 0),
			wood,
			Enum.Material.WoodPlanks
		)
	end
	for _, z in { -4.65, 4.65 } do
		block(
			m,
			"GildedRail",
			Vector3.new(20, 0.22, 0.22),
			center + Vector3.new(0, 2.2, z),
			brass,
			Enum.Material.Metal
		)
		for _, x in { -9, -3, 3, 9 } do
			block(
				m,
				"BridgePost",
				Vector3.new(0.26, 2, 0.26),
				center + Vector3.new(x, 1.45, z),
				brass,
				Enum.Material.Metal
			)
		end
	end
	return m
end

function Art.clock(parent: Instance, center: Vector3): Model
	local m = model(parent, "ClockArt")
	local frame = CFrame.new(center) * CFrame.Angles(0, math.rad(90), 0)
	local body =
		detail(m, "BrassCase", Vector3.new(0.7, 2.8, 2.8), frame, brass, Enum.Material.Metal)
	body.Shape = Enum.PartType.Cylinder
	local face = detail(
		m,
		"EnamelFace",
		Vector3.new(0.12, 2.34, 2.34),
		frame * CFrame.new(-0.41, 0, 0),
		paper,
		Enum.Material.SmoothPlastic
	)
	face.Shape = Enum.PartType.Cylinder
	for i = 0, 11 do
		local a = i * math.pi / 6
		detail(
			m,
			"HourMark",
			Vector3.new(0.08, 0.15, 0.15),
			frame * CFrame.new(-0.49, math.cos(a), math.sin(a)),
			darkWood,
			Enum.Material.Metal
		)
	end
	detail(
		m,
		"MinuteHand",
		Vector3.new(0.1, 0.9, 0.12),
		frame * CFrame.new(-0.52, 0.4, 0),
		darkWood,
		Enum.Material.Metal
	)
	detail(
		m,
		"HourHand",
		Vector3.new(0.1, 0.12, 0.6),
		frame * CFrame.new(-0.54, 0, 0.23),
		darkWood,
		Enum.Material.Metal
	)
	return m
end

function Art.tower(parent: Instance, center: Vector3): Model
	local m = model(parent, "RestoredTowerArt")
	block(
		m,
		"TowerPlaster",
		Vector3.new(5.6, 11.5, 5.6),
		center + Vector3.new(0, 6, 0),
		paper,
		Enum.Material.Concrete
	)
	block(
		m,
		"StoneBase",
		Vector3.new(7, 1, 7),
		center + Vector3.new(0, 0.5, 0),
		stone,
		Enum.Material.Slate
	)
	for _, x in { -2.9, 2.9 } do
		for _, z in { -2.9, 2.9 } do
			block(
				m,
				"Timber",
				Vector3.new(0.35, 12, 0.35),
				center + Vector3.new(x, 6, z),
				darkWood,
				Enum.Material.Wood
			)
		end
	end
	for _, y in { 1, 4, 8, 11.9 } do
		block(
			m,
			"Cornice",
			Vector3.new(6.5, 0.3, 6.5),
			center + Vector3.new(0, y, 0),
			brass,
			Enum.Material.Metal
		)
	end
	for _, side in { -1, 1 } do
		detail(
			m,
			"TowerRoof",
			Vector3.new(4.5, 0.4, 7.2),
			CFrame.new(center + Vector3.new(side * 1.8, 13.2, 0))
				* CFrame.Angles(0, 0, -side * math.rad(35)),
			roof,
			Enum.Material.Slate
		)
	end
	Art.clock(m, center + Vector3.new(0, 10, 3.4))
	return m
end

function Art.visible(m: Model, visible: boolean)
	for _, object in m:GetDescendants() do
		if object:IsA("BasePart") then
			object.Transparency = if visible then 0 else 1
		end
	end
end

function Art.lighting(lighting: Lighting)
	lighting.ClockTime = 17.4
	lighting.Brightness = 2.4
	lighting.Ambient = Color3.fromRGB(66, 82, 98)
	lighting.OutdoorAmbient = Color3.fromRGB(118, 133, 151)
	lighting.EnvironmentDiffuseScale = 0.6
	lighting.EnvironmentSpecularScale = 0.7
	lighting.GlobalShadows = true
	local atmosphere = Instance.new("Atmosphere")
	atmosphere.Density = 0.28
	atmosphere.Offset = 0.15
	atmosphere.Color = Color3.fromRGB(171, 194, 205)
	atmosphere.Decay = Color3.fromRGB(61, 83, 105)
	atmosphere.Haze = 1.5
	atmosphere.Glare = 0.1
	atmosphere.Parent = lighting
	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.25
	bloom.Size = 22
	bloom.Threshold = 1.4
	bloom.Parent = lighting
	local grade = Instance.new("ColorCorrectionEffect")
	grade.Contrast = 0.12
	grade.Saturation = -0.08
	grade.TintColor = Color3.fromRGB(255, 244, 228)
	grade.Parent = lighting
end

return Art
