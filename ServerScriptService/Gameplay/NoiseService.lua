--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NoiseUtils = require(ReplicatedStorage.Modules.Math.NoiseUtils)
local Logger = require(ReplicatedStorage.Modules.Utils.Logger)
local Remotes = require(ReplicatedStorage.Remotes)
local ReliableRemote = require(ReplicatedStorage.Modules.Net.ReliableRemote)

local NoiseService = {}
local dependencies: any
local log = Logger.forTag("NoiseService")

local noiseEvents: { NoiseUtils.NoiseEvent } = {}
local remoteWrapper = ReliableRemote.fromRemote(Remotes.WaitForEvent("Noise"), { rateLimitPerSecond = 10, inboundPerSecond = 6, tag = "Noise" })

local BROADCAST_INTERVAL = 0.5
local lastBroadcast = 0

local function prune()
	local now = os.clock()
	local keep = {}
	for _, event in ipairs(noiseEvents) do
		if NoiseUtils.evaluate(event, now) > 1 then
			table.insert(keep, event)
		end
	end
	noiseEvents = keep
end

local function aggregateFor(player: Player): number
	local character = player.Character
	if not character then
		return 0
	end
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return 0
	end
	return NoiseUtils.aggregate(noiseEvents, root.Position, 80)
end

local function heartbeat(dt: number)
	prune()
	local now = os.clock()
	if now - lastBroadcast < BROADCAST_INTERVAL then
		return
	end
	lastBroadcast = now
	for _, player in ipairs(Players:GetPlayers()) do
		local loudness = aggregateFor(player)
		remoteWrapper:FireClient(player, { loudness = loudness })
	end
end

function NoiseService.Init(dep: any)
	dependencies = dep
end

function NoiseService.Start()
	RunService.Heartbeat:Connect(heartbeat)
end

function NoiseService.PushNoise(player: Player?, position: Vector3, loudness: number, kind: NoiseUtils.NoiseKind, decay: number)
	local event = NoiseUtils.new(position, loudness, kind, decay, player)
	table.insert(noiseEvents, event)
	if dependencies.Services.Analytics then
		dependencies.Services.Analytics.Track("NoiseAgg", {
			player = player and player.UserId or 0,
			loudness = loudness,
			kind = kind,
		})
	end
end

function NoiseService.GetBudget(): number
	local total = 0
	local now = os.clock()
	for _, event in ipairs(noiseEvents) do
		total += NoiseUtils.evaluate(event, now)
	end
	return total
end

function NoiseService.GetTop(position: Vector3, radius: number, limit: number)
	return NoiseUtils.getHighest(noiseEvents, limit)
end

return NoiseService
