--!strict

export type StormFXConfig = {
	vignette: number,
	blur: number,
	snowRate: number,
	windGain: number,
	lowpass: number?,
}

export type StormConfig = {
	enabled: boolean,
	grace: number,
	baseDPS: number,
	falloffRadius: number,
	exp: number,
	tempMult: number,
	fx: StormFXConfig,
	sfx: { lowpass: number },
}

export type PartialStormConfig = {
	enabled: boolean?,
	grace: number?,
	baseDPS: number?,
	falloffRadius: number?,
	exp: number?,
	tempMult: number?,
	fx: StormFXConfig?,
	sfx: { lowpass: number }?,
}

local defaultConfig: StormConfig = {
	enabled = true,
	grace = 2,
	baseDPS = 6,
	falloffRadius = 35,
	exp = 1.6,
	tempMult = 1.8,
	fx = {
		vignette = 0.45,
		blur = 12,
		snowRate = 1.0,
		windGain = 1.1,
		lowpass = 0.6,
	},
	sfx = {
		lowpass = 0.6,
	},
}

local missionOverrides: { [number]: PartialStormConfig } = {
	[0] = { baseDPS = 4, grace = 2.5, falloffRadius = 28, tempMult = 1.5, fx = { vignette = 0.35, blur = 9, snowRate = 0.7, windGain = 0.9, lowpass = 0.6 }, sfx = { lowpass = 0.65 } },
	[1] = { baseDPS = 5, grace = 2.2, falloffRadius = 32 },
	[4] = { baseDPS = 6, grace = 2.0, falloffRadius = 35, exp = 1.6 },
	[7] = { baseDPS = 6.5, grace = 1.8, falloffRadius = 36, exp = 1.7 },
	[9] = { baseDPS = 7, grace = 1.5, falloffRadius = 38, exp = 1.8 },
	[11] = { baseDPS = 7.5, grace = 1.3, falloffRadius = 40, exp = 1.85, tempMult = 2.2 },
}

local Storm = {
	default = table.freeze(defaultConfig),
	missionOverrides = table.freeze(missionOverrides),
}

return Storm
