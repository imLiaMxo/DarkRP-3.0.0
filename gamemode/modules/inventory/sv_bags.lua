local Inventory = DarkRP.Inventory

local Net = DarkRP.Net
local Events = DarkRP.Events
local Config = DarkRP.Config
local Economy = DarkRP.Economy
local Util = DarkRP.Util
local CONTROL_PATTERN = "[%c<>]"
local SPACE_RUN_PATTERN = "%s+"
local CHARACTER_PATTERN = "[%z\1-\127\194-\244][\128-\191]*"

local function cleanName(name)
	local cleaned = string.gsub(Util.CleanUtf8(name), CONTROL_PATTERN, "")
	local kept, count = {}, 0

	cleaned = string.Trim((string.gsub(cleaned, SPACE_RUN_PATTERN, " ")))

	for character in string.gmatch(cleaned, CHARACTER_PATTERN) do
		if count >= Inventory.BAG_NAME_LENGTH then break end

		count = count + 1
		kept[count] = character
	end

	return string.Trim(table.concat(kept))
end

function Inventory:GetBags(ply)
	local inventory = self:GetPlayerInventory(ply)

	return inventory and math.min(math.ceil(inventory.slots / self:BagSlots()), self.MAX_BAGS) or 0
end

function Inventory:GetBagNames(ply)
	local inventory = self:GetPlayerInventory(ply)
	local stored = inventory and inventory.meta.bagNames or {}
	local names = {}

	for bag = 1, self:GetBags(ply) do
		names[bag] = isstring(stored[bag]) and stored[bag] or ""
	end

	return names
end

function Inventory:SyncBags(ply)
	Net:Send("inventory/bags", ply, self:GetBags(ply), self:GetBagNames(ply))
end

function Inventory:SetBags(ply, bags)
	local inventory = self:GetPlayerInventory(ply)
	if not inventory then return false end

	inventory.meta.bags = math.Clamp(math.floor(bags), 1, self.MAX_BAGS)
	self:SaveInventory(inventory)
	self:Resize(inventory, self:TypeSlots(inventory.type, inventory.meta))
	self:SyncBags(ply)

	return true
end

function Inventory:CanBuyBag(ply)
	local owned = self:GetBags(ply)

	if owned == 0 then return false, "inventory.not_found" end
	if owned >= self:BagLimit() then return false, "inventory.bags_max" end

	local price = self:BagPrice(owned)
	local allowed, reason = Events:Query("CanPlayerBuyBag", ply, owned + 1, price)

	if allowed == false then return false, reason or "inventory.blocked" end

	return true, nil, price
end

function Inventory:BuyBag(ply)
	local ok, problem, price = self:CanBuyBag(ply)
	if not ok then return false, problem end

	local bag = self:GetBags(ply) + 1

	if price > 0 then
		local paid, reason = Economy:TakeMoney(ply, price, {reason = "inventory_bag", source = "inventory", actor = ply})
		if not paid then return false, reason or "economy.insufficient_funds" end
	end

	self:SetBags(ply, bag)
	Events:Emit("PlayerBoughtBag", ply, bag, price)
	Events:Emit("Audit", "inventory", "bag_bought", {actor = ply, data = {bag = bag, price = price}})

	return true, nil, bag, price
end

function Inventory:RenameBag(ply, bag, name)
	local inventory = self:GetPlayerInventory(ply)

	if not inventory or bag < 1 or bag > self:GetBags(ply) then return false, "inventory.invalid_bag" end

	local names = self:GetBagNames(ply)

	names[bag] = Events:Reduce("FilterBagName", cleanName(name), ply, bag)
	inventory.meta.bagNames = names
	self:SaveInventory(inventory)
	self:SyncBags(ply)
	Events:Emit("PlayerRenamedBag", ply, bag, names[bag])

	return true, nil, names[bag]
end

Config:Watch("inventory.startingBags", "inventory/starting-bags", function()
	for _, ply in player.Iterator() do
		local inventory = Inventory:GetPlayerInventory(ply)
		local wanted = inventory and Inventory:TypeSlots(inventory.type, inventory.meta) or 0

		if inventory and wanted > inventory.slots then
			Inventory:Resize(inventory, wanted)
			Inventory:SyncBags(ply)
		end
	end
end)
