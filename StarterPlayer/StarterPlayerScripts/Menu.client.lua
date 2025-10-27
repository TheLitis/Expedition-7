--!strict

local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Localization = require(ReplicatedStorage.Modules.UI.LocalizationClient)

local localPlayer = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "MainMenu"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 5
gui.Parent = localPlayer:WaitForChild("PlayerGui")

local background = Instance.new("Frame")
background.Name = "Background"
background.Size = UDim2.new(1, 0, 1, 0)
background.BackgroundColor3 = Color3.fromRGB(13, 18, 28)
background.Parent = gui

local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(0.6, 0, 0.1, 0)
title.Position = UDim2.new(0.2, 0, 0.22, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBlack
title.TextColor3 = Color3.new(1, 1, 1)
title.TextScaled = true
title.Text = "Экспедиция №7"
title.Parent = background

local playButton = Instance.new("TextButton")
playButton.Name = "Play"
playButton.Size = UDim2.new(0.2, 0, 0.08, 0)
playButton.Position = UDim2.new(0.4, 0, 0.45, 0)
playButton.BackgroundColor3 = Color3.fromRGB(73, 146, 191)
playButton.TextColor3 = Color3.new(1, 1, 1)
playButton.Font = Enum.Font.GothamBold
playButton.TextScaled = true
playButton.Text = Localization.Translate("Buttons.Play")
playButton.Parent = background

local warning = Instance.new("TextLabel")
warning.Name = "Warning"
warning.Size = UDim2.new(0.6, 0, 0.05, 0)
warning.Position = UDim2.new(0.2, 0, 0.55, 0)
warning.BackgroundTransparency = 1
warning.Font = Enum.Font.Gotham
warning.TextScaled = true
warning.TextColor3 = Color3.fromRGB(255, 163, 102)
warning.Text = Localization.Translate("Warnings.Photosensitive")
warning.Parent = background

local function hideMenu()
	TweenService:Create(background, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 }):Play()
	task.delay(0.4, function()
		gui.Enabled = false
	end)
end

playButton.MouseButton1Click:Connect(function()
	hideMenu()
end)

GuiService.MenuOpened:Connect(function()
	gui.Enabled = true
	background.BackgroundTransparency = 0
end)
