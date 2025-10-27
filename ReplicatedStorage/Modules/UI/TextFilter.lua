--!strict

local TextService = game:GetService("TextService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Logger = require(ReplicatedStorage.Modules.Utils.Logger)
local log = Logger.forTag("TextFilter")

local TextFilter = {}

function TextFilter.filterAsync(player: Player, text: string): string
	local success, result = pcall(function()
		local filtered = TextService:FilterStringAsync(text, player.UserId)
		return filtered:GetNonChatStringForBroadcastAsync()
	end)
	if not success then
		log.warn("Filter failed", result)
		return "###"
	end
	return result :: string
end

function TextFilter.filterForDisplay(text: string, fromPlayer: Player?): string
	if fromPlayer then
		return TextFilter.filterAsync(fromPlayer, text)
	end
	return text
end

return TextFilter
