# DarkRP wiki

Everything a server owner or developer needs: how the built-in systems behave and how to tune them, how to add jobs, shop entries, entities and shipments, how to write modules, and a reference for every hook, function, command and config key.

These pages are plain Markdown, so they read fine on GitHub. Served as a site they get navigation, search and the same look as the in-game interface: enable GitHub Pages for the `docs` folder, or run `python -m http.server` inside it and open the address it prints.

## Run a server

What players get out of the box, and the settings that shape it.

<!-- cards -->
- [Inventory](guides/inventory.md): The bag grid players open by holding C, weapons, bags and quick sell.
- [Prop protection](guides/prop-protection.md): DPP: who may touch what, buddies, limits, spam and clean-up.
- [Player rules](guides/player-rules.md): Spawn protection, speeds, respawning, dropping weapons, noclip and sprays.
- [Government and votes](guides/government.md): Agendas, the lottery, gun licences, votes and polls.
- [Hitman](guides/hitman.md): Contracts with the fee held until the job is done.

## Add content

Everything here goes in `addons/darkrpmodification/lua/darkrp_customthings/`. No gamemode files are edited.

<!-- cards -->
- [Jobs](guides/jobs.md): Teams with a salary, loadout, limits, votes and licences.
- [Shop entries](guides/shop.md): What the F4 shop sells, who can buy it and for how much.
- [Entities](guides/entities.md): Sell a scripted entity and write one that fits the framework.
- [Shipments](guides/shipments.md): Crates of weapons or items for dealers to resell.
- [Items and crafting](guides/items.md): Inventory items, rarities and recipes.
- [Doors and property](guides/doors.md): Ownable doors, door groups and prices.
- [Chat and radio](guides/chat.md): Channels, radio frequencies and group chats.
- [Interactions](guides/interactions.md): Actions for whatever the player is looking at.
- [Language](guides/language.md): Phrases and translations.

## Build on it

<!-- cards -->
- [Writing modules](writing-modules.md): Manifest, the MODULE object, networking, commands and entities.
- [Hooks and events](guides/hooks.md): Listen, veto and rewrite what the gamemode does.
- [Services](services.md): The API each module publishes, with examples.
- [Interface](interface.md): The UI kit: theme, drawing helpers and controls.
- [Developer tools](guides/developer-tools.md): Console, profiler, tracing, dumps and hot reload.
- [Architecture](architecture.md): The kernel, load order, networking and persistence.

## Look something up

<!-- cards -->
- [Functions](reference/functions.md): Every public function, by namespace, with its realm.
- [Events](reference/events.md): Every event, its kind and its arguments.
- [Configuration keys](reference/config.md): Every setting with its type and default.
- [Commands](reference/commands.md): Every chat and console command.
- [Permissions](reference/permissions.md): Every permission node and who has it.
- [Modules](reference/modules.md): Every built-in module and what it needs.

## Conventions

| Term | Meaning |
| --- | --- |
| Server, Client, Shared | Where code runs. Files starting `sv_` are server only, `cl_` client only, `sh_` both |
| Service | A table a module publishes on `DarkRP`, such as `DarkRP.Jobs` |
| Event | Something the gamemode announces. Listen with `DarkRP.Events:On` |
| Phrase | A translation key such as `jobs.become`. Text shown to players goes through phrases |
| Main and sub units | Money is written in main units (`12.50`) and stored as whole sub units (`1250`) |

Coming from DarkRP 2? Your existing `darkrpmodification` keeps working. See [Migrating from DarkRP 2](migrating-from-darkrp-2.md), and use the [converter](tools/converter.md) to turn old jobs, shipments and entities into the new form.
