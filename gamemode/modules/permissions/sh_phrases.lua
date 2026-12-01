local MODULE = DarkRP.Modules:Get("permissions")

MODULE:Phrases("en", {
	["permissions.unknown_group"] = "There is no group called \"%s\".",
	["permissions.group_exists"] = "A group called \"%s\" already exists.",
	["permissions.group_protected"] = "The \"%s\" group cannot be deleted.",
	["permissions.outranked"] = "You cannot change someone of equal or higher rank.",
	["permissions.cannot_assign"] = "You cannot assign a group of equal or higher rank than your own.",
	["permissions.group_set"] = "%s is now in the %s group%s.",
	["permissions.group_added"] = "%s was added to the %s group%s.",
	["permissions.group_removed"] = "%s was removed from the %s group.",
	["permissions.granted"] = "%s was granted %s%s.",
	["permissions.denied"] = "%s was denied %s%s.",
	["permissions.revoked"] = "The override for %s was removed from %s.",
	["permissions.group_permission"] = "Group %s: %s is now %s.",
	["permissions.group_created"] = "Created the group %s.",
	["permissions.group_deleted"] = "Deleted the group %s.",
	["permissions.your_group"] = "You are now in the %s group.",
	["permissions.expired"] = "Some of your temporary access has expired.",
	["permissions.duration_suffix"] = " for %s",
	["permissions.list_group"] = "%s (%s) weight %d, inherits %s",
	["permissions.list_member"] = "%s: groups [%s], overrides [%s]",
	["permissions.invalid_state"] = "Use allow, deny or clear.",
})
