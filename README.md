it's velocity.cat imgui in roblox luau

made by rty

preview: https://youtu.be/oIt9T9ToLtI

## Installation

```lua
local repo = "https://raw.githubusercontent.com/rtyuyuwyuw1/Velocity.cat-ui-library/refs/heads/main/"

local Library      = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager  = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()
```

---

## Quick Start

```lua
local Window = Library:CreateWindow({
    Title = "My Menu",
    Center = true,
    AutoShow = true,
    Resizable = true,
    Size = UDim2.fromOffset(700, 450),
})

local MainTab = Window:AddTab("Main")
local MainSection = MainTab:AddSection("General")
local MainCard = MainSection:AddLeftCard("Settings")

MainCard:AddToggle("MyToggle", {
    Text = "Enable Feature",
    Default = false,
    Callback = function(Value)
        print("Toggle:", Value)
    end,
})
```

---

## Custom Logo

Changes the logo to yours.

```lua
Library.CustomLogoURL = "https://example.com/logo.png"
Library.CustomLogoSize = Vector2.new(33, 33)
```

The default logo is the velocity.cat mark. `CustomLogoURL` and `CustomLogoFile` are both supported; when neither is set the built-in logo is used.

---

## Window

Creates the main UI window.

```lua
Library:CreateWindow({
    Title                = "velocity.cat",
    Center               = true,
    AutoShow             = true,
    Resizable            = true,
    UnlockMouseWhileOpen = true,
    NotifySide           = "Left",
    TabPadding           = 8,
    MenuFadeTime         = 0.2,
    Size                 = UDim2.fromOffset(700, 450),
    Position             = UDim2.fromOffset(175, 50),
    MinSize              = Vector2.new(400, 300),
    MaxSize              = Vector2.new(1400, 1000),
    WireframeDrag        = false,
})
```

| Field | Type | Description |
|---|---|---|
| `Title` | `string` | Window title |
| `Center` | `boolean` | Centers the window |
| `AutoShow` | `boolean` | Shows the window on creation |
| `Resizable` | `boolean` | Allows resizing |
| `UnlockMouseWhileOpen` | `boolean` | Frees the mouse while open |
| `NotifySide` | `"Left"` \| `"Right"` | Default notification side |
| `TabPadding` | `number` | Top bar padding |
| `MenuFadeTime` | `number` | Fade duration in seconds |
| `Size` | `UDim2` | Initial size, defaults to `700×450` |
| `Position` | `UDim2` | Initial position |
| `MinSize` | `Vector2` | Minimum size |
| `MaxSize` | `Vector2` | Maximum size |
| `WireframeDrag` | `boolean` | Shows a wireframe while dragging |

### Returned object

| Field | Type | Description |
|---|---|---|
| `Window.Holder` | `Frame` | Outer transparent frame |
| `Window.Inner` | `Frame` | Inner frame with background |
| `Window.Body` | `Frame` | Content container |
| `Window.Tabs` | `table` | Registered tabs |
| `Window.ActiveTab` | `Tab` | Currently active tab |
| `Window.ActiveSection` | `Section` | Currently active section |

### Methods

| Method | Description |
|---|---|
| `Window:AddTab(Name, Options)` | Creates a new top-level tab |
| `Window:SetOpen(bool)` | Opens or closes the window |

---

## Tabs

Tabs appear in the left sidebar.

```lua
local Combat = Window:AddTab("Combat", {
    Icon = "crosshair",
    DefaultSection = "Main",
})
```

| Field | Type | Description |
|---|---|---|
| `Icon` | `string` | Optional icon name |
| `DefaultSection` | `string` | Optional default section name |

### Tab methods

| Method | Description |
|---|---|
| `Tab:AddSection(Name)` | Creates a section (sub-tab) |
| `Tab:AddSubTab(Name)` | Alias for `AddSection` |
| `Tab:AddCard(Info)` | Adds a card to the default section |
| `Tab:AddLeftCard(Name)` | Adds a left-side card to the default section |
| `Tab:AddRightCard(Name)` | Adds a right-side card to the default section |
| `Tab:ShowTab()` | Shows this tab |
| `Tab:HideTab()` | Hides this tab |

---

## Sections

Sections are sub-tabs inside a tab. They render as a pill bar at the top of the tab content area.

```lua
local AimbotSection = Combat:AddSection("Aimbot")
local SilentSection = Combat:AddSection("Silent")
```

### Section methods

| Method | Description |
|---|---|
| `Section:AddCard(Info)` | Creates a card with `{ Name, Side }` |
| `Section:AddLeftCard(Name)` | Creates a card on the left column |
| `Section:AddRightCard(Name)` | Creates a card on the right column |
| `Section:AddTabCard(Info)` | Creates a card containing sub-tabs |
| `Section:AddLeftTabCard(Name)` | Same as `AddTabCard` but on left side |
| `Section:AddRightTabCard(Name)` | Same as `AddTabCard` but on right side |

---

## Cards

Cards are rounded containers that hold controls. Cards **do not display a title** — the `Name` is used internally for registration.

```lua
local Card = Section:AddLeftCard("Main")
```

Card methods are inherited from `BaseCard` and include every control-adding method listed below.

---

## Controls

All controls are added to a card. Most return the created control object.

### Toggle

```lua
Card:AddToggle("MyToggle", {
    Text        = "Enable Feature",
    Tooltip     = "Turns the feature on/off",
    Default     = false,
    Disabled    = false,
    Visible     = true,
    Key         = "E",
    Mode        = "toggle",
    Excludes    = OtherToggle,
    NoHUD       = false,
    Callback    = function(Value) end,
})
```

| Field | Type | Description |
|---|---|---|
| `Text` | `string` | Display label |
| `Tooltip` | `string` | Hover tooltip |
| `DisabledTooltip` | `string` | Tooltip when disabled |
| `Default` | `boolean` | Initial state |
| `Disabled` | `boolean` | Disables interaction |
| `Visible` | `boolean` | Controls visibility |
| `Risky` | `boolean` | Marks as risky (no visual change by default) |
| `Key` | `string` | Optional bind key |
| `Mode` | `string` | `"toggle"`, `"hold on"`, `"hold off"` or `"always"` |
| `Excludes` | `Toggle` | Toggle turned off when this bind activates |
| `NoHUD` | `boolean` | Hides the bind from the keybind HUD |
| `Callback` | `function(boolean)` | Called on value change |

When `Key` is set, an inline key badge appears next to the toggle label. Clicking the badge starts listening for a new key, and right-clicking the toggle row opens the bind menu. See [Keybinds](#keybinds).

The toggle object supports:

```lua
Toggles.MyToggle:SetValue(true)
Toggles.MyToggle:OnChanged(function()
    print(Toggles.MyToggle.Value)
end)
Toggles.MyToggle:SetBind({ Key = "E", Mode = "toggle", Excludes = OtherToggle })
```

| Member | Description |
|---|---|
| `Toggle.Value` | Current state |
| `Toggle.Bind` | Bind state table |
| `Toggle.Badge` / `Toggle.BadgeLabel` | Inline key badge frame and label |
| `Toggle:SetBind(Options)` | Updates `Key`, `Mode`, `Excludes` or `Label` |
| `Toggle:OnChanged(Callback)` | Registers a change callback |

---

### Slider

```lua
Card:AddSlider("MySlider", {
    Text        = "Volume",
    Default     = 50,
    Min         = 0,
    Max         = 100,
    Rounding    = 0,
    Compact     = false,
    Tooltip     = "Adjust volume",
    Callback    = function(Value) end,

    FormatDisplayValue = function(slider, value)
        if value == slider.Max then return "Max" end
        if value == slider.Min then return "Min" end
    end,
})
```

| Field | Type | Description |
|---|---|---|
| `Text` | `string` | Display label |
| `Default` | `number` | Initial value |
| `Min` / `Max` | `number` | Bounds |
| `Rounding` | `number` | Decimal places |
| `Compact` | `boolean` | Compact layout |
| `FormatDisplayValue` | `function(slider, value)` | Custom value display |

---

### Dropdown

```lua
Card:AddDropdown("MyDropdown", {
    Text        = "Mode",
    Values      = { "Option A", "Option B", "Option C" },
    Default     = 1,
    Multi       = false,
    Searchable  = false,
    Tooltip     = "Choose a mode",
    Callback    = function(Value) end,
})
```

| Field | Type | Description |
|---|---|---|
| `Values` | `table` | List of options |
| `Default` | `number` | Default index |
| `Multi` | `boolean` | Allow multiple selections |
| `Searchable` | `boolean` | Enable search filtering |
| `DisabledValues` | `table` | Values that cannot be selected |
| `MaxVisibleDropdownItems` | `number` | Height cap before scrolling |
| `SpecialType` | `"Player"` \| `"Team"` | Populates from players/teams |
| `ExcludeLocalPlayer` | `boolean` | Excludes local player for `Player` type |
| `FormatDisplayValue` | `function(value)` | Custom display text |

#### Multi-select value

When `Multi = true`, `Options.MyDropdown.Value` is a map:

```lua
for key, value in next, Options.MyDropdown.Value do
    print(key, value)
end
```

---

### Input

```lua
Card:AddInput("MyTextbox", {
    Text                = "Username",
    Default             = "",
    Numeric             = false,
    Finished            = false,
    ClearTextOnFocus    = true,
    Placeholder         = "Enter username",
    Callback            = function(Value) end,
})
```

| Field | Type | Description |
|---|---|---|
| `Text` | `string` | Display label |
| `Default` | `string` | Initial text |
| `Numeric` | `boolean` | Only allow digits |
| `Finished` | `boolean` | Only fire on focus loss |
| `ClearTextOnFocus` | `boolean` | Clear when focused |
| `Placeholder` | `string` | Placeholder text |

---

### Button

```lua
local MyButton = Card:AddButton({
    Text        = "Click Me",
    Func        = function() end,
    DoubleClick = false,
    Tooltip     = "Click to run",
    Disabled    = false,
    Visible     = true,
})
```

| Field | Type | Description |
|---|---|---|
| `Text` | `string` | Button label |
| `Func` | `function` | Called on click |
| `DoubleClick` | `boolean` | Require confirmation click |
| `Tooltip` | `string` | Hover tooltip |
| `Disabled` | `boolean` | Disables interaction |

#### Sub-button

```lua
MyButton:AddButton({
    Text        = "Secondary",
    Func        = function() end,
    DoubleClick = true,
})
```

A sub-button renders alongside the main button (half width each).

---

### Label

```lua
Card:AddLabel("Hello, world!")
Card:AddLabel("This wraps.\n\n\nIt spans multiple lines.", true)
```

| Signature | Description |
|---|---|
| `AddLabel(text)` | Single-line label |
| `AddLabel(text, true)` | Multi-line wrapped label |
| `AddLabel(text, DoesWrap, Index)` | Label stored at `Labels[Index]` |
| `AddLabel(text, { Text = ..., DoesWrap = ... })` | Table options |

Labels with `DoesWrap = false` support `AddKeyPicker` and `AddColorPicker` directly.

---

### Divider

```lua
Card:AddDivider()
```

Draws a horizontal separator line.

---

### ColorPicker

Color pickers attach to a **label** (or a toggle):

```lua
Card:AddLabel("Color"):AddColorPicker("MyColor", {
    Default      = Color3.fromRGB(255, 0, 0),
    Title        = "Pick a color",
    Transparency = 0,
    Callback     = function(Value, Transparency) end,
})
```

| Field | Type | Description |
|---|---|---|
| `Default` | `Color3` | Initial color |
| `Title` | `string` | Display title |
| `Transparency` | `number` | 0–1 alpha slider |
| `Callback` | `function(Color3, number)` | Called on change |

The color picker supports hex/RGB input, a context menu (copy/paste color/hex/RGB), and transparency if `Transparency` is set.

```lua
Options.MyColor:SetValueRGB(Color3.fromRGB(0, 255, 140))
Options.MyColor:SetValue(HSV, Transparency)
Options.MyColor:GetTransparency()
Options.MyColor:OnChanged(function()
    print(Options.MyColor.Value, Options.MyColor.Transparency)
end)
```

---

### KeyPicker

Key pickers attach to a label or a toggle. They render as the Velocity standalone keybind: an 80×22 button on the left of a 22px row, with the description label beside it. While waiting for input the button shows `...` with a pulsing accent gradient and animated border.

```lua
Card:AddLabel("Keybind"):AddKeyPicker("MyKey", {
    Default         = "rmb",
    Mode            = "Toggle",
    SyncToggleState = false,
    Text            = "Aimbot Toggle",
    NoUI            = false,
    Callback        = function(Value) end,
    ChangedCallback = function(NewKey) end,
})

local KeyPicker = Options.MyKey

KeyPicker:SetValue({ "rmb", "Hold" })
KeyPicker:GetState()
KeyPicker:OnClick(function() end)
KeyPicker:OnChanged(function() end)
```

| Field | Type | Description |
|---|---|---|
| `Default` | `string` | Default key; legacy names such as `"MB2"` are accepted |
| `Mode` | `string` | `"Toggle"`, `"Hold"`, `"HoldOff"` or `"Always"` |
| `SyncToggleState` | `boolean` | Mirrors and drives the parent toggle state |
| `Text` | `string` | Label shown beside the button and in the keybind HUD |
| `NoUI` | `boolean` | Hides the row from the card |
| `NoHUD` | `boolean` | Hides the bind from the keybind HUD |
| `Callback` | `function(boolean)` | Called when the bound key activates the keypicker |
| `ChangedCallback` | `function(string)` | Called when the key changes |

Click the button to start waiting, then press a key or mouse button. `Esc` clears the key (`Value` becomes `"None"`), left-clicking outside the button captures `lmb`, and right-clicking anywhere captures `rmb`.

| Member | Description |
|---|---|
| `KeyPicker.Value` | Canonical key token or `"None"` |
| `KeyPicker.Mode` | Legacy mode label |
| `KeyPicker.Toggled` | Toggle state for `SyncToggleState` and toggle mode |
| `KeyPicker.Bind` | Underlying bind state table |
| `KeyPicker:SetValue({ key, mode })` | Sets key and mode; a string sets only the key |
| `KeyPicker:GetState()` | Returns the current active state |
| `KeyPicker:OnClick(Callback)` | Alias of `OnChanged` |
| `KeyPicker:OnChanged(Callback)` | Registers a key-change callback |
| `KeyPicker:Update()` | Refreshes the visual state |

Valid key tokens:

| Input | Token |
|---|---|
| Keyboard letters | `A`–`Z` |
| Keyboard digits | `0`–`9` |
| Function keys | `f1`–`f12` |
| Mouse left / right / middle | `lmb` / `rmb` / `mmb` |
| Extra mouse buttons | `mb4` / `mb5` |
| Navigation | `space`, `enter`, `esc`, `tab`, `caps`, `insert`, `delete`, `home`, `end`, `pgup`, `pgdn`, `left`, `right`, `up`, `down` |
| Modifiers | `shift`, `ctrl`, `alt` |
| Cleared | `nil` (`"None"`) |

Legacy names are normalized automatically: `MB1` → `lmb`, `MB2` → `rmb`, `MB3` → `mmb`, `Touch` → `lmb`, `LeftShift` → `shift`, `LeftControl` → `ctrl`, `Return` → `enter`, `Escape` → `esc`, `CapsLock` → `caps`, `PageUp` → `pgup`, `PageDown` → `pgdn`, `Zero`–`Nine` → `0`–`9`.

`SyncToggleState` works in both directions: pressing the bound key updates the parent toggle, and changing the parent toggle (from a click, another bind or `SetValue`) updates the keypicker state and HUD.

---

## Keybinds

Toggles with a `Key` get an inline velocity-style key badge; keypickers use their own button. Both use the same bind model and feed the keybind HUD.

### Inline badge

The badge sits after the toggle label. It is hidden when there is no key or when there is no room for it. Hovering or listening brightens it, and holding an active bind fills it with accent. Clicking the badge starts listening for a new key:

| Input while listening | Result |
|---|---|
| Keyboard key | Captured; `Esc` clears the bind |
| Right mouse button | Captured as `rmb` |
| Left click outside the badge | Cancels and keeps the old key |
| Left click inside the badge | Ignored |

### Bind menu

Right-clicking a toggle row opens the bind menu under the cursor. It contains three items:

| Item | Description |
|---|---|
| `key` | Shows the current key, or `...` while listening; click to listen for a new key |
| `mode` | Shows the current mode; click to cycle `toggle` → `hold on` → `hold off` → `toggle` |
| `clear bind` | Removes the key, resets the mode to `toggle` and closes the menu |

While the menu is listening, pressing a key assigns it (the menu stays open), clicking outside cancels, and clicking inside is ignored. Pressing right mouse button assigns `rmb`. When not listening, clicking outside closes the menu. The menu closes automatically if its row becomes hidden.

### Modes

| Mode | Behavior |
|---|---|
| `toggle` | Pressing the key flips the state |
| `hold on` | Active while the key is held |
| `hold off` | Active while the key is not held |
| `always` | Always active (no key needed) |

### Excludes

`Excludes = OtherToggle` turns the other toggle off whenever this bind activates. The excluded toggle is only cleared when it is on, and two binds excluding each other simply switch control to the last pressed key.

### Keybind HUD

Active binds are listed at the left side of the screen with a `keybinds` header. Rows are added and removed with short fades and slide into place. Toggle-mode names use the dim accent color, hold-mode names use the accent color, and binds with `Bind.ValueText` show an accent value pill.

```lua
Library.ShowToggleFrameInKeybinds = true
Library:SetKeybindMode("Active")
Library:SetKeybindTransparency(0)
```

| Setting | Description |
|---|---|
| `Library.ShowToggleFrameInKeybinds` | Set to `false` to hide the HUD |
| `Library:SetKeybindMode(Mode)` | `"Active"` (default) lists active binds, `"All"` lists every keyed bind, `"Toggled"` is accepted as an alias of `"Active"` |
| `Library:SetKeybindTransparency(Value)` | Master HUD transparency from `0` to `1` |
| `Library:RefreshKeybinds()` | Refreshes keypicker visuals and HUD state |
| `Library.KeybindFrame` | HUD root frame |
| `Library.KeybindRows` | Row states keyed by bind ID |

Set `Bind.ValueText` on a toggle or keypicker bind to display a live value in the HUD:

```lua
Toggles.AimbotToggle.Bind.ValueText = "Head"
```

---

## Dependency Boxes

Dependency boxes show or hide their children based on the value of other controls.

```lua
local ControlToggle = Card:AddToggle("ControlToggle", { Text = "Enable" })

local Depbox = Card:AddDependencyBox()
Depbox:AddSlider("SubSlider", { Text = "Sub Slider", Default = 50, Min = 0, Max = 100 })

local SubDepbox = Depbox:AddDependencyBox()
SubDepbox:AddLabel("Visible only when both conditions pass.")

Depbox:SetupDependencies({
    { Toggles.ControlToggle, true },
})

SubDepbox:SetupDependencies({
    { Toggles.ControlToggle, true },
    { Options.SubSlider, 100 },
})
```

Each `SetupDependencies` entry is `{ Control, ExpectedValue }`. The dependency box is visible only when every entry matches.

---

## Themes

Register the ThemeManager addon:

```lua
ThemeManager:SetLibrary(Library)
ThemeManager:SetFolder("Alacrity-test")
ThemeManager:LoadDefault()
```

### Built-in presets

| Name | Accent |
|---|---|
| `Default` | `Color3.fromRGB(173, 192, 255)` |
| `Purple` | `Color3.fromRGB(190, 164, 255)` |
| `Mint` | `Color3.fromRGB(122, 224, 181)` |
| `Orange` | `Color3.fromRGB(255, 171, 112)` |
| `Gray` | `Color3.fromRGB(210, 214, 224)` |

### Programmatic theme changes

```lua
Library:ApplyThemePreset(1)
Library:RefreshThemeSwatches()
```

`ApplyThemePreset` takes a 1-based index.

### Theme presets

Theme presets are defined in `Library.ThemePresets`:

```lua
Library.ThemePresets = {
    {
        Name       = "Default",
        Accent     = Color3.fromRGB(173, 192, 255),
        Main       = Color3.fromRGB(17, 17, 17),
        Background = Color3.fromRGB(31, 31, 35),
        Font       = Color3.fromRGB(221, 229, 255),
    },
}
```

Each preset defines:

| Key | Purpose |
|---|---|
| `Name` | Preset name |
| `Accent` | Highlight color |
| `Main` | Control background |
| `Background` | Window/panel background |
| `Font` | Primary text color |

Custom presets can be appended or inserted before the window is created:

```lua
table.insert(Library.ThemePresets, 1, {
    Name       = "Sunset",
    Accent     = Color3.fromRGB(255, 140, 90),
    Main       = Color3.fromRGB(22, 17, 15),
    Background = Color3.fromRGB(38, 28, 24),
    Font       = Color3.fromRGB(238, 228, 220),
})

Library.ThemePresetIndex = 1
Library:ApplyThemePreset(1, true)
```

---

## Loading Screen

The intro overlay is shown while the library loads and stays on screen until the first window has finished revealing. It uses the Velocity splash layout: dim overlay, logo at up to 28% viewport width / 42% viewport height, and an indeterminate progress bar.

```lua
Library.IntroEnabled = true
Library.IntroDuration = 0
Library.IntroLogoAspect = 17 / 14
```

| Field | Description |
|---|---|
| `IntroEnabled` | Set to `false` to skip the intro |
| `IntroDuration` | Optional minimum display time in seconds |
| `IntroLogoAspect` | Aspect ratio used for the intro logo |

---

## Popups

Adds a three-dot button to the right edge of the last control row in a card. For dropdowns and inputs the dots sit on that control's label row, leaving the selection box or text box unobstructed. Clicking it opens a floating panel underneath the dots; clicking outside closes it. The popup behaves like a card, so every control method is available on it.

```lua
local MiscTab = Window:AddTab("Misc")
local InterfaceSection = MiscTab:AddSection("Interface")
local WatermarkCard = InterfaceSection:AddLeftCard("Watermark")

local WatermarkToggle = WatermarkCard:AddToggle("WatermarkEnabled", {
    Text = "Watermark",
    Default = true,
    Callback = function(Value)
        Library:SetWatermarkVisibility(Value)
    end,
})

local WatermarkPopup = WatermarkCard:AddPopup("WatermarkPopup", 200)

WatermarkPopup:AddToggle("WatermarkFps", {
    Text = "FPS",
    Default = true,
    Callback = function(Value)
        Library:SetWatermarkOptions({ ShowFps = Value })
    end,
})

WatermarkPopup:AddToggle("WatermarkPing", {
    Text = "Ping",
    Default = true,
    Callback = function(Value)
        Library:SetWatermarkOptions({ ShowPing = Value })
    end,
})

WatermarkPopup:Open()
WatermarkPopup:Close()
WatermarkPopup:Toggle()
```

`Example.lua` shows the full set of seven watermark section toggles in this popup.

| Member | Description |
|---|---|
| `Card:AddPopup(Label, Width)` | Adds three dots at the end of the previous control row and returns the popup |
| `Popup:Open()` | Opens the popup |
| `Popup:Close()` | Closes the popup |
| `Popup:Toggle()` | Toggles the popup |
| `Popup:SetWidth(Width)` | Changes the popup width |
| `Popup:Resize()` | Recalculates the popup height from its children |
| `Popup.Frame` | Popup background frame |
| `Popup.Container` | Scrolling content container for controls |
| `Popup.Dots` | Three-dot button frame |
| `Popup.Blocker` | Full-screen input blocker shown while open |
| `Popup.ContentHeight` | Sum of visible child heights |
| `Popup.FullHeight` | Animated height, capped at 400 |
| `Popup.IsOpen` | Current open state |

The popup opens at the dots' left edge, 4 pixels below the row, animates its height with an out-cubic curve (speed 14 open, 16 close), and is capped at 400 pixels tall with vertical scrolling. While open it renders above the window and clicks inside it never reach the window beneath; dropdown lists and color pickers opened from inside it render above the popup. Clicking outside, clicking the dots again, hiding the row, or opening another popup closes it.

---

## Saving & Loading

Register the SaveManager addon:

```lua
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:SetFolder("Alacrity-test/test")
SaveManager:BuildConfigSection(ConfigTab)
SaveManager:LoadAutoloadConfig()
```

Manual saves:

```lua
Library:AttemptSave()
```

Keypickers are saved as `{ key = object.Value, mode = object.Mode }`, so binds survive save and load.

---

## Notifications

```lua
Library:Notify("Message", 3)
Library:Notify("Message", nil, 4590657391)
```

Notifications are positioned by `Library.NotifySide` (`"Left"` or `"Right"`). The second argument is the duration in seconds and the third is an optional sound ID.

---

## Watermark

The watermark is the Velocity multi-pill bar anchored to the top right. It shows the `velocity.cat` logo pill followed by user, map, ping, velocity, FPS, tick and time pills. The width animates as sections appear or change.

```lua
Library:SetWatermarkOptions({
    Enabled       = true,
    ShowFps       = true,
    ShowPing      = true,
    ShowTime      = true,
    ShowUser      = true,
    ShowMap       = true,
    ShowTick      = true,
    ShowVelocity  = true,
    User          = "developer",
    Map           = nil,
    Custom        = false,
    CustomText    = "",
})

Library:SetWatermarkVisibility(false)
Library:SetWatermark("My UI | 60 fps")
Library:SetWatermark(nil)
```

| Option | Description |
|---|---|
| `Enabled` | Shows or hides the whole watermark |
| `ShowFps` | Shows the smoothed frame rate in `fps` |
| `ShowPing` | Shows `Data Ping` from `Stats.Network` in `ms` |
| `ShowTime` | Shows local time as `HH:MM` |
| `ShowUser` | Shows `Library.WatermarkUser` |
| `ShowMap` | Shows `Library.WatermarkMap`, or `game.PlaceId` when unset |
| `ShowVelocity` | Shows horizontal speed in `u/s` while the character is alive |
| `ShowTick` | Accepted for compatibility; no tick pill is rendered because Roblox has no server tick source |
| `User` | Sets `Library.WatermarkUser` |
| `Map` | Sets `Library.WatermarkMap`; `false` or `""` hides the map pill |
| `Custom` / `CustomText` | Replaces the section pills with a single custom text pill |

`Library:SetWatermark(Text)` enables custom mode with the given text. `Library:SetWatermark(nil)` or `SetWatermark("")` turns custom mode off. `Library:SetWatermarkVisibility(Bool)` toggles the whole watermark. The frame is exposed as `Library.Watermark` and the custom label as `Library.WatermarkText`.

---

## Blur Module

The blur module adds a depth-of-field blur to the game behind a specific UI frame (NeverLose-style). Only the area covered by the frame is blurred; the rest of the screen is unaffected.

```lua
local BlurModule = Library:CreateBlurModule(Window.Inner)

Library:OnUnload(function()
    if BlurModule then
        BlurModule.Destroy()
    end
end)
```

### Options

```lua
Library.EnabledBlur = true
```

### Returned object

| Field | Description |
|---|---|
| `BlurModule.Part` | The invisible plane that drives the DoF |
| `BlurModule.DoF` | The `DepthOfFieldEffect` |
| `BlurModule.Frame` | The frame the blur follows |
| `BlurModule.Destroy()` | Cleans up all instances and connections |

### Notes

- Pass the **inner frame** (e.g. `Window.Inner`) rather than the outer holder to avoid blur spilling outside the visible window.
- The blur activates when `Library.Toggled` is `true` (i.e. when the UI is open).
- Multiple blur modules can coexist if you have multiple windows.

---

## Unloading

```lua
Library:OnUnload(function()
    print("Unloaded!")
    Library.Unloaded = true
end)
```

Call `Library:Unload()` to destroy the UI and disconnect all signals. `Library:DestroyAllBlurModules()` is invoked automatically.

---

## API Reference

### Library

| Method | Description |
|---|---|
| `Library:CreateWindow(Config)` | Creates the main window |
| `Library:Notify(Text, Duration, SoundId)` | Shows a notification |
| `Library:SetWatermark(Text)` | Sets custom watermark text |
| `Library:SetWatermarkOptions(Options)` | Merges watermark options |
| `Library:SetWatermarkVisibility(bool)` | Shows/hides the watermark |
| `Library:SetKeybindMode(Mode)` | Switches the keybind HUD filter |
| `Library:SetKeybindTransparency(Value)` | Sets keybind HUD transparency |
| `Library:RefreshKeybinds()` | Refreshes keybind visuals and HUD |
| `Library:Toggle()` | Toggles the window open/closed |
| `Library:AttemptSave()` | Triggers a save through SaveManager |
| `Library:ApplyThemePreset(Index)` | Applies a theme preset |
| `Library:RefreshThemeSwatches()` | Updates theme swatch indicators |
| `Library:CreateBlurModule(Frame)` | Creates a blur module |
| `Library:DestroyAllBlurModules()` | Destroys all blur modules |
| `Library:OnUnload(Callback)` | Registers an unload callback |
| `Library:Unload()` | Unloads the UI |

### Library fields

| Field | Type | Description |
|---|---|---|
| `Library.Toggled` | `boolean` | UI open/closed |
| `Library.ToggleKeybind` | `string` | Keybind to toggle UI |
| `Library.NotifySide` | `string` | Default notification side |
| `Library.ShowToggleFrameInKeybinds` | `boolean` | Show the keybind HUD |
| `Library.KeybindMode` | `string` | `"Active"`, `"All"` or `"Toggled"` |
| `Library.KeybindTransparency` | `number` | Keybind HUD transparency |
| `Library.KeybindFrame` | `Frame` | Keybind HUD root frame |
| `Library.KeybindRows` | `table` | Keybind HUD row states |
| `Library.Watermark` | `Frame` | Watermark root frame |
| `Library.WatermarkOptions` | `table` | Watermark options table |
| `Library.WatermarkUser` | `string` | Watermark user pill text |
| `Library.WatermarkMap` | `string` \| `false` | Watermark map pill text |
| `Library.IntroEnabled` | `boolean` | Show the loading screen |
| `Library.IntroDuration` | `number` | Minimum loading screen time |
| `Library.IntroLogoAspect` | `number` | Intro logo aspect ratio |
| `Library.FontSize` | `number` | Base font size |
| `Library.AccentColor` | `Color3` | Active accent color |
| `Library.MainColor` | `Color3` | Active main background |
| `Library.BackgroundColor` | `Color3` | Active window background |
| `Library.FontColor` | `Color3` | Active font color |
| `Library.OutlineColor` | `Color3` | Active outline color |

### Globals

The library exposes two global tables:

| Global | Type | Description |
|---|---|---|
| `Options` | `table` | Named controls keyed by their ID |
| `Toggles` | `table` | Alias for toggle controls keyed by their ID |

Both are accessible via `getgenv().Options` and `getgenv().Toggles`.
