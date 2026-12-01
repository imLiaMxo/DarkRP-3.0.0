local MODULE = DarkRP.Modules:Get("police")
local Police = DarkRP.Police

local Events = DarkRP.Events

MODULE:Receive("police/laws", function(laws)
	Police.laws = laws
	Events:Emit("LawsChanged", laws)
end)

MODULE:Receive("police/lockdown", function(active)
	Police.lockdown = active
	Events:Emit(active and "LockdownStarted" or "LockdownEnded")
end)

MODULE:Receive("police/search", function(index, licensed, weapons, items)
	Events:Emit("PoliceSearchResult", Entity(index), licensed, weapons, items)
end)
