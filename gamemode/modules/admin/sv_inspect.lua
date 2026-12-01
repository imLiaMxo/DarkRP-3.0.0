local MODULE = DarkRP.Modules:Get("admin")
local Admin = DarkRP.Admin

local Net = DarkRP.Net
local Config = DarkRP.Config
local Util = DarkRP.Util
local Services = DarkRP.Services
local Commands = DarkRP.Commands
local MAX_HEALTH = 2 ^ 31 - 1
local NO_MAP_ID = -1
local EMPTY = {}

local function ownerOf(entity)
	if entity:IsPlayer() then return entity:SteamID64(), entity:Nick() end

	local ownership = Services:Get("Ownership")
	if not ownership then return "", "" end

	return ownership:GetOwner(entity) or "", ownership:GetOwnerName(entity) or ""
end

local function exposedData(entity)
	local data = {}

	if not entity.GetInspectData then return data end

	for key, value in pairs(entity:GetInspectData() or EMPTY) do
		data[tostring(key)] = tostring(value)
	end

	return data
end

function Admin:InspectEntity(entity)
	local ownerId, ownerName = ownerOf(entity)
	local persistId = entity.darkrpPersistId

	return {
		index = entity:EntIndex(),
		class = entity:GetClass(),
		model = entity:GetModel() or "",
		position = entity:GetPos(),
		owner = ownerName,
		ownerId = ownerId,
		persistId = persistId and Util.FormatId(persistId) or "",
		health = math.Clamp(math.floor(entity:Health()), -MAX_HEALTH, MAX_HEALTH),
		mapId = entity:IsPlayer() and NO_MAP_ID or entity:MapCreationID(),
		data = exposedData(entity),
	}
end

function Admin:SendEntityInfo(actor, entity)
	if not IsValid(entity) then return false, "admin.not_looking" end

	local info = self:InspectEntity(entity)

	Net:Send(
		"admin/entity-info",
		actor,
		info.index,
		info.class,
		info.model,
		info.position,
		info.owner,
		info.ownerId,
		info.persistId,
		info.health,
		info.mapId,
		info.data
	)

	self:Log("inspect_entity", actor, info.class, {owner = info.ownerId})

	return true
end

MODULE:Command("inspect", {
	description = "Show details about the entity you are looking at.",
	permission = "admin.inspect.entity",
	playerOnly = true,
	run = function(actor)
		local entity = Util.EyeTrace(actor, Config:Get("admin.inspectRange")).Entity
		local ok, problem = Admin:SendEntityInfo(actor, entity)

		if not ok then
			Commands:Reply(actor, "error", problem)
		end
	end,
})
