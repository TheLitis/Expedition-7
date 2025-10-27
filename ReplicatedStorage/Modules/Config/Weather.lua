--!strict

export type WeatherProfile = {
	name: string,
	wind: number,
	visibility: number,
	heatLossMultiplier: number,
	emNoise: number?,
	description: string,
}

local Weather: { [string]: WeatherProfile } = {
	Calm = {
		name = "Calm",
		wind = 0.2,
		visibility = 0.9,
		heatLossMultiplier = 1,
		description = "Тихая ночь. Минимальные потери тепла и высокая видимость.",
	},
	Whiteout = {
		name = "Whiteout",
		wind = 0.7,
		visibility = 0.35,
		heatLossMultiplier = 1.4,
		description = "Белая мгла. Ветер и пурга сильно ограничивают обзор.",
	},
	EM_Storm = {
		name = "EM_Storm",
		wind = 0.4,
		visibility = 0.7,
		heatLossMultiplier = 1.1,
		emNoise = 12,
		description = "Электромагнитная буря. Техника дает сбои, шумы усиливаются.",
	},
}

return table.freeze(Weather)
