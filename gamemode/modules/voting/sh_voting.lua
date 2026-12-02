local MODULE = DarkRP.Modules:Get("voting")
local Votes = MODULE:Service("Votes")

local Net = DarkRP.Net
local HANDLE_BITS = 16
local DURATION_BITS = 12
local COUNT_BITS = 8
local QUESTION_LENGTH = 96
local ARGUMENT_LENGTH = 128
local MAX_ARGUMENTS = 8
local MAX_POLL_LENGTH = 96

Votes.RESULTS = {"passed", "failed", "cancelled"}
Votes.MAX_ARGUMENTS = MAX_ARGUMENTS
Votes.MAX_HANDLE = 2 ^ HANDLE_BITS - 1
Votes.MAX_DURATION = 2 ^ DURATION_BITS - 1
Votes.YES_PREFERENCE = "voting.yesKey"
Votes.NO_PREFERENCE = "voting.noKey"
Votes.MAX_POLL_LENGTH = MAX_POLL_LENGTH

MODULE:Permission("voting.poll", {
	description = "Start a poll with /vote.",
	default = "user",
})

MODULE:Permission("voting.manage", {
	description = "Cancel running votes, and start polls without waiting.",
	default = "admin",
})

MODULE:Config("voting.duration", {
	type = "duration",
	default = 20,
	min = 5,
	max = 600,
	category = "voting",
	description = "Seconds a vote stays open when the caller does not specify a duration.",
})

MODULE:Config("voting.passRatio", {
	type = "number",
	default = 0.5,
	min = 0,
	max = 1,
	category = "voting",
	description = "Share of the cast votes that yes must exceed for a vote to pass.",
})

MODULE:Config("voting.minimumTurnout", {
	type = "number",
	default = 0,
	min = 0,
	max = 1,
	category = "voting",
	description = "Share of eligible voters that must answer for a vote to count.",
})

MODULE:Config("voting.maxActive", {
	type = "integer",
	default = 4,
	min = 1,
	max = 16,
	category = "voting",
	description = "Server-wide votes that may run at the same time, and questions one player may be asked at once.",
})

MODULE:Config("voting.polls", {
	type = "boolean",
	default = true,
	category = "voting",
	description = "Let players ask the server a yes or no question with /vote.",
})

MODULE:Config("voting.pollDuration", {
	type = "duration",
	default = 30,
	min = 5,
	max = 600,
	category = "voting",
	description = "Seconds a poll stays open.",
})

MODULE:Config("voting.pollCooldown", {
	type = "duration",
	default = 120,
	min = 0,
	category = "voting",
	description = "Seconds players must wait after a poll before another can start.",
})

MODULE:Config("voting.pollPlayerCooldown", {
	type = "duration",
	default = 600,
	min = 0,
	category = "voting",
	description = "Seconds one player must wait after their own poll before starting another.",
})

Net:Define("voting/start", {
	fields = {
		Net.UInt(HANDLE_BITS),
		Net.String(QUESTION_LENGTH),
		Net.Array(Net.String(ARGUMENT_LENGTH), MAX_ARGUMENTS),
		Net.UInt(DURATION_BITS),
	},
})

Net:Define("voting/cast", {
	to = "server",
	sequenced = true,
	fields = {Net.UInt(HANDLE_BITS), Net.Bool},
	burst = 6,
	refill = 2,
})

Net:Define("voting/end", {
	fields = {
		Net.UInt(HANDLE_BITS),
		Net.Enum(Votes.RESULTS),
		Net.UInt(COUNT_BITS),
		Net.UInt(COUNT_BITS),
	},
})

MODULE:Phrases("en", {
	["voting.already_running"] = "That vote is already running.",
	["voting.too_many"] = "Too many votes are running. Try again shortly.",
	["voting.no_voters"] = "There is nobody who can vote on that.",
	["voting.blocked"] = "That vote cannot be started right now.",
	["voting.not_eligible"] = "You cannot vote on that.",
	["voting.already_voted"] = "You have already voted.",
	["voting.unknown"] = "That vote is no longer running.",
	["voting.polls_disabled"] = "Polls are disabled on this server.",
	["voting.poll_running"] = "A poll is already running.",
	["voting.poll_short"] = "Ask a longer question.",
	["voting.poll_long"] = "Keep the question under %s characters.",
	["voting.poll_wait"] = "The next poll can start in %s.",
	["voting.poll_own_wait"] = "You can start another poll in %s.",
	["voting.poll_question"] = "%s asks: %s",
	["voting.poll_started"] = "Your poll has started.",
	["voting.cancel_none"] = "No votes are running.",
	["voting.cancel_done"] = "Votes cancelled: %s",
	["voting.raw"] = "%s",
	["voting.yes"] = "Yes",
	["voting.no"] = "No",
	["voting.answered_yes"] = "You voted yes",
	["voting.answered_no"] = "You voted no",
	["voting.result_passed"] = "Vote passed (%s to %s): %s",
	["voting.result_failed"] = "Vote failed (%s to %s): %s",
	["voting.result_cancelled"] = "Vote cancelled: %s",
	["voting.pref_yes"] = "Vote yes",
	["voting.pref_no"] = "Vote no",
	["preferences.category.voting"] = "Voting",
})

local preferences = DarkRP.Services:Get("Preferences")

if preferences then
	preferences:Define(Votes.YES_PREFERENCE, {
		type = "key",
		default = KEY_PAGEUP,
		category = "voting",
		label = "voting.pref_yes",
	})

	preferences:Define(Votes.NO_PREFERENCE, {
		type = "key",
		default = KEY_PAGEDOWN,
		category = "voting",
		label = "voting.pref_no",
	})
end
