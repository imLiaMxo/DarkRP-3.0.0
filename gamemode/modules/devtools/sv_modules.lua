local MODULE = DarkRP.Modules:Get("devtools")
local Dev = DarkRP.Dev

local Modules = DarkRP.Modules
local Version = DarkRP.Version
local Commands = DarkRP.Commands
local L = DarkRP.L
local HEADER_FORMAT = "%-18s %-9s %-13s %9s  %s"
local ROW_FORMAT = "%-18s %-9s %-13s %9.1f  %s"
local REQUIREMENT_FORMAT = "  %s %s %s -> %s"
local FILE_FORMAT = "  %s"
local TIME_FORMAT = "%.1f"
local ANY_VERSION = "*"

local function installedState(dependencyId)
	local target = Modules:Find(Modules.replaced[dependencyId] or dependencyId)
	if not target then return L("dev.missing") end

	return target.version .. " " .. target.status
end

local function appendRequirements(lines, phrase, requirements)
	for dependencyId, range in SortedPairs(requirements or {}) do
		lines[#lines + 1] = string.format(REQUIREMENT_FORMAT, L(phrase), dependencyId, range, installedState(dependencyId))
	end
end

local function appendFiles(lines, module)
	lines[#lines + 1] = L("dev.module_files")

	for _, path in ipairs(Modules:FilesOf(module)) do
		lines[#lines + 1] = string.format(FILE_FORMAT, string.sub(path, #module.path + 1))
	end
end

function Dev:DescribeModule(module)
	local manifest = module.manifest
	local loadTime = string.format(TIME_FORMAT, module.loadTime or 0)

	local lines = {
		L("dev.module_title", module.name, module.id, module.version),
		L("dev.module_status", module.status, module.problem or L("dev.none")),
		L("dev.module_path", module.path, L(module.builtin and "dev.builtin" or "dev.external")),
		L("dev.module_api", manifest.api or ANY_VERSION, self:YesNo(manifest.hotReload ~= false), loadTime),
		L("dev.module_description", module.description),
	}

	appendRequirements(lines, "dev.module_requires", manifest.dependencies)
	appendRequirements(lines, "dev.module_optional", manifest.optional)
	lines[#lines + 1] = L("dev.module_dependents", self:JoinOrNone(Modules:Dependents(module.id)))
	lines[#lines + 1] = L("dev.module_scripted", self:JoinOrNone(module.scripted or {}))
	appendFiles(lines, module)

	return lines
end

function Dev:CheckModule(module, loaded, problems)
	local manifest = module.manifest

	if not Version.Satisfies(DarkRP.API.version, manifest.api) then
		problems[#problems + 1] = L("dev.problem_api", module.id, manifest.api, DarkRP.API.version)
	end

	if Modules:IsDisabled(module.id) or Modules.replaced[module.id] then return end

	local unmet = Modules:UnmetRequirement(module, loaded)

	if unmet then
		problems[#problems + 1] = L("dev.problem_requirement", module.id, unmet)
	elseif module.status ~= "loaded" then
		problems[#problems + 1] = L("dev.problem_status", module.id, module.status, module.problem or L("dev.none"))
	end

	for dependencyId, range in SortedPairs(manifest.optional or {}) do
		local target = loaded[Modules.replaced[dependencyId] or dependencyId]

		if target and not Version.Satisfies(target.version, range) then
			problems[#problems + 1] = L("dev.problem_optional", module.id, dependencyId, range, target.version)
		end
	end
end

function Dev:CheckDependencies()
	local problems = {}
	local loaded = Modules:Loaded()

	for _, module in ipairs(Modules:List()) do
		self:CheckModule(module, loaded, problems)
	end

	return problems
end

local function findModule(ply, name)
	local id = string.lower(name)
	local module = Modules:Find(id)

	if not module then
		Commands:Reply(ply, "error", "dev.unknown_module", name)
	end

	return module, id
end

local function toggleCommand(name, enabled, phrase, description)
	MODULE:Command(name, {
		description = description,
		permission = "dev.reload",
		audit = true,
		args = {{name = "module", type = "string"}},
		run = function(ply, args)
			local module, id = findModule(ply, args.module)
			if not module then return end

			local ok, problem = Modules:SetEnabled(id, enabled)

			if not ok then
				Commands:Reply(ply, "error", "dev.module_toggle_failed", id, problem)

				return
			end

			Commands:Reply(ply, "success", phrase, id)
		end,
	})
end

MODULE:Command("modules", {
	description = "List every module with its version, state and load time.",
	permission = "dev.console",
	run = function(ply)
		local lines = {string.format(
			HEADER_FORMAT,
			L("dev.col_module"),
			L("dev.col_version"),
			L("dev.col_status"),
			L("dev.col_load"),
			L("dev.col_problem")
		)}

		for _, module in ipairs(Modules:List()) do
			lines[#lines + 1] = string.format(ROW_FORMAT, module.id, module.version, module.status, module.loadTime or 0, module.problem or "")
		end

		Dev:Print(ply, lines)
	end,
})

MODULE:Command("module", {
	description = "Show the manifest, dependencies, files and dependents of a module.",
	permission = "dev.console",
	args = {{name = "module", type = "string"}},
	run = function(ply, args)
		local module = findModule(ply, args.module)
		if not module then return end

		Dev:Print(ply, Dev:DescribeModule(module))
	end,
})

MODULE:Command("reload", {
	description = "Hot reload a module on the server and on every client.",
	permission = "dev.reload",
	audit = true,
	args = {{name = "module", type = "string"}},
	run = function(ply, args)
		local module, id = findModule(ply, args.module)
		if not module then return end

		local ok, problem = Modules:Reload(id)

		if not ok then
			Commands:Reply(ply, "error", "dev.reload_failed", id, problem)

			return
		end

		Commands:Reply(ply, "success", "dev.reloaded", id, string.format(TIME_FORMAT, module.loadTime or 0))
	end,
})

toggleCommand("enablemodule", true, "dev.module_enabled", "Load a module that was disabled or unloaded.")
toggleCommand("disablemodule", false, "dev.module_disabled", "Unload a module that nothing else requires.")

MODULE:Command("depcheck", {
	description = "Validate module dependencies, optional versions and API ranges.",
	permission = "dev.console",
	run = function(ply)
		local problems = Dev:CheckDependencies()

		if #problems == 0 then
			Dev:Print(ply, {L("dev.depcheck_ok", #Modules:List())})

			return
		end

		table.insert(problems, 1, L("dev.depcheck_found", #problems))
		Dev:Print(ply, problems)
	end,
})
