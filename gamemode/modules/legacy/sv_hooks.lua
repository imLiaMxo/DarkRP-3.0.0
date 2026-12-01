local MODULE = DarkRP.Modules:Get("legacy")
local Legacy = DarkRP.Legacy

local SECONDS_PER_MINUTE = 60

local function teamOf(job)
	return job and job.team or 0
end

local PURCHASE_HOOKS = {
	shipment = {can = "canBuyShipment", bought = "playerBoughtShipment"},
	entity = {can = "canBuyCustomEntity", bought = "playerBoughtCustomEntity"},
	ammo = {can = "canBuyAmmo", bought = "playerBoughtAmmo"},
	vehicle = {can = "canBuyVehicle", bought = "playerBoughtCustomVehicle"},
	item = {can = "canBuyPistol", bought = "playerBoughtPistol"},
}

MODULE:On("PlayerChangedJob", "bridge-team-change", function(ply, previous, current)
	hook.Run("OnPlayerChangedTeam", ply, teamOf(previous), teamOf(current))
end)

MODULE:On("CanPlayerChangeJob", "bridge-team-check", function(ply, job)
	local allowed, reason = hook.Run("playerCanChangeTeam", ply, job.team, false)

	if allowed == false then return false, reason end
end)

MODULE:On("PlayerBoughtDoor", "bridge-door-bought", function(ply, door, price)
	hook.Run("playerBoughtDoor", ply, door, price)
end)

MODULE:On("PlayerSoldDoor", "bridge-door-sold", function(ply, door, refund)
	hook.Run("playerKeysSold", ply, door, refund)
end)

MODULE:On("CanPlayerBuyDoor", "bridge-door-check", function(ply, door)
	local allowed, reason = hook.Run("playerBuyDoor", ply, door)

	if allowed == false then return false, reason end
end)

MODULE:On("PlayerArrested", "bridge-arrest", function(target, officer, duration)
	hook.Run("playerArrested", target, duration, officer)
end)

MODULE:On("PlayerReleased", "bridge-release", function(target, officer)
	hook.Run("playerUnArrested", target, officer)
end)

MODULE:On("CanPlayerArrest", "bridge-arrest-check", function(officer, target)
	local allowed, reason = hook.Run("canArrest", officer, target)

	if allowed == false then return false, reason end
end)

MODULE:On("PlayerWanted", "bridge-wanted", function(target, officer, reason)
	hook.Run("playerWanted", target, officer, reason)
end)

MODULE:On("PlayerUnwanted", "bridge-unwanted", function(target, officer)
	hook.Run("playerUnWanted", target, officer)
end)

MODULE:On("PlayerWarranted", "bridge-warrant", function(target, officer, reason)
	hook.Run("playerWarranted", target, officer, reason)
end)

MODULE:On("PlayerMoneyChanged", "bridge-wallet", function(ply, balance)
	hook.Run("playerWalletChanged", ply, 0, balance)
end)

MODULE:On("ModifySalary", "bridge-salary", function(amount, ply)
	local _, _, replacement = hook.Run("playerGetSalary", ply, amount)

	if isnumber(replacement) then return replacement end
end)

MODULE:On("PlayerDroppedMoney", "bridge-money-dropped", function(ply, amount, entity)
	hook.Run("playerDroppedMoney", ply, amount, entity)
end)

MODULE:On("PlayerPickedUpMoney", "bridge-money-picked", function(ply, amount, entity)
	hook.Run("playerPickedUpMoney", ply, amount, entity)
end)

MODULE:On("PlayerPaidPlayer", "bridge-money-given", function(sender, receiver, amount)
	hook.Run("playerGaveMoney", sender, receiver, amount)
end)

MODULE:On("CanPlayerBuy", "bridge-purchase-check", function(ply, entry)
	local names = PURCHASE_HOOKS[entry.kind]
	if not names or not entry.legacy then return end

	local allowed, _, message = hook.Run(names.can, ply, entry.legacy)

	if allowed == false then return false, message end
end)

MODULE:On("PlayerPurchased", "bridge-purchase", function(ply, entry, receipt, result)
	local names = PURCHASE_HOOKS[entry.kind]
	if not names or not entry.legacy then return end

	hook.Run(names.bought, ply, entry.legacy, result, receipt.total)
end)

MODULE:On("PlayerNameChanged", "bridge-name", function(ply, previous, current)
	hook.Run("onPlayerChangedName", ply, previous, current)
end)

MODULE:On("PlayerDemoted", "bridge-demote", function(target, actor, reason)
	hook.Run("onPlayerDemoted", actor, target, reason)
end)

MODULE:On("PlayerJobBanned", "bridge-teamban", function(steamId, job, expires)
	local ply = DarkRP.PlayerData:GetOnline(steamId)
	if not ply then return end

	hook.Run("playerTeamBanned", ply, job.team, math.max(expires - os.time(), 0) / SECONDS_PER_MINUTE)
end)

MODULE:On("LockdownStarted", "bridge-lockdown", function(actor)
	hook.Run("lockdownStarted", actor)
end)

MODULE:On("LockdownEnded", "bridge-unlockdown", function(actor)
	hook.Run("lockdownEnded", actor)
end)

MODULE:On("LawsChanged", "bridge-laws", function(laws, actor)
	hook.Run("resetLaws", actor, laws)
end)

MODULE:On("DatabaseReady", "bridge-database", function()
	hook.Run("DarkRPDBInitialized")
end)

Legacy.PURCHASE_HOOKS = PURCHASE_HOOKS
