--!strict

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Logger = require(ReplicatedStorage.Modules.Utils.Logger)
local Remotes = require(ReplicatedStorage.Remotes)

local StoreService = {}
local dependencies: any
local log = Logger.forTag("StoreService")

function StoreService.Init(dep: any)
	dependencies = dep
end

function StoreService.Start()
	local remote = Remotes.WaitForFunction("Store")
	remote.OnServerInvoke = function(player: Player, request: any)
		if type(request) ~= "table" then
			return false, "BadRequest"
		end
		if request.type == "Purchase" then
			local entry = dependencies.Config.Economy.Store[request.id]
			if not entry then
				return false, "UnknownItem"
			end
			local profile = dependencies.Services.SaveService.GetProfile(player)
			if not profile then
				return false, "ProfileNotLoaded"
			end
			if entry.price.currency == "Soft" then
				if profile.softCurrency < entry.price.amount then
					return false, "Insufficient"
				end
				profile.softCurrency -= entry.price.amount
				dependencies.Services.SaveService.AddInventory(player, entry.id, 1)
				dependencies.Services.Analytics.Track("StorePurchase", { player = player.UserId, item = entry.id, currency = "Soft" })
				return true
			elseif entry.price.currency == "Hard" then
				MarketplaceService:PromptProductPurchase(player, entry.price.amount)
				dependencies.Services.Analytics.Track("StorePurchase", { player = player.UserId, item = entry.id, currency = "Hard", prompted = true })
				return true
			end
		elseif request.type == "CurrencyExchange" then
			local profile = dependencies.Services.SaveService.GetProfile(player)
			if profile and profile.hardCurrency >= request.hard then
				profile.hardCurrency -= request.hard
				profile.softCurrency += request.hard * 100
				dependencies.Services.Analytics.Track("CurrencyExchange", { player = player.UserId, hard = request.hard })
				return true
			end
			return false, "Insufficient"
		end
		return false, "UnknownRequest"
	end

	MarketplaceService.ProcessReceipt = function(receipt)
		local player = Players:GetPlayerByUserId(receipt.PlayerId)
		if not player then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		local profile = dependencies.Services.SaveService.GetProfile(player)
		if not profile then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		profile.hardCurrency += receipt.CurrencySpent or 0
		dependencies.Services.Analytics.Track("StoreReceipt", { player = receipt.PlayerId, receipt = receipt.PurchaseId })
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
end

return StoreService
