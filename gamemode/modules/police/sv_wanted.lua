local MODULE = DarkRP.Modules:Get("police")
local Police = DarkRP.Police

local Vars = DarkRP.Vars
local Events = DarkRP.Events
local Config = DarkRP.Config
local Commands = DarkRP.Commands
local Util = DarkRP.Util
local WARRANT_VOTE_DURATION = 30
local REQUEST_COOLDOWN = 5

local function wantedTimer(ply)
	return "wanted-" .. ply:SteamID64()
end

local function warrantTimer(ply)
	return "warrant-" .. ply:SteamID64()
end

local function trimReason(reason)
	return string.sub(string.Trim(reason or ""), 1, Police.REASON_LENGTH)
end

function Police:SetWanted(target, officer, reason)
	local cause = trimReason(reason)

	if cause == "" then return false, "police.reason_required" end
	if self:IsArrested(target) then return false, "police.already_arrested" end
	if self:IsWanted(target) then return false, "police.already_wanted" end

	local allowed, problem = Events:Query("CanPlayerBeWanted", target, officer, cause)
	if allowed == false then return false, problem or "core.failed" end

	Vars:Set(target, "wanted", true)
	Vars:Set(target, "wantedReason", cause)

	MODULE:Timer(wantedTimer(target), Config:Get("police.wantedTime"), 1, function()
		if not IsValid(target) then return end

		self:ClearWanted(target)
	end)

	Events:Emit("PlayerWanted", target, officer, cause)
	Events:Emit("Audit", "police", "wanted", {actor = officer, target = target, data = {reason = cause}})

	return true, nil, cause
end

function Police:ClearWanted(target, officer)
	if not self:IsWanted(target) then return false, "police.not_wanted" end

	MODULE:RemoveTimer(wantedTimer(target))
	Vars:Set(target, "wanted", false)
	Vars:Set(target, "wantedReason", nil)
	Events:Emit("PlayerUnwanted", target, officer)

	return true
end

function Police:IssueWarrant(target, officer, reason)
	Vars:Set(target, "warranted", true)

	MODULE:Timer(warrantTimer(target), Config:Get("police.warrantTime"), 1, function()
		if not IsValid(target) then return end

		self:RevokeWarrant(target)
	end)

	Events:Emit("PlayerWarranted", target, officer, reason)
	Events:Emit("Audit", "police", "warrant", {actor = officer, target = target, data = {reason = reason}})
end

function Police:RevokeWarrant(target)
	if not self:HasWarrant(target) then return false end

	MODULE:RemoveTimer(warrantTimer(target))
	Vars:Set(target, "warranted", false)
	Events:Emit("PlayerWarrantExpired", target)

	return true
end

Police.requestCooldown = Police.requestCooldown or Util.Cooldown(REQUEST_COOLDOWN)

function Police:FindMayor()
	for _, ply in player.Iterator() do
		if self:IsMayor(ply) then return ply end
	end
end

function Police:RequestWarrant(officer, target, reason)
	local cause = trimReason(reason)

	if not self:IsOfficer(officer) then return false, "police.not_officer" end
	if cause == "" then return false, "police.reason_required" end
	if self:HasWarrant(target) then return false, "police.already_warranted" end
	if not self.requestCooldown:Try(officer) then return false, "police.slow_down" end

	local votes = DarkRP.Services:Get("Votes")
	local mayor = Config:Get("police.warrantNeedsMayor") and self:FindMayor()

	if not votes or not mayor or mayor == officer then
		self:IssueWarrant(target, officer, cause)

		return true, "issued"
	end

	local vote, problem = votes:Start({
		id = "warrant-" .. target:SteamID64(),
		question = "police.warrant_question",
		args = {target:Nick(), cause},
		voters = {mayor},
		duration = WARRANT_VOTE_DURATION,
		initiator = officer,
		onResult = function(passed)
			if not IsValid(target) then return end

			if passed then
				self:IssueWarrant(target, officer, cause)
			elseif IsValid(officer) then
				Commands:Reply(officer, "warning", "police.warrant_denied", target:Nick())
			end
		end,
	})

	if not vote then return false, problem end

	return true, "requested"
end

MODULE:On("PlayerDataUnloading", "clear-police-timers", function(ply)
	MODULE:RemoveTimer(wantedTimer(ply))
	MODULE:RemoveTimer(warrantTimer(ply))
end)
