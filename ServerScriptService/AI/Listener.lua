--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Logger = require(ReplicatedStorage.Modules.Utils.Logger)

local Listener = {}
Listener.__index = Listener

export type ListenerConfig = {
	speed: number,
	hearRadius: number,
	burstSpeed: number,
	los: number,
	huntDuration: { number, number },
}

local log = Logger.forTag("ListenerAI")

function Listener.new(model: Model, config: ListenerConfig, services: any)
	local self = setmetatable({
		Model = model,
		Config = config,
		Services = services,
		State = "Patrol",
		Target = model:GetPivot().Position,
		LastHeard = os.clock(),
	}, Listener)
	return self
end

function Listener:Update(dt: number)
	if not self.Model.PrimaryPart then
		return
	end
	if self.State == "Patrol" then
		self:patrol(dt)
	elseif self.State == "Investigate" then
		self:investigate(dt)
	elseif self.State == "Chase" then
		self:chase(dt)
	end
end

function Listener:patrol(_dt: number)
	local noises = self.Services.NoiseService.GetTop(self.Model:GetPivot().Position, self.Config.hearRadius, 1)
	if #noises > 0 then
		self.State = "Investigate"
		self.Target = noises[1].position
		self.LastHeard = os.clock()
	end
end

function Listener:investigate(dt: number)
	local pivot = self.Model:GetPivot()
	local direction = self.Target - pivot.Position
	if direction.Magnitude < 4 then
		self.State = "Patrol"
		return
	end
	local move = direction.Unit * self.Config.speed * dt
	self.Model:PivotTo(pivot + move)
	if os.clock() - self.LastHeard > 6 then
		self.State = "Patrol"
	end
end

function Listener:chase(dt: number)
	local noises = self.Services.NoiseService.GetTop(self.Model:GetPivot().Position, self.Config.hearRadius, 1)
	if #noises == 0 then
		self.State = "Investigate"
		self.LastHeard = os.clock()
		return
	end
	self.Target = noises[1].position
	self:investigate(dt)
end

return Listener
