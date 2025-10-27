--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Logger = require(ReplicatedStorage.Modules.Utils.Logger)

local Photophobe = {}
Photophobe.__index = Photophobe

export type PhotophobeConfig = {
	speed: number,
	fearLightLux: number,
	rageMultiplier: number,
}

local log = Logger.forTag("PhotophobeAI")

function Photophobe.new(model: Model, config: PhotophobeConfig, services: any)
	local self = setmetatable({
		Model = model,
		Config = config,
		Services = services,
		State = "Sneak",
		LastLight = os.clock(),
	}, Photophobe)
	return self
end

function Photophobe:Update(_dt: number)
	if self.State == "Sneak" then
		self:sneak()
	elseif self.State == "Flee" then
		self:flee()
	elseif self.State == "Rage" then
		self:rage()
	end
end

function Photophobe:sneak()
	local lightLevel = math.random()
	if lightLevel > self.Config.fearLightLux then
		self.State = "Flee"
		self.LastLight = os.clock()
	end
end

function Photophobe:flee()
	if os.clock() - self.LastLight > 5 then
		self.State = "Sneak"
	end
end

function Photophobe:rage()
	-- Placeholder for advanced behavior
end

return Photophobe
