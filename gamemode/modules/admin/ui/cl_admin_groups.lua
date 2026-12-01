local MODULE = DarkRP.Modules:Get("admin")
local Admin = DarkRP.Admin

local UI = DarkRP.UI
local L = DarkRP.L
local Permissions = DarkRP.Permissions
local VIEW_ORDER = 40
local ACTION_WIDTH = 220
local NO_PARENT = "-"

local STATES = {
	{label = "admin.group_state_allow", value = "allow"},
	{label = "admin.group_state_deny", value = "deny"},
	{label = "admin.group_state_clear", value = "clear"},
}

local view = {}

local function prompt(title, label, onSubmit, default)
	UI:Prompt({title = title, label = L(label), default = default, onSubmit = onSubmit})
end

local function chooseGroup(title, onChoose)
	local choices = {}

	for _, group in ipairs(Permissions:GetGroups()) do
		choices[#choices + 1] = {label = group.name .. " (" .. group.id .. ")", value = group.id}
	end

	UI:Choose({title = title, choices = choices, onChoose = onChoose})
end

local function createGroup(title)
	prompt(title, "admin.group_prompt_id", function(id)
		chooseGroup(title, function(parent)
			prompt(title, "admin.group_prompt_weight", function(weight)
				Admin:Run("creategroup", id, parent, weight)
			end)
		end)
	end)
end

local function deleteGroup(title)
	chooseGroup(title, function(id)
		UI:Confirm({
			title = title,
			text = id,
			danger = true,
			onConfirm = function() Admin:Run("deletegroup", id) end,
		})
	end)
end

local function setPermission(title)
	chooseGroup(title, function(id)
		prompt(title, "admin.group_prompt_node", function(node)
			local choices = {}

			for _, state in ipairs(STATES) do
				choices[#choices + 1] = {label = L(state.label), value = state.value}
			end

			UI:Choose({
				title = title,
				choices = choices,
				onChoose = function(state) Admin:Run("groupperm", id, node, state) end,
			})
		end)
	end)
end

local function assignPlayer(title)
	prompt(title, "admin.group_prompt_target", function(target)
		chooseGroup(title, function(id)
			prompt(title, "admin.prompt_duration", function(duration)
				Admin:Run("setgroup", target, id, duration)
			end, "0")
		end)
	end)
end

local ACTIONS = {
	{label = "admin.group_assign", run = assignPlayer, variant = "primary"},
	{label = "admin.group_permission", run = setPermission},
	{label = "admin.group_create", run = createGroup},
	{label = "admin.group_delete", run = deleteGroup, variant = "danger"},
}

local function renderGroups()
	if not IsValid(view.list) then return end

	view.list:Clear()

	for _, group in ipairs(Permissions:GetGroups()) do
		local text = L("admin.group_line", group.name, group.id, group.weight, group.parent or NO_PARENT)
		local label = UI:Label(view.list, text, "Body", group.color)

		label:Dock(TOP)
		label:DockMargin(0, 0, 0, UI:Metric("gap"))
	end
end

local function build(parent)
	local actions = UI:Panel(parent, false)

	actions:Dock(RIGHT)
	actions:SetWide(UI:Scale(ACTION_WIDTH))
	actions:DockMargin(UI:Metric("padding"), 0, 0, 0)

	for _, action in ipairs(ACTIONS) do
		local title = L(action.label)
		local button = UI:Button(actions, title, function() action.run(title) end, action.variant)

		button:Dock(TOP)
		button:DockMargin(0, 0, 0, UI:Metric("gap"))
	end

	view.list = UI:Scroll(parent)
	view.list:Dock(FILL)
	renderGroups()
end

Admin:RegisterView("groups", {
	title = "admin.view_groups",
	order = VIEW_ORDER,
	permission = "permissions.manage",
	build = build,
})

MODULE:On("PermissionGroupsChanged", "render-groups", renderGroups)
