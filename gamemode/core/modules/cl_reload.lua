local Modules = DarkRP.Modules

local Net = DarkRP.Net

Net:Receive("core/module-reload", function(id)
	if not Modules:Find(id) then return end

	Modules:Reload(id)
end)

Net:Receive("core/module-state", function(id, enabled)
	local module = Modules:Find(id)
	if not module then return end

	if enabled and module.status ~= "loaded" then
		Modules:Enable(id)
		Modules:Load(id)
	elseif not enabled then
		Modules:Disable(id)
		Modules:Unload(id)
	end
end)

Net:Receive("core/config-reload", function()
	Modules:ReloadConfig()
end)
