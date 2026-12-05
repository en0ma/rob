--!strict
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "CourierIntroduction"
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.new(1, -32, 0, 278)
panel.BackgroundColor3 = Color3.fromRGB(23, 38, 51)
panel.Parent = gui
local size = Instance.new("UISizeConstraint")
size.MaxSize = Vector2.new(470, 278)
size.Parent = panel
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = panel

local function label(y: number, height: number, text: string, fontSize: number): TextLabel
	local item = Instance.new("TextLabel")
	item.Position = UDim2.fromOffset(18, y)
	item.Size = UDim2.new(1, -36, 0, height)
	item.BackgroundTransparency = 1
	item.TextColor3 = Color3.fromRGB(240, 222, 192)
	item.TextWrapped = true
	item.Font = Enum.Font.GothamMedium
	item.TextSize = fontSize
	item.Text = text
	item.Parent = panel
	return item
end

local title = label(14, 40, "THE WANDERING TOWN", 22)
title.TextColor3 = Color3.fromRGB(255, 195, 106)
local story = "When the roads forgot their names, the town learned to walk."
label(58, 56, story, 18)
local instruction =
	"Face a beacon to focus your lantern. Recover the lost clock and return it to the bell."
label(118, 72, instruction, 16)

local start = Instance.new("TextButton")
start.Position = UDim2.new(0, 18, 1, -70)
start.Size = UDim2.new(1, -36, 0, 50)
start.BackgroundColor3 = Color3.fromRGB(56, 108, 112)
start.TextColor3 = Color3.fromRGB(240, 222, 192)
start.Font = Enum.Font.GothamBold
start.TextSize = 18
start.Text = "Begin expedition"
start.Parent = panel
local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(0, 8)
buttonCorner.Parent = start
local scale = Instance.new("UIScale")
scale.Scale = 0.96
scale.Parent = panel
TweenService:Create(scale, TweenInfo.new(0.25), { Scale = 1 }):Play()
start.Activated:Connect(function()
	gui:Destroy()
end)
