local MODULE = DarkRP.Modules:Get("permissions")
local Permissions = DarkRP.Permissions

local Commands = DarkRP.Commands
local Util = DarkRP.Util
local Lang = DarkRP.Lang
local PlayerData = DarkRP.PlayerData
local STATES = {allow = true, deny = false}
local MAX_WEIGHT = 65535

local function durationSuffix(duration)
	if not duration or duration <= 0 then return "" end

	return Lang:Get("permissions.duration_suffix", Util.FormatDuration(duration))
end

local function describeTarget(steamId)
	local ply = player.GetBySteamID64(steamId)

	return ply and ply:Nick() or steamId
end

local function canAssign(actor, groupId)
	if not IsValid(actor) then return true end

	local group = Permissions:GetGroup(groupId)

	return group ~= nil and group.weight < Permissions:GetWeight(actor)
end

local function holds(actor, node)
	return not IsValid(actor) or Permissions:Has(actor, node)
end

local function authorise(actor, steamId, groupId, proceed)
	if groupId and not Permissions:GetGroup(groupId) then
		Commands:Reply(actor, "error", "permissions.unknown_group", groupId)

		return
	end

	if groupId and not canAssign(actor, groupId) then
		Commands:Reply(actor, "error", "permissions.cannot_assign")

		return
	end

	Permissions:Outranks(actor, steamId, function(allowed)
		if allowed then
			proceed()
		else
			Commands:Reply(actor, "error", "permissions.outranked")
		end
	end)
end

local function finish(actor, ok, problem, phrase, ...)
	if not ok then
		Commands:Reply(actor, "error", problem or "core.failed")

		return
	end

	Commands:Reply(actor, "success", phrase, ...)
end

local function membershipCommand(name, method, phrase)
	MODULE:Command(name, {
		description = "Change the permission groups of a player.",
		permission = "permissions.manage",
		audit = true,
		args = {
			{name = "target", type = "steamid"},
			{name = "group", type = "string"},
			{name = "duration", type = "duration", optional = true},
		},
		run = function(actor, args)
			authorise(actor, args.target, args.group, function()
				local ok, failure = Permissions[method](Permissions, args.target, args.group, {
					duration = args.duration,
					actor = actor,
				})

				finish(actor, ok, failure, phrase, describeTarget(args.target), args.group, durationSuffix(args.duration))
			end)
		end,
	})
end

local function overrideCommand(name, allow, phrase)
	MODULE:Command(name, {
		description = "Give or deny a single permission to a player.",
		permission = "permissions.manage",
		audit = true,
		args = {
			{name = "target", type = "steamid"},
			{name = "node", type = "string"},
			{name = "duration", type = "duration", optional = true},
		},
		run = function(actor, args)
			if allow and not holds(actor, args.node) then
				Commands:Reply(actor, "error", "permissions.cannot_assign")

				return
			end

			authorise(actor, args.target, nil, function()
				local ok, failure = Permissions:Grant(args.target, args.node, {
					allow = allow,
					duration = args.duration,
					actor = actor,
				})

				finish(actor, ok, failure, phrase, describeTarget(args.target), args.node, durationSuffix(args.duration))
			end)
		end,
	})
end

membershipCommand("setgroup", "SetGroup", "permissions.group_set")
membershipCommand("addgroup", "AddToGroup", "permissions.group_added")
overrideCommand("grant", true, "permissions.granted")
overrideCommand("deny", false, "permissions.denied")

MODULE:Command("removegroup", {
	description = "Remove a player from a permission group.",
	permission = "permissions.manage",
	audit = true,
	args = {{name = "target", type = "steamid"}, {name = "group", type = "string"}},
	run = function(actor, args)
		authorise(actor, args.target, nil, function()
			local ok, failure = Permissions:RemoveFromGroup(args.target, args.group, {actor = actor})

			finish(actor, ok, failure, "permissions.group_removed", describeTarget(args.target), args.group)
		end)
	end,
})

MODULE:Command("revoke", {
	description = "Remove a permission override from a player.",
	permission = "permissions.manage",
	audit = true,
	args = {{name = "target", type = "steamid"}, {name = "node", type = "string"}},
	run = function(actor, args)
		authorise(actor, args.target, nil, function()
			local ok, failure = Permissions:Revoke(args.target, args.node, {actor = actor})

			finish(actor, ok, failure, "permissions.revoked", args.node, describeTarget(args.target))
		end)
	end,
})

MODULE:Command("groupperm", {
	description = "Allow, deny or clear a permission on a group.",
	permission = "permissions.manage",
	audit = true,
	args = {
		{name = "group", type = "string"},
		{name = "node", type = "string"},
		{name = "state", type = "string"},
	},
	run = function(actor, args)
		local state = string.lower(args.state)

		if state ~= "clear" and STATES[state] == nil then
			Commands:Reply(actor, "error", "permissions.invalid_state")

			return
		end

		local permitted = canAssign(actor, args.group) and (STATES[state] ~= true or holds(actor, args.node))

		if Permissions:GetGroup(args.group) and not permitted then
			Commands:Reply(actor, "error", "permissions.cannot_assign")

			return
		end

		local ok, failure = Permissions:SetGroupPermission(args.group, args.node, STATES[state], {actor = actor})

		finish(actor, ok, failure, "permissions.group_permission", args.group, args.node, state)
	end,
})

MODULE:Command("creategroup", {
	description = "Create a permission group that inherits from another.",
	permission = "permissions.manage",
	audit = true,
	args = {
		{name = "id", type = "string"},
		{name = "parent", type = "string"},
		{name = "weight", type = "integer", min = 0, max = MAX_WEIGHT},
		{name = "name", type = "text", optional = true},
	},
	run = function(actor, args)
		local id = string.lower(args.id)

		local parent = string.lower(args.parent)
		local tooHigh = IsValid(actor) and args.weight >= Permissions:GetWeight(actor)

		if tooHigh or (Permissions:GetGroup(parent) and not canAssign(actor, parent)) then
			Commands:Reply(actor, "error", "permissions.cannot_assign")

			return
		end

		local ok, failure = Permissions:CreateGroup(id, {
			name = args.name,
			parent = parent,
			weight = args.weight,
		}, {actor = actor})

		finish(actor, ok, failure, "permissions.group_created", id)
	end,
})

MODULE:Command("deletegroup", {
	description = "Delete a permission group.",
	permission = "permissions.manage",
	audit = true,
	args = {{name = "id", type = "string"}},
	run = function(actor, args)
		if Permissions:GetGroup(string.lower(args.id)) and not canAssign(actor, string.lower(args.id)) then
			Commands:Reply(actor, "error", "permissions.cannot_assign")

			return
		end

		local ok, failure = Permissions:DeleteGroup(string.lower(args.id), {actor = actor})

		finish(actor, ok, failure, "permissions.group_deleted", args.id)
	end,
})

MODULE:Command("groups", {
	description = "List the permission groups.",
	permission = "permissions.view",
	run = function(actor)
		for _, group in ipairs(Permissions:GetGroups()) do
			Commands:Reply(actor, "info", "permissions.list_group", group.name, group.id, group.weight, group.parent or "-")
		end
	end,
})

MODULE:Command("access", {
	description = "Show the groups and overrides of a player.",
	permission = "permissions.view",
	args = {{name = "target", type = "steamid"}},
	run = function(actor, args)
		Permissions:Describe(args.target, function(record)
			local groups, overrides = {}, {}

			for groupId in SortedPairs(record.groups) do
				groups[#groups + 1] = groupId
			end

			for node, override in SortedPairs(record.overrides) do
				overrides[#overrides + 1] = (override.allow and "+" or "-") .. node
			end

			Commands:Reply(
				actor,
				"info",
				"permissions.list_member",
				describeTarget(args.target),
				table.concat(groups, ", "),
				table.concat(overrides, ", ")
			)
		end)
	end,
})

MODULE:On("PlayerGroupChanged", "announce-group", function(ply, groupId)
	if not PlayerData:IsReady(ply) then return end

	local group = Permissions:GetGroup(groupId)

	Commands:Reply(ply, "info", "permissions.your_group", group and group.name or groupId)
end)
