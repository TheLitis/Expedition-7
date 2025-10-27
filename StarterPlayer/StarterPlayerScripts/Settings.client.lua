--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Theme = require(ReplicatedStorage.Modules.UI.Theme)
local Remotes = require(ReplicatedStorage.Remotes)

local localPlayer = Players.LocalPlayer
local settingsRemote = Remotes.WaitForFunction("Settings")

local gui = Instance.new("ScreenGui")
gui.Name = "Settings"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 9
gui.Enabled = false
gui.Parent = localPlayer:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.new(0.4, 0, 0.6, 0)
panel.Position = UDim2.new(0.3, 0, 0.2, 0)
panel.BackgroundColor3 = Theme.BackgroundColor
panel.BackgroundTransparency = 0.1
panel.BorderSizePixel = 0
panel.Parent = gui

local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Font = Theme.Font
title.TextColor3 = Theme.TextColor
title.TextScaled = true
title.Text = "Settings"
title.Parent = panel

local brightnessBox = Instance.new("TextBox")
brightnessBox.Name = "Brightness"
brightnessBox.Size = UDim2.new(1, -20, 0, 32)
brightnessBox.Position = UDim2.new(0, 10, 0, 60)
brightnessBox.BackgroundColor3 = Theme.SubTextColor
brightnessBox.BackgroundTransparency = 0.2
brightnessBox.TextColor3 = Theme.TextColor
brightnessBox.Font = Theme.FontLight
brightnessBox.TextScaled = true
brightnessBox.Parent = panel

local sensitivityBox = Instance.new("TextBox")
sensitivityBox.Name = "Sensitivity"
sensitivityBox.Size = UDim2.new(1, -20, 0, 32)
sensitivityBox.Position = UDim2.new(0, 10, 0, 110)
sensitivityBox.BackgroundColor3 = Theme.SubTextColor
sensitivityBox.BackgroundTransparency = 0.2
sensitivityBox.TextColor3 = Theme.TextColor
sensitivityBox.Font = Theme.FontLight
sensitivityBox.TextScaled = true
sensitivityBox.Parent = panel

local rebindButton = Instance.new("TextButton")
rebindButton.Name = "RebindInteract"
rebindButton.Size = UDim2.new(1, -20, 0, 32)
rebindButton.Position = UDim2.new(0, 10, 0, 160)
rebindButton.BackgroundColor3 = Theme.PrimaryColor
rebindButton.TextColor3 = Color3.new(1, 1, 1)
rebindButton.Font = Theme.Font
rebindButton.TextScaled = true
rebindButton.Text = "Rebind Interact"
rebindButton.Parent = panel

local applyButton = Instance.new("TextButton")
applyButton.Name = "Apply"
applyButton.Size = UDim2.new(0.4, 0, 0, 36)
applyButton.Position = UDim2.new(0.3, 0, 1, -50)
applyButton.BackgroundColor3 = Theme.AccentColor
applyButton.TextColor3 = Color3.new(0, 0, 0)
applyButton.Font = Theme.Font
applyButton.TextScaled = true
applyButton.Text = "Apply"
applyButton.Parent = panel

local awaitingRebind = false

local function refreshSettings()
	local settings = settingsRemote:InvokeServer({ type = "Get" })
	brightnessBox.Text = ("Brightness: %.2f"):format(settings.brightness or 0.5)
	sensitivityBox.Text = ("Sensitivity: %.2f"):format(settings.sensitivity or 0.4)
	rebindButton.Text = ("Interact: %s"):format((settings.keybinds.ActionInteract :: Enum.KeyCode).Name)
end

refreshSettings()

UserInputService.InputBegan:Connect(function(input, processed)
	if awaitingRebind then
		awaitingRebind = false
		local settings = settingsRemote:InvokeServer({ type = "Get" })
		settings.keybinds.ActionInteract = input.KeyCode
		settingsRemote:InvokeServer({ type = "Set", settings = settings })
		rebindButton.Text = ("Interact: %s"):format(input.KeyCode.Name)
		localPlayer:SetAttribute("SettingsUpdated", os.clock())
		return
	end

	if processed then
		return
	end

	if input.KeyCode == Enum.KeyCode.F1 then
		gui.Enabled = not gui.Enabled
		if gui.Enabled then
			refreshSettings()
		end
	end
end)

rebindButton.MouseButton1Click:Connect(function()
	awaitingRebind = true
	rebindButton.Text = "Press a key..."
end)

applyButton.MouseButton1Click:Connect(function()
	local brightness = tonumber(brightnessBox.Text:match("([%d%.]+)")) or 0.5
	local sensitivity = tonumber(sensitivityBox.Text:match("([%d%.]+)")) or 0.4
	local settings = settingsRemote:InvokeServer({ type = "Get" })
	settings.brightness = brightness
	settings.sensitivity = sensitivity
	settingsRemote:InvokeServer({ type = "Set", settings = settings })
	localPlayer:SetAttribute("SettingsUpdated", os.clock())
end)
