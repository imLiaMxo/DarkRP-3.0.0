local MODULE = DarkRP.Modules:Get("example")
local Example = MODULE:Service("Example")

local Net = DarkRP.Net
local Events = DarkRP.Events
local Config = DarkRP.Config
local Economy = DarkRP.Economy
local Currency = DarkRP.Currency
local Commands = DarkRP.Commands
local PlayerData = DarkRP.PlayerData
local Util = DarkRP.Util
local TOTAL_KEY = "example_total"
local READY_KEY = "example_ready_at"
local CRATE_CLASS = "example_crate"
local USE_RANGE = 120
local MAX_TOTAL = 65535

function Example:GetTotal(ply)
	return PlayerData:Get(ply, TOTAL_KEY, 0)
end

function Example:Remaining(ply)
	return PlayerData:Get(ply, READY_KEY, 0) - os.time()
end

function Example:Collect(ply, crate)
	if crate:GetClass() ~= CRATE_CLASS then return false, "core.invalid_target" end
	if ply:GetPos():DistToSqr(crate:GetPos()) > USE_RANGE * USE_RANGE then return false, "core.too_far" end

	local remaining = self:Remaining(ply)
	if remaining > 0 then return false, "example.wait", Util.FormatDuration(remaining) end

	local allowed, reason = Events:Query("CanPlayerCollectExample", ply, crate)
	if allowed == false then return false, reason or "core.failed" end

	local reward = Config:Get("example.reward")
	local ok, problem = Economy:AddMoney(ply, reward, {reason = "example_reward", source = "example"})
	if not ok then return false, problem end

	local total = math.min(self:GetTotal(ply) + 1, MAX_TOTAL)

	PlayerData:Set(ply, TOTAL_KEY, total)
	PlayerData:Set(ply, READY_KEY, os.time() + Config:Get("example.cooldown"))
	Net:Send("example/total", ply, total)
	Events:Emit("PlayerCollectedExample", ply, crate, reward)

	return true, "example.collected", Currency:FormatMajor(reward)
end

function Example:Request(ply, crate)
	local ok, phrase, detail = self:Collect(ply, crate)

	Commands:Reply(ply, ok and "success" or "error", phrase, detail)
end

MODULE:Receive("example/collect", function(ply, crate)
	Example:Request(ply, crate)
end)

MODULE:On("PlayerReady", "send-total", function(ply)
	Net:Send("example/total", ply, Example:GetTotal(ply))
end)

MODULE:Command("examplereset", {
	description = "Reset a player's example crate cooldown.",
	permission = "example.manage",
	audit = true,
	args = {{name = "target", type = "player"}},
	run = function(actor, args)
		PlayerData:Set(args.target, READY_KEY, nil)
		Events:Emit("Audit", "example", "cooldown_reset", {actor = actor, target = args.target})
		Commands:Reply(actor, "success", "example.reset", args.target:Nick())
	end,
})

local world = DarkRP.Services:Get("World")

if world then
	world:RegisterPlaceable(CRATE_CLASS, {name = "example.crate"})
end
