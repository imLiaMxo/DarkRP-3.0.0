local Admin = DarkRP.Admin

local UI = DarkRP.UI
local L = DarkRP.L
local Permissions = DarkRP.Permissions
local team = team
local VIEW_ORDER = 10
local LIST_WIDTH = 460
local DEFAULT_DURATION = "1h"

local selected

local function promptReason(title, onReason)
	UI:Prompt({title = title, label = L("admin.prompt_reason"), onSubmit = onReason})
end

local function promptTimed(title, onAnswer)
	UI:Prompt({
		title = title,
		label = L("admin.prompt_duration"),
		default = DEFAULT_DURATION,
		onSubmit = function(duration)
			promptReason(title, function(reason) onAnswer(duration, reason) end)
		end,
	})
end

local function reasoned(command)
	return function(steamId, title)
		promptReason(title, function(reason) Admin:Run(command, steamId, reason) end)
	end
end

local function timed(command)
	return function(steamId, title)
		promptTimed(title, function(duration, reason) Admin:Run(command, steamId, duration, reason) end)
	end
end

local function direct(command)
	return function(steamId)
		Admin:Run(command, steamId)
	end
end

local ACTIONS = {
	{label = "admin.action_investigate", permission = "admin.investigate", run = function(steamId) Admin:OpenInvestigation(steamId) end},
	{label = "admin.action_spectate", permission = "admin.spectate", run = direct("spectate")},
	{label = "admin.action_goto", permission = "admin.teleport", run = direct("goto")},
	{label = "admin.action_bring", permission = "admin.teleport", run = direct("bring")},
	{label = "admin.action_return", permission = "admin.teleport", run = direct("return")},
	{label = "admin.action_freeze", permission = "admin.freeze", run = direct("freeze")},
	{label = "admin.action_unfreeze", permission = "admin.freeze", run = direct("unfreeze")},
	{label = "admin.action_warn", permission = "admin.warn", run = reasoned("warn")},
	{label = "admin.action_mute", permission = "admin.mute", run = timed("mute")},
	{label = "admin.action_unmute", permission = "admin.mute", run = direct("unmute")},
	{label = "admin.action_gag", permission = "admin.gag", run = timed("gag")},
	{label = "admin.action_ungag", permission = "admin.gag", run = direct("ungag")},
	{label = "admin.action_slay", permission = "admin.slay", variant = "danger", run = direct("slay")},
	{label = "admin.action_kick", permission = "admin.kick", variant = "danger", run = reasoned("kick")},
	{label = "admin.action_ban", permission = "admin.ban", variant = "danger", run = timed("ban")},
}

local function addPlayerRow(list, ply)
	local row = vgui.Create("DButton", list)
	local steamId = ply:SteamID64()

	row:SetText("")
	row:Dock(TOP)
	row:SetTall(UI:Metric("rowHeight"))
	row:DockMargin(0, 0, 0, UI:Metric("gap"))
	row.DoClick = function() selected = steamId end

	row.Paint = function(_, width, height)
		if not IsValid(ply) then return end

		local padding = UI:Metric("padding")
		local group = Permissions:GetGroup(Permissions:GetPrimaryGroup(ply))

		UI:Card(0, 0, width, height, selected == steamId and UI.colors.hover or UI.colors.raised, selected == steamId and UI.colors.borderHover or UI.colors.border)
		UI:Text(ply:Nick(), "BodyBold", padding, height / 2, UI.colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI:Text(team.GetName(ply:Team()), "Small", width / 2, height / 2, team.GetColor(ply:Team()), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI:Text(group and group.name or "", "Small", width - padding, height / 2, UI.colors.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

local function addActions(parent)
	local viewer = LocalPlayer()

	for _, action in ipairs(ACTIONS) do
		if Permissions:Has(viewer, action.permission) then
			local title = L(action.label)
			local button = UI:Button(parent, title, function()
				if not selected then return end

				action.run(selected, title)
			end, action.variant)

			button:Dock(TOP)
			button:DockMargin(0, 0, 0, UI:Metric("gap"))
		end
	end
end

local function build(parent)
	local list = UI:Scroll(parent)
	local actions = UI:Scroll(parent)

	list:Dock(LEFT)
	list:SetWide(UI:Scale(LIST_WIDTH))
	list:DockMargin(0, 0, UI:Metric("padding"), 0)
	actions:Dock(FILL)

	for _, ply in player.Iterator() do
		addPlayerRow(list, ply)
	end

	addActions(actions)
end

Admin:RegisterView("players", {
	title = "admin.view_players",
	order = VIEW_ORDER,
	build = build,
})
