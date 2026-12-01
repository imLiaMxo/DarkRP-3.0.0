local Dev = DarkRP.Dev

local Net = DarkRP.Net
local Events = DarkRP.Events
local Config = DarkRP.Config
local Commands = DarkRP.Commands
local L = DarkRP.L
local PRINT_CHUNK = Dev.PRINT_CHUNK
local VALUE_PREVIEW = 160
local COLOR_FORMAT = "%d,%d,%d,%d"
local ACTION_SEPARATOR = ", "

function Dev:Can(ply, node)
	return not IsValid(ply) or DarkRP.Permissions:Has(ply, node)
end

function Dev:Require(ply, node)
	if self:Can(ply, node) then return true end

	Commands:Reply(ply, "error", "core.no_permission")

	return false
end

function Dev:FormatValue(value)
	if IsColor(value) then return string.format(COLOR_FORMAT, value.r, value.g, value.b, value.a) end
	if istable(value) then return string.sub(util.TableToJSON(value), 1, VALUE_PREVIEW) end
	if isstring(value) then return "\"" .. value .. "\"" end

	return tostring(value)
end

function Dev:YesNo(value)
	return L(value and "dev.yes" or "dev.no")
end

function Dev:JoinOrNone(list)
	if #list == 0 then return L("dev.none") end

	return table.concat(list, ACTION_SEPARATOR)
end

function Dev:Dispatch(ply, actions, name, args)
	local action = actions[string.lower(name)]

	if action then
		action(ply, args)

		return true
	end

	local known = {}

	for key in SortedPairs(actions) do
		known[#known + 1] = key
	end

	Commands:Reply(ply, "error", "dev.unknown_action", name, table.concat(known, ACTION_SEPARATOR))

	return false
end

local function sendChunks(ply, lines, count)
	for first = 1, count, PRINT_CHUNK do
		local chunk = {}

		for index = first, math.min(first + PRINT_CHUNK - 1, count) do
			chunk[#chunk + 1] = lines[index]
		end

		Net:Send("dev/print", ply, chunk)
	end
end

function Dev:Print(ply, lines)
	Events:Emit("DevOutput", ply, lines)

	if not IsValid(ply) then
		for index = 1, #lines do
			MsgN(lines[index])
		end

		return
	end

	local limit = Config:Get("dev.maxOutputLines")

	sendChunks(ply, lines, math.min(#lines, limit))

	if #lines > limit then
		Net:Send("dev/print", ply, {L("dev.truncated", #lines - limit)})
	end

	if self:IsSubscribed(ply) then return end

	Commands:Reply(ply, "info", "dev.see_console")
end
