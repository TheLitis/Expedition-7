--!strict

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

export type RateConfig = {
	rateLimitPerSecond: number,
	inboundPerSecond: number?,
	burst: number?,
	tag: string?,
}

type TokenBucket = {
	tokens: number,
	last: number,
}

local DEFAULT_RATE: RateConfig = {
	rateLimitPerSecond = 16,
	inboundPerSecond = 12,
	burst = 6,
	tag = "Remote",
}

local ReliableRemote = {}
ReliableRemote.__index = ReliableRemote

local function now(): number
	return os.clock()
end

local function stepBucket(bucket: TokenBucket, rate: number, burst: number)
	local current = now()
	local delta = current - bucket.last
	bucket.last = current
	bucket.tokens = math.min(burst, bucket.tokens + delta * rate)
end

local function consume(bucket: TokenBucket, rate: number, burst: number): boolean
	stepBucket(bucket, rate, burst)
	if bucket.tokens >= 1 then
		bucket.tokens -= 1
		return true
	end
	return false
end

function ReliableRemote.fromRemote(remote: RemoteEvent, config: RateConfig?): any
	assert(remote, "ReliableRemote requires RemoteEvent")
	local instance = setmetatable({
		remote = remote,
		config = config or DEFAULT_RATE,
		sendBuckets = {} :: { [number]: TokenBucket },
		receiveBuckets = {} :: { [number]: TokenBucket },
	}, ReliableRemote)
	return instance
end

function ReliableRemote:_bucket(map: { [number]: TokenBucket }, userId: number, burst: number): TokenBucket
	local bucket = map[userId]
	if not bucket then
		bucket = { tokens = burst, last = now() }
		map[userId] = bucket
	end
	return bucket
end

function ReliableRemote:_canSend(userId: number): boolean
	local cfg = self.config
	local burst = cfg.burst or DEFAULT_RATE.burst :: number
	local bucket = self:_bucket(self.sendBuckets, userId, burst)
	return consume(bucket, cfg.rateLimitPerSecond, burst)
end

function ReliableRemote:_canReceive(userId: number): boolean
	local cfg = self.config
	local inbound = cfg.inboundPerSecond or cfg.rateLimitPerSecond
	local burst = cfg.burst or DEFAULT_RATE.burst :: number
	local bucket = self:_bucket(self.receiveBuckets, userId, burst)
	return consume(bucket, inbound, burst)
end

function ReliableRemote:FireClient(player: Player, ...: any)
	if not RunService:IsServer() then
		error("FireClient only allowed on server")
	end
	if self:_canSend(player.UserId) then
		self.remote:FireClient(player, ...)
	end
end

function ReliableRemote:FireAllClients(...: any)
	if not RunService:IsServer() then
		error("FireAllClients only allowed on server")
	end
	for _, player in ipairs(Players:GetPlayers()) do
		if self:_canSend(player.UserId) then
			self.remote:FireClient(player, ...)
		end
	end
end

function ReliableRemote:FireExcept(except: Player, ...: any)
	if not RunService:IsServer() then
		error("FireExcept only allowed on server")
	end
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= except and self:_canSend(player.UserId) then
			self.remote:FireClient(player, ...)
		end
	end
end

function ReliableRemote:OnServerEvent(callback: (Player, ...any) -> ())
	if not RunService:IsServer() then
		error("OnServerEvent only available on server")
	end
	return self.remote.OnServerEvent:Connect(function(player: Player, ...: any)
		if self:_canReceive(player.UserId) then
			callback(player, ...)
		else
			warn(("[%s] Drop inbound event from %s"):format(self.config.tag or "Remote", player.DisplayName))
		end
	end)
end

function ReliableRemote:OnClientEvent(callback: (...any) -> ())
	if RunService:IsServer() then
		error("OnClientEvent only available on client")
	end
	return self.remote.OnClientEvent:Connect(callback)
end

return ReliableRemote
