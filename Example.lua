local repo = "https://raw.githubusercontent.com/rtyuyuwyuw1/Alacrity-UI-Library/refs/heads/main/"

local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

local Options = getgenv().Options
local Toggles = getgenv().Toggles

Library.ShowToggleFrameInKeybinds = true
Library.NotifySide = "Left"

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

local BlurModule = Library:CreateBlurModule(Window.Holder)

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

Library.ToggleKeybind = "RightShift"

ThemeManager:SetFolder("Alacrity-test")
SaveManager:SetFolder("Alacrity-test/test")

SaveManager:BuildConfigSection(Tabs.Config)

ThemeManager:LoadDefault()
SaveManager:LoadAutoloadConfig()

Library:SetWatermarkVisibility(true)

local FrameTimer = tick()
local FrameCounter = 0
local FPS = 60
local GetPing = function()
	return math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
end
local CanDoPing = pcall(function() return GetPing() end)

local WatermarkConnection = game:GetService("RunService").RenderStepped:Connect(function()
	FrameCounter += 1
	if (tick() - FrameTimer) >= 1 then
		FPS = FrameCounter
		FrameTimer = tick()
		FrameCounter = 0
	end

	if CanDoPing then
		Library:SetWatermark(("Alacrity.rip | %d fps | %d ms"):format(math.floor(FPS), GetPing()))
	else
		Library:SetWatermark(("Alacrity.rip | %d fps"):format(math.floor(FPS)))
	end
end)

Library:OnUnload(function()
    if BlurModule then
        BlurModule.Destroy();
    end;
	WatermarkConnection:Disconnect()
	print("Unloaded!")
	Library.Unloaded = true
end)
