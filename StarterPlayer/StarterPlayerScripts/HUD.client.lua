--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage.Modules.UI.Theme)
local SafeArea = require(ReplicatedStorage.Modules.UI.SafeArea)
local Localization = require(ReplicatedStorage.Modules.UI.LocalizationClient)
local Remotes = require(ReplicatedStorage.Remotes)

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MainHUD"
screenGui.IgnoreGuiInset = true
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local safeFrame = SafeArea.apply(screenGui)

local function createBar(name: string, position: UDim2, color: Color3): (Frame, Frame, TextLabel)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundColor3 = Theme.BackgroundColor
	frame.BackgroundTransparency = 0.2
	frame.BorderSizePixel = 0
	frame.Size = UDim2.new(0.25, 0, 0.045, 0)
	frame.Position = position
	frame.Parent = safeFrame

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.BorderSizePixel = 0
	fill.BackgroundColor3 = color
	fill.Size = UDim2.new(0.5, 0, 1, 0)
	fill.Parent = frame

	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Size = UDim2.new(1, -8, 1, 0)
	label.Position = UDim2.new(0, 4, 0, 0)
	label.Font = Theme.Font
	label.TextColor3 = Theme.TextColor
	label.TextScaled = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = frame

	return frame, fill, label
end

local tempBar, tempFill, tempLabel = createBar("BodyTemperature", UDim2.new(0.05, 0, 0.9, 0), Theme.PrimaryColor)
local noiseBar, noiseFill, noiseLabel = createBar("Noise", UDim2.new(0.05, 0, 0.84, 0), Theme.WarningColor)
noiseLabel.Text = ""

local stormWarning = Instance.new("TextLabel")
stormWarning.Name = "StormWarning"
stormWarning.Size = UDim2.new(0.5, 0, 0.06, 0)
stormWarning.Position = UDim2.new(0.25, 0, 0.05, 0)
stormWarning.BackgroundColor3 = Theme.CriticalColor
stormWarning.BackgroundTransparency = 0.2
stormWarning.BorderSizePixel = 0
stormWarning.TextColor3 = Color3.new(1, 1, 1)
stormWarning.Font = Theme.Font
stormWarning.TextScaled = true
stormWarning.Visible = false
stormWarning.Parent = safeFrame

local missionPanel = Instance.new("Frame")
missionPanel.Name = "MissionPanel"
missionPanel.Size = UDim2.new(0.28, 0, 0.22, 0)
missionPanel.Position = UDim2.new(0.67, 0, 0.06, 0)
missionPanel.BackgroundColor3 = Theme.BackgroundColor
missionPanel.BackgroundTransparency = 0.2
missionPanel.BorderSizePixel = 0
missionPanel.Parent = safeFrame

local missionTitle = Instance.new("TextLabel")
missionTitle.Name = "MissionTitle"
missionTitle.BackgroundTransparency = 1
missionTitle.Font = Theme.Font
missionTitle.TextColor3 = Theme.TextColor
missionTitle.TextScaled = true
missionTitle.TextXAlignment = Enum.TextXAlignment.Left
missionTitle.Size = UDim2.new(1, -16, 0, 32)
missionTitle.Position = UDim2.new(0, 8, 0, 8)
missionTitle.Parent = missionPanel

local missionGoals = Instance.new("TextLabel")
missionGoals.Name = "MissionGoals"
missionGoals.BackgroundTransparency = 1
missionGoals.Font = Theme.FontLight
missionGoals.TextColor3 = Theme.SubTextColor
missionGoals.TextWrapped = true
missionGoals.TextXAlignment = Enum.TextXAlignment.Left
missionGoals.TextYAlignment = Enum.TextYAlignment.Top
missionGoals.Size = UDim2.new(1, -16, 1, -48)
missionGoals.Position = UDim2.new(0, 8, 0, 40)
missionGoals.Text = ""
missionGoals.Parent = missionPanel

local function localize()
	tempLabel.Text = Localization.Translate("UI.BodyTemp")
	stormWarning.Text = Localization.Translate("UI.StormWarning")
end

Localization.OnLocaleChanged(localize)
localize()

local heatRemote = Remotes.WaitForEvent("Heat")
heatRemote.OnClientEvent:Connect(function(payload)
	local bodyTemp = payload.bodyTemp or 0
	local ratio = math.clamp(bodyTemp / 100, 0, 1)
	tempFill:TweenSize(UDim2.new(ratio, 0, 1, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.2, true)
	tempLabel.Text = ("%s (%d%%)"):format(Localization.Translate("UI.BodyTemp"), math.floor(bodyTemp))
	if payload.status == "Freezing" or payload.status == "Hypothermic" then
		tempFill.BackgroundColor3 = Theme.CriticalColor
	else
		tempFill.BackgroundColor3 = Theme.PrimaryColor
	end
end)

local noiseRemote = Remotes.WaitForEvent("Noise")
noiseRemote.OnClientEvent:Connect(function(payload)
	local loudness = payload.loudness or 0
	local ratio = math.clamp(loudness / 100, 0, 1)
	noiseFill:TweenSize(UDim2.new(ratio, 0, 1, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.2, true)
end)

local missionRemote = Remotes.WaitForEvent("Mission")
missionRemote.OnClientEvent:Connect(function(payload)
	if payload.type == "MissionStart" then
		missionTitle.Text = payload.title
		local text = ""
		for _, goal in ipairs(payload.goals) do
			text ..= ("○ %s\n"):format(goal)
		end
		missionGoals.Text = text
	elseif payload.type == "MissionGoal" then
		local lines = missionGoals.Text:split("\n")
		for index, goalText in ipairs(lines) do
			if goalText:find("○") and index == payload.index then
				lines[index] = goalText:gsub("○", "●")
			end
		end
		missionGoals.Text = table.concat(lines, "\n")
	elseif payload.type == "MissionCheckpoint" then
		stormWarning.Text = ("Checkpoint %d reached"):format(payload.checkpoint or 0)
		stormWarning.Visible = true
		TweenService:Create(stormWarning, TweenInfo.new(0.3), { TextTransparency = 0 }):Play()
		task.delay(1.5, function()
			TweenService:Create(stormWarning, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
			task.delay(0.3, function()
				stormWarning.Visible = false
				stormWarning.TextTransparency = 0
				stormWarning.Text = Localization.Translate("UI.StormWarning")
			end)
		end)
	elseif payload.type == "MissionComplete" then
		stormWarning.Text = "Mission Complete!"
		stormWarning.Visible = true
	elseif payload.type == "MissionFailed" then
		stormWarning.Text = ("Mission failed: %s"):format(payload.reason or "Unknown")
		stormWarning.Visible = true
	elseif payload.type == "DirectorPhase" then
		stormWarning.Text = ("Phase: %s"):format(payload.phase or "?")
		stormWarning.Visible = true
		task.delay(1.2, function()
			stormWarning.Visible = false
			stormWarning.Text = Localization.Translate("UI.StormWarning")
		end)
	end
end)

local stormRemote = Remotes.WaitForEvent("StormFX")
stormRemote.OnClientEvent:Connect(function(payload)
	if payload.active then
		stormWarning.Text = payload.phase == "Grace" and Localization.Translate("UI.OutOfBounds") or "STORM DAMAGE"
		stormWarning.Visible = true
	else
		stormWarning.Visible = false
		stormWarning.Text = Localization.Translate("UI.StormWarning")
	end
end)

RunService.RenderStepped:Connect(function()
	local scale = localPlayer:GetAttribute("AccessibilityScale") or 1
	tempLabel.TextScaled = scale > 1
	tempLabel.TextSize = math.floor(18 * scale)
	noiseLabel.TextSize = math.floor(18 * scale)
	stormWarning.TextSize = math.floor(24 * scale)
end)
