local MODULE = DarkRP.Modules:Get("dpp")
local DPP = DarkRP.DPP
local Ownership = DarkRP.Ownership

local Net = DarkRP.Net
local Events = DarkRP.Events
local Config = DarkRP.Config
local Commands = DarkRP.Commands
local PlayerData = DarkRP.PlayerData
local Util = DarkRP.Util
local DATA_KEY = "dpp_buddies"
local NO_FLAGS = 0
local EMPTY = {}

DPP.buddies = DPP.buddies or {}

local function byName(left, right)
	return string.lower(left.name) < string.lower(right.name)
end

function DPP:GetBuddies(identity)
	return self.buddies[Util.SteamId64(identity)] or EMPTY
end

function DPP:GetBuddyFlags(ownerId, buddyId)
	local entry = (self.buddies[ownerId] or EMPTY)[buddyId]

	return entry and entry.flags or NO_FLAGS
end

function DPP:IsBuddy(ownerId, ply, action)
	if not Config:Get("dpp.buddies") then return false end

	return self:HasFlag(self:GetBuddyFlags(ownerId, ply:SteamID64()), action)
end

function DPP:BuddyList(identity)
	local list = {}

	for steamId, entry in pairs(self:GetBuddies(identity)) do
		local known = Ownership:NameOf(steamId)

		list[#list + 1] = {steamId = steamId, name = known ~= steamId and known or entry.name, flags = entry.flags}
	end

	table.sort(list, byName)

	return list
end

function DPP:Friends(ply)
	local friends = {}

	for steamId in pairs(self:GetBuddies(ply)) do
		friends[#friends + 1] = PlayerData:GetOnline(steamId)
	end

	return friends
end

function DPP:StoreBuddies(owner)
	local stored = {}

	for steamId, entry in pairs(self:GetBuddies(owner)) do
		stored[#stored + 1] = {id = steamId, name = entry.name, flags = entry.flags}
	end

	PlayerData:Set(owner, DATA_KEY, #stored > 0 and stored or nil)
end

function DPP:SyncBuddies(owner)
	Net:Send("dpp/buddies", owner, self:BuddyList(owner))
end

function DPP:SetBuddy(owner, buddy, flags)
	local ownerId, buddyId = owner:SteamID64(), Util.SteamId64(buddy)
	local list = self.buddies[ownerId] or {}
	local known = list[buddyId]

	if not buddyId or buddyId == ownerId then return false, "core.invalid_target" end
	if not Config:Get("dpp.buddies") then return false, "dpp.buddies_disabled" end

	flags = bit.band(math.floor(flags or self.ALL_FLAGS), self.ALL_FLAGS)

	if flags ~= NO_FLAGS and not known and table.Count(list) >= self.MAX_BUDDIES then return false, "dpp.buddy_limit", self.MAX_BUDDIES end

	list[buddyId] = flags ~= NO_FLAGS and {flags = flags, name = Ownership:NameOf(buddyId)} or nil
	self.buddies[ownerId] = list
	self:StoreBuddies(owner)
	self:SyncBuddies(owner)
	Events:Emit("BuddiesChanged", owner, buddyId, flags)
	hook.Run("CPPIFriendsChanged", owner, self:Friends(owner))

	return true, flags ~= NO_FLAGS and "dpp.buddy_added" or "dpp.buddy_removed", Ownership:NameOf(buddyId)
end

function DPP:LoadBuddies(ply)
	local list = {}

	for _, entry in ipairs(PlayerData:Get(ply, DATA_KEY) or EMPTY) do
		local steamId = istable(entry) and Util.SteamId64(entry.id)
		local flags = steamId and bit.band(tonumber(entry.flags) or NO_FLAGS, self.ALL_FLAGS) or NO_FLAGS

		if flags ~= NO_FLAGS then
			list[steamId] = {flags = flags, name = string.sub(tostring(entry.name or steamId), 1, self.NAME_LENGTH)}
		end
	end

	self.buddies[ply:SteamID64()] = list
end

function DPP:ForgetBuddies(steamId)
	if PlayerData:HasSession(steamId) or Ownership:Count(steamId) > 0 then return end

	self.buddies[steamId] = nil
end

MODULE:On("PlayerDataLoaded", "load-buddies", function(ply)
	DPP:LoadBuddies(ply)
end)

MODULE:On("PlayerReady", "sync-buddies", function(ply)
	DPP:SyncBuddies(ply)
end)

MODULE:On("PlayerDataUnloaded", "forget-buddies", function(steamId)
	DPP:ForgetBuddies(steamId)
end)

MODULE:On("PlayerEntitiesCleaned", "forget-buddies", function(steamId)
	DPP:ForgetBuddies(steamId)
end)

MODULE:Receive("dpp/buddy-set", function(ply, steamId, flags)
	local ok, phrase, detail = DPP:SetBuddy(ply, steamId, flags)

	if not ok then
		Commands:Reply(ply, "error", phrase, detail)
	end
end)

MODULE:Command("buddy", {
	description = "Share your entities with a player, or stop sharing if you already do.",
	playerOnly = true,
	args = {{name = "target", type = "player"}},
	run = function(ply, args)
		local sharing = DPP:GetBuddyFlags(ply:SteamID64(), args.target:SteamID64()) ~= NO_FLAGS
		local ok, phrase, detail = DPP:SetBuddy(ply, args.target, sharing and NO_FLAGS or DPP.ALL_FLAGS)

		Commands:Reply(ply, ok and "success" or "error", phrase, detail)
	end,
})
