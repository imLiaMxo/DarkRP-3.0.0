local ENTITY = FindMetaTable("Entity")

local function property()
	return DarkRP.Services:Get("Property")
end

function ENTITY:isDoor()
	local service = property()

	return service ~= nil and service:IsDoor(self)
end

function ENTITY:isKeysOwnable()
	local service = property()

	return service ~= nil and service:IsProperty(self)
end

function ENTITY:isKeysOwned()
	local service = property()

	return service ~= nil and service:IsProperty(self) and service:IsOwned(self)
end

function ENTITY:getDoorOwner()
	local service = property()

	return service and service:GetOwner(self) or nil
end

function ENTITY:isMasterOwner(ply)
	local service = property()

	return service ~= nil and service:IsOwner(ply, self)
end

function ENTITY:isKeysOwnedBy(ply)
	local service = property()

	return service ~= nil and (service:IsOwner(ply, self) or service:IsCoOwner(ply, self))
end

function ENTITY:isKeysAllowedToOwn(ply)
	local service = property()

	return service ~= nil and service:IsCoOwner(ply, self)
end

function ENTITY:getKeysNonOwnable()
	local service = property()

	return service ~= nil and service:IsUnownable(self)
end

function ENTITY:getKeysTitle()
	local service = property()
	local title = service and service:GetTitle(self) or ""

	return title ~= "" and title or nil
end

function ENTITY:getKeysDoorGroup()
	local service = property()

	return service and service:GetGroup(self) or nil
end

function ENTITY:getKeysCoOwners()
	local service = property()
	local record = service and service:GetRecord(self)

	return record and record.coOwners or nil
end

function ENTITY:doorIndex()
	return self:MapCreationID()
end

function DarkRP.doorIndexToEnt(index)
	return ents.GetMapCreatedEntity(index) or NULL
end
