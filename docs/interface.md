# Interface

Everything on screen is drawn in Lua. Rounded shapes, outlines, blur and shadows come from [RNDX](https://github.com/Srlion/RNDX), which is bundled and published as `DarkRP.UI.RNDX`. No HTML panels are used anywhere.

![The showcase scene](images/interface-showcase.png)

![The main menu](images/interface-menu.png)

These two images are software-rendered previews: the real interface code runs against a mock of the Garry's Mod panel and drawing API and the recorded draw calls are rasterised. The backdrop and avatars are placeholders. They show layout, colour and type, not an in-game capture.

Run `darkrp_ui_showcase` in the client console to see every control in game.

## Theme

```lua
local UI = DarkRP.UI

UI.colors.background    -- window body
UI.colors.surface       -- headers, footers, cards
UI.colors.raised        -- buttons and inputs
UI.colors.accent        -- follows the interface.accent config
UI:Color("muted")
UI:Metric("padding")    -- scaled to the screen
UI:Scale(120)
UI:Font("Heading")      -- "DarkRP.Heading"
```

| Colours | |
| --- | --- |
| Layers | `background`, `surface`, `sunken`, `raised`, `hover`, `border` |
| Text | `text`, `muted` |
| Accent | `accent`, `accentBright`, `accentDim` |
| Meaning | `success`, `warning`, `danger`, `info`, `money` |
| Effects | `shadow`, `scrim`, `highlight` |

Metrics: `padding`, `gap`, `radius`, `rowHeight`, `headerHeight`, `footerHeight`, `buttonHeight`, `iconSize`, `accentWidth`, `shadowSpread`.

Fonts: `Caption`, `Small`, `Body`, `BodyBold`, `Heading`, `Title`, `Display`.

Sizes are written for a 1080 pixel tall screen and scaled with `UI:Scale`. Override a colour or metric from your own client file; the accent is the `interface.accent` config key.

## Drawing

| Call | Draws |
| --- | --- |
| `UI:Box(x, y, w, h, color, radius)` | A rounded box |
| `UI:BoxEx(x, y, w, h, color, tl, tr, bl, br)` | A box with a radius per corner |
| `UI:Outline(x, y, w, h, color, radius, thickness)` | A rounded outline |
| `UI:Circle(x, y, diameter, color)` | A circle centred on a point |
| `UI:Rect(x, y, w, h, color)` | A plain rectangle |
| `UI:Shadow(x, y, w, h, radius, spread, color)` | A soft drop shadow |
| `UI:Blur(x, y, w, h, radius)` | Blurs what is behind a rounded area |
| `UI:Surface(x, y, w, h, color, radius, blur)` | Shadow, optional blur and box in one call |
| `UI:Icon(name, x, y, size, color, alignX, alignY)` | An icon |
| `UI:Text`, `UI:ShadowText`, `UI:TextSize`, `UI:Wrap`, `UI:Truncate` | Text |
| `UI:Heading(text, x, y, height)` | A title with the accent bar |
| `UI:Bar(x, y, w, h, fraction, color)` | A progress bar |
| `UI:Badge(text, font, x, y, fill, color)` | A small label chip |

Blur is only applied to windows, never to HUD elements. It can be turned off for the whole server with `interface.blur` and by each player in their preferences. If the shaders cannot be mounted, drawing falls back to `draw.RoundedBox`.

## Icons

Icons are white PNG files in `content/materials/darkrp/icons/` and are tinted when drawn.

```lua
UI:Icon("wallet", x, y, UI:Metric("iconSize"), UI.colors.money)
UI:RegisterIcon("my_addon_logo", "my_addon/logo.png")
```

`arrest` `arrow_left` `arrow_right` `badge` `bag` `ban` `bank` `bell` `binoculars` `book` `box` `briefcase` `bug` `building` `calendar` `car` `cart` `cash` `chart` `chat` `check` `chevron_down` `chevron_left` `chevron_right` `chevron_up` `clipboard_check` `clock` `close` `code` `coin` `controller` `copy` `crosshair` `cursor` `database` `display` `document` `door` `dot` `edit` `error` `exclamation` `eye` `filter` `fire` `flag` `gear` `globe` `grid` `hammer` `headset` `heart` `home` `hourglass` `image` `info` `info_mark` `key` `keyboard` `lightning` `list` `lock` `logout` `mail` `megaphone` `mic` `mic_mute` `minus` `more` `palette` `pin` `play` `plus` `power` `printer` `question` `radio` `receipt` `refresh` `search` `send` `shield` `shield_check` `shop` `sliders` `snow` `star` `stopwatch` `success` `tag` `terminal` `tools` `trade` `translate` `trash` `unlock` `user` `user_plus` `user_remove` `users` `volume` `volume_mute` `wallet` `warning` `wrench`

The server queues them for download. Clients receive them through FastDL or `sv_allowdownload`; set `interface.downloadIcons` to `false` if you ship them in a Workshop addon instead. A missing icon draws nothing.

## Controls

| Call | Returns |
| --- | --- |
| `UI:Frame(title, width, height, icon)` | A draggable window. `frame:AddAction(label, onClick, variant, icon)` adds a footer button, `frame:Footer()` returns the footer panel |
| `UI:Button(parent, label, onClick, variant, icon)` | Variants: `default`, `primary`, `success`, `danger`, `ghost` |
| `UI:IconButton(parent, icon, onClick, variant)` | A square icon button |
| `UI:ListRow(parent, label, icon, onClick)` | A row for lists and navigation. `SetActive`, `SetChevron`, `SetDetail`, `SetFlush` |
| `UI:TextEntry(parent, placeholder, icon)` | A text field. `SetAction(icon, onClick)` adds the accent button on the right |
| `UI:Dropdown(parent, placeholder, onSelect)` | `AddChoice(label, value, selected, icon)`, `GetSelected()` |
| `UI:Slider(parent, min, max, value, decimals)` | `OnValueChanged(value)` while dragging, `OnRelease(value)` when let go |
| `UI:Toggle(parent, checked, onChange)` | A switch |
| `UI:Binder(parent, key, onChange)` | A key binder |
| `UI:Tabs(parent)` | Vertical tabs. `AddTab(id, label, icon, build)` |
| `UI:Panel(parent, fill)`, `UI:Scroll(parent)`, `UI:Row(parent, height, fill)` | Containers |
| `UI:Label(parent, text, font, color)`, `UI:Divider(parent)`, `UI:Avatar(parent, ply, size)` | Small pieces |
| `UI:Field(parent, label, control)` | A labelled row with the control on the right |

```lua
local frame = UI:Frame(L("bounties.title"), 520, 420, "crosshair")
local amount = UI:Slider(frame, 100, 5000, 500)

amount:Dock(TOP)
amount:SetSuffix(" " .. L("bounties.currency"))
UI:Field(frame, L("bounties.anonymous"), UI:Toggle(frame, false))
frame:AddAction(L("bounties.place"), function() frame:Close() end, "primary", "check")
```

## Dialogs, menus and tooltips

```lua
UI:Prompt({title = title, label = label, numeric = true, onSubmit = function(text) end})
UI:Confirm({title = title, text = text, danger = true, onConfirm = function() end})
UI:Choose({title = title, choices = {{label = "Police", value = 1}}, onChoose = function(value) end})

local menu = UI:ContextMenu()

menu:AddOption(L("scoreboard.copy_steamid"), function() SetClipboardText(ply:SteamID()) end, "copy")
menu:AddSpacer()
menu:AddOption(L("scoreboard.open_profile"), function() ply:ShowProfile() end, "user")
menu:Open()

UI:Tooltip(panel, L("my_addon.tip_title"), L("my_addon.tip_text"))
UI:Tooltip(panel, function(target) return title, text end)
```

A context menu closes when the player clicks anywhere else. `menu:Pin(parent, x, y)` embeds one in a panel instead.

## The main menu

```lua
UI.Menu:RegisterTab("bounties", {
	title = "bounties.tab",
	icon = "crosshair",
	order = 300,
	canSee = function() return true end,
	build = function(parent) end,
})
```

`build` receives an empty padded panel every time the tab is opened. `UI.Menu:Open(id)`, `Close`, `Toggle`, `Select(id)` and `Refresh` control it; F4 toggles it.

## HUD

`DarkRP.HUD:Register(id, {order, shouldDraw, draw})` adds an element. The built-in ones are the player card (`vitals`, bottom right), the server status bar (`status`, top right) and notifications, which stack below the status bar. `HUD:ReservedTop()` and `HUD:ReservedBottom()` tell you how much room they take on the right edge so your own elements can stay clear of them.
