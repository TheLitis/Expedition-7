--!strict

export type QualityProfile = {
	name: string,
	maxParticles: number,
	maxSounds: number,
	enableShadows: boolean,
	postFX: boolean,
	snowFX: boolean,
	vignette: boolean,
	motionBlur: boolean,
	maxEnemies: number,
}

local Profiles: { [string]: QualityProfile } = {
	MobileLow = {
		name = "MobileLow",
		maxParticles = 150,
		maxSounds = 6,
		enableShadows = false,
		postFX = false,
		snowFX = false,
		vignette = true,
		motionBlur = false,
		maxEnemies = 4,
	},
	MobileHigh = {
		name = "MobileHigh",
		maxParticles = 250,
		maxSounds = 8,
		enableShadows = false,
		postFX = true,
		snowFX = true,
		vignette = true,
		motionBlur = false,
		maxEnemies = 5,
	},
	Console = {
		name = "Console",
		maxParticles = 350,
		maxSounds = 10,
		enableShadows = true,
		postFX = true,
		snowFX = true,
		vignette = true,
		motionBlur = false,
		maxEnemies = 6,
	},
	PC = {
		name = "PC",
		maxParticles = 500,
		maxSounds = 12,
		enableShadows = true,
		postFX = true,
		snowFX = true,
		vignette = true,
		motionBlur = true,
		maxEnemies = 6,
	},
}

return table.freeze(Profiles)
