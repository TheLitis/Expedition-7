--!strict

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local folder = ReplicatedStorage:FindFirstChild("Remotes") :: Folder
if not folder then
	local newFolder = Instance.new("Folder")
	newFolder.Name = "Remotes"
	newFolder.Parent = ReplicatedStorage
	folder = newFolder
end

export type RemoteKind = "RemoteEvent" | "RemoteFunction"

local REMOTE_TEMPLATE: { [string]: RemoteKind } = {
	StormFX = "RemoteEvent",
	Heat = "RemoteEvent",
	Noise = "RemoteEvent",
	QuickChat = "RemoteEvent",
	Analytics = "RemoteEvent",
	Store = "RemoteFunction",
	Settings = "RemoteFunction",
	Mission = "RemoteEvent",
}

local cache: { [string]: RemoteEvent | RemoteFunction } = {}

local function ensureRemote(name: string, className: RemoteKind): RemoteEvent | RemoteFunction
	local existing = folder:FindFirstChild(name)
	if existing then
		cache[name] = existing :: RemoteEvent | RemoteFunction
		return existing :: RemoteEvent | RemoteFunction
	end
	if not RunService:IsServer() then
		local child = folder:WaitForChild(name)
		cache[name] = child :: RemoteEvent | RemoteFunction
		return child :: RemoteEvent | RemoteFunction
	end
	local instance = Instance.new(className)
	instance.Name = name
	instance.Parent = folder
	cache[name] = instance
	return instance
end

for remoteName, className in pairs(REMOTE_TEMPLATE) do
	ensureRemote(remoteName, className)
end

local RemoteRegistry = {}

function RemoteRegistry.Get(name: string): RemoteEvent | RemoteFunction
	local existing = cache[name]
	if existing then
		return existing
	end
	local template = REMOTE_TEMPLATE[name]
	if template then
		return ensureRemote(name, template)
	end
	local child = folder:WaitForChild(name)
	cache[name] = child :: RemoteEvent | RemoteFunction
	return child :: RemoteEvent | RemoteFunction
end

function RemoteRegistry.WaitForEvent(name: string): RemoteEvent
	local remote = RemoteRegistry.Get(name)
	if not remote:IsA("RemoteEvent") then
		error(("[Remotes] %s is not a RemoteEvent"):format(name))
	end
	return remote
end

function RemoteRegistry.WaitForFunction(name: string): RemoteFunction
	local remote = RemoteRegistry.Get(name)
	if not remote:IsA("RemoteFunction") then
		error(("[Remotes] %s is not a RemoteFunction"):format(name))
	end
	return remote
end

return RemoteRegistry
