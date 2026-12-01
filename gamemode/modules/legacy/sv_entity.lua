local Legacy = DarkRP.Legacy

local ENTITY = FindMetaTable("Entity")

local function property()
	return DarkRP.Services:Get("Property")
end

function ENTITY:keysOwn(ply)
	local service = property()

	Legacy:Deprecated("Entity:keysOwn", "DarkRP.Property:Assign")

	if service then
		service:Assign(ply, self)
	end
end

function ENTITY:keysUnOwn()
	local service = property()

	Legacy:Deprecated("Entity:keysUnOwn", "DarkRP.Property:Release")

	if service then
		service:Release(self)
	end
end

function ENTITY:keysLock()
	local service = property()

	Legacy:Deprecated("Entity:keysLock", "DarkRP.Property:SetLocked")

	if service then
		service:SetLocked(self, true)
	end
end

function ENTITY:keysUnLock()
	local service = property()

	Legacy:Deprecated("Entity:keysUnLock", "DarkRP.Property:SetLocked")

	if service then
		service:SetLocked(self, false)
	end
end

function ENTITY:addKeysAllowedToOwn(ply)
	local service = property()
	local owner = service and service:GetOwner(self)

	Legacy:Deprecated("Entity:addKeysAllowedToOwn", "DarkRP.Property:AddCoOwner")

	if IsValid(owner) then
		service:AddCoOwner(owner, self, ply)
	end
end

function ENTITY:addKeysDoorOwner(ply)
	self:addKeysAllowedToOwn(ply)
end

function ENTITY:removeKeysDoorOwner(ply)
	local service = property()
	local owner = service and service:GetOwner(self)

	Legacy:Deprecated("Entity:removeKeysDoorOwner", "DarkRP.Property:RemoveCoOwner")

	if IsValid(owner) then
		service:RemoveCoOwner(owner, self, ply)
	end
end

function ENTITY:setKeysTitle(title)
	local service = property()

	Legacy:Deprecated("Entity:setKeysTitle", "DarkRP.Property:SetFixedTitle")

	if service then
		service:SetFixedTitle(self, title or "")
	end
end

function ENTITY:setKeysNonOwnable(unownable)
	local service = property()

	Legacy:Deprecated("Entity:setKeysNonOwnable", "DarkRP.Property:SetUnownable")

	if service then
		service:SetUnownable(self, unownable == true)
	end
end

function ENTITY:setDoorGroup(group)
	local service = property()

	Legacy:Deprecated("Entity:setDoorGroup", "DarkRP.Property:SetGroup")

	if service then
		service:SetGroup(self, group and Legacy:Slug(group) or nil)
	end
end
