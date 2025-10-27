--!strict

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Logger = require(ReplicatedStorage.Modules.Utils.Logger)
local Remotes = require(ReplicatedStorage.Remotes)
local ReliableRemote = require(ReplicatedStorage.Modules.Net.ReliableRemote)

local DirectorServer = {}
local dependencies: any
local log = Logger.forTag("Director")

type Phase = "Calm" | "Pressure" | "Hunt" | "Cooldown"

local state = {
	phase = "Calm" :: Phase,
	budget = 0,
	timeInPhase = 0,
	missionId = 0,
}

local thresholds = {
	calming = 20,
	pressure = 55,
	hunt = 80,
}

local broadcastWrapper = ReliableRemote.fromRemote(Remotes.WaitForEvent("Mission"), { rateLimitPerSecond = 8, inboundPerSecond = 4, tag = "DirectorPhase" })
local lastBroadcast = 0

local function setPhase(newPhase: Phase)
	if state.phase == newPhase then
		return
	end
	state.phase = newPhase
	state.timeInPhase = 0
	if dependencies.Services.Analytics then
		dependencies.Services.Analytics.Track("AIPhase", { phase = newPhase, mission = state.missionId })
	end
	lastBroadcast = 0
end

local function updatePhase(dt: number)
	state.timeInPhase += dt
	local budget = state.budget
	if state.phase == "Calm" then
		if budget >= thresholds.pressure then
			setPhase("Pressure")
		end
	elseif state.phase == "Pressure" then
		if budget >= thresholds.hunt then
			setPhase("Hunt")
		elseif budget <= thresholds.calming then
			setPhase("Calm")
		end
	elseif state.phase == "Hunt" then
		if state.timeInPhase > 30 and budget <= thresholds.pressure then
			setPhase("Cooldown")
		end
	elseif state.phase == "Cooldown" then
		if state.timeInPhase > 20 then
			setPhase("Calm")
		elseif budget >= thresholds.pressure then
			setPhase("Pressure")
		end
	end
end

local function broadcast()
	local now = os.clock()
	if now - lastBroadcast < 1 then
		return
	end
	lastBroadcast = now
	broadcastWrapper:FireAllClients({
		type = "DirectorPhase",
		phase = state.phase,
		budget = state.budget,
	})
end

local function heartbeat(dt: number)
	local decay = dependencies.Config.Director.decayPerSecond
	state.budget = math.max(0, state.budget - decay * dt)
	local noiseBudget = dependencies.Services.NoiseService.GetBudget()
	state.budget += noiseBudget * 0.25 * dt
	updatePhase(dt)
	broadcast()
end

function DirectorServer.Init(dep: any)
	dependencies = dep
end

function DirectorServer.Start()
	RunService.Heartbeat:Connect(heartbeat)
end

function DirectorServer.GetPhase(): Phase
	return state.phase
end

function DirectorServer.ApplyMissionConfig(mission)
	state.missionId = mission.id
	thresholds.calming = mission.director.calming
	thresholds.pressure = mission.director.pressure
	thresholds.hunt = mission.director.hunt
	state.phase = "Calm"
	state.budget = 0
	state.timeInPhase = 0
end

function DirectorServer.AddBudget(amount: number)
	state.budget += amount
end

return DirectorServer
