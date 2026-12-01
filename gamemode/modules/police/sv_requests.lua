local Police = DarkRP.Police

local Commands = DarkRP.Commands
local Currency = DarkRP.Currency
local Util = DarkRP.Util
local Notify = DarkRP.Notify

local function fail(ply, problem, detail)
	Commands:Reply(ply, "error", problem or "core.failed", detail)

	return false
end

function Police:RequestArrest(officer, target, duration, reason)
	local ok, problem = self:CanArrest(officer, target)
	if not ok then return fail(officer, problem) end

	local _, _, length, cause = self:Arrest(target, officer, duration, reason)

	Commands:Reply(officer, "success", "police.arrested", target:Nick(), Util.FormatDuration(length))
	Commands:Reply(target, "warning", "police.you_arrested", officer:Nick(), cause)

	return true
end

function Police:RequestRelease(officer, target)
	if not IsValid(target) or not target:IsPlayer() or target == officer then return fail(officer, "core.invalid_target") end
	if not self:CanRelease(officer) or self:IsArrested(officer) then return fail(officer, "police.not_officer") end
	if not self:InRange(officer, target) then return fail(officer, "core.too_far") end

	local ok, problem = self:Release(target, officer)
	if not ok then return fail(officer, problem) end

	Commands:Reply(officer, "success", "police.released", target:Nick())
	Commands:Reply(target, "success", "police.you_released")

	return true
end

function Police:RequestWanted(officer, target, reason)
	if not self:IsOfficer(officer) then return fail(officer, "police.not_officer") end
	if not self.requestCooldown:Try(officer) then return fail(officer, "police.slow_down") end

	local ok, problem, cause = self:SetWanted(target, officer, reason)
	if not ok then return fail(officer, problem) end

	if Notify then
		Notify:Broadcast({type = "warning", phrase = "police.wanted_set", args = {target:Nick(), cause}})
	end

	return true
end

function Police:RequestUnwanted(officer, target)
	if not self:IsOfficer(officer) then return fail(officer, "police.not_officer") end

	local ok, problem = self:ClearWanted(target, officer)
	if not ok then return fail(officer, problem) end

	Commands:Reply(officer, "success", "police.wanted_cleared", target:Nick())

	return true
end

function Police:RequestSearch(officer, target)
	local ok, problem = self:Search(officer, target)
	if not ok then return fail(officer, problem) end

	return true
end

function Police:RequestConfiscate(officer, target)
	local ok, problem, removed = self:Confiscate(officer, target)
	if not ok then return fail(officer, problem) end

	Commands:Reply(officer, "success", "police.confiscated", removed, target:Nick())

	if removed > 0 then
		Commands:Reply(target, "warning", "police.confiscated_notice", officer:Nick())
	end

	return true
end

function Police:RequestFine(officer, target, amount, reason)
	local ok, problem, detail = self:Fine(officer, target, amount, reason)
	if not ok then return fail(officer, problem, detail) end

	local formatted = Currency:Format(detail.amount)

	Commands:Reply(officer, "info", "police.fine_sent", target:Nick(), formatted)
	Commands:Reply(target, "warning", "police.fine_offer", officer:Nick(), formatted, detail.reason)

	return true
end

function Police:RequestPayFine(target)
	local ok, problem, fine = self:PayFine(target)
	if not ok then return fail(target, problem) end

	local formatted = Currency:Format(fine.amount)

	Commands:Reply(target, "info", "police.fine_you_paid", formatted)

	if IsValid(fine.officer) then
		Commands:Reply(fine.officer, "success", "police.fine_paid", target:Nick(), formatted)
	end

	return true
end

function Police:RequestWarrantFor(officer, target, reason)
	local ok, outcome = self:RequestWarrant(officer, target, reason)
	if not ok then return fail(officer, outcome) end

	if outcome == "requested" then
		Commands:Reply(officer, "info", "police.warrant_requested")
	end

	return true
end
