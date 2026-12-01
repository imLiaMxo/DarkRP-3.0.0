# Module template

A complete, working module: configuration, a permission, phrases, a typed and sequenced net message, a service with a server-validated action, a command, an interaction, a main menu tab and an entity.

1. Copy this folder to `addons/<your addon>/lua/darkrp_modules/<id>/`.
2. Replace `example` with your id in `module.lua` and in every `DarkRP.Modules:Get("example")` call, and rename the `example/...` net messages, `example.` config keys and phrases.
3. Adjust `dependencies` and `optional` in the manifest to what you actually use.

`sh_` files run on both realms, `sv_` on the server only and `cl_` on the client only. Files listed in the manifest's `files` load first, in that order; the rest follow by realm and name.

Place the crate with `/place example_crate` and press use on it, or use the interaction menu.

See [Writing modules](../../docs/writing-modules.md) for the full guide.
