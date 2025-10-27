--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Logger = require(ReplicatedStorage.Modules.Utils.Logger)

local Thermophage = {}
Thermophage.__index = Thermophage

export type ThermophageConfig = {
	speed: number,
	heatFocus: number,
	stickiness: number,
}

local log = Logger.forTag("ThermophageAI")

function Thermophage.new(model: Model, config: ThermophageConfig, services: any)
	local self = setmetatable({
		Model = model,
		Config = config,
		Services = services,
		TargetHeat = Vector3.new(),
		StickTimer = 0,
	}, Thermophage)
	return self
end

function Thermophage:Update(dt: number)
	if self.TargetHeat.Magnitude == 0 then
		self:scanForHeat()
	else
		self:moveTowardsHeat(dt)
	end
end

function Thermophage:scanForHeat()
	self.TargetHeat = Vector3.new(math.random(-120, 120), 0, math.random(-120, 120))
end

function Thermophage:moveTowardsHeat(dt: number)
	local pivot = self.Model:GetPivot()
	local direction = self.TargetHeat - pivot.Position
	if direction.Magnitude < 2 then
		self.StickTimer += dt
		if self.StickTimer > self.Config.stickiness then
			self.TargetHeat = Vector3.new()
			self.StickTimer = 0
		end
	else
		local move = direction.Unit * self.Config.speed * dt
		self.Model:PivotTo(pivot + move)
	end
end

return Thermophage
