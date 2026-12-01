local Modules = DarkRP.Modules or {}

DarkRP.Modules = Modules

local SHARED_FILE = "shared.lua"
local SERVER_FILE = "init.lua"
local CLIENT_FILE = "cl_init.lua"

local SCRIPTED_KINDS = {
	{
		folder = "entities/",
		global = "ENT",
		create = function() return {} end,
		register = function(definition, class) scripted_ents.Register(definition, class) end,
	},
	{
		folder = "weapons/",
		global = "SWEP",
		create = function() return {Primary = {}, Secondary = {}} end,
		register = function(definition, class) weapons.Register(definition, class) end,
	},
}

local function includeIfPresent(path, realm)
	if not file.Exists(path, "LUA") then return end

	DarkRP.Include(path, realm)
end

local function loadClass(kind, folder, class)
	local definition = kind.create()

	definition.Folder = string.TrimRight(folder, "/")
	definition.ClassName = class
	_G[kind.global] = definition

	includeIfPresent(folder .. SHARED_FILE, "shared")
	includeIfPresent(folder .. SERVER_FILE, "server")
	includeIfPresent(folder .. CLIENT_FILE, "client")

	_G[kind.global] = nil
	kind.register(definition, class)
end

local function publishIfPresent(path)
	if not file.Exists(path, "LUA") then return end

	AddCSLuaFile(path)
end

function Modules:PublishScripted(module)
	for _, kind in ipairs(SCRIPTED_KINDS) do
		local basePath = module.path .. kind.folder
		local _, folders = file.Find(basePath .. "*", "LUA")

		for _, class in ipairs(folders or {}) do
			publishIfPresent(basePath .. class .. "/" .. SHARED_FILE)
			publishIfPresent(basePath .. class .. "/" .. CLIENT_FILE)
		end
	end
end

function Modules:LoadScripted(module)
	module.scripted = {}

	for _, kind in ipairs(SCRIPTED_KINDS) do
		local basePath = module.path .. kind.folder
		local _, folders = file.Find(basePath .. "*", "LUA")

		for _, class in ipairs(folders or {}) do
			loadClass(kind, basePath .. class .. "/", class)
			module.scripted[#module.scripted + 1] = class
		end
	end
end
