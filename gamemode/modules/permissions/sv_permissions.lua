local MODULE = DarkRP.Modules:Get("permissions")
local Permissions = DarkRP.Permissions

local Net = DarkRP.Net
local Vars = DarkRP.Vars
local Config = DarkRP.Config
local Events = DarkRP.Events
local PlayerData = DarkRP.PlayerData
local Database = DarkRP.Database
local Util = DarkRP.Util
local MAX_DEPTH = Permissions.MAX_DEPTH
local PERMANENT = 0
local RESYNC_DELAY = 0.1
local NATIVE_GROUP_KEY = "native_group"

Permissions.records = Permissions.records or {}

local function isActive(expires, now)
	return expires == PERMANENT or expires > now
end

local function lookup(permissions, candidates)
	for i = 1, #candidates do
		local value = permissions[candidates[i]]
		if value ~= nil then return value end
	end
end

function Permissions:GroupVerdict(groupId, node, candidates)
	local definition = self.nodes[node]
	local default = definition and definition.default
	local current = self.groups[groupId]
	local depth = 0

	while current and depth < MAX_DEPTH do
		local value = lookup(current.permissions, candidates)
		if value ~= nil then return value end
		if default == true or current.id == default then return true end

		current = self.groups[current.parent]
		depth = depth + 1
	end
end

function Permissions:OverrideVerdict(record, candidates, now)
	for i = 1, #candidates do
		local override = record.overrides[candidates[i]]
		if override and isActive(override.expires, now) then return override.allow end
	end
end

function Permissions:Evaluate(record, node)
	local candidates = self:Candidates(node)
	local now = os.time()
	local override = self:OverrideVerdict(record, candidates, now)
	if override ~= nil then return override end

	local verdict, verdictWeight = false, -1

	for groupId, expires in pairs(record.groups) do
		local group = self.groups[groupId]
		local value

		if group and isActive(expires, now) then
			value = self:GroupVerdict(groupId, node, candidates)
		end

		if value ~= nil and group.weight > verdictWeight then
			verdict, verdictWeight = value, group.weight
		end
	end

	return verdict
end

function Permissions:GetRecord(identity)
	local steamId = DarkRP.Util.SteamId64(identity)

	return steamId and self.records[steamId]
end

function Permissions:Has(ply, node)
	if not IsValid(ply) then return true end

	local record = self.records[ply:SteamID64()]
	if not record then return false end

	local cached = record.cache[node]
	if cached ~= nil then return cached end

	local verdict = self:Evaluate(record, node)

	record.cache[node] = verdict

	return verdict
end

function Permissions:PrimaryOf(record)
	local now = os.time()
	local primary

	for groupId, expires in pairs(record.groups) do
		local group = self.groups[groupId]
		local better = group and isActive(expires, now) and (not primary or group.weight > primary.weight)

		if better then
			primary = group
		end
	end

	return primary and primary.id or Config:Get("permissions.defaultGroup")
end

function Permissions:Granted(ply)
	local granted = {}

	for node in pairs(self.nodes) do
		if self:Has(ply, node) then
			granted[#granted + 1] = node
		end
	end

	return granted
end

function Permissions:Sync(ply)
	if not PlayerData:IsReady(ply) then return end

	Net:Send("permissions/grants", ply, self:Granted(ply))
end

function Permissions:GroupList()
	local list = {}

	for _, group in ipairs(self:GetGroups()) do
		list[#list + 1] = {
			id = group.id,
			name = group.name,
			parent = group.parent or "",
			weight = group.weight,
			color = group.color,
		}
	end

	return list
end

function Permissions:SyncGroups(target)
	if target then
		Net:Send("permissions/groups", target, self:GroupList())

		return
	end

	Net:Broadcast("permissions/groups", self:GroupList())
end

function Permissions:Refresh(ply)
	local record = self.records[ply:SteamID64()]
	if not record then return end

	record.cache = {}
	record.groups[Config:Get("permissions.defaultGroup")] = PERMANENT

	local primary = self:PrimaryOf(record)
	local previous = Vars:Get(ply, "group")

	Vars:Set(ply, "group", primary)
	ply:SetUserGroup(primary)
	self:Sync(ply)

	if previous ~= primary then
		Events:Emit("PlayerGroupChanged", ply, primary, previous)
	end
end

local function weightOfGroup(groupId)
	local group = groupId and Permissions.groups[groupId]

	return group and group.weight or 0
end

local function nativeWeight(steamId, callback)
	if not Config:Get("permissions.trustNativeGroups") then
		callback(0)

		return
	end

	local listed = util.GetUserGroups()[util.SteamIDFrom64(steamId)]

	PlayerData:GetStored(steamId, NATIVE_GROUP_KEY, function(remembered)
		callback(math.max(weightOfGroup(listed and listed.group), weightOfGroup(remembered)))
	end)
end

function Permissions:StoredWeight(record)
	local weight, now = 0, os.time()

	for groupId, expires in pairs(record.groups) do
		local group = self.groups[groupId]

		if group and isActive(expires, now) then
			weight = math.max(weight, group.weight)
		end
	end

	return weight
end

function Permissions:WeightOf(identity, callback)
	local steamId = Util.SteamId64(identity)
	local ply = steamId and self:OnlinePlayer(steamId)

	if ply then
		callback(self:GetWeight(ply))

		return
	end

	if not steamId then
		callback(nil)

		return
	end

	Database:Flush(function()
		self:LoadRecord(steamId, function(record)
			if record.failed then
				callback(nil)

				return
			end

			nativeWeight(steamId, function(native)
				callback(math.max(self:StoredWeight(record), native))
			end)
		end)
	end)
end

function Permissions:Outranks(actor, identity, callback)
	local byPlayer = IsValid(actor)

	if not byPlayer or actor:SteamID64() == Util.SteamId64(identity) then
		callback(true)

		return
	end

	self:WeightOf(identity, function(weight)
		if not IsValid(actor) or weight == nil then
			callback(false)

			return
		end

		local own = self:GetWeight(actor)

		callback(own > weight or (own == weight and Config:Get("permissions.equalRankTargeting") == true))
	end)
end

MODULE:On("PlayerDataLoaded", "remember-native-group", function(ply)
	local native = ply:IsListenServerHost() and "superadmin" or ply:GetUserGroup()
	local known = Permissions.groups[native] and native or nil

	if PlayerData:Get(ply, NATIVE_GROUP_KEY) ~= known then
		PlayerData:Set(ply, NATIVE_GROUP_KEY, known)
	end
end)

function Permissions:InvalidateAll()
	MODULE:Timer("resync", RESYNC_DELAY, 1, function()
		for _, ply in player.Iterator() do
			self:Refresh(ply)
		end
	end)
end

function Permissions:OnlinePlayer(steamId)
	local ply = PlayerData:GetOnline(steamId)
	if not ply or not self.records[steamId] then return end

	return ply
end

function Permissions:Sweep()
	local now = os.time()

	for steamId, record in pairs(self.records) do
		local expired = self:RemoveExpired(steamId, record, now)
		local ply = expired and self:OnlinePlayer(steamId)

		if ply then
			self:Refresh(ply)
			Events:Emit("PlayerAccessExpired", ply)
		end
	end
end

MODULE:On("PlayerReady", "sync-permissions", function(ply)
	Permissions:SyncGroups(ply)
	Permissions:Sync(ply)
end)

MODULE:On("PlayerDataUnloaded", "forget-record", function(steamId)
	if PlayerData:HasSession(steamId) then return end

	Permissions.records[steamId] = nil
end)

MODULE:On("PlayerAccessExpired", "notify-expiry", function(ply)
	local notify = DarkRP.Services:Get("Notify")
	if not notify then return end

	notify:Send(ply, {type = "warning", phrase = "permissions.expired"})
end)

Config:Bind("permissions.sweepInterval", "permissions/sweep", function(interval)
	MODULE:Timer("sweep", interval, 0, function() Permissions:Sweep() end)
end)
