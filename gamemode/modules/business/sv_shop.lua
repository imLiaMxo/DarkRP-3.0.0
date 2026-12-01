local MODULE = DarkRP.Modules:Get("business")
local Business = DarkRP.Business

local Net = DarkRP.Net
local Events = DarkRP.Events
local Config = DarkRP.Config
local Economy = DarkRP.Economy
local Currency = DarkRP.Currency
local Commands = DarkRP.Commands
local PlayerData = DarkRP.PlayerData
local Util = DarkRP.Util
local SHOP_CLASS = "darkrp_shop"
local HALF_TURN = 180

Business.shops = Business.shops or {}

function Business:RegisterShop(entity)
	self.shops[entity] = true
end

function Business:UnregisterShop(entity)
	self.shops[entity] = nil
end

function Business:CountShops(business)
	local count = 0

	for shop in pairs(self.shops) do
		if IsValid(shop) and shop.businessId == business.id then
			count = count + 1
		end
	end

	return count
end

function Business:OfShop(entity)
	if not IsValid(entity) or entity:GetClass() ~= SHOP_CLASS then return nil end

	return self.list[entity.businessId]
end

function Business:InShopRange(ply, entity)
	local range = Config:Get("business.shopRange")

	return ply:GetPos():DistToSqr(entity:GetPos()) <= range * range
end

function Business:PlaceShop(ply, business)
	local world = DarkRP.Services:Get("World")

	if not DarkRP.Services:Get("Inventory") then return false, "business.no_inventory" end
	if not self:IsOwner(ply, business) then return false, "business.not_owner" end
	if self:CountShops(business) >= Config:Get("business.maxShops") then return false, "business.shop_limit" end

	local trace = Util.EyeTrace(ply, Config:Get("business.shopRange"))
	if not trace.Hit then return false, "core.too_far" end

	local paid, problem = Economy:Purchase(ply, Config:Get("business.shopFee"), {
		untaxed = true,
		reason = "business_shop",
		source = "business_system",
		actor = ply,
	})

	if not paid then return false, problem end

	local shop = ents.Create(SHOP_CLASS)

	shop:SetPos(trace.HitPos)
	shop:SetAngles(Angle(0, ply:EyeAngles().y + HALF_TURN, 0))
	shop:Spawn()
	shop:Activate()
	shop:SetBusiness(business)

	if world then
		world:Persist(shop)
	end

	Events:Emit("BusinessShopPlaced", business, shop, ply)

	return true, nil, shop
end

function Business:RemoveShop(ply, shop)
	local business = self:OfShop(shop)
	local world = DarkRP.Services:Get("World")
	local allowed = business and (self:IsOwner(ply, business) or DarkRP.Permissions:Has(ply, "business.manage"))

	if not allowed then return false, "business.not_owner" end

	if world then
		world:Forget(shop)
	end

	shop:Remove()

	return true
end

function Business:PriceBounds(itemId)
	local items = DarkRP.Services:Get("Items")
	local base = items and items:GetPrice(itemId)

	if not base or base <= 0 then return 0, Currency.MAX_MINOR end

	local minor = Currency:ToMinor(base)

	return math.floor(minor * Config:Get("business.minPriceRatio")), math.ceil(minor * Config:Get("business.maxPriceRatio"))
end

function Business:SetPrice(business, actor, itemId, price)
	local items = DarkRP.Services:Get("Items")

	if not self:IsManager(actor, business) then return false, "business.not_manager" end
	if not items or not items:Get(itemId) then return false, "business.unknown_item", itemId end

	if price == nil then
		business.prices[itemId] = nil
		self:Save(business)

		return true, "business.price_cleared"
	end

	local minor = Currency:ToMinor(price)
	local lowest, highest = self:PriceBounds(itemId)

	if not minor or minor < lowest or minor > highest then
		return false, "business.price_bounds", Currency:Format(lowest), Currency:Format(highest)
	end

	business.prices[itemId] = minor
	self:Save(business)

	return true, "business.price_set", Currency:Format(minor)
end

function Business:Listings(business)
	local inventory = DarkRP.Services:Get("Inventory")
	local stock = self:Stock(business)
	local listings = {}

	if not inventory or not stock then return listings end

	for itemId, price in SortedPairs(business.prices) do
		local amount = inventory:CountIn(stock, itemId)

		if amount > 0 then
			listings[#listings + 1] = {item = itemId, amount = math.min(amount, self.MAX_AMOUNT), price = price}
		end
	end

	return listings
end

function Business:SendShop(ply, shop)
	local business = self:OfShop(shop)
	if not business or not self:InShopRange(ply, shop) then return false end

	local owner = PlayerData:GetOnline(business.owner)
	local ownerName = owner and owner:Nick() or ""

	Net:Send(
		"business/shop",
		ply,
		shop:EntIndex(),
		business.name,
		business.description,
		ownerName,
		table.Count(business.staff),
		self:IsStaff(ply, business),
		self:Listings(business)
	)

	return true
end

local function takeUnit(inventory, stock, itemId)
	for _, item in ipairs(inventory:ItemList(stock)) do
		if item.def == itemId and item.amount > 1 then return inventory:Split(item, 1) end

		if item.def == itemId then
			inventory:Detach(item)

			return item
		end
	end
end

function Business:Purchase(buyer, shop, itemId)
	local business = self:OfShop(shop)
	local inventory = DarkRP.Services:Get("Inventory")
	local stock = business and self:Stock(business)
	local price = business and business.prices[itemId]

	if not business or not inventory or not stock then return false, "core.invalid_target" end
	if not self:InShopRange(buyer, shop) then return false, "core.too_far" end
	if not price then return false, "business.not_listed" end
	if inventory:CountIn(stock, itemId) < 1 then return false, "business.out_of_stock" end
	if not inventory:CanFit(buyer, itemId, 1) then return false, "market.no_space" end

	local allowed, reason = Events:Query("CanPlayerBuyFromBusiness", buyer, business, itemId)
	if allowed == false then return false, reason or "core.failed" end

	local paid, problem, receipt = Economy:Purchase(buyer, Currency:ToMajor(price), {
		to = self:Account(business),
		reason = "business_sale",
		source = "business_system",
		actor = buyer,
		meta = {business = business.name, item = itemId},
	})

	if not paid then return false, problem end

	local unit = takeUnit(inventory, stock, itemId)
	local remaining = unit and inventory:Insert(buyer, unit) or 1

	if remaining > 0 then
		self:Unwind(inventory, stock, unit, buyer, business, receipt)

		return false, "market.failed"
	end

	Events:Emit("BusinessSale", business, buyer, itemId, receipt)

	return true, nil, receipt
end

function Business:Unwind(inventory, stock, unit, buyer, business, receipt)
	if unit then
		inventory:Insert(stock, unit)
	end

	Economy:Transfer(self:Account(business), buyer, receipt.price, {reason = "refund", source = "business_system"})
	Economy:Transfer(Economy:GetSystemAccount(), buyer, receipt.tax, {reason = "refund", source = "business_system"})
end

function Business:OpenStock(ply, shop)
	local business = self:OfShop(shop)
	local inventory = DarkRP.Services:Get("Inventory")
	local stock = business and self:Stock(business)

	if not business or not stock then return false, "core.invalid_target" end
	if not self:IsStaff(ply, business) then return false, "business.not_staff" end
	if not self:InShopRange(ply, shop) then return false, "core.too_far" end

	inventory:AddViewer(ply, stock, {anchor = shop})

	return true
end

MODULE:Receive("business/browse", function(ply, shop)
	Business:SendShop(ply, shop)
end)

MODULE:Receive("business/buy", function(ply, shop, itemId)
	local ok, problem, receipt = Business:Purchase(ply, shop, itemId)

	if not ok then
		Commands:Reply(ply, "error", problem)

		return
	end

	local items = DarkRP.Services:Get("Items")

	Commands:Reply(ply, "success", "business.bought", items:GetName(itemId), Currency:FormatMajor(receipt.total))
	Business:SendShop(ply, shop)
end)
