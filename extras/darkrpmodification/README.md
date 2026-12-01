# DarkRP Modification

Copy this folder to `garrysmod/addons/darkrpmodification`. It is where a server is configured and extended without touching the gamemode.

| Path | Purpose |
| --- | --- |
| `lua/darkrp_config/modules.lua` | Ids of modules to disable |
| `lua/darkrp_config/settings.lua` | Values for the central configuration |
| `lua/darkrp_config/sv_database.lua` | Database driver and credentials. Server only |
| `lua/darkrp_customthings/` | Jobs, items, shop entries, recipes and interactions |
| `lua/darkrp_language/` | Phrases and translations |
| `lua/darkrp_modules/<id>/` | Your own modules, each with a `module.lua` manifest |

The files ship with working examples: a Taxi Driver job, two items, their shop entries, a recipe, a tip interaction and a `welcome` module that hands newcomers a starter kit. Edit or delete them.

Files from a DarkRP 2 `darkrpmodification` can sit in the same folders and keep working through the `legacy` module. See `docs/migrating-from-darkrp-2.md` in the gamemode.
