--!strict
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Catalog = require(ReplicatedStorage.Shared.CosmeticCatalog)
local Config = require(ReplicatedStorage.Shared.CommercialConfig)
local Metrics = require(script.Parent.AlphaMetrics)

local remote = Instance.new("RemoteEvent")
remote.Name = "CosmeticRequest"
remote.Parent = ReplicatedStorage

local last: { [Player]: number } = {}
local owned: { [Player]: boolean } = {}
local checking: { [Player]: boolean } = {}
local enabled = Config.PurchasesEnabled and Config.LanternPassId > 0 and not RunService:IsStudio()

local function apply(player: Player)
	local id = player:GetAttribute("EquippedLantern")
	local skin = Catalog.find(if type(id) == "string" then id else "brass")
	if not skin then
		return
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local prop = root and root:FindFirstChild("LanternProp")
	if not prop then
		return
	end
	local color = Color3.fromRGB(skin.rgb[1], skin.rgb[2], skin.rgb[3])
	for _, p in prop:GetChildren() do
		if p:IsA("BasePart") and (p.Name == "Base" or p.Name == "Cap" or p.Name == "Handle") then
			p.Color = color
		end
	end
end

local function refresh(player: Player)
	if not enabled or checking[player] then
		return
	end
	checking[player] = true
	local ok, result = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, Config.LanternPassId)
	end)
	if player.Parent == Players then
		owned[player] = ok and result == true
		player:SetAttribute("LanternPassOwned", owned[player])
	end
	checking[player] = nil
end

local function setup(player: Player)
	player:SetAttribute("EquippedLantern", "brass")
	player:SetAttribute("LanternPassOwned", false)
	player:SetAttribute("LanternShopEnabled", enabled)
	Metrics.log(player, "SessionStarted")
	player.CharacterAdded:Connect(function(character)
		local root = character:WaitForChild("HumanoidRootPart", 10)
		if root then
			root:WaitForChild("LanternProp", 10)
			if player.Character == character then
				apply(player)
			end
		end
	end)
	task.spawn(refresh, player)
end

remote.OnServerEvent:Connect(function(player, action, id)
	local now = os.clock()
	if now - (last[player] or -10) < 0.75 then
		return
	end
	last[player] = now
	if action == "equip" and type(id) == "string" and #id <= 24 then
		local memory = player:GetAttribute("JournalMemory") == true
		local resonance = player:GetAttribute("JournalResonance") == true
		if Catalog.allowed(id, memory, resonance, owned[player] == true) then
			player:SetAttribute("EquippedLantern", id)
			apply(player)
			Metrics.log(player, "CosmeticEquipped")
		end
	elseif action == "buy" and id == "rose" and enabled and not owned[player] then
		local ok = pcall(function()
			MarketplaceService:PromptGamePassPurchase(player, Config.LanternPassId)
		end)
		if not ok then
			warn("Lantern pass prompt unavailable")
		end
	end
end)

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
	if enabled and passId == Config.LanternPassId and purchased then
		task.spawn(refresh, player)
	end
end)

Players.PlayerAdded:Connect(setup)
Players.PlayerRemoving:Connect(function(player)
	last[player] = nil
	owned[player] = nil
	checking[player] = nil
end)
for _, player in Players:GetPlayers() do
	setup(player)
end
