local Util = DarkRP.Util or {}

DarkRP.Util = Util

local DURATION_UNITS = {s = 1, m = 60, h = 3600, d = 86400, w = 604800, y = 31536000}
local DURATION_ORDER = {"y", "w", "d", "h", "m", "s"}
local DURATION_PATTERN = "(%d+%.?%d*)(%a?)"
local DEFAULT_DURATION_UNIT = "m"
local MAX_DURATION_PARTS = 2
local STEAMID64_PATTERN = "^%d%d%d%d%d%d%d%d%d%d%d%d%d%d%d%d%d$"
local STEAMID_PATTERN = "^STEAM_%d:%d:%d+$"
local USERID_PREFIX = "#"

local traceInput = {}
local traceOutput = {}

function Util.IsFinite(value)
	return value == value and value ~= math.huge and value ~= -math.huge
end

function Util.FormatId(id)
	return string.format("%.0f", id)
end

function Util.SteamId64(identity)
	if isstring(identity) then
		if string.match(identity, STEAMID64_PATTERN) then return identity end

		local upper = string.upper(identity)
		if string.match(upper, STEAMID_PATTERN) then return util.SteamIDTo64(upper) end

		return
	end

	if IsValid(identity) and identity:IsPlayer() then return identity:SteamID64() end
end

function Util.ParseDuration(text)
	if isnumber(text) then return text end
	if not isstring(text) then return end

	local total, matched = 0, false

	for amount, unit in string.gmatch(string.lower(text), DURATION_PATTERN) do
		local scale = DURATION_UNITS[unit == "" and DEFAULT_DURATION_UNIT or unit]
		if not scale then return end

		total = total + tonumber(amount) * scale
		matched = true
	end

	if not matched then return end

	return math.floor(total)
end

function Util.FormatDuration(seconds)
	local remaining = math.max(math.floor(seconds), 0)
	local parts = {}

	for _, unit in ipairs(DURATION_ORDER) do
		local scale = DURATION_UNITS[unit]
		local count = math.floor(remaining / scale)

		if count > 0 and #parts < MAX_DURATION_PARTS then
			parts[#parts + 1] = count .. unit
			remaining = remaining - count * scale
		end
	end

	if #parts == 0 then return "0s" end

	return table.concat(parts, " ")
end

local function findByName(needle)
	local partial

	for _, ply in player.Iterator() do
		local nick = string.lower(ply:Nick())
		local steamName = ply.SteamName and string.lower(ply:SteamName()) or nick

		if nick == needle or steamName == needle then return ply end

		local contains = string.find(nick, needle, 1, true) or string.find(steamName, needle, 1, true)

		if contains and partial then return nil, "ambiguous" end
		if contains then partial = ply end
	end

	if partial then return partial end

	return nil, "none"
end

function Util.FindPlayer(query)
	if not isstring(query) or query == "" then return nil, "none" end

	if string.sub(query, 1, 1) == USERID_PREFIX then
		local found = Player(tonumber(string.sub(query, 2)) or -1)
		if IsValid(found) then return found end

		return nil, "none"
	end

	local steamId = Util.SteamId64(query)

	if steamId then
		local found = player.GetBySteamID64(steamId)
		if found then return found end

		return nil, "none"
	end

	return findByName(string.lower(query))
end

function Util.EyeTrace(ply, range)
	local origin = ply:GetShootPos()

	traceInput.start = origin
	traceInput.endpos = origin + ply:GetAimVector() * range
	traceInput.filter = ply
	traceInput.output = traceOutput
	util.TraceLine(traceInput)

	return traceOutput
end

function Util.Series(steps, done)
	local index = 0

	local function advance(...)
		index = index + 1

		local step = steps[index]

		if not step then
			if done then done(...) end

			return
		end

		step(advance, ...)
	end

	advance()
end

function Util.Parallel(tasks, done)
	local remaining = #tasks

	if remaining == 0 then
		done()

		return
	end

	local function finish()
		remaining = remaining - 1
		if remaining == 0 then done() end
	end

	for i = 1, #tasks do
		tasks[i](finish)
	end
end

function Util.Encode(value)
	return util.TableToJSON(value)
end

function Util.Decode(text)
	if not isstring(text) or text == "" then return {} end

	return util.JSONToTable(text) or {}
end

local CooldownMeta = {}
CooldownMeta.__index = CooldownMeta

function CooldownMeta:Remaining(key)
	local readyAt = self.readyAt[key]
	if not readyAt then return 0 end

	return math.max(readyAt - CurTime(), 0)
end

function CooldownMeta:Try(key, duration)
	if self:Remaining(key) > 0 then return false end

	self.readyAt[key] = CurTime() + (duration or self.duration)

	return true
end

function CooldownMeta:Clear(key)
	self.readyAt[key] = nil
end

function Util.Cooldown(duration)
	return setmetatable({
		duration = duration,
		readyAt = setmetatable({}, {__mode = "k"}),
	}, CooldownMeta)
end
