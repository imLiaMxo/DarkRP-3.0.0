local MODULE = DarkRP.Modules:Get("devtools")
local Dev = DarkRP.Dev

local Config = DarkRP.Config
local Modules = DarkRP.Modules
local Commands = DarkRP.Commands
local L = DarkRP.L
local LIST_FORMAT = "%-34s %-9s %s"
local OPTION_SEPARATOR = ", "
local UNSET = "-"

local ACTIONS = {}

local function definitionFor(ply, key)
	if not key then
		Commands:Reply(ply, "error", "dev.config_key_missing")

		return nil
	end

	local definition = Config:GetDefinition(key)

	if not definition then
		Commands:Reply(ply, "error", "dev.config_unknown", key)
	end

	return definition
end

local function bound(value)
	if value == nil then return UNSET end

	return tostring(value)
end

function Dev:DescribeConfig(key)
	local definition = Config:GetDefinition(key)

	local lines = {
		L("dev.config_detail_value", key, self:FormatValue(Config:Get(key))),
		L("dev.config_detail_type", definition.type, Config.sources[key], definition.owner or "core"),
		L("dev.config_detail_default", self:FormatValue(definition.default), bound(definition.min), bound(definition.max)),
		L("dev.config_detail_flags", self:YesNo(definition.replicated), self:YesNo(definition.restart)),
	}

	if definition.options then
		lines[#lines + 1] = L("dev.config_detail_options", table.concat(definition.options, OPTION_SEPARATOR))
	end

	lines[#lines + 1] = L("dev.config_detail_description", definition.description or "")

	return lines
end

function ACTIONS.list(ply, args)
	local prefix = args.key or ""
	local lines = {}

	for _, key in ipairs(Config:Keys()) do
		if string.sub(key, 1, #prefix) == prefix then
			lines[#lines + 1] = string.format(LIST_FORMAT, key, Config.sources[key], Dev:FormatValue(Config:Get(key)))
		end
	end

	if #lines == 0 then
		lines[1] = L("dev.config_none", prefix)
	end

	Dev:Print(ply, lines)
end

function ACTIONS.get(ply, args)
	if not definitionFor(ply, args.key) then return end

	Dev:Print(ply, Dev:DescribeConfig(args.key))
end

function ACTIONS.set(ply, args)
	if not Dev:Require(ply, "dev.config") then return end

	local definition = definitionFor(ply, args.key)
	if not definition then return end

	if args.value == nil then
		Commands:Reply(ply, "error", "dev.config_value_missing")

		return
	end

	local parsed = Config:Parse(args.key, args.value)
	local ok = parsed ~= nil and Config:Set(args.key, parsed, {source = "runtime", persist = true, actor = ply})

	if not ok then
		Commands:Reply(ply, "error", "dev.config_invalid", args.value, args.key, definition.type)

		return
	end

	Commands:Reply(ply, "success", "dev.config_set", args.key, Dev:FormatValue(Config:Get(args.key)))

	if definition.restart then
		Commands:Reply(ply, "warning", "dev.config_restart", args.key)
	end
end

function ACTIONS.reset(ply, args)
	if not Dev:Require(ply, "dev.config") then return end
	if not definitionFor(ply, args.key) then return end

	Config:Reset(args.key, {source = "runtime", persist = true, actor = ply})
	Commands:Reply(ply, "success", "dev.config_reset", args.key, Dev:FormatValue(Config:Get(args.key)))
end

function ACTIONS.reload(ply)
	if not Dev:Require(ply, "dev.config") then return end

	Modules:ReloadConfig()
	Config:LoadPersisted()
	Commands:Reply(ply, "success", "dev.config_reloaded")
end

MODULE:Command("config", {
	description = "Inspect and change configuration: list [prefix], get, set, reset or reload.",
	permission = "dev.console",
	audit = true,
	args = {
		{name = "action", type = "string"},
		{name = "key", type = "string", optional = true},
		{name = "value", type = "text", optional = true},
	},
	run = function(ply, args)
		Dev:Dispatch(ply, ACTIONS, args.action, args)
	end,
})
