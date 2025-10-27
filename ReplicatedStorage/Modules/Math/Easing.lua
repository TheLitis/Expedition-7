--!strict

local Easing = {}

function Easing.quadInOut(t: number): number
	if t < 0.5 then
		return 2 * t * t
	end
	return -1 + (4 - 2 * t) * t
end

function Easing.expEase(t: number, power: number?): number
	local p = power or 2
	return (p ^ t - 1) / (p - 1)
end

function Easing.smoothClamp(value: number, minValue: number, maxValue: number, softness: number): number
	if value < minValue then
		return minValue + (value - minValue) * softness
	elseif value > maxValue then
		return maxValue + (value - maxValue) * softness
	end
	return value
end

function Easing.dampedSpring(current: number, target: number, velocity: number, dt: number, frequency: number, damping: number): (number, number)
	local omega = frequency * 2 * math.pi
	local f = 1 + 2 * damping * omega * dt
	local oo = omega ^ 2
	local hoo = oo * dt
	local hhoo = hoo * dt
	local detInv = 1 / (f + hhoo)
	local newPosition = (f * current + dt * velocity + hhoo * target) * detInv
	local newVelocity = (velocity + hoo * (target - current)) * detInv
	return newPosition, newVelocity
end

return Easing
