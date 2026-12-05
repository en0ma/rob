--!strict
local RunService = game:GetService("RunService")
local world = workspace:WaitForChild("Expedition")
local creature = world:WaitForChild("FogWatcher") :: Model
local calm = Color3.fromRGB(255, 193, 99)
local warning = Color3.fromRGB(242, 113, 88)
local retreat = Color3.fromRGB(129, 218, 211)

local visual = creature:Clone()
visual.Name = "LocalWatcherVisual"
local eyes: { BasePart } = {}
local folds: { [BasePart]: CFrame } = {}
local initial = visual:GetPivot()
for _, object in visual:GetDescendants() do
	if object:IsA("BasePart") then
		object.LocalTransparencyModifier = 0
		if object.Name == "Eye" then
			table.insert(eyes, object)
		elseif object.Name == "Fold" then
			folds[object] = initial:ToObjectSpace(object.CFrame)
		end
	elseif object:IsA("Sound") then
		object:Destroy()
	end
end
for _, object in creature:GetDescendants() do
	if object:IsA("BasePart") then
		object.LocalTransparencyModifier = 1
	end
end
visual.Parent = workspace
local smoothed = creature:GetPivot()
local eyeColor = calm
local elapsed = 0

local connection: RBXScriptConnection
connection = RunService.RenderStepped:Connect(function(dt)
	if not creature.Parent then
		connection:Disconnect()
		visual:Destroy()
		return
	end
	elapsed += dt
	local target = creature:GetPivot()
	local alpha = 1 - math.exp(-12 * dt)
	if (target.Position - smoothed.Position).Magnitude > 8 then
		smoothed = target
	else
		smoothed = smoothed:Lerp(target, alpha)
	end
	local mode = creature:GetAttribute("Mode")
	local color = if mode == "Warning" then warning elseif mode == "Retreat" then retreat else calm
	eyeColor = eyeColor:Lerp(color, alpha)
	local amplitude = if mode == "Warning" then 0.06 else 0.22
	local bob = math.sin(elapsed * 2.5) * amplitude
	local pose = smoothed * CFrame.new(0, bob, 0)
	visual:PivotTo(pose)
	for _, eye in eyes do
		eye.Color = eyeColor
	end
	for fold, rest in folds do
		local side = if rest.Position.X < 0 then -1 else 1
		local sway = math.sin(elapsed * 3) * side * 0.08
		fold.CFrame = pose * rest * CFrame.Angles(0, 0, sway)
	end
end)
