local MODULE = DarkRP.Modules:Get("crafting")
local Crafting = DarkRP.Crafting

local UI = DarkRP.UI
local L = DarkRP.L
local Items = DarkRP.Items
local Inventory = DarkRP.Inventory
local FRAME_WIDTH = 640
local FRAME_HEIGHT = 560
local ROW_HEIGHT = 84
local BUTTON_WIDTH = 120
local PROGRESS_HEIGHT = 26
local TIME_DECIMALS = 1
local ROW_LINES = 3
local THIRD_LINE = 2

local panel = {}

local function entryList(entries, counted)
	local parts = {}

	for _, entry in ipairs(entries) do
		local name = Items:GetName(entry.item)

		if counted then
			parts[#parts + 1] = string.format("%s %d/%d", name, Inventory:CountOwn(entry.item), entry.amount)
		else
			parts[#parts + 1] = string.format("%s x%d", name, entry.amount)
		end
	end

	return table.concat(parts, ", ")
end

local function toolList(tools)
	local names = {}

	for _, tool in ipairs(tools) do
		names[#names + 1] = Items:GetName(tool)
	end

	return table.concat(names, ", ")
end

local function paintRecipe(recipe)
	return function(_, width, height)
		local colors = UI.colors
		local padding = UI:Metric("padding")
		local line = (height - padding * 2) / ROW_LINES
		local ready = Crafting:HasIngredients(recipe)
		local seconds = math.Round(Crafting:Duration(recipe), TIME_DECIMALS)
		local needs = L("crafting.requires", entryList(recipe.inputs, true))

		if #recipe.tools > 0 then
			needs = needs .. "  " .. L("crafting.tools", toolList(recipe.tools))
		end

		UI:Card(0, 0, width, height, colors.raised, colors.border)
		UI:Text(Crafting:GetName(recipe) .. "  " .. L("crafting.seconds", seconds), "BodyBold", padding, padding)
		UI:Text(needs, "Small", padding, padding + line, ready and colors.success or colors.muted)
		UI:Text(L("crafting.makes", entryList(recipe.outputs, false)), "Small", padding, padding + line * THIRD_LINE, colors.muted)
	end
end

local function addRecipe(parent, recipe, station)
	local row = UI:Row(parent, UI:Scale(ROW_HEIGHT), "surface")

	row.Paint = paintRecipe(recipe)

	local button = UI:Button(row, L("crafting.craft"), function()
		Crafting:RequestCraft(recipe.id, station)
	end, "primary")

	button:Dock(RIGHT)
	button:SetWide(UI:Scale(BUTTON_WIDTH))
	button:DockMargin(0, UI:Metric("padding"), UI:Metric("padding"), UI:Metric("padding"))
	button.Think = function(control)
		control:SetEnabled(not Crafting:GetActive() and Crafting:HasIngredients(recipe))
	end
end

local function buildProgress(frame)
	local bar = UI:Panel(frame, false)

	bar:Dock(BOTTOM)
	bar:SetTall(UI:Scale(PROGRESS_HEIGHT))
	bar:DockMargin(0, UI:Metric("gap"), 0, 0)

	bar.Paint = function(_, width, height)
		local active = Crafting:GetActive()
		if not active then return end

		local recipe = Crafting:GetRecipe(active.recipe)
		local label = recipe and Crafting:GetName(recipe) or ""

		UI:Bar(0, 0, width, height, Crafting:Progress(), UI.colors.accent)
		UI:Text(label, "Small", width / 2, height / 2, UI.colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local cancel = UI:Button(frame, L("crafting.cancel"), function() Crafting:RequestCancel() end, "danger")

	cancel:Dock(BOTTOM)
	cancel:DockMargin(0, UI:Metric("gap"), 0, 0)
	cancel.Think = function(control)
		control:SetEnabled(Crafting:GetActive() ~= nil)
	end
end

local function visibleRecipes(stationId)
	local visible = {}

	for _, recipe in ipairs(Crafting:GetRecipes(stationId)) do
		if Crafting:IsAllowed(LocalPlayer(), recipe) then
			visible[#visible + 1] = recipe
		end
	end

	return visible
end

function panel.Open(stationId, station)
	if IsValid(panel.frame) then
		panel.frame:Close()
	end

	local definition = stationId and Crafting:GetStation(stationId)
	local title = definition and L(definition.name) or L("crafting.title")
	local recipes = visibleRecipes(stationId)

	panel.frame = UI:Frame(title, FRAME_WIDTH, FRAME_HEIGHT, "hammer")
	buildProgress(panel.frame)

	local scroll = UI:Scroll(panel.frame)

	scroll:Dock(FILL)

	if #recipes == 0 then
		UI:Label(scroll, L("crafting.none"), "Body", UI.colors.muted):Dock(TOP)
	end

	for _, recipe in ipairs(recipes) do
		addRecipe(scroll, recipe, station)
	end
end

function Crafting:OpenMenu(stationId, station)
	panel.Open(stationId, station)
end

MODULE:On("CraftingMenuRequested", "open-menu", panel.Open)
