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

## The chat box

With the `interface` module loaded, chat is drawn in its own panel above the HUD instead of the default chat box. Players open it with their usual chat keys. While it is closed, new messages fade in over the game and disappear after a few seconds.

![The chat box open, completing a name, completing a command and closed](../images/chat-box.png)

*A software render of the Lua interface, not an in-game capture.*

| Players can | How |
| --- | --- |
| Format text | `**bold**`, `*italic*`, `__underline__`, `~~strikethrough~~`, and anything between two backticks is shown as code. A backslash keeps a symbol as typed: `\*` |
| Share links | Anything starting with `http://` or `https://` is clickable and asks before opening |
| Mention someone | `@name` highlights the message for that player and plays a sound. Names with spaces work. Typing `@` lists everyone online |
| Mention everyone | `@everyone`, for those with the `chat.mention_everyone` permission |
| Complete commands | Typing `/` lists the commands they may run, then shows the arguments of the one they picked |
| See where a message goes | The tag at the start of the input names the channel: `LOCAL`, `OOC`, `WHISPER` and so on |
| Filter the history | Tabs for local, out of character, team, private messages and staff. A dot marks a tab with unread messages |
| Act on a message | Click a name to mention them. Right-click a name, link or message for more |
| Recall what they sent | Up and down arrows |

Tab accepts a suggestion, Enter sends and Escape closes. Each player can switch back to the default chat box, change how long messages stay on screen and turn off the mention sound under Preferences.

While a player has the chat box open, a bubble with three pulsing dots floats above their head for everyone close enough to see their name. It works with the default chat box too. `chat.typingIndicator` turns it off, and `DarkRP.Chat:IsTyping(ply)` answers the question from code on either side.

### Name tags

A tag is a small label in front of a player's name. Every permission group above the default one is shown as a tag in the group's colour, so staff are recognisable without any setup. Add your own in a shared file:

```lua
DarkRP.Chat:RegisterTag("donator", {
	text = "VIP",
	color = Color(250, 204, 21),
	order = 20,
	check = function(ply) return ply:GetNWBool("Donator") end,
})
```

| Field | Meaning |
| --- | --- |
| `text`, `color` | What the tag shows. `text` may be a phrase key |
| `check` | `function(ply)` returning whether the player has the tag |
| `resolve` | Use instead of `text` and `check` when the tag differs per player: `function(ply)` returning `text, color` or nothing |
| `order` | Position among the player's tags, lowest first. The group tag is `10` |

Tags are worked out on each client, so `check` and `resolve` may only use what clients know about other players: their job, group, networked variables and the like. `Chat:RemoveTag("group")` hides the staff tag, and `chat.tags` turns every tag off.

### Tabs

A channel appears under the tab named by its `tab` field, and under Local without one:

```lua
DarkRP.Chat:RegisterChannel("news", {
	...
	tab = "news",
})
```

```lua
DarkRP.Chat.Box:RegisterTab("news", {
	label = "News",
	order = 45,
	canSee = function(ply) return true end,
})
```

`RegisterTab` belongs in a client file, guarded with `if DarkRP.Chat.Box then`, because the box only exists when the `interface` module is loaded. The built-in tabs are `all`, `local`, `ooc`, `group`, `pm` and `staff`.

### From code

```lua
local Chat = DarkRP.Chat

Chat:ParseMarkup("**hi** there")     -- shared: {{text = "hi", bold = true}, {text = " there"}}
Chat:StripMarkup("**hi** there")     -- shared: "hi there"
Chat:TagsOf(ply)                     -- shared: {{id, text, color}, ...}

Chat.Box:Open(teamChat)              -- client
Chat.Box:Close()
Chat.Box:AddSystem("Shop restocked")
Chat.Box:Insert("@" .. ply:Nick() .. " ")
```

`chat.AddText` and the engine's own messages, such as players joining, are shown in the box too, so addons that print to chat keep working. `chat.Open`, `chat.Close`, `chat.GetChatBoxPos` and `chat.GetChatBoxSize` refer to the box while it is in use.

| Event | Kind | Arguments |
| --- | --- | --- |
| `ShouldDisplayChat` | query | `message`. Return `false` on a client to hide it |
| `ChatMessageDisplayed` | notification | `message` |
| `ChatEntryAdded` | notification | `entry`, for every line added to the box |
| `PlayerMentioned` | notification | `entry`, on the mentioned player's client |

The hooks other chat addons rely on still run: `StartChat`, `FinishChat` and `ChatTextChanged` on the client, and `PlayerSay` on the server for every message sent from the box.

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
| `tab` | Chat box tab the channel is filed under. Defaults to `local` |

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

`chat.range.talk`, `chat.range.whisper`, `chat.range.yell`, `chat.ooc.enabled`, `chat.ooc.cooldown`, `chat.advert.cost` and `chat.advert.cooldown` shape the channels. `chat.formatting`, `chat.links`, `chat.mentions`, `chat.tags` and `chat.typingIndicator` switch the chat box features off one by one, and `chat.maxLength` is the longest message accepted. See the [configuration reference](../reference/config.md).
