--!strict
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ids = require(ReplicatedStorage.Shared.AudioAssets)
local world = workspace:WaitForChild("Expedition")
local state = ReplicatedStorage:WaitForChild("ExpeditionState")

local function play(anchor: BasePart, id: string, looped: boolean, volume: number)
	if not string.match(id, "^rbxassetid://%d+$") then
		return
	end
	local audio = Instance.new("Sound")
	audio.SoundId = id
	audio.Volume = volume
	audio.Looped = looped
	audio.RollOffMode = Enum.RollOffMode.InverseTapered
	audio.RollOffMinDistance = 6
	audio.RollOffMaxDistance = 48
	audio.Parent = anchor
	audio:Play()
	if not looped then
		Debris:AddItem(audio, 12)
	end
end

local function watch(attribute: string, target: string, id: string)
	local wasActive = state:GetAttribute(attribute) == true
	state:GetAttributeChangedSignal(attribute):Connect(function()
		local active = state:GetAttribute(attribute) == true
		local anchor = world:FindFirstChild(target)
		if active and not wasActive and anchor and anchor:IsA("BasePart") then
			play(anchor, id, false, 0.4)
		end
		wasActive = active
	end)
end

watch("Bridge", "BridgePost", ids.Restoration)
watch("Memory", "Memory", ids.Restoration)
watch("Resonance", "MemoryArch", ids.Archive)
watch("Complete", "TownBell", ids.Restoration)

local island = world:WaitForChild("LostIsland")
if island:IsA("BasePart") then
	play(island, ids.Wind, true, 0.2)
end

local creature = world:WaitForChild("FogWatcher")
creature:GetAttributeChangedSignal("Mode"):Connect(function()
	if creature:GetAttribute("Mode") == "Warning" then
		local mask = creature:FindFirstChild("Mask")
		if mask and mask:IsA("BasePart") then
			play(mask, ids.WatcherWarning, false, 0.35)
		end
	end
end)
