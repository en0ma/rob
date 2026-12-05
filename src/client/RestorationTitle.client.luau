--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local state = ReplicatedStorage:WaitForChild("ExpeditionState")
local gui = Instance.new("ScreenGui")
gui.Name = "RestorationTitle"
gui.ResetOnSpawn = false
gui.DisplayOrder = 8
gui.Parent = player:WaitForChild("PlayerGui")

local title = Instance.new("TextLabel")
title.AnchorPoint = Vector2.new(0.5, 0.5)
title.Position = UDim2.fromScale(0.5, 0.34)
title.Size = UDim2.new(1, -40, 0, 62)
title.BackgroundTransparency = 1
title.TextTransparency = 1
title.TextColor3 = Color3.fromRGB(255, 222, 166)
title.TextStrokeTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 25
title.TextWrapped = true
title.Parent = gui

local revision = 0
local current: Tween? = nil

local function announce(message: string)
	revision += 1
	local token = revision
	if current then
		current:Cancel()
	end
	title.Text = message
	current = TweenService:Create(title, TweenInfo.new(0.3), { TextTransparency = 0 })
	current:Play()
	task.delay(2.8, function()
		if revision == token then
			current = TweenService:Create(title, TweenInfo.new(0.6), { TextTransparency = 1 })
			current:Play()
		end
	end)
end

local function watch(attribute: string, message: string)
	local previous = state:GetAttribute(attribute) == true
	state:GetAttributeChangedSignal(attribute):Connect(function()
		local active = state:GetAttribute(attribute) == true
		if active and not previous then
			announce(message)
		end
		previous = active
	end)
end

watch("Bridge", "THE FORGOTTEN BRIDGE RETURNS")
watch("Memory", "A LOST MEMORY RETURNS")
watch("Resonance", "THE ARCHIVE REMEMBERS")
watch("Complete", "THE TOWN REMEMBERS")
