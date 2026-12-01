# Chat and radio

Every message goes through a channel. A channel decides who hears it, how it looks, what it costs and which commands start it. Radio frequencies and group chats sit on top of the same system.

## Built-in channels

| Channel | Commands | Reach |
| --- | --- | --- |
| `local` | plain chat | `chat.range.talk` |
| `whisper` | `/w`, `/whisper` | `chat.range.whisper` |
| `yell` | `/y`, `/yell`, `/shout` | `chat.range.yell` |
| `me` | `/me` | Talk range, shown as an action |
| `ooc` | `/ooc`, or start the message with `//` | Everyone |
| `looc` | `/looc`, or start the message with `.//` | Talk range, out of character |
| `advert` | `/advert`, `/ad` | Everyone, for `chat.advert.cost` |
| `broadcast` | `/broadcast` | Everyone. Mayor, or the `chat.broadcast` permission |
| `pm` | `/pm <player> <message>`, `/reply <message>` | One player |
| `radio` | `/r <message>`, `/radio <channel> <message>` | Members of the radio frequency |
| `group` | `/g <message>` | Members of your group chat |
| `staff` | `/a <message>` | Anyone with `chat.staff`. Players can write to it, with a cooldown |

## Add a channel

In a shared file such as `darkrp_customthings/chat.lua`:

```lua
DarkRP.Chat:RegisterChannel("news", {
	name = "News",
	color = Color(250, 204, 21),
	textColor = Color(250, 204, 21),
	prefix = "[News]",
	commands = {"news"},
	cost = 50,
	cooldown = 30,
	requiresAlive = true,
	canSpeak = function(ply)
		if DarkRP.Jobs:Of(ply).id == "reporter" then return true end

		return false, "my_addon.not_a_reporter"
	end,
})
```

| Field | Meaning |
| --- | --- |
| `name`, `prefix` | Text or phrase keys |
| `color`, `textColor` | Colour of the prefix and of the message |
| `commands` | Chat commands that speak on the channel |
| `range` | A distance, or the name of a config key holding one. Leave out for everyone |
| `cost` | Price per message, or a config key |
| `cooldown` | Seconds between messages, a config key, or `function(ply)` returning seconds |
| `style` | `"action"` shows the message as `* Name does something` |
| `allowDead`, `requiresAlive` | Whether dead players can use it |
| `enabled` | Config key that switches the channel on and off |
| `preference` | Player preference that hides the channel for those who turn it off |
| `permission` | Permission node needed to speak |
| `canSpeak` | `function(ply, context)` returning `false, "phrase"` to refuse |
| `hears` | `function(listener, speaker, context)` deciding who receives it. Replaces `range` |
| `audit` | `true` records every message in the audit log |

## Radio frequencies

A job gets a frequency by listing it:

```lua
DarkRP.Jobs:Register("taxi", {
	...
	radio = {"taxi"},
})
```

Everyone whose job lists `taxi` hears `/radio` messages on it. To name and colour it, or to let players in by something other than their job:

```lua
DarkRP.Chat:RegisterRadio("taxi", {
	name = "Taxi dispatch",
	color = Color(240, 200, 40),
	isMember = function(ply) return ply:GetNWBool("TaxiLicence") end,
})
```

`/r` speaks on the player's first frequency. A player on several picks one by name: `/radio taxi on my way`. `/channels` lists the ones they have.

## Group chats

```lua
DarkRP.Chat:RegisterGroup("medics", {
	name = "Medics",
	color = Color(96, 165, 250),
	isMember = function(ply) return DarkRP.Jobs:Of(ply).id == "medic" end,
})
```

`/g` speaks to the first group the player is a member of. The built-in groups are `government` and `criminals`.

## From code

```lua
local Chat = DarkRP.Chat

Chat:Send("advert", ply, "Fresh bread at the bakery")     -- server: speak as a player
Chat:System(ply, "my_addon.welcome", ply:Nick())           -- server: a system line from a phrase
Chat:SystemText(nil, "Server restarting in five minutes")  -- server: nil sends to everyone
Chat:CanHear(listener, speaker, "local")
```

| Event | Kind | Arguments |
| --- | --- | --- |
| `CanPlayerChat` | query | `ply, channelId, text` |
| `CanPlayerHearChat` | query | `listener, speaker, channelId` |
| `FilterChatText` | filter | `text, ply, channelId` |
| `PlayerChatted` | notification | `speaker, channelId, text, recipients, context` |
| `PlayerChatFlooded` | notification | `ply, duration` |

Censor a word everywhere:

```lua
DarkRP.Events:On("FilterChatText", "my-addon/censor", function(text)
	return (string.gsub(text, "[Dd]arn", "****"))
end)
```

## Voice

Voice uses distance too. `/voicemode` changes how far a player's voice carries, and `/radiovoice` toggles talking over their radio frequency. The ranges are the `voice.range.*` settings; `DarkRP.Voice:Hears(listener, speaker)` answers whether one player can hear another.

## Settings

`chat.range.talk`, `chat.range.whisper`, `chat.range.yell`, `chat.ooc.enabled`, `chat.ooc.cooldown`, `chat.advert.cost` and `chat.advert.cooldown`. See the [configuration reference](../reference/config.md).
