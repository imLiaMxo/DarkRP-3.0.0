local Economy = DarkRP.Economy

local Config = DarkRP.Config
local Currency = DarkRP.Currency
local DEFAULT_PRIORITY = 0

local Prices = Economy.Prices or {definitions = {}, modifiers = {}, sorted = {}}

Economy.Prices = Prices

local function reportModifierError(err)
	ErrorNoHaltWithStack(err)
end

local function byPriority(left, right)
	if left.priority ~= right.priority then return left.priority > right.priority end

	return left.id < right.id
end

function Prices:Define(key, price, details)
	self.definitions[key] = {key = key, price = price, details = details}
end

function Prices:IsDefined(key)
	return self.definitions[key] ~= nil
end

function Prices:GetBase(key)
	local override = Config:Get("economy.prices")[key]
	if isnumber(override) then return override end

	local definition = self.definitions[key]

	return definition and definition.price
end

function Prices:AddModifier(id, callback, priority)
	self.modifiers[id] = {id = id, callback = callback, priority = priority or DEFAULT_PRIORITY}

	local sorted = {}

	for _, modifier in pairs(self.modifiers) do
		sorted[#sorted + 1] = modifier
	end

	table.sort(sorted, byPriority)
	self.sorted = sorted
end

function Prices:RemoveModifier(id)
	self.modifiers[id] = nil

	for index, modifier in ipairs(self.sorted) do
		if modifier.id == id then
			table.remove(self.sorted, index)

			return
		end
	end
end

function Prices:Get(key, ply, context)
	local price = self:GetBase(key)
	if not price then return nil end

	for i = 1, #self.sorted do
		local ok, adjusted = xpcall(self.sorted[i].callback, reportModifierError, price, key, ply, context)

		if ok and isnumber(adjusted) then
			price = adjusted
		end
	end

	local minor = Currency:ToMinor(math.max(price, 0))
	if not minor then return nil end

	return Currency:ToMajor(minor)
end

function Prices:Keys()
	local keys = {}

	for key in SortedPairs(self.definitions) do
		keys[#keys + 1] = key
	end

	return keys
end
