--!strict

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Promise = require(ReplicatedStorage.Modules.Utils.Promise)
local Logger = require(ReplicatedStorage.Modules.Utils.Logger)
local log = Logger.forTag("SaveService")

local SaveService = {}
local dependencies: any

local PROFILE_VERSION = "v3"

local DEFAULT_PROFILE = {
	v = PROFILE_VERSION,
	softCurrency = 0,
	hardCurrency = 0,
	stats = {
		MissionsCompleted = 0,
		Deaths = 0,
	},
	inventory = {},
	settings = {},
	flags = {},
}

local store = DataStoreService:GetDataStore("ExpeditionProfiles", PROFILE_VERSION)
local memoryCache: { [number]: any } = {}
local offlineMode = false

local function deepCopy(dict)
	local copy = {}
	for key, value in pairs(dict) do
		if type(value) == "table" then
			copy[key] = deepCopy(value)
		else
			copy[key] = value
		end
	end
	return copy
end

local function migrate(profile)
	if not profile then
		return deepCopy(DEFAULT_PROFILE)
	end
	if profile.v ~= PROFILE_VERSION then
		profile.v = PROFILE_VERSION
		profile.stats = profile.stats or {}
		profile.inventory = profile.inventory or {}
		profile.settings = profile.settings or {}
		profile.flags = profile.flags or {}
	end
	return profile
end

function SaveService.Init(dep: any)
	dependencies = dep
end

function SaveService.Start()
	-- no-op
end

local function fetchProfile(userId: number)
	local attempts = 3
	while attempts > 0 do
		attempts -= 1
		local success, result = pcall(function()
			return store:GetAsync(tostring(userId))
		end)
		if success then
			return migrate(result)
		end
		log.warn("GetAsync failed", result)
		task.wait(2 ^ (2 - attempts))
	end
	return nil
end

function SaveService.LoadProfile(player: Player): Promise<any>
	return Promise.new(function(resolve, reject)
		if offlineMode then
			local fallback = deepCopy(DEFAULT_PROFILE)
			fallback.flags.Offline = true
			memoryCache[player.UserId] = fallback
			player:SetAttribute("OfflineMode", true)
			resolve(fallback)
			return
		end
		local profile = fetchProfile(player.UserId)
		if not profile then
			offlineMode = true
			player:SetAttribute("OfflineMode", true)
			local fallback = deepCopy(DEFAULT_PROFILE)
			fallback.flags.Offline = true
			memoryCache[player.UserId] = fallback
			resolve(fallback)
			return
		end
		memoryCache[player.UserId] = profile
		resolve(profile)
	end)
end

function SaveService.GetProfile(player: Player)
	return memoryCache[player.UserId]
end

local function trySave(userId: number, profile: any)
	if offlineMode then
		return
	end
	local success, err = pcall(function()
		store:SetAsync(tostring(userId), profile)
	end)
	if not success then
		log.warn("SetAsync failed", err)
	end
end

function SaveService.SaveProfile(player: Player)
	local profile = memoryCache[player.UserId]
	if profile then
		trySave(player.UserId, profile)
	end
end

function SaveService.ReleaseProfile(player: Player)
	SaveService.SaveProfile(player)
	memoryCache[player.UserId] = nil
end

function SaveService.IncrementStat(player: Player, stat: string, amount: number)
	local profile = memoryCache[player.UserId]
	if profile then
		profile.stats[stat] = (profile.stats[stat] or 0) + amount
	end
end

function SaveService.AddInventory(player: Player, item: string, amount: number)
	local profile = memoryCache[player.UserId]
	if profile then
		profile.inventory[item] = (profile.inventory[item] or 0) + amount
	end
end

function SaveService.UpdateSetting(player: Player, key: string, value: any)
	local profile = memoryCache[player.UserId]
	if profile then
		profile.settings[key] = value
	end
end

return SaveService
