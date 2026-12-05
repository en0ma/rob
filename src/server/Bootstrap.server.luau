--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local Rules = require(ReplicatedStorage.Shared.ExpeditionRules)
local Art = require(script.Parent.EnvironmentArt)
local Pose = require(script.Parent.CarryPose)
local Physics = require(ReplicatedStorage.Shared.PhysicsRules)
local Finish = require(script.Parent.WorldFinish)
local Metrics = require(script.Parent.AlphaMetrics)
local Lantern = require(script.Parent.CourierLantern)
local Aim = require(ReplicatedStorage.Shared.LanternAim)
local Watcher = require(script.Parent.FogWatcher)
local Puzzle = require(ReplicatedStorage.Shared.ResonancePuzzle)
local JournalService = require(script.Parent.JournalService)
local puzzle = Puzzle.new()
local contributors: { [number]: boolean } = {}
local state = Rules.new()
local restored = 0
local memories = 0

local ink = Color3.fromRGB(23, 38, 51)
local teal = Color3.fromRGB(56, 108, 112)
local amber = Color3.fromRGB(255, 195, 106)
local moss = Color3.fromRGB(132, 151, 119)
local wood = Color3.fromRGB(117, 82, 57)

Art.lighting(Lighting)

local world = Instance.new("Folder")
world.Name = "Expedition"
world.Parent = workspace

local snapshot = Instance.new("Folder")
snapshot.Name = "ExpeditionState"
snapshot.Parent = ReplicatedStorage

local feedback = Instance.new("RemoteEvent")
feedback.Name = "LanternFeedback"
feedback.Parent = ReplicatedStorage
local lastFeedback: { [Player]: number } = {}

local function tell(player: Player, message: string)
	local now = os.clock()
	if now - (lastFeedback[player] or -10) >= 1 then
		lastFeedback[player] = now
		feedback:FireClient(player, message)
	end
end

local function part(name: string, size: Vector3, position: Vector3, color: Color3): Part
	local object = Instance.new("Part")
	object.Name = name
	object.Anchored = true
	object.Size = size
	object.Position = position
	object.Color = color
	object.Material = Enum.Material.WoodPlanks
	object.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.65, 0, 1, 1)
	object.TopSurface = Enum.SurfaceType.Smooth
	object.BottomSurface = Enum.SurfaceType.Smooth
	object.Parent = world
	return object
end

local function sign(anchor: BasePart, message: string)
	local board = Instance.new("BillboardGui")
	board.Size = UDim2.fromOffset(210, 58)
	board.StudsOffset = Vector3.new(0, 3.5, 0)
	board.MaxDistance = 42
	board.AlwaysOnTop = false
	board.Parent = anchor
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = ink
	label.BackgroundTransparency = 0.15
	label.TextColor3 = Color3.fromRGB(240, 222, 192)
	label.TextWrapped = true
	label.TextSize = 17
	label.Font = Enum.Font.GothamBold
	label.Text = message
	label.Parent = board
end

local function prompt(anchor: BasePart, action: string, object: string): ProximityPrompt
	local interaction = Instance.new("ProximityPrompt")
	interaction.ActionText = action
	interaction.ObjectText = object
	interaction.MaxActivationDistance = 10
	interaction.RequiresLineOfSight = false
	interaction.HoldDuration = 0.3
	interaction.Parent = anchor
	return interaction
end

local function near(player: Player, anchor: BasePart): BasePart?
	local character = player.Character
	if not character then
		return nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then
		return nil
	end
	if not Physics.inRange((root.Position - anchor.Position).Magnitude, 12) then
		return nil
	end
	return root
end

local function canIlluminate(player: Player, anchor: BasePart): boolean
	local root = near(player, anchor)
	if not root then
		return false
	end
	local delta = anchor.Position - root.Position
	local facing = root.CFrame.LookVector
	local range = if state.carrier == player.UserId then Aim.CARRY_RANGE else Aim.RANGE
	if not Aim.canIlluminate(delta.X, delta.Y, delta.Z, facing.X, facing.Z, range) then
		tell(player, "Face the beacon and move closer to focus your lantern.")
		return false
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { root.Parent :: Model }
	local hit = workspace:Raycast(root.Position, delta, params)
	if hit and hit.Instance ~= anchor then
		tell(player, "Something blocks the lantern. Find a clear line of sight.")
		return false
	end
	return true
end

local home = workspace:WaitForChild("Baseplate") :: BasePart
home.Color = moss
home.Material = Enum.Material.Grass
home.CustomPhysicalProperties = PhysicalProperties.new(1, 0.8, 0, 1, 1)
Art.environment(world)
Finish.create(world)

local island = part("LostIsland", Vector3.new(32, 2, 44), Vector3.new(64, -1, 0), teal)
island.Material = Enum.Material.Slate
local Lookout = require(script.Parent.Lookout)
Lookout.create(world, prompt, near, tell)
part("SafePathWest", Vector3.new(8, 2, 16), Vector3.new(19, -1, 27), wood)
part("SafePathEast", Vector3.new(8, 2, 16), Vector3.new(55, -1, 27), wood)
local safePath = part("SafePath", Vector3.new(44, 2, 8), Vector3.new(37, -1, 33), wood)
sign(safePath, "THE LONG WAY\nFree, always safe")

local bridge = part("ForgottenBridge", Vector3.new(20, 1, 10), Vector3.new(38, -0.5, 0), amber)
bridge.Material = Enum.Material.WoodPlanks
local bridgeArt = Art.bridge(world, bridge.Position)
local bridgePost = part("BridgePost", Vector3.new(2, 4, 2), Vector3.new(24, 2, -7), wood)
sign(bridgePost, "FORGOTTEN BRIDGE\n40 light")
local bridgePrompt = prompt(bridgePost, "Focus lantern", "Bridge beacon")
bridgePrompt.HoldDuration = 0.65

local memoryPost = part("Memory", Vector3.new(2, 3, 2), Vector3.new(70, 1.5, -12), teal)
sign(memoryPost, "LOST MEMORY\n30 light")
local memoryPrompt = prompt(memoryPost, "Focus lantern", "Memory beacon")
memoryPrompt.HoldDuration = 0.65
local relic = part("LostClock", Vector3.new(3, 3, 3), Vector3.new(64, 1.5, 8), amber)
relic.Shape = Enum.PartType.Ball
relic.CanCollide = false
relic.CanQuery = false
relic.CanTouch = false
local relicArt = Art.clock(world, relic.Position)
sign(relic, "THE LOST CLOCK")
local relicSign = relic:FindFirstChildOfClass("BillboardGui")
local relicPrompt = prompt(relic, "Recover", "Lost clock")

local bell = part("TownBell", Vector3.new(4, 5, 4), Vector3.new(-18, 2.5, -10), wood)
sign(bell, "TOWN BELL\nReturn the lost clock here")
local extractPrompt = prompt(bell, "Restore town", "Town bell")
local tower = part("ClockTower", Vector3.new(6, 12, 6), Vector3.new(-20, 6, 12), wood)
tower.CanCollide = false
local clock = part("ClockFace", Vector3.new(4, 4, 0.5), Vector3.new(-20, 10, 15.3), amber)
clock.CanCollide = false
clock.CanQuery = false
clock.CanTouch = false
local towerArt = Art.tower(world, Vector3.new(-20, 0, 12))

local west = part("WestResonator", Vector3.new(2, 4, 2), Vector3.new(52, 2, -7), teal)
local east = part("EastResonator", Vector3.new(2, 4, 2), Vector3.new(76, 2, 9), teal)
sign(west, "RESONANCE I\nFocus lantern")
sign(east, "RESONANCE II\nFocus lantern")
local westPrompt = prompt(west, "Focus lantern", "West resonator")
local eastPrompt = prompt(east, "Focus lantern", "East resonator")
local arch = part("MemoryArch", Vector3.new(7, 0.3, 6), Vector3.new(64, 0.2, -18), amber)
arch.Material = Enum.Material.Neon
arch.CanCollide = false
arch.CanTouch = false
arch.CanQuery = false
sign(arch, "THE RESONANT ARCHIVE")
local archSign = arch:FindFirstChildOfClass("BillboardGui")
local archArt = Instance.new("Model")
archArt.Name = "ResonantArchiveArt"
archArt.Parent = world
local function archPiece(
	name: string,
	size: Vector3,
	frame: CFrame,
	color: Color3,
	material: Enum.Material
)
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
	p.Parent = archArt
end

local center = Vector3.new(64, 0, -18)
for _, side in { -1, 1 } do
	local offset = center + Vector3.new(side * 3, 0, 0)
	archPiece("StoneFoot", Vector3.new(2, 0.6, 2), CFrame.new(offset), teal, Enum.Material.Slate)
	archPiece(
		"EngravedColumn",
		Vector3.new(0.9, 5.8, 0.9),
		CFrame.new(offset + Vector3.new(0, 3, 0)),
		teal,
		Enum.Material.Slate
	)
	archPiece(
		"GoldenBand",
		Vector3.new(1.1, 0.25, 1.1),
		CFrame.new(offset + Vector3.new(0, 4.6, 0)),
		amber,
		Enum.Material.Metal
	)
end
for i = 0, 8 do
	local angle = i * math.pi / 8
	local offset = Vector3.new(math.cos(angle) * 3, 5.8 + math.sin(angle) * 2.3, 0)
	local frame = CFrame.new(center + offset) * CFrame.Angles(0, 0, angle - math.pi / 2)
	archPiece("ArchStone", Vector3.new(1.2, 0.9, 1), frame, teal, Enum.Material.Slate)
end
archPiece(
	"Keystone",
	Vector3.new(0.7, 0.7, 0.7),
	CFrame.new(center + Vector3.new(0, 7.8, 0)) * CFrame.Angles(0, 0, math.rad(45)),
	amber,
	Enum.Material.Neon
)

local function syncPuzzle()
	west.Color = if puzzle.solved or puzzle.first == "west" then amber else teal
	east.Color = if puzzle.solved or puzzle.first == "east" then amber else teal
	westPrompt.Enabled = not puzzle.solved and not state.complete
	eastPrompt.Enabled = not puzzle.solved and not state.complete
	arch.Transparency = if puzzle.solved then 0.15 else 1
	Art.visible(archArt, puzzle.solved)
	if archSign then
		archSign.Enabled = puzzle.solved
	end
	snapshot:SetAttribute("Resonance", puzzle.solved)
	snapshot:SetAttribute("ResonanceFirst", puzzle.first or "")
	snapshot:SetAttribute("ResonanceDeadline", puzzle.deadline)
end

local function resonate(player: Player, name: string, anchor: BasePart)
	if state.complete or not canIlluminate(player, anchor) then
		return
	end
	if Puzzle.expire(puzzle, workspace:GetServerTimeNow()) then
		table.clear(contributors)
	end
	local result = Puzzle.activate(puzzle, name, workspace:GetServerTimeNow())
	if result == "armed" then
		contributors[player.UserId] = true
		tell(player, "First resonator lit! Focus the other within 18 seconds.")
	elseif result == "solved" then
		Metrics.log(player, "ArchiveSolved")
		contributors[player.UserId] = true
		tell(player, "Archive revealed! Bring the clock home to record it.")
	end
	syncPuzzle()
end

westPrompt.Triggered:Connect(function(player)
	resonate(player, "west", west)
end)
eastPrompt.Triggered:Connect(function(player)
	resonate(player, "east", east)
end)
task.spawn(function()
	while world.Parent do
		task.wait(0.25)
		if Puzzle.expire(puzzle, workspace:GetServerTimeNow()) then
			table.clear(contributors)
			syncPuzzle()
		end
	end
end)

local carried: Model? = nil
local carryPose: { Instance } = {}
local carrierHumanoid: Humanoid? = nil
local originalSpeed = 16
local carrierLamp: PointLight? = nil
local carrierBeam: SpotLight? = nil
local originalBeamRange = 16
local originalRange = 15
local function clearCarry()
	Pose.clear(carryPose)
	if carrierBeam then
		carrierBeam.Range = originalBeamRange
		carrierBeam = nil
	end
	if carrierHumanoid then
		carrierHumanoid.WalkSpeed = originalSpeed
		carrierHumanoid = nil
	end
	if carrierLamp then
		carrierLamp.Range = originalRange
		carrierLamp = nil
	end
	if carried then
		carried:Destroy()
		carried = nil
	end
end

local function sync(message: string)
	syncPuzzle()
	bridge.Transparency = if state.bridge then 1 else 0.85
	Art.visible(bridgeArt, state.bridge)
	bridge.CanCollide = state.bridge
	bridge.CanQuery = state.bridge
	bridgePrompt.Enabled = not state.bridge and not state.complete
	memoryPost.Color = if state.memory then amber else teal
	memoryPrompt.Enabled = not state.memory and not state.complete
	relic.Transparency = 1
	Art.visible(relicArt, state.carrier == nil and not state.complete)
	relicPrompt.Enabled = state.carrier == nil and not state.complete
	if relicSign then
		relicSign.Enabled = relicPrompt.Enabled
	end
	extractPrompt.Enabled = state.carrier ~= nil and not state.complete
	tower.Transparency = 1
	tower.CanCollide = restored > 0
	tower.CanQuery = restored > 0
	clock.Transparency = 1
	Art.visible(towerArt, restored > 0)
	snapshot:SetAttribute("Light", state.light)
	snapshot:SetAttribute("Carrier", state.carrier or 0)
	snapshot:SetAttribute("Bridge", state.bridge)
	snapshot:SetAttribute("Memory", state.memory)
	snapshot:SetAttribute("Complete", state.complete)
	snapshot:SetAttribute("Restored", restored)
	snapshot:SetAttribute("Memories", memories)
	snapshot:SetAttribute("Message", message)
end

bridgePrompt.Triggered:Connect(function(player)
	if not bridgePrompt.Enabled or not canIlluminate(player, bridgePost) then
		return
	end
	if Rules.illuminate(state, "bridge") then
		Metrics.log(player, "BridgeRestored")
		sync("Bridge restored! Cross or follow the wooden path.")
	else
		tell(player, "Not enough shared light to restore the bridge.")
	end
end)

memoryPrompt.Triggered:Connect(function(player)
	if not memoryPrompt.Enabled or not canIlluminate(player, memoryPost) then
		return
	end
	if Rules.illuminate(state, "memory") then
		Metrics.log(player, "MemoryRevealed")
		sync("A lost memory is revealed. Bring the clock home to keep it.")
	else
		tell(player, "Not enough shared light to reveal the memory.")
	end
end)

relicPrompt.Triggered:Connect(function(player)
	local root = near(player, relic)
	if not root or not Rules.claim(state, player.UserId) then
		return
	end
	clearCarry()
	local assembly = Instance.new("Folder")
	local visual = Art.clock(assembly, Vector3.zero)
	visual.Name = "CarriedClock"
	visual:PivotTo(root.CFrame * CFrame.new(0, -0.2, -1.6))
	for _, object in visual:GetDescendants() do
		if object:IsA("BasePart") then
			object.Massless = true
			object.Anchored = false
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = root
			weld.Part1 = object
			weld.Parent = object
		end
	end
	visual.Parent = root
	assembly:Destroy()
	carried = visual
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		carrierHumanoid = humanoid
		originalSpeed = humanoid.WalkSpeed
		humanoid.WalkSpeed = originalSpeed * 0.8
		carryPose = Pose.attach(root, humanoid, visual)
	end
	local lamp = root:FindFirstChild("CourierLantern")
	if lamp and lamp:IsA("PointLight") then
		carrierLamp = lamp
		originalRange = lamp.Range
		lamp.Range = originalRange * 0.65
	end
	local beam = root:FindFirstChild("LanternBeam")
	if beam and beam:IsA("SpotLight") then
		carrierBeam = beam
		originalBeamRange = beam.Range
		beam.Range = originalBeamRange * 0.65
	end
	Metrics.log(player, "ClockRecovered")
	sync(player.DisplayName .. " carries the clock. Return to the town bell!")
end)

extractPrompt.Triggered:Connect(function(player)
	if not near(player, bell) or not Rules.extract(state, player.UserId) then
		return
	end
	clearCarry()
	restored += 1
	Metrics.log(player, "ExpeditionCompleted")
	JournalService.award(player, true, state.memory, puzzle.solved)
	if puzzle.solved then
		for id in contributors do
			local member = Players:GetPlayerByUserId(id)
			if member and member ~= player then
				JournalService.award(member, false, false, true)
			end
		end
	end
	if state.memory then
		memories += 1
	end
	sync("Clock tower restored! Next expedition starts in 12 seconds.")
	task.delay(12, function()
		for _, member in Players:GetPlayers() do
			local character = member.Character
			if character then
				character:PivotTo(CFrame.new(-12, 5, 0))
				local root = character:FindFirstChild("HumanoidRootPart")
				if root and root:IsA("BasePart") then
					root.AssemblyLinearVelocity = Vector3.zero
					root.AssemblyAngularVelocity = Vector3.zero
				end
			end
		end
		state = Rules.new()
		puzzle = Puzzle.new()
		table.clear(contributors)
		sync("Face a beacon and focus your lantern, or follow the free wooden path.")
	end)
end)

local function drop(player: Player)
	if Rules.drop(state, player.UserId) then
		clearCarry()
		sync("The clock returned to the island. Recover it again.")
	end
end

Watcher.start(world, function()
	return state.carrier
end, function(player)
	tell(player, "The Watcher is close! Face it with your lantern or move away.")
end, function(player)
	if Rules.drop(state, player.UserId) then
		clearCarry()
		Metrics.log(player, "WatcherCatch")
		sync("The Watcher returned the clock to the island. Light drives it away.")
	end
end)

local function onCharacter(player: Player, character: Model)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not root or not root:IsA("BasePart") or not humanoid or not humanoid:IsA("Humanoid") then
		return
	end
	if player.Character ~= character then
		return
	end
	local lamp = Instance.new("PointLight")
	lamp.Name = "CourierLantern"
	lamp.Color = amber
	lamp.Range = 15
	lamp.Brightness = 2
	lamp.Parent = root
	Lantern.attach(root)
	local beam = Instance.new("SpotLight")
	beam.Name = "LanternBeam"
	beam.Face = Enum.NormalId.Front
	beam.Angle = 120
	beam.Range = 16
	beam.Color = amber
	beam.Brightness = 2
	beam.Shadows = false
	beam.Parent = root
	humanoid.Died:Connect(function()
		if player.Character == character then
			drop(player)
		end
	end)
end

local function onPlayer(player: Player)
	player.CharacterAdded:Connect(function(character)
		onCharacter(player, character)
	end)
	player.CharacterRemoving:Connect(function()
		drop(player)
	end)
	if player.Character then
		task.spawn(onCharacter, player, player.Character)
	end
end

Players.PlayerAdded:Connect(onPlayer)
Players.PlayerRemoving:Connect(function(player)
	lastFeedback[player] = nil
	drop(player)
end)
for _, player in Players:GetPlayers() do
	onPlayer(player)
end

sync("Face a beacon and focus your lantern, or follow the free wooden path.")
