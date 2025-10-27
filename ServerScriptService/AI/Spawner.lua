--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Logger = require(ReplicatedStorage.Modules.Utils.Logger)
local Listener = require(script.Parent.Listener)
local Photophobe = require(script.Parent.Photophobe)
local Thermophage = require(script.Parent.Thermophage)

local Spawner = {}
local dependencies: any

local log = Logger.forTag("Spawner")

local active = true
local missionConfig = nil
local agents: { any } = {}

local function randomPoint(radius: number): Vector3
	local theta = math.random() * math.pi * 2
	local distance = math.random() * radius
	return Vector3.new(math.cos(theta) * distance, 0, math.sin(theta) * distance)
end

local function createDummyModel(kind: string): Model
	local model = Instance.new("Model")
	model.Name = kind

	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(2, 4, 2)
	root.Anchored = true
	root.CanCollide = false
	root.Position = randomPoint(120)
	root.Color = Color3.fromRGB(255, 255, 255)
	root.Material = Enum.Material.Neon
	root.Parent = model

	model.PrimaryPart = root
	model.Parent = workspace

	return model
end

local function spawnEnemy(kind: string)
	if not missionConfig then
		return
	end
	local config = dependencies.Config.Enemies[kind]
	if not config then
		log.warn("Unknown enemy", kind)
		return
	end
	local model = createDummyModel(kind)
	local agent
	if kind == "Listener" then
		agent = Listener.new(model, {
			speed = config.speed,
			hearRadius = config.hearRadius or 60,
			burstSpeed = config.burst or 8,
			los = config.visionRadius or 18,
			huntDuration = config.huntDuration,
		}, dependencies.Services)
	elseif kind == "Photophobe" then
		agent = Photophobe.new(model, {
			speed = config.speed,
			fearLightLux = config.lightSensitivity or 0.5,
			rageMultiplier = config.rageMultiplier or 1.2,
		}, dependencies.Services)
	elseif kind == "Thermophage" then
		agent = Thermophage.new(model, {
			speed = config.speed,
			heatFocus = config.heatAffinity or 1,
			stickiness = config.stickiness or 3,
		}, dependencies.Services)
	end
	if agent then
		table.insert(agents, agent)
		log.info("Spawned enemy", kind)
	end
end

local function spawnLoop()
	while true do
		if not active or not missionConfig then
			task.wait(2)
		else
			local weights = missionConfig.enemyWeights or {}
			local roll = math.random()
			local listenerWeight = weights.Listener or 0.5
			local photophobeWeight = weights.Photophobe or 0.3
			if roll < listenerWeight then
				spawnEnemy("Listener")
			elseif roll < listenerWeight + photophobeWeight then
				spawnEnemy("Photophobe")
			else
				spawnEnemy("Thermophage")
			end
			task.wait(math.random(15, 25))
		end
	end
end

local function updateAgents(dt: number)
	for _, agent in ipairs(agents) do
		if agent.Update then
			agent:Update(dt)
		end
	end
end

function Spawner.Init(dep: any)
	dependencies = dep
end

function Spawner.Start()
	RunService.Heartbeat:Connect(updateAgents)
	task.spawn(spawnLoop)
end

function Spawner.ApplyMission(mission)
	missionConfig = mission
end

function Spawner.SetDebugEnabled(value: boolean)
	active = value
end

return Spawner
