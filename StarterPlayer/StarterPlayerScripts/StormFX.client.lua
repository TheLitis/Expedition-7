--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local HapticService = game:GetService("HapticService")

local Remotes = require(ReplicatedStorage.Remotes)

local localPlayer = Players.LocalPlayer
local stormRemote = Remotes.WaitForEvent("StormFX")

local blur = Lighting:FindFirstChildOfClass("BlurEffect") or Instance.new("BlurEffect", Lighting)
local colorCorrection = Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect", Lighting)

local snowGui = Instance.new("ScreenGui")
snowGui.Name = "StormSnow"
snowGui.IgnoreGuiInset = true
snowGui.ResetOnSpawn = false
snowGui.Parent = localPlayer:WaitForChild("PlayerGui")

local snow = Instance.new("ImageLabel")
snow.Name = "SnowOverlay"
snow.BackgroundTransparency = 1
snow.Image = "rbxassetid://8158343938"
snow.ImageTransparency = 1
snow.Size = UDim2.new(1, 0, 1, 0)
snow.Parent = snowGui

local windSound = SoundService:FindFirstChild("StormWind") :: Sound?

local function tweenProperty(instance: Instance, properties: { [string]: any }, duration: number)
	local tween = TweenService:Create(instance, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), properties)
	tween:Play()
	return tween
end

local function setEffect(active: boolean, phase: string?, params: any)
	if not active then
		tweenProperty(blur, { Size = 0 }, 0.3)
		tweenProperty(colorCorrection, { Contrast = 0, Saturation = 0 }, 0.3)
		tweenProperty(snow, { ImageTransparency = 1 }, 0.3)
		if windSound then
			windSound.Volume = 0.2
			if windSound.IsPlaying then
				windSound:Stop()
			end
		end
		pcall(function()
			HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Large, 0)
		end)
		return
	end

	if not params then
		return
	end

	local vignette = params.fx and params.fx.vignette or 0.4
	local blurSize = params.fx and params.fx.blur or 12
	local snowTransparency = params.fx and params.fx.snowRate and math.clamp(1 - params.fx.snowRate, 0.1, 1) or 0.4

	if phase == "Damage" then
		blurSize += 4
		vignette += 0.15
		snowTransparency = math.max(0.2, snowTransparency - 0.2)
	end

	tweenProperty(blur, { Size = blurSize }, 0.4)
	tweenProperty(colorCorrection, { Contrast = -0.2, Saturation = -0.25 }, 0.4)
	tweenProperty(snow, { ImageTransparency = snowTransparency }, 0.4)

	if windSound then
		windSound.Volume = phase == "Damage" and 0.7 or 0.5
		if not windSound.IsPlaying then
			windSound:Play()
		end
	end

	pcall(function()
		HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Large, phase == "Damage" and 1 or 0.4)
	end)
end

stormRemote.OnClientEvent:Connect(function(payload)
	setEffect(payload.active, payload.phase, payload.params)
end)
