--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Logger = require(ReplicatedStorage.Modules.Utils.Logger)
local log = Logger.forTag("LiveOps")

local LiveOpsService = {}
local dependencies: any

local activeModifiers = {
	daily = 1,
	weekly = 1,
}

local function computeRotation()
	local day = tonumber(os.date("!%j")) or 1
	local week = tonumber(os.date("!%V")) or 1
	return {
		daily = day % 4 + 1,
		weekly = week % 6 + 1,
	}
end

function LiveOpsService.Init(dep: any)
	dependencies = dep
end

function LiveOpsService.Start()
	task.spawn(function()
		while true do
			activeModifiers = computeRotation()
			log.info("LiveOps rotation", activeModifiers.daily, activeModifiers.weekly)
			task.wait(3600)
		end
	end)
end

function LiveOpsService.GetModifiers()
	return activeModifiers
end

return LiveOpsService
