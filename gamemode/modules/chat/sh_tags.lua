local Chat = DarkRP.Chat

local Config = DarkRP.Config
local Lang = DarkRP.Lang
local Permissions = DarkRP.Permissions
local DEFAULT_ORDER = 100
local GROUP_ORDER = 10

Chat.tags = Chat.tags or {}

local function byOrder(left, right)
	if left.order ~= right.order then return left.order < right.order end

	return left.id < right.id
end

local function resolve(definition, ply)
	if definition.resolve then return definition.resolve(ply) end
	if definition.check and not definition.check(ply) then return nil end

	return definition.text, definition.color
end

function Chat:RegisterTag(id, definition)
	definition.id = id
	definition.order = definition.order or DEFAULT_ORDER
	self.tags[id] = definition
	self.sortedTags = nil

	return definition
end

function Chat:RemoveTag(id)
	self.tags[id] = nil
	self.sortedTags = nil
end

function Chat:GetTags()
	if self.sortedTags then return self.sortedTags end

	local sorted = {}

	for _, definition in pairs(self.tags) do
		sorted[#sorted + 1] = definition
	end

	table.sort(sorted, byOrder)
	self.sortedTags = sorted

	return sorted
end

function Chat:TagsOf(ply)
	local found = {}
	if not IsValid(ply) or not ply:IsPlayer() or not Config:Get("chat.tags") then return found end

	for _, definition in ipairs(self:GetTags()) do
		local text, color = resolve(definition, ply)

		if text and text ~= "" then
			found[#found + 1] = {id = definition.id, text = Lang:Has(text) and Lang:Get(text) or text, color = color or definition.color}
		end
	end

	return found
end

Chat:RegisterTag("group", {
	order = GROUP_ORDER,
	resolve = function(ply)
		local group = Permissions:GetGroup(Permissions:GetPrimaryGroup(ply))
		if not group or group.weight <= 0 then return nil end

		return group.name, group.color
	end,
})
