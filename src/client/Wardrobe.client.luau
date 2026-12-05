--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local Catalog = require(ReplicatedStorage.Shared.CosmeticCatalog)
local remote = ReplicatedStorage:WaitForChild("CosmeticRequest") :: RemoteEvent
local ink = Color3.fromRGB(23, 38, 51)
local paper = Color3.fromRGB(240, 222, 192)
local amber = Color3.fromRGB(255, 195, 106)

local gui = Instance.new("ScreenGui")
gui.Name = "LanternWardrobe"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function button(parent: Instance, name: string): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.BackgroundColor3 = Color3.fromRGB(45, 72, 79)
	b.TextColor3 = paper
	b.Font = Enum.Font.GothamMedium
	b.TextSize = 15
	b.TextWrapped = true
	b.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = b
	return b
end

local toggle = button(gui, "Wardrobe")
toggle.AnchorPoint = Vector2.new(1, 0)
toggle.Position = UDim2.new(1, -12, 0, 224)
toggle.Size = UDim2.fromOffset(112, 44)
toggle.Text = "Lanterns"

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.new(1, -32, 0, 314)
panel.BackgroundColor3 = ink
panel.Visible = false
panel.Parent = gui
local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(390, 314)
limit.Parent = panel
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = panel

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Size = UDim2.new(1, -62, 0, 40)
title.Position = UDim2.fromOffset(12, 4)
title.Font = Enum.Font.GothamBold
title.TextColor3 = amber
title.TextSize = 18
title.Text = "COURIER WORKSHOP"
title.Parent = panel

local close = button(panel, "Close")
close.Position = UDim2.new(1, -48, 0, 4)
close.Size = UDim2.fromOffset(44, 40)
close.Text = "X"
close.Activated:Connect(function()
	panel.Visible = false
end)
toggle.Activated:Connect(function()
	panel.Visible = not panel.Visible
end)

local entries: { [string]: TextButton } = {}
for i, skin in Catalog.skins do
	local row = button(panel, skin.id)
	row.Position = UDim2.fromOffset(12, 50 + (i - 1) * 57)
	row.Size = UDim2.new(1, -24, 0, 51)
	entries[skin.id] = row
	local swatch = Instance.new("Frame")
	swatch.Position = UDim2.fromOffset(8, 10)
	swatch.Size = UDim2.fromOffset(30, 30)
	swatch.BackgroundColor3 = Color3.fromRGB(skin.rgb[1], skin.rgb[2], skin.rgb[3])
	swatch.BorderSizePixel = 0
	swatch.Parent = row
	row.Activated:Connect(function()
		local memory = player:GetAttribute("JournalMemory") == true
		local resonance = player:GetAttribute("JournalResonance") == true
		local pass = player:GetAttribute("LanternPassOwned") == true
		if Catalog.allowed(skin.id, memory, resonance, pass) then
			remote:FireServer("equip", skin.id)
		elseif skin.requirement == "pass" and player:GetAttribute("LanternShopEnabled") then
			remote:FireServer("buy", skin.id)
		end
	end)
end

local function render()
	local memory = player:GetAttribute("JournalMemory") == true
	local resonance = player:GetAttribute("JournalResonance") == true
	local pass = player:GetAttribute("LanternPassOwned") == true
	for _, skin in Catalog.skins do
		local status = "Locked"
		if player:GetAttribute("EquippedLantern") == skin.id then
			status = "Equipped"
		elseif Catalog.allowed(skin.id, memory, resonance, pass) then
			status = "Equip"
		elseif skin.requirement == "memory" then
			status = "Discover a memory"
		elseif skin.requirement == "resonance" then
			status = "Discover the archive"
		elseif player:GetAttribute("LanternShopEnabled") then
			status = "View Roblox offer"
		else
			status = "Coming later"
		end
		entries[skin.id].Text = skin.name .. "\n" .. status
	end
end

player.AttributeChanged:Connect(render)
render()
