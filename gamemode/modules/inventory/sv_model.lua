local Inventory = DarkRP.Inventory

local Items = DarkRP.Items

local Model = {}
Model.__index = Model

function Inventory:Model(inventory)
	local model = setmetatable({
		slots = inventory.slots,
		maxWeight = inventory.maxWeight,
		weight = inventory.weight,
		entries = {},
		counts = {},
	}, Model)

	for slot, item in pairs(inventory.items) do
		model.entries[slot] = {def = item.def, amount = item.amount, meta = item.meta, source = item}
		model.counts[item.def] = (model.counts[item.def] or 0) + item.amount
	end

	return model
end

function Model:Remove(item, amount)
	local entry = self.entries[item.slot]

	if not entry or entry.source ~= item or entry.amount < amount then
		self.problem = "inventory.not_enough"

		return false
	end

	local definition = Items:Get(item.def)

	entry.amount = entry.amount - amount
	self.weight = self.weight - (definition and definition.weight or 0) * amount
	self.counts[item.def] = self.counts[item.def] - amount

	if entry.amount == 0 then
		self.entries[item.slot] = nil
	end

	return true
end

function Model:Room(definition)
	local byWeight = Inventory:UnitsByWeight(self.maxWeight, self.weight, definition.weight)
	local limit = definition.restrictions and definition.restrictions.maxPerInventory
	if not limit then return byWeight, "inventory.too_heavy" end

	local byLimit = math.max(limit - (self.counts[definition.id] or 0), 0)

	if byLimit < byWeight then return byLimit, "inventory.limit" end

	return byWeight, "inventory.too_heavy"
end

function Model:FillStacks(definition, remaining, meta)
	if definition.stack <= 1 then return remaining end

	for slot = 1, self.slots do
		local entry = self.entries[slot]
		local matches = entry and entry.def == definition.id and Inventory:MetaEquals(entry.meta, meta)

		if matches and entry.amount < definition.stack then
			local moved = math.min(definition.stack - entry.amount, remaining)

			entry.amount = entry.amount + moved
			remaining = remaining - moved
		end

		if remaining == 0 then break end
	end

	return remaining
end

function Model:FillSlots(definition, remaining, meta)
	for slot = 1, self.slots do
		if remaining == 0 then break end

		if not self.entries[slot] then
			local placed = math.min(definition.stack, remaining)

			self.entries[slot] = {def = definition.id, amount = placed, meta = meta}
			remaining = remaining - placed
		end
	end

	return remaining
end

function Model:Add(definition, amount, meta)
	local room, problem = self:Room(definition)

	if room < amount then
		self.problem = problem

		return false
	end

	local remaining = self:FillStacks(definition, amount, meta)

	remaining = self:FillSlots(definition, remaining, meta)

	if remaining > 0 then
		self.problem = "inventory.full"

		return false
	end

	self.weight = self.weight + definition.weight * amount
	self.counts[definition.id] = (self.counts[definition.id] or 0) + amount

	return true
end
