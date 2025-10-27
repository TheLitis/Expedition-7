--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Geo = require(ReplicatedStorage.Modules.Math.Geo)
local Logger = require(ReplicatedStorage.Modules.Utils.Logger)
local Remotes = require(ReplicatedStorage.Remotes)
local ReliableRemote = require(ReplicatedStorage.Modules.Net.ReliableRemote)

local StormService = {}
local dependencies: any
local log = Logger.forTag("StormService")

type StormState = "Safe" | "Grace" | "Damage"

type PlayerState = {
	state: StormState,
	timer: number,
	lastDist: number,
}

local playerStates: { [Player]: PlayerState } = {}
local missionConfig = nil :: any
local forcedEnabled: boolean? = nil
local remoteWrapper = ReliableRemote.fromRemote(Remotes.WaitForEvent("StormFX"), { rateLimitPerSecond = 12, inboundPerSecond = 4, tag = "StormFX" })

local function defaultArea(): Geo.PlayableArea
	return {
		shape = "cylinder",
		center = Vector3.new(),
		radius = 140,
		height = 120,
	}
end

local function mergeStorm()
	if not missionConfig then
		return dependencies.Config.Storm.default
	end
	local override = dependencies.Config.Storm.missionOverrides[missionConfig.id]
	local merged = {}
	for key, value in pairs(dependencies.Config.Storm.default) do
		merged[key] = value
	end
	if override then
		for key, value in pairs(override) do
			merged[key] = value
		end
	end
	if missionConfig.storm then
		for key, value in pairs(missionConfig.storm) do
			merged[key] = value
		end
	end
	return merged
end

local function ensureState(player: Player): PlayerState
	local state = playerStates[player]
	if not state then
		state = { state = "Safe", timer = 0, lastDist = 0 }
		playerStates[player] = state
	end
	return state
end

local function sendFX(player: Player, payload: any)
	remoteWrapper:FireClient(player, payload)
end

local function clearEffects(player: Player, state: PlayerState)
	if state.state ~= "Safe" then
		state.state = "Safe"
		state.timer = 0
		sendFX(player, { active = false })
		dependencies.Services.HeatService.SetStormMultiplier(player, 1)
		if dependencies.Services.Analytics then
			dependencies.Services.Analytics.Track("StormReturn", {
				player = player.UserId,
				mission = missionConfig and missionConfig.id or -1,
			})
		end
	end
end

local function applyDamage(player: Player, params: any, dt: number, distance: number)
	local character = player.Character
	if not character then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	local fall = math.max(0, distance) / math.max(params.falloffRadius, 1)
	local dps = params.baseDPS * (1 + fall ^ params.exp)
	humanoid:TakeDamage(dps * dt)
	dependencies.Services.HeatService.ApplyDelta(player, -params.tempMult * dt, "Storm")
	if dependencies.Services.Analytics then
		dependencies.Services.Analytics.Track("StormOutOfBounds", {
			player = player.UserId,
			mission = missionConfig and missionConfig.id or -1,
			dist = distance,
			dps = dps,
		})
	end
end

local function evaluatePlayer(player: Player, dt: number)
	local params = mergeStorm()
	if forcedEnabled ~= nil then
		params.enabled = forcedEnabled
	end
	if not params.enabled then
		return
	end

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end

	local area = missionConfig and missionConfig.playableArea or defaultArea()
	local inside, distance = Geo.evaluatePlayable(area, root.Position)
	local state = ensureState(player)
	state.lastDist = distance

	if inside then
		clearEffects(player, state)
		return
	end

	dependencies.Services.HeatService.SetStormMultiplier(player, params.tempMult)

	if state.state == "Safe" then
		state.state = "Grace"
		state.timer = 0
		sendFX(player, { active = true, phase = "Grace", params = params })
		if dependencies.Services.Analytics then
			dependencies.Services.Analytics.Track("StormOutOfBounds", {
				player = player.UserId,
				mission = missionConfig and missionConfig.id or -1,
				dist = distance,
				entering = true,
			})
		end
	elseif state.state == "Grace" then
		state.timer += dt
		if state.timer >= params.grace then
			state.state = "Damage"
			sendFX(player, { active = true, phase = "Damage", params = params })
		end
	elseif state.state == "Damage" then
		applyDamage(player, params, dt, distance)
	end
end

local function heartbeat(dt: number)
	for _, player in ipairs(Players:GetPlayers()) do
		evaluatePlayer(player, dt)
	end
end

function StormService.Init(dep: any)
	dependencies = dep
end

function StormService.Start()
	RunService.Heartbeat:Connect(heartbeat)
end

function StormService.ApplyMission(mission)
	missionConfig = mission
	for player, state in pairs(playerStates) do
		clearEffects(player, state)
	end
	log.info("Configured storm for mission", mission.id)
end

function StormService.SetForceEnabled(enabled: boolean?)
	forcedEnabled = enabled
end

return StormService
