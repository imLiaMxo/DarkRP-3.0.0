local MODULE = DarkRP.Modules:Get("admin")

local UI = DarkRP.UI
local L = DarkRP.L
local FRAME_WIDTH = 520
local FRAME_HEIGHT = 420
local POSITION_FORMAT = "%.0f, %.0f, %.0f"

local frame

local function addField(parent, label, value)
	if value == nil or value == "" then return end

	local row = UI:Label(parent, label .. ": " .. tostring(value), "Body")

	row:Dock(TOP)
	row:DockMargin(0, 0, 0, UI:Metric("gap"))
end

local function ownerText(info)
	if info.owner == "" then return info.ownerId end
	if info.ownerId == "" then return info.owner end

	return info.owner .. " (" .. info.ownerId .. ")"
end

local function show(info)
	if IsValid(frame) then
		frame:Close()
	end

	frame = UI:Frame(L("admin.entity_title"), FRAME_WIDTH, FRAME_HEIGHT, "box")

	local scroll = UI:Scroll(frame)
	local position = info.position

	scroll:Dock(FILL)
	addField(scroll, L("admin.entity_class"), info.class)
	addField(scroll, L("admin.entity_index"), info.index)
	addField(scroll, L("admin.entity_model"), info.model)
	addField(scroll, L("admin.entity_position"), string.format(POSITION_FORMAT, position.x, position.y, position.z))
	addField(scroll, L("admin.entity_owner"), ownerText(info))
	addField(scroll, L("admin.entity_persistent"), info.persistId)
	addField(scroll, L("admin.entity_health"), info.health)

	if info.mapId >= 0 then
		addField(scroll, L("admin.entity_map"), info.mapId)
	end

	for key, value in SortedPairs(info.data) do
		addField(scroll, key, value)
	end
end

MODULE:On("AdminEntityInfo", "show-entity-info", show)
