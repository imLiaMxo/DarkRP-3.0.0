local Modules = DarkRP.Modules

local Module = DarkRP.Module
local Events = DarkRP.Events
local Net = DarkRP.Net
local Log = DarkRP.Log
local Version = DarkRP.Version
local Defaults = DarkRP.Defaults
local Services = DarkRP.Services
local SysTime = SysTime
local BUILTIN_PATH = DarkRP.rootPath .. "modules/"
local EXTERNAL_PATH = "darkrp_modules/"
local CONFIG_PATH = "darkrp_config/"
local CUSTOM_PATH = "darkrp_customthings/"
local LANGUAGE_PATH = "darkrp_language/"
local MANIFEST = "module.lua"
local LUA_EXTENSION = ".lua"
local MODULE_ID_LENGTH = 64
local MILLISECONDS = 1000
local RESERVED_FOLDERS = {entities = true, weapons = true}
local REALM_ORDER = {shared = 1, server = 2, client = 3}
local EARLY_CONFIG = {"modules.lua", "disabled_defaults.lua"}
local SERVER_ONLY_FILES = {["mysql.lua"] = true}
local CUSTOM_ORDER = {
	"jobs.lua",
	"shipments.lua",
	"entities.lua",
	"vehicles.lua",
	"food.lua",
	"ammo.lua",
	"groupchats.lua",
	"categories.lua",
	"agendas.lua",
	"doorgroups.lua",
	"demotegroups.lua",
}

Modules.registry = Modules.registry or {}
Modules.order = Modules.order or {}
Modules.replaced = Modules.replaced or {}
Modules.legacyFolders = Modules.legacyFolders or {}
Modules.booted = Modules.booted or false

Net:Define("core/module-reload", {fields = {Net.String(MODULE_ID_LENGTH)}})
Net:Define("core/config-reload", {})
Net:Define("core/module-state", {fields = {Net.String(MODULE_ID_LENGTH), Net.Bool}})

function Modules:Get(id)
	local module = self.registry[id]

	if not module then
		error(string.format("module '%s' is not registered", tostring(id)), 2)
	end

	return module
end

function Modules:Find(id)
	return self.registry[id]
end

function Modules:IsLoaded(id)
	local module = self.registry[self.replaced[id] or id]

	return module ~= nil and module.status == "loaded"
end

function Modules:Disable(id)
	Defaults:Disable("modules", id)
end

function Modules:Enable(id)
	Defaults:Enable("modules", id)
end

function Modules:IsDisabled(id)
	return Defaults:IsDisabled("modules", id)
end

function Modules:Declare(path, folder, builtin)
	local manifest = DarkRP.Include(path .. MANIFEST, "shared")

	if not istable(manifest) then
		Log:Error("modules", "'%s' does not return a manifest table", path .. MANIFEST)

		return
	end

	local id = manifest.id or folder
	local module = self.registry[id] or Module.New(id)

	if module.builtin and not builtin then
		Log:Info("modules", "built-in module '%s' is replaced by %s", id, path)
	end

	module:Describe(manifest, path, builtin)
	self.registry[id] = module

	for _, replacedId in ipairs(manifest.replaces or {}) do
		self.replaced[replacedId] = id
	end
end

function Modules:Scan(basePath, builtin)
	local _, folders = file.Find(basePath .. "*", "LUA")

	folders = folders or {}
	table.sort(folders)

	for _, folder in ipairs(folders) do
		local path = basePath .. folder .. "/"

		if file.Exists(path .. MANIFEST, "LUA") then
			self:Declare(path, folder, builtin)
		else
			self.legacyFolders[#self.legacyFolders + 1] = {path = path, name = folder}
		end
	end
end

function Modules:Discover()
	self.legacyFolders = {}
	self.replaced = {}
	self:Scan(BUILTIN_PATH, true)
	self:Scan(EXTERNAL_PATH, false)
end

function Modules:UnmetRequirement(module, active)
	local manifest = module.manifest

	for dependencyId, range in SortedPairs(manifest.dependencies or {}) do
		local target = active[self.replaced[dependencyId] or dependencyId]

		if not target then
			return string.format("requires '%s', which is missing or disabled", dependencyId)
		end

		if not Version.Satisfies(target.version, range) then
			return string.format("requires '%s' %s but %s is installed", dependencyId, range, target.version)
		end
	end

	for _, conflictId in ipairs(manifest.conflicts or {}) do
		if active[conflictId] then
			return string.format("conflicts with '%s'", conflictId)
		end
	end
end

function Modules:WarnOptional(module, active)
	for dependencyId, range in SortedPairs(module.manifest.optional or {}) do
		local target = active[self.replaced[dependencyId] or dependencyId]

		if target and not Version.Satisfies(target.version, range) then
			Log:Warn("modules", "'%s' expects optional '%s' %s but %s is installed", module.id, dependencyId, range, target.version)
		end
	end
end

function Modules:Candidates()
	local active = {}

	for id, module in pairs(self.registry) do
		module.problem = nil

		if self:IsDisabled(id) then
			module.status = "disabled"
		elseif self.replaced[id] then
			module.status = "replaced"
		elseif not Version.Satisfies(DarkRP.API.version, module.manifest.api) then
			module.status = "incompatible"
			module.problem = string.format("needs API %s, server runs %s", module.manifest.api, DarkRP.API.version)
			Log:Error("modules", "'%s' %s", id, module.problem)
		else
			active[id] = module
		end
	end

	return active
end

function Modules:Prune(active)
	local changed = true

	while changed do
		changed = false

		for id, module in SortedPairs(active) do
			local problem = self:UnmetRequirement(module, active)

			if problem then
				module.status = "failed"
				module.problem = problem
				active[id] = nil
				changed = true
				Log:Error("modules", "'%s' was not loaded: %s", id, problem)
			end
		end
	end
end

function Modules:LinksOf(module, active)
	local links = {}
	local manifest = module.manifest

	for _, group in ipairs({manifest.dependencies or {}, manifest.optional or {}}) do
		for dependencyId in pairs(group) do
			local target = self.replaced[dependencyId] or dependencyId

			if active[target] then
				links[#links + 1] = target
			end
		end
	end

	table.sort(links)

	return links
end

function Modules:Resolve()
	local active = self:Candidates()
	local order, state = {}, {}

	self:Prune(active)

	local function visit(id)
		if state[id] == "done" then return end

		if state[id] == "visiting" then
			Log:Error("modules", "dependency cycle detected through '%s'", id)

			return
		end

		state[id] = "visiting"

		for _, dependencyId in ipairs(self:LinksOf(active[id], active)) do
			visit(dependencyId)
		end

		state[id] = "done"
		order[#order + 1] = id
	end

	for id, module in SortedPairs(active) do
		self:WarnOptional(module, active)
		visit(id)
	end

	return order
end

local function collectFiles(path, relative, found)
	local files, folders = file.Find(path .. relative .. "*", "LUA")

	for _, name in ipairs(files or {}) do
		local isScript = string.EndsWith(name, LUA_EXTENSION) and relative .. name ~= MANIFEST

		if isScript then
			found[#found + 1] = relative .. name
		end
	end

	for _, folder in ipairs(folders or {}) do
		local reserved = relative == "" and RESERVED_FOLDERS[folder]

		if not reserved then
			collectFiles(path, relative .. folder .. "/", found)
		end
	end
end

local function byRealmThenName(left, right)
	local leftRealm, rightRealm = REALM_ORDER[DarkRP.RealmOf(left)], REALM_ORDER[DarkRP.RealmOf(right)]
	if leftRealm ~= rightRealm then return leftRealm < rightRealm end

	return left < right
end

function Modules:FilesOf(module)
	local ordered, seen, found = {}, {}, {}

	for _, relative in ipairs(module.manifest.files or {}) do
		local path = module.path .. relative
		local expected = SERVER or DarkRP.RealmOf(path) ~= "server"

		seen[relative] = true

		if file.Exists(path, "LUA") then
			ordered[#ordered + 1] = path
		elseif expected then
			Log:Error("modules", "'%s' lists a file that does not exist: %s", module.id, relative)
		end
	end

	collectFiles(module.path, "", found)
	table.sort(found, byRealmThenName)

	for _, relative in ipairs(found) do
		if not seen[relative] then
			ordered[#ordered + 1] = module.path .. relative
		end
	end

	return ordered
end

function Modules:Load(id)
	local module = self.registry[id]
	local startedAt = SysTime()

	module.status = "loading"

	for _, path in ipairs(self:FilesOf(module)) do
		DarkRP.Include(path)
	end

	self:LoadScripted(module)
	module.status = "loaded"
	module.loadTime = (SysTime() - startedAt) * MILLISECONDS
	Events:Emit("ModuleLoaded", id, module)
end

function Modules:Dependents(id)
	local dependents = {}

	for otherId, module in SortedPairs(self.registry) do
		local dependencies = module.manifest.dependencies or {}

		if module.status == "loaded" and dependencies[id] then
			dependents[#dependents + 1] = otherId
		end
	end

	return dependents
end

function Modules:Unload(id, keepServices)
	local module = self.registry[id]
	if not module or module.status ~= "loaded" then return false end

	Events:Emit("ModuleUnloading", id, module)
	module:Cleanup()

	if not keepServices then
		Services:RemoveOwner(id)
	end

	module.status = "unloaded"
	Events:Emit("ModuleUnloaded", id, module)

	return true
end

function Modules:Reload(id)
	local module = self.registry[id]

	if not module then return false, "unknown module" end
	if module.manifest.hotReload == false then return false, "module does not support hot reload" end
	if module.status ~= "loaded" then return false, "module is not loaded" end

	self:Unload(id, true)

	local manifest = include(module.path .. MANIFEST)

	if istable(manifest) then
		module:Describe(manifest, module.path, module.builtin)
	end

	self:Load(id)
	Events:Emit("ModuleReloaded", id, module)

	if SERVER then
		Net:Broadcast("core/module-reload", id)
	end

	return true
end

function Modules:List()
	local list = {}

	for _, module in SortedPairs(self.registry) do
		list[#list + 1] = module
	end

	return list
end

local function orderedFiles(path, first)
	local files = file.Find(path .. "*" .. LUA_EXTENSION, "LUA") or {}
	local present, ordered = {}, {}

	for _, name in ipairs(files) do
		present[name] = true
	end

	for _, name in ipairs(first or {}) do
		if present[name] then
			ordered[#ordered + 1] = name
			present[name] = nil
		end
	end

	for name in SortedPairs(present) do
		ordered[#ordered + 1] = name
	end

	return ordered
end

function Modules:LoadDirectory(path, options)
	options = options or {}

	local skipped = {}

	for _, name in ipairs(options.skip or {}) do
		skipped[name] = true
	end

	local names = options.only or orderedFiles(path, options.first)

	for _, name in ipairs(names) do
		local allowed = not skipped[name] and file.Exists(path .. name, "LUA")

		if allowed then
			DarkRP.Include(path .. name, SERVER_ONLY_FILES[name] and "server" or nil)
		end
	end
end

function Modules:LoadConfig()
	self:LoadDirectory(CONFIG_PATH, {skip = EARLY_CONFIG})
	Events:Emit("ConfigLoaded")
end

local function withGamemodeGlobals(callback)
	local building, running = GM, GAMEMODE
	local gamemode = building or running

	GM = gamemode
	GAMEMODE = gamemode
	callback()
	GM = building
	GAMEMODE = running
end

function Modules:ReloadConfig()
	withGamemodeGlobals(function() self:LoadConfig() end)
	Events:Emit("ConfigReloaded")

	if SERVER then
		Net:Broadcast("core/config-reload")
	end
end

function Modules:Boot()
	local startedAt = SysTime()

	self:LoadDirectory(CONFIG_PATH, {only = EARLY_CONFIG})
	self:Discover()
	self.order = self:Resolve()

	for _, id in ipairs(self.order) do
		self:Load(id)
	end

	if self.PublishInactive then
		self:PublishInactive()
	end

	Events:Emit("ModulesLoaded")

	withGamemodeGlobals(function()
		self:LoadConfig()
		self:LoadDirectory(LANGUAGE_PATH)
		self:LoadDirectory(CUSTOM_PATH, {first = CUSTOM_ORDER})
		DarkRP.Config:ReportPending()
		self.booted = true
		Events:Emit("Loaded")
	end)

	Log:Info("modules", "loaded %d module(s) in %.1fms", #self.order, (SysTime() - startedAt) * MILLISECONDS)
end
