--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Logger = require(ReplicatedStorage.Modules.Utils.Logger)
local log = Logger.forTag("EnemiesConfig")

export type EnemyArchetype = {
	name: string,
	speed: number,
	hearRadius: number?,
	visionRadius: number?,
	lightSensitivity: number?,
	heatAffinity: number?,
	huntDuration: { number, number },
	rageMultiplier: number?,
	description: string,
}

local Enemies: { [string]: EnemyArchetype } = {
	Listener = {
		name = "Listener",
		speed = 6,
		hearRadius = 60,
		visionRadius = 18,
		lightSensitivity = 0.2,
		heatAffinity = 0.1,
		huntDuration = { 25, 40 },
		rageMultiplier = 1.2,
		description = "Слухач охотится на шум и реагирует на приманки.",
	},
	Photophobe = {
		name = "Photophobe",
		speed = 5,
		hearRadius = 25,
		visionRadius = 24,
		lightSensitivity = 0.6,
		heatAffinity = 0.0,
		huntDuration = { 18, 32 },
		rageMultiplier = 1.35,
		description = "Светофоб боится яркого света, но в темноте впадает в ярость.",
	},
	Thermophage = {
		name = "Thermophage",
		speed = 5.5,
		hearRadius = 20,
		visionRadius = 16,
		lightSensitivity = 0.1,
		heatAffinity = 1.2,
		huntDuration = { 30, 45 },
		rageMultiplier = 1.15,
		description = "Теплоед притягивается к источникам тепла и пытается их поглотить.",
	},
}

local function validate(archetype: EnemyArchetype, key: string)
	assert(archetype.speed > 0, ("%s speed must be > 0"):format(key))
	assert(archetype.huntDuration and #archetype.huntDuration == 2, ("%s needs hunt duration range"):format(key))
	assert(type(archetype.description) == "string", ("%s description required"):format(key))
end

for key, data in pairs(Enemies) do
	local ok, err = pcall(validate, data, key)
	if not ok then
		log.error("Enemy validation failed", err)
	end
end

return table.freeze(Enemies)
