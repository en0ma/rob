--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local state = ReplicatedStorage:WaitForChild("ExpeditionState")
local world = workspace:WaitForChild("Expedition")
local amber = Color3.fromRGB(255, 195, 106)

local function glow(target: Instance)
	local highlight = Instance.new("Highlight")
	highlight.Name = "RestorationGlow"
	highlight.Adornee = target
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.FillColor = amber
	highlight.OutlineColor = amber
	highlight.FillTransparency = 0.75
	highlight.OutlineTransparency = 0.25
	highlight.Parent = target
	local tween = TweenService:Create(
		highlight,
		TweenInfo.new(1.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ FillTransparency = 1, OutlineTransparency = 1 }
	)
	tween.Completed:Once(function()
		highlight:Destroy()
	end)
	tween:Play()
end

local function watch(attribute: string, name: string)
	local previous = state:GetAttribute(attribute) == true
	state:GetAttributeChangedSignal(attribute):Connect(function()
		local active = state:GetAttribute(attribute) == true
		if active and not previous then
			local target = world:FindFirstChild(name)
			if target then
				glow(target)
			end
		end
		previous = active
	end)
end

watch("Bridge", "RestoredBridgeArt")
watch("Memory", "Memory")
watch("Complete", "RestoredTowerArt")
