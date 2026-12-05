--!strict
local AnalyticsService = game:GetService("AnalyticsService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.CommercialConfig)

local Metrics = {}
local allowed = {
	SessionStarted = true,
	BridgeRestored = true,
	MemoryRevealed = true,
	ArchiveSolved = true,
	ClockRecovered = true,
	ExpeditionCompleted = true,
	WatcherCatch = true,
	CosmeticEquipped = true,
}

function Metrics.log(player: Player, event: string)
	if not allowed[event] or not Config.AnalyticsEnabled then
		return
	end
	if RunService:IsStudio() then
		return
	end
	task.spawn(function()
		if not player.Parent then
			return
		end
		local ok = pcall(function()
			AnalyticsService:LogCustomEvent(player, event, 1)
		end)
		if not ok then
			warn("Alpha analytics event unavailable")
		end
	end)
end

return Metrics
