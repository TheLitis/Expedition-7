--!strict

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Remotes)

local localPlayer = Players.LocalPlayer
local settingsRemote = Remotes.WaitForFunction("Settings")
local quickChatRemote = Remotes.WaitForEvent("QuickChat")

local bindings: { [string]: { Enum.KeyCode | Enum.UserInputType } } = {}

local function bind(actionName: string, inputs: { Enum.KeyCode | Enum.UserInputType }, handler: (string, Enum.UserInputState, InputObject) -> Enum.ContextActionResult)
	if bindings[actionName] then
		ContextActionService:UnbindAction(actionName)
	end
	ContextActionService:BindAction(actionName, handler, false, table.unpack(inputs))
	bindings[actionName] = inputs
end

local function handlePing(_: string, state: Enum.UserInputState)
	if state == Enum.UserInputState.Begin then
		quickChatRemote:FireServer({ type = "Ping" })
	end
	return Enum.ContextActionResult.Sink
end

local function handleInteract(_: string, state: Enum.UserInputState)
	if state == Enum.UserInputState.Begin then
		quickChatRemote:FireServer({ type = "Interact" })
	end
	return Enum.ContextActionResult.Sink
end

local function handleFlashlight(_: string, state: Enum.UserInputState)
	if state == Enum.UserInputState.Begin then
		quickChatRemote:FireServer({ type = "FlashlightToggle" })
	end
	return Enum.ContextActionResult.Sink
end

local function handleSprint(_: string, state: Enum.UserInputState)
	if state == Enum.UserInputState.Begin then
		localPlayer:SetAttribute("Sprinting", true)
	elseif state == Enum.UserInputState.End then
		localPlayer:SetAttribute("Sprinting", false)
	end
	return Enum.ContextActionResult.Sink
end

local function applyBindings()
	local settings = settingsRemote:InvokeServer({ type = "Get" })
	local keybinds = settings.keybinds
	bind("ActionPing", { keybinds.ActionPing, Enum.KeyCode.ButtonL1, Enum.KeyCode.ButtonLB }, handlePing)
	bind("ActionFlashlight", { keybinds.ActionFlashlight, Enum.KeyCode.ButtonR1, Enum.KeyCode.ButtonRB }, handleFlashlight)
	bind("ActionInteract", { keybinds.ActionInteract, Enum.KeyCode.ButtonA }, handleInteract)
	bind("ActionSprint", { keybinds.ActionSprint, Enum.KeyCode.ButtonL2, Enum.KeyCode.ButtonLT }, handleSprint)
end

applyBindings()

localPlayer:GetAttributeChangedSignal("SettingsUpdated"):Connect(function()
	applyBindings()
end)
