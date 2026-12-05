--!strict
-- Read-only startup checks in Studio. Not run by Lune or in published experiences.
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local world = workspace:WaitForChild("Expedition", 15)
local state = ReplicatedStorage:WaitForChild("ExpeditionState", 15)
assert(world and state, "Alpha smoke: bootstrap did not initialize")

local deadline = os.clock() + 15
while state:GetAttribute("Light") == nil and os.clock() < deadline do
	task.wait(0.1)
end
local bridge = world:FindFirstChild("ForgottenBridge")
local relic = world:FindFirstChild("LostClock")
local tower = world:FindFirstChild("ClockTower")
assert(bridge and bridge:IsA("BasePart"), "Alpha smoke: missing bridge")
assert(relic and relic:IsA("BasePart"), "Alpha smoke: missing relic")
assert(tower and tower:IsA("BasePart"), "Alpha smoke: missing tower")
assert(state:GetAttribute("Light") ~= nil, "Alpha smoke: missing snapshot")
assert(bridge.CanCollide == (state:GetAttribute("Bridge") == true), "Alpha smoke: bridge collision")
assert(bridge.CanQuery == bridge.CanCollide, "Alpha smoke: bridge query")
assert(not relic.CanCollide and not relic.CanQuery, "Alpha smoke: relic collision")
assert(tower.CanCollide == tower.CanQuery, "Alpha smoke: tower query")
assert(world:FindFirstChild("FogWatcher"), "Alpha smoke: missing Watcher")
assert(world:FindFirstChild("CartographersLookout"), "Alpha smoke: missing lookout")
assert(world:FindFirstChild("IslandSilhouettes"), "Alpha smoke: missing cliff art")
print("PASS: private alpha Studio startup smoke checks")
