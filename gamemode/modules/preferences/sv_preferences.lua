local MODULE = DarkRP.Modules:Get("preferences")
local Preferences = DarkRP.Preferences

local Database = DarkRP.Database
local Net = DarkRP.Net
local PlayerData = DarkRP.PlayerData
local TABLE_NAME = "darkrp_preferences"

Preferences.values = Preferences.values or setmetatable({}, {__mode = "k"})

MODULE:Table(TABLE_NAME, {
	columns = {
		{"steamid", "steamid"},
		{"pref_key", "string", length = 64},
		{"value", "string", length = 255},
	},
	primary = {"steamid", "pref_key"},
})

function Preferences:Get(ply, key)
	local store = self.values[ply]
	local value = store and store[key]
	if value ~= nil then return value end

	local definition = self.definitions[key]

	return definition and definition.default
end

function Preferences:Store(ply, key, value)
	local store = self.values[ply]
	if not store then return false end

	store[key] = value

	Database:QueueUpsert(TABLE_NAME, {
		steamid = ply:SteamID64(),
		pref_key = key,
		value = util.TableToJSON({value = value}),
	})

	self:Announce(key, value, ply)

	return true
end

function Preferences:Set(ply, key, value)
	local ok, normalized = self:Normalize(key, value)
	if not ok or not self:Store(ply, key, normalized) then return false end

	Net:Send("preferences/sync", ply, {{key = key, value = normalized}})

	return true
end

function Preferences:Sync(ply)
	local entries = {}

	for key, value in pairs(self.values[ply] or {}) do
		entries[#entries + 1] = {key = key, value = value}
	end

	Net:Send("preferences/sync", ply, entries)
end

PlayerData:RegisterLoader("preferences", function(ply, steamId, done)
	Database:Select(TABLE_NAME, {where = {steamid = steamId}}, function(rows)
		if not IsValid(ply) then
			done(false)

			return
		end

		local store = {}

		for _, row in ipairs(rows) do
			local stored = util.JSONToTable(row.value or "")
			local ok, normalized = Preferences:Normalize(row.pref_key, stored and stored.value)

			if ok then
				store[row.pref_key] = normalized
			end
		end

		Preferences.values[ply] = store
		done(true)
	end, function() done(false) end)
end)

MODULE:Receive("preferences/set", function(ply, entry)
	local ok, normalized = Preferences:Normalize(entry.key, entry.value)
	if not ok then return end

	Preferences:Store(ply, entry.key, normalized)
end)

MODULE:On("PlayerReady", "sync-preferences", function(ply)
	Preferences:Sync(ply)
end)
