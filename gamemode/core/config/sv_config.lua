local Config = DarkRP.Config

local Net = DarkRP.Net
local Events = DarkRP.Events
local Log = DarkRP.Log
local TABLE_NAME = "darkrp_config"

local function replicatedKeys()
	local keys = {}

	for key, definition in pairs(Config.definitions) do
		if definition.replicated and Config.sources[key] ~= "default" then
			keys[#keys + 1] = key
		end
	end

	return keys
end

local function persist(key, value)
	DarkRP.Database:QueueUpsert(TABLE_NAME, {
		config_key = key,
		value = util.TableToJSON({value = value}),
	})
end

function Config:Forget(key)
	DarkRP.Database:QueueDelete(TABLE_NAME, {config_key = key})
end

function Config:LoadPersisted(done)
	DarkRP.Database:Select(TABLE_NAME, nil, function(rows)
		for _, row in ipairs(rows) do
			local stored = util.JSONToTable(row.value or "")

			if stored and self.definitions[row.config_key] then
				self:Set(row.config_key, stored.value, {source = "runtime"})
			end
		end

		Log:Info("config", "applied %d persisted override(s)", #rows)

		if done then done() end
	end)
end

Events:On("ConfigChanged", "core/replicate-config", function(key, value, _, options)
	local definition = Config.definitions[key]

	if definition.replicated then
		Net:Broadcast("core/config-set", key)
	end

	if not options.persist then return end

	if Config.sources[key] == "default" then
		Config:Forget(key)
	else
		persist(key, value)
	end
end)

Events:On("PlayerClientReady", "core/sync-config", function(ply)
	Net:Send("core/config-sync", ply, replicatedKeys())
end)

Events:On("DatabaseReady", "core/load-config", function()
	Config:LoadPersisted()
end)

Events:On("ConfigReloaded", "core/reapply-persisted", function()
	if not DarkRP.Database:IsReady() then return end

	Config:LoadPersisted()
end)
