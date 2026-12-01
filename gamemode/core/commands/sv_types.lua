local Commands = DarkRP.Commands

local Util = DarkRP.Util
local TRUE_WORDS = {["true"] = true, ["1"] = true, yes = true, on = true}
local FALSE_WORDS = {["false"] = true, ["0"] = true, no = true, off = true}
local SELF_TARGET = "^"
local QUOTED_TEXT = "^\"([^\"]*)\"$"

local function parseNumber(_, text, argument)
	local value = tonumber(text)

	if not value or not Util.IsFinite(value) then return nil, "commands.invalid_number", text end
	if argument.min and value < argument.min then return nil, "commands.invalid_number", text end
	if argument.max and value > argument.max then return nil, "commands.invalid_number", text end

	return value
end

Commands:RegisterType("string", function(_, text)
	return text
end)

Commands:RegisterType("text", function(_, text)
	local trimmed = string.Trim(text)

	return string.match(trimmed, QUOTED_TEXT) or trimmed
end)

Commands:RegisterType("number", parseNumber)

Commands:RegisterType("integer", function(ply, text, argument)
	local value, problem, detail = parseNumber(ply, text, argument)
	if not value then return nil, problem, detail end
	if value % 1 ~= 0 then return nil, "commands.invalid_number", text end

	return value
end)

Commands:RegisterType("boolean", function(_, text)
	local word = string.lower(text)

	if TRUE_WORDS[word] then return true end
	if FALSE_WORDS[word] then return false end

	return nil
end)

Commands:RegisterType("duration", function(_, text)
	local seconds = Util.ParseDuration(text)
	if not seconds then return nil, "commands.invalid_duration", text end

	return seconds
end)

Commands:RegisterType("steamid", function(_, text)
	local found = Util.FindPlayer(text)
	if found then return found:SteamID64() end

	local steamId = Util.SteamId64(text)
	if not steamId then return nil, "commands.invalid_steamid", text end

	return steamId
end)

Commands:RegisterType("player", function(ply, text)
	if text == SELF_TARGET and IsValid(ply) then return ply end

	local found, problem = Util.FindPlayer(text)
	if found then return found end

	if problem == "ambiguous" then return nil, "core.player_ambiguous", text end

	return nil, "core.player_not_found", text
end)
