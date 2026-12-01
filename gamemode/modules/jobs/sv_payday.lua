local MODULE = DarkRP.Modules:Get("jobs")
local Jobs = DarkRP.Jobs

local Vars = DarkRP.Vars
local Events = DarkRP.Events
local Config = DarkRP.Config
local Economy = DarkRP.Economy
local Currency = DarkRP.Currency
local PlayerData = DarkRP.PlayerData

function Jobs:SalaryOf(ply)
	local job = self:Of(ply)
	if not job then return 0 end

	local amount = Events:Reduce("ModifySalary", job.salary, ply, job)

	return math.max(tonumber(amount) or 0, 0), job
end

function Jobs:Pay(ply)
	local amount, job = self:SalaryOf(ply)

	Vars:Set(ply, "salary", Currency:ToMinor(amount) or 0)

	if amount <= 0 then
		Events:Emit("PlayerPayday", ply, 0, job, 0)

		return false
	end

	local allowed = Events:Query("CanPlayerReceiveSalary", ply, amount, job)
	if allowed == false then return false end

	local ok, problem, result = Economy:PaySalary(ply, amount, {reason = "salary", source = "jobs"})

	if not ok then
		MODULE:Debug("salary for %s was not paid: %s", ply:SteamID64(), tostring(problem))

		return false
	end

	Events:Emit("PlayerPayday", ply, result.net, job, result.tax)

	return true
end

function Jobs:Payday()
	for _, ply in player.Iterator() do
		if PlayerData:IsLoaded(ply) then
			self:Pay(ply)
		end
	end

	Events:Emit("PaydayFinished")
end

Config:Bind("jobs.paydayInterval", "jobs/payday-interval", function(interval)
	MODULE:Timer("payday", interval, 0, function() Jobs:Payday() end)
end)
