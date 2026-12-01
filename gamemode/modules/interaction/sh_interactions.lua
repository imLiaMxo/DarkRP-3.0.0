local MODULE = DarkRP.Modules:Get("interaction")
local Interactions = MODULE:Service("Interactions")

local Net = DarkRP.Net
local Config = DarkRP.Config
local Events = DarkRP.Events
local Defaults = DarkRP.Defaults
local IsValid = IsValid
local DEFAULT_ORDER = 100
local DEFAULT_KIND = "entity"
local DEFAULTS_BUCKET = "interactions"
local WILDCARD = "*"
local MAX_INPUT = 128
local CALLER_LEVEL = 4
local PROMPT_TYPES = {money = true, number = true, text = true}
local FUNCTION_FIELDS = {"filter", "canUse", "action", "clientAction"}
local NUMBER_FIELDS = {"order", "range", "cooldown"}
local STRING_FIELDS = {"target", "permission", "icon"}

Interactions.registry = Interactions.registry or {}
Interactions.sorted = Interactions.sorted or {}
Interactions.kinds = Interactions.kinds or {}
Interactions.warnedKinds = Interactions.warnedKinds or {}
Interactions.MAX_INPUT = MAX_INPUT

local function reportCallbackError(err)
	ErrorNoHaltWithStack(err)
end

local function reject(id, message)
	error(string.format("interaction '%s' %s", tostring(id), message), CALLER_LEVEL)
end

local function firstInvalid(definition, fields, check)
	for _, field in ipairs(fields) do
		if definition[field] ~= nil and not check(definition[field]) then return field end
	end
end

local function validate(id, definition)
	if not isstring(id) or id == "" then reject(id, "needs a non-empty string id") end
	if not istable(definition) then reject(id, "needs a definition table") end
	if not isstring(definition.label) or definition.label == "" then reject(id, "is missing a label phrase key") end
	if definition.classes ~= nil and not istable(definition.classes) then reject(id, "has 'classes' that is not a list") end

	local badFunction = firstInvalid(definition, FUNCTION_FIELDS, isfunction)
	local badNumber = firstInvalid(definition, NUMBER_FIELDS, isnumber)
	local badString = firstInvalid(definition, STRING_FIELDS, isstring)
	local prompt = definition.prompt

	if badFunction then reject(id, string.format("has a '%s' that is not a function", badFunction)) end
	if badNumber then reject(id, string.format("has a '%s' that is not a number", badNumber)) end
	if badString then reject(id, string.format("has a '%s' that is not a string", badString)) end

	if prompt ~= nil and (not istable(prompt) or not PROMPT_TYPES[prompt.type]) then
		reject(id, "has a prompt whose type is not money, number or text")
	end

	if SERVER and not definition.action and not definition.clientAction then
		reject(id, "needs an action or a clientAction")
	end
end

local function compileClasses(classes)
	if not classes then return nil end

	local exact, prefixes = {}, {}

	for _, class in ipairs(classes) do
		if string.sub(class, -1) == WILDCARD then
			prefixes[#prefixes + 1] = string.sub(class, 1, -2)
		else
			exact[class] = true
		end
	end

	return {exact = exact, prefixes = prefixes}
end

local function matchesClass(classMatch, class)
	if classMatch.exact[class] then return true end

	local prefixes = classMatch.prefixes

	for i = 1, #prefixes do
		if string.sub(class, 1, #prefixes[i]) == prefixes[i] then return true end
	end

	return false
end

local function byOrder(left, right)
	if left.order ~= right.order then return left.order < right.order end

	return left.id < right.id
end

function Interactions:Rebuild()
	local sorted = {}

	for _, definition in pairs(self.registry) do
		sorted[#sorted + 1] = definition
	end

	table.sort(sorted, byOrder)
	self.sorted = sorted
end

function Interactions:Register(id, definition)
	validate(id, definition)

	definition.id = id
	definition.order = definition.order or DEFAULT_ORDER
	definition.target = definition.target or DEFAULT_KIND
	definition.classMatch = compileClasses(definition.classes)
	self.registry[id] = definition
	Net:Intern(id)
	self:Rebuild()
	Events:Emit("InteractionRegistered", definition)

	return definition
end

function Interactions:Remove(id)
	local definition = self.registry[id]
	if not definition then return false end

	self.registry[id] = nil
	self:Rebuild()
	Events:Emit("InteractionRemoved", definition)

	return true
end

function Interactions:Get(id)
	return self.registry[id]
end

function Interactions:GetAll()
	local list = {}

	for i, definition in ipairs(self.sorted) do
		list[i] = definition
	end

	return list
end

function Interactions:RegisterTargetKind(kind, matcher)
	if not isstring(kind) or kind == "" then
		error("a target kind needs a non-empty string name", 2)
	end

	if not isfunction(matcher) then
		error(string.format("target kind '%s' needs a matcher function", kind), 2)
	end

	self.kinds[kind] = matcher
	self.warnedKinds[kind] = nil
	Events:Emit("InteractionKindRegistered", kind)
end

function Interactions:HasTargetKind(kind)
	return self.kinds[kind] ~= nil
end

function Interactions:WarnUnknownKind(definition)
	local kind = definition.target
	if self.warnedKinds[kind] then return end

	self.warnedKinds[kind] = true
	MODULE:Warn("interaction '%s' targets the kind '%s', which nothing has registered yet", definition.id, kind)
end

function Interactions:IsEnabled(definition)
	return not Defaults:IsDisabled(DEFAULTS_BUCKET, definition.id)
end

function Interactions:MatchesTarget(definition, target)
	local matcher = self.kinds[definition.target]

	if not matcher then
		self:WarnUnknownKind(definition)

		return false
	end

	if not matcher(target) then return false end
	if not definition.classMatch then return true end

	return matchesClass(definition.classMatch, target:GetClass())
end

function Interactions:RangeOf(definition)
	return definition.range or Config:Get("interaction.range")
end

function Interactions:MaxRange()
	local furthest = Config:Get("interaction.range")
	local sorted = self.sorted

	for i = 1, #sorted do
		local range = sorted[i].range

		if range and range > furthest then
			furthest = range
		end
	end

	return furthest
end

function Interactions:IsWithinRange(ply, target, range)
	local origin = ply:GetShootPos()

	return origin:DistToSqr(target:NearestPoint(origin)) <= range * range
end

function Interactions:IsAllowed(ply, definition)
	local node = definition.permission
	if not node then return true end

	return DarkRP.Permissions:Has(ply, node)
end

function Interactions:IsAvailable(definition, ply, target)
	if not self:IsEnabled(definition) then return false end
	if not self:MatchesTarget(definition, target) then return false end
	if not self:IsWithinRange(ply, target, self:RangeOf(definition)) then return false end
	if not self:IsAllowed(ply, definition) then return false end
	if definition.filter and not definition.filter(ply, target) then return false end

	return true
end

function Interactions:GetAvailable(ply, target)
	local available = {}
	if not IsValid(ply) or not IsValid(target) then return available end

	local sorted = self.sorted

	for i = 1, #sorted do
		local ok, visible = xpcall(self.IsAvailable, reportCallbackError, self, sorted[i], ply, target)

		if ok and visible then
			available[#available + 1] = sorted[i]
		end
	end

	return available
end

function Interactions:Describe()
	local rows = {}

	for i, definition in ipairs(self.sorted) do
		rows[i] = {
			id = definition.id,
			label = definition.label,
			target = definition.target,
			classes = definition.classes,
			order = definition.order,
			range = self:RangeOf(definition),
			permission = definition.permission,
			cooldown = definition.cooldown,
			prompt = definition.prompt and definition.prompt.type or nil,
			hasFilter = definition.filter ~= nil,
			hasCanUse = definition.canUse ~= nil,
			hasAction = definition.action ~= nil,
			hasClientAction = definition.clientAction ~= nil,
			kindRegistered = self.kinds[definition.target] ~= nil,
			enabled = self:IsEnabled(definition),
		}
	end

	return rows
end

Interactions:RegisterTargetKind("player", function(entity)
	return entity:IsPlayer()
end)

Interactions:RegisterTargetKind("entity", function(entity)
	return not entity:IsPlayer() and not entity:IsWorld()
end)

Interactions:RegisterTargetKind("vehicle", function(entity)
	return entity:IsVehicle()
end)
