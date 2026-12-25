it's velocity.cat imgui in roblox luau

made by rty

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
    Size = UDim2.fromOffset(850, 500),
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
Library.CustomLogoURL = "https://alacrity.rip/assets/Alacrity.png"
Library.CustomLogoSize = Vector2.new(33, 33)
```

---

## Window

Creates the main UI window.

```lua
Library:CreateWindow({
    Title         = "Alacrity",     -- string
    Center        = true,           -- boolean, centers the window
    AutoShow      = true,           -- boolean, show on creation
    Resizable     = true,           -- boolean
    UnlockMouseWhileOpen = true,    -- boolean
    NotifySide    = "Left",         -- "Left" | "Right"
    TabPadding    = 8,              -- number
    MenuFadeTime  = 0.2,            -- number (seconds)
    Size          = UDim2.fromOffset(850, 500),
    Position      = UDim2.fromOffset(175, 50),
    MinSize       = Vector2.new(400, 300),
    MaxSize       = Vector2.new(1400, 1000),
    WireframeDrag = false,
})
```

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
    Icon = "crosshair",         -- optional icon name
    DefaultSection = "Main",    -- optional default section name
})
```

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
| `Callback` | `function(boolean)` | Called on value change |

The toggle object supports:

```lua
Toggles.MyToggle:SetValue(true)
Toggles.MyToggle:OnChanged(function()
    print(Toggles.MyToggle.Value)
end)
```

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
    Default     = 1,               -- index into Values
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

Key pickers attach to a label:

```lua
Card:AddLabel("Keybind"):AddKeyPicker("MyKey", {
    Default      = "MB2",
    Mode         = "Toggle",       -- "Toggle" | "Hold" | "Press"
    SyncToggleState = false,
    Text         = "Aimbot Toggle",
    NoUI         = false,
    Callback     = function(Value) end,
    ChangedCallback = function(NewKey, NewModifiers) end,
})
```

| Field | Type | Description |
|---|---|---|
| `Default` | `string` | Default key |
| `Mode` | `string` | Activation mode |
| `SyncToggleState` | `boolean` | Sync with parent toggle |
| `Modes` | `table` | Allowed modes |
| `NoUI` | `boolean` | Hide from keybind frame |
| `Text` | `string` | Description in keybind frame |

#### KeyPicker methods

```lua
Options.MyKey:SetValue({ "MB2", "Hold" })
Options.MyKey:GetState()
Options.MyKey:OnClick(function() end)
Options.MyKey:OnChanged(function() end)
```

Valid key names:

| Input | Name |
|---|---|
| Keyboard | `A`–`Z`, `0`–`9`, `F1`–`F12`, ... |
| Mouse left | `MB1` |
| Mouse right | `MB2` |
| Touch | `Touch` |
| None | `None` |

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
| `Default` | `Color3.fromRGB(163, 59, 67)` |
| `Velocity` | `Color3.fromRGB(173, 192, 255)` |
| `Purple` | `Color3.fromRGB(190, 164, 255)` |
| `Mint` | `Color3.fromRGB(122, 224, 181)` |
| `Orange` | `Color3.fromRGB(255, 171, 112)` |
| `Gray` | `Color3.fromRGB(210, 214, 224)` |

### Programmatic theme changes

```lua
Library:ApplyThemePreset(1)       -- 1-based index
Library:RefreshThemeSwatches()
```

### Theme presets

Theme presets are defined in `Library.ThemePresets`:

```lua
Library.ThemePresets = {
    {
        Name       = "Default",
        Accent     = Color3.fromRGB(163, 59, 67),
        Main       = Color3.fromRGB(17, 15, 16),
        Background = Color3.fromRGB(33, 28, 30),
        Font       = Color3.fromRGB(233, 224, 226),
    },
    -- ...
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

---

## Notifications

```lua
Library:Notify("Message", 3)                -- 3 seconds
Library:Notify("Message", nil, 4590657391)  -- optional sound ID
```

Notifications are positioned by `Library.NotifySide` (`"Left"` or `"Right"`).

---

## Watermark

```lua
Library:SetWatermarkVisibility(true)
Library:SetWatermark("My UI | 60 fps")
```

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
Library.EnabledBlur = true      -- enable or disable all blur modules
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
| `Library:SetWatermark(Text)` | Sets watermark text |
| `Library:SetWatermarkVisibility(bool)` | Shows/hides watermark |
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
| `Library.ShowToggleFrameInKeybinds` | `boolean` | Show toggle frame in keybinds |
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
