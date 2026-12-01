DarkRP = DarkRP or {}

DeriveGamemode("sandbox")

GM.Name = "DarkRP"
GM.Author = "Liam Maundrill"
GM.Website = "https://github.com/imLiaMxo/DarkRP-3.0.0"

local ROOT = GM.FolderName .. "/gamemode/"
local SERVER_PREFIX = "sv_"
local CLIENT_PREFIX = "cl_"
local PREFIX_LENGTH = 3

local CORE_FILES = {
	"foundation/sh_version.lua",
	"foundation/sh_log.lua",
	"foundation/sh_util.lua",
	"foundation/sh_profiler.lua",
	"foundation/sh_events.lua",
	"foundation/sh_services.lua",
	"foundation/sh_compat.lua",
	"net/sh_codecs.lua",
	"net/sh_net.lua",
	"net/sv_net.lua",
	"net/cl_net.lua",
	"config/sh_config.lua",
	"config/sv_config.lua",
	"config/cl_config.lua",
	"foundation/sh_lang.lua",
	"foundation/sh_phrases.lua",
	"state/sh_vars.lua",
	"state/sv_vars.lua",
	"state/cl_vars.lua",
	"database/sv_database.lua",
	"database/sv_schema.lua",
	"database/sv_query.lua",
	"database/sv_batch.lua",
	"database/drivers/sv_sqlite.lua",
	"database/drivers/sv_mysql.lua",
	"entities/sv_controller.lua",
	"commands/sh_messages.lua",
	"commands/sv_commands.lua",
	"commands/sv_types.lua",
	"commands/cl_command_list.lua",
	"modules/sh_defaults.lua",
	"modules/sh_module.lua",
	"modules/sh_entities.lua",
	"modules/sh_modules.lua",
	"modules/sv_reload.lua",
	"modules/cl_reload.lua",
	"gamemode/sh_settings.lua",
	"gamemode/sv_lifecycle.lua",
	"gamemode/cl_lifecycle.lua",
}

DarkRP.rootPath = ROOT

function DarkRP.RealmOf(path)
	local prefix = string.sub(string.GetFileFromFilename(path), 1, PREFIX_LENGTH)

	if prefix == SERVER_PREFIX then return "server" end
	if prefix == CLIENT_PREFIX then return "client" end

	return "shared"
end

function DarkRP.Include(path, realm)
	realm = realm or DarkRP.RealmOf(path)

	if realm == "server" then
		if SERVER then return include(path) end

		return
	end

	if SERVER then AddCSLuaFile(path) end
	if realm == "client" and SERVER then return end

	return include(path)
end

for _, path in ipairs(CORE_FILES) do
	DarkRP.Include(ROOT .. "core/" .. path)
end

DarkRP.Modules:Boot()
