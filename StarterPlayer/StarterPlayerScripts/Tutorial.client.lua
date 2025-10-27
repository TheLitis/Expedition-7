--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Localization = require(ReplicatedStorage.Modules.UI.LocalizationClient)
local Remotes = require(ReplicatedStorage.Remotes)

local localPlayer = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "Tutorial"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.Parent = localPlayer:WaitForChild("PlayerGui")

local label = Instance.new("TextLabel")
label.Name = "Hint"
label.AnchorPoint = Vector2.new(0.5, 0.5)
label.Position = UDim2.new(0.5, 0, 0.8, 0)
label.Size = UDim2.new(0.5, 0, 0.08, 0)
label.BackgroundColor3 = Color3.fromRGB(24, 32, 42)
label.BorderSizePixel = 0
label.TextColor3 = Color3.new(1, 1, 1)
label.Font = Enum.Font.GothamBold
label.TextScaled = true
label.Visible = false
label.Parent = gui

local hints = {
	Localization.Translate("Hints.TutorialMove"),
	Localization.Translate("Hints.PressToPing"),
	Localization.Translate("Hints.LowTemp"),
}

local function showHint(text: string)
	label.Text = text
	label.Visible = true
	label.TextTransparency = 1
	TweenService:Create(label, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 0 }):Play()
	task.delay(4, function()
		TweenService:Create(label, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1 }):Play()
		task.delay(0.4, function()
			label.Visible = false
		end)
	end)
end

local missionRemote = Remotes.WaitForEvent("Mission")
missionRemote.OnClientEvent:Connect(function(payload)
	if payload.type == "MissionStart" and payload.mission == 0 then
		for index, text in ipairs(hints) do
			task.delay((index - 1) * 5, function()
				showHint(text)
			end)
		end
	end
end)
