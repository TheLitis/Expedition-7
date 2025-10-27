--!strict

export type NoiseKind = "Footstep" | "Impact" | "Machine" | "Voice" | "Decoy"

export type NoiseEvent = {
	id: number,
	position: Vector3,
	loudness: number,
	kind: NoiseKind,
	decay: number,
	sourcePlayer: Player?,
	createdAt: number,
}

local NoiseUtils = {}

local nextId = 0

local function newId(): number
	nextId += 1
	return nextId
end

function NoiseUtils.new(position: Vector3, loudness: number, kind: NoiseKind, decay: number, player: Player?): NoiseEvent
	assert(loudness >= 0, "Loudness must be >= 0")
	assert(decay > 0, "Decay must be > 0")
	return {
		id = newId(),
		position = position,
		loudness = loudness,
		kind = kind,
		decay = decay,
		sourcePlayer = player,
		createdAt = os.clock(),
	}
end

function NoiseUtils.evaluate(event: NoiseEvent, timeNow: number): number
	local elapsed = timeNow - event.createdAt
	if elapsed <= 0 then
		return event.loudness
	end
	local ratio = math.max(0, 1 - elapsed / event.decay)
	return event.loudness * ratio
end

function NoiseUtils.decay(event: NoiseEvent, dt: number)
	local now = os.clock()
	local remaining = math.max(0, 1 - (now - event.createdAt) / event.decay)
	event.loudness = event.loudness * remaining ^ dt
end

function NoiseUtils.aggregate(events: { NoiseEvent }, position: Vector3, radius: number): number
	local now = os.clock()
	local total = 0
	for _, event in ipairs(events) do
		local distance = (event.position - position).Magnitude
		if distance <= radius then
			local intensity = NoiseUtils.evaluate(event, now)
			local falloff = 1 - math.clamp(distance / radius, 0, 1)
			total += intensity * falloff
		end
	end
	return total
end

function NoiseUtils.getHighest(events: { NoiseEvent }, limit: number): { NoiseEvent }
	local now = os.clock()
	local entries = table.clone(events)
	table.sort(entries, function(a, b)
		return NoiseUtils.evaluate(a, now) > NoiseUtils.evaluate(b, now)
	end)
	local selected = {}
	for i = 1, math.min(limit, #entries) do
		table.insert(selected, entries[i])
	end
	return selected
end

return NoiseUtils
