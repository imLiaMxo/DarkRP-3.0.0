local MODULE = DarkRP.Modules:Get("property")
local Property = DarkRP.Property

local Net = DarkRP.Net
local Events = DarkRP.Events
local Config = DarkRP.Config
local Economy = DarkRP.Economy
local Currency = DarkRP.Currency
local Commands = DarkRP.Commands
local PlayerData = DarkRP.PlayerData
local Util = DarkRP.Util
local Permissions = DarkRP.Permissions
local SYNC_CHUNK = Property.SYNC_CHUNK
local LOCK_SOUND = "doors/door_latch3.wav"
local UNLOCK_SOUND = "doors/door_latch1.wav"
local KNOCK_SOUND = "physics/wood/wood_crate_impact_hard2.wav"
local TITLE_PATTERN = "^[%w%s%p]+$"

function Property:Record(entity)
	local index = entity:EntIndex()
	local record = self.doors[index]

	if not record then
		record = {entity = entity, coOwners = {}, title = ""}
		self.doors[index] = record
	end

	return record
end

function Property:GetOwner(entity)
	local record = self:GetRecord(entity)

	return record and record.owner or nil
end

function Property:IsCoOwner(ply, entity)
	local record = self:GetRecord(entity)

	return record ~= nil and record.coOwners[ply] == true
end

local function isBlank(record)
	local unset = not IsValid(record.owner) and record.title == "" and not record.group

	return unset and not record.unownable and not record.price and next(record.coOwners) == nil
end

local function pack(entity, record)
	local coOwners = {}

	for ply in pairs(record.coOwners) do
		if IsValid(ply) then
			coOwners[#coOwners + 1] = ply:EntIndex()
		end
	end

	return {
		index = entity:EntIndex(),
		owner = IsValid(record.owner) and record.owner:EntIndex() or 0,
		coOwners = coOwners,
		title = record.title,
		group = record.group or "",
		unownable = record.unownable == true,
		price = record.price,
	}
end

function Property:Publish(entity)
	local index = entity:EntIndex()
	local record = self.doors[index]

	if not record or isBlank(record) then
		self.doors[index] = nil
		Net:Broadcast("property/clear", index)

		return
	end

	Net:Broadcast("property/door", pack(entity, record))
end

function Property:Sync(ply)
	local records = {}

	for _, record in pairs(self.doors) do
		if IsValid(record.entity) then
			records[#records + 1] = pack(record.entity, record)
		end
	end

	for first = 1, #records, SYNC_CHUNK do
		local chunk = {}

		for i = first, math.min(first + SYNC_CHUNK - 1, #records) do
			chunk[#chunk + 1] = records[i]
		end

		Net:Send("property/doors", ply, chunk)
	end
end

function Property:OwnedBy(ply)
	local owned = {}

	for _, record in pairs(self.doors) do
		if record.owner == ply and IsValid(record.entity) then
			owned[#owned + 1] = record.entity
		end
	end

	return owned
end

function Property:CountOwned(ply)
	return #self:OwnedBy(ply)
end

function Property:SetLocked(entity, locked, actor)
	entity:Fire(locked and "lock" or "unlock", "", 0)
	entity:EmitSound(locked and LOCK_SOUND or UNLOCK_SOUND)
	Events:Emit(locked and "DoorLocked" or "DoorUnlocked", entity, actor)
end

function Property:Open(entity)
	entity:Fire("unlock", "", 0)
	entity:Fire("open", "", 0)
end

function Property:Release(entity)
	local record = self:GetRecord(entity)
	if not record then return end

	record.owner = nil
	record.ownerId = nil
	record.paid = nil
	record.coOwners = {}
	record.title = record.fixedTitle or ""

	if Config:Get("property.unlockOnRelease") then
		entity:Fire("unlock", "", 0)
	end

	self:Publish(entity)
end

function Property:CanBuy(ply, entity)
	if not self:IsProperty(entity) or self:IsUnownable(entity) or self:GetGroup(entity) then
		return false, "property.not_ownable"
	end

	if self:IsOwned(entity) then return false, "property.already_owned" end
	if not self:InRange(ply, entity) then return false, "core.too_far" end
	if self:CountOwned(ply) >= Config:Get("property.maxDoors") then return false, "property.limit" end

	local allowed, reason = Events:Query("CanPlayerBuyDoor", ply, entity)
	if allowed == false then return false, reason or "core.failed" end

	return true
end

function Property:Buy(ply, entity)
	local ok, problem = self:CanBuy(ply, entity)
	if not ok then return false, problem end

	local price = self:GetPriceMinor(entity, ply)

	local paid, failure, receipt = Economy:Purchase(ply, Currency:ToMajor(price), {
		reason = "property_purchase",
		source = "property",
		actor = ply,
	})

	if not paid then return false, failure end

	local record = self:Record(entity)

	record.owner = ply
	record.ownerId = ply:SteamID64()
	record.paid = price
	self:Publish(entity)
	Events:Emit("PlayerBoughtDoor", ply, entity, receipt.total)

	return true, nil, receipt
end

function Property:Assign(ply, entity, paid)
	local record = self:Record(entity)

	record.owner = ply
	record.ownerId = ply:SteamID64()
	record.paid = paid or 0
	self:Publish(entity)
end

function Property:Sell(ply, entity)
	if not self:IsProperty(entity) or not self:IsOwner(ply, entity) then return false, "property.not_owner" end

	local record = self:GetRecord(entity)
	local refund = math.floor((record.paid or 0) * Config:Get("property.refundRatio"))

	self:Release(entity)

	if refund > 0 then
		Economy:Post({
			to = Economy:GetWallet(ply),
			amount = refund,
			reason = "property_sale",
			source = "property",
			actor = ply,
		})
	end

	Events:Emit("PlayerSoldDoor", ply, entity, Currency:ToMajor(refund))

	return true, nil, refund
end

function Property:SellAll(ply)
	local count, total = 0, 0

	for _, entity in ipairs(self:OwnedBy(ply)) do
		local ok, _, refund = self:Sell(ply, entity)

		if ok then
			count = count + 1
			total = total + refund
		end
	end

	return count, total
end

function Property:ReleaseAll(ply)
	for _, record in pairs(self.doors) do
		local entity = record.entity

		if record.owner == ply and IsValid(entity) then
			self:Release(entity)
		elseif record.coOwners[ply] and IsValid(entity) then
			record.coOwners[ply] = nil
			self:Publish(entity)
		end
	end
end

function Property:AddCoOwner(owner, entity, target)
	if not self:IsProperty(entity) or not self:IsOwner(owner, entity) then return false, "property.not_owner" end
	if target == owner then return false, "property.coowner_self" end

	local record = self:GetRecord(entity)

	if table.Count(record.coOwners) >= Config:Get("property.maxCoOwners") then return false, "property.coowner_limit" end

	record.coOwners[target] = true
	self:Publish(entity)
	Events:Emit("PlayerSharedDoor", owner, entity, target)

	return true
end

function Property:RemoveCoOwner(owner, entity, target)
	if not self:IsProperty(entity) or not self:IsOwner(owner, entity) then return false, "property.not_owner" end

	local record = self:GetRecord(entity)

	if not record.coOwners[target] then return false, "property.coowner_missing", target:Nick() end

	record.coOwners[target] = nil
	self:Publish(entity)

	return true
end

function Property:SetTitle(ply, entity, text)
	if not self:IsProperty(entity) then return false, "property.not_ownable" end

	local managed = Permissions:Has(ply, "property.manage")

	if not managed and not self:IsOwner(ply, entity) then return false, "property.not_owner" end

	local title = string.Trim(text)
	local valid = #title <= Config:Get("property.titleLength") and (title == "" or string.match(title, TITLE_PATTERN))

	if not valid then return false, "property.title_invalid" end

	local filtered = Events:Reduce("FilterChatText", title, ply, "property")

	self:Record(entity).title = filtered
	self:Publish(entity)

	return true
end

function Property:Knock(entity)
	entity:EmitSound(KNOCK_SOUND)
end

function Property:UseKeys(ply, lock)
	local entity = Util.EyeTrace(ply, Config:Get("property.range")).Entity

	if not self:IsProperty(entity) then return false end

	if not self:HasKeys(ply, entity) then
		self:Knock(entity)

		return false
	end

	self:SetLocked(entity, lock, ply)

	return true
end

function Property:LookedAt(ply)
	local entity = Util.EyeTrace(ply, Config:Get("property.range")).Entity

	if not self:IsProperty(entity) then return nil end

	return entity
end

local function reply(ply, ok, problem, phrase, ...)
	if not ok then
		Commands:Reply(ply, "error", problem or "core.failed", ...)

		return false
	end

	Commands:Reply(ply, "success", phrase, ...)

	return true
end

function Property:RequestBuy(ply, entity)
	local ok, problem, receipt = self:Buy(ply, entity)

	return reply(ply, ok, problem, "property.bought", ok and Currency:FormatMajor(receipt.total) or nil)
end

function Property:RequestSell(ply, entity)
	local ok, problem, refund = self:Sell(ply, entity)

	return reply(ply, ok, problem, "property.sold", ok and Currency:Format(refund) or nil)
end

function Property:RequestTitle(ply, entity, text)
	local ok, problem = self:SetTitle(ply, entity, text)

	return reply(ply, ok, problem, "property.title_set")
end

function Property:RequestLock(ply, entity, lock)
	if not self:IsProperty(entity) or not self:HasKeys(ply, entity) then
		return reply(ply, false, "property.no_keys")
	end

	self:SetLocked(entity, lock, ply)

	return reply(ply, true, nil, lock and "property.locked" or "property.unlocked")
end

function Property:RequestShare(ply, entity, name, share)
	local target, problem = Util.FindPlayer(name)

	if not target then
		return reply(ply, false, problem == "ambiguous" and "core.player_ambiguous" or "core.player_not_found", name)
	end

	if not share then
		local ok, failure, detail = self:RemoveCoOwner(ply, entity, target)

		return reply(ply, ok, failure, "property.coowner_removed", ok and target:Nick() or detail)
	end

	local ok, failure = self:AddCoOwner(ply, entity, target)

	if ok then
		Commands:Reply(target, "info", "property.coowner_notice", ply:Nick())
	end

	return reply(ply, ok, failure, "property.coowner_added", target:Nick())
end

MODULE:On("PlayerReady", "sync-doors", function(ply)
	Property:Sync(ply)
end)

MODULE:On("PlayerDataUnloading", "release-properties", function(ply)
	Property:ReleaseAll(ply)
end)

MODULE:Hook("EntityRemoved", "forget-door", function(entity)
	local index = entity:EntIndex()
	if not Property.doors[index] then return end

	Property.doors[index] = nil
	Net:Broadcast("property/clear", index)
end)

MODULE:On("PlayerBoughtDoor", "audit-purchase", function(ply, entity, price)
	Events:Emit("Audit", "property", "bought", {actor = ply, target = entity:GetClass(), data = {price = price, door = entity:MapCreationID()}})
end)

MODULE:Hook("PlayerDisconnected", "release-unloaded-owner", function(ply)
	if PlayerData:IsLoaded(ply) then return end

	Property:ReleaseAll(ply)
end)
