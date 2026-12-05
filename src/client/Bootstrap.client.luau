--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local state = ReplicatedStorage:WaitForChild("ExpeditionState")
local feedback = ReplicatedStorage:WaitForChild("LanternFeedback") :: RemoteEvent
local ink = Color3.fromRGB(23, 38, 51)
local amber = Color3.fromRGB(255, 195, 106)
local paper = Color3.fromRGB(240, 222, 192)

local gui = Instance.new("ScreenGui")
gui.Name = "ExpeditionHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Position = UDim2.fromOffset(12, 12)
panel.Size = UDim2.new(1, -24, 0, 204)
panel.BackgroundColor3 = ink
panel.BackgroundTransparency = 0.1
panel.Parent = gui
local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(440, 204)
limit.Parent = panel
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = panel
local border = Instance.new("UIStroke")
border.Color = Color3.fromRGB(120, 142, 139)
border.Transparency = 0.45
border.Thickness = 1
border.Parent = panel

local function label(y: number, height: number, size: number): TextLabel
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Position = UDim2.fromOffset(12, y)
	text.Size = UDim2.new(1, -24, 0, height)
	text.TextColor3 = paper
	text.Font = Enum.Font.GothamMedium
	text.TextSize = size
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextWrapped = true
	text.Parent = panel
	return text
end

local heading = label(8, 23, 19)
heading.Text = "THE WANDERING TOWN"
heading.TextColor3 = amber
local budget = label(34, 22, 16)
local track = Instance.new("Frame")
track.Position = UDim2.fromOffset(12, 60)
track.Size = UDim2.new(1, -24, 0, 8)
track.BackgroundColor3 = Color3.fromRGB(56, 108, 112)
track.BorderSizePixel = 0
track.Parent = panel
local fill = Instance.new("Frame")
fill.BackgroundColor3 = amber
fill.BorderSizePixel = 0
fill.Parent = track
local trackCorner = Instance.new("UICorner")
trackCorner.CornerRadius = UDim.new(0, 4)
trackCorner.Parent = track
local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(0, 4)
fillCorner.Parent = fill
local progress = label(73, 23, 14)
local message = label(98, 46, 15)
local journal = label(146, 24, 14)
local puzzleHint = label(171, 25, 14)

local function render()
	local count = tonumber(player:GetAttribute("JournalCount")) or 0
	local suffix = ""
	if player:GetAttribute("JournalLive") == false then
		suffix = " (Studio session)"
	elseif player:GetAttribute("JournalPending") then
		suffix = " (saving)"
	elseif not player:GetAttribute("JournalLoaded") then
		suffix = " (loading)"
	end
	journal.Text = string.format("Discovery journal: %d / 3%s", count, suffix)
	if state:GetAttribute("Resonance") then
		puzzleHint.Text = "Resonant archive discovered"
	elseif state:GetAttribute("ResonanceFirst") ~= "" then
		puzzleHint.Text = "Resonance active: focus the other beacon!"
	else
		puzzleHint.Text = "Optional: activate both island resonators"
	end
	local light = tonumber(state:GetAttribute("Light")) or 60
	local restored = tonumber(state:GetAttribute("Restored")) or 0
	local memories = tonumber(state:GetAttribute("Memories")) or 0
	local carrier = state:GetAttribute("Carrier")
	budget.Text = string.format("Shared light: %d / 60", light)
	local size = UDim2.fromScale(math.clamp(light / 60, 0, 1), 1)
	TweenService:Create(fill, TweenInfo.new(0.2, Enum.EasingStyle.Quad), { Size = size }):Play()
	progress.Text = string.format("Town restorations: %d   |   Memories: %d", restored, memories)
	if state:GetAttribute("Complete") then
		message.Text = "Town restored! Next expedition in 12 seconds."
	elseif carrier == player.UserId then
		message.Text = "Clock carried: slower movement, shorter light. Return to the bell."
	else
		message.Text = tostring(state:GetAttribute("Message") or "Find the lost clock.")
	end
end

state.AttributeChanged:Connect(render)
player.AttributeChanged:Connect(function(name)
	if string.sub(name, 1, 7) == "Journal" then
		render()
	end
end)
render()

local feedbackVersion = 0
feedback.OnClientEvent:Connect(function(hint: string)
	feedbackVersion += 1
	local version = feedbackVersion
	message.Text = hint
	task.delay(2.5, function()
		if feedbackVersion == version then
			render()
		end
	end)
end)
