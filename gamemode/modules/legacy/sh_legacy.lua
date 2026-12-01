local MODULE = DarkRP.Modules:Get("legacy")
local Legacy = MODULE:Service("Legacy")

local Compat = DarkRP.Compat
local SLUG_PATTERN = "[^%w]+"
local WRAPPER_LEVEL = 4
local INDIRECT_LEVEL = 5

Legacy.jobs = Legacy.jobs or {}
Legacy.entries = Legacy.entries or {}

RPExtraTeams = RPExtraTeams or {}
RPExtraTeamDoors = RPExtraTeamDoors or {}
CustomShipments = CustomShipments or {}
CustomVehicles = CustomVehicles or {}
DarkRPEntities = DarkRPEntities or {}

function Legacy:Slug(text)
	local slug = string.gsub(string.lower(tostring(text)), SLUG_PATTERN, "_")

	return string.Trim(slug, "_")
end

function Legacy:Deprecated(name, replacement)
	Compat:Deprecated(name, replacement, INDIRECT_LEVEL)
end

function Legacy:Unsupported(name, detail)
	Compat:Unsupported(name, detail, INDIRECT_LEVEL)
end

function Legacy:Expose(name, replacement, callback)
	DarkRP[name] = function(...)
		Compat:Deprecated("DarkRP." .. name, replacement, WRAPPER_LEVEL)

		return callback(...)
	end
end

function Legacy:ExposeGlobal(name, replacement, callback)
	_G[name] = function(...)
		Compat:Deprecated(name, replacement, WRAPPER_LEVEL)

		return callback(...)
	end
end

function Legacy:Stub(name, detail)
	DarkRP[name] = function()
		Compat:Unsupported("DarkRP." .. name, detail, WRAPPER_LEVEL)
	end
end

function Legacy:Service(name)
	return DarkRP.Services:Get(name)
end

MODULE:Permission("legacy.job.admin", {
	description = "Take jobs that DarkRP 2 marked as admin only.",
	default = "admin",
})

MODULE:Permission("legacy.job.superadmin", {
	description = "Take jobs that DarkRP 2 marked as superadmin only.",
	default = "superadmin",
})

MODULE:Permission("legacy.migrate", {
	description = "Import DarkRP 2 player data into the new tables.",
	default = false,
})
