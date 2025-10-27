--!strict

export type ThermoState = {
	bodyTemp: number,
	externalCooling: number,
	externalHeating: number,
	lastUpdate: number,
}

export type Exposure = {
	id: string,
	heatDelta: number,
	duration: number?,
	startedAt: number,
}

local Thermo = {}

function Thermo.newState(initial: number?): ThermoState
	return {
		bodyTemp = math.clamp(initial or 70, 0, 100),
		externalCooling = 0,
		externalHeating = 0,
		lastUpdate = os.clock(),
	}
end

function Thermo.addHeat(state: ThermoState, amount: number)
	state.externalHeating += math.max(0, amount)
end

function Thermo.addCooling(state: ThermoState, amount: number)
	state.externalCooling += math.max(0, amount)
end

function Thermo.update(state: ThermoState, dt: number, ambientLoss: number, exposures: { Exposure }, tempMult: number?): number
	local cooling = ambientLoss + state.externalCooling
	local heating = state.externalHeating
	for _, exposure in ipairs(exposures) do
		if not exposure.duration or os.clock() - exposure.startedAt <= exposure.duration then
			if exposure.heatDelta >= 0 then
				heating += exposure.heatDelta
			else
				cooling += math.abs(exposure.heatDelta)
			end
		end
	end
	local multiplier = tempMult or 1
	local delta = (heating - cooling * multiplier) * dt
	state.bodyTemp = math.clamp(state.bodyTemp + delta, 0, 100)
	state.lastUpdate = os.clock()
	state.externalCooling = 0
	state.externalHeating = 0
	return state.bodyTemp
end

function Thermo.getStatus(state: ThermoState): string
	if state.bodyTemp >= 65 then
		return "Warm"
	elseif state.bodyTemp >= 45 then
		return "Chilled"
	elseif state.bodyTemp >= 25 then
		return "Freezing"
	elseif state.bodyTemp > 0 then
		return "Hypothermic"
	end
	return "Downed"
end

function Thermo.fovModifier(state: ThermoState): number
	if state.bodyTemp >= 50 then
		return 0
	end
	return math.clamp((50 - state.bodyTemp) / 50, 0, 0.22)
end

function Thermo.speedModifier(state: ThermoState): number
	if state.bodyTemp >= 60 then
		return 1
	end
	return math.clamp(state.bodyTemp / 60, 0.4, 1)
end

return Thermo
