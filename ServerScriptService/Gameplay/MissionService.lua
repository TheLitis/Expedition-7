--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Logger = require(ReplicatedStorage.Modules.Utils.Logger)
local Remotes = require(ReplicatedStorage.Remotes)
local ReliableRemote = require(ReplicatedStorage.Modules.Net.ReliableRemote)

local MissionService = {}
local dependencies: any
local log = Logger.forTag("MissionService")

type MissionState = {
	id: number,
	status: "Waiting" | "Active" | "Complete" | "Failed",
	startedAt: number,
	goalsCompleted: { [number]: boolean },
	currentCheckpoint: number,
}

local state: MissionState = {
	id = -1,
	status = "Waiting",
	startedAt = os.clock(),
	goalsCompleted = {},
	currentCheckpoint = 0,
}

local missionRemote = ReliableRemote.fromRemote(Remotes.WaitForEvent("Mission"), { rateLimitPerSecond = 6, inboundPerSecond = 4, tag = "Mission" })

local function broadcast(payload: any)
	missionRemote:FireAllClients(payload)
end

local function spawnCheckpoint(position: Vector3, index: number)
	local name = ("Checkpoint_%d"):format(index)
	local existing = workspace:FindFirstChild(name)
	if existing then
		existing:Destroy()
	end
	local marker = Instance.new("Part")
	marker.Name = name
	marker.Anchored = true
	marker.CanCollide = false
	marker.Material = Enum.Material.Neon
	marker.Color = Color3.fromRGB(255, 200, 120)
	marker.Size = Vector3.new(4, 0.25, 4)
	marker.Position = position + Vector3.new(0, 0.2, 0)
	marker.Parent = workspace
	CollectionService:AddTag(marker, "Checkpoint")
end

local function clearCheckpoints()
	for _, instance in ipairs(CollectionService:GetTagged("Checkpoint")) do
		instance:Destroy()
	end
end

local function sendState(player: Player)
	missionRemote:FireClient(player, {
		type = "MissionState",
		id = state.id,
		goals = state.goalsCompleted,
		status = state.status,
		checkpoint = state.currentCheckpoint,
	})
end

local function applyMission(mission)
	state.id = mission.id
	state.status = "Active"
	state.startedAt = os.clock()
	state.goalsCompleted = {}
	state.currentCheckpoint = 0
	for goalIndex = 1, #mission.goals do
		state.goalsCompleted[goalIndex] = false
	end
	clearCheckpoints()
	if mission.checkpoints then
		for index, checkpoint in ipairs(mission.checkpoints) do
			spawnCheckpoint(checkpoint.position, index)
		end
	end
	broadcast({ type = "MissionStart", mission = mission.id, title = mission.title, goals = mission.goals })
	dependencies.Services.Analytics.Track("MissionStart", { mission = mission.id })
	dependencies.Services.Director.ApplyMissionConfig(mission)
	dependencies.Services.StormService.ApplyMission(mission)
	dependencies.Services.LootService.ApplyMission(mission)
	dependencies.Services.Spawner.ApplyMission(mission)
end

local function getMissionConfig(missionId: number)
	return dependencies.Config.Levels[missionId] or dependencies.Config.Levels[0]
end

function MissionService.Init(dep: any)
	dependencies = dep
end

function MissionService.Start()
	Players.PlayerAdded:Connect(function(player)
		sendState(player)
	end)
	MissionService.LoadMission(0)
end

function MissionService.LoadMission(missionId: number)
	local mission = getMissionConfig(missionId)
	applyMission(mission)
end

function MissionService.CompleteGoal(goalIndex: number)
	if state.status ~= "Active" then
		return
	end
	state.goalsCompleted[goalIndex] = true
	broadcast({ type = "MissionGoal", index = goalIndex, completed = true })
	for _, completed in pairs(state.goalsCompleted) do
		if not completed then
			return
		end
	end
	state.status = "Complete"
	dependencies.Services.Analytics.Track("MissionEnd", { mission = state.id, result = "Success" })
	broadcast({ type = "MissionComplete", mission = state.id })
end

function MissionService.FailMission(reason: string)
	if state.status ~= "Active" then
		return
	end
	state.status = "Failed"
	dependencies.Services.Analytics.Track("MissionEnd", { mission = state.id, result = "Failure", reason = reason })
	broadcast({ type = "MissionFailed", mission = state.id, reason = reason })
end

function MissionService.CheckpointReached(player: Player, index: number)
	if index <= state.currentCheckpoint then
		return
	end
	state.currentCheckpoint = index
	dependencies.Services.Analytics.Track("MissionCheckpoint", {
		mission = state.id,
		checkpoint = index,
		player = player.UserId,
	})
	broadcast({ type = "MissionCheckpoint", checkpoint = index })
end

function MissionService.GetActiveWeather()
	local mission = getMissionConfig(state.id)
	return dependencies.Config.Weather[mission.startWeather]
end

function MissionService.PlayerRemoving(player: Player)
	-- placeholder for persistence
end

function MissionService.DebugLoadMission(missionId: number)
	MissionService.LoadMission(missionId)
end

function MissionService.DebugGiveItem(player: Player, itemName: string)
	dependencies.Services.Analytics.Track("DebugGive", { player = player.UserId, item = itemName })
end

return MissionService
