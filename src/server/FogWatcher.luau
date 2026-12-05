--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fog = require(ReplicatedStorage.Shared.FogRules)
local Aim = require(ReplicatedStorage.Shared.LanternAim)

local Watcher = {}
local home = Vector3.new(72, 3, 2)
local ink = Color3.fromRGB(32, 55, 65)
local shell = Color3.fromRGB(99, 140, 143)
local gold = Color3.fromRGB(255, 193, 99)

local function piece(
	model: Model,
	name: string,
	size: Vector3,
	offset: CFrame,
	color: Color3,
	shape: Enum.PartType
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = CFrame.new(home) * offset
	p.Color = color
	p.Shape = shape
	p.Material = Enum.Material.Slate
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Parent = model
	return p
end

local function create(parent: Instance): Model
	local m = Instance.new("Model")
	m.Name = "FogWatcher"
	piece(m, "Mantle", Vector3.new(3, 3.7, 2), CFrame.new(), ink, Enum.PartType.Ball)
	piece(m, "Mask", Vector3.new(2, 1.6, 0.6), CFrame.new(0, 0.5, -0.86), shell, Enum.PartType.Ball)
	for _, side in { -1, 1 } do
		local offset = CFrame.new(side * 1.2, -0.25, 0)
		offset *= CFrame.Angles(0, 0, side * math.rad(25))
		piece(m, "Fold", Vector3.new(1.2, 3.4, 0.7), offset, shell, Enum.PartType.Block)
		local eye = piece(
			m,
			"Eye",
			Vector3.new(0.24, 0.22, 0.1),
			CFrame.new(side * 0.42, 0.62, -1.16),
			gold,
			Enum.PartType.Ball
		)
		eye.Material = Enum.Material.Neon
	end
	m.WorldPivot = CFrame.new(home)
	m.Parent = parent
	return m
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	if not character then
		return nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 then
		return root
	end
	return nil
end

local function onIsland(p: Vector3): boolean
	return p.X >= 49 and p.X <= 79 and math.abs(p.Z) <= 21 and p.Y > 0 and p.Y < 12
end

local function canReach(position: Vector3, root: BasePart): boolean
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { root.Parent :: Model }
	return workspace:Raycast(position, root.Position - position, params) == nil
end

local function illuminated(position: Vector3, carrier: number): boolean
	for _, player in Players:GetPlayers() do
		local root = rootOf(player)
		if root and onIsland(root.Position) then
			local d = position - root.Position
			local f = root.CFrame.LookVector
			local range = if player.UserId == carrier then Aim.CARRY_RANGE else Aim.RANGE
			if Aim.canIlluminate(d.X, d.Y, d.Z, f.X, f.Z, range) then
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = { root.Parent :: Model }
				if not workspace:Raycast(root.Position, d, params) then
					return true
				end
			end
		end
	end
	return false
end

local function steer(position: Vector3, direction: Vector3, speed: number, dt: number): Vector3
	if direction.Magnitude <= 0.05 then
		return Vector3.zero
	end
	local forward = direction.Unit
	local side = Vector3.new(-forward.Z, 0, forward.X)
	local length = math.min(direction.Magnitude, speed * dt)
	local params = RaycastParams.new()
	params.RespectCanCollide = true
	for _, candidate in { forward, (forward + side).Unit, (forward - side).Unit } do
		local nextPosition = position + candidate * length
		if nextPosition.X >= 50 and nextPosition.X <= 78 and math.abs(nextPosition.Z) <= 19 then
			local probe = candidate * (length + 0.8)
			if not workspace:Raycast(position, probe, params) then
				return candidate * length
			end
		end
	end
	return Vector3.zero
end

function Watcher.start(
	parent: Instance,
	getCarrier: () -> number?,
	onWarning: (Player) -> (),
	onCaught: (Player) -> ()
)
	local creature = create(parent)
	local state = Fog.new()
	local position = home
	local heading = Vector3.new(0, 0, -1)
	local phase = 0
	local lastMode = ""
	local previousCarrier: number? = nil

	task.spawn(function()
		while creature.Parent do
			local dt = math.min(task.wait(0.1), 0.25)
			local id = getCarrier()
			if id ~= previousCarrier then
				state = Fog.new()
				previousCarrier = id
			end
			local player = if id then Players:GetPlayerByUserId(id) else nil
			local root = if player then rootOf(player) else nil
			local active = root ~= nil and onIsland((root :: BasePart).Position)
			local target = if active then (root :: BasePart).Position else home
			local delta = Vector3.new(target.X - position.X, 0, target.Z - position.Z)
			local distance = (target - position).Magnitude
			if root and active and not canReach(position, root) then
				distance = math.huge
			end
			local lit = if active and id then illuminated(position, id) else false
			local caught = Fog.step(state, dt, active, lit, distance)
			if state.mode ~= lastMode then
				creature:SetAttribute("Mode", state.mode)
				lastMode = state.mode
				if state.mode == "Warning" and player then
					onWarning(player)
				end
			end
			if caught and player then
				onCaught(player)
			end
			local direction = Vector3.zero
			local speed = 0
			if state.mode == "Pursuit" then
				direction = delta
				speed = 9
			elseif state.mode == "Retreat" then
				direction = -delta
				speed = 6
			elseif state.mode == "Patrol" then
				phase += dt * 0.5
				local patrol = home + Vector3.new(math.cos(phase) * 4, 0, math.sin(phase) * 6)
				direction = patrol - position
				speed = 4
			end
			local step = steer(position, direction, speed, dt)
			if step.Magnitude > 0 then
				heading = step.Unit
				position += step
			end
			creature:PivotTo(CFrame.lookAt(position, position + heading))
		end
	end)
end

return Watcher
