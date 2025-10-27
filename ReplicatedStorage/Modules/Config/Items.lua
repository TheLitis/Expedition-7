--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Logger = require(ReplicatedStorage.Modules.Utils.Logger)
local log = Logger.forTag("ItemsConfig")

export type ItemSlot = "Hands" | "Tool" | "Utility"

export type ItemConfig = {
	name: string,
	slot: ItemSlot,
	noiseOnDrop: number,
	weight: number,
	useTime: number,
	description: string,
	heatBonus: number?,
	duration: number?,
	maxStack: number?,
	unique: boolean?,
}

local Items: { [string]: ItemConfig } = {
	FuelCan = {
		name = "FuelCan",
		slot = "Utility",
		noiseOnDrop = 35,
		weight = 2.0,
		useTime = 1.8,
		description = "Канистра топлива для генераторов и обогревателей.",
		maxStack = 1,
	},
	Fuse = {
		name = "Fuse",
		slot = "Utility",
		noiseOnDrop = 10,
		weight = 0.4,
		useTime = 1,
		description = "Предохранитель для щитка в миссиях на восстановление питания.",
		maxStack = 2,
	},
	Beacon = {
		name = "Beacon",
		slot = "Tool",
		noiseOnDrop = 12,
		weight = 0.8,
		useTime = 1.2,
		description = "Тактический маяк: освещает и подаёт тепловой сигнал.",
		duration = 120,
	},
	Rope = {
		name = "Rope",
		slot = "Tool",
		noiseOnDrop = 6,
		weight = 0.6,
		useTime = 0.4,
		description = "Страховочный трос для группы. Помогает в пурге.",
		duration = 45,
		unique = true,
	},
	Decoy = {
		name = "Decoy",
		slot = "Utility",
		noiseOnDrop = 28,
		weight = 0.9,
		useTime = 0.8,
		description = "Шумовая приманка, пульсирует каждые 3 секунды.",
		duration = 20,
	},
	ThermoPack = {
		name = "ThermoPack",
		slot = "Utility",
		noiseOnDrop = 4,
		weight = 0.3,
		useTime = 0.5,
		description = "Экстренный нагрев: восстанавливает +18 температуры.",
		heatBonus = 18,
	},
	Flare = {
		name = "Flare",
		slot = "Tool",
		noiseOnDrop = 14,
		weight = 0.8,
		useTime = 0.6,
		description = "Фальшфайер: освещение и контроль Светофоба.",
		duration = 60,
	},
	GuideWire = {
		name = "GuideWire",
		slot = "Tool",
		noiseOnDrop = 5,
		weight = 1.0,
		useTime = 0.9,
		description = "Маркер маршрута с подсветкой и верёвочной линией.",
		duration = 150,
		unique = true,
	},
	SensorPing = {
		name = "SensorPing",
		slot = "Utility",
		noiseOnDrop = 5,
		weight = 0.6,
		useTime = 0.2,
		description = "Сканер: кратковременная подсветка источников шума.",
		duration = 10,
	},
	HeatCore = {
		name = "HeatCore",
		slot = "Tool",
		noiseOnDrop = 18,
		weight = 1.2,
		useTime = 1.3,
		description = "Переносной теплогенератор. Агрит Thermophage.",
		duration = 45,
	},
}

local function validate(config: ItemConfig, key: string)
	assert(config.name ~= nil, ("Item %s missing name"):format(key))
	assert(config.slot ~= nil, ("Item %s missing slot"):format(key))
	assert(type(config.noiseOnDrop) == "number", ("Item %s needs numeric noiseOnDrop"):format(key))
	assert(config.noiseOnDrop >= 0, ("Item %s noiseOnDrop must be >= 0"):format(key))
	assert(type(config.weight) == "number" and config.weight >= 0, ("Item %s weight >= 0"):format(key))
	assert(type(config.useTime) == "number" and config.useTime >= 0, ("Item %s useTime >= 0"):format(key))
	assert(type(config.description) == "string", ("Item %s description required"):format(key))
	if config.heatBonus then
		assert(config.heatBonus >= 0, ("Item %s heatBonus must be >= 0"):format(key))
	end
end

for key, value in pairs(Items) do
	local ok, err = pcall(validate, value, key)
	if not ok then
		log.error("Validation failed", err)
	end
end

return table.freeze(Items)
