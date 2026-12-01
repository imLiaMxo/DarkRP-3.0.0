local MODULE = DarkRP.Modules:Get("voting")
local Votes = MODULE:Service("Votes")

local Net = DarkRP.Net
local HANDLE_BITS = 16
local DURATION_BITS = 12
local COUNT_BITS = 8
local QUESTION_LENGTH = 96
local ARGUMENT_LENGTH = 128
local MAX_ARGUMENTS = 8

Votes.RESULTS = {"passed", "failed", "cancelled"}
Votes.MAX_ARGUMENTS = MAX_ARGUMENTS
Votes.MAX_HANDLE = 2 ^ HANDLE_BITS - 1
Votes.MAX_DURATION = 2 ^ DURATION_BITS - 1
Votes.YES_PREFERENCE = "voting.yesKey"
Votes.NO_PREFERENCE = "voting.noKey"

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
	description = "Votes that may run at the same time.",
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
