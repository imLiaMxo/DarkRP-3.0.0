local Commands = DarkRP.Commands or {}

DarkRP.Commands = Commands

local Events = DarkRP.Events
local Lang = DarkRP.Lang
local Util = DarkRP.Util
local Profiler = DarkRP.Profiler
local CONSOLE_COMMAND = "darkrp"
local QUOTED_PATTERN = "^%s*()\"(.-)\"()"
local WORD_PATTERN = "^%s*()(%S+)()"
local CHAT_PATTERN = "^.(%S+)%s*(.*)$"
local DEFAULT_COOLDOWN = 0.5
local STRICT_PREFIX = "/"
local DEFAULT_PREFIXES = {["/"] = true, ["!"] = true}

Commands.registry = Commands.registry or {}
Commands.aliases = Commands.aliases or {}
Commands.types = Commands.types or {}
Commands.shortcuts = Commands.shortcuts or {}
Commands.prefixes = Commands.prefixes or DEFAULT_PREFIXES
Commands.readyAt = Commands.readyAt or setmetatable({}, {__mode = "k"})

local function tokenize(text)
	local tokens = {}
	local position = 1

	while position <= #text do
		local start, value, after = string.match(text, QUOTED_PATTERN, position)

		if not start then
			start, value, after = string.match(text, WORD_PATTERN, position)
		end

		if not start then break end

		tokens[#tokens + 1] = {text = value, start = start}
		position = after
	end

	return tokens
end

function Commands:RegisterType(name, parser)
	self.types[name] = parser
end

function Commands:Register(name, definition)
	definition.name = name
	definition.args = definition.args or {}
	definition.handler = Profiler:Wrap("command", name, definition.run)
	self.registry[name] = definition

	for _, alias in ipairs(definition.aliases or {}) do
		self.aliases[alias] = name
	end
end

function Commands:Remove(name)
	local definition = self.registry[name]
	if not definition then return end

	for _, alias in ipairs(definition.aliases or {}) do
		self.aliases[alias] = nil
	end

	self.registry[name] = nil
end

function Commands:RemoveOwner(owner)
	for name, definition in pairs(self.registry) do
		if definition.owner == owner then
			self:Remove(name)
		end
	end
end

function Commands:Shortcut(prefix, name)
	self.shortcuts[prefix] = name
end

function Commands:RemoveShortcut(prefix)
	self.shortcuts[prefix] = nil
end

function Commands:Find(name)
	name = string.lower(name)

	return self.registry[name] or self.registry[self.aliases[name]]
end

function Commands:Usage(definition)
	local parts = {"/" .. definition.name}

	for _, argument in ipairs(definition.args) do
		parts[#parts + 1] = argument.optional and ("[" .. argument.name .. "]") or ("<" .. argument.name .. ">")
	end

	return table.concat(parts, " ")
end

function Commands:Reply(ply, kind, phrase, ...)
	if not IsValid(ply) then
		MsgN(Lang:Get(phrase, ...))

		return
	end

	local notify = DarkRP.Services:Get("Notify")

	if notify then
		notify:Send(ply, {type = kind, phrase = phrase, args = {...}})

		return
	end

	ply:ChatPrint(Lang:Get(phrase, ...))
end

function Commands:Parse(ply, definition, raw)
	local tokens = tokenize(raw)
	local parsed = {}

	for index, argument in ipairs(definition.args) do
		local token = tokens[index]

		if not token then
			if argument.optional then break end

			return nil, "commands.missing_argument", argument.name
		end

		local greedy = argument.type == "text"
		local source = greedy and string.sub(raw, token.start) or token.text
		local value, problem, detail = self.types[argument.type or "string"](ply, source, argument)

		if value == nil then
			return nil, problem or "commands.invalid_argument", detail or argument.name
		end

		parsed[argument.name] = value

		if greedy then break end
	end

	return parsed
end

function Commands:CanRun(ply, definition)
	if not IsValid(ply) then
		if definition.playerOnly then return false, "commands.player_only" end

		return true
	end

	local permission = definition.permission

	if permission then
		local permissions = DarkRP.Services:Get("Permissions")
		if not permissions or not permissions:Has(ply, permission) then return false, "core.no_permission" end
	end

	local allowed, reason = Events:Query("CanRunCommand", ply, definition)
	if allowed == false then return false, reason or "core.no_permission" end

	return true
end

function Commands:CooldownRemaining(ply, definition)
	if not IsValid(ply) then return 0 end

	local times = self.readyAt[ply]
	local readyAt = times and times[definition.name] or 0

	return readyAt - CurTime()
end

function Commands:StartCooldown(ply, definition)
	if not IsValid(ply) then return end

	local times = self.readyAt[ply] or {}

	times[definition.name] = CurTime() + (definition.cooldown or DEFAULT_COOLDOWN)
	self.readyAt[ply] = times
end

function Commands:Run(ply, name, raw)
	local definition = self:Find(name)

	if not definition then
		self:Reply(ply, "error", "commands.unknown", name)

		return false
	end

	local allowed, reason = self:CanRun(ply, definition)

	if not allowed then
		self:Reply(ply, "error", reason)

		return false
	end

	local remaining = self:CooldownRemaining(ply, definition)

	if remaining > 0 then
		self:Reply(ply, "error", "core.cooldown", Util.FormatDuration(math.ceil(remaining)))

		return false
	end

	local args, problem, detail = self:Parse(ply, definition, raw or "")

	if not args then
		self:Reply(ply, "error", problem, detail)
		self:Reply(ply, "info", "commands.usage", self:Usage(definition))

		return false
	end

	self:StartCooldown(ply, definition)
	Events:Emit("CommandRun", ply, definition, args, raw)
	definition.handler(ply, args, raw)

	return true
end

function Commands:Available(ply)
	local available = {}

	for name, definition in SortedPairs(self.registry) do
		if not definition.hidden and self:CanRun(ply, definition) then
			available[#available + 1] = definition
		end
	end

	return available
end

function Commands:RouteChat(ply, text)
	for prefix, name in pairs(self.shortcuts) do
		if string.sub(text, 1, #prefix) == prefix then
			self:Run(ply, name, string.Trim(string.sub(text, #prefix + 1)))

			return true
		end
	end

	if not self.prefixes[string.sub(text, 1, 1)] then return false end

	local name, rest = string.match(text, CHAT_PATTERN)
	if not name then return false end
	if not self:Find(name) and string.sub(text, 1, 1) ~= STRICT_PREFIX then return false end

	self:Run(ply, name, rest)

	return true
end

hook.Add("PlayerSay", "darkrp/core/route-chat", Profiler:Wrap("hook", "PlayerSay > darkrp/core/route-chat", function(ply, text, teamOnly)
	text = Util.CleanUtf8(text)

	if Commands:RouteChat(ply, text) then return "" end

	local replacement = Events:Query("PlayerChat", ply, text, teamOnly)
	if replacement ~= nil then return replacement end
end))

concommand.Add(CONSOLE_COMMAND, function(ply, _, arguments, argumentString)
	local name = arguments[1]

	if not name then
		Commands:Run(ply, "help", "")

		return
	end

	local rest = string.Trim(string.sub(argumentString, #name + 1))

	Commands:Run(ply, name, Util.CleanUtf8(rest))
end)

Commands:Register("help", {
	description = "commands.help_header",
	run = function(ply)
		Commands:Reply(ply, "info", "commands.help_header")

		for _, definition in ipairs(Commands:Available(ply)) do
			local line = Commands:Usage(definition)

			if IsValid(ply) then
				ply:PrintMessage(HUD_PRINTCONSOLE, line)
			else
				MsgN(line)
			end
		end
	end,
})

DarkRP.Net:Receive("core/commands-request", function(ply)
	local list = {}

	for _, definition in ipairs(Commands:Available(ply)) do
		list[#list + 1] = {
			name = definition.name,
			usage = Commands:Usage(definition),
			description = definition.description or "",
		}
	end

	DarkRP.Net:Send("core/commands", ply, list)
end)
