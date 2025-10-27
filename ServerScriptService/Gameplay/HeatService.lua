--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Thermo = require(ReplicatedStorage.Modules.Math.Thermo)
local Logger = require(ReplicatedStorage.Modules.Utils.Logger)
local Remotes = require(ReplicatedStorage.Remotes)
local ReliableRemote = require(ReplicatedStorage.Modules.Net.ReliableRemote)

local HeatService = {}
local dependencies: any
local log = Logger.forTag("HeatService")

type PlayerState = {
	state: Thermo.ThermoState,
	exposures: { [string]: Thermo.Exposure },
	paused: boolean,
	lastBroadcast: number,
	stormMultiplier: number,
}

local playerStates: { [Player]: PlayerState } = {}
local remoteWrapper = ReliableRemote.fromRemote(Remotes.WaitForEvent("Heat"), { rateLimitPerSecond = 12, inboundPerSecond = 6, tag = "Heat" })

local BROADCAST_INTERVAL = 0.33

local function getWeatherMultiplier(): number
	local missionService = dependencies.Services.MissionService
	local weather = missionService and missionService.GetActiveWeather()
	return weather and weather.heatLossMultiplier or 1
end

local function broadcastState(player: Player, state: PlayerState)
	local now = os.clock()
	if now - state.lastBroadcast < BROADCAST_INTERVAL then
		return
	end
	state.lastBroadcast = now
	local payload = {
		bodyTemp = state.state.bodyTemp,
		status = Thermo.getStatus(state.state),
		fovMod = Thermo.fovModifier(state.state),
		speedMod = Thermo.speedModifier(state.state),
	}
	remoteWrapper:FireClient(player, payload)
	player:SetAttribute("BodyTemp", state.state.bodyTemp)
end

local function tickPlayer(player: Player, state: PlayerState, dt: number)
	if state.paused then
		return
	end
	local exposures = {}
	for _, exposure in pairs(state.exposures) do
		table.insert(exposures, exposure)
	end
	local multiplier = math.max(1, state.stormMultiplier) * getWeatherMultiplier()
	local newTemp = Thermo.update(state.state, dt, 0.6, exposures, multiplier)
	if newTemp <= 0 then
		local character = player.Character
		if character then
			local hum = character:FindFirstChildOfClass("Humanoid")
			if hum then
				hum:TakeDamage(dt * 5)
			end
		end
	end
	broadcastState(player, state)
end

local function onHeartbeat(dt: number)
	for player, state in pairs(playerStates) do
		tickPlayer(player, state, dt)
	end
end

local function addPlayer(player: Player)
	playerStates[player] = {
		state = Thermo.newState(70),
		exposures = {},
		paused = false,
		lastBroadcast = 0,
		stormMultiplier = 1,
	}
	broadcastState(player, playerStates[player])
end

local function removePlayer(player: Player)
	playerStates[player] = nil
end

function HeatService.Init(dep: any)
	dependencies = dep
end

function HeatService.Start()
	for _, player in ipairs(Players:GetPlayers()) do
		addPlayer(player)
	end
	Players.PlayerAdded:Connect(addPlayer)
	Players.PlayerRemoving:Connect(removePlayer)
	RunService.Heartbeat:Connect(onHeartbeat)
end

function HeatService.ApplyDelta(player: Player, delta: number, source: string?)
	local state = playerStates[player]
	if not state then
		return
	end
	if delta >= 0 then
		Thermo.addHeat(state.state, delta)
	else
		Thermo.addCooling(state.state, -delta)
	end
	state.lastBroadcast = 0
	broadcastState(player, state)
	if dependencies.Services.Analytics then
		dependencies.Services.Analytics.Track("HeatTick", {
			player = player.UserId,
			delta = delta,
			source = source or "External",
		})
	end
end

function HeatService.RegisterExposure(player: Player, id: string, heatDelta: number, duration: number?)
	local state = playerStates[player]
	if not state then
		return
	end
	state.exposures[id] = {
		id = id,
		heatDelta = heatDelta,
		duration = duration,
		startedAt = os.clock(),
	}
end

function HeatService.ClearExposure(player: Player, id: string)
	local state = playerStates[player]
	if state then
		state.exposures[id] = nil
	end
end

function HeatService.SetStormMultiplier(player: Player, multiplier: number)
	local state = playerStates[player]
	if state then
		state.stormMultiplier = multiplier
	end
end

function HeatService.DebugSetTemperature(player: Player, value: number)
	local state = playerStates[player]
	if not state then
		return
	end
	state.state.bodyTemp = math.clamp(value, 0, 100)
	state.lastBroadcast = 0
	broadcastState(player, state)
end

function HeatService.SetPaused(player: Player, paused: boolean)
	local state = playerStates[player]
	if state then
		state.paused = paused
	end
end

function HeatService.GetState(player: Player)
	return playerStates[player]
end

return HeatService
