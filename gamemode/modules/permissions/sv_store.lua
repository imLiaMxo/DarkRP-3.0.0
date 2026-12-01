local MODULE = DarkRP.Modules:Get("permissions")
local Permissions = DarkRP.Permissions

local Database = DarkRP.Database
local Events = DarkRP.Events
local Config = DarkRP.Config
local Util = DarkRP.Util
local PlayerData = DarkRP.PlayerData
local GROUPS_TABLE = "darkrp_groups"
local GROUP_PERMISSIONS_TABLE = "darkrp_group_permissions"
local PLAYER_GROUPS_TABLE = "darkrp_player_groups"
local PLAYER_PERMISSIONS_TABLE = "darkrp_player_permissions"
local PERMANENT = 0
local COLOR_PATTERN = "^(%d+),(%d+),(%d+)$"
local DEFAULT_COLOR = Color(200, 200, 200)

local DEFAULT_GROUPS = {
	{id = "user", name = "User", weight = 0, color = Color(200, 200, 200)},
	{id = "moderator", name = "Moderator", parent = "user", weight = 25, color = Color(90, 190, 120)},
	{id = "admin", name = "Admin", parent = "moderator", weight = 50, color = Color(80, 150, 240)},
	{id = "superadmin", name = "Super Admin", parent = "admin", weight = 100, color = Color(235, 90, 90), permissions = {["*"] = true}},
}

local PROTECTED_GROUPS = {user = true, superadmin = true}

MODULE:Table(GROUPS_TABLE, {
	columns = {
		{"id", "string", length = 32},
		{"name", "string", length = 64},
		{"parent", "string", length = 32, nullable = true},
		{"weight", "integer"},
		{"color", "string", length = 16},
	},
	primary = {"id"},
})

MODULE:Table(GROUP_PERMISSIONS_TABLE, {
	columns = {
		{"group_id", "string", length = 32},
		{"node", "string", length = 96},
		{"allow", "boolean"},
	},
	primary = {"group_id", "node"},
})

MODULE:Table(PLAYER_GROUPS_TABLE, {
	columns = {
		{"steamid", "steamid"},
		{"group_id", "string", length = 32},
		{"expires", "time"},
		{"granted_by", "steamid", nullable = true},
		{"granted_at", "time"},
	},
	primary = {"steamid", "group_id"},
})

MODULE:Table(PLAYER_PERMISSIONS_TABLE, {
	columns = {
		{"steamid", "steamid"},
		{"node", "string", length = 96},
		{"allow", "boolean"},
		{"expires", "time"},
		{"granted_by", "steamid", nullable = true},
		{"granted_at", "time"},
	},
	primary = {"steamid", "node"},
})

local function encodeColor(color)
	return color.r .. "," .. color.g .. "," .. color.b
end

local function decodeColor(text)
	local red, green, blue = string.match(text or "", COLOR_PATTERN)
	if not red then return DEFAULT_COLOR end

	return Color(tonumber(red), tonumber(green), tonumber(blue))
end

local function expiryFor(options)
	local duration = options and options.duration
	if not duration or duration <= 0 then return PERMANENT end

	return os.time() + duration
end

local function actorId(options)
	return options and Util.SteamId64(options.actor) or nil
end

local function audit(action, options, target, data)
	Events:Emit("Audit", "permissions", action, {actor = options and options.actor, target = target, data = data})
end

function Permissions:IsProtectedGroup(id)
	return PROTECTED_GROUPS[id] == true
end

function Permissions:SaveGroup(group)
	Database:QueueUpsert(GROUPS_TABLE, {
		id = group.id,
		name = group.name,
		parent = group.parent,
		weight = group.weight,
		color = encodeColor(group.color),
	})
end

function Permissions:CreateGroup(id, definition, options)
	if self.groups[id] then return false, "permissions.group_exists" end
	if definition.parent and not self.groups[definition.parent] then return false, "permissions.unknown_group" end

	local group = {
		id = id,
		name = definition.name or id,
		parent = definition.parent,
		weight = definition.weight or 0,
		color = definition.color or DEFAULT_COLOR,
		permissions = {},
	}

	self.groups[id] = group
	self:SaveGroup(group)

	for node, allow in pairs(definition.permissions or {}) do
		self:SetGroupPermission(id, node, allow)
	end

	self:InvalidateAll()
	self:SyncGroups()
	audit("group_created", options, id, {parent = group.parent, weight = group.weight})

	return true
end

function Permissions:UpdateGroup(id, changes, options)
	local group = self.groups[id]
	if not group then return false, "permissions.unknown_group" end

	local parent = changes.parent

	if parent and (not self.groups[parent] or self:GroupInherits(parent, id)) then
		return false, "permissions.unknown_group"
	end

	group.name = changes.name or group.name
	group.parent = parent or group.parent
	group.weight = changes.weight or group.weight
	group.color = changes.color or group.color
	self:SaveGroup(group)
	self:InvalidateAll()
	self:SyncGroups()
	audit("group_updated", options, id, {parent = group.parent, weight = group.weight})

	return true
end

function Permissions:DeleteGroup(id, options)
	local group = self.groups[id]

	if not group then return false, "permissions.unknown_group" end
	if PROTECTED_GROUPS[id] then return false, "permissions.group_protected" end

	for _, other in pairs(self.groups) do
		if other.parent == id then
			other.parent = group.parent
			self:SaveGroup(other)
		end
	end

	for _, record in pairs(self.records) do
		record.groups[id] = nil
	end

	self.groups[id] = nil
	Database:QueueDelete(GROUPS_TABLE, {id = id})
	Database:QueueDelete(GROUP_PERMISSIONS_TABLE, {group_id = id})
	Database:QueueDelete(PLAYER_GROUPS_TABLE, {group_id = id})
	self:InvalidateAll()
	self:SyncGroups()
	audit("group_deleted", options, id)

	return true
end

function Permissions:SetGroupPermission(groupId, node, allow, options)
	local group = self.groups[groupId]
	if not group then return false, "permissions.unknown_group" end

	group.permissions[node] = allow

	if allow == nil then
		Database:QueueDelete(GROUP_PERMISSIONS_TABLE, {group_id = groupId, node = node})
	else
		Database:QueueUpsert(GROUP_PERMISSIONS_TABLE, {group_id = groupId, node = node, allow = allow})
	end

	self:InvalidateAll()
	audit("group_permission", options, groupId, {node = node, allow = allow})

	return true
end

function Permissions:AfterMembershipChange(steamId)
	local ply = self:OnlinePlayer(steamId)
	if not ply then return end

	self:Refresh(ply)
end

function Permissions:AddToGroup(identity, groupId, options)
	local steamId = Util.SteamId64(identity)

	if not steamId then return false, "core.invalid_target" end
	if not self.groups[groupId] then return false, "permissions.unknown_group" end

	local expires = expiryFor(options)
	local record = self.records[steamId]

	if record then
		record.groups[groupId] = expires
	end

	Database:QueueUpsert(PLAYER_GROUPS_TABLE, {
		steamid = steamId,
		group_id = groupId,
		expires = expires,
		granted_by = actorId(options),
		granted_at = os.time(),
	})

	self:AfterMembershipChange(steamId)
	audit("group_added", options, steamId, {group = groupId, expires = expires})

	return true
end

function Permissions:RemoveFromGroup(identity, groupId, options)
	local steamId = Util.SteamId64(identity)
	if not steamId then return false, "core.invalid_target" end

	local record = self.records[steamId]

	if record then
		record.groups[groupId] = nil
	end

	Database:QueueDelete(PLAYER_GROUPS_TABLE, {steamid = steamId, group_id = groupId})
	self:AfterMembershipChange(steamId)
	audit("group_removed", options, steamId, {group = groupId})

	return true
end

function Permissions:SetGroup(identity, groupId, options)
	local steamId = Util.SteamId64(identity)

	if not steamId then return false, "core.invalid_target" end
	if not self.groups[groupId] then return false, "permissions.unknown_group" end

	local record = self.records[steamId]

	if record then
		record.groups = {}
	end

	Database:QueueDelete(PLAYER_GROUPS_TABLE, {steamid = steamId})

	return self:AddToGroup(steamId, groupId, options)
end

function Permissions:Grant(identity, node, options)
	local steamId = Util.SteamId64(identity)
	if not steamId then return false, "core.invalid_target" end

	local allow = not options or options.allow ~= false
	local expires = expiryFor(options)
	local record = self.records[steamId]

	if record then
		record.overrides[node] = {allow = allow, expires = expires}
	end

	Database:QueueUpsert(PLAYER_PERMISSIONS_TABLE, {
		steamid = steamId,
		node = node,
		allow = allow,
		expires = expires,
		granted_by = actorId(options),
		granted_at = os.time(),
	})

	self:AfterMembershipChange(steamId)
	audit(allow and "permission_granted" or "permission_denied", options, steamId, {node = node, expires = expires})

	return true
end

function Permissions:Revoke(identity, node, options)
	local steamId = Util.SteamId64(identity)
	if not steamId then return false, "core.invalid_target" end

	local record = self.records[steamId]

	if record then
		record.overrides[node] = nil
	end

	Database:QueueDelete(PLAYER_PERMISSIONS_TABLE, {steamid = steamId, node = node})
	self:AfterMembershipChange(steamId)
	audit("permission_revoked", options, steamId, {node = node})

	return true
end

function Permissions:RemoveExpired(steamId, record, now)
	local removed = false

	for groupId, expires in pairs(record.groups) do
		if expires ~= PERMANENT and expires <= now then
			record.groups[groupId] = nil
			Database:QueueDelete(PLAYER_GROUPS_TABLE, {steamid = steamId, group_id = groupId})
			removed = true
		end
	end

	for node, override in pairs(record.overrides) do
		if override.expires ~= PERMANENT and override.expires <= now then
			record.overrides[node] = nil
			Database:QueueDelete(PLAYER_PERMISSIONS_TABLE, {steamid = steamId, node = node})
			removed = true
		end
	end

	return removed
end

function Permissions:Describe(identity, callback)
	local steamId = Util.SteamId64(identity)
	local record = steamId and self.records[steamId]

	if record then
		callback(record)

		return
	end

	self:LoadRecord(steamId, callback)
end

function Permissions:LoadRecord(steamId, callback)
	local record = {groups = {}, overrides = {}, cache = {}}

	Util.Parallel({
		function(finish)
			Database:Select(PLAYER_GROUPS_TABLE, {where = {steamid = steamId}}, function(rows)
				for _, row in ipairs(rows) do
					record.groups[row.group_id] = row.expires
				end

				finish()
			end, function()
				record.failed = true
				finish()
			end)
		end,
		function(finish)
			Database:Select(PLAYER_PERMISSIONS_TABLE, {where = {steamid = steamId}}, function(rows)
				for _, row in ipairs(rows) do
					record.overrides[row.node] = {allow = row.allow, expires = row.expires}
				end

				finish()
			end, function()
				record.failed = true
				finish()
			end)
		end,
	}, function() callback(record) end)
end

function Permissions:SeedGroups()
	for _, definition in ipairs(DEFAULT_GROUPS) do
		self:CreateGroup(definition.id, definition)
	end

	MODULE:Info("created the default permission groups")
end

function Permissions:LoadGroups(done)
	Database:Select(GROUPS_TABLE, nil, function(groupRows)
		Database:Select(GROUP_PERMISSIONS_TABLE, nil, function(permissionRows)
			self.groups = {}

			for _, row in ipairs(groupRows) do
				self.groups[row.id] = {
					id = row.id,
					name = row.name,
					parent = row.parent,
					weight = row.weight,
					color = decodeColor(row.color),
					permissions = {},
				}
			end

			for _, row in ipairs(permissionRows) do
				local group = self.groups[row.group_id]

				if group then
					group.permissions[row.node] = row.allow
				end
			end

			if #groupRows == 0 then
				self:SeedGroups()
			end

			self.groupsLoaded = true
			self:InvalidateAll()
			if done then done() end
		end)
	end)
end

local function applyNativeGroup(ply, record)
	if not Config:Get("permissions.trustNativeGroups") then return end

	local native = ply:IsListenServerHost() and "superadmin" or ply:GetUserGroup()

	if Permissions.groups[native] and record.groups[native] == nil then
		record.groups[native] = PERMANENT
	end
end

PlayerData:RegisterLoader("permissions", function(ply, steamId, done)
	Permissions:LoadRecord(steamId, function(record)
		if record.failed or not IsValid(ply) then
			done(false)

			return
		end

		applyNativeGroup(ply, record)
		Permissions.records[steamId] = record
		Permissions:RemoveExpired(steamId, record, os.time())
		Permissions:Refresh(ply)
		done(true)
	end)
end)

MODULE:On("DatabaseReady", "load-groups", function()
	Permissions:LoadGroups()
end)

if Database:IsReady() then
	Permissions:LoadGroups()
end
