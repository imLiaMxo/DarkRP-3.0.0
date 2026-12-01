# Language

Text shown to players is never written directly into code. Code names a phrase, and the phrase holds the text for each language. That is what lets a server reword anything, and lets each player read the game in their own language.

## Add or change phrases

In `addons/darkrpmodification/lua/darkrp_language/en.lua`:

```lua
DarkRP.Lang:Add("en", {
	["custom.item_toolkit"] = "Repair Toolkit",
	["custom.tipped"] = "%s tipped you %s.",
	["jobs.become"] = "Join",
})
```

The first two are new. The third rewords a built-in phrase: files in `darkrp_language` load after every module, so whatever they set wins. Keys are plain strings; the part before the first dot is by convention the module or addon the phrase belongs to.

`%s` and `%d` are filled in by whoever uses the phrase, in order.

## Translate

Add one file per language. The name is the code Garry's Mod uses for the game language: `fr`, `de`, `pl`, `es-ES`, `pt-BR`.

```lua
DarkRP.Lang:Add("fr", {
	["jobs.become"] = "Rejoindre",
	["jobs.current"] = "Métier actuel",
})
```

A translation does not have to be complete. A phrase missing from the active language falls back to English, and a phrase missing from English shows its key, which makes gaps easy to spot.

## Which language a player sees

1. The **Language** preference in the F4 menu, if the player picked one.
2. Otherwise their game language, when phrases exist for it.
3. Otherwise `core.language`, the server default.

## Use phrases in code

```lua
local L = DarkRP.L

L("jobs.become")
L("custom.tipped", ply:Nick(), DarkRP.Currency:FormatMajor(5))
DarkRP.Lang:Has("custom.item_toolkit")
```

`L` returns the text for whoever is running the code, so on the server it is the server's language. To talk to a player, send the phrase key and let their client translate it:

```lua
DarkRP.Notify:Success(ply, "custom.tipped", tipper:Nick(), "£5.00")
DarkRP.Commands:Reply(ply, "error", "custom.toolkit_nothing")
DarkRP.Chat:System(ply, "custom.welcome", ply:Nick())
```

Inside a module, register phrases through the module so they follow it when it reloads:

```lua
MODULE:Phrases("en", {
	["bounties.placed"] = "You placed a bounty of %s on %s.",
})
```

## Names are phrases too

Anywhere a definition takes a `name`, `description` or `label` (jobs, items, shop entries, recipes, interactions, channels, config keys, permissions) you can write the text itself or a phrase key. If a phrase with that key exists it is used; otherwise the text is shown as written.

```lua
DarkRP.Items:Register("toolkit", {
	name = "custom.item_toolkit",
	description = "custom.item_toolkit_desc",
})
```

Use keys for anything you intend to translate.

## Money reasons

Every money movement carries a `reason`. The notification and the bank statement look for a phrase named `economy.reason.<reason>`:

```lua
DarkRP.Lang:Add("en", {
	["economy.reason.tip"] = "Tip",
})
```

## Finding phrase keys

The phrases of each built-in module are in its `sh_phrases.lua`, for example `gamemode/modules/jobs/sh_phrases.lua`. Search the folder for the English text you want to change and copy the key next to it.
