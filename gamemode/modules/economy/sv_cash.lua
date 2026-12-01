local MODULE = DarkRP.Modules:Get("economy")
local Economy = DarkRP.Economy

local Events = DarkRP.Events
local Config = DarkRP.Config
local Currency = DarkRP.Currency
local Util = DarkRP.Util
local MONEY_CLASS = "darkrp_money"
local DROP_DISTANCE = 60
local DROP_HEIGHT = Vector(0, 0, 8)
local PERCENT = 100

Economy.looseCash = Economy.looseCash or {}

function Economy:LooseCashCount()
	return table.Count(self.looseCash)
end

function Economy:LooseCashOf(steamId)
	local count = 0

	for money in pairs(self.looseCash) do
		if IsValid(money) and money.dropper == steamId then
			count = count + 1
		end
	end

	return count
end

function Economy:SpawnMoney(position, minor, dropper)
	local money = ents.Create(MONEY_CLASS)
	local lifetime = Config:Get("economy.droppedMoneyLifetime")

	money:SetPos(position)
	money:Spawn()
	money:Activate()
	money:SetAmount(minor)
	money.dropper = IsValid(dropper) and dropper:SteamID64() or nil

	if lifetime > 0 then
		SafeRemoveEntityDelayed(money, lifetime)
	end

	return money
end

function Economy:DropPosition(ply)
	local trace = Util.EyeTrace(ply, DROP_DISTANCE)

	return trace.HitPos + DROP_HEIGHT
end

function Economy:DropMoney(ply, amount)
	local minor = Currency:ToMinor(amount)
	local minimum = Currency:ToMinor(Config:Get("economy.minimumDrop"))

	if not minor or not Currency:IsValidAmount(minor) then return false, "economy.invalid_amount" end
	if minor < minimum then return false, "economy.drop_minimum", Currency:Format(minimum) end
	if not ply:Alive() then return false, "core.must_be_alive" end
	if self:LooseCashCount() >= Config:Get("economy.maxDroppedMoney") then return false, "economy.drop_limit" end
	if self:LooseCashOf(ply:SteamID64()) >= Config:Get("economy.maxDroppedPerPlayer") then return false, "economy.drop_limit" end

	local allowed, reason = Events:Query("CanPlayerDropMoney", ply, amount)
	if allowed == false then return false, reason or "economy.blocked" end

	local ok, problem = self:Post({
		from = self:GetWallet(ply),
		amount = minor,
		reason = "dropped",
		source = "economy",
		actor = ply,
	})

	if not ok then return false, problem end

	local money = self:SpawnMoney(self:DropPosition(ply), minor, ply)

	Events:Emit("PlayerDroppedMoney", ply, amount, money)

	return true, nil, money
end

MODULE:Hook("PlayerDeath", "drop-cash-on-death", function(victim)
	local percent = Config:Get("economy.deathDropPercent")
	if percent <= 0 then return end

	local wallet = Economy:GetWallet(victim)
	if not wallet then return end

	local share = math.floor(wallet.balance * percent / PERCENT)
	if share <= 0 then return end

	local ok = Economy:Post({from = wallet, amount = share, reason = "dropped", source = "death", actor = victim})
	if not ok then return end

	Economy:SpawnMoney(victim:GetPos() + DROP_HEIGHT, share, victim)
end)
