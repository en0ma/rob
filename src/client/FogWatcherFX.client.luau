--!strict
local TweenService = game:GetService("TweenService")
local world = workspace:WaitForChild("Expedition")
local creature = world:WaitForChild("FogWatcher")
local calm = Color3.fromRGB(255, 193, 99)
local warning = Color3.fromRGB(242, 113, 88)
local retreat = Color3.fromRGB(129, 218, 211)

local function render()
	local mode = creature:GetAttribute("Mode")
	local color = if mode == "Warning" then warning elseif mode == "Retreat" then retreat else calm
	for _, object in creature:GetDescendants() do
		if object:IsA("BasePart") and object.Name == "Eye" then
			TweenService:Create(object, TweenInfo.new(0.2), { Color = color }):Play()
		end
	end
end

creature:GetAttributeChangedSignal("Mode"):Connect(render)
render()
