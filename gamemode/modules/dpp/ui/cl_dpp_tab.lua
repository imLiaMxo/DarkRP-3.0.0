local MODULE = DarkRP.Modules:Get("dpp")
local DPP = DarkRP.DPP
local UI = DarkRP.Services:Get("UI")

if not UI then return end

local L = DarkRP.L
local Net = DarkRP.Net
local Vars = DarkRP.Vars
local Config = DarkRP.Config
local Permissions = DarkRP.Permissions
local TAB_ORDER = 650
local AVATAR_SIZE = 28
local ROW_HEIGHT = 44
local MODEL_ROW_HEIGHT = 34
local ENTRY_WIDTH = 360
local REFRESH_DELAY = 0.6
local REFRESH_TIMER = "refresh-overview"

local overview = {}
local playersPanel
local modelsPanel

local function addSection(parent, title, icon, info)
	local section = UI:Section(parent, title, icon)

	section:Dock(TOP)
	section:DockMargin(0, 0, 0, UI:Metric("padding"))
	section:SetInfo(info)

	return section
end

local function centre(control, row, left, right)
	local inset = math.max((row:GetTall() - control:GetTall()) / 2, 0)

	control:DockMargin(left or UI:Metric("gap") / 2, inset, right or 0, inset)
end

local function addToggle(row, steamId, action)
	local button = UI:Button(row, L("dpp.action." .. action), function()
		DPP:ToggleBuddy(steamId, action)
	end)

	button:Dock(RIGHT)
	button:SizeToLabel()
	centre(button, row)
	button.Think = function(control)
		control:SetVariant(DPP:HasFlag(DPP:GetBuddyFlags(steamId), action) and "primary" or "default")
	end
end

local function addBuddyRow(section, steamId, name, ply)
	local row = UI:Row(section, UI:Scale(ROW_HEIGHT))
	local label = UI:Label(row, name, "BodyBold")

	if ply then
		local avatar = UI:Avatar(row, ply, UI:Scale(AVATAR_SIZE))

		avatar:Dock(LEFT)
		centre(avatar, row, 0, UI:Metric("gap"))
	end

	for index = #DPP.ACTIONS, 1, -1 do
		addToggle(row, steamId, DPP.ACTIONS[index])
	end

	label:Dock(FILL)
end

local function buildBuddies(parent)
	local section = addSection(parent, L("dpp.ui.buddies"), "users", L("dpp.ui.buddies_info"))
	local listed, rows = {}, 0

	for _, ply in player.Iterator() do
		if ply ~= LocalPlayer() then
			listed[ply:SteamID64()] = true
			rows = rows + 1
			addBuddyRow(section, ply:SteamID64(), ply:Nick(), ply)
		end
	end

	for _, buddy in ipairs(DPP:GetBuddyList()) do
		if not listed[buddy.steamId] then
			rows = rows + 1
			addBuddyRow(section, buddy.steamId, buddy.name .. "  (" .. L("dpp.ui.offline") .. ")")
		end
	end

	if rows == 0 then
		rows = 1
		UI:Label(UI:Row(section, UI:Scale(ROW_HEIGHT)), L("dpp.ui.no_players"), "Body", UI.colors.muted):Dock(FILL)
	end

	section:FitRows(rows, UI:Scale(ROW_HEIGHT))
end

local function ownText()
	local ply = LocalPlayer()
	local limit = Vars:Get(ply, "propLimit") or 0

	return L("dpp.ui.mine_info", Vars:Get(ply, "propCount") or 0, limit > 0 and tostring(limit) or L("dpp.ui.unlimited"))
end

local function buildOwn(parent)
	local section = addSection(parent, L("dpp.ui.mine"), "box")
	local row = UI:Row(section, UI:Scale(ROW_HEIGHT))
	local label = UI:Label(row, ownText(), "Body", UI.colors.muted)

	local button = UI:Button(row, L("dpp.ui.remove_mine"), function()
		UI:Confirm({
			title = L("dpp.ui.remove_mine"),
			text = L("dpp.ui.remove_mine_text"),
			danger = true,
			onConfirm = function() Net:SendToServer("dpp/cleanup-own") end,
		})
	end, "danger", "trash")

	button:Dock(RIGHT)
	button:SizeToLabel()
	centre(button, row)
	label:Dock(FILL)
	label.Think = function(control) control:SetText(ownText()) end
	section:FitRows(1, UI:Scale(ROW_HEIGHT))
end

local function requestOverview()
	Net:SendToServer("dpp/overview-request")
end

local function cleanup(...)
	RunConsoleCommand("darkrp", ...)
	MODULE:Timer(REFRESH_TIMER, REFRESH_DELAY, 1, requestOverview)
end

local function addOwnerRow(section, owner)
	local row = UI:Row(section, UI:Scale(ROW_HEIGHT))
	local detail = owner.online and L("dpp.ui.entities", owner.count) or (L("dpp.ui.entities", owner.count) .. "  \194\183  " .. L("dpp.ui.left"))

	local button = UI:Button(row, L("dpp.ui.cleanup"), function()
		cleanup("cleanup", owner.steamId)
	end)

	local count = UI:Label(row, detail, "Small", owner.online and UI.colors.muted or UI.colors.warning)
	local name = UI:Label(row, owner.name, "BodyBold")

	button:Dock(RIGHT)
	button:SizeToLabel()
	centre(button, row, UI:Metric("padding"))
	count:Dock(RIGHT)
	name:Dock(FILL)
end

local function populatePlayers()
	if not IsValid(playersPanel) then return end

	playersPanel:Clear()

	for _, owner in ipairs(overview) do
		addOwnerRow(playersPanel, owner)
	end

	local footer = UI:Row(playersPanel, UI:Scale(ROW_HEIGHT))

	if #overview == 0 then
		UI:Label(footer, L("dpp.ui.nothing_owned"), "Body", UI.colors.muted):Dock(FILL)
	else
		local button = UI:Button(footer, L("dpp.ui.cleanup_left"), function() cleanup("cleanupdisconnected") end)

		button:Dock(LEFT)
		button:SizeToLabel()
		centre(button, footer, 0)
	end

	playersPanel:FitRows(#overview + 1, UI:Scale(ROW_HEIGHT))
	playersPanel:InvalidateParent()
end

local function buildPlayers(parent)
	playersPanel = addSection(parent, L("dpp.ui.players"), "users", L("dpp.ui.players_info"))
	populatePlayers()
	requestOverview()
end

local function addModelRow(section, model)
	local row = UI:Row(section, UI:Scale(MODEL_ROW_HEIGHT))
	local label = UI:Label(row, model, "Small", UI.colors.text)

	local remove = UI:IconButton(row, "close", function()
		RunConsoleCommand("darkrp", "unblockmodel", model)
	end, "danger")

	remove:Dock(RIGHT)
	remove:SetWide(row:GetTall())
	label:Dock(FILL)
end

local function addModelControls(section)
	local row = UI:Row(section, UI:Scale(ROW_HEIGHT))
	local entry = UI:TextEntry(row, L("dpp.ui.model_placeholder"), "box")

	local function submit()
		local model = string.Trim(entry:GetText())
		if model == "" then return end

		RunConsoleCommand("darkrp", "blockmodel", model)
		entry:SetText("")
	end

	local aimed = UI:Button(row, L("dpp.ui.add_aimed"), function() RunConsoleCommand("darkrp", "blockmodel") end)
	local add = UI:Button(row, L("dpp.ui.add_model"), submit, "primary", "plus")

	entry:Dock(LEFT)
	entry:SetWide(UI:Scale(ENTRY_WIDTH))
	centre(entry, row, 0)
	entry.OnEnter = submit
	add:Dock(LEFT)
	add:SizeToLabel()
	centre(add, row)
	aimed:Dock(LEFT)
	aimed:SizeToLabel()
	centre(aimed, row)
end

local function populateModels()
	if not IsValid(modelsPanel) then return end

	local models = Config:Get("dpp.blockedModels")
	local rowHeight, modelHeight = UI:Scale(ROW_HEIGHT), UI:Scale(MODEL_ROW_HEIGHT)

	modelsPanel:Clear()
	modelsPanel:SetInfo(L(Config:Get("dpp.modelWhitelist") and "dpp.ui.models_allowed" or "dpp.ui.models_blocked"))
	addModelControls(modelsPanel)

	for _, model in ipairs(models) do
		addModelRow(modelsPanel, model)
	end

	modelsPanel:FitRows(#models, modelHeight)
	modelsPanel:SetTall(modelsPanel:GetTall() + rowHeight + UI:Metric("gap"))
	modelsPanel:InvalidateParent()
end

local function buildModels(parent)
	modelsPanel = addSection(parent, L("dpp.ui.models"), "ban")
	populateModels()
end

local function build(parent)
	local scroll = UI:Scroll(parent)
	local ply = LocalPlayer()

	scroll:Dock(FILL)

	if Config:Get("dpp.buddies") then
		buildBuddies(scroll)
	end

	buildOwn(scroll)

	if Permissions:Has(ply, "dpp.cleanup") then
		buildPlayers(scroll)
	end

	if Permissions:Has(ply, "dpp.manage") then
		buildModels(scroll)
	end
end

UI.Menu:RegisterTab("dpp", {
	title = "dpp.tab",
	icon = "lock",
	order = TAB_ORDER,
	build = build,
})

MODULE:Receive("dpp/overview", function(owners)
	overview = owners
	populatePlayers()
end)

Config:Watch("dpp.blockedModels", "dpp/model-list", populateModels)
Config:Watch("dpp.modelWhitelist", "dpp/model-list", populateModels)

MODULE:OnUnload(function()
	UI.Menu:RemoveTab("dpp")
	Config:Unwatch("dpp.blockedModels", "dpp/model-list")
	Config:Unwatch("dpp.modelWhitelist", "dpp/model-list")
end)
