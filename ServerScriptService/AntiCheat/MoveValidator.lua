--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Logger = require(ReplicatedStorage.Modules.Utils.Logger)
local log = Logger.forTag("MoveValidator")

local MoveValidator = {}
local dependencies: any

type Tracking = {
	lastPosition: Vector3,
	lastCheck: number,
	exemptUntil: number,
}

local tracked: { [Player]: Tracking } = {}

function MoveValidator.Init(dep: any)
	dependencies = dep
end

function MoveValidator.Start()
	RunService.Heartbeat:Connect(function()
		local now = os.clock()
		for player, info in pairs(tracked) do
			local char = player.Character
			local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
			if not root then
				continue
			end
			if now < info.exemptUntil then
				info.lastPosition = root.Position
				info.lastCheck = now
				continue
			end
			local delta = now - info.lastCheck
			if delta <= 0 then
				continue
			end
			local distance = (root.Position - info.lastPosition).Magnitude
			local speed = distance / delta
			if speed > 48 then
				root.CFrame = CFrame.new(info.lastPosition)
				log.warn("Rubberband", player.DisplayName, math.floor(speed))
			else
				info.lastPosition = root.Position
			end
			info.lastCheck = now
		end
	end)

	Players.PlayerAdded:Connect(function(player)
		tracked[player] = {
			lastPosition = Vector3.new(),
			lastCheck = os.clock(),
			exemptUntil = os.clock() + 10,
		}
	end)

	Players.PlayerRemoving:Connect(function(player)
		tracked[player] = nil
	end)
end

function MoveValidator.MonitorPlayer(player: Player)
	tracked[player] = {
		lastPosition = Vector3.new(),
		lastCheck = os.clock(),
		exemptUntil = os.clock() + 10,
	}
end

function MoveValidator.AddExemption(player: Player, duration: number)
	local info = tracked[player]
	if info then
		info.exemptUntil = math.max(info.exemptUntil, os.clock() + duration)
	end
end

return MoveValidator
