local MODULE = DarkRP.Modules:Get("police")

local UI = DarkRP.UI
local L = DarkRP.L
local FRAME_WIDTH = 420
local FRAME_HEIGHT = 460

local function addLine(parent, text, color)
	local label = UI:Label(parent, text, "Body", color)

	label:Dock(TOP)
	label:DockMargin(0, 0, 0, UI:Metric("gap"))
end

local function show(target, licensed, weapons, items)
	local name = IsValid(target) and target:Nick() or ""
	local frame = UI:Frame(L("police.search_header", name), FRAME_WIDTH, FRAME_HEIGHT, "search")
	local scroll = UI:Scroll(frame)

	scroll:Dock(FILL)
	addLine(scroll, L("police.search_licence", L(licensed and "police.yes" or "police.no")), UI.colors.muted)

	for _, class in ipairs(weapons) do
		addLine(scroll, L("police.search_weapon", class))
	end

	for _, item in ipairs(items) do
		addLine(scroll, L("police.search_item", L(item.name), item.amount), UI.colors.danger)
	end

	if #items == 0 then
		addLine(scroll, L("police.search_clean"), UI.colors.success)
	end
end

MODULE:On("PoliceSearchResult", "show-search", show)
