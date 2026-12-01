local Modules = DarkRP.Modules

local Net = DarkRP.Net

Net:Receive("core/module-reload", function(id)
	if not Modules:Find(id) then return end

	Modules:Reload(id)
end)

Net:Receive("core/config-reload", function()
	Modules:ReloadConfig()
end)
