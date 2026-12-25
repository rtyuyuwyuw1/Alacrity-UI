local httpService = game:GetService('HttpService')

local SaveManager = {}
SaveManager.Folder = 'AlacrityLibSettings'
SaveManager.Ignore = {}
SaveManager.Library = nil
SaveManager.Parser = {
	Toggle = {
		Save = function(idx, object)
			return { type = 'Toggle', idx = idx, value = object.Value }
		end,
		Load = function(idx, data)
			if Toggles[idx] then
				Toggles[idx]:SetValue(data.value)
			end
		end,
	},
	Slider = {
		Save = function(idx, object)
			return { type = 'Slider', idx = idx, value = tostring(object.Value) }
		end,
		Load = function(idx, data)
			if Options[idx] then
				Options[idx]:SetValue(data.value)
			end
		end,
	},
	Dropdown = {
		Save = function(idx, object)
			return { type = 'Dropdown', idx = idx, value = object.Value, multi = object.Multi }
		end,
		Load = function(idx, data)
			if Options[idx] then
				Options[idx]:SetValue(data.value)
			end
		end,
	},
	ColorPicker = {
		Save = function(idx, object)
			return { type = 'ColorPicker', idx = idx, value = object.Value:ToHex(), transparency = object.Transparency }
		end,
		Load = function(idx, data)
			if Options[idx] then
				local Color = Color3.fromHex(data.value)
				local Transparency = Options[idx].HasTransparency and data.transparency or 0
				Options[idx]:SetValueRGB(Color, Transparency)
			end
		end,
	},
	KeyPicker = {
		Save = function(idx, object)
			return { type = 'KeyPicker', idx = idx, mode = object.Mode, key = object.Value }
		end,
		Load = function(idx, data)
			if Options[idx] then
				Options[idx]:SetValue({ data.key, data.mode })
			end
		end,
	},
	Input = {
		Save = function(idx, object)
			return { type = 'Input', idx = idx, text = object.Value }
		end,
		Load = function(idx, data)
			if Options[idx] and type(data.text) == 'string' then
				Options[idx]:SetValue(data.text)
			end
		end,
	},
}

local Base64Alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'

local function Base64Encode(Data)
	local Out = {}
	local Length = #Data
	local Index = 1
	while Index <= Length do
		local A = string.byte(Data, Index) or 0
		local B = string.byte(Data, Index + 1)
		local C = string.byte(Data, Index + 2)
		local Value = A * 65536 + (B or 0) * 256 + (C or 0)
		local X1 = math.floor(Value / 262144) % 64
		local X2 = math.floor(Value / 4096) % 64
		local X3 = math.floor(Value / 64) % 64
		local X4 = Value % 64
		table.insert(Out, Base64Alphabet:sub(X1 + 1, X1 + 1))
		table.insert(Out, Base64Alphabet:sub(X2 + 1, X2 + 1))
		table.insert(Out, B and Base64Alphabet:sub(X3 + 1, X3 + 1) or '=')
		table.insert(Out, C and Base64Alphabet:sub(X4 + 1, X4 + 1) or '=')
		Index += 3
	end
	return table.concat(Out)
end

local function Base64Decode(Data)
	Data = string.gsub(Data, '[^' .. Base64Alphabet .. '=]', '')
	local Out = {}
	local Length = #Data
	local Index = 1
	while Index <= Length do
		local S1 = Data:sub(Index, Index)
		local S2 = Data:sub(Index + 1, Index + 1)
		local S3 = Data:sub(Index + 2, Index + 2)
		local S4 = Data:sub(Index + 3, Index + 3)
		local A = (Base64Alphabet:find(S1, 1, true) or 1) - 1
		local B = (Base64Alphabet:find(S2, 1, true) or 1) - 1
		local HasC = S3 ~= '' and S3 ~= '='
		local HasD = S4 ~= '' and S4 ~= '='
		local C = HasC and ((Base64Alphabet:find(S3, 1, true) or 1) - 1) or 0
		local D = HasD and ((Base64Alphabet:find(S4, 1, true) or 1) - 1) or 0
		local Value = A * 262144 + B * 4096 + C * 64 + D
		table.insert(Out, string.char(math.floor(Value / 65536) % 256))
		if HasC then
			table.insert(Out, string.char(math.floor(Value / 256) % 256))
		end
		if HasD then
			table.insert(Out, string.char(Value % 256))
		end
		Index += 4
	end
	return table.concat(Out)
end

local function Trim(Text)
	return (tostring(Text or ''):gsub('^%s+', ''):gsub('%s+$', ''))
end

local function CollectConfigs(Target, Ignored)
	local Configs = { objects = {} }
	for Idx, Toggle in next, Toggles do
		if not Ignored[Idx] then
			local Parser = SaveManager.Parser[Toggle.Type]
			if Parser then
				table.insert(Configs.objects, Parser.Save(Idx, Toggle))
			end
		end
	end
	for Idx, Option in next, Options do
		if not Ignored[Idx] then
			local Parser = SaveManager.Parser[Option.Type]
			if Parser then
				table.insert(Configs.objects, Parser.Save(Idx, Option))
			end
		end
	end
	return Configs
end

local function ApplyConfigs(Configs)
	if type(Configs) ~= 'table' or type(Configs.objects) ~= 'table' then
		return false
	end
	for _, Entry in next, Configs.objects do
		if type(Entry) == 'table' and type(Entry.type) == 'string' then
			local Parser = SaveManager.Parser[Entry.type]
			if Parser then
				task.spawn(function()
					Parser.Load(Entry.idx, Entry)
				end)
			end
		end
	end
	return true
end

local function ResolveDropdownDefault(Option)
	local Default = Option.Default
	if type(Default) == 'number' then
		local Value = Option.Values and Option.Values[Default]
		if Option.Multi and Value ~= nil then
			return { [Value] = true }
		end
		return Value
	elseif type(Default) == 'table' then
		if not Option.Multi then
			return Default
		end
		local Resolved = {}
		for Key, Value in next, Default do
			if type(Value) == 'boolean' then
				if Value and table.find(Option.Values or {}, Key) then
					Resolved[Key] = true
				end
			elseif table.find(Option.Values or {}, Value) then
				Resolved[Value] = true
			end
		end
		return Resolved
	end
	return Default
end

local function ResetAllDefaults()
	for _, Toggle in next, Toggles do
		if Toggle.SetValue and Toggle.Default ~= nil then
			Toggle:SetValue(Toggle.Default)
		end
	end
	for _, Option in next, Options do
		local OptionType = Option.Type
		if OptionType == 'Slider' or OptionType == 'Input' then
			if Option.SetValue and Option.Default ~= nil then
				Option:SetValue(Option.Default)
			end
		elseif OptionType == 'Dropdown' then
			local Value = ResolveDropdownDefault(Option)
			if Option.SetValue then
				if Value == nil and Option.AllowNull then
					Option:SetValue(nil)
				elseif Value ~= nil then
					Option:SetValue(Value)
				end
			end
		elseif OptionType == 'ColorPicker' then
			if Option.SetValueRGB and Option.Default ~= nil then
				local Transparency = Option.DefaultTransparency
				if Transparency == nil then
					Transparency = Option.HasTransparency and Option.Transparency or 0
				end
				Option:SetValueRGB(Option.Default, Transparency)
			end
		elseif OptionType == 'KeyPicker' then
			if Option.SetValue and Option.Default ~= nil and Option.DefaultMode ~= nil then
				Option:SetValue({ Option.Default, Option.DefaultMode })
			end
		end
	end
end

function SaveManager:SetIgnoreIndexes(list)
	for _, key in next, list do
		self.Ignore[key] = true
	end
end

function SaveManager:SetFolder(folder)
	self.Folder = folder
	self:BuildFolderTree()
end

function SaveManager:SetLibrary(library)
	self.Library = library
end

function SaveManager:BuildFolderTree()
	local Parts = {}
	local Folder = self.Folder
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

function SaveManager:GetConfigPath(name)
	return self.Folder .. '/settings/' .. tostring(name) .. '.json'
end

function SaveManager:SaveRaw(name, Configs)
	if type(name) ~= 'string' or name == '' or name:find('[/\\]') then
		return false, 'invalid config name'
	end
	local Success, Encoded = pcall(httpService.JSONEncode, httpService, Configs)
	if not Success or type(Encoded) ~= 'string' then
		return false, 'failed to encode data'
	end
	local Ok, Err = pcall(writefile, self:GetConfigPath(name), Encoded)
	if not Ok then
		return false, tostring(Err)
	end
	return true
end

function SaveManager:Save(name)
	if type(name) ~= 'string' or name == '' then
		return false, 'no config name'
	end
	return self:SaveRaw(name, CollectConfigs(nil, self.Ignore))
end

function SaveManager:Load(name)
	if type(name) ~= 'string' or name == '' then
		return false, 'no config name'
	end
	local Path = self:GetConfigPath(name)
	if not isfile(Path) then
		return false, 'invalid file'
	end
	local Ok, Content = pcall(readfile, Path)
	if not Ok then
		return false, 'read error'
	end
	local DecodedOk, Decoded = pcall(httpService.JSONDecode, httpService, Content)
	if not DecodedOk or type(Decoded) ~= 'table' then
		return false, 'decode error'
	end
	if not ApplyConfigs(Decoded) then
		return false, 'decode error'
	end
	return true
end

function SaveManager:Delete(name)
	if type(name) ~= 'string' or name == '' then
		return false
	end
	local Path = self:GetConfigPath(name)
	if not isfile(Path) then
		return false
	end
	local Ok = pcall(delfile, Path)
	return Ok
end

function SaveManager:DecodeShareCode(Text)
	Text = Trim(Text)
	if Text == '' then
		return nil
	end
	local Json = Text
	if Text:sub(1, 1) ~= '{' then
		local Ok, Decoded = pcall(Base64Decode, Text)
		if not Ok or Decoded == '' then
			return nil
		end
		Json = Decoded
	end
	local Ok, Data = pcall(httpService.JSONDecode, httpService, Json)
	if not Ok or type(Data) ~= 'table' or type(Data.objects) ~= 'table' then
		return nil
	end
	return Data
end

function SaveManager:EncodeShareCode(Configs, Name)
	local Payload = { name = Name, objects = Configs.objects }
	local Ok, Encoded = pcall(httpService.JSONEncode, httpService, Payload)
	if not Ok or type(Encoded) ~= 'string' then
		return nil
	end
	return Base64Encode(Encoded)
end

function SaveManager:ResetDefaults()
	ResetAllDefaults()
end

function SaveManager:IgnoreThemeSettings()
	self:SetIgnoreIndexes({
		'BackgroundColor', 'MainColor', 'AccentColor', 'OutlineColor', 'FontColor',
		'ThemeManager_ThemeList', 'ThemeManager_CustomThemeList', 'ThemeManager_CustomThemeName',
	})
end

function SaveManager:RefreshConfigList()
	local Settings = self.Folder .. '/settings'
	local List = {}
	local Ok, Files = pcall(listfiles, Settings)
	if Ok and type(Files) == 'table' then
		for _, File in ipairs(Files) do
			if File:sub(-5) == '.json' then
				local Pos = File:find('.json', 1, true)
				local Start = Pos
				local Char = File:sub(Pos, Pos)
				while Char ~= '/' and Char ~= '\\' and Char ~= '' do
					Pos -= 1
					Char = File:sub(Pos, Pos)
				end
				if (Char == '/' or Char == '\\') and Start > Pos + 1 then
					table.insert(List, File:sub(Pos + 1, Start - 1))
				end
			end
		end
	end
	table.sort(List)
	return List
end

function SaveManager:LoadAutoloadConfig()
	local Path = self.Folder .. '/settings/autoload.txt'
	if isfile(Path) then
		local Name = readfile(Path)
		local Success, Err = self:Load(Name)
		local Library = self.Library
		if not Success then
			if Library and not SILENT then
				Library:Notify('Failed to load autoload config: ' .. tostring(Err))
			end
			return
		end
		if Library and not SILENT then
			Library:Notify(string.format('Auto loaded config %q', Name))
		end
		if self.RefreshList then
			self:RefreshList()
		end
	end
end

function SaveManager:_BuildConfigPanel(Container)
	local Library = self.Library
	local Font = Library.Font
	local FontSize = Library.FontSize - 1
	local InputH = 24
	local RowH = 28
	local BtnH = 28
	local Gap = 8

	self.ConfigList = {}
	self.Rows = {}
	self.Selected = -1
	self.SearchBuf = ''
	self.ConfirmDelete = false
	self.ConfirmReset = false
	self.ConfirmTimer = 0

	local SearchOuter = Library:Create('Frame', {
		Name = 'ConfigSearch';
		BackgroundColor3 = Library.MainColor;
		BackgroundTransparency = Library.Transparency.Button;
		BorderSizePixel = 0;
		Position = UDim2.fromOffset(0, 0);
		Size = UDim2.new(1, 0, 0, InputH);
		ZIndex = 4;
		Parent = Container;
	})
	Library:AddCorner(SearchOuter, Library.Rounding.Control)
	Library:AddToRegistry(SearchOuter, { BackgroundColor3 = 'MainColor' })
	local SearchStroke = Library:AddStroke(SearchOuter, 'OutlineColor', 1, 1)

	local SearchBox = Library:Create('TextBox', {
		Name = 'Input';
		BackgroundTransparency = 1;
		BorderSizePixel = 0;
		Position = UDim2.fromOffset(8, 0);
		Size = UDim2.new(1, -16, 1, 0);
		Font = Font;
		TextSize = FontSize;
		Text = '';
		TextEditable = true;
		ClearTextOnFocus = false;
		MultiLine = false;
		ClipsDescendants = true;
		TextColor3 = Library.FontColor;
		TextTransparency = Library.Transparency.Dim;
		TextXAlignment = Enum.TextXAlignment.Left;
		TextYAlignment = Enum.TextYAlignment.Center;
		ZIndex = 6;
		Parent = SearchOuter;
	})
	Library:AddToRegistry(SearchBox, { TextColor3 = 'FontColor' })

	local SearchHint = Library:Create('TextLabel', {
		Name = 'Hint';
		BackgroundTransparency = 1;
		BorderSizePixel = 0;
		Position = UDim2.fromOffset(8, 0);
		Size = UDim2.new(1, -16, 1, 0);
		Font = Font;
		TextSize = FontSize;
		Text = 'search configs...';
		TextColor3 = Library.FontColor;
		TextTransparency = 1 - 100 / 255;
		TextXAlignment = Enum.TextXAlignment.Left;
		TextYAlignment = Enum.TextYAlignment.Center;
		ZIndex = 5;
		Parent = SearchOuter;
	})
	Library:RemoveFromRegistry(SearchHint)

	local SearchHovered = false
	local SearchFocused = false
	local SearchHoverAnim, SearchActiveAnim
	local function UpdateSearchVisual()
		local Hover = SearchHoverAnim.Value
		local Active = SearchActiveAnim.Value
		local Lift = math.max(Hover, Active)
		local Base = Library.MainColor
		local Background = Base:Lerp(Library:LightenColor(Base, 1.05), Hover)
		Background = Background:Lerp(Library:LightenColor(Base, 1.08), Active)
		SearchOuter.BackgroundColor3 = Background
		SearchStroke.Color = Library.AccentColor
		SearchStroke.Transparency = 1 - Active
		SearchBox.TextTransparency = Library.Transparency.Dim + (Library.Transparency.Text - Library.Transparency.Dim) * Lift
		SearchHint.Visible = (self.SearchBuf == '' and not SearchFocused)
	end
	SearchHoverAnim = Library:CreateAnimation(12, 0, UpdateSearchVisual)
	SearchActiveAnim = Library:CreateAnimation(12, 0, UpdateSearchVisual)

	local ListFrame = Library:Create('Frame', {
		Name = 'ConfigList';
		BackgroundColor3 = Library.MainColor;
		BackgroundTransparency = Library.Transparency.Card;
		BorderSizePixel = 0;
		Position = UDim2.fromOffset(0, InputH + Gap);
		Size = UDim2.new(1, 0, 1, -(InputH + Gap + BtnH + Gap));
		ClipsDescendants = true;
		ZIndex = 3;
		Parent = Container;
	})
	Library:AddCorner(ListFrame, Library.Rounding.Card)
	Library:AddToRegistry(ListFrame, { BackgroundColor3 = 'MainColor' })

	local ListScroll = Library:Create('ScrollingFrame', {
		Name = 'Scroll';
		BackgroundTransparency = 1;
		BorderSizePixel = 0;
		Position = UDim2.fromOffset(10, 10);
		Size = UDim2.new(1, -20, 1, -20);
		CanvasSize = UDim2.new(0, 0, 0, 0);
		ScrollingDirection = Enum.ScrollingDirection.Y;
		ScrollBarThickness = 6;
		ScrollBarImageColor3 = Library.AccentColor;
		TopImage = '';
		BottomImage = '';
		ZIndex = 4;
		Parent = ListFrame;
	})
	Library:AddToRegistry(ListScroll, { ScrollBarImageColor3 = 'AccentColor' })
	Library:Create('UIListLayout', {
		Name = 'Layout';
		FillDirection = Enum.FillDirection.Vertical;
		SortOrder = Enum.SortOrder.LayoutOrder;
		HorizontalAlignment = Enum.HorizontalAlignment.Left;
		Padding = UDim.new(0, 0);
		Parent = ListScroll;
	})

	local EmptyRow = Library:Create('Frame', {
		Name = 'EmptyRow';
		BackgroundTransparency = 1;
		BorderSizePixel = 0;
		Size = UDim2.new(1, 0, 0, RowH);
		LayoutOrder = 0;
		Visible = false;
		ZIndex = 5;
		Parent = ListScroll;
	})
	local EmptyLabel = Library:Create('TextLabel', {
		Name = 'EmptyLabel';
		BackgroundTransparency = 1;
		BorderSizePixel = 0;
		Position = UDim2.fromOffset(10, 6);
		Size = UDim2.new(1, -20, 0, 17);
		Font = Font;
		TextSize = FontSize;
		Text = 'no configs found';
		TextColor3 = Library.FontColor;
		TextTransparency = Library.Transparency.Dim;
		TextXAlignment = Enum.TextXAlignment.Left;
		TextYAlignment = Enum.TextYAlignment.Top;
		ZIndex = 5;
		Parent = EmptyRow;
	})
	Library:AddToRegistry(EmptyLabel, { TextColor3 = 'FontColor' })

	local function CreateRow(Name)
		local Frame = Library:Create('Frame', {
			Name = 'ConfigRow';
			BackgroundTransparency = 1;
			BorderSizePixel = 0;
			Size = UDim2.new(1, 0, 0, RowH);
			ZIndex = 5;
			Parent = ListScroll;
		})
		local HoverBg = Library:Create('Frame', {
			Name = 'Hover';
			BackgroundColor3 = Library.BackgroundColor;
			BackgroundTransparency = 1;
			BorderSizePixel = 0;
			Size = UDim2.fromScale(1, 1);
			ZIndex = 5;
			Parent = Frame;
		})
		Library:AddCorner(HoverBg, 6)
		Library:AddToRegistry(HoverBg, { BackgroundColor3 = 'BackgroundColor' })
		local SelBg = Library:Create('Frame', {
			Name = 'Selected';
			BackgroundColor3 = Library.AccentColor;
			BackgroundTransparency = 1;
			BorderSizePixel = 0;
			Size = UDim2.fromScale(1, 1);
			ZIndex = 6;
			Parent = Frame;
		})
		Library:AddCorner(SelBg, 6)
		Library:AddToRegistry(SelBg, { BackgroundColor3 = 'AccentColor' })
		local Label = Library:Create('TextLabel', {
			Name = 'Label';
			BackgroundTransparency = 1;
			BorderSizePixel = 0;
			Position = UDim2.fromOffset(10, 0);
			Size = UDim2.new(1, -14, 1, 0);
			Font = Font;
			TextSize = FontSize;
			Text = Name;
			TextColor3 = Library.FontColor;
			TextTransparency = Library.Transparency.Dim;
			TextXAlignment = Enum.TextXAlignment.Left;
			TextYAlignment = Enum.TextYAlignment.Center;
			TextTruncate = Enum.TextTruncate.AtEnd;
			ZIndex = 7;
			Parent = Frame;
		})
		Library:AddToRegistry(Label, { TextColor3 = 'FontColor' })

		local Row = {
			Name = Name;
			Frame = Frame;
			Label = Label;
			HoverBg = HoverBg;
			SelBg = SelBg;
			Hovered = false;
			Selected = false;
			Alive = true;
			Index = 0;
		}
		local function Update()
			if not Row.Alive then
				return
			end
			local Hover = Row.HoverAnim.Value
			local Sel = Row.SelAnim.Value
			if Row.Selected then
				HoverBg.BackgroundTransparency = 1
				SelBg.BackgroundTransparency = 1 - (70 / 255) * Sel
				Label.TextColor3 = Library.FontColor:Lerp(Library.AccentColor, Sel)
				Label.TextTransparency = Library.Transparency.Dim + (Library.Transparency.Text - Library.Transparency.Dim) * Sel
			else
				HoverBg.BackgroundTransparency = 1 - (255 / 255 * 0.5) * Hover
				SelBg.BackgroundTransparency = 1 - (70 / 255) * Sel
				Label.TextColor3 = Library.FontColor
				Label.TextTransparency = Library.Transparency.Dim + (Library.Transparency.Text - Library.Transparency.Dim) * Hover
			end
		end
		Row.Update = Update
		Row.HoverAnim = Library:CreateAnimation(14, 0, Update)
		Row.SelAnim = Library:CreateAnimation(10, 0, Update)

		Frame.MouseEnter:Connect(function()
			Row.Hovered = true
			Row.HoverAnim.Target = 1
		end)
		Frame.MouseLeave:Connect(function()
			Row.Hovered = false
			Row.HoverAnim.Target = 0
		end)
		Frame.InputBegan:Connect(function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
				self:_SelectRow(Row)
			end
		end)
		Update()
		return Row
	end

	local function SetConfirmLabels()
		self.Buttons.Reset:SetText(self.ConfirmReset and 'confirm' or 'reset')
		self.Buttons.Delete:SetText(self.ConfirmDelete and 'confirm' or 'delete')
	end

	local function CreateConfigButton(Text, Order, OnClick)
		local Frame = Library:Create('Frame', {
			Name = 'Config' .. Order;
			BackgroundColor3 = Library.MainColor;
			BackgroundTransparency = Library.Transparency.Button;
			BorderSizePixel = 0;
			AnchorPoint = Vector2.new(0, 1);
			Position = UDim2.new((Order - 1) / 5, (Order - 1) * Gap / 5, 1, 0);
			Size = UDim2.new(1 / 5, -4 * Gap / 5, 0, BtnH);
			ZIndex = 6;
			Parent = Container;
		})
		Library:AddCorner(Frame, Library.Rounding.Button)
		Library:AddToRegistry(Frame, { BackgroundColor3 = 'MainColor' })
		local Label = Library:Create('TextLabel', {
			Name = 'Label';
			BackgroundTransparency = 1;
			BorderSizePixel = 0;
			Size = UDim2.fromScale(1, 1);
			Font = Font;
			TextSize = FontSize;
			Text = Text;
			TextColor3 = Library.FontColor;
			TextTransparency = Library.Transparency.Dim;
			TextXAlignment = Enum.TextXAlignment.Center;
			TextYAlignment = Enum.TextYAlignment.Center;
			TextTruncate = Enum.TextTruncate.AtEnd;
			ZIndex = 7;
			Parent = Frame;
		})
		Library:AddToRegistry(Label, { TextColor3 = 'FontColor' })

		local Button = { Frame = Frame, Label = Label, Hovered = false, Held = false }
		local function UpdateButton()
			local Hover = Button.HoverAnim.Value
			local Active = Button.ActiveAnim.Value
			local Alpha = 82 + (120 - 82) * Hover
			Alpha = Alpha + (255 - Alpha) * Active
			Frame.BackgroundColor3 = Library.MainColor:Lerp(Library.AccentColor, Active)
			Frame.BackgroundTransparency = 1 - Alpha / 255
			Label.TextColor3 = Library.FontColor
			Label.TextTransparency = Library.Transparency.Dim + (Library.Transparency.Text - Library.Transparency.Dim) * Hover
		end
		Button.Update = UpdateButton
		Button.HoverAnim = Library:CreateAnimation(12, 0, UpdateButton)
		Button.ActiveAnim = Library:CreateAnimation(15, 0, UpdateButton)
		function Button:SetText(NewText)
			Label.Text = NewText
		end

		Frame.MouseEnter:Connect(function()
			Button.Hovered = true
			Button.HoverAnim.Target = 1
		end)
		Frame.MouseLeave:Connect(function()
			Button.Hovered = false
			Button.HoverAnim.Target = 0
			if Button.Held then
				Button.Held = false
				Button.ActiveAnim.Target = 0
			end
		end)
		Frame.InputBegan:Connect(function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
				Button.Held = true
				Button.ActiveAnim.Target = 1
				OnClick()
			end
		end)
		Frame.InputEnded:Connect(function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
				Button.Held = false
				Button.ActiveAnim.Target = 0
			end
		end)
		UpdateButton()
		return Button
	end

	local this = self
	self.Buttons = {
		Save = CreateConfigButton('save', 1, function()
			local Name = this:GetSelectedName() or this.SearchBuf
			if Name ~= '' then
				if this:Save(Name) then
					this:RefreshList()
				end
			end
		end);
		Reset = CreateConfigButton('reset', 2, function()
			if this.ConfirmReset then
				this:ResetDefaults()
				this.ConfirmReset = false
				this.ConfirmDelete = false
				this.ConfirmTimer = 0
				SetConfirmLabels()
			else
				this.ConfirmReset = true
				this.ConfirmDelete = false
				this.ConfirmTimer = 0
				SetConfirmLabels()
			end
		end);
		Delete = CreateConfigButton('delete', 3, function()
			local HasSelection = this.Selected >= 1 and this.Selected <= #this.ConfigList
			if this.ConfirmDelete then
				if HasSelection then
					this:Delete(this.ConfigList[this.Selected])
					this.Selected = -1
					this:RefreshList()
				end
				this.ConfirmDelete = false
				this.ConfirmTimer = 0
				SetConfirmLabels()
			elseif HasSelection then
				this.ConfirmDelete = true
				this.ConfirmReset = false
				this.ConfirmTimer = 0
				SetConfirmLabels()
			end
		end);
		Import = CreateConfigButton('import', 4, function()
			local Clip = ''
			if type(getclipboard) == 'function' then
				local Ok, Result = pcall(getclipboard)
				if Ok and type(Result) == 'string' then
					Clip = Result
				end
			end
			if Trim(Clip) ~= '' then
				local Data = this:DecodeShareCode(Clip)
				if Data then
					ApplyConfigs(Data)
					local Name = type(Data.name) == 'string' and Trim(Data.name) ~= '' and Data.name or nil
					if not Name then
						local Date = os.date('%Y%m%d_%H%M%S')
						Name = 'import_' .. tostring(Date)
					end
					if this:SaveRaw(Name, { objects = Data.objects }) then
						this:RefreshList()
					end
				end
			end
		end);
		Export = CreateConfigButton('export', 5, function()
			local Name = this:GetSelectedName() or this.SearchBuf
			if Name ~= '' then
				local Path = this:GetConfigPath(Name)
				if isfile(Path) then
					local Ok, Content = pcall(readfile, Path)
					if Ok and type(Content) == 'string' and Content ~= '' then
						local DecodeOk, Data = pcall(httpService.JSONDecode, httpService, Content)
						if DecodeOk and type(Data) == 'table' and type(Data.objects) == 'table' then
							local Code = this:EncodeShareCode(Data, Name)
							if Code and type(setclipboard) == 'function' then
								pcall(setclipboard, Code)
							end
						end
					end
				end
			end
		end);
	}

	SearchOuter.InputBegan:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			SearchBox:CaptureFocus()
		end
	end)
	SearchOuter.MouseEnter:Connect(function()
		SearchHovered = true
		SearchHoverAnim.Target = 1
	end)
	SearchOuter.MouseLeave:Connect(function()
		SearchHovered = false
		SearchHoverAnim.Target = 0
	end)
	SearchBox.Focused:Connect(function()
		SearchFocused = true
		SearchActiveAnim.Target = 1
	end)
	SearchBox.FocusLost:Connect(function()
		SearchFocused = false
		SearchActiveAnim.Target = 0
	end)
	SearchBox:GetPropertyChangedSignal('Text'):Connect(function()
		local Text = SearchBox.Text or ''
		if #Text > 64 then
			Text = Text:sub(1, 64)
			SearchBox.Text = Text
			return
		end
		this.SearchBuf = Text
		UpdateSearchVisual()
		if this.RefreshRows then
			this:RefreshRows()
		end
	end)
	UpdateSearchVisual()

	Library:CreateTicker(function(_, Delta)
		if this.ConfirmDelete or this.ConfirmReset then
			this.ConfirmTimer += Delta or 0
			if this.ConfirmTimer > 3 then
				this.ConfirmDelete = false
				this.ConfirmReset = false
				this.ConfirmTimer = 0
				SetConfirmLabels()
			end
		end
	end)

	self.Panel = {
		Container = Container;
		SearchOuter = SearchOuter;
		SearchBox = SearchBox;
		SearchHint = SearchHint;
		ListFrame = ListFrame;
		ListScroll = ListScroll;
		EmptyRow = EmptyRow;
		EmptyLabel = EmptyLabel;
	}
	self._CreateRow = CreateRow
	self.Rows = {}
	self:RefreshList()
	SetConfirmLabels()
	return self.Panel
end

function SaveManager:GetSelectedName()
	if self.Selected and self.Selected >= 1 and self.Selected <= #(self.ConfigList or {}) then
		return self.ConfigList[self.Selected]
	end
	return nil
end

function SaveManager:RefreshRows()
	if not self.Panel then
		return
	end
	local Search = string.lower(self.SearchBuf or '')
	local VisibleOrder = 0
	local VisibleCount = 0
	for Index, Name in ipairs(self.ConfigList) do
		local Row = self.Rows[Name]
		if Row then
			Row.Index = Index
			local Matches = (Search == '') or (string.find(string.lower(Name), Search, 1, true) ~= nil)
			Row.Frame.Visible = Matches
			if Matches then
				VisibleOrder += 1
				Row.Frame.LayoutOrder = VisibleOrder
				VisibleCount += 1
			end
			local Selected = (Index == self.Selected)
			if Row.Selected ~= Selected then
				Row.Selected = Selected
				Row.SelAnim.Target = Selected and 1 or 0
			end
			Row.Update()
		end
	end
	local EmptyRow = self.Panel.EmptyRow
	EmptyRow.Visible = (VisibleCount == 0)
	if VisibleCount == 0 then
		self.Panel.EmptyLabel.Text = (#self.ConfigList == 0) and 'no configs found' or 'no matches'
	end
	self.Panel.ListScroll.CanvasSize = UDim2.fromOffset(0, math.max(VisibleCount, 1) * 28)
end

function SaveManager:RefreshList()
	if not self.Panel then
		return
	end
	self.ConfigList = self:RefreshConfigList()
	if self.Selected > #self.ConfigList then
		self.Selected = -1
	end
	local Present = {}
	for _, Name in ipairs(self.ConfigList) do
		Present[Name] = true
	end
	for Name, Row in pairs(self.Rows) do
		if not Present[Name] then
			Row.Alive = false
			if Row.Frame and Row.Frame.Parent then
				Row.Frame:Destroy()
			end
			self.Rows[Name] = nil
		end
	end
	for _, Name in ipairs(self.ConfigList) do
		if not self.Rows[Name] then
			self.Rows[Name] = self._CreateRow(Name)
		end
	end
	self:RefreshRows()
end

function SaveManager:_SelectRow(Row)
	if not Row or not Row.Alive then
		return
	end
	self.Selected = Row.Index
	self.ConfirmDelete = false
	self.ConfirmReset = false
	self.ConfirmTimer = 0
	self.Buttons.Reset:SetText('reset')
	self.Buttons.Delete:SetText('delete')
	for _, Other in pairs(self.Rows) do
		local Selected = (Other.Index == self.Selected)
		if Other.Selected ~= Selected then
			Other.Selected = Selected
			Other.SelAnim.Target = Selected and 1 or 0
		end
		Other.Update()
	end
	self:Load(Row.Name)
end

function SaveManager:BuildConfigSection(tab)
	assert(self.Library, 'Must set SaveManager.Library')
	local Container
	if tab.AddPanel then
		local Panel = tab:AddPanel()
		Container = Panel.Container
	elseif tab.Container then
		Container = tab.Container
	else
		Container = tab
	end
	return self:_BuildConfigPanel(Container)
end

function SaveManager:BuildConfigSectionTab(configTab)
	assert(self.Library, 'Must set SaveManager.Library')
	if configTab.AddPanel then
		return self:BuildConfigSection(configTab)
	end
	return self:_BuildConfigPanel(configTab.Container or configTab)
end

SaveManager:BuildFolderTree()

getgenv().SaveManager = SaveManager
return SaveManager
