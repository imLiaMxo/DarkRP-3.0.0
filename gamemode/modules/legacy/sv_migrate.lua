local MODULE = DarkRP.Modules:Get("legacy")
local Legacy = DarkRP.Legacy

local Database = DarkRP.Database
local Economy = DarkRP.Economy
local Currency = DarkRP.Currency
local Commands = DarkRP.Commands
local Events = DarkRP.Events
local Util = DarkRP.Util
local PAGE_SIZE = 500
local STEAMID64_PATTERN = "^7656119%d%d%d%d%d%d%d%d%d%d$"
local DRY_WORDS = {dry = true, dryrun = true, test = true}
local LEGACY_PLAYERS = "darkrp_player"
local LEGACY_IDENTITIES = "playerinformation"
local LEGACY_DOORS = "darkrp_door"
local LEGACY_DOOR_GROUPS = "darkrp_doorgroups"
local LEGACY_JAIL = "darkrp_jailpositions"

local function tableExists(name, callback)
	local sqlite = Database:Dialect() == "sqlite"
	local query = sqlite and "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?" or "SHOW TABLES LIKE ?"

	Database:Query(query, {name}, function(rows)
		callback(#rows > 0)
	end, function() callback(false) end)
end

local function selectAll(name, callback)
	Database:Query("SELECT * FROM " .. name, nil, callback, function() callback({}) end)
end

local function resolveSteamId(uid, identities)
	local text = tostring(uid)

	if string.match(text, STEAMID64_PATTERN) then return text end

	return Util.SteamId64(identities[text] or "")
end

local function truthy(value)
	return value == 1 or value == "1" or value == true
end

function Legacy:ImportPlayerPage(rows, identities, state, done)
	local wanted, order = {}, {}

	for _, row in ipairs(rows) do
		local steamId = resolveSteamId(row.uid, identities)

		if steamId and not wanted[steamId] then
			wanted[steamId] = row
			order[#order + 1] = steamId
		elseif not steamId then
			state.unresolved = state.unresolved + 1
		end
	end

	Database:Select(Economy.ACCOUNTS_TABLE, {
		where = {owner_type = "player", type = "wallet", owner_id = order},
		columns = {"owner_id"},
	}, function(existing)
		for _, account in ipairs(existing) do
			wanted[account.owner_id] = nil
			state.present = state.present + 1
		end

		for _, steamId in ipairs(order) do
			if wanted[steamId] then
				self:ImportPlayer(steamId, wanted[steamId], state)
			end
		end

		done()
	end, function() done() end)
end

function Legacy:ImportPlayer(steamId, row, state)
	local balance = Currency:ToMinor(tonumber(row.wallet) or 0) or 0
	local now = os.time()
	local name = row.rpname ~= "NULL" and row.rpname or nil

	state.imported = state.imported + 1

	if state.dry then return end

	local accountId = Database:NextId()

	Database:QueueUpsert("darkrp_players", {
		steamid = steamId,
		name = name or "",
		rp_name = name,
		first_seen = now,
		last_seen = now,
		playtime = 0,
	})

	Database:QueueUpsert(Economy.ACCOUNTS_TABLE, {
		id = accountId,
		owner_type = "player",
		owner_id = steamId,
		type = "wallet",
		name = "Wallet",
		balance = math.max(balance, 0),
		frozen = false,
		created_at = now,
	})

	Database:QueueInsert(Economy.LEDGER_TABLE, {
		created_at = now,
		to_account = accountId,
		amount = math.max(balance, 0),
		reason = "legacy_migration",
		source = "legacy",
		to_balance = math.max(balance, 0),
		idem_key = "legacy:" .. steamId,
	})
end

function Legacy:ImportPlayers(state, done)
	local identities = {}

	local function page(offset)
		local query = "SELECT uid, rpname, wallet FROM " .. LEGACY_PLAYERS .. " LIMIT ? OFFSET ?"

		Database:Query(query, {PAGE_SIZE, offset}, function(rows)
			if #rows == 0 then
				done()

				return
			end

			self:ImportPlayerPage(rows, identities, state, function()
				Database:Flush(function() page(offset + PAGE_SIZE) end)
			end)
		end, function() done() end)
	end

	tableExists(LEGACY_IDENTITIES, function(found)
		if not found then
			page(0)

			return
		end

		selectAll(LEGACY_IDENTITIES, function(rows)
			for _, row in ipairs(rows) do
				identities[tostring(row.uid)] = row.steamID
			end

			page(0)
		end)
	end)
end

function Legacy:ImportDoors(state, done)
	local doors = {}

	local function keyOf(row)
		return tostring(row.map) .. "|" .. tostring(row.idx)
	end

	local function entry(row)
		local key = keyOf(row)

		doors[key] = doors[key] or {map = row.map, door_id = tonumber(row.idx), unownable = false}

		return doors[key]
	end

	local function write()
		for _, door in pairs(doors) do
			state.doors = state.doors + 1

			if not state.dry and door.door_id then
				Database:QueueUpsert("darkrp_doors", door)
			end
		end

		done()
	end

	local function readGroups()
		tableExists(LEGACY_DOOR_GROUPS, function(found)
			if not found then
				write()

				return
			end

			selectAll(LEGACY_DOOR_GROUPS, function(rows)
				for _, row in ipairs(rows) do
					entry(row).door_group = self:Slug(row.doorgroup)
				end

				write()
			end)
		end)
	end

	tableExists(LEGACY_DOORS, function(found)
		if not found or not Database.tables.darkrp_doors then
			done()

			return
		end

		selectAll(LEGACY_DOORS, function(rows)
			for _, row in ipairs(rows) do
				local door = entry(row)

				door.unownable = truthy(row.isDisabled)
				door.title = row.title ~= "NULL" and row.title or nil
			end

			readGroups()
		end)
	end)
end

function Legacy:ImportJail(state, done)
	local target = "darkrp_jail_positions"

	tableExists(LEGACY_JAIL, function(found)
		if not found or not Database.tables[target] then
			done()

			return
		end

		Database:Count(target, nil, function(existing)
			if existing > 0 then
				done()

				return
			end

			selectAll(LEGACY_JAIL, function(rows)
				for _, row in ipairs(rows) do
					state.jail = state.jail + 1

					if not state.dry then
						Database:QueueInsert(target, {
							id = Database:NextId(),
							map = row.map,
							pos_x = tonumber(row.x) or 0,
							pos_y = tonumber(row.y) or 0,
							pos_z = tonumber(row.z) or 0,
						})
					end
				end

				done()
			end)
		end, function() done() end)
	end)
end

function Legacy:Migrate(options, callback)
	local state = {dry = options.dry == true, imported = 0, present = 0, unresolved = 0, doors = 0, jail = 0}

	tableExists(LEGACY_PLAYERS, function(found)
		if not found then
			callback(nil)

			return
		end

		Util.Series({
			function(advance) self:ImportPlayers(state, advance) end,
			function(advance) self:ImportDoors(state, advance) end,
			function(advance) self:ImportJail(state, advance) end,
			function(advance) Database:Flush(advance) end,
		}, function()
			Events:Emit("Audit", "legacy", "migrated", {actor = options.actor, data = state})
			callback(state)
		end)
	end)
end

MODULE:Command("migratelegacy", {
	description = "Import DarkRP 2 wallets, names, door settings and jail positions. Add \"dry\" to preview.",
	permission = "legacy.migrate",
	audit = true,
	args = {{name = "mode", type = "string", optional = true}},
	run = function(actor, args)
		local dry = DRY_WORDS[string.lower(args.mode or "")] == true

		Commands:Reply(actor, "info", "legacy.migrate_start", dry and DarkRP.L("legacy.migrate_dry") or "")

		Legacy:Migrate({dry = dry, actor = actor}, function(state)
			if not state then
				Commands:Reply(actor, "warning", "legacy.migrate_none")

				return
			end

			Commands:Reply(actor, "info", "legacy.migrate_players", state.imported, state.present, state.unresolved)
			Commands:Reply(actor, "info", "legacy.migrate_doors", state.doors)
			Commands:Reply(actor, "info", "legacy.migrate_jail", state.jail)
			Commands:Reply(actor, "success", "legacy.migrate_done")
		end)
	end,
})
