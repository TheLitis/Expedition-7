--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Remotes = require(ReplicatedStorage.Remotes)
local Localization = require(ReplicatedStorage.Modules.UI.LocalizationClient)

local localPlayer = Players.LocalPlayer
local quickChatRemote = Remotes.WaitForEvent("QuickChat")

local gui = Instance.new("ScreenGui")
gui.Name = "QuickChat"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = localPlayer:WaitForChild("PlayerGui")

local radial = Instance.new("Frame")
radial.Name = "RadialMenu"
radial.AnchorPoint = Vector2.new(0.5, 0.5)
radial.Position = UDim2.new(0.5, 0, 0.5, 0)
radial.Size = UDim2.new(0.3, 0, 0.3, 0)
radial.BackgroundColor3 = Color3.fromRGB(18, 28, 36)
radial.BackgroundTransparency = 0.2
radial.Visible = false
radial.Parent = gui

local options = {
	"QuickChat.GoingToGenerator",
	"QuickChat.MonsterHere",
	"QuickChat.NeedCan",
	"QuickChat.ReturnZone",
	"QuickChat.TakeHeat",
	"QuickChat.CoverMe",
}

local buttons = {}

local function createButtons()
	for _, button in ipairs(buttons) do
		button:Destroy()
	end
	table.clear(buttons)
	for index, key in ipairs(options) do
		local button = Instance.new("TextButton")
		button.Name = ("Option%d"):format(index)
		button.Size = UDim2.new(0.45, 0, 0.25, 0)
		button.Position = UDim2.new((index - 1) % 2 == 0 and 0.05 or 0.5, 0, 0.05 + math.floor((index - 1) / 2) * 0.3, 0)
		button.BackgroundColor3 = Color3.fromRGB(44, 64, 82)
		button.BackgroundTransparency = 0.1
		button.TextColor3 = Color3.new(1, 1, 1)
		button.TextScaled = true
		button.Font = Enum.Font.GothamBold
		button.Text = Localization.Translate(key)
		button.Parent = radial
		button.MouseButton1Click:Connect(function()
			quickChatRemote:FireServer({ type = "QuickPhrase", key = key })
			radial.Visible = false
		end)
		table.insert(buttons, button)
	end
end

Localization.OnLocaleChanged(createButtons)
createButtons()

local open = false

local function toggleMenu(value: boolean)
	open = value
	radial.Visible = value
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.T or input.KeyCode == Enum.KeyCode.ButtonX then
		toggleMenu(true)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.T or input.KeyCode == Enum.KeyCode.ButtonX then
		toggleMenu(false)
	end
end)

quickChatRemote.OnClientEvent:Connect(function(payload)
	if payload.type == "VoiceHint" then
		local hint = Instance.new("TextLabel")
		hint.BackgroundTransparency = 0.2
		hint.BackgroundColor3 = Color3.fromRGB(32, 46, 58)
		hint.TextColor3 = Color3.new(1, 1, 1)
		hint.Font = Enum.Font.GothamBold
		hint.TextScaled = true
		hint.Size = UDim2.new(0.5, 0, 0.06, 0)
		hint.Position = UDim2.new(0.25, 0, 0.15, 0)
		hint.Text = Localization.Translate(payload.messageKey)
		hint.Parent = gui
		task.delay(2.5, function()
			hint:Destroy()
		end)
	end
end)
