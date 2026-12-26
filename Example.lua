local repo = "https://raw.githubusercontent.com/rtyuyuwyuw1/Velocity.cat-ui-library/refs/heads/main/"

local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

local Options = getgenv().Options
local Toggles = getgenv().Toggles

Library.ShowToggleFrameInKeybinds = true
Library.NotifySide = "Left"

local Window = Library:CreateWindow({
	AutoShow = true,
	Resizable = true,
	UnlockMouseWhileOpen = true,
	NotifySide = "Left",
	Size = UDim2.fromOffset(700, 450),
})

local BlurModule = Library:CreateBlurModule(Window.Inner)

local Tabs = {
	Combat = Window:AddTab("Combat"),
	Misc = Window:AddTab("Misc"),
	Config = Window:AddTab("Config"),
}

local AimbotSub = Tabs.Combat:AddSection("Aimbot")
local SilentSub = Tabs.Combat:AddSection("Silent")

local AimbotLeft = AimbotSub:AddLeftCard("Main")

local AimbotToggle = AimbotLeft:AddToggle("AimbotToggle", {
	Text = "Enable Aimbot",
	Tooltip = "Turns aimbot on/off",
	Default = false,
	Key = "E",
	Mode = "toggle",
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

local AimbotPopup = AimbotLeft:AddPopup("AimbotPopup", 200)

AimbotPopup:AddToggle("AimbotPopupCircle", {
	Text = "Show FOV Circle",
	Default = true,
})

AimbotPopup:AddSlider("AimbotPopupSmoothing", {
	Text = "Smoothing",
	Default = 5,
	Min = 1,
	Max = 20,
	Rounding = 1,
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
	Key = "Q",
	Mode = "hold on",
	Excludes = AimbotToggle,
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

local MiscSub = Tabs.Misc:AddSection("Interface")
local InterfaceLeft = MiscSub:AddLeftCard("Watermark")

local WatermarkToggle = InterfaceLeft:AddToggle("WatermarkEnabled", {
	Text = "Watermark",
	Default = true,
	Callback = function(Value)
		Library:SetWatermarkVisibility(Value)
	end,
})

local WatermarkPopup = InterfaceLeft:AddPopup("WatermarkPopup", 200)

local WatermarkSections = {
	{ "WatermarkFPS", "FPS", "ShowFps" },
	{ "WatermarkPing", "Ping", "ShowPing" },
	{ "WatermarkTime", "Time", "ShowTime" },
	{ "WatermarkUser", "User", "ShowUser" },
	{ "WatermarkMap", "Map", "ShowMap" },
	{ "WatermarkTick", "Tick Rate", "ShowTick" },
	{ "WatermarkVelocity", "Velocity", "ShowVelocity" },
}

for _, Entry in ipairs(WatermarkSections) do
	WatermarkPopup:AddToggle(Entry[1], {
		Text = Entry[2],
		Default = true,
		Callback = function(Value)
			Library:SetWatermarkOptions({ [Entry[3]] = Value })
		end,
	})
end

ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()

Library.ToggleKeybind = "Insert"

ThemeManager:SetFolder("Alacrity-test")
SaveManager:SetFolder("Alacrity-test/test")

SaveManager:BuildConfigSection(Tabs.Config)

ThemeManager:LoadDefault()
SaveManager:LoadAutoloadConfig()
