--[[
-- File:            Common.luau
-- Purpose:         Common package for yahzah anti-cheat systems.
-- Author:          NotMarshh
-- Date:            5/22/2025
-- Last updated:    5/22/2025
-- ]]
local module = {}

local DataStoreService = game:GetService("DataStoreService")
local kickStore = DataStoreService:GetDataStore("PlayerKickCounts")

function module.BanPlayer(player: Player, duration: number, reason: string, privReason: string)
	local success, banHistory = pcall(function()
		return game.Players:GetBanHistoryAsync(player.UserId)
	end)

	if success then
		if banHistory:GetCurrentPage()[1] == true then
			return false
		end
		local config: BanConfigType = {
			UserIds = { player.UserId },
			Duration = duration,
			DisplayReason = "[yahzahAntiCheat] " .. reason,
			PrivateReason = privReason,
			ExcludeAltAccounts = false,
			ApplyToUniverse = true,
		}
		game.Players:BanAsync(config)
		return true
	else
		warn("Failed to retrieve ban history.")
		return false
	end
end

function module.KickPlayer(player: Player, reason: string)
	local userId = player.UserId
	local success, err = pcall(function()
		local kickCount = kickStore:GetAsync(userId) or 0
		kickStore:SetAsync(userId, kickCount + 1)
	end)

	if not success then
		warn("Failed to update kick count for " .. player.Name .. ": " .. err)
		return false
	end

	player:Kick("[yahzahAntiCheat] " .. reason)
	return true
end

function module.GetKickCount(player: Player)
	local userId = player.UserId
	local success, kickCount = pcall(function()
		return kickStore:GetAsync(userId)
	end)

	if success then
		kickCount = kickCount or 0
		return kickCount
	else
		warn("Failed to load kick count for " .. player.Name)
		return 0
	end
end

function module.PunishPlayer(player: Player, reason: string)
	local kickCount = module.GetKickCount(player)
	if kickCount >= script.Parent.KickThreshold.Value then
		module.BanPlayer(
			player,
			-1,
			"You have been banned permanently for too many violations!",
			"Player has had " .. kickCount .. " violations."
		)
	else
		module.KickPlayer(player, reason)
	end
end

return module
