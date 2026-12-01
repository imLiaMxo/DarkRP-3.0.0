local MODULE = DarkRP.Modules:Get("legacy")
local Legacy = DarkRP.Legacy

local Modules = DarkRP.Modules
local Compat = DarkRP.Compat
local SHARED_SKIP = {["sh_interface.lua"] = true}
local SITE_LEVEL = 3

local function includeMatching(path, pattern, realm)
	local files = file.Find(path .. pattern, "LUA") or {}

	table.sort(files)

	for _, name in ipairs(files) do
		if SHARED_SKIP[name] then
			DarkRP.Include(path .. name, "client")
		else
			DarkRP.Include(path .. name, realm)
		end
	end
end

function Legacy:LoadModuleFolder(folder)
	local disabled = self.rawConfig.DisabledCustomModules or {}

	if disabled[folder.name] or Modules:IsDisabled(folder.name) then return false end

	Compat:Warn("legacy-module:" .. folder.name, string.format("'%s' is a DarkRP 2 style module; add a module.lua manifest to use the new loader", folder.name), SITE_LEVEL)
	includeMatching(folder.path, "sh_*.lua", "shared")
	includeMatching(folder.path, "sv_*.lua", "server")
	includeMatching(folder.path, "cl_*.lua", "client")

	return true
end

function Legacy:LoadModuleFolders()
	local loaded = 0

	for _, folder in ipairs(Modules.legacyFolders) do
		if self:LoadModuleFolder(folder) then
			loaded = loaded + 1
		end
	end

	if loaded > 0 then
		MODULE:Info("loaded %d DarkRP 2 style module folder(s)", loaded)
	end
end

MODULE:On("ConfigLoaded", "load-legacy-modules", function()
	Legacy:InstallConfig()
	hook.Run("loadCustomDarkRPItems")
	Legacy:LoadModuleFolders()
end)

MODULE:On("Loaded", "announce-finished-loading", function()
	hook.Run("DarkRPFinishedLoading")
end, -10)
