local Modules = DarkRP.Modules

local Events = DarkRP.Events

function Modules:SetEnabled(id, enabled)
	local module = self.registry[id]
	if not module then return false, "unknown module" end

	if enabled then
		self:Enable(id)

		if module.status == "loaded" then return true end

		local problem = self:UnmetRequirement(module, self:Loaded())
		if problem then return false, problem end

		self:Load(id)

		return true
	end

	local dependents = self:Dependents(id)

	if #dependents > 0 then
		return false, "required by " .. table.concat(dependents, ", ")
	end

	self:Disable(id)
	self:Unload(id)

	return true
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
