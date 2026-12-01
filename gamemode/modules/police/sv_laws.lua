local MODULE = DarkRP.Modules:Get("police")
local Police = DarkRP.Police

local Net = DarkRP.Net
local Events = DarkRP.Events
local Config = DarkRP.Config
local Util = DarkRP.Util

Police.lockdownReadyAt = Police.lockdownReadyAt or 0

local function publishLaws(target)
	if target then
		Net:Send("police/laws", target, Police.laws)

		return
	end

	Net:Broadcast("police/laws", Police.laws)
end

function Police:ResetLaws(actor)
	self.laws = table.Copy(Config:Get("police.defaultLaws"))
	publishLaws()
	Events:Emit("LawsChanged", self.laws, actor)
end

function Police:AddLaw(text, actor)
	local law = string.sub(string.Trim(text), 1, self.LAW_LENGTH)

	if law == "" then return false, "police.reason_required" end
	if #self.laws >= Config:Get("police.maxLaws") then return false, "police.law_limit" end

	self.laws[#self.laws + 1] = Events:Reduce("FilterChatText", law, actor, "law")
	publishLaws()
	Events:Emit("LawsChanged", self.laws, actor)
	Events:Emit("Audit", "police", "law_added", {actor = actor, data = {law = law}})

	return true
end

function Police:RemoveLaw(index, actor)
	if not self.laws[index] then return false, "police.law_invalid" end

	local removed = table.remove(self.laws, index)

	publishLaws()
	Events:Emit("LawsChanged", self.laws, actor)
	Events:Emit("Audit", "police", "law_removed", {actor = actor, data = {law = removed}})

	return true
end

function Police:StartLockdown(actor)
	if self.lockdown then return false, "police.lockdown_active" end

	local remaining = self.lockdownReadyAt - CurTime()
	if remaining > 0 then return false, "police.lockdown_cooldown", Util.FormatDuration(remaining) end

	self.lockdown = true
	Net:Broadcast("police/lockdown", true)
	Events:Emit("LockdownStarted", actor)
	Events:Emit("Audit", "police", "lockdown_started", {actor = actor})

	return true
end

function Police:EndLockdown(actor)
	if not self.lockdown then return false, "police.lockdown_inactive" end

	self.lockdown = false
	self.lockdownReadyAt = CurTime() + Config:Get("police.lockdownCooldown")
	Net:Broadcast("police/lockdown", false)
	Events:Emit("LockdownEnded", actor)

	return true
end

MODULE:On("PlayerReady", "sync-laws", function(ply)
	publishLaws(ply)
	Net:Send("police/lockdown", ply, Police.lockdown)
end)

MODULE:On("PlayerChangedJob", "end-lockdown-without-mayor", function()
	if Police.lockdown and not Police:FindMayor() then
		Police:EndLockdown()
	end
end)

MODULE:On("Loaded", "load-default-laws", function()
	if #Police.laws > 0 then return end

	Police.laws = table.Copy(Config:Get("police.defaultLaws"))
end)
