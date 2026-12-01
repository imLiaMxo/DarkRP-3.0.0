local Config = DarkRP.Config

local Net = DarkRP.Net
local SERVER_OPTIONS = {source = "server"}

Net:Receive("core/config-sync", function(entries)
	for _, entry in ipairs(entries) do
		Config:Set(entry.key, entry.value, SERVER_OPTIONS)
	end
end)

Net:Receive("core/config-set", function(entry)
	Config:Set(entry.key, entry.value, SERVER_OPTIONS)
end)
