# Interface

Everything on screen is drawn in Lua. Rounded shapes, outlines, blur and shadows come from [RNDX](https://github.com/Srlion/RNDX), which is bundled and published as `DarkRP.UI.RNDX`. No HTML panels are used anywhere.

![The showcase scene](images/interface-showcase.png)

![The main menu](images/interface-menu.png)

These two images are software-rendered previews: the real interface code runs against a mock of the Garry's Mod panel and drawing API and the recorded draw calls are rasterised. The backdrop and avatars are placeholders. They show layout, colour and type, not an in-game capture.

Run `darkrp_ui_showcase` in the client console to see every control in game.

## Design language

Surfaces are dark grey and flat. What separates one from the next is a one pixel border, not a block of colour. The accent is red and used sparingly: a tinted fill and a coloured edge on the thing that is selected or the action that matters, and a solid fill only on the one main action of a window. Type is small, labels above groups are tiny uppercase captions, and anything that changes state eases into it.

## Theme

```lua
local UI = DarkRP.UI

UI.colors.background    -- window body
UI.colors.surface       -- cards
UI.colors.border        -- every hairline
UI.colors.accent        -- follows the interface.accent config
UI:Color("muted")
UI:Metric("padding")    -- scaled to the screen
UI:Scale(120)
UI:Font("Heading")      -- "DarkRP.Heading"
```

| Colours | |
| --- | --- |
| Layers | `background`, `header`, `surface`, `sunken`, `raised`, `hover` |
| Lines | `border`, `borderHover` |
| Text | `text`, `muted`, `faint` |
| Accent | `accent`, `accentBright`, `accentDim` |
| Meaning | `success`, `warning`, `danger`, `info`, `money`, `purple`, `orange` |
| Effects | `shadow`, `scrim`, `highlight` |

Metrics: `padding`, `gap`, `radius`, `radiusLarge`, `rowHeight`, `headerHeight`, `footerHeight`, `buttonHeight`, `iconSize`, `accentWidth`, `shadowSpread`.

Fonts: `Caption` (11, uppercase labels), `Small` (13), `Body` and `BodyBold` (15), `Button` (14), `Section` (13), `Heading` (18), `Title` (24), `Display` (34).

Sizes are written for a 1080 pixel tall screen and scaled with `UI:Scale`. Override a colour or metric from your own client file; the accent is the `interface.accent` config key, red (`200 52 52`) unless you change it in `darkrp_config/settings.lua`:

```lua
DarkRP.Config:SetMany({
	["interface.accent"] = Color(60, 130, 220),
})
```

Text on an accent fill picks light or dark by itself, so a pale accent stays readable. Use `accent` for fills, borders, bars and icons, and the lighter `accentBright` for text drawn in the accent colour, which keeps small labels readable on dark surfaces. Status colours do not follow the accent: `danger` stays a brighter red than the default accent, and information notices use the accent while errors use `danger`.

## Drawing

| Call | Draws |
| --- | --- |
| `UI:Card(x, y, w, h, fill, border, radius)` | A flat box with a hairline border. The basic building block |
| `UI:Surface(x, y, w, h, color, radius, blur)` | A floating panel: shadow, optional blur, fill and border |
| `UI:Box(x, y, w, h, color, radius)` | A rounded box |
| `UI:BoxEx(x, y, w, h, color, tl, tr, bl, br)` | A box with a radius per corner |
| `UI:Outline(x, y, w, h, color, radius, thickness)` | A rounded outline |
| `UI:Hairline(x, y, length, vertical, color)` | A one pixel divider |
| `UI:Circle(x, y, diameter, color)`, `UI:Ring(x, y, diameter, color, thickness)` | A disc and a ring centred on a point |
| `UI:Shadow(x, y, w, h, radius, spread, color)` | A soft drop shadow |
| `UI:Blur(x, y, w, h, radius)` | Blurs what is behind a rounded area |
| `UI:Glow(x, y, w, h, color)`, `UI:Fade(x, y, w, h, color)` | A soft radial glow and a downward fade |
| `UI:Icon(name, x, y, size, color, alignX, alignY)` | An icon |
| `UI:Text`, `UI:ShadowText`, `UI:Caption`, `UI:TextSize`, `UI:Wrap`, `UI:Truncate` | Text |
| `UI:Bar(x, y, w, h, fraction, color, track)` | A progress bar |
| `UI:Badge(text, x, y, color, filled)` | A tinted chip, centred vertically on `y`. Returns its width |

Animation without allocating:

```lua
self.hover = UI:Approach(self.hover, self:IsHovered() and 1 or 0, 14)
UI:Blend(fill, self.hover, UI.colors.raised, UI.colors.hover)
UI:Tint(glow, UI.colors.accent, 24)
UI:ContrastText(UI.colors.accent)
```

`Blend` and `Tint` write into a colour you created once, so nothing is built per frame.

Blur is only applied to windows, never to HUD elements. It can be turned off for the whole server with `interface.blur` and by each player in their preferences. If the shaders cannot be mounted, drawing falls back to `draw.RoundedBox`.

## Icons

Icons are white PNG files in `content/materials/darkrp/icons/` and are tinted when drawn.

```lua
UI:Icon("wallet", x, y, UI:Metric("iconSize"), UI.colors.money)
UI:RegisterIcon("my_addon_logo", "my_addon/logo.png")
```

`arrest` `arrow_left` `arrow_right` `badge` `bag` `ban` `bank` `bell` `binoculars` `book` `box` `briefcase` `bug` `building` `calendar` `car` `cart` `cash` `chart` `chat` `check` `chevron_down` `chevron_left` `chevron_right` `chevron_up` `clipboard_check` `clock` `close` `code` `coin` `controller` `copy` `crosshair` `cursor` `database` `display` `document` `door` `dot` `edit` `error` `exclamation` `eye` `filter` `fire` `flag` `gear` `globe` `grid` `hammer` `headset` `heart` `home` `hourglass` `image` `info` `info_mark` `key` `keyboard` `lightning` `list` `lock` `logout` `mail` `megaphone` `mic` `mic_mute` `minus` `more` `palette` `pin` `play` `plus` `power` `printer` `question` `radio` `receipt` `refresh` `search` `send` `shield` `shield_check` `shop` `sliders` `snow` `star` `stopwatch` `success` `tag` `terminal` `tools` `trade` `translate` `trash` `unlock` `user` `user_plus` `user_remove` `users` `volume` `volume_mute` `wallet` `warning` `wrench`

The server queues them, and the two gradient textures in `content/materials/darkrp/gradients/`, for download. Clients receive them through FastDL or `sv_allowdownload`; set `interface.downloadIcons` to `false` if you ship them in a Workshop addon instead. A missing icon draws nothing.

## Controls

| Call | Returns |
| --- | --- |
| `UI:Frame(title, width, height, icon)` | A draggable window that fades in and out. `SetSubtitle(text)` shows muted text after the title, `AddAction(label, onClick, variant, icon)` adds a footer button |
| `UI:Button(parent, label, onClick, variant, icon)` | See the variants below |
| `UI:IconButton(parent, icon, onClick, variant)` | A square icon button |
| `UI:ListRow(parent, label, icon, onClick)` | A quiet row for lists and menus. `SetActive`, `SetChevron`, `SetDetail`, `SetSubtitle`, `SetColor` |
| `UI:ActionRow(parent, label, icon, onClick, subtitle)` | A bordered row with an arrow that nudges on hover |
| `UI:Nav(parent)` | A navigation list with a sliding indicator. `AddCategory(text)`, `AddItem(id, label, icon, onSelect)`, `Select(id)` |
| `UI:Tabs(parent)` | A navigation rail beside a content area. `AddTab(id, label, icon, build)` |
| `UI:Section(parent, title, icon)` | A card with an uppercase header. `SetInfo(text)` for the right side, `FitRows(count)` to size it |
| `UI:TextEntry(parent, placeholder, icon)` | A text field. `SetAction(icon, onClick)` adds a button inside it |
| `UI:Dropdown(parent, placeholder, onSelect)` | `AddChoice(label, value, selected, icon)`, `GetSelected()` |
| `UI:Slider(parent, min, max, value, decimals)` | `OnValueChanged(value)` while dragging, `OnRelease(value)` when let go |
| `UI:Toggle(parent, checked, onChange)` | A switch |
| `UI:Binder(parent, key, onChange)` | A key binder |
| `UI:Panel(parent, fill)`, `UI:Scroll(parent)`, `UI:Row(parent, height, fill)` | Containers. A filled panel draws its hairline border |
| `UI:Label`, `UI:CaptionLabel(parent, text, color)`, `UI:Divider(parent)`, `UI:Avatar(parent, ply, size)` | Small pieces |
| `UI:Field(parent, label, control)` | A labelled row with the control on the right |

Button variants:

| Variant | Look | Use for |
| --- | --- | --- |
| `default` | Raised fill, hairline border | Secondary actions |
| `solid` | Filled with the accent, text that contrasts with it | The one main action of a window |
| `primary` | Accent tint, accent border, plain text | Actions repeated in a list, and the selected one of a set |
| `success`, `danger` | Faint tint, coloured border and text | Positive and destructive actions |
| `ghost` | Nothing until hovered | Toolbars and close buttons |

```lua
local frame = UI:Frame(L("bounties.title"), 520, 420, "crosshair")
local amount = UI:Slider(frame, 100, 5000, 500)

UI:CaptionLabel(frame, L("bounties.amount"))
amount:Dock(TOP)
UI:Field(frame, L("bounties.anonymous"), UI:Toggle(frame, false))
frame:AddAction(L("bounties.place"), function() frame:Close() end, "solid", "check")
frame:AddAction(L("interface.cancel"), function() frame:Close() end)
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

`UI:Prompt` ignores an empty answer unless you pass `allowEmpty = true`. When a tooltip function depends on where the cursor is inside the panel, call `UI:RefreshTooltip(panel)` to have it asked again.

A context menu closes when the player clicks anywhere else. `row:SetColor(UI.colors.danger)` on the row `AddOption` returns marks a destructive option. `menu:Pin(parent, x, y)` embeds a menu in a panel instead.

## The main menu

```lua
UI.Menu:RegisterTab("bounties", {
	title = "bounties.tab",
	icon = "crosshair",
	category = "bounties.category",
	order = 300,
	canSee = function() return true end,
	build = function(parent) end,
})
```

`build` receives an empty panel every time the tab is opened. `category` is an optional phrase; tabs are grouped under it in the navigation. `UI.Menu:Open(id)`, `Close`, `Toggle`, `Select(id)` and `Refresh` control the menu; F4 toggles it.

## HUD

`DarkRP.HUD:Register(id, {order, shouldDraw, draw})` adds an element. The built-in ones are the player panel (`vitals`, bottom left, where the default health display was), the server status strip (`status`, top right) and notifications, which stack below the strip.

`HUD:VitalsBounds()` returns the position and size of the player panel and `HUD:ReservedTop()` the height the status strip takes, so your own elements can stay clear of them.

Lines above other players' heads are registered the same way. A line is either text or something you draw yourself:

```lua
DarkRP.HUD:RegisterOverhead("bounty", {
	order = 4,
	text = function(target, viewer)
		if not Bounties:Has(target) then return nil end

		return L("bounties.overhead"), UI.colors.warning
	end,
})

DarkRP.HUD:RegisterOverhead("rank-badge", {
	order = 1,
	measure = function(target, viewer) return Ranks:Has(target) and UI:Scale(24) or nil end,
	draw = function(target, viewer, x, y, height) UI:Icon("star", x, y, height, UI.colors.accent, TEXT_ALIGN_CENTER) end,
})
```

Lower `order` is drawn higher up. A line that returns `nil` takes no room, and the stack always sits directly above the head. `HUD:RemoveOverhead(id)` takes a line away again. The name, the job, the wanted notice and the typing bubble are all lines of this kind.
