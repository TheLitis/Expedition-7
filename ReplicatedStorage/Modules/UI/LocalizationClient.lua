--!strict

local Players = game:GetService("Players")
local LocalizationService = game:GetService("LocalizationService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalizationTable = require(ReplicatedStorage.Modules.Config.Localization)
local Logger = require(ReplicatedStorage.Modules.Utils.Logger)
local log = Logger.forTag("LocalizationClient")

local LocalizationClient = {}

LocalizationClient._activeLocale = LocalizationService.SystemLocaleId:lower()
LocalizationClient._listeners = {}

local function resolve(localeId: string): string
	local lower = localeId:lower()
	if LocalizationTable[lower] then
		return lower
	end
	local base = lower:split("-")[1]
	for key, _ in pairs(LocalizationTable) do
		if key:sub(1, #base) == base then
			return key
		end
	end
	return "en-us"
end

LocalizationClient._activeLocale = resolve(LocalizationClient._activeLocale)

function LocalizationClient.SetLocale(localeId: string)
	local final = resolve(localeId)
	if LocalizationClient._activeLocale == final then
		return
	end
	LocalizationClient._activeLocale = final
	for _, callback in ipairs(LocalizationClient._listeners) do
		task.spawn(callback, final)
	end
end

function LocalizationClient.GetLocale(): string
	return LocalizationClient._activeLocale
end

function LocalizationClient.GetTable(localeId: string?)
	local locale = localeId or LocalizationClient._activeLocale
	local entry = LocalizationTable[locale]
	if not entry then
		log.warn("Missing locale", locale)
		return LocalizationTable["en-us"]
	end
	return entry
end

function LocalizationClient.Translate(path: string, localeId: string?): string
	local segments = string.split(path, ".")
	local tableForLocale = LocalizationClient.GetTable(localeId)
	local current: any = tableForLocale
	for _, segment in ipairs(segments) do
		if type(current) == "table" then
			current = current[segment]
		end
	end
	if type(current) == "string" then
		return current
	end
	log.warn("Missing translation key", path)
	return path
end

function LocalizationClient.OnLocaleChanged(callback: (string) -> ())
	table.insert(LocalizationClient._listeners, callback)
end

function LocalizationClient.AutoDetect(player: Player)
	local locale = player.LocaleId ~= "" and player.LocaleId or LocalizationClient._activeLocale
	LocalizationClient.SetLocale(locale)
end

return LocalizationClient
