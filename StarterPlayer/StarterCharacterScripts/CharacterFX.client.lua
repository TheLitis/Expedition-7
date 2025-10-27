--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local localPlayer = Players.LocalPlayer
local camera = workspace.CurrentCamera
local baseFov = camera.FieldOfView
local shakeTime = 0
local lastOffset = Vector3.zero

RunService.RenderStepped:Connect(function(dt)
	local temp = localPlayer:GetAttribute("BodyTemp") or 70
	local modifier = 0
	if temp < 45 then
		modifier = (45 - temp) / 45
	end
	camera.FieldOfView = baseFov - modifier * 8
	shakeTime += dt * (1 + modifier * 4)
	local offset = Vector3.new(math.sin(shakeTime) * modifier * 0.2, math.cos(shakeTime * 0.8) * modifier * 0.15, 0)
	local delta = offset - lastOffset
	camera.CFrame = camera.CFrame * CFrame.new(delta)
	lastOffset = offset
end)
