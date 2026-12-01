local Modules = DarkRP.Modules

local Events = DarkRP.Events
local Net = DarkRP.Net

function Modules:SetEnabled(id, enabled)
	local module = self.registry[id]
	if not module then return false, "unknown module" end

	if enabled then
		self:Enable(id)

		if module.status == "loaded" then return true end

		local problem = self:UnmetRequirement(module, self:Loaded())
		if problem then return false, problem end

		self:Load(id)
		Net:Broadcast("core/module-state", id, true)

		return true
	end

	local dependents = self:Dependents(id)

	if #dependents > 0 then
		return false, "required by " .. table.concat(dependents, ", ")
	end

	self:Disable(id)
	self:Unload(id)
	Net:Broadcast("core/module-state", id, false)

	return true
end

function Modules:Publish(module)
	for _, path in ipairs(self:FilesOf(module)) do
		if DarkRP.RealmOf(path) ~= "server" then
			AddCSLuaFile(path)
		end
	end

	self:PublishScripted(module)
end

function Modules:PublishInactive()
	for _, module in pairs(self.registry) do
		if module.status ~= "loaded" then
			self:Publish(module)
		end
	end
end

function Modules:Loaded()
	local loaded = {}

	for id, module in pairs(self.registry) do
		if module.status == "loaded" then
			loaded[id] = module
		end
	end

	return loaded
end

Events:On("ModuleReloaded", "core/announce-reload", function(id)
	DarkRP.Log:Info("modules", "reloaded '%s'", id)
end)
