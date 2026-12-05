--!strict
local Lookout = {}

function Lookout.create(
	world: Instance,
	prompt: (BasePart, string, string) -> ProximityPrompt,
	near: (Player, BasePart) -> BasePart?,
	tell: (Player, string) -> ()
)
	local group = Instance.new("Model")
	group.Name = "CartographersLookout"
	group.Parent = world
	local stone = Color3.fromRGB(83, 110, 110)
	local wood = Color3.fromRGB(104, 75, 53)
	local gold = Color3.fromRGB(255, 193, 99)
	local function piece(
		name: string,
		size: Vector3,
		position: Vector3,
		color: Color3,
		material: Enum.Material,
		solid: boolean
	): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Position = position
		p.Color = color
		p.Material = material
		p.Anchored = true
		p.CanCollide = solid
		p.CanQuery = solid
		p.CanTouch = false
		p.Parent = group
		return p
	end
	piece(
		"Walkway",
		Vector3.new(10, 1, 7),
		Vector3.new(84, -0.5, -3),
		wood,
		Enum.Material.Wood,
		true
	)
	piece(
		"Terrace",
		Vector3.new(14, 2, 18),
		Vector3.new(95, -1, -3),
		stone,
		Enum.Material.Slate,
		true
	)
	for _, z in { -11.5, 5.5 } do
		piece(
			"GuardRail",
			Vector3.new(14, 2, 0.4),
			Vector3.new(95, 1, z),
			wood,
			Enum.Material.Wood,
			true
		)
	end
	piece(
		"OuterRail",
		Vector3.new(0.4, 2, 18),
		Vector3.new(101.8, 1, -3),
		wood,
		Enum.Material.Wood,
		true
	)
	local marker = piece(
		"CartographerStone",
		Vector3.new(2, 5, 2),
		Vector3.new(95, 2.5, -3),
		stone,
		Enum.Material.Slate,
		true
	)
	piece(
		"Rune",
		Vector3.new(0.15, 1.5, 1),
		Vector3.new(93.94, 3.4, -3),
		gold,
		Enum.Material.Neon,
		false
	)
	local action = prompt(marker, "Read inscription", "Cartographer's lookout")
	action.Triggered:Connect(function(player)
		if near(player, marker) then
			tell(player, "The Guild drew every road. Then the roads forgot their own names.")
		end
	end)
	local inscription = piece(
		"SecondInscription",
		Vector3.new(2, 3, 2),
		Vector3.new(98, 1.5, 2),
		stone,
		Enum.Material.Slate,
		true
	)
	local second = prompt(inscription, "Read inscription", "The bellkeeper")
	second.Triggered:Connect(function(player)
		if near(player, inscription) then
			tell(player, "A bell is not a lock. It is a promise that someone will remember.")
		end
	end)
end

return Lookout
