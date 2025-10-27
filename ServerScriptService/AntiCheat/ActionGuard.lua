--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Logger = require(ReplicatedStorage.Modules.Utils.Logger)
local log = Logger.forTag("ActionGuard")

local ActionGuard = {}
local dependencies: any

type Bucket = {
	tokens: number,
	last: number,
}

local buckets: { [number]: Bucket } = {}

local function now(): number
	return os.clock()
end

local function canConsume(player: Player, limitPerSecond: number, burst: number): boolean
	local bucket = buckets[player.UserId]
	if not bucket then
		bucket = { tokens = burst, last = now() }
		buckets[player.UserId] = bucket
	end
	local current = now()
	local delta = current - bucket.last
	bucket.last = current
	bucket.tokens = math.min(burst, bucket.tokens + delta * limitPerSecond)
	if bucket.tokens >= 1 then
		bucket.tokens -= 1
		return true
	end
	return false
end

function ActionGuard.Init(dep: any)
	dependencies = dep
end

function ActionGuard.Start()
	-- no-op
end

function ActionGuard.Validate(player: Player, tag: string, limitPerSecond: number, burst: number): boolean
	local allowed = canConsume(player, limitPerSecond, burst)
	if not allowed then
		log.warn("Action throttled", tag, player.DisplayName)
	end
	return allowed
end

return ActionGuard
