--!strict
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Journal = require(ReplicatedStorage.Shared.Journal)
local Service = {}
local live = not RunService:IsStudio()
local store = DataStoreService:GetDataStore("DiscoveryJournal_v1")

type Record = Journal.Record
type Profile = {
	record: Record,
	dirty: boolean,
	saving: boolean,
	loaded: boolean,
	player: Player,
}

local profiles: { [number]: Profile } = {}

local function publish(profile: Profile)
	local player = profile.player
	player:SetAttribute("JournalClock", profile.record.clock)
	player:SetAttribute("JournalMemory", profile.record.memory)
	player:SetAttribute("JournalResonance", profile.record.resonance)
	player:SetAttribute("JournalCount", Journal.count(profile.record))
	player:SetAttribute("JournalLoaded", profile.loaded)
	player:SetAttribute("JournalPending", profile.dirty)
	player:SetAttribute("JournalLive", live)
end

local function save(profile: Profile)
	if not live then
		profile.dirty = false
		publish(profile)
		return
	end
	if profile.saving or not profile.dirty then
		return
	end
	profile.saving = true
	local sent = profile.record
	local ok, value = pcall(function()
		return store:UpdateAsync("u_" .. profile.player.UserId, function(old)
			return Journal.merge(Journal.normalize(old), sent)
		end)
	end)
	if ok then
		local saved = Journal.normalize(value)
		profile.record = Journal.merge(profile.record, saved)
		profile.dirty = Journal.count(profile.record) > Journal.count(saved)
		profile.loaded = true
	else
		warn("Journal save failed; discovery remains pending")
	end
	profile.saving = false
	publish(profile)
end

local function load(player: Player)
	local existing = profiles[player.UserId]
	if existing then
		existing.player = player
		publish(existing)
		return
	end
	local profile: Profile = {
		record = Journal.new(),
		dirty = false,
		saving = false,
		loaded = not live,
		player = player,
	}
	profiles[player.UserId] = profile
	publish(profile)
	if not live then
		return
	end
	task.spawn(function()
		for attempt = 1, 3 do
			local ok, value = pcall(function()
				return store:GetAsync("u_" .. player.UserId)
			end)
			if ok then
				profile.record = Journal.merge(profile.record, Journal.normalize(value))
				profile.loaded = true
				publish(profile)
				return
			end
			if profile.loaded or profiles[player.UserId] ~= profile then
				return
			end
			task.wait(attempt * 2)
		end
		warn("Journal load unavailable; new discoveries can still be merged safely")
	end)
end

function Service.award(player: Player, clock: boolean, memory: boolean, resonance: boolean)
	local profile = profiles[player.UserId]
	if not profile then
		return
	end
	local merged = Journal.merge(profile.record, {
		clock = clock,
		memory = memory,
		resonance = resonance,
	})
	if Journal.count(merged) == Journal.count(profile.record) then
		return
	end
	profile.record = merged
	profile.dirty = true
	publish(profile)
	task.spawn(save, profile)
end

local function drain(profile: Profile, seconds: number)
	local deadline = os.clock() + seconds
	while (profile.dirty or profile.saving) and os.clock() < deadline do
		if not profile.saving then
			save(profile)
		end
		if profile.dirty or profile.saving then
			task.wait(1)
		end
	end
end

Players.PlayerAdded:Connect(load)
Players.PlayerRemoving:Connect(function(player)
	local profile = profiles[player.UserId]
	if profile then
		drain(profile, 8)
		if profile.player == player and not profile.dirty and not profile.saving then
			profiles[player.UserId] = nil
		end
	end
end)

for _, player in Players:GetPlayers() do
	load(player)
end

task.spawn(function()
	while true do
		task.wait(30)
		for id, profile in profiles do
			if profile.dirty then
				task.spawn(save, profile)
			elseif not profile.saving and not profile.player.Parent then
				profiles[id] = nil
			end
		end
	end
end)

game:BindToClose(function()
	for _, profile in profiles do
		task.spawn(drain, profile, 20)
	end
	local deadline = os.clock() + 22
	while os.clock() < deadline do
		local pending = false
		for _, profile in profiles do
			if profile.dirty or profile.saving then
				pending = true
				break
			end
		end
		if not pending then
			break
		end
		task.wait(0.2)
	end
end)

return Service
