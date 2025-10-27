--!strict

export type CurrencyConfig = {
	name: string,
	displayName: string,
	icon: string,
}

export type Price = {
	currency: string,
	amount: number,
}

export type StoreEntry = {
	id: string,
	category: string,
	name: string,
	description: string,
	price: Price,
	limitPerWeek: number?,
}

local Currencies: { [string]: CurrencyConfig } = {
	Soft = { name = "Soft", displayName = "Жетоны", icon = "rbxassetid://1234567" },
	Hard = { name = "Hard", displayName = "Синяя стужа", icon = "rbxassetid://1234568" },
}

local Store: { [string]: StoreEntry } = {
	coat_arctic = {
		id = "coat_arctic",
		category = "Cosmetic",
		name = "Парка «Ледяной лист»",
		description = "Тёплая парка с отражателями.",
		price = { currency = "Soft", amount = 1200 },
	},
	mask_echo = {
		id = "mask_echo",
		category = "Cosmetic",
		name = "Маска «Эхо»",
		description = "Тактическая маска с подсветкой.",
		price = { currency = "Hard", amount = 400 },
	},
	flare_beam = {
		id = "flare_beam",
		category = "Utility",
		name = "Луч пинга «Север»",
		description = "Скин для пингов, заметный даже в пурге.",
		price = { currency = "Soft", amount = 800 },
	},
	season_pass = {
		id = "season_pass",
		category = "Pass",
		name = "Сезонный пропуск «Экспедиция»",
		description = "12 недель задач и эксклюзивные косметики.",
		price = { currency = "Hard", amount = 1200 },
		limitPerWeek = 1,
	},
	revive_token = {
		id = "revive_token",
		category = "Utility",
		name = "Дополнительный revive",
		description = "Однократный revive (1 бесплатный + 1 платный).",
		price = { currency = "Hard", amount = 250 },
		limitPerWeek = 1,
	},
}

local LootTables = {
	Common = {
		{ item = "FuelCan", weight = 40 },
		{ item = "Fuse", weight = 30 },
		{ item = "ThermoPack", weight = 20 },
		{ item = "Flare", weight = 10 },
	},
	Rare = {
		{ item = "Beacon", weight = 35 },
		{ item = "GuideWire", weight = 25 },
		{ item = "SensorPing", weight = 20 },
		{ item = "HeatCore", weight = 20 },
	},
	Event = {
		{ item = "Decoy", weight = 30 },
		{ item = "Flare", weight = 30 },
		{ item = "HeatCore", weight = 40 },
	},
}

return table.freeze({
	Currencies = table.freeze(Currencies),
	Store = table.freeze(Store),
	LootTables = table.freeze(LootTables),
})
