--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StormConfig = require(ReplicatedStorage.Modules.Config.Storm)
local Director = require(ReplicatedStorage.Modules.Config.Director)

export type MissionConfig = {
	id: number,
	title: string,
	description: string,
	goals: { string },
	modules: { string },
	mutators: { [string]: any },
	enemyWeights: { [string]: number },
	director: {
		noiseBudget: number,
		calming: number,
		pressure: number,
		hunt: number,
	},
	failSafe: { string },
	checkpointsSec: { number },
	checkpoints: { { time: number, description: string, position: Vector3 } },
	lootTable: { [string]: number },
	playableArea: {
		shape: "cylinder",
		center: Vector3,
		radius: number,
		height: number,
	},
	storm: StormConfig.StormConfig | StormConfig.PartialStormConfig,
	startWeather: string,
}

local function cylinder(center: Vector3, radius: number, height: number)
	return table.freeze({
		shape = "cylinder",
		center = center,
		radius = radius,
		height = height,
	})
end

local function mergeStorm(defaultConfig: StormConfig.StormConfig, override: StormConfig.PartialStormConfig?)
	if not override then
		return defaultConfig
	end
	local merged = {}
	for key, value in pairs(defaultConfig) do
		merged[key] = value
	end
	for key, value in pairs(override) do
		merged[key] = value
	end
	return merged
end

local defaultDirector = Director

local Levels: { [number]: MissionConfig } = {}

local function addMission(mission: MissionConfig)
	Levels[mission.id] = table.freeze(mission)
end

addMission({
	id = 0,
	title = "Пробуждение",
	description = "Первый выход. Заправьте генератор, установите маяки и вернитесь в безопасную зону.",
	goals = { "Зажечь основной генератор", "Установить 2 маяка", "Вернуться в безопасную зону" },
	modules = { "Generator_Basic", "BeaconPair_A", "SupplyCache_M" },
	mutators = { weather = "Calm", wind = 0.25, visibility = 0.8 },
	enemyWeights = { Listener = 0.5, Photophobe = 0.25, Thermophage = 0.25 },
	director = {
		noiseBudget = 80,
		calming = 18,
		pressure = 45,
		hunt = 70,
	},
	failSafe = { "AutoSensorPing" },
	checkpointsSec = { 120, 360 },
	checkpoints = {
		{ time = 120, description = "Генератор активирован", position = Vector3.new(12, 0, -24) },
		{ time = 360, description = "Маяки развернуты", position = Vector3.new(-48, 0, 60) },
	},
	lootTable = {
		FuelCan = 0.25,
		Fuse = 0.25,
		ThermoPack = 0.2,
		Flare = 0.1,
		Beacon = 0.2,
	},
	playableArea = cylinder(Vector3.new(), 120, 100),
	storm = mergeStorm(StormConfig.default, StormConfig.missionOverrides[0]),
	startWeather = "Calm",
})

addMission({
	id = 1,
	title = "Голоса в тумане",
	description = "Разверните ретранслятор и удерживайте связь сквозь пургу.",
	goals = { "Найти ретранслятор", "Перенастроить частоту", "Удержать сигнал 45 секунд" },
	modules = { "RelayTower_L", "CableRun_S", "SignalHold_M" },
	mutators = { weather = "Whiteout", wind = 0.6, visibility = 0.3 },
	enemyWeights = { Listener = 0.6, Photophobe = 0.15, Thermophage = 0.25 },
	director = {
		noiseBudget = 85,
		calming = 16,
		pressure = 48,
		hunt = 72,
	},
	failSafe = { "ExtraBeacon" },
	checkpointsSec = { 210, 420 },
	checkpoints = {
		{ time = 210, description = "Ретранслятор найден", position = Vector3.new(-80, 0, -12) },
	},
	lootTable = { FuelCan = 0.2, Fuse = 0.2, Beacon = 0.2, Flare = 0.2, ThermoPack = 0.2 },
	playableArea = cylinder(Vector3.new(), 140, 120),
	storm = mergeStorm(StormConfig.default, StormConfig.missionOverrides[1]),
	startWeather = "Whiteout",
})

addMission({
	id = 2,
	title = "Эхо генераторов",
	description = "Синхронизируйте два дизеля и сбросьте ЭМ-помехи.",
	goals = { "Заправить дизели", "Синхронизировать обороты", "Сбросить помехи" },
	modules = { "FuelRun_L", "EngineSync_M", "BreakerReset_S" },
	mutators = { weather = "EM_Storm", wind = 0.5, visibility = 0.6 },
	enemyWeights = { Listener = 0.5, Photophobe = 0.2, Thermophage = 0.3 },
	director = {
		noiseBudget = 90,
		calming = 20,
		pressure = 55,
		hunt = 80,
	},
	failSafe = { "AutoFuseDrop" },
	checkpointsSec = { 240, 420 },
	checkpoints = {
		{ time = 240, description = "Дизели на линии", position = Vector3.new(60, 0, -48) },
	},
	lootTable = { FuelCan = 0.3, Fuse = 0.25, Beacon = 0.15, ThermoPack = 0.2, Flare = 0.1 },
	playableArea = cylinder(Vector3.new(), 150, 120),
	storm = StormConfig.default,
	startWeather = "EM_Storm",
})

addMission({
	id = 3,
	title = "Полярная шахта",
	description = "Спуститесь в шахту и восстановите лифтовой узел.",
	goals = { "Очистить шахту", "Перезапустить лифт", "Эвакуироваться наверх" },
	modules = { "MineAccess_L", "LiftRepair_M", "EvacHold_S" },
	mutators = { weather = "Whiteout", wind = 0.7, visibility = 0.4 },
	enemyWeights = { Listener = 0.55, Photophobe = 0.2, Thermophage = 0.25 },
	director = {
		noiseBudget = 95,
		calming = 22,
		pressure = 58,
		hunt = 82,
	},
	failSafe = { "ReserveHeatCore" },
	checkpointsSec = { 210, 480 },
	checkpoints = {
		{ time = 210, description = "Шахта очищена", position = Vector3.new(-90, -8, 30) },
	},
	lootTable = { FuelCan = 0.22, Fuse = 0.2, ThermoPack = 0.25, Flare = 0.13, GuideWire = 0.2 },
	playableArea = cylinder(Vector3.new(0, -4, 0), 150, 140),
	storm = StormConfig.default,
	startWeather = "Whiteout",
})

addMission({
	id = 4,
	title = "Связь",
	description = "Включите распределитель, откалибруйте антенну и удержите мощность.",
	goals = { "Включить распределитель", "Откалибровать антенну", "Удержать мощность 60 секунд" },
	modules = { "Switchboard_M", "AntennaSync_L", "CableCrawl_S" },
	mutators = { weather = "EM_Storm", wind = 0.6, visibility = 0.7 },
	enemyWeights = { Listener = 0.7, Thermophage = 0.3 },
	director = {
		noiseBudget = 80,
		calming = 30,
		pressure = 60,
		hunt = 90,
	},
	failSafe = { "SpotlightPulse", "AutoHuntDrop" },
	checkpointsSec = { 150, 420 },
	checkpoints = {
		{ time = 150, description = "Распределитель включён", position = Vector3.new(-60, 0, 45) },
		{ time = 420, description = "Антенна синхронизирована", position = Vector3.new(88, 0, -36) },
	},
	lootTable = { battery = 0.35, fuse = 0.25, flare = 0.2, thermo = 0.2 },
	playableArea = cylinder(Vector3.new(), 140, 120),
	storm = mergeStorm(StormConfig.default, StormConfig.missionOverrides[4]),
	startWeather = "EM_Storm",
})

addMission({
	id = 5,
	title = "Конвой снабжения",
	description = "Сопроводите конвой к базе и защитите груз в пурге.",
	goals = { "Подготовить конвой", "Защитить во время движения", "Доставить груз" },
	modules = { "ConvoyEscort_L", "BridgeFix_M", "DepotUnload_S" },
	mutators = { weather = "Whiteout", wind = 0.8, visibility = 0.25 },
	enemyWeights = { Listener = 0.5, Photophobe = 0.35, Thermophage = 0.15 },
	director = {
		noiseBudget = 95,
		calming = 28,
		pressure = 62,
		hunt = 90,
	},
	failSafe = { "AutoFlareDrop" },
	checkpointsSec = { 240, 480 },
	checkpoints = {
		{ time = 240, description = "Конвой на марше", position = Vector3.new(150, 0, -90) },
	},
	lootTable = { FuelCan = 0.25, Beacon = 0.25, ThermoPack = 0.2, HeatCore = 0.15, Flare = 0.15 },
	playableArea = cylinder(Vector3.new(), 180, 120),
	storm = StormConfig.default,
	startWeather = "Whiteout",
})

addMission({
	id = 6,
	title = "Ледяной архив",
	description = "Извлеките данные из архивного блока и разморозьте двери.",
	goals = { "Найти архив", "Растопить двери", "Скопировать журналы" },
	modules = { "IceArchive_M", "HeatSpool_S", "DataCopy_S" },
	mutators = { weather = "Calm", wind = 0.3, visibility = 0.8 },
	enemyWeights = { Listener = 0.45, Photophobe = 0.3, Thermophage = 0.25 },
	director = {
		noiseBudget = 88,
		calming = 24,
		pressure = 60,
		hunt = 86,
	},
	failSafe = { "ArchiveTempBoost" },
	checkpointsSec = { 210, 390 },
	checkpoints = {
		{ time = 210, description = "Двери проломлены", position = Vector3.new(-120, 0, 80) },
	},
	lootTable = { ThermoPack = 0.3, Beacon = 0.2, GuideWire = 0.15, FuelCan = 0.2, SensorPing = 0.15 },
	playableArea = cylinder(Vector3.new(), 160, 110),
	storm = StormConfig.default,
	startWeather = "Calm",
})

addMission({
	id = 7,
	title = "Резонанс",
	description = "Нейтрализуйте резонансную бурю, активируя маяки по порядку.",
	goals = { "Активировать маяк A", "Активировать маяк B", "Запустить синхронизатор" },
	modules = { "BeaconSync_L", "CablePuzzle_S", "ResonanceCore_M" },
	mutators = { weather = "EM_Storm", wind = 0.65, visibility = 0.55 },
	enemyWeights = { Listener = 0.4, Photophobe = 0.3, Thermophage = 0.3 },
	director = {
		noiseBudget = 92,
		calming = 24,
		pressure = 62,
		hunt = 88,
	},
	failSafe = { "AutoGuideWire" },
	checkpointsSec = { 200, 420 },
	checkpoints = {
		{ time = 200, description = "Маяк A активирован", position = Vector3.new(64, 0, -140) },
	},
	lootTable = { Beacon = 0.25, GuideWire = 0.2, ThermoPack = 0.2, Flare = 0.15, Decoy = 0.2 },
	playableArea = cylinder(Vector3.new(), 170, 120),
	storm = mergeStorm(StormConfig.default, StormConfig.missionOverrides[7]),
	startWeather = "EM_Storm",
})

addMission({
	id = 8,
	title = "Лабиринт льдов",
	description = "Пройдите ледовый каньон, отмечайте путь и спасайте отставших.",
	goals = { "Отметить 4 контрольных точки", "Найти потерянную группу", "Вывести всех на базу" },
	modules = { "CanyonTraverse_L", "WarmZoneDeploy_M", "RescueEscort_S" },
	mutators = { weather = "Whiteout", wind = 0.75, visibility = 0.3 },
	enemyWeights = { Listener = 0.45, Photophobe = 0.35, Thermophage = 0.2 },
	director = {
		noiseBudget = 100,
		calming = 25,
		pressure = 65,
		hunt = 92,
	},
	failSafe = { "AutoPingLost" },
	checkpointsSec = { 240, 520 },
	checkpoints = {
		{ time = 240, description = "Каньон пройден", position = Vector3.new(200, 0, 120) },
	},
	lootTable = { GuideWire = 0.25, ThermoPack = 0.25, Beacon = 0.2, Flare = 0.15, SensorPing = 0.15 },
	playableArea = cylinder(Vector3.new(), 200, 130),
	storm = StormConfig.default,
	startWeather = "Whiteout",
})

addMission({
	id = 9,
	title = "Тепловой шторм",
	description = "Защитите тепловой купол станции в пик бури.",
	goals = { "Запустить купол", "Отразить три волны врагов", "Поддерживать мощность" },
	modules = { "DomeStart_M", "DefenseWaves_L", "PowerBalance_S" },
	mutators = { weather = "Whiteout", wind = 0.85, visibility = 0.25 },
	enemyWeights = { Listener = 0.35, Photophobe = 0.35, Thermophage = 0.3 },
	director = {
		noiseBudget = 110,
		calming = 25,
		pressure = 70,
		hunt = 95,
	},
	failSafe = { "AutoHeatCoreDrop" },
	checkpointsSec = { 240, 540 },
	checkpoints = {
		{ time = 240, description = "Волна 1 отражена", position = Vector3.new(-180, 0, 40) },
	},
	lootTable = { HeatCore = 0.25, ThermoPack = 0.25, Beacon = 0.2, Flare = 0.15, Decoy = 0.15 },
	playableArea = cylinder(Vector3.new(), 210, 140),
	storm = mergeStorm(StormConfig.default, StormConfig.missionOverrides[9]),
	startWeather = "Whiteout",
})

addMission({
	id = 10,
	title = "Полярная гробница",
	description = "Исследуйте заброшенную станцию и отключите заражённый реактор.",
	goals = { "Проникнуть в гробницу", "Отключить реактор", "Эвакуироваться за 120 секунд" },
	modules = { "TombAccess_L", "ReactorDisable_M", "TimedEscape_S" },
	mutators = { weather = "EM_Storm", wind = 0.8, visibility = 0.4 },
	enemyWeights = { Listener = 0.3, Photophobe = 0.4, Thermophage = 0.3 },
	director = {
		noiseBudget = 112,
		calming = 30,
		pressure = 70,
		hunt = 96,
	},
	failSafe = { "AutoSeizureSafe" },
	checkpointsSec = { 300, 540 },
	checkpoints = {
		{ time = 300, description = "Реактор отключён", position = Vector3.new(220, -6, -80) },
	},
	lootTable = { HeatCore = 0.3, ThermoPack = 0.25, SensorPing = 0.2, Flare = 0.15, Decoy = 0.1 },
	playableArea = cylinder(Vector3.new(0, -4, 0), 220, 150),
	storm = StormConfig.default,
	startWeather = "EM_Storm",
})

addMission({
	id = 11,
	title = "Последний рубеж",
	description = "Финальная оборона станции. Переживите сверхбурю и эвакуируйтесь.",
	goals = { "Активировать эвакуатор", "Пережить шторм", "Сесть в эвакуационный корабль" },
	modules = { "EvacPrep_L", "UltraStormHold_L", "FinalEscape_M" },
	mutators = { weather = "Whiteout", wind = 0.9, visibility = 0.2 },
	enemyWeights = { Listener = 0.4, Photophobe = 0.3, Thermophage = 0.3 },
	director = {
		noiseBudget = 120,
		calming = 32,
		pressure = 75,
		hunt = 100,
	},
	failSafe = { "AutoRevive", "StormIntensityClamp" },
	checkpointsSec = { 240, 600 },
	checkpoints = {
		{ time = 240, description = "Эвакуатор заряжен", position = Vector3.new(260, 0, 0) },
		{ time = 600, description = "Шторм спадает", position = Vector3.new(0, 0, 0) },
	},
	lootTable = { HeatCore = 0.35, ThermoPack = 0.25, Beacon = 0.15, Decoy = 0.15, Flare = 0.1 },
	playableArea = cylinder(Vector3.new(), 240, 150),
	storm = mergeStorm(StormConfig.default, StormConfig.missionOverrides[11]),
	startWeather = "Whiteout",
})

return table.freeze(Levels)
