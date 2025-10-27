--!strict

export type DirectorConfig = {
	noiseBudget: number,
	thresholds: {
		calmingNoise: number,
		pressureNoise: number,
		huntNoise: number,
		cooldown: number,
	},
	decayPerSecond: number,
	huntDuration: { number, number },
	adaptation: {
		failuresForAssist: number,
		noiseBudgetPenalty: number,
		extraLootChance: number,
	},
	spawn: {
		maxSimultaneous: number,
		minDelay: number,
		maxDelay: number,
		weightListener: number,
		weightPhotophobe: number,
		weightThermophage: number,
	},
}

local Director: DirectorConfig = {
	noiseBudget = 100,
	thresholds = {
		calmingNoise = 20,
		pressureNoise = 55,
		huntNoise = 80,
		cooldown = 25,
	},
	decayPerSecond = 6,
	huntDuration = { 35, 55 },
	adaptation = {
		failuresForAssist = 2,
		noiseBudgetPenalty = 12,
		extraLootChance = 0.2,
	},
	spawn = {
		maxSimultaneous = 6,
		minDelay = 20,
		maxDelay = 50,
		weightListener = 0.5,
		weightPhotophobe = 0.3,
		weightThermophage = 0.2,
	},
}

return table.freeze(Director)
