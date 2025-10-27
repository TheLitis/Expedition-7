--!strict

local AnalyticsService = game:GetService("AnalyticsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Logger = require(ReplicatedStorage.Modules.Utils.Logger)
local Remotes = require(ReplicatedStorage.Remotes)
local ReliableRemote = require(ReplicatedStorage.Modules.Net.ReliableRemote)

local Analytics = {}
local dependencies: any
local log = Logger.forTag("Analytics")

local remoteWrapper = nil

local function submit(eventName: string, payload: { [string]: any }?)
	local eventPayload = payload or {}
	local success, err = pcall(function()
		AnalyticsService:FireCustomEvent("Expedition7", eventName, eventPayload)
	end)
	if not success then
		log.warn("Analytics fallback", eventName, err)
		print(("[Analytics:%s] %s"):format(eventName, game:GetService("HttpService"):JSONEncode(eventPayload)))
	end
end

function Analytics.Init(dep: any)
	dependencies = dep
	local remote = Remotes.WaitForEvent("Analytics")
	remoteWrapper = ReliableRemote.fromRemote(remote, { rateLimitPerSecond = 20, inboundPerSecond = 12, tag = "Analytics" })
	if remoteWrapper then
		remoteWrapper:OnServerEvent(function(player: Player, payload: any)
			if type(payload) == "table" then
				payload.player = player.UserId
				submit("ClientEvent", payload)
			end
		end)
	end
end

function Analytics.Start()
	-- no-op
end

function Analytics.Track(eventName: string, payload: { [string]: any }?)
	submit(eventName, payload)
end

return Analytics
