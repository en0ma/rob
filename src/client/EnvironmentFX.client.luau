--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local state = ReplicatedStorage:WaitForChild("ExpeditionState")
local world = workspace:WaitForChild("Expedition")
local gold = Color3.fromRGB(255, 193, 99)

local function emitter(anchor: BasePart, rate: number): ParticleEmitter
	local p = Instance.new("ParticleEmitter")
	p.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	p.Color = ColorSequence.new(gold)
	p.LightEmission = 0.65
	p.Rate = rate
	p.Lifetime = NumberRange.new(1, 2)
	p.Speed = NumberRange.new(0.4, 1.4)
	p.SpreadAngle = Vector2.new(70, 70)
	p.Acceleration = Vector3.new(0, 0.3, 0)
	p.Size = NumberSequence.new(0.12, 0.04)
	p.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(0.3, 0.15),
		NumberSequenceKeypoint.new(1, 1),
	})
	p.Parent = anchor
	return p
end

local function watch(attribute: string, target: string)
	local previous = state:GetAttribute(attribute) == true
	state:GetAttributeChangedSignal(attribute):Connect(function()
		local active = state:GetAttribute(attribute) == true
		if active and not previous then
			local anchor = world:FindFirstChild(target)
			if anchor and anchor:IsA("BasePart") then
				local p = emitter(anchor, 0)
				p:Emit(18)
				Debris:AddItem(p, 3)
			end
		end
		previous = active
	end)
end

watch("Bridge", "BridgePost")
watch("Memory", "Memory")
watch("Resonance", "MemoryArch")
watch("Complete", "TownBell")

for _, name in { "BridgePost", "Memory", "TownBell" } do
	local anchor = world:WaitForChild(name)
	if anchor:IsA("BasePart") then
		emitter(anchor, 2)
	end
end
