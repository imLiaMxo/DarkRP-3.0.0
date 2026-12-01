local MODULE = DarkRP.Modules:Get("permissions")
local Permissions = DarkRP.Permissions

local Events = DarkRP.Events

Permissions.granted = Permissions.granted or {}

function Permissions:Has(ply, node)
	if ply ~= LocalPlayer() then return false end

	return self.granted[node] == true
end

MODULE:Receive("permissions/grants", function(nodes)
	local granted = {}

	for _, node in ipairs(nodes) do
		if node then
			granted[node] = true
		end
	end

	Permissions.granted = granted
	Events:Emit("PermissionsChanged")
end)

MODULE:Receive("permissions/groups", function(groups)
	local indexed = {}

	for _, group in ipairs(groups) do
		group.parent = group.parent ~= "" and group.parent or nil
		indexed[group.id] = group
	end

	Permissions.groups = indexed
	Events:Emit("PermissionGroupsChanged")
end)
