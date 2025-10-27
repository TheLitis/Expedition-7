--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Logger = require(ReplicatedStorage.Modules.Utils.Logger)
local Remotes = require(ReplicatedStorage.Remotes)

local SettingsService = {}
local dependencies: any
local log = Logger.forTag("SettingsService")

local playerSettings: { [number]: { [string]: any } } = {}

local DEFAULT_SETTINGS = {
	brightness = 0.5,
	sensitivity = 0.4,
	controllerSensitivity = 0.4,
	daltonMode = "Off",
	musicVolume = 0.6,
	fxVolume = 0.8,
	showHints = true,
	haptics = true,
	keybinds = {
		ActionInteract = Enum.KeyCode.E,
		ActionPing = Enum.KeyCode.Q,
		ActionSprint = Enum.KeyCode.LeftShift,
		ActionFlashlight = Enum.KeyCode.F,
	},
	qualityProfile = "Auto",
	photosensitive = false,
	seizureSafe = false,
}

local function deepCopy(tbl)
	local result = {}
	for key, value in pairs(tbl) do
		if type(value) == "table" then
			result[key] = deepCopy(value)
		else
			result[key] = value
		end
	end
	return result
end

local function syncAttributes(player: Player, settings: any)
	player:SetAttribute("QualityProfile", settings.qualityProfile)
	player:SetAttribute("Photosensitive", settings.photosensitive)
	player:SetAttribute("SeizureSafe", settings.seizureSafe)
	player:SetAttribute("AccessibilityScale", settings.photosensitive and 1.2 or 1)
end

local function ensureSettings(player: Player)
	local profile = dependencies.Services.SaveService.GetProfile(player)
	local settings = profile and profile.settings.Client or nil
	if not settings then
		settings = deepCopy(DEFAULT_SETTINGS)
		if profile then
			profile.settings.Client = settings
		end
	end
	playerSettings[player.UserId] = settings
	syncAttributes(player, settings)
	return settings
end

function SettingsService.Init(dep: any)
	dependencies = dep
end

function SettingsService.Start()
	local remote = Remotes.WaitForFunction("Settings")
	remote.OnServerInvoke = function(player: Player, request: any)
		if type(request) ~= "table" then
			return false
		end
		if request.type == "Get" then
			return deepCopy(ensureSettings(player))
		elseif request.type == "Set" then
			local current = ensureSettings(player)
			for key, value in pairs(request.settings or {}) do
				if type(current[key]) == "table" and type(value) == "table" then
					for subKey, subValue in pairs(value) do
						current[key][subKey] = subValue
					end
				else
					current[key] = value
				end
			end
			dependencies.Services.SaveService.UpdateSetting(player, "Client", current)
			syncAttributes(player, current)
			return true
		end
		return false
	end

	Players.PlayerAdded:Connect(function(player)
		local profile = dependencies.Services.SaveService.GetProfile(player)
		if profile then
			ensureSettings(player)
		else
			dependencies.Services.SaveService.LoadProfile(player):Then(function()
				ensureSettings(player)
			end)
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		playerSettings[player.UserId] = nil
	end)
end

function SettingsService.SyncPlayer(player: Player)
	local settings = ensureSettings(player)
	syncAttributes(player, settings)
end

return SettingsService
