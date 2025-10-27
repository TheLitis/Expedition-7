--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local CollectionService = game:GetService("CollectionService")

local Remotes = require(ReplicatedStorage.Remotes)
local ReliableRemote = require(ReplicatedStorage.Modules.Net.ReliableRemote)
local Logger = require(ReplicatedStorage.Modules.Utils.Logger)
Logger.setProfile(RunService:IsStudio() and "Development" or "Production")
local log = Logger.forTag("GameInit")

local ModulesFolder = ReplicatedStorage:WaitForChild("Modules")
local ConfigFolder = ModulesFolder:WaitForChild("Config")

local Config = {
	Items = require(ConfigFolder:WaitForChild("Items")),
	Enemies = require(ConfigFolder:WaitForChild("Enemies")),
	Weather = require(ConfigFolder:WaitForChild("Weather")),
	Storm = require(ConfigFolder:WaitForChild("Storm")),
	Director = require(ConfigFolder:WaitForChild("Director")),
	Levels = require(ConfigFolder:WaitForChild("Levels")),
	Localization = require(ConfigFolder:WaitForChild("Localization")),
	Economy = require(ConfigFolder:WaitForChild("Economy")),
	Quality = require(ConfigFolder:WaitForChild("Quality")),
}

local Services = {
	Logger = Logger,
	Config = Config,
	Remotes = Remotes,
}

local SaveService = require(script.Parent.Meta.SaveService)
local AnalyticsService = require(script.Parent.Meta.AnalyticsService)
local SettingsService = require(script.Parent.Meta.SettingsService)
local StoreService = require(script.Parent.Meta.StoreService)
local LiveOpsService = require(script.Parent.Meta.LiveOpsService)
local HeatService = require(script.Parent.Gameplay.HeatService)
local NoiseService = require(script.Parent.Gameplay.NoiseService)
local DirectorServer = require(script.Parent.Gameplay.DirectorServer)
local StormService = require(script.Parent.Gameplay.StormService)
local MissionService = require(script.Parent.Gameplay.MissionService)
local LootService = require(script.Parent.Gameplay.LootService)
local Spawner = require(script.Parent.AI.Spawner)
local ActionGuard = require(script.Parent.AntiCheat.ActionGuard)
local MoveValidator = require(script.Parent.AntiCheat.MoveValidator)

Services.SaveService = SaveService
Services.Analytics = AnalyticsService
Services.SettingsService = SettingsService
Services.StoreService = StoreService
Services.LiveOpsService = LiveOpsService
Services.HeatService = HeatService
Services.NoiseService = NoiseService
Services.Director = DirectorServer
Services.StormService = StormService
Services.MissionService = MissionService
Services.LootService = LootService
Services.Spawner = Spawner
Services.ActionGuard = ActionGuard
Services.MoveValidator = MoveValidator

local DEPENDENCY_PACKAGE = {
	Services = Services,
	Config = Config,
	Logger = Logger,
	Remotes = Remotes,
}

local DEV_IDS = {
	123456,
	987654,
}

local function isDeveloper(player: Player): boolean
	if RunService:IsStudio() then
		return true
	end
	for _, id in ipairs(DEV_IDS) do
		if player.UserId == id then
			return true
		end
	end
	return false
end

local function ensureEnvironment()
	local function ensureFolder(parent: Instance, name: string): Folder
		local folder = parent:FindFirstChild(name) :: Folder
		if not folder then
			folder = Instance.new("Folder")
			folder.Name = name
			folder.Parent = parent
		end
		return folder
	end

	local levelsFolder = ensureFolder(workspace, "Levels")
	for _, name in ipairs({ "Act1", "Act2", "Act3", "Final" }) do
		ensureFolder(levelsFolder, name)
	end
	ensureFolder(workspace, "NavBounds")

	workspace.StreamingEnabled = true
	workspace.StreamingMinRadius = 128
	workspace.StreamingTargetRadius = 300
	workspace.FallenPartsDestroyHeight = -150

	Lighting.Brightness = 1.4
	Lighting.ClockTime = 0.1
	Lighting.FogStart = 10
	Lighting.FogEnd = 100
	Lighting.FogColor = Color3.fromRGB(122, 150, 175)

	if not Lighting:FindFirstChildOfClass("Atmosphere") then
		local atmosphere = Instance.new("Atmosphere")
		atmosphere.Density = 0.5
		atmosphere.Offset = 0.2
		atmosphere.Color = Color3.fromRGB(191, 218, 255)
		atmosphere.Decay = Color3.fromRGB(85, 110, 135)
		atmosphere.Parent = Lighting
	end

	if not Lighting:FindFirstChildOfClass("ColorCorrectionEffect") then
		local cc = Instance.new("ColorCorrectionEffect")
		cc.Parent = Lighting
	end
	if not Lighting:FindFirstChildOfClass("BlurEffect") then
		local blur = Instance.new("BlurEffect")
		blur.Size = 0
		blur.Parent = Lighting
	end

	local busFolder = SoundService:FindFirstChild("Bus") :: Folder
	if not busFolder then
		busFolder = Instance.new("Folder")
		busFolder.Name = "Bus"
		busFolder.Parent = SoundService
	end
	local function ensureGroup(name: string, volume: number)
		local group = busFolder:FindFirstChild(name) :: SoundGroup
		if not group then
			group = Instance.new("SoundGroup")
			group.Name = name
			group.Volume = volume
			group.Parent = busFolder
		end
		return group
	end
	ensureGroup("Ambient", 0.6)
	ensureGroup("FX", 0.8)
	ensureGroup("UI", 0.8)

	if not SoundService:FindFirstChild("StormWind") then
		local storm = Instance.new("Sound")
		storm.Name = "StormWind"
		storm.SoundId = "rbxassetid://9135148925"
		storm.Volume = 0.2
		storm.Looped = true
		storm.RollOffMaxDistance = 200
		storm.RollOffMode = Enum.RollOffMode.Linear
		storm.SoundGroup = busFolder:FindFirstChild("Ambient") :: SoundGroup
		storm.Parent = SoundService
	end
end

local function setupDependencies()
	for _, module in ipairs({
		SaveService,
		AnalyticsService,
		SettingsService,
		StoreService,
		LiveOpsService,
		HeatService,
		NoiseService,
		DirectorServer,
		StormService,
		MissionService,
		LootService,
		Spawner,
		ActionGuard,
		MoveValidator,
	}) do
		if type(module.Init) == "function" then
			module.Init(DEPENDENCY_PACKAGE)
		end
	end
	for _, module in ipairs({
		SaveService,
		AnalyticsService,
		SettingsService,
		StoreService,
		LiveOpsService,
		HeatService,
		NoiseService,
		DirectorServer,
		StormService,
		MissionService,
		LootService,
		Spawner,
		ActionGuard,
		MoveValidator,
	}) do
		if type(module.Start) == "function" then
			module.Start()
		end
	end
end

local quickChatWrapper = ReliableRemote.fromRemote(Remotes.WaitForEvent("QuickChat"), { rateLimitPerSecond = 6, inboundPerSecond = 4, tag = "QuickChat" })

quickChatWrapper:OnServerEvent(function(player: Player, payload: any)
	if type(payload) ~= "table" then
		return
	end
	if payload.type == "QuickPhrase" and payload.key then
		Services.Analytics.Track("QuickChat", { player = player.UserId, key = payload.key })
	elseif payload.type == "Ping" then
		Services.Analytics.Track("Ping", { player = player.UserId })
	elseif payload.type == "Interact" then
		-- placeholder hook for server-side interactions
	end
end)

local function notifyVoiceDisabled(player: Player)
	quickChatWrapper:FireClient(player, {
		type = "VoiceHint",
		messageKey = "Warnings.VoiceDisabled",
	})
end

local function setupDevCommands(player: Player)
	player.Chatted:Connect(function(message)
		if not isDeveloper(player) then
			return
		end
		local args = string.split(message, " ")
		local command = args[1]
		if command == "!tp" and args[2] and args[3] and args[4] then
			local x = tonumber(args[2])
			local y = tonumber(args[3])
			local z = tonumber(args[4])
			if x and y and z and player.Character and player.Character.PrimaryPart then
				player.Character:SetPrimaryPartCFrame(CFrame.new(x, y, z))
			end
		elseif command == "!give" and args[2] then
			MissionService.DebugGiveItem(player, args[2])
		elseif command == "!storm" and args[2] then
			if args[2] == "on" then
				StormService.SetForceEnabled(true)
			elseif args[2] == "off" then
				StormService.SetForceEnabled(false)
			end
		elseif command == "!ai" and args[2] then
			Spawner.SetDebugEnabled(args[2] == "on")
		elseif command == "!heat" and args[2] == "set" and args[3] then
			local temp = tonumber(args[3])
			if temp then
				HeatService.DebugSetTemperature(player, temp)
			end
		elseif command == "!mission" and args[2] == "load" and args[3] then
			local missionId = tonumber(args[3])
			if missionId then
				MissionService.DebugLoadMission(missionId)
			end
		end
	end)
end

local function handlePlayer(player: Player)
	setupDevCommands(player)
	notifyVoiceDisabled(player)
	SaveService.LoadProfile(player):Then(function()
		SettingsService.SyncPlayer(player)
		MoveValidator.MonitorPlayer(player)
	end):Catch(function(err)
		log.warn("Profile load failed", err)
	end)
end

Players.PlayerAdded:Connect(handlePlayer)
Players.PlayerRemoving:Connect(function(player)
	MissionService.PlayerRemoving(player)
	SaveService.ReleaseProfile(player)
end)

ensureEnvironment()
setupDependencies()

for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(handlePlayer, player)
end

log.info("Expedition No7 initialised.")
