local MODULE = DarkRP.Modules:Get("playerdata")
local PlayerData = MODULE:Service("PlayerData")

local Database = DarkRP.Database
local Events = DarkRP.Events
local Net = DarkRP.Net
local Util = DarkRP.Util
local Vars = DarkRP.Vars
local Config = DarkRP.Config
local Lang = DarkRP.Lang
local PLAYERS_TABLE = "darkrp_players"
local DATA_TABLE = "darkrp_player_data"
local SEARCH_LIMIT = 25

PlayerData.loaders = PlayerData.loaders or {}
PlayerData.loaderOrder = PlayerData.loaderOrder or {}
PlayerData.sessions = PlayerData.sessions or {}
PlayerData.unloading = PlayerData.unloading or {}
PlayerData.online = PlayerData.online or {}

MODULE:Table(PLAYERS_TABLE, {
	columns = {
		{"steamid", "steamid"},
		{"name", "string", length = 64},
		{"rp_name", "string", length = 64, nullable = true},
		{"first_seen", "time"},
		{"last_seen", "time"},
		{"playtime", "bigint"},
	},
	primary = {"steamid"},
	indexes = {{"rp_name"}, {"name"}},
})

MODULE:Table(DATA_TABLE, {
	columns = {
		{"steamid", "steamid"},
		{"data_key", "string", length = 64},
		{"value", "text"},
	},
	primary = {"steamid", "data_key"},
})

function PlayerData:RegisterLoader(id, run)
	if not self.loaders[id] then
		self.loaderOrder[#self.loaderOrder + 1] = id
	end

	self.loaders[id] = run
end

function PlayerData:GetSession(ply)
	return self.sessions[ply]
end

function PlayerData:HasSession(steamId)
	return self.online[steamId] ~= nil
end

function PlayerData:GetOnline(steamId)
	local ply = self.online[steamId]

	return IsValid(ply) and ply or nil
end

function PlayerData:IsLoaded(ply)
	local session = self.sessions[ply]

	return session ~= nil and session.loaded
end

function PlayerData:IsReady(ply)
	local session = self.sessions[ply]

	return session ~= nil and session.ready == true
end

function PlayerData:WhenLoaded(ply, callback)
	local session = self.sessions[ply]
	if not session then return end

	if session.loaded then
		callback(ply)

		return
	end

	session.waiters[#session.waiters + 1] = callback
end

function PlayerData:Get(ply, key, default)
	local session = self.sessions[ply]
	local value = session and session.data[key]
	if value == nil then return default end

	return value
end

function PlayerData:Set(ply, key, value)
	local session = self.sessions[ply]
	if not session or not session.loaded then return false end

	session.data[key] = value

	if value == nil then
		Database:QueueDelete(DATA_TABLE, {steamid = session.steamId, data_key = key})
	else
		Database:QueueUpsert(DATA_TABLE, {
			steamid = session.steamId,
			data_key = key,
			value = util.TableToJSON({value = value}),
		})
	end

	return true
end

function PlayerData:GetStored(steamId, key, callback)
	Database:First(DATA_TABLE, {where = {steamid = steamId, data_key = key}}, function(row)
		local decoded = row and util.JSONToTable(row.value)

		callback(decoded and decoded.value)
	end, function() callback(nil) end)
end

function PlayerData:GetProfile(ply)
	local session = self.sessions[ply]

	return session and session.profile
end

function PlayerData:GetPlaytime(ply)
	local session = self.sessions[ply]
	if not session or not session.profile then return 0 end

	return session.basePlaytime + (os.time() - session.joinedAt)
end

function PlayerData:IsNew(ply)
	local session = self.sessions[ply]

	return session ~= nil and session.isNew == true
end

function PlayerData:Lookup(steamId, callback)
	Database:First(PLAYERS_TABLE, {where = {steamid = steamId}}, callback, function() callback(nil) end)
end

function PlayerData:Search(text, callback)
	local pattern = "%" .. text .. "%"

	Database:Select(PLAYERS_TABLE, {
		where = {"name LIKE ? OR rp_name LIKE ? OR steamid = ?", pattern, pattern, text},
		order = "last_seen DESC",
		limit = SEARCH_LIMIT,
	}, callback, function() callback({}) end)
end

function PlayerData:SaveProfile(session)
	local profile = session.profile
	if not profile then return end

	profile.last_seen = os.time()
	profile.playtime = session.basePlaytime + (os.time() - session.joinedAt)
	Database:QueueUpsert(PLAYERS_TABLE, profile)
end

function PlayerData:TryReady(ply, session)
	if session.ready or not session.loaded or not session.clientReady then return end

	session.ready = true
	Events:Emit("PlayerReady", ply)
end

function PlayerData:Release(steamId)
	if self:HasSession(steamId) then return end

	Events:Emit("PlayerDataUnloaded", steamId)
end

function PlayerData:Fail(ply, session, reason)
	if self.sessions[ply] ~= session then return end

	MODULE:Error("could not load data for %s (%s)", session.steamId, reason)
	self.sessions[ply] = nil
	self.online[session.steamId] = nil
	Events:Emit("PlayerDataFailed", ply, session.steamId, reason)
	self:Release(session.steamId)
	ply:Kick(Lang:Get("core.data_failed"))
end

function PlayerData:Finish(ply, session)
	if not IsValid(ply) or self.sessions[ply] ~= session then return end

	MODULE:RemoveTimer("load-timeout-" .. session.steamId)

	if session.failed then
		self:Fail(ply, session, "a loader reported a failure")

		return
	end

	session.loaded = true
	Net:SetReady(ply, true)
	Events:Emit("PlayerDataLoaded", ply, session.steamId)

	local waiters = session.waiters

	session.waiters = {}

	for i = 1, #waiters do
		waiters[i](ply)
	end

	self:TryReady(ply, session)
end

function PlayerData:RunLoaders(ply, session)
	if not IsValid(ply) or self.sessions[ply] ~= session then return end

	local tasks = {}

	for _, id in ipairs(self.loaderOrder) do
		local run = self.loaders[id]

		tasks[#tasks + 1] = function(finish)
			local settled = false

			run(ply, session.steamId, function(ok)
				if settled then return end

				settled = true
				session.failed = session.failed or ok == false
				finish()
			end)
		end
	end

	Util.Parallel(tasks, function()
		if self.sessions[ply] ~= session then
			self:Release(session.steamId)
		end

		self:Finish(ply, session)
	end)
end

function PlayerData:Begin(ply)
	local steamId = ply:SteamID64()

	local session = {
		steamId = steamId,
		loaded = false,
		clientReady = ply:IsBot(),
		data = {},
		waiters = {},
		joinedAt = os.time(),
		basePlaytime = 0,
	}

	self.sessions[ply] = session
	self.online[steamId] = ply
	Net:SetReady(ply, false)
	Events:Emit("PlayerDataLoading", ply, steamId)

	MODULE:Timer("load-timeout-" .. steamId, Config:Get("players.loadTimeout"), 1, function()
		if not IsValid(ply) or session.loaded then return end

		self:Fail(ply, session, "timed out")
	end)

	local function load()
		if not IsValid(ply) or self.sessions[ply] ~= session then return end

		self:RunLoaders(ply, session)
	end

	local function start()
		Database:OnReady(function() Database:Flush(load) end)
	end

	local pendingUnload = self.unloading[steamId]

	if pendingUnload then
		pendingUnload[#pendingUnload + 1] = start

		return
	end

	start()
end

function PlayerData:End(ply)
	local session = self.sessions[ply]
	if not session then return end

	self.sessions[ply] = nil
	MODULE:RemoveTimer("load-timeout-" .. session.steamId)

	if self.online[session.steamId] == ply then
		self.online[session.steamId] = nil
	end

	if not session.loaded then
		self:Release(session.steamId)

		return
	end

	Events:Emit("PlayerDataUnloading", ply, session.steamId)
	self:SaveProfile(session)

	local waiters = {}

	self.unloading[session.steamId] = waiters

	Database:Flush(function()
		if self.unloading[session.steamId] == waiters then
			self.unloading[session.steamId] = nil
		end

		Events:Emit("PlayerDataUnloaded", session.steamId)

		for i = 1, #waiters do
			waiters[i]()
		end
	end)
end

PlayerData:RegisterLoader("profile", function(ply, steamId, done)
	Database:First(PLAYERS_TABLE, {where = {steamid = steamId}}, function(row)
		local session = PlayerData.sessions[ply]

		if not session then
			done(false)

			return
		end

		local now = os.time()

		session.isNew = row == nil
		session.profile = row or {steamid = steamId, first_seen = now, playtime = 0}
		session.profile.name = ply:SteamName()
		session.basePlaytime = session.profile.playtime or 0
		PlayerData:SaveProfile(session)

		if session.profile.rp_name and Config:Get("players.customNames") then
			Vars:Set(ply, "name", session.profile.rp_name)
		end

		done(true)
	end, function() done(false) end)
end)

PlayerData:RegisterLoader("data", function(ply, steamId, done)
	Database:Select(DATA_TABLE, {where = {steamid = steamId}}, function(rows)
		local session = PlayerData.sessions[ply]

		if not session then
			done(false)

			return
		end

		for _, row in ipairs(rows) do
			local stored = util.JSONToTable(row.value or "")

			if stored then
				session.data[row.data_key] = stored.value
			end
		end

		done(true)
	end, function() done(false) end)
end)

MODULE:Hook("PlayerInitialSpawn", "begin-session", function(ply)
	PlayerData:Begin(ply)
end)

MODULE:Hook("PlayerDisconnected", "end-session", function(ply)
	PlayerData:End(ply)
end)

MODULE:On("PlayerClientReady", "mark-client-ready", function(ply)
	local session = PlayerData.sessions[ply]
	if not session then return end

	session.clientReady = true
	PlayerData:TryReady(ply, session)
end)

MODULE:On("ServerShutdown", "save-everyone", function()
	for ply, session in pairs(PlayerData.sessions) do
		if session.loaded then
			Events:Emit("PlayerDataUnloading", ply, session.steamId)
			PlayerData:SaveProfile(session)
		end
	end
end)

Config:Bind("players.saveInterval", "playerdata/save-interval", function(interval)
	MODULE:Timer("periodic-save", interval, 0, function()
		for _, session in pairs(PlayerData.sessions) do
			if session.loaded then
				PlayerData:SaveProfile(session)
			end
		end
	end)
end)
