local MODULE = DarkRP.Modules:Get("dpp")
local DPP = DarkRP.DPP

local Net = DarkRP.Net
local Events = DarkRP.Events
local NO_FLAGS = 0

DPP.buddyList = DPP.buddyList or {}
DPP.buddyFlags = DPP.buddyFlags or {}

function DPP:GetBuddyList()
	return self.buddyList
end

function DPP:GetBuddyFlags(steamId)
	return self.buddyFlags[steamId] or NO_FLAGS
end

function DPP:SetBuddyFlags(steamId, flags)
	self.buddyFlags[steamId] = flags
	Net:SendToServer("dpp/buddy-set", steamId, flags)
end

function DPP:ToggleBuddy(steamId, action)
	self:SetBuddyFlags(steamId, bit.bxor(self:GetBuddyFlags(steamId), self.FLAGS[action]))
end

MODULE:Receive("dpp/buddies", function(list)
	local flags = {}

	for _, buddy in ipairs(list) do
		flags[buddy.steamId] = buddy.flags
	end

	DPP.buddyList = list
	DPP.buddyFlags = flags
	Events:Emit("BuddiesChanged", list)
end)
