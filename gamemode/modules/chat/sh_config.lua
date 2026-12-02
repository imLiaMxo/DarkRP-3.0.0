local MODULE = DarkRP.Modules:Get("chat")

local MAX_TEXT_LENGTH = 512
local MIN_TEXT_LENGTH = 16
local MIN_RANGE = 16

local function define(key, definition)
	definition.category = "chat"
	MODULE:Config("chat." .. key, definition)
end

local function range(key, default, description)
	define("range." .. key, {type = "number", default = default, min = MIN_RANGE, description = description})
end

define("maxLength", {
	type = "integer",
	default = 256,
	min = MIN_TEXT_LENGTH,
	max = MAX_TEXT_LENGTH,
	replicated = true,
	description = "Longest chat message accepted. Longer messages are cut off.",
})

range("talk", 300, "Distance at which normal speech is heard.")
range("whisper", 90, "Distance at which a whisper is heard.")
range("yell", 600, "Distance at which a yell is heard.")

define("console", {type = "boolean", default = true, description = "Print chat to the server console."})
define("deadCanTalk", {type = "boolean", default = false, description = "Let dead players use in-character channels."})
define("ooc.enabled", {type = "boolean", default = true, description = "Allow the global out-of-character channel."})
define("ooc.cooldown", {type = "duration", default = 2, min = 0, description = "Seconds between out-of-character messages."})
define("advert.cost", {type = "money", default = 50, min = 0, description = "Price of an advertisement before tax."})
define("advert.cooldown", {type = "duration", default = 60, min = 0, description = "Seconds between advertisements."})
define("broadcast.cooldown", {type = "duration", default = 10, min = 0, description = "Seconds between broadcasts."})
define("staff.cooldown", {type = "duration", default = 5, min = 0, description = "Seconds a non-staff player waits between staff messages."})
define("floodLimit", {type = "integer", default = 6, min = 1, description = "Messages allowed within the flood window."})
define("floodWindow", {type = "duration", default = 5, min = 1, description = "Seconds over which the flood limit is measured."})
define("floodMute", {type = "duration", default = 10, min = 1, description = "Seconds a player is silenced after flooding."})
define("repeatLimit", {type = "integer", default = 3, min = 1, description = "Identical messages allowed in a row."})
define("repeatWindow", {type = "duration", default = 10, min = 1, description = "Seconds after which a repeated message is allowed again."})
define("formatting", {type = "boolean", default = true, replicated = true, description = "Render bold, italic, underline, strikethrough and code in chat."})
define("typingIndicator", {type = "boolean", default = true, replicated = true, description = "Show a bubble above players who have their chat box open."})
define("links", {type = "boolean", default = true, replicated = true, description = "Make web addresses in chat clickable."})
define("mentions", {type = "boolean", default = true, replicated = true, description = "Highlight and alert players who are mentioned with @name."})
define("tags", {type = "boolean", default = true, replicated = true, description = "Show name tags such as the staff rank in front of names."})
