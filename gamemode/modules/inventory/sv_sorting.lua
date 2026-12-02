local Inventory = DarkRP.Inventory

local Events = DarkRP.Events
local Items = DarkRP.Items

local function nameOf(item)
	return string.lower(Items:GetName(item.def))
end

local function rarityOf(item)
	local definition = Items:Get(item.def)

	return Items:GetRarity(definition and definition.rarity).order
end

local function categoryOf(item)
	local definition = Items:Get(item.def)

	return definition and definition.category or ""
end

local function byName(left, right)
	local leftName, rightName = nameOf(left), nameOf(right)

	if leftName ~= rightName then return leftName < rightName end
	if left.amount ~= right.amount then return left.amount > right.amount end

	return left.id < right.id
end

local SORTERS = {
	name = byName,
	rarity = function(left, right)
		local leftOrder, rightOrder = rarityOf(left), rarityOf(right)

		if leftOrder ~= rightOrder then return leftOrder > rightOrder end

		return byName(left, right)
	end,
	value = function(left, right)
		local leftValue, rightValue = Items:GetValue(left.def), Items:GetValue(right.def)

		if leftValue ~= rightValue then return leftValue > rightValue end

		return byName(left, right)
	end,
	type = function(left, right)
		local leftCategory, rightCategory = categoryOf(left), categoryOf(right)

		if leftCategory ~= rightCategory then return leftCategory < rightCategory end

		return byName(left, right)
	end,
}

function Inventory:Pour(target, item, definition)
	local moved = 0

	if target and self:CanStack(target, item) then
		moved = math.min(definition.stack - target.amount, item.amount)
	end

	if moved > 0 then
		self:SetAmount(target, target.amount + moved)
		self:SetAmount(item, item.amount - moved)
	end

	return item.destroyed and target or item
end

function Inventory:MergeStacks(inventory)
	local open = {}

	for _, item in ipairs(self:ItemList(inventory)) do
		local definition = Items:Get(item.def)

		if definition and definition.stack > 1 then
			open[item.def] = self:Pour(open[item.def], item, definition)
		end
	end
end

function Inventory:Refresh(inventory)
	for ply in pairs(inventory.viewers) do
		if IsValid(ply) then
			self:SendSnapshot(ply, inventory)
		end
	end
end

function Inventory:Sort(inventory, mode)
	local compare = SORTERS[mode]
	if not compare then return false, "inventory.invalid_sort" end

	self:MergeStacks(inventory)

	local items = self:ItemList(inventory)

	table.sort(items, compare)
	inventory.items = {}

	for index, item in ipairs(items) do
		local moved = item.slot ~= index

		inventory.items[index] = item
		item.slot = index

		if moved then
			self:SaveItem(item)
		end
	end

	self:Refresh(inventory)
	Events:Emit("InventorySorted", inventory, mode)

	return true
end
