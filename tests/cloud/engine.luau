--!strict
-- Explicit engine integration checks. Open Cloud does not start Scripts or physics.
local storage = game:GetService("ReplicatedStorage")
local server = game:GetService("ServerScriptService"):FindFirstChild("Server")
local shared = storage:FindFirstChild("Shared")
assert(server and shared, "Rojo containers missing")
local function module(container: Instance, name: string)
	local item = container:FindFirstChild(name)
	assert(item and item:IsA("ModuleScript"), "Missing module " .. name)
	return require(item)
end

local art = module(server, "EnvironmentArt")
local finish = module(server, "WorldFinish")
local lantern = module(server, "CourierLantern")
local pose = module(server, "CarryPose")
local rules = module(shared, "ExpeditionRules")
local puzzle = module(shared, "ResonancePuzzle")
local fog = module(shared, "FogRules")
local aim = module(shared, "LanternAim")
local journal = module(shared, "Journal")
local catalog = module(shared, "CosmeticCatalog")
local config = module(shared, "CommercialConfig")

local function check(value: any, description: string)
	assert(value, description)
	print("PASS: " .. description)
end

check(not config.PurchasesEnabled, "Purchases disabled on test build")
check(workspace:FindFirstChild("Baseplate"), "Baseplate packaged")
check(workspace:FindFirstChild("Spawn"), "Spawn packaged")
local client = game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
check(client and client:FindFirstChild("Client"), "Client scripts packaged")

local sandbox = Instance.new("Folder")
sandbox.Name = "CloudEngineFixture"
sandbox.Parent = workspace
art.environment(sandbox)
finish.create(sandbox)
check(sandbox:FindFirstChild("HandcraftedEnvironment"), "Environment generation")
check(sandbox:FindFirstChild("IslandSilhouettes"), "Cliff generation")
local bridge = art.bridge(sandbox, Vector3.new(200, 30, 0))
local clock = art.clock(sandbox, Vector3.new(200, 35, 0))
local tower = art.tower(sandbox, Vector3.new(200, 40, 0))
check(bridge:IsA("Model") and clock:IsA("Model") and tower:IsA("Model"), "Hero models")
check(clock:FindFirstChild("BrassCase"), "Clock case exists")
art.visible(bridge, false)
for _, item in bridge:GetDescendants() do
	if item:IsA("BasePart") then
		assert(item.Transparency == 1, "Hidden bridge visual remained visible")
		assert(not item.CanCollide, "Decorative bridge collider")
	end
end
art.visible(bridge, true)
check(true, "Bridge visibility and decorative collision flags")

local root = Instance.new("Part")
root.Anchored = true
root.Position = Vector3.new(250, 30, 0)
root.Parent = sandbox
lantern.attach(root)
local prop = root:FindFirstChild("LanternProp")
check(prop, "Wearable lantern generated")
local count = 0
for _, item in prop:GetDescendants() do
	if item:IsA("BasePart") then
		assert(item.Massless and not item.CanCollide and not item.CanQuery, "Unsafe lantern part")
		count += 1
	end
end
check(count == 8, "Eight safe wearable lantern parts")
lantern.attach(root)
check(root:FindFirstChild("LanternProp") == prop, "Lantern attach idempotent")
local empty = {}
pose.clear(empty)
check(#empty == 0, "Carry pose cleanup")

local state = rules.new()
check(rules.illuminate(state, "bridge") and state.light == 20, "Bridge cost")
check(not rules.illuminate(state, "memory"), "Cannot overspend")
check(rules.claim(state, 1) and not rules.claim(state, 2), "Exclusive relic")
check(rules.extract(state, 1) and state.complete, "Extraction")
local p = puzzle.new()
check(puzzle.activate(p, "west", 1) == "armed", "Resonance first beacon")
check(puzzle.activate(p, "east", 2) == "solved", "Resonance completed")
local encounter = fog.new()
check(not fog.step(encounter, 0.1, true, true, 2), "Lantern prevents catch")
check(encounter.mode == "Retreat", "Watcher retreat")
check(aim.canIlluminate(0, 0, -5, 0, -1, 12), "Forward lantern focus")
check(not aim.canIlluminate(0, 0, 5, 0, -1, 12), "Backward lantern denied")
check(journal.count(journal.merge(journal.new(), { clock = true, memory = true, resonance = false })) == 2, "Journal merge")
check(not catalog.allowed("rose", false, false, false), "Paid cosmetic denied")
sandbox:Destroy()
print("ROB_ENGINE_PASS")
return "ROB_ENGINE_PASS"
