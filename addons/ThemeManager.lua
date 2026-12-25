local ThemeManager = {}
ThemeManager.Folder = 'AlacrityLibSettings'
ThemeManager.Library = nil
ThemeManager.DefaultTheme = 'Default'

function ThemeManager:BuildFolderTree()
	local Folder = self.Folder
	if type(Folder) ~= 'string' or Folder == '' then
		return
	end
	local Parts = {}
	for Part in string.gmatch(Folder, '[^/]+') do
		table.insert(Parts, Part)
		local Path = table.concat(Parts, '/')
		if not isfolder(Path) then
			makefolder(Path)
		end
	end
	local Settings = Folder .. '/settings'
	if not isfolder(Settings) then
		makefolder(Settings)
	end
end

function ThemeManager:SetFolder(folder)
	self.Folder = folder
	self:BuildFolderTree()
end

function ThemeManager:SetLibrary(lib)
	self.Library = lib
end

function ThemeManager:GetPresetIndex(name)
	local Presets = self.Library and self.Library.ThemePresets
	if not Presets or name == nil then
		return nil
	end
	for Idx, Preset in next, Presets do
		if Preset.Name == name then
			return Idx
		end
	end
	return nil
end

function ThemeManager:ApplyTheme(name)
	assert(self.Library, 'Must set ThemeManager.Library first!')
	local Idx = self:GetPresetIndex(name)
	if not Idx then
		return false
	end
	self.Library:ApplyThemePreset(Idx, true)
	return true
end

function ThemeManager:ThemeUpdate()
	assert(self.Library, 'Must set ThemeManager.Library first!')
	self.Library:ApplyThemePreset(self.Library.ThemePresetIndex or 1, true)
end

function ThemeManager:LoadDefault()
	assert(self.Library, 'Must set ThemeManager.Library first!')
	local Name = self.DefaultTheme or 'Default'
	if not self:ApplyTheme(Name) then
		self.Library:ApplyThemePreset(1, true)
	end
end

ThemeManager:BuildFolderTree()

getgenv().ThemeManager = ThemeManager
return ThemeManager
