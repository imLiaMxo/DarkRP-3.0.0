local MODULE = DarkRP.Modules:Get("interaction")
local Interactions = DarkRP.Interactions

local UI = DarkRP.UI
local L = DarkRP.L
local Events = DarkRP.Events
local IsValid = IsValid
local team = team
local PROFILE_WIDTH = 380
local PROFILE_BASE_HEIGHT = 80
local PROFILE_ROW_HEIGHT = 48
local LABEL_WIDTH = 130
local DEFAULT_ORDER = 100

local profile = {}

Interactions.profileFields = Interactions.profileFields or {}

local function byOrder(left, right)
	if left.order ~= right.order then return left.order < right.order end

	return left.id < right.id
end

local function sortedFields()
	local fields = {}

	for _, field in pairs(Interactions.profileFields) do
		fields[#fields + 1] = field
	end

	table.sort(fields, byOrder)

	return fields
end

local function addRow(frame, field, value, color)
	local row = UI:Row(frame)
	local name = UI:Label(row, L(field.label), "Body", UI.colors.muted)

	name:Dock(LEFT)
	name:SetWide(UI:Scale(LABEL_WIDTH))
	UI:Label(row, value, "BodyBold", color):Dock(FILL)
end

function Interactions:RegisterProfileField(id, field)
	field.id = id
	field.order = field.order or DEFAULT_ORDER
	self.profileFields[id] = field
end

function Interactions:RemoveProfileField(id)
	self.profileFields[id] = nil
end

function Interactions:CloseProfile()
	if not IsValid(profile.frame) then return end

	profile.frame:Close()
	profile.frame = nil
end

function Interactions:OpenProfile(target)
	if not IsValid(target) or not target:IsPlayer() then return nil end

	self:CloseProfile()

	local rows = {}

	for _, field in ipairs(sortedFields()) do
		local value, color = field.value(target)

		if value then
			rows[#rows + 1] = {field = field, value = value, color = color}
		end
	end

	local frame = UI:Frame(L("interaction.profile_title"), PROFILE_WIDTH, PROFILE_BASE_HEIGHT + #rows * PROFILE_ROW_HEIGHT)

	for _, row in ipairs(rows) do
		addRow(frame, row.field, row.value, row.color)
	end

	profile.frame = frame
	Events:Emit("ProfileOpened", target, frame)

	return frame
end

Interactions:RegisterProfileField("name", {
	label = "interaction.profile_name",
	order = 10,
	value = function(target) return target:Nick() end,
})

Interactions:RegisterProfileField("job", {
	label = "interaction.profile_job",
	order = 20,
	value = function(target) return team.GetName(target:Team()), team.GetColor(target:Team()) end,
})

Interactions:RegisterProfileField("group", {
	label = "interaction.profile_group",
	order = 30,
	value = function(target)
		local permissions = DarkRP.Permissions
		local id = permissions:GetPrimaryGroup(target)
		local group = permissions:GetGroup(id)

		return group and group.name or id, group and group.color or nil
	end,
})

MODULE:OnUnload(function()
	Interactions:CloseProfile()
end)
