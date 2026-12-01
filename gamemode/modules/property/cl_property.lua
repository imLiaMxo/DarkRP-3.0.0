local MODULE = DarkRP.Modules:Get("property")
local Property = DarkRP.Property

local Events = DarkRP.Events

local function store(record)
	local coOwners = {}

	for _, index in ipairs(record.coOwners) do
		coOwners[index] = true
	end

	record.coOwners = coOwners
	record.coOwnerCount = table.Count(coOwners)
	record.group = record.group ~= "" and record.group or nil
	Property.doors[record.index] = record
end

function Property:GetOwner(entity)
	local record = self:GetRecord(entity)
	if not record or record.owner == 0 then return nil end

	return Entity(record.owner)
end

function Property:IsCoOwner(ply, entity)
	local record = self:GetRecord(entity)

	return record ~= nil and record.coOwners[ply:EntIndex()] == true
end

MODULE:Receive("property/door", function(record)
	store(record)
	Events:Emit("PropertyChanged", record.index)
end)

MODULE:Receive("property/doors", function(records)
	for _, record in ipairs(records) do
		store(record)
	end

	Events:Emit("PropertyChanged")
end)

MODULE:Receive("property/clear", function(index)
	Property.doors[index] = nil
	Events:Emit("PropertyChanged", index)
end)
