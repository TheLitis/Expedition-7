--!strict

local RunService = game:GetService("RunService")

export type LogLevel = "debug" | "info" | "warn" | "error"

local Logger = {}

local levelPriority: { [LogLevel]: number } = {
	debug = 1,
	info = 2,
	warn = 3,
	error = 4,
}

local profileThresholds: { [string]: number } = {
	Development = levelPriority.debug,
	QA = levelPriority.info,
	Production = levelPriority.warn,
}

local currentProfile = RunService:IsStudio() and "Development" or "Production"
local defaultContext: { [string]: any } = {}
local whitelistTags: { [string]: boolean } = {}
local blacklistTags: { [string]: boolean } = {}

local function shouldLog(tag: string, level: LogLevel): boolean
	if blacklistTags[tag] then
		return false
	end
	if next(whitelistTags) and not whitelistTags[tag] then
		return false
	end
	local threshold = profileThresholds[currentProfile] or levelPriority.warn
	return levelPriority[level] >= threshold
end

local function applyContext(context: { [string]: any }?, message: string): string
	if not context then
		return message
	end
	local pieces = {}
	for key, value in pairs(context) do
		table.insert(pieces, ("%s=%s"):format(key, tostring(value)))
	end
	if #pieces > 0 then
		return ("%s | %s"):format(table.concat(pieces, " "), message)
	end
	return message
end

local function emit(level: LogLevel, tag: string, context: { [string]: any }?, ...: any)
	if not shouldLog(tag, level) then
		return
	end
	local prefix = ("[%s][%s]"):format(level:upper(), tag)
	local str = table.concat(table.pack(...), " ")
	local payload = applyContext(context or defaultContext, prefix .. " " .. str)
	if level == "warn" or level == "error" then
		warn(payload)
	else
		print(payload)
	end
end

function Logger.setProfile(profileName: string)
	if profileThresholds[profileName] then
		currentProfile = profileName
	else
		warn("[Logger] Unknown profile", profileName)
	end
end

function Logger.setDefaultContext(context: { [string]: any }?)
	defaultContext = context or {}
end

function Logger.allowOnly(tags: { string }?)
	whitelistTags = {}
	if tags then
		for _, tag in ipairs(tags) do
			whitelistTags[tag] = true
		end
	end
end

function Logger.block(tags: { string }?)
	blacklistTags = {}
	if tags then
		for _, tag in ipairs(tags) do
			blacklistTags[tag] = true
		end
	end
end

function Logger.forTag(tag: string, context: { [string]: any }?)
	local boundContext = context or {}
	return {
		debug = function(...: any)
			emit("debug", tag, boundContext, ...)
		end,
		info = function(...: any)
			emit("info", tag, boundContext, ...)
		end,
		warn = function(...: any)
			emit("warn", tag, boundContext, ...)
		end,
		error = function(...: any)
			emit("error", tag, boundContext, ...)
		end,
		setContext = function(newContext: { [string]: any })
			boundContext = newContext
		end,
	}
end

return Logger
