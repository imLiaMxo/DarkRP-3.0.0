local Util = DarkRP.Util or {}

DarkRP.Util = Util

local DURATION_UNITS = {s = 1, m = 60, h = 3600, d = 86400, w = 604800, y = 31536000}
local DURATION_ORDER = {"y", "w", "d", "h", "m", "s"}
local DURATION_PATTERN = "(%d+%.?%d*)(%a?)"
local DEFAULT_DURATION_UNIT = "m"
local MAX_DURATION = 3153600000
local NON_SPACE_PATTERN = "%S"
local HIGH_BYTE_PATTERN = "[\128-\255]"
local UTF8_SEQUENCE_PATTERN = "[%z\1-\127\194-\244][\128-\191]*"
local ASCII_LIMIT = 128
local TWO_BYTE_LIMIT = 224
local THREE_BYTE_LIMIT = 240
local SECOND_BYTE_BOUNDS = {[224] = {160, 191}, [237] = {128, 159}, [240] = {144, 191}, [244] = {128, 143}}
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

local function validDuration(seconds)
	if not Util.IsFinite(seconds) or seconds < 0 or seconds > MAX_DURATION then return false end

	return seconds == 0 or seconds >= 1
end

function Util.ParseDuration(text)
	if isnumber(text) then return validDuration(text) and text or nil end
	if not isstring(text) then return end

	local lowered = string.lower(text)
	local total, matched = 0, false

	for amount, unit in string.gmatch(lowered, DURATION_PATTERN) do
		local scale = DURATION_UNITS[unit == "" and DEFAULT_DURATION_UNIT or unit]
		if not scale then return end

		total = total + tonumber(amount) * scale
		matched = true
	end

	local leftover = string.gsub(lowered, DURATION_PATTERN, "")

	if not matched or string.find(leftover, NON_SPACE_PATTERN) or not validDuration(total) then return end

	return math.floor(total)
end

local function sequenceLength(lead)
	if lead < ASCII_LIMIT then return 1 end
	if lead < TWO_BYTE_LIMIT then return 2 end
	if lead < THREE_BYTE_LIMIT then return 3 end

	return 4
end

local function wholeSequence(sequence)
	local lead = string.byte(sequence, 1)
	local length = sequenceLength(lead)
	local bounds = SECOND_BYTE_BOUNDS[lead]

	if #sequence < length then return nil end

	if bounds then
		local second = string.byte(sequence, 2)

		if second < bounds[1] or second > bounds[2] then return nil end
	end

	return #sequence == length and sequence or string.sub(sequence, 1, length)
end

function Util.CleanUtf8(text)
	if not string.find(text, HIGH_BYTE_PATTERN) then return text end

	local kept = {}

	for sequence in string.gmatch(text, UTF8_SEQUENCE_PATTERN) do
		kept[#kept + 1] = wholeSequence(sequence)
	end

	return table.concat(kept)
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
	local exact, partial
	local exactCount, partialCount = 0, 0

	for _, ply in player.Iterator() do
		local nick = string.lower(ply:Nick())
		local steamName = ply.SteamName and string.lower(ply:SteamName()) or nick

		if nick == needle or steamName == needle then
			exact = ply
			exactCount = exactCount + 1
		elseif string.find(nick, needle, 1, true) or string.find(steamName, needle, 1, true) then
			partial = ply
			partialCount = partialCount + 1
		end
	end

	if exactCount == 1 then return exact end
	if exactCount > 1 or partialCount > 1 then return nil, "ambiguous" end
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
