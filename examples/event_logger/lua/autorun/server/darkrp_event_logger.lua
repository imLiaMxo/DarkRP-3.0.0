local LOG_PREFIX = "[EventLogger]"
local LISTENER_PREFIX = "event-logger/"

local function describe(ply)
	return string.format("%s (%s)", ply:Nick(), ply:SteamID64())
end

local function attach(events, currency)
	events:On("PlayerBoughtDoor", LISTENER_PREFIX .. "door", function(ply, _, price)
		print(LOG_PREFIX, describe(ply), "bought a property for", currency:FormatMajor(price))
	end)

	events:On("PlayerChangedJob", LISTENER_PREFIX .. "job", function(ply, previous, current)
		print(LOG_PREFIX, describe(ply), "changed job from", previous and previous.name or "none", "to", current.name)
	end)

	events:On("PlayerArrested", LISTENER_PREFIX .. "arrest", function(target, officer, duration)
		local by = IsValid(officer) and describe(officer) or "the server"

		print(LOG_PREFIX, describe(target), "was arrested by", by, "for", duration, "seconds")
	end)

	events:On("PlayerEarnedMoney", LISTENER_PREFIX .. "income", function(ply, amount, transaction)
		print(LOG_PREFIX, describe(ply), "earned", currency:FormatMajor(amount), "from", transaction.reason)
	end)
end

hook.Add("PostGamemodeLoaded", "darkrp-examples/event-logger/attach-listeners", function()
	if not DarkRP or not DarkRP.Events or not DarkRP.Currency then return end

	attach(DarkRP.Events, DarkRP.Currency)
end)
