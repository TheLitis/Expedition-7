--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Logger = require(ReplicatedStorage.Modules.Utils.Logger)

local LootService = {}
local dependencies: any
local log = Logger.forTag("LootService")

local containers: { Model } = {}

local function clearContainers()
	for _, container in ipairs(containers) do
		if container and container.Parent then
			container:Destroy()
		end
	end
	table.clear(containers)
end

local function choose(lootTable)
	local totalWeight = 0
	for _, entry in ipairs(lootTable) do
		totalWeight += entry.weight
	end
	local roll = math.random() * totalWeight
	for _, entry in ipairs(lootTable) do
		roll -= entry.weight
		if roll <= 0 then
			return entry.item
		end
	end
	return lootTable[#lootTable].item
end

local function createContainer(position: Vector3, lootTableName: string)
	local lootTable = dependencies.Config.Economy.LootTables[lootTableName]
	if not lootTable then
		return
	end
	local model = Instance.new("Model")
	model.Name = "LootContainer"

	local base = Instance.new("Part")
	base.Name = "ContainerBase"
	base.Anchored = true
	base.CanCollide = true
	base.Size = Vector3.new(4, 2, 4)
	base.Color = Color3.fromRGB(110, 120, 130)
	base.Material = Enum.Material.Metal
	base.Position = position
	base.Parent = model

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "LootPrompt"
	prompt.ActionText = "Search"
	prompt.HoldDuration = 1.5
	prompt.MaxActivationDistance = 12
	prompt.Parent = base

	local claimed = false
	prompt.Triggered:Connect(function(player: Player)
		if claimed then
			return
		end
		claimed = true
		local item = choose(lootTable)
		dependencies.Services.SaveService.AddInventory(player, item, 1)
		dependencies.Services.Analytics.Track("LootClaim", { player = player.UserId, item = item })
		model:Destroy()
	end)

	model.Parent = workspace
	table.insert(containers, model)
end

local function spawnLoot(mission)
	clearContainers()
	if mission.checkpoints then
		for _, checkpoint in ipairs(mission.checkpoints) do
			createContainer(checkpoint.position + Vector3.new(math.random(-6, 6), 0, math.random(-6, 6)), "Common")
		end
	end
end

function LootService.Init(dep: any)
	dependencies = dep
end

function LootService.Start()
	-- no-op
end

function LootService.ApplyMission(mission)
	spawnLoot(mission)
	log.info("Loot containers spawned", mission.id)
end

return LootService
