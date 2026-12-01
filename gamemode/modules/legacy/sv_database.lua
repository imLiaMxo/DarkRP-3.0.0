local MODULE = DarkRP.Modules:Get("legacy")

local Compat = DarkRP.Compat
local SITE_LEVEL = 3

MODULE:On("ConfigLoaded", "apply-legacy-database", function()
	local settings = RP_MySQLConfig

	if not istable(settings) or not settings.EnableMySQL then return end

	Compat:Deprecated("RP_MySQLConfig", "DarkRP.Database:Configure", SITE_LEVEL)

	DarkRP.Database:Configure({
		driver = "mysql",
		host = settings.Host,
		username = settings.Username,
		password = settings.Password,
		database = settings.Database_name,
		port = settings.Database_port,
	})
end)
