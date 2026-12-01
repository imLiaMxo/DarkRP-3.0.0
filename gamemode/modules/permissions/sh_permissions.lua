local MODULE = DarkRP.Modules:Get("permissions")
local Permissions = MODULE:Service("Permissions")

local Net = DarkRP.Net
local Vars = DarkRP.Vars
local Config = DarkRP.Config
local GROUP_ID_LENGTH = 32
local GROUP_NAME_LENGTH = 64
local WEIGHT_BITS = 16
local MAX_GROUPS = 255
local MAX_GRANTS = 2047
local MAX_DEPTH = 32
local PARENT_PATTERN = "^(.*)%.[^%.]+$"
local WILDCARD = "*"

Permissions.nodes = Permissions.nodes or {}
Permissions.groups = Permissions.groups or {}
Permissions.candidateCache = Permissions.candidateCache or {}
Permissions.MAX_DEPTH = MAX_DEPTH

MODULE:Var("group", {codec = Net.String(GROUP_ID_LENGTH), default = "user"})

MODULE:Config("permissions.defaultGroup", {
	type = "string",
	default = "user",
	category = "permissions",
	description = "Group every player belongs to.",
})

MODULE:Config("permissions.trustNativeGroups", {
	type = "boolean",
	default = true,
	category = "permissions",
	description = "Honour groups assigned through settings/users.txt when a matching group exists.",
})

MODULE:Config("permissions.equalRankTargeting", {
	type = "boolean",
	default = false,
	replicated = true,
	category = "permissions",
	description = "Allow staff to act on players of the same rank.",
})

MODULE:Config("permissions.sweepInterval", {
	type = "duration",
	default = 30,
	min = 5,
	category = "permissions",
	description = "Seconds between checks for expired temporary access.",
})

Net:Define("permissions/grants", {fields = {Net.Array(Net.LooseId, MAX_GRANTS)}})

Net:Define("permissions/groups", {
	fields = {
		Net.Array(Net.Struct({
			{"id", Net.String(GROUP_ID_LENGTH)},
			{"name", Net.String(GROUP_NAME_LENGTH)},
			{"parent", Net.String(GROUP_ID_LENGTH)},
			{"weight", Net.UInt(WEIGHT_BITS)},
			{"color", Net.Color},
		}), MAX_GROUPS),
	},
})

function Permissions:RegisterNode(id, definition)
	definition = definition or {}
	definition.id = id
	self.nodes[id] = definition
	Net:Intern(id)

	if self.InvalidateAll then
		self:InvalidateAll()
	end
end

function Permissions:GetNode(id)
	return self.nodes[id]
end

function Permissions:Candidates(node)
	local cached = self.candidateCache[node]
	if cached then return cached end

	local candidates = {node}
	local prefix = string.match(node, PARENT_PATTERN)

	while prefix do
		candidates[#candidates + 1] = prefix .. "." .. WILDCARD
		prefix = string.match(prefix, PARENT_PATTERN)
	end

	candidates[#candidates + 1] = WILDCARD
	self.candidateCache[node] = candidates

	return candidates
end

function Permissions:GetGroup(id)
	return self.groups[id]
end

function Permissions:GetGroups()
	local list = {}

	for _, group in pairs(self.groups) do
		list[#list + 1] = group
	end

	table.sort(list, function(left, right)
		if left.weight ~= right.weight then return left.weight > right.weight end

		return left.id < right.id
	end)

	return list
end

function Permissions:GroupInherits(groupId, ancestorId)
	local current = self.groups[groupId]
	local depth = 0

	while current and depth < MAX_DEPTH do
		if current.id == ancestorId then return true end

		current = self.groups[current.parent]
		depth = depth + 1
	end

	return false
end

function Permissions:GetPrimaryGroup(ply)
	return Vars:Get(ply, "group")
end

function Permissions:GetWeight(ply)
	local group = self.groups[Vars:Get(ply, "group")]

	return group and group.weight or 0
end

function Permissions:CanTarget(actor, target)
	if not IsValid(actor) or actor == target then return true end

	local actorWeight, targetWeight = self:GetWeight(actor), self:GetWeight(target)

	if actorWeight > targetWeight then return true end

	return actorWeight == targetWeight and Config:Get("permissions.equalRankTargeting")
end

Permissions:RegisterNode("permissions.manage", {
	description = "Create groups and change who has which permissions.",
	default = "superadmin",
})

Permissions:RegisterNode("permissions.view", {
	description = "Inspect the groups and permissions of other players.",
	default = "admin",
})
