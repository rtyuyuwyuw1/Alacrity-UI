local repo = "https://raw.githubusercontent.com/rtyuyuwyuw1/Velocity.cat-ui-library/refs/heads/main/"

local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

local Options = getgenv().Options
local Toggles = getgenv().Toggles

Library.ShowToggleFrameInKeybinds = true
Library.NotifySide = "Left"

--[[
Library.CustomLogoURL = "https://alacrity.rip/assets/Alacrity.png"
Library.CustomLogoSize = Vector2.new(33, 33)

table.insert(Library.ThemePresets, 1, {
    Name = 'Alacrity';
    Accent = Color3.fromRGB(163, 59, 67);
    Main = Color3.fromRGB(17, 15, 16);
    Background = Color3.fromRGB(33, 28, 30);
    Font = Color3.fromRGB(233, 224, 226);
})

Library.ThemePresetIndex = 1
Library:ApplyThemePreset(1, true)
]]

local Window = Library:CreateWindow({
	Title = "Alacrity",
	Center = true,
	AutoShow = true,
	Resizable = true,
	UnlockMouseWhileOpen = true,
	NotifySide = "Left",
	TabPadding = 8,
	MenuFadeTime = 0.2,
	Size = UDim2.fromOffset(700, 450),
})

local BlurModule = Library:CreateBlurModule(Window.Inner)

local Tabs = {
	Combat = Window:AddTab("Combat"),
	Config = Window:AddTab("Config"),
}

local AimbotSub = Tabs.Combat:AddSection("Aimbot")
local SilentSub = Tabs.Combat:AddSection("Silent")

local AimbotLeft = AimbotSub:AddLeftCard("Main")

AimbotLeft:AddToggle("AimbotToggle", {
	Text = "Enable Aimbot",
	Tooltip = "Turns aimbot on/off",
	Default = false,
	Callback = function(Value)
		print("[cb] Aimbot:", Value)
	end,
})

AimbotLeft:AddSlider("AimbotFOV", {
	Text = "FOV",
	Default = 120,
	Min = 10,
	Max = 360,
	Rounding = 0,
	Callback = function(Value)
		print("[cb] FOV:", Value)
	end,
})

AimbotLeft:AddDropdown("AimbotPart", {
	Text = "Target Part",
	Values = { "Head", "Torso", "Nearest" },
	Default = 1,
	Multi = false,
	Callback = function(Value)
		print("[cb] Target Part:", Value)
	end,
})

AimbotLeft:AddLabel("Keybind"):AddKeyPicker("AimbotKey", {
	Default = "MB2",
	SyncToggleState = false,
	Mode = "Toggle",
	Text = "Aimbot Toggle Key",
})

local AimbotRight = AimbotSub:AddRightCard("Extras")

AimbotRight:AddLabel("FOV Circle"):AddColorPicker("AimbotFOVColor", {
	Default = Color3.fromRGB(255, 60, 60),
	Title = "FOV Circle Color",
	Transparency = 0.5,
	Callback = function(Value, Transparency)
		print("[cb] FOV Color:", Value, "| Transparency:", Transparency)
	end,
})

AimbotRight:AddToggle("AimbotFOVVisible", {
	Text = "Show FOV Circle",
	Default = true,
})

local SilentLeft = SilentSub:AddLeftCard("Main")

SilentLeft:AddToggle("SilentToggle", {
	Text = "Enable Silent Aim",
	Default = false,
})

SilentLeft:AddSlider("SilentChance", {
	Text = "Hit Chance (%)",
	Default = 100,
	Min = 0,
	Max = 100,
	Rounding = 0,
})

SilentLeft:AddDropdown("SilentMethod", {
	Text = "Method",
	Values = { "Mouse", "Camera" },
	Default = 1,
	Multi = false,
})

local SilentRight = SilentSub:AddRightCard("Filters")

SilentRight:AddDropdown("SilentTarget", {
	SpecialType = "Player",
	ExcludeLocalPlayer = true,
	Text = "Ignore Players",
	Multi = true,
})

ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()

Library.ToggleKeybind = "Insert"

ThemeManager:SetFolder("Alacrity-test")
SaveManager:SetFolder("Alacrity-test/test")

SaveManager:BuildConfigSection(Tabs.Config)

ThemeManager:LoadDefault()
SaveManager:LoadAutoloadConfig()
