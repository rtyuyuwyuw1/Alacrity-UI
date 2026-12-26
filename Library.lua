local InputService = game:GetService('UserInputService');
local TextService = game:GetService('TextService');
local CoreGui = game:GetService('CoreGui');
local Teams = game:GetService('Teams');
local Players = game:GetService('Players');
local RunService = game:GetService('RunService')
local TweenService = game:GetService('TweenService');
local Lighting = game:GetService('Lighting');
local RenderStepped = RunService.RenderStepped;
local LocalPlayer = Players.LocalPlayer;
local Mouse = LocalPlayer:GetMouse();

local ProtectGui = protectgui or (syn and syn.protect_gui) or (function() end);

local ScreenGui = Instance.new('ScreenGui');
ProtectGui(ScreenGui);
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global;
ScreenGui.Parent = CoreGui;

local Toggles = {};
local Options = {};

getgenv().Toggles = Toggles;
getgenv().Options = Options;

local Library = {
    Registry = {};
    RegistryMap = {};

    HudRegistry = {};

    FontColor = Color3.fromRGB(221, 229, 255);
    MainColor = Color3.fromRGB(17, 17, 17);
    BackgroundColor = Color3.fromRGB(31, 31, 35);

    AccentColor = Color3.fromRGB(173, 192, 255);
    OutlineColor = Color3.fromRGB(33, 35, 41);
    RiskColor = Color3.fromRGB(255, 50, 50),

    Black = Color3.new(0, 0, 0);

    Font = Enum.Font.Gotham,
    FontSize = 15,

    Transparency = {
        Window = 1 - 175 / 255,
        Card = 1 - 82 / 255,
        CardHover = 1 - 120 / 255,
        Elevated = 1 - 118 / 255,
        Button = 1 - 82 / 255,
        ButtonHover = 1 - 120 / 255,
        Track = 1 - 160 / 255,
        Popup = 1 - 170 / 255,
        Text = 1 - 235 / 255,
        Dim = 1 - 82 / 255,
        Separator = 1 - 30 / 255,
        AccentTint = 1 - 38 / 255,
        Selected = 1 - 42 / 255,
        HitTint = 1 - 90 / 255,
    };

    Rounding = {
        Window = 12,
        Card = 10,
        Button = 8,
        Control = 6,
        Checkbox = 4,
        Popup = 8,
        Small = 4,
        Combo = 4,
        Keybind = 4,
        Swatch = 4,
    };

    ThemePresetIndex = 1;
    ThemeSwatches = {};
    Animations = {};

    OpenedFrames = {};
    DependencyBoxes = {};

    Signals = {};
    ScreenGui = ScreenGui;

    Toggled = false;

    WireframeDrag = false;
    Windows = {};
    Popups = {};
    ActivePopup = nil;
    IntroDuration = 0;
    IntroEnabled = true;
    IntroLogoAspect = 17 / 14;

    KeybindMode = 'Active';

    NotifyConfig = {
        Alignment = 'Left';
        BarSide   = 'Left';
        PositionX = 0;
        PositionY = 40;
        Transparency = 0;
    };
    KeybindTransparency = 0;

    WatermarkOptions = {
        Enabled = true;
        ShowFps = true;
        ShowPing = true;
        ShowTime = true;
        ShowUser = true;
        ShowMap = true;
        ShowTick = true;
        ShowVelocity = true;
        Custom = false;
        CustomText = '';
    };
    WatermarkUser = 'developer';
    WatermarkName = 'velocity.cat';
    WatermarkMap = nil;
};

Library.EnabledBlur = true;
Library.BlurParts = {};
Library.BlurModules = {};

Library.GetCalculatePosition = function(planePos, planeNormal, rayOrigin, rayDirection)
    local n = planeNormal;
    local d = rayDirection;
    local v = rayOrigin - planePos;
    local num = (n.X * v.X) + (n.Y * v.Y) + (n.Z * v.Z);
    local den = (n.X * d.X) + (n.Y * d.Y) + (n.Z * d.Z);
    local a = -num / den;
    return rayOrigin + (a * rayDirection);
end;

function Library:CreateBlurModule(Frame, Signal)
    if not Library.EnabledBlur then
        return nil;
    end;

    local Camera = workspace.CurrentCamera;
    if not Camera then
        return nil;
    end;

    local Module = {
        Frame = Frame;
        Signal = Signal;
        Part = nil;
        BlockMesh = nil;
        DoF = nil;
        Connections = {};
        Running = true;
    };

    local function EnsureInstances()
        if not Module.Part or not Module.Part.Parent then
            if Module.Part then
                pcall(function() Module.Part:Destroy() end);
            end;
            local Part = Instance.new('Part');
            local BlockMesh = Instance.new('BlockMesh');
            BlockMesh.Parent = Part;
            Part.Material = Enum.Material.Glass;
            Part.Transparency = 1;
            Part.Reflectance = 1;
            Part.CastShadow = false;
            Part.Anchored = true;
            Part.CanCollide = false;
            Part.CanQuery = false;
            Part.Size = Vector3.new(1, 1, 1) * 0.01;
            Part.Color = Color3.fromRGB(0, 0, 0);
            Part.Parent = Camera;
            Module.Part = Part;
            Module.BlockMesh = BlockMesh;
        end;

        if not Module.DoF or not Module.DoF.Parent then
            if Module.DoF then
                pcall(function() Module.DoF:Destroy() end);
            end;
            local DoF = Instance.new('DepthOfFieldEffect');
            DoF.Enabled = true;
            DoF.FarIntensity = 0;
            DoF.FocusDistance = 0;
            DoF.InFocusRadius = 1000;
            DoF.NearIntensity = 0;
            DoF.Parent = Lighting;
            Module.DoF = DoF;
        end;

        if workspace.CurrentCamera and workspace.CurrentCamera ~= Camera then
            Camera = workspace.CurrentCamera;
            if Module.Part then
                Module.Part.Parent = Camera;
            end;
        end;
    end;

    local function UpdateFunction()
        if not Module.Running then
            return;
        end;

        EnsureInstances();

        local Active = Library.Toggled;

        if Active then
            Module.DoF.Enabled = true;
            Module.DoF.NearIntensity = 1;
            Module.DoF.FarIntensity = 0;
            Module.DoF.FocusDistance = 0;
            Module.DoF.InFocusRadius = 1000;
            Module.Part.Transparency = 0.97;
            Module.Part.Size = Vector3.new(1, 1, 1) * 0.01;
            if Module.Part.Parent ~= Camera then
                Module.Part.Parent = Camera;
            end;
        else
            Module.DoF.NearIntensity = 0;
            Module.Part.Transparency = 1;
            Module.Part.Size = Vector3.zero;
            Module.Part.Parent = nil;
            return;
        end;

        if not Frame or not Frame.Parent then return end;

        local corner0 = Frame.AbsolutePosition;
        local corner1 = corner0 + Frame.AbsoluteSize;

        local ray0 = Camera:ScreenPointToRay(corner0.X, corner0.Y, 1);
        local ray1 = Camera:ScreenPointToRay(corner1.X, corner1.Y, 1);

        local planeOrigin = Camera.CFrame.Position + Camera.CFrame.LookVector * (0.05 - Camera.NearPlaneZ);
        local planeNormal = Camera.CFrame.LookVector;

        local pos0 = Library.GetCalculatePosition(planeOrigin, planeNormal, ray0.Origin, ray0.Direction);
        local pos1 = Library.GetCalculatePosition(planeOrigin, planeNormal, ray1.Origin, ray1.Direction);

        pos0 = Camera.CFrame:PointToObjectSpace(pos0);
        pos1 = Camera.CFrame:PointToObjectSpace(pos1);

        local size   = pos1 - pos0;
        local center = (pos0 + pos1) / 2;

        Module.BlockMesh.Offset = center;
        Module.BlockMesh.Scale  = size / 0.0101;
        Module.Part.CFrame = Camera.CFrame;
    end;

    table.insert(Module.Connections, RenderStepped:Connect(function()
        pcall(UpdateFunction);
    end));

    table.insert(Module.Connections, Camera:GetPropertyChangedSignal('CFrame'):Connect(function()
        pcall(UpdateFunction);
    end));

    table.insert(Module.Connections, InputService.InputChanged:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1
            or Input.UserInputType == Enum.UserInputType.MouseMovement
            or Input.UserInputType == Enum.UserInputType.Touch then
            pcall(UpdateFunction);
        end;
    end));

    Module.Thread = task.spawn(function()
        while Module.Running do
            task.wait(0.25);
            pcall(UpdateFunction);
        end;
    end);

    Module.Destroy = function()
        Module.Running = false;
        for _, Conn in next, Module.Connections do
            pcall(function() Conn:Disconnect() end);
        end;
        table.clear(Module.Connections);
        if Module.Thread then
            task.cancel(Module.Thread);
        end;
        if Module.Part then pcall(function() Module.Part:Destroy() end) end;
        if Module.DoF then pcall(function() Module.DoF:Destroy() end) end;
        for i = #Library.BlurModules, 1, -1 do
            if Library.BlurModules[i] == Module then
                table.remove(Library.BlurModules, i);
            end;
        end;
    end;

    table.insert(Library.BlurModules, Module);
    return Module;
end;

function Library:DestroyAllBlurModules()
    for i = #Library.BlurModules, 1, -1 do
        local M = Library.BlurModules[i];
        if M and M.Destroy then
            M.Destroy();
        end;
    end;
end;

Library.KeyPickerList = {};

local function DecodeBase64(Data)
    local Alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
    local Lookup = {};
    for Idx = 1, #Alphabet do
        Lookup[string.byte(Alphabet, Idx)] = Idx - 1;
    end;
    local Out = {};
    local Buffer, Bits = 0, 0;
    for Idx = 1, #Data do
        local Byte = string.byte(Data, Idx);
        if Byte == 61 then
            break;
        end;
        local Value = Lookup[Byte];
        if Value then
            Buffer = Buffer * 64 + Value;
            Bits = Bits + 6;
            if Bits >= 8 then
                Bits = Bits - 8;
                local Pow = 2 ^ Bits;
                local ByteOut = math.floor(Buffer / Pow);
                Out[#Out + 1] = string.char(ByteOut % 256);
                Buffer = Buffer - ByteOut * Pow;
            end;
        end;
    end;
    return table.concat(Out);
end;

function Library:LoadCustomAsset(FileName, EncodedData, Candidates)
    if type(getcustomasset) ~= 'function' then
        return nil, nil;
    end;
    local function Resolve(Name)
        local Ok, Result = pcall(getcustomasset, Name);
        if Ok and type(Result) == 'string' and Result ~= '' then
            return Result, Name;
        end;
        local OkWs, ResultWs = pcall(getcustomasset, 'workspace/' .. Name);
        if OkWs and type(ResultWs) == 'string' and ResultWs ~= '' then
            return ResultWs, Name;
        end;
        return nil, nil;
    end;

    local Existing, ExistingName = Resolve(FileName);
    if Existing then
        return Existing, ExistingName;
    end;
    if EncodedData and type(writefile) == 'function' then
        local OkWrite = pcall(writefile, FileName, DecodeBase64(EncodedData));
        if OkWrite then
            local Written, WrittenName = Resolve(FileName);
            if Written then
                return Written, WrittenName;
            end;
        end;
    end;
    for _, Name in ipairs(Candidates or {}) do
        local Found, FoundName = Resolve(Name);
        if Found then
            return Found, FoundName;
        end;
    end;
    return nil, nil;
end;

Library.DefaultLogoData = [==[iVBORw0KGgoAAAANSUhEUgAAABEAAAAOCAYAAADJ7fe0AAABqElEQVR4ASySi7msIAyEJzYgVHTdysTK9FYEVpDzD5hP8pwMIbubkFBMLVu7WlJqOWupWUs5V8Y6jJrHkfAmSSrtc5KUphQagTdFShGN+CCWwJLBEgWGeJvWvk+GEoQb3OgGp8FJoZsSRlPS5E4QbZ8Fb8+HrOJc5NacSJpDtZZb00P7Qi3hOYDwYxmVUk1wkPqI9ZhCHid1lLKf9BOl4JMFEgIiay8yItmDHlASzJl5Tf5Ehx4pWi31cG1hpG8nqRCS0YTXe/8JSVDjHTQmkR4TUrZ/UtKSEDsJWfa9nLYstlV+GYOpPKwDPJ7ysJYSUj+r8GwyNGyMr/WMaEyv8Y4rzQAj9W8fwmqSkbsoCWzb635IoW3fKzdEkyUTmzIgiYMzW2cQCul8h5/nwkze/Cnkxf5z6HQf46qlno5pmFMJxuQJBoM5vF/qczI/da/1hiQU0sPSGiBGlmNNAS3mx/9v14Wyl+P14lMNwicyn22MfvXRf4MpAhQ3TjJxexKvb1XIKSJOKWT86OPn6ZlEEpRovvz89ACPl+5af/scHwD1XH4IKiGhPwAAAP//qUhb5QAAAAZJREFUAwBovsdL4oW+CQAAAABJRU5ErkJggg===]==];

Library.CustomLogoURL   = nil;
Library.CustomLogoFile  = nil;
Library.CustomLogoSize  = nil;

function Library:ResolveLogo()
    if Library.CustomLogoURL and type(writefile) == 'function' and type(getcustomasset) == 'function' then
        local ok = pcall(function()
            local file = 'Alacrity/assets/CustomLogo_' .. tostring(#Library.CustomLogoURL) .. '.png';
            if not isfile(file) then
                writefile(file, game:HttpGet(Library.CustomLogoURL));
            end;
            Library.LogoAsset = getcustomasset(file);
            Library.LogoAssetNeedsCrop = false;
            Library.LogoCropOffset = Vector2.new(0, 0);
            Library.LogoCropSize = Vector2.new(0, 0);
        end);
        if ok and Library.LogoAsset then return end;
    end;

    if Library.CustomLogoFile and type(getcustomasset) == 'function' then
        local ok = pcall(function()
            Library.LogoAsset = getcustomasset(Library.CustomLogoFile);
            Library.LogoAssetNeedsCrop = false;
            Library.LogoCropOffset = Vector2.new(0, 0);
            Library.LogoCropSize = Vector2.new(0, 0);
        end);
        if ok and Library.LogoAsset then return end;
    end;

    if type(writefile) == 'function' and type(getcustomasset) == 'function' then
        local ok = pcall(function()
            local file = 'Alacrity/assets/Logo.png';
            if not isfile(file) then
                writefile(file, DecodeBase64(Library.DefaultLogoData));
            end;
            Library.LogoAsset = getcustomasset(file);
            Library.LogoAssetNeedsCrop = false;
            Library.LogoCropOffset = Vector2.new(0, 0);
            Library.LogoCropSize = Vector2.new(0, 0);
        end);
        if ok and Library.LogoAsset then return end;
    end;

    Library.LogoAsset = nil;
    Library.LogoAssetNeedsCrop = false;
    Library.LogoCropOffset = Vector2.new(0, 0);
    Library.LogoCropSize = Vector2.new(0, 0);
end;

Library:ResolveLogo();

Library.IconSheetData = [==[iVBORw0KGgoAAAANSUhEUgAAASAAAAAgCAYAAACy9KU0AAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAAAw2SURBVHhe7Zw/yGZHFcbTWW5paWcqsREstxIRhC2tJEWKxcYtVxBZbHZTLVgYsVFEWbugCLFLIZLCYquwYBMigoQUm24VNWfkuT7n5rnnnpk798/7fd8m9weX/fa9c2fmnpk5/2be95VXTk5OTk5OTk5OVmBmvzCzd0spX4j3roLrbv/k5OQaKZ/ypXjvKrju9k/6OY3EOkoptxvXbL6XUm4l5fS6FZ/ZQynlVTP7jpndNbOvx/sXAZOolHKHnsc7vvrhhZjZk1LKa6WUL8bnLsXnTQGJ/H9rZv8ws/+Y2Sdm9qGZvX0N8u9WKmb21pryn1cwhhhbmdspXG+DPEsp983sRSyj8P792N5aoGzM7FlSP/r8Wix/GBTM89hwhpk9vIrJJk1+5hWQyt/M5NXnXJX8YYjiZxmwluzanXjv5FMwZrrGYOST6325f1dki/8/T8rj0jo3eytmds/rkfbG/vCzrjnRDSwqras2Cu37QNp9w8zeDMJ5tudle5D2P7MKKJH/J/wX4/CzUsojM/ub3uPfF5U/+sV2Ftsws8cs+3a8txYqYljgr8Z7LzsIaSgneCvVOY215vL0dWhmT2tGh4oN91HucbzfA+TtXhbzrq/KvVtQPDL37k6f3oiZfTNoz4ll9c9VWImntNvti9ANhPZ33mCcmw7Ay0oi/w/5L9xdlTkmGCYF7n2MS2RzuPyBy782oTkpkR+YuOs0Uve3hooS+j+I945CF1OE6YZFpbsFhtBo4514T9Fy3tclz6O3XA1RYNW+UT+gDBTVpvEdoeV1lx8T/nYsQyuLxiYJLiaohgVBZs9ugYpHvazhkv+jv5eLQ6+QKH8z+zH/fpEtACgkzx2Y2c8vIX/FFQHajPcAE5Sj56awb9VxokJ9mIQSGk486iyPCx5DdxI2dHcGx+BefG4vN1UBubfL52dzz9EQEuMf76/CJw8XfDp4zLxXNR0Tj17HZu/EJ5gLwes0sz8wITtoZ7mHEDHt8x7oZT2AbDj4UAwad6OPh+Q5ovzl/2/Gso54Je/z/4fIPwJlp/JuKTgqRldW6MfouteAux/qHxGD88ee8k6vwqCsh3bM7L1Syi/l+nUp5SOpFt7dI4ZB1QvjwPmK+YK5ma6ZG6yA7vDZF/FeROZp6hl34S9IqpNrCVpxt8rVhbOE5xBYD6znbACTOPTdWGYL9OaQ31rcmXColNCXTbKL8qccfZejWmcsd5T8IwyhRpYmNUJJlutSAoAJz2wxuwc8ekCt8rzQ30WDxDk0SapeAnoJM0X8Eiig5/FeRIzeNgXEQXA36mG8vxZPrJHViUMupIGe/nCb2hfh5jwBPIZse5MC9ontZywwwbE4niTlMfCLk9/J5B89mxbRU9or/4wQ3vmCanpYzAV1y6GGhHWbx7aGJMv/a2b/pocdwzm/kH5AOVx/Su7rBQOGMfQEOtqYGcgbrIDU450pTkUMdTXEbiKZeFTUnFS9QFCsc1GBKAy9Bou0NCgKlQOegTJYveiY8R+Tp56z0AXEuBjKDvKKCWHkPwZL4LKEFzA20CCTv+x6LE4e3yrVCb5V/hlJ+OU0Q8/Wrs4aZBF/66j56cji+V7mZUcwH3rfi/PiXlDeMXfqiuWZfh4RgzQoN/79JJZTGPp1zaEM8aSrz4eNoaaiqrK3oxmyKJqCjaj30zMhFFEgqywlQy73QNLDW1Q8ujuFpORs65G7WGPo1qOEMvmvsfqiwEZvaav8I/TOhgkfoZLrWox78ZzPGqPUg7zOtsXTIDlDk23eaC4LXnU8zXybxs29KHg1rrSGORjL8xoPN64JgxUPo6Xd2PcxWthl6GThLrpQ3JVaXFQq2HivhSycp/EeaLUv7vRb8V4NLjD3uPDvbEHp7lTCzNtine6B4LlZGSWTv2yBzpRcBDLxzvhnW+XvUJEOinEJJuj37YAsIItuMSRdg7zGbNz3Il75UyqKtI0Y3tZw7153npZguVWGXInGh0cS4IWNaYfWeaQmHiNGKJBZhSE3k2rVNXU2yuL6lZYFS+1T608rI1n7QPInaZIQhATxhFriLVFss7YdM/tXUm/8aBOs58uxzQzuXmFre1NSlol4TNhUji2o5DUEhvUeFXcp5fv8fNJmjfh8DXkkVQ57EAXUjCwY1sGbiHkkvZBrHLfDOVbIM8VyemEsdr8XPbDZhoxHC6253SQeGHMyVxHoQqy5XGvqbJTF9VMtC5baZ5g0rYxk7QNxU9GXVJDRlVZaO00SWqVtO3qaWeqNH22C9XwltqlwMnd5O73QA+ye/Nm2unpVpZQf8bNYrEqPVybFJ32tGccW0cj1KiDAPNuwsZFdmdfPr2TMysoz1fM7a2A7OH0PT87Xy9/N7M+MOhYVfQo1L2JMrxQH34at3FgW0PWDhaxqVq+zlPJdGZtvZHVKWY13f8O+zGL9pfZlwHGWI8bEs/YB2/Q4Ng3d9Ls3kdok1zNMS2GUmX3Aci5/9Gn4jGdO4rvE6/WxQ/+XNT5T+aeKVUEZepBd4UAN7hQh3Kgq3BpchP5Ok0ktIRjmanz/7OpaFNL1qIBS49giGppeBRSPONRgqDPUXzvwGdnzVRh68ePGSgvOm9ma7GJNwrOXNecIFH2uZ+EoWw9E6bY1BTkLIeKhSJadDS4HTc8mzTy1SCZ/ehBglhCPyJmbUdZb5Q/kHFRvngHJUPxawiEWN0PecVdSPSKvMVk8mXHsuCZGrkcB6TkuHlyMYdRwST8Rqo05P3ols/LhoG5ztzIj2UxBfXgfzCsYSIwHvCz9hQzMl8U88gzXwLXE7xZ8EbaEnxEO1nUrRM3YbxG4WiGJbScTioOChYZ4fOLV0DubxMqt8EzJ5C/yW6xDtmiz51fJXxGvKPUGeNRgk7ezBW5pp0qOfR12keK9FvI626x3gx4FlB3ByJC6oFx8s2UWJSjxfFgv4RDwolLhxpDm79b9DIuGGFmsuRbmFFyrpyFKi6AM0gmn0OvwMHLmlfTCs0DxwB0G3Lc6R4Uk4SuUzuQwIhfmt6e118nkL0qpOcmAnAsZQsi98o+oxVWiEr5OtnpI8joxBFvMAcWcT6RHAUlo2RxnLddrXHrLKWHrHd5NmrqIeHpkFM4K52FAOouFvMuiuVu2eXtuWkdTA6uryH+7BNaCbu7qnSDuAsF6+Pe4ut89yj8kZavWmQPvXtcgpyPkH0m+ewcFd0jdTsgBLV1LOaKL54BizifysikgRh++lpr9qSGGE7LpGoOB4EU0T1i2kHBgXQcCtOLxZPKwG8AJBiUx7txw8e/23hR6RI9byojeDgZ6DPvYP9ybHRWokclf3r+aBxLLPyyGo+QfiTuBa936JVqJ/gajYSql/AAfhF2yquFypOyWHFDT2IkCqqY2bpICku907T07tM0ABvcLlnz2MF6m5noyX7A6f1MjJnTZrzjJ8H94G5sF1gvzDM3Jh3sexjGp2B0CJfL/oddTs7Qy2MPP4x4pfyXk5sBhyg2w/kWvw6Gyrp4TivdryDutzhsuEXa3Ui/2piigkNjunrMZmgLoMQIT9OQjt1QnORi/pwLl5Bm3BWsKaitc1PBENOP+HpXhLmEdBUOhdGuUliCdgJEg/7/6IcUstxWShX+Rvw+VvyPnmqoW/bqQBbrqpLQo8O3byAk0ni6v9PeTwA1SQP7DYs1+9CJ5ydm8XYSWVL/3hCTr8AVM/6yU8jXmXybbtXyRwye/I+0fNlmOhLLzE9AICxG6pN5LjSh/x8x+D2XPyf0T+fyf8vfF5C/h3o1JPjueM1s74WOCXbabN19qKEnVC+hVnLopIbtgzXfNvmNYw3N8a9IGLSQNsfh7QinRq1ki85YugTR5IxUQkDM4mwezV/4SclyJ/Fsnxq8bGsjVfaMh7Q7/elnaQAFq1MPPvqhCg/fv+UEon/HHwujlZM/AMegOg6T+Q/KowVlJ0xVdyNmX8XyLQwFAaNDiqwd+C9L8jVVA4KgwSOSP331W2ePC79f87orlf6PlvgeG+vglw3iob+0Fw9GdU+r9GgwV2iD/uCtZozcRLMc2DjNi0o1j5gyTsE7z+0WX4vCXuhCX6B/l/7qZ4bdrVoV1JzcbnierKr94MJZzAaG6/1RwvPB59yFR7iqv+gbBEpeoc3DBl84/XJLrbv/k5OQa4fmI7THdTq67/ZOTk5OTk5OXlP8Bie0nhcqX6vYAAAAASUVORK5CYII=]==];

Library.IconSheetAsset = Library:LoadCustomAsset('Alacrity/assets/Icons.png', Library.IconSheetData, { 'AlacrityIcons.png' });
Library.IconSheetSize = 32;

Library.IconIndices = {
    crosshair = 0, rage = 0, combat = 0, aimbot = 0, aim = 0, weapon = 0,
    target = 1, legit = 1, trigger = 1,
    eye = 2, player = 2, visuals = 2, visual = 2, esp = 2,
    globe = 3, world = 3, map = 3,
    sparkle = 4, skins = 4, skin = 4,
    sliders = 5, misc = 5,
    folder = 6, config = 6, settings = 6,
    grid = 7, home = 7, main = 7, dashboard = 7,
    user = 8, character = 8, avatar = 8,
};
function Library:GetIconIndex(Icon)
    if type(Icon) == 'number' then
        return math.clamp(math.floor(Icon), 0, 8);
    end;
    local Key = tostring(Icon or ''):lower();
    if Library.IconIndices[Key] ~= nil then
        return Library.IconIndices[Key];
    end;
    if Key:find('rage', 1, true) or Key:find('combat', 1, true) or Key:find('aim', 1, true) or Key:find('weapon', 1, true) or Key:find('gun', 1, true) then
        return 0;
    elseif Key:find('legit', 1, true) or Key:find('trigger', 1, true) or Key:find('target', 1, true) then
        return 1;
    elseif Key:find('visual', 1, true) or Key:find('esp', 1, true) or Key:find('player', 1, true) then
        return 2;
    elseif Key:find('world', 1, true) or Key:find('map', 1, true) or Key:find('scene', 1, true) then
        return 3;
    elseif Key:find('skin', 1, true) or Key:find('spark', 1, true) then
        return 4;
    elseif Key:find('misc', 1, true) or Key:find('slider', 1, true) then
        return 5;
    elseif Key:find('config', 1, true) or Key:find('setting', 1, true) or Key:find('folder', 1, true) then
        return 6;
    elseif Key:find('char', 1, true) or Key:find('user', 1, true) or Key:find('avatar', 1, true) then
        return 8;
    end;
    return 7;
end;

function Library:SetFontSize(Size)
    Library.FontSize = Size
    for _, descendant in pairs(ScreenGui:GetDescendants()) do
        if descendant:IsA("TextLabel") or descendant:IsA("TextBox") or descendant:IsA("TextButton") then
            local offset = descendant:GetAttribute("FontSizeOffset")
            if offset then
                descendant.TextSize = Size + offset
            end
        end
    end
    local mobileUI = CoreGui:FindFirstChild("AlacrityMobileUI")
    if mobileUI then
        for _, descendant in pairs(mobileUI:GetDescendants()) do
            if descendant:IsA("TextLabel") or descendant:IsA("TextBox") or descendant:IsA("TextButton") then
                local offset = descendant:GetAttribute("FontSizeOffset")
                if offset then
                    descendant.TextSize = Size + offset
                end
            end
        end
    end
end

local RainbowStep = 0
local Hue = 0

function Library:CreateAnimation(Speed, Initial, OnUpdate)
    local Animation = {
        Speed = Speed or 12;
        Value = Initial or 0;
        Target = Initial or 0;
        OnUpdate = OnUpdate;
    };
    table.insert(Library.Animations, Animation);
    return Animation;
end;

function Library:CreateTicker(OnUpdate)
    local Ticker = {
        Speed = 0;
        Value = 0;
        Target = 0;
        Tick = true;
        OnUpdate = OnUpdate;
    };
    table.insert(Library.Animations, Ticker);
    return Ticker;
end;

function Library:StepAnimations(Delta)
    Delta = Delta or 0;
    for _, Animation in next, Library.Animations do
        if Animation.Tick then
            if Animation.OnUpdate then
                Animation.OnUpdate(Animation.Value, Delta);
            end;
            continue;
        end;
        local Target = Animation.Target;
        local Current = Animation.Value;
        if Current ~= Target then
            local New = Current + (Target - Current) * math.min(Animation.Speed * Delta, 1);
            if math.abs(Target - New) < 0.001 then
                New = Target;
            end;
            Animation.Value = New;
            if Animation.OnUpdate then
                Animation.OnUpdate(New, Delta);
            end;
        end;
    end;
end;

local function SmoothStep(Edge0, Edge1, X)
    local T = math.clamp((X - Edge0) / (Edge1 - Edge0), 0, 1);
    return T * T * (3 - 2 * T);
end;
Library.SmoothStep = SmoothStep;

function Library:OutCubic(T)
    local U = 1 - math.clamp(T, 0, 1);
    return 1 - U * U * U;
end;

local VELOCITY_BIND_MODES = { 'toggle', 'hold on', 'hold off' };
local LEGACY_BIND_KEYS = {
    mb1 = 'lmb', lmb = 'lmb', mousebutton1 = 'lmb', mouse1 = 'lmb', touch = 'lmb';
    mb2 = 'rmb', rmb = 'rmb', mousebutton2 = 'rmb', mouse2 = 'rmb';
    mb3 = 'mmb', mmb = 'mmb', mousebutton3 = 'mmb', mouse3 = 'mmb';
    mb4 = 'mb4', x1 = 'mb4', xbutton1 = 'mb4';
    mb5 = 'mb5', x2 = 'mb5', xbutton2 = 'mb5';
    shift = 'shift', leftshift = 'shift', rightshift = 'shift';
    ctrl = 'ctrl', control = 'ctrl', leftctrl = 'ctrl', rightctrl = 'ctrl', leftcontrol = 'ctrl', rightcontrol = 'ctrl';
    alt = 'alt', leftalt = 'alt', rightalt = 'alt', leftmenu = 'alt', rightmenu = 'alt', menu = 'alt';
    space = 'space', spacebar = 'space';
    enter = 'enter', ['return'] = 'enter', keypadenter = 'enter';
    esc = 'esc', escape = 'esc';
    tab = 'tab';
    caps = 'caps', capslock = 'caps';
    insert = 'insert';
    delete = 'delete', del = 'delete';
    home = 'home';
    ['end'] = 'end';
    pgup = 'pgup', pageup = 'pgup', prior = 'pgup';
    pgdn = 'pgdn', pagedown = 'pgdn', ['next'] = 'pgdn';
    left = 'left', leftarrow = 'left';
    right = 'right', rightarrow = 'right';
    up = 'up', uparrow = 'up';
    down = 'down', downarrow = 'down';
};
local LEGACY_DIGIT_KEYS = { zero = '0', one = '1', two = '2', three = '3', four = '4', five = '5', six = '6', seven = '7', eight = '8', nine = '9' };
for Index = 1, 12 do
    LEGACY_BIND_KEYS['f' .. Index] = 'f' .. Index;
end;

local function NormalizeBindKey(Key)
    if type(Key) ~= 'string' then
        return nil;
    end;
    local Raw = Key:gsub('^%s+', ''):gsub('%s+$', '');
    if Raw == '' then
        return nil;
    end;
    local Lower = Raw:lower();
    if Lower == 'none' or Lower == 'null' or Lower == 'nil' then
        return nil;
    end;
    Lower = Lower:gsub('^enum%.keycode%.', ''):gsub('^enum%.userinputtype%.', '');
    if #Lower == 1 then
        if Lower:match('[a-z]') then
            return Lower:upper();
        elseif Lower:match('%d') then
            return Lower;
        end;
    end;
    local Mapped = LEGACY_BIND_KEYS[Lower];
    if Mapped then
        return Mapped;
    end;
    if LEGACY_DIGIT_KEYS[Lower] then
        return LEGACY_DIGIT_KEYS[Lower];
    end;
    return 'unknown';
end;
Library.NormalizeBindKey = NormalizeBindKey;

local function BindKeyName(Key)
    if Key == nil or Key == '' then
        return 'none';
    end;
    return tostring(Key);
end;
Library.BindKeyName = BindKeyName;

local function NormalizeLegacyMode(Mode)
    if type(Mode) ~= 'string' then
        return 'Toggle';
    end;
    local Lower = Mode:lower();
    if Lower == 'always' then
        return 'Always';
    elseif Lower == 'hold' or Lower == 'hold on' or Lower == 'hold_on' or Lower == 'holdon' then
        return 'Hold';
    elseif Lower == 'hold off' or Lower == 'hold_off' or Lower == 'holdoff' then
        return 'HoldOff';
    end;
    return 'Toggle';
end;
Library.NormalizeLegacyMode = NormalizeLegacyMode;

local function BindModeFromLegacy(Mode)
    if Mode == 'Always' then
        return 'always';
    elseif Mode == 'Hold' then
        return 'hold on';
    elseif Mode == 'HoldOff' then
        return 'hold off';
    end;
    return 'toggle';
end;
Library.BindModeFromLegacy = BindModeFromLegacy;

local function LegacyModeFromBind(Mode)
    if Mode == 'always' then
        return 'Always';
    elseif Mode == 'hold on' then
        return 'Hold';
    elseif Mode == 'hold off' then
        return 'HoldOff';
    end;
    return 'Toggle';
end;
Library.LegacyModeFromBind = LegacyModeFromBind;

local function NormalizeBindMode(Mode)
    if type(Mode) ~= 'string' then
        return 'toggle';
    end;
    local Lower = Mode:lower();
    if Lower == 'always' then
        return 'always';
    elseif Lower == 'hold on' or Lower == 'hold' or Lower == 'hold_on' or Lower == 'holdon' then
        return 'hold on';
    elseif Lower == 'hold off' or Lower == 'hold_off' or Lower == 'holdoff' then
        return 'hold off';
    end;
    return 'toggle';
end;
Library.NormalizeBindMode = NormalizeBindMode;

local function BindModeName(Mode)
    if Mode == 'hold on' or Mode == 'hold off' or Mode == 'always' then
        return Mode;
    end;
    return 'toggle';
end;
Library.BindModeName = BindModeName;

local function ByteColor(Color, Alpha)
    return {
        R = math.floor(Color.R * 255 + 0.5);
        G = math.floor(Color.G * 255 + 0.5);
        B = math.floor(Color.B * 255 + 0.5);
        A = Alpha == nil and 255 or Alpha;
    };
end;
local function CopyByteColor(C)
    return { R = C.R, G = C.G, B = C.B, A = C.A };
end;
local function MixByteColor(A, B, T)
    T = math.clamp(T or 0, 0, 1);
    return {
        R = math.floor(A.R + (B.R - A.R) * T + 0.5);
        G = math.floor(A.G + (B.G - A.G) * T + 0.5);
        B = math.floor(A.B + (B.B - A.B) * T + 0.5);
        A = math.floor(A.A + (B.A - A.A) * T + 0.5);
    };
end;
local function LightenByteColor(C, Factor)
    return {
        R = math.min(math.floor(C.R * Factor), 255);
        G = math.min(math.floor(C.G * Factor), 255);
        B = math.min(math.floor(C.B * Factor), 255);
        A = C.A;
    };
end;
local function DarkenByteColor(C, Factor)
    return {
        R = math.floor(C.R * Factor);
        G = math.floor(C.G * Factor);
        B = math.floor(C.B * Factor);
        A = C.A;
    };
end;
local function ByteToColor3(C)
    return Color3.fromRGB(math.clamp(C.R, 0, 255), math.clamp(C.G, 0, 255), math.clamp(C.B, 0, 255));
end;
local function ByteTransparency(C)
    return 1 - (math.clamp(C.A, 0, 255) / 255);
end;
local function WithAlpha(C, A)
    local Copy = CopyByteColor(C);
    Copy.A = math.clamp(math.floor(A), 0, 255);
    return Copy;
end;

function Library:GetStyleTokens()
    local Main = Library.MainColor;
    local Back = Library.BackgroundColor;
    local Font = Library.FontColor;
    local Accent = Library.AccentColor;
    return {
        window_bg = ByteColor(Back, 175);
        popup_bg = ByteColor(Back, 170);
        combo_popup_bg = ByteColor(Back, 170);
        child_bg = ByteColor(Main, 82);
        keybind_bg = ByteColor(Main, 82);
        keybind_border = { R = 0, G = 0, B = 0, A = 0 };
        keybind_waiting = ByteColor(Accent, 255);
        accent = ByteColor(Accent, 255);
        text = ByteColor(Font, 235);
        text_dim = ByteColor(Accent, 82);
        checkbox_mark_icon = ByteColor(Main, 255);
        combo_popup_item_hovered = ByteColor(Main, 120);
        combo_popup_item_selected = ByteColor(Accent, 42);
        popup_border = { R = 0, G = 0, B = 0, A = 0 };
    };
end;

local function NewTween()
    return { From = 0, To = 0, Value = 0, Target = 0, Duration = 0.2, Elapsed = 0, Finished = true };
end;
local function FadeStart(Tween, To, Duration)
    Tween.From = Tween.Value;
    Tween.To = To;
    Tween.Target = To;
    Tween.Duration = Duration;
    Tween.Elapsed = 0;
    Tween.Finished = false;
end;
local function TweenStep(Tween, Delta)
    if Tween.Finished then
        return Tween.Value;
    end;
    Tween.Elapsed = Tween.Elapsed + Delta;
    if Tween.Elapsed >= Tween.Duration then
        Tween.Value = Tween.To;
        Tween.Finished = true;
        return Tween.Value;
    end;
    local T = Tween.Elapsed / Tween.Duration;
    local Ease = 1 - (1 - T) * (1 - T);
    Tween.Value = Tween.From + (Tween.To - Tween.From) * Ease;
    return Tween.Value;
end;
local function TweenVisible(Tween)
    return Tween.Target > 0 or not Tween.Finished;
end;
local function NewSpring(Value)
    return { Value = Value or 0, Target = Value or 0, Velocity = 0, Stiffness = 200, Damping = 20 };
end;
local function SpringSnap(Spring, Value)
    Spring.Value = Value;
    Spring.Target = Value;
    Spring.Velocity = 0;
end;
local function SpringStep(Spring, Delta)
    if Delta <= 0 then
        return Spring.Value;
    end;
    local Diff = Spring.Target - Spring.Value;
    local Accel = Diff * Spring.Stiffness - Spring.Velocity * Spring.Damping;
    Spring.Velocity = Spring.Velocity + Accel * Delta;
    Spring.Value = Spring.Value + Spring.Velocity * Delta;
    return Spring.Value;
end;
Library.NewTween = NewTween;
Library.FadeStart = FadeStart;
Library.TweenStep = TweenStep;
Library.TweenVisible = TweenVisible;
Library.NewSpring = NewSpring;
Library.SpringSnap = SpringSnap;
Library.SpringStep = SpringStep;

local function PointInRect(X, Y, RX, RY, RW, RH)
    return X >= RX and X <= RX + RW and Y >= RY and Y <= RY + RH;
end;
Library.PointInRect = PointInRect;

function Library:GetPointerPosition()
    local X = (Mouse and Mouse.X) or 0;
    local Y = (Mouse and Mouse.Y) or 0;
    return X, Y;
end;

local function InputPosition(Input)
    local Pos = Input and Input.Position;
    if Pos ~= nil then
        local X, Y = Pos.X, Pos.Y;
        if type(X) == 'number' and type(Y) == 'number' then
            return X, Y;
        end;
    end;
    return Library:GetPointerPosition();
end;
Library.InputPosition = InputPosition;

function Library:GetWindowBounds(Inst)
    local Top = Inst;
    local Cur = Inst;
    while Cur do
        if Cur == Library.ScreenGui or Cur.Parent == nil then
            break;
        end;
        if Cur.Parent == Library.ScreenGui then
            Top = Cur;
            break;
        end;
        Cur = Cur.Parent;
    end;
    if not Top or not Top.AbsolutePosition then
        return 0, 0, 1920, 1080;
    end;
    local Pos, Size = Top.AbsolutePosition, Top.AbsoluteSize;
    return Pos.X, Pos.Y, Pos.X + Size.X, Pos.Y + Size.Y;
end;

function Library:IsAncestorVisible(Inst)
    local Cur = Inst;
    while Cur do
        if Cur.Visible == false then
            return false;
        end;
        if Cur == Library.ScreenGui then
            break;
        end;
        Cur = Cur.Parent;
    end;
    return true;
end;

function Library:TruncateText(Text, MaxWidth, Font, Size)
    Text = tostring(Text or '');
    if MaxWidth <= 0 then
        return '';
    end;
    Font = Font or Library.Font;
    Size = Size or Library.FontSize;
    local FullW = Library:GetTextBounds(Text, Font, Size);
    if FullW <= MaxWidth then
        return Text;
    end;
    local Best, Low, High = 0, 0, #Text;
    while Low <= High do
        local Mid = math.floor((Low + High) / 2);
        local Candidate = Text:sub(1, Mid) .. '...';
        local CandidateW = Library:GetTextBounds(Candidate, Font, Size);
        if CandidateW <= MaxWidth then
            Best = Mid;
            Low = Mid + 1;
        else
            High = Mid - 1;
        end;
    end;
    if Best == 0 then
        return '...';
    end;
    return Text:sub(1, Best) .. '...';
end;

function Library:IsOverlayBlocking()
    return Library.ActiveBindOverlay ~= nil;
end;

function Library:IsBindCaptureBlocking()
    return Library.ActiveBindOverlay ~= nil or Library.ListeningBind ~= nil or Library.ActiveKeybind ~= nil or Library.ConsumedInput == true;
end;

function Library:IsPointerOverOpenedFrame(X, Y)
    for Frame, _ in next, Library.OpenedFrames do
        local AbsPos, AbsSize = Frame.AbsolutePosition, Frame.AbsoluteSize;
        if X >= AbsPos.X and X <= AbsPos.X + AbsSize.X and Y >= AbsPos.Y and Y <= AbsPos.Y + AbsSize.Y then
            return true;
        end;
    end;
    return false;
end;

Library.BindRegistry = {};
Library.PrevKeyState = {};
Library.HeldBindKeys = {};
Library.NextBindId = 0;
Library.ListeningBind = nil;
Library.ActiveKeybind = nil;
Library.ActiveBindOverlay = nil;
Library.ConsumedInput = false;

local function TokenFromInput(Input)
    local UIType = Input and Input.UserInputType;
    if UIType == Enum.UserInputType.Keyboard then
        if Input.KeyCode ~= nil and Input.KeyCode.Name ~= nil then
            return NormalizeBindKey(Input.KeyCode.Name);
        end;
        return nil;
    elseif UIType == Enum.UserInputType.MouseButton1 then
        return 'lmb';
    elseif UIType == Enum.UserInputType.MouseButton2 then
        return 'rmb';
    elseif UIType == Enum.UserInputType.MouseButton3 then
        return 'mmb';
    end;
    return nil;
end;
Library.TokenFromInput = TokenFromInput;

function Library:TrackBindInput(Input, Processed)
    if Processed then
        return;
    end;
    local Token = TokenFromInput(Input);
    if Token then
        Library.HeldBindKeys[Token] = true;
    end;
end;

function Library:ReleaseBindInput(Input)
    local Token = TokenFromInput(Input);
    if Token then
        Library.HeldBindKeys[Token] = nil;
    end;
end;

function Library:ResolveBind(Obj)
    if type(Obj) == 'function' then
        local Ok, Result = pcall(Obj);
        Obj = Ok and Result or nil;
    end;
    if type(Obj) ~= 'table' then
        return nil;
    end;
    if Obj.Owner ~= nil and Obj.Kind ~= nil and Obj.Mode ~= nil then
        return Obj;
    end;
    if type(Obj.Bind) == 'table' and Obj.Bind.Owner ~= nil and Obj.Bind.Kind ~= nil then
        return Obj.Bind;
    end;
    return nil;
end;

function Library:CreateBind(Owner, Kind, Options)
    Options = Options or {};
    local Bind = {
        Id = Library.NextBindId + 1;
        Owner = Owner;
        Kind = Kind;
        Key = NormalizeBindKey(Options.Key);
        Mode = NormalizeBindMode(Options.Mode);
        Active = false;
        Value = false;
        Excludes = Options.Excludes;
        Label = Options.Label;
        ValueText = Options.ValueText;
        NoHUD = Options.NoHUD or false;
        BadgeVisible = false;
        BadgeScreenRect = nil;
        ButtonScreenRect = nil;
    };
    Library.NextBindId = Bind.Id;
    if Bind.Mode == 'always' then
        Bind.Active = true;
        Bind.Value = true;
    elseif Bind.Key ~= nil then
        if Bind.Mode == 'toggle' then
            if Owner and Owner.Type == 'Toggle' then
                Bind.Active = Owner.Value and true or false;
                Bind.Value = Bind.Active;
            elseif Owner then
                Bind.Active = Owner.Toggled and true or false;
                Bind.Value = Bind.Active;
            end;
        end;
    end;
    table.insert(Library.BindRegistry, Bind);
    return Bind;
end;

function Library:ApplyBindValue(Bind, Value)
    if not Bind then
        return;
    end;
    Value = Value and true or false;
    Bind.Value = Value;
    Bind.Active = Value;
    local Owner = Bind.Owner;
    if not Owner then
        return;
    end;
    if Bind.Kind == 'toggle' then
        if Owner.Value ~= Value then
            Owner:SetValue(Value);
        end;
    elseif Bind.Kind == 'keypicker' then
        if Owner.OnBindStateChanged then
            Owner:OnBindStateChanged(Value);
        end;
    end;
end;

function Library:SetBindKey(Bind, Key)
    if not Bind then
        return;
    end;
    local Token = NormalizeBindKey(Key);
    Bind.Key = Token;
    if Token then
        Library.PrevKeyState[Token] = Library.HeldBindKeys[Token] == true;
    end;
    local Owner = Bind.Owner;
    if not Token then
        Bind.Active = false;
        if Bind.Kind == 'keypicker' then
            Bind.Value = false;
            if Owner then
                Owner.Toggled = false;
            end;
        elseif Bind.Kind == 'toggle' and Owner then
            Bind.Value = Owner.Value and true or false;
        end;
    elseif Bind.Mode == 'toggle' then
        if Bind.Kind == 'keypicker' and Owner then
            Bind.Active = Owner.Toggled and true or false;
            Bind.Value = Bind.Active;
        elseif Bind.Kind == 'toggle' and Owner then
            Bind.Active = Owner.Value and true or false;
            Bind.Value = Bind.Active;
        end;
    elseif Bind.Mode == 'always' then
        Bind.Active = true;
        Bind.Value = true;
    end;
    if Owner then
        if Bind.Kind == 'keypicker' and Owner.OnBindKeyChanged then
            Owner:OnBindKeyChanged(Token);
        elseif Owner.UpdateBindVisual then
            Owner:UpdateBindVisual();
        end;
    end;
    if Library.AttemptSave then
        Library:AttemptSave();
    end;
end;

function Library:SetBindMode(Bind, Mode)
    if not Bind then
        return;
    end;
    Mode = NormalizeBindMode(Mode);
    Bind.Mode = Mode;
    local Owner = Bind.Owner;
    if Mode == 'always' then
        Bind.Active = true;
        Bind.Value = true;
    elseif Mode == 'toggle' then
        if Bind.Kind == 'toggle' and Owner and Owner.Value ~= nil then
            Bind.Active = Bind.Key ~= nil and (Owner.Value and true or false) or false;
            Bind.Value = Bind.Active;
        elseif Bind.Kind == 'keypicker' and Owner then
            Bind.Active = Bind.Key ~= nil and (Owner.Toggled and true or false) or false;
            Bind.Value = Bind.Active;
        end;
    elseif Bind.Key == nil then
        Bind.Active = false;
        Bind.Value = false;
    end;
    if Owner then
        if Bind.Kind == 'keypicker' and Owner.OnBindModeChanged then
            Owner:OnBindModeChanged();
        elseif Owner.UpdateBindVisual then
            Owner:UpdateBindVisual();
        end;
    end;
end;

function Library:CycleBindMode(Bind)
    if not Bind then
        return;
    end;
    local Idx = table.find(VELOCITY_BIND_MODES, Bind.Mode) or 0;
    local Mode = VELOCITY_BIND_MODES[(Idx % #VELOCITY_BIND_MODES) + 1];
    Library:SetBindMode(Bind, Mode);
end;

function Library:ProcessBinds()
    local Held = Library.HeldBindKeys;
    local Prev = Library.PrevKeyState;
    local Registry = Library.BindRegistry;
    for Index = 1, #Registry do
        local Bind = Registry[Index];
        if Bind.Key ~= nil and Bind.Mode ~= 'always' then
            local Key = Bind.Key;
            local HeldNow = Held[Key] == true;
            local WasHeld = Prev[Key] == true;
            local JustPressed = HeldNow and not WasHeld;
            if Bind.Mode == 'toggle' then
                if JustPressed then
                    local Ex = Library:ResolveBind(Bind.Excludes);
                    if Ex and Ex.Value then
                        Ex.Active = false;
                        Library:ApplyBindValue(Ex, false);
                    end;
                    Bind.Active = not Bind.Active;
                    Library:ApplyBindValue(Bind, Bind.Active);
                end;
            elseif Bind.Mode == 'hold on' then
                Bind.Active = HeldNow;
                Library:ApplyBindValue(Bind, HeldNow);
                if HeldNow then
                    local Ex = Library:ResolveBind(Bind.Excludes);
                    if Ex and Ex.Value then
                        Ex.Active = false;
                        Library:ApplyBindValue(Ex, false);
                    end;
                end;
            elseif Bind.Mode == 'hold off' then
                Bind.Active = not HeldNow;
                Library:ApplyBindValue(Bind, not HeldNow);
            end;
        end;
    end;
    for Index = 1, #Registry do
        local Bind = Registry[Index];
        local Ex = Library:ResolveBind(Bind.Excludes);
        if Ex and Bind.Value and Ex.Value then
            Ex.Active = false;
            Library:ApplyBindValue(Ex, false);
        end;
    end;
    for Index = 1, #Registry do
        local Bind = Registry[Index];
        if Bind.Key ~= nil and Bind.Mode ~= 'always' then
            Prev[Bind.Key] = Held[Bind.Key] == true;
        end;
    end;
end;

InputService.InputBegan:Connect(function(Input, Processed)
    Library:TrackBindInput(Input, Processed);
end);
InputService.InputEnded:Connect(function(Input)
    Library:ReleaseBindInput(Input);
end);
if InputService.WindowFocusReleased then
    InputService.WindowFocusReleased:Connect(function()
        for Key in next, Library.HeldBindKeys do
            Library.HeldBindKeys[Key] = nil;
        end;
    end);
end;

function Library:StartIntro()
    if Library.Intro or Library.IntroDone or Library.IntroEnabled == false then
        return;
    end;
    local Intro = { Elapsed = 0; BarPhase = 0 };
    local Frame = Library:Create('Frame', {
        Name = 'Intro';
        BackgroundColor3 = Color3.fromRGB(36, 36, 40);
        BackgroundTransparency = 1 - 153 / 255;
        BorderSizePixel = 0;
        Size = UDim2.fromScale(1, 1);
        ZIndex = 1000;
        Parent = ScreenGui;
    });
    local Splash, SplashFallback;
    if Library.LogoAsset then
        Splash = Library:Create('ImageLabel', {
            Name = 'Splash';
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            AnchorPoint = Vector2.new(0.5, 0.5);
            Position = UDim2.fromScale(0.5, 0.5);
            Image = Library.LogoAsset;
            ImageColor3 = Color3.new(1, 1, 1);
            ImageTransparency = 1;
            ScaleType = Enum.ScaleType.Fit;
            Size = UDim2.fromOffset(0, 0);
            ZIndex = 1001;
            Parent = Frame;
        });
    else
        SplashFallback = Library:CreateLabel({
            Name = 'Splash';
            AnchorPoint = Vector2.new(0.5, 0.5);
            Position = UDim2.fromScale(0.5, 0.5);
            Text = 'A';
            Font = Enum.Font.GothamBold;
            TextSize = 96;
            TextColor3 = Color3.new(1, 1, 1);
            TextTransparency = 1;
            ZIndex = 1001;
            Parent = Frame;
        });
    end;
    local Track = Library:Create('Frame', {
        Name = 'Track';
        BackgroundColor3 = Library.AccentColor;
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        AnchorPoint = Vector2.new(0.5, 0);
        Size = UDim2.fromOffset(200, 8);
        ClipsDescendants = true;
        ZIndex = 1001;
        Parent = Frame;
    });
    Library:AddCorner(Track, 4);
    local Bar = Library:Create('Frame', {
        Name = 'Bar';
        BackgroundColor3 = Library.AccentColor;
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Size = UDim2.fromOffset(0, 8);
        ZIndex = 1002;
        Parent = Track;
    });
    local BarCorner = Library:AddCorner(Bar, 4);
    Intro.Frame = Frame;
    Intro.Splash = Splash;
    Intro.SplashFallback = SplashFallback;
    Intro.Track = Track;
    Intro.Bar = Bar;
    Intro.BarCorner = BarCorner;
    Library.Intro = Intro;
end;

local function IsUIRevealed()
    for _, W in ipairs(Library.Windows) do
        local Holder = W.Holder or W;
        if Holder and Holder.Visible and (Holder:GetAttribute('Reveal') or 0) >= 0.9999 then
            return true;
        end;
    end;
    return false;
end;

local function IsAnyWindowOpening()
    for _, W in ipairs(Library.Windows) do
        local Holder = W.Holder or W;
        if Holder and Holder.Visible then
            return true;
        end;
    end;
    return false;
end;

function Library:FinishIntro()
    local Intro = Library.Intro;
    if not Intro then return end;
    if Intro.Frame then Intro.Frame:Destroy() end;
    Library.Intro = nil;
    Library.IntroDone = true;
end;

function Library:StepIntro(Delta)
    local Intro = Library.Intro;
    if not Intro then return end;
    Delta = Delta or 0;
    Intro.Elapsed = Intro.Elapsed + Delta;
    Intro.BarPhase = Intro.BarPhase + Delta;
    local Elapsed = Intro.Elapsed;
    local Minimum = Library.IntroDuration or 0;
    local Windows = Library.Windows or {};
    local Ready = false;
    if #Windows > 0 then
        if IsUIRevealed() then
            Ready = true;
        elseif IsAnyWindowOpening() then
            Intro.WindowWait = 0;
        else
            Intro.WindowWait = (Intro.WindowWait or 0) + Delta;
            if Intro.WindowWait >= 1 then
                Ready = true;
            end;
        end;
    else
        Ready = Elapsed >= math.max(Minimum, 8);
    end;
    if Elapsed >= Minimum and Ready then
        Library:FinishIntro();
        return;
    end;
    local Camera = workspace.CurrentCamera;
    local Viewport = (Camera and Camera.ViewportSize) or Vector2.new(1920, 1080);
    local SW, SH = Viewport.X, Viewport.Y;
    local Reveal = SmoothStep(0, 0.30, Elapsed);
    local Aspect = Library.IntroLogoAspect or (17 / 14);
    if Library.CustomLogoSize and Library.CustomLogoSize.X > 0 and Library.CustomLogoSize.Y > 0 then
        Aspect = Library.CustomLogoSize.X / Library.CustomLogoSize.Y;
    end;
    local DrawW, DrawH = SW * 0.28, (SW * 0.28) / Aspect;
    if DrawH > SH * 0.42 then
        DrawH = SH * 0.42;
        DrawW = DrawH * Aspect;
    end;
    local Scale = 0.92 + (1.0 - 0.92) * Reveal;
    local DW, DH = DrawW * Scale, DrawH * Scale;
    local AnchorY = math.floor(SH * 0.5 + DH * 0.5);
    if Intro.Splash then
        Intro.Splash.Size = UDim2.fromOffset(DW, DH);
        Intro.Splash.ImageTransparency = 1 - Reveal;
    elseif Intro.SplashFallback then
        Intro.SplashFallback.Size = UDim2.fromOffset(DW, DH);
        Intro.SplashFallback.TextTransparency = 1 - Reveal;
    end;
    local Emergence = SmoothStep(0.12, 0.65, Elapsed);
    local PadX = 28;
    local TrackW = math.clamp(DW + PadX * 2, 200, SW * 0.46);
    local BarStartY = AnchorY - 6;
    local BarRestY = AnchorY + 18;
    local TrackY = BarStartY + (BarRestY - BarStartY) * Emergence;
    Intro.Track.Size = UDim2.fromOffset(TrackW, 8);
    Intro.Track.Position = UDim2.new(0.5, 0, 0, TrackY);
    Intro.Track.BackgroundTransparency = 1 - 0.2 * Emergence;
    local Cycle = 1.45;
    local TNorm = (Intro.BarPhase % Cycle) / Cycle;
    local ScaleX, TxFrac;
    if TNorm <= 0.4 then
        local SegU = SmoothStep(0, 1, TNorm / 0.4);
        ScaleX = 0.4 * SegU;
        TxFrac = 0;
    else
        local SegU = SmoothStep(0, 1, (TNorm - 0.4) / 0.6);
        ScaleX = 0.4 + (0.5 - 0.4) * SegU;
        TxFrac = SegU;
    end;
    local BarW = TrackW * ScaleX;
    Intro.Bar.Position = UDim2.fromOffset(TxFrac * TrackW, 0);
    Intro.Bar.Size = UDim2.fromOffset(BarW, 8);
    Intro.Bar.Visible = BarW >= 1;
    Intro.Bar.BackgroundTransparency = 1 - Emergence;
    if Intro.BarCorner then
        Intro.BarCorner.CornerRadius = UDim.new(0, math.min(4, BarW * 0.5));
    end;
end;

table.insert(Library.Signals, RenderStepped:Connect(function(Delta)
    Library:ProcessBinds();
    Library.ConsumedInput = false;
    Library:StepAnimations(Delta);
    Library:StepIntro(Delta);
    RainbowStep = RainbowStep + Delta

    if RainbowStep >= (1 / 60) then
        RainbowStep = 0

        Hue = Hue + (1 / 400);
        if Hue > 1 then
            Hue = 0;
        end;

        Library.CurrentRainbowHue = Hue;
        Library.CurrentRainbowColor = Color3.fromHSV(Hue, 0.8, 1);
    end
end))

local function GetPlayersString()
    local PlayerList = Players:GetPlayers();
    for i = 1, #PlayerList do
        PlayerList[i] = PlayerList[i].Name;
    end;
    table.sort(PlayerList, function(str1, str2) return str1 < str2 end);

    return PlayerList;
end;

local function GetTeamsString()
    local TeamList = Teams:GetTeams();
    for i = 1, #TeamList do
        TeamList[i] = TeamList[i].Name;
    end;
    table.sort(TeamList, function(str1, str2) return str1 < str2 end);

    return TeamList;
end;

function Library:SafeCallback(f, ...)
    if (not f) then
        return;
    end;
    if not Library.NotifyOnError then
        return f(...);
    end;

    local success, event = pcall(f, ...);
    if not success then
        local _, i = event:find(":%d+: ");
        if not i then
            return Library:Notify(event);
        end;
        return Library:Notify(event:sub(i + 1), 3);
    end;
end;

function Library:AttemptSave()
    if Library.SaveManager then
        Library.SaveManager:Save();
    end;
end;

function Library:Create(Class, Properties)
    local _Instance = Class;
    if type(Class) == 'string' then
        _Instance = Instance.new(Class);
    end;
    for Property, Value in next, Properties do
        _Instance[Property] = Value;
    end;

    if _Instance:IsA("TextLabel") or _Instance:IsA("TextBox") or _Instance:IsA("TextButton") then
        if Properties.TextSize then
            _Instance:SetAttribute("FontSizeOffset", Properties.TextSize - Library.FontSize)
        else
            _Instance:SetAttribute("FontSizeOffset", 0)
        end
    end

    return _Instance;
end;

function Library:AddCorner(Instance, Radius)
    return Library:Create('UICorner', {
        CornerRadius = UDim.new(0, Radius or Library.Rounding.Control);
        Parent = Instance;
    });
end;

function Library:AddStroke(Instance, ColorKey, Transparency, Thickness)
    local Stroke = Library:Create('UIStroke', {
        Color = Library[ColorKey or 'OutlineColor'];
        Thickness = Thickness or 1;
        Transparency = Transparency or 0;
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
        LineJoinMode = Enum.LineJoinMode.Round;
        Parent = Instance;
    });

    if ColorKey then
        Library:AddToRegistry(Stroke, { Color = ColorKey });
    end;
    return Stroke;
end;

function Library:ApplyTextStroke(Inst)
    Inst.TextStrokeTransparency = 1;
end;

function Library:ApplyGlow(Inst)

end;

function Library:CreateLabel(Properties, IsHud)
    local _Instance = Library:Create('TextLabel', {
        BackgroundTransparency = 1;
        Font = Library.Font;
        TextColor3 = Library.FontColor;
        TextSize = Library.FontSize + 1;
        TextStrokeTransparency = 1;
    });
    Library:ApplyTextStroke(_Instance);

    Library:AddToRegistry(_Instance, {
        TextColor3 = 'FontColor';
    }, IsHud);
    return Library:Create(_Instance, Properties);
end;

function Library:MakeDraggable(Instance, Cutoff, IsWindow)
    Instance.Active = true;
    Instance.InputBegan:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
            if Library.ActivePopup then
                return;
            end;
            if IsWindow and (Instance:GetAttribute('Reveal') or 1) < 0.98 then
                return;
            end;
            local StartPos = Instance.Position
            local DragStart = Input.Position

            local Allowed = false
            if type(Cutoff) == 'function' then
                Allowed = Cutoff(Input) and true or false
            else
                Allowed = (DragStart.Y - Instance.AbsolutePosition.Y) <= (Cutoff or 40)
            end
            if not Allowed then
                return
            end

            local Dragging = true
            local HasMoved = false
            local Wireframe = nil
            local ChangedConn, EndedConn

            ChangedConn = InputService.InputChanged:Connect(function(Change)
                if Change.UserInputType == Enum.UserInputType.MouseMovement or Change == Input then
                    local Delta = Change.Position - DragStart

                    if IsWindow and Library.WireframeDrag then
                        if not HasMoved and Delta.Magnitude > 2 then
                            HasMoved = true

                            Wireframe = Library:Create("Frame", {
                                Size = Instance.Size,
                                Position = Instance.Position,
                                AnchorPoint = Instance.AnchorPoint,
                                BackgroundTransparency = 1,
                                Active = false,
                                ZIndex = 100000,
                                Parent = ScreenGui
                            })

                            Library:Create("UIStroke", {
                                Color = Color3.fromRGB(255, 255, 255),
                                Thickness = 1,
                                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                                Parent = Wireframe
                            })
                        end

                        if HasMoved and Wireframe then
                            Wireframe.Position = UDim2.new(
                                StartPos.X.Scale, StartPos.X.Offset + Delta.X,
                                StartPos.Y.Scale, StartPos.Y.Offset + Delta.Y
                            )
                        end
                    else
                        Instance.Position = UDim2.new(
                            StartPos.X.Scale, StartPos.X.Offset + Delta.X,
                            StartPos.Y.Scale, StartPos.Y.Offset + Delta.Y
                        )
                    end
                end
            end)

            EndedConn = InputService.InputEnded:Connect(function(EndInput)
                if EndInput == Input or EndInput.UserInputType == Enum.UserInputType.Touch then
                    Dragging = false
                    ChangedConn:Disconnect()
                    EndedConn:Disconnect()

                    if IsWindow and Library.WireframeDrag and HasMoved and Wireframe then
                        Instance.Position = Wireframe.Position

                        Wireframe:Destroy()
                        Wireframe = nil
                    end
                end
            end)
        end
    end)
end;

function Library:MakeResizable(Instance, MinSize, MaxSize)
    MinSize = MinSize or Vector2.new(400, 300)
    MaxSize = MaxSize or Vector2.new(1400, 1000)

    local Grip = Library:Create('TextButton', {
        Name = 'ResizeGrip',
        Text = '',
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.new(1, -16, 1, -16),
        ZIndex = 25,
        Parent = Instance,
    })

    Grip.InputBegan:Connect(function(Input)
        if Input.UserInputType ~= Enum.UserInputType.MouseButton1
            and Input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        if Library.ActivePopup then
            return
        end
        if (Instance:GetAttribute('Reveal') or 1) < 0.98 then
            return
        end

        local StartPos = Instance.Position
        local Anchor = Instance.AnchorPoint
        local StartAbs = Instance.AbsoluteSize
        local StartW, StartH = StartAbs.X, StartAbs.Y
        local DragStart = Input.Position
        local Wireframe = nil
        local ChangedConn, EndedConn

        local function ApplySize(NewW, NewH)
            local SizeX, SizeY = NewW, NewH
            if Library.WireframeDrag then
                if not Wireframe then
                    Wireframe = Library:Create('Frame', {
                        Size = Instance.Size,
                        Position = Instance.Position,
                        AnchorPoint = Instance.AnchorPoint,
                        BackgroundTransparency = 1,
                        Active = false,
                        ZIndex = 100000,
                        Parent = ScreenGui,
                    })
                    Library:Create('UIStroke', {
                        Color = Color3.fromRGB(255, 255, 255),
                        Thickness = 1,
                        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                        Parent = Wireframe,
                    })
                end
                Wireframe.Position = UDim2.new(
                    StartPos.X.Scale, StartPos.X.Offset + Anchor.X * (SizeX - StartW),
                    StartPos.Y.Scale, StartPos.Y.Offset + Anchor.Y * (SizeY - StartH)
                )
                Wireframe.Size = UDim2.fromOffset(SizeX, SizeY)
            else
                Instance.Size = UDim2.fromOffset(SizeX, SizeY)
                Instance.Position = UDim2.new(
                    StartPos.X.Scale, StartPos.X.Offset + Anchor.X * (SizeX - StartW),
                    StartPos.Y.Scale, StartPos.Y.Offset + Anchor.Y * (SizeY - StartH)
                )
            end
        end

        ChangedConn = InputService.InputChanged:Connect(function(Change)
            if Change.UserInputType ~= Enum.UserInputType.MouseMovement and Change ~= Input then
                return
            end

            local Delta = Change.Position - DragStart
            local NewW = math.clamp(StartW + Delta.X, MinSize.X, MaxSize.X)
            local NewH = math.clamp(StartH + Delta.Y, MinSize.Y, MaxSize.Y)
            ApplySize(NewW, NewH)
        end)

        EndedConn = InputService.InputEnded:Connect(function(EndInput)
            if EndInput ~= Input and EndInput.UserInputType ~= Enum.UserInputType.Touch then
                return
            end

            ChangedConn:Disconnect()
            EndedConn:Disconnect()

            if Library.WireframeDrag and Wireframe then
                Instance.Position = Wireframe.Position
                Instance.Size = Wireframe.Size
                Wireframe:Destroy()
                Wireframe = nil
            end
        end)
    end)
end;

function Library:AddToolTip(InfoStr, HoverInstance)
    local X, Y = Library:GetTextBounds(InfoStr, Library.Font, Library.FontSize - 1);
    local Tooltip = Library:Create('Frame', {
        BackgroundColor3 = Library.BackgroundColor,
        BackgroundTransparency = 1 - 225 / 255,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(X + 14, Y + 9),
        ZIndex = 950,
        Parent = Library.ScreenGui,

        Visible = false,
    });
    Library:AddCorner(Tooltip, 6);

    local Label = Library:CreateLabel({
        Position = UDim2.fromOffset(7, 4),
        Size = UDim2.fromOffset(X, Y);
        TextSize = Library.FontSize - 1;
        Text = InfoStr,
        TextColor3 = Library.FontColor,
        TextXAlignment = Enum.TextXAlignment.Left;
        ZIndex = Tooltip.ZIndex + 1,

        Parent = Tooltip;
    });
    Library:AddToRegistry(Tooltip, {
        BackgroundColor3 = 'BackgroundColor';
    });
    Library:AddToRegistry(Label, {
        TextColor3 = 'FontColor',
    });
    local IsHovering = false

    HoverInstance.MouseEnter:Connect(function()
        if Library:MouseIsOverOpenedFrame(HoverInstance) then
            return
        end

        IsHovering = true

        Tooltip.Position = UDim2.fromOffset(Mouse.X + 15, Mouse.Y + 12)
        Tooltip.Visible = true

        while IsHovering do
            RunService.Heartbeat:Wait()
            Tooltip.Position = UDim2.fromOffset(Mouse.X + 15, Mouse.Y + 12)
        end
    end)

    HoverInstance.MouseLeave:Connect(function()
        IsHovering = false
        Tooltip.Visible = false
    end)
end

function Library:OnHighlight(HighlightInstance, Instance, Properties, PropertiesDefault)
    HighlightInstance.MouseEnter:Connect(function()
        local Reg = Library.RegistryMap[Instance];

        for Property, ColorIdx in next, Properties do
            Instance[Property] = Library[ColorIdx] or ColorIdx;

            if Reg and Reg.Properties[Property] then
                Reg.Properties[Property] = ColorIdx;
            end;
        end;
    end)

    HighlightInstance.MouseLeave:Connect(function()
        local Reg = Library.RegistryMap[Instance];

        for Property, ColorIdx in next, PropertiesDefault do
            Instance[Property] = Library[ColorIdx] or ColorIdx;

            if Reg and Reg.Properties[Property] then
                Reg.Properties[Property] = ColorIdx;
            end;
        end;
    end)
end;

function Library:MouseIsOverOpenedFrame(Instance)
    if Library.ActiveBindOverlay ~= nil or Library.ListeningBind ~= nil or Library.ActiveKeybind ~= nil then
        return true;
    end;
    if Library:IsBlockedByPopup(Instance) then
        return true;
    end;
    for Frame, _ in next, Library.OpenedFrames do
        local AbsPos, AbsSize = Frame.AbsolutePosition, Frame.AbsoluteSize;
        if Mouse.X >= AbsPos.X and Mouse.X <= AbsPos.X + AbsSize.X
            and Mouse.Y >= AbsPos.Y and Mouse.Y <= AbsPos.Y + AbsSize.Y then

            return true;
        end;
    end;
end;

function Library:IsMouseOverFrame(Frame)
    local AbsPos, AbsSize = Frame.AbsolutePosition, Frame.AbsoluteSize;
    if Mouse.X >= AbsPos.X and Mouse.X <= AbsPos.X + AbsSize.X
        and Mouse.Y >= AbsPos.Y and Mouse.Y <= AbsPos.Y + AbsSize.Y then

        return true;
    end;
end;

function Library:IsInsidePopup(Instance)
    local Current = Instance;
    while Current and Current ~= Library.ScreenGui do
        if Current:GetAttribute('PopupLayer') then
            return true;
        end;
        Current = Current.Parent;
    end;
    return false;
end;

function Library:IsBlockedByPopup(Instance)
    if Library.ActivePopup == nil then
        return false;
    end;
    if Instance and Library:IsInsidePopup(Instance) then
        return false;
    end;
    return true;
end;

function Library:RaiseZLayer(Root, Base, Key)
    if not Root then return end;
    Base = Base or 900;
    Key = Key or 'PopupOverlayZ';
    local function Raise(Inst)
        if not Inst:IsA('GuiObject') then return end;
        if Inst:GetAttribute(Key) then return end;
        Inst:SetAttribute(Key, true);
        Inst.ZIndex = Base + math.max(1, tonumber(Inst.ZIndex) or 1);
    end;
    Raise(Root);
    for _, Descendant in ipairs(Root:GetDescendants()) do
        Raise(Descendant);
    end;
end;

function Library:UpdateDependencyBoxes()
    for _, Depbox in next, Library.DependencyBoxes do
        Depbox:Update();
    end;
end;

function Library:MapValue(Value, MinA, MaxA, MinB, MaxB)
    return (1 - ((Value - MinA) / (MaxA - MinA))) * MinB + ((Value - MinA) / (MaxA - MinA)) * MaxB;
end;

function Library:GetTextBounds(Text, Font, Size, Resolution)
    local Bounds = TextService:GetTextSize(Text, Size, Font, Resolution or Vector2.new(1920, 1080))
    return Bounds.X, Bounds.Y
end;

function Library:GetDarkerColor(Color)
    local H, S, V = Color3.toHSV(Color);
    return Color3.fromHSV(H, S, V / 1.5);
end;

function Library:LightenColor(Color, Factor)
    return Color3.new(
        math.clamp(Color.R * Factor, 0, 1),
        math.clamp(Color.G * Factor, 0, 1),
        math.clamp(Color.B * Factor, 0, 1)
    );
end;

Library.AccentColorDark = Library:GetDarkerColor(Library.AccentColor);

Library.ThemePresets = {
    {
        Name = 'Default';
        Accent = Color3.fromRGB(173, 192, 255);
        Main = Color3.fromRGB(17, 17, 17);
        Background = Color3.fromRGB(31, 31, 35);
        Font = Color3.fromRGB(221, 229, 255);
    };
    {
        Name = 'Purple';
        Accent = Color3.fromRGB(190, 164, 255);
        Main = Color3.fromRGB(18, 17, 23);
        Background = Color3.fromRGB(34, 31, 43);
        Font = Color3.fromRGB(235, 229, 255);
    };
    {
        Name = 'Mint';
        Accent = Color3.fromRGB(122, 224, 181);
        Main = Color3.fromRGB(14, 20, 19);
        Background = Color3.fromRGB(25, 39, 35);
        Font = Color3.fromRGB(222, 246, 238);
    };
    {
        Name = 'Orange';
        Accent = Color3.fromRGB(255, 171, 112);
        Main = Color3.fromRGB(22, 17, 15);
        Background = Color3.fromRGB(43, 32, 26);
        Font = Color3.fromRGB(255, 232, 214);
    };
    {
        Name = 'Gray';
        Accent = Color3.fromRGB(210, 214, 224);
        Main = Color3.fromRGB(18, 18, 20);
        Background = Color3.fromRGB(35, 35, 39);
        Font = Color3.fromRGB(232, 235, 242);
    };
};

function Library:RefreshThemeSwatches()
    for Idx, Swatch in next, Library.ThemeSwatches do
        if Swatch.Ring and Swatch.Ring.Parent then
            local Active = (Idx == Library.ThemePresetIndex);
            Swatch.Ring.Visible = Active;
            if Swatch.Anim then

                Swatch.Anim.Target = (Active or Swatch.Hovered) and 1 or 0;
            end;
        end;
    end;
end;

function Library:ApplyThemePreset(Index, NoSave)
    local Preset = Library.ThemePresets[Index];
    if not Preset then
        return;
    end;

    Library.ThemePresetIndex = Index;
    Library.AccentColor = Preset.Accent;
    Library.MainColor = Preset.Main;
    Library.BackgroundColor = Preset.Background;
    Library.FontColor = Preset.Font;
    Library.OutlineColor = Preset.Main:Lerp(Preset.Accent, 0.10);
    Library.AccentColorDark = Library:GetDarkerColor(Preset.Accent);

    Library:UpdateColorsUsingRegistry();
    Library:RefreshThemeSwatches();

    if not NoSave then
        Library:AttemptSave();
    end;
end;

function Library:AddToRegistry(Instance, Properties, IsHud)
    local Idx = #Library.Registry + 1;
    local Data = {
        Instance = Instance;
        Properties = Properties;
        Idx = Idx;
    };

    table.insert(Library.Registry, Data);
    Library.RegistryMap[Instance] = Data;

    if IsHud then
        table.insert(Library.HudRegistry, Data);
    end;
end;

function Library:RemoveFromRegistry(Instance)
    local Data = Library.RegistryMap[Instance];

    if Data then
        for Idx = #Library.Registry, 1, -1 do
            if Library.Registry[Idx] == Data then
                table.remove(Library.Registry, Idx);
            end;
        end;

        for Idx = #Library.HudRegistry, 1, -1 do
            if Library.HudRegistry[Idx] == Data then
                table.remove(Library.HudRegistry, Idx);
            end;
        end;

        Library.RegistryMap[Instance] = nil;
    end;
end;

function Library:UpdateColorsUsingRegistry()
    for Idx, Object in next, Library.Registry do
        for Property, ColorIdx in next, Object.Properties do
            if type(ColorIdx) == 'string' then
                Object.Instance[Property] = Library[ColorIdx];
            elseif type(ColorIdx) == 'function' then
                Object.Instance[Property] = ColorIdx()
            end
        end;
    end;

    for _, Animation in next, Library.Animations do
        if Animation.OnUpdate then
            Animation.OnUpdate(Animation.Value);
        end;
    end;
end;

function Library:GiveSignal(Signal)
    table.insert(Library.Signals, Signal)
end

function Library:Unload()
     if Library.DestroyAllBlurModules then
        Library:DestroyAllBlurModules();
    end;

    for Idx = #Library.Signals, 1, -1 do
        local Connection = table.remove(Library.Signals, Idx)
        Connection:Disconnect()
    end

    if Library.OnUnload then
        Library.OnUnload()
    end

    Library._unloaded = true
    ScreenGui:Destroy()
end

function Library:OnUnload(Callback)
    Library.OnUnload = Callback
end

Library:GiveSignal(ScreenGui.DescendantRemoving:Connect(function(Instance)
    if Library.RegistryMap[Instance] then
        Library:RemoveFromRegistry(Instance);
    end;
end))

Library.ListeningBadgeRect = nil;
Library.BindOverlayUI = nil;

function Library:IsBindOverlayBlocking()
    return Library.ActiveBindOverlay ~= nil;
end;

function Library:IsPointerInBindOverlay(X, Y)
    local Overlay = Library.ActiveBindOverlay;
    if not Overlay then
        return false;
    end;
    return PointInRect(X, Y, Overlay.X, Overlay.Y, 150, 80);
end;

function Library:CancelKeybindCapture()
    if Library.ActiveKeybind then
        local KeyPicker = Library.ActiveKeybind;
        Library.ActiveKeybind = nil;
        if KeyPicker.RefreshWaitVisual then
            KeyPicker:RefreshWaitVisual();
        end;
    end;
    if Library.ListeningBind then
        local Bind = Library.ListeningBind;
        Library.ListeningBind = nil;
        Library.ListeningBadgeRect = nil;
        if Bind.Owner and Bind.Owner.UpdateBindVisual then
            Bind.Owner:UpdateBindVisual();
        end;
    end;
end;

function Library:FinishKeybindCapture(KeyPicker, Token)
    if Library.ActiveKeybind ~= KeyPicker then
        return;
    end;
    Library.ActiveKeybind = nil;
    if KeyPicker.ApplyCapturedKey then
        KeyPicker:ApplyCapturedKey(Token);
    end;
    if KeyPicker.RefreshWaitVisual then
        KeyPicker:RefreshWaitVisual();
    end;
end;

local function EnsureBindOverlayUI()
    if Library.BindOverlayUI then
        return Library.BindOverlayUI;
    end;
    local Root = Library:Create('Frame', {
        Name = 'BindOverlay';
        Active = true;
        BackgroundColor3 = Library.BackgroundColor;
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(0, 0);
        Size = UDim2.fromOffset(150, 0);
        Visible = false;
        ClipsDescendants = true;
        ZIndex = 51000;
        Parent = ScreenGui;
    });
    Library:AddCorner(Root, Library.Rounding.Popup);
    local UI = { Root = Root; Items = {}; X = 0; Y = 0; };
    for Index = 0, 2 do
        local Item = Library:Create('Frame', {
            Name = 'Item' .. Index;
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(4, 4 + Index * 24);
            Size = UDim2.fromOffset(142, 24);
            ZIndex = 51001;
            Parent = Root;
        });
        local Hover = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.fromScale(1, 1);
            Visible = false;
            ZIndex = 51002;
            Parent = Item;
        });
        local HoverSquare;
        if Index == 0 or Index == 2 then
            Library:AddCorner(Hover, Library.Rounding.Popup);
            HoverSquare = Library:Create('Frame', {
                BackgroundColor3 = Library.MainColor;
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Position = Index == 0 and UDim2.new(0, 0, 1, -8) or UDim2.fromOffset(0, 0);
                Size = UDim2.new(1, 0, 0, 8);
                ZIndex = 51002;
                Parent = Hover;
            });
        end;
        local Pulse, PulseSquare;
        if Index == 0 then
            Pulse = Library:Create('Frame', {
                BackgroundColor3 = Library.AccentColor;
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Size = UDim2.fromScale(1, 1);
                Visible = false;
                ZIndex = 51003;
                Parent = Item;
            });
            Library:AddCorner(Pulse, Library.Rounding.Popup);
            PulseSquare = Library:Create('Frame', {
                BackgroundColor3 = Library.AccentColor;
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Position = UDim2.new(0, 0, 1, -8);
                Size = UDim2.new(1, 0, 0, 8);
                ZIndex = 51003;
                Parent = Pulse;
            });
        end;
        local LeftLabel, RightLabel;
        if Index == 2 then
            LeftLabel = Library:CreateLabel({
                Size = UDim2.fromScale(1, 1);
                TextSize = Library.FontSize;
                Text = 'clear bind';
                TextWrapped = false;
                TextXAlignment = Enum.TextXAlignment.Center;
                TextYAlignment = Enum.TextYAlignment.Center;
                ZIndex = 51004;
                Parent = Item;
            });
            Library:RemoveFromRegistry(LeftLabel);
        else
            LeftLabel = Library:CreateLabel({
                Position = UDim2.fromOffset(8, 0);
                Size = UDim2.new(1, -16, 1, 0);
                TextSize = Library.FontSize;
                Text = Index == 0 and 'key' or 'mode';
                TextWrapped = false;
                TextXAlignment = Enum.TextXAlignment.Left;
                TextYAlignment = Enum.TextYAlignment.Center;
                ZIndex = 51004;
                Parent = Item;
            });
            Library:RemoveFromRegistry(LeftLabel);
            RightLabel = Library:CreateLabel({
                Position = UDim2.fromOffset(8, 0);
                Size = UDim2.new(1, -16, 1, 0);
                TextSize = Library.FontSize;
                Text = '';
                TextWrapped = false;
                TextXAlignment = Enum.TextXAlignment.Right;
                TextYAlignment = Enum.TextYAlignment.Center;
                ZIndex = 51004;
                Parent = Item;
            });
            Library:RemoveFromRegistry(RightLabel);
        end;
        UI.Items[Index + 1] = {
            Frame = Item;
            Hover = Hover;
            HoverSquare = HoverSquare;
            Pulse = Pulse;
            PulseSquare = PulseSquare;
            LeftLabel = LeftLabel;
            RightLabel = RightLabel;
        };
    end;

    local Overlay = {
        UI = UI;
        Bind = nil;
        Anchor = nil;
        X = 0;
        Y = 0;
        Closing = false;
        Listening = false;
        Active = false;
        OpenAnim = 0;
        ItemAnims = { 0, 0, 0 };
        HoverAnims = { 0, 0, 0 };
        ListenPulse = 0;
    };
    Library.BindOverlayUI = Overlay;

    Library:CreateTicker(function(_, Delta)
        if not Overlay.Active then
            return;
        end;
        Delta = Delta or 0;
        local UI = Overlay.UI;
        local RootFrame = UI.Root;
        if not Overlay.Closing and Overlay.Anchor and not Library:IsAncestorVisible(Overlay.Anchor) then
            Overlay.Closing = true;
            Overlay.Listening = false;
        end;
        local Speed = Overlay.Closing and 18 or 16;
        local Target = Overlay.Closing and 0 or 1;
        Overlay.OpenAnim = Overlay.OpenAnim + (Target - Overlay.OpenAnim) * math.min(Speed * Delta, 1);
        if Overlay.OpenAnim < 0.01 and Overlay.Closing then
            Overlay.OpenAnim = 0;
            Overlay.Active = false;
            Overlay.Closing = false;
            Overlay.Listening = false;
            Overlay.Bind = nil;
            Overlay.Anchor = nil;
            RootFrame.Visible = false;
            if Library.ActiveBindOverlay == Overlay then
                Library.ActiveBindOverlay = nil;
            end;
            return;
        end;
        local EaseT = Library:OutCubic(Overlay.OpenAnim);
        local AlphaMult = EaseT;
        local AnimatedH = 80 * EaseT;
        RootFrame.Visible = true;
        RootFrame.Position = UDim2.fromOffset(Overlay.X, Overlay.Y);
        RootFrame.Size = UDim2.fromOffset(150, math.max(0.01, AnimatedH));
        RootFrame.BackgroundColor3 = Library.BackgroundColor;
        RootFrame.BackgroundTransparency = 1 - (170 / 255) * AlphaMult;

        local Bind = Overlay.Bind;
        local KeyText = Overlay.Listening and '...' or (Bind and BindKeyName(Bind.Key) or 'none');
        local ModeText = Bind and BindModeName(Bind.Mode) or 'toggle';
        local MX, MY = Library:GetPointerPosition();
        if Overlay.Listening then
            Overlay.ListenPulse = Overlay.ListenPulse + Delta * 3;
            if Overlay.ListenPulse > 6.28318 then
                Overlay.ListenPulse = Overlay.ListenPulse - 6.28318;
            end;
        end;
        for Index = 1, 3 do
            local ItemIndex = Index - 1;
            local Item = UI.Items[Index];
            local ItemDelay = ItemIndex * 0.05;
            local ItemProgress = math.clamp(Overlay.OpenAnim - ItemDelay, 0, 1) / (1 - math.min(ItemDelay, 0.25));
            local IA = math.min(Overlay.ItemAnims[Index] + 20 * Delta, ItemProgress);
            Overlay.ItemAnims[Index] = IA;
            local ItemEase = Library:OutCubic(IA);
            local ItemAlpha = ItemEase * AlphaMult;
            local Slide = (1 - ItemEase) * 6;
            local ItemX = Overlay.X + 4;
            local ItemY = Overlay.Y + 4 + ItemIndex * 24;
            local IsHovered = not Overlay.Closing
                and PointInRect(MX, MY, ItemX, ItemY, 142, 24)
                and not (Overlay.Listening and ItemIndex ~= 0);
            local HA = Overlay.HoverAnims[Index];
            HA = HA + ((IsHovered and 1 or 0) - HA) * math.min(18 * Delta, 1);
            Overlay.HoverAnims[Index] = HA;
            Item.Frame.Position = UDim2.fromOffset(4, 4 + ItemIndex * 24 + Slide);
            local HoverAlpha = (120 / 255) * ItemAlpha * HA;
            local HoverVisible = HA > 0.01;
            Item.Hover.Visible = HoverVisible;
            Item.Hover.BackgroundColor3 = Library.MainColor;
            Item.Hover.BackgroundTransparency = 1 - HoverAlpha;
            if Item.HoverSquare then
                Item.HoverSquare.Visible = HoverVisible;
                Item.HoverSquare.BackgroundColor3 = Library.MainColor;
                Item.HoverSquare.BackgroundTransparency = 1 - HoverAlpha;
            end;
            if ItemIndex == 0 then
                local Listening = Overlay.Listening;
                local Pulse = math.sin(Overlay.ListenPulse) * 0.5 + 0.5;
                local PulseAlpha = (30 / 255) * ItemAlpha * (0.5 + 0.5 * Pulse);
                Item.Pulse.Visible = Listening;
                Item.Pulse.BackgroundColor3 = Library.AccentColor;
                Item.Pulse.BackgroundTransparency = 1 - PulseAlpha;
                Item.PulseSquare.Visible = Listening;
                Item.PulseSquare.BackgroundColor3 = Library.AccentColor;
                Item.PulseSquare.BackgroundTransparency = 1 - PulseAlpha;
            end;
            local Left = Item.LeftLabel;
            if ItemIndex == 2 then
                local Col = Library.AccentColor:Lerp(Library.FontColor, HA);
                local Alpha = (82 + (235 - 82) * HA) * ItemAlpha;
                Left.TextColor3 = Col;
                Left.TextTransparency = 1 - Alpha / 255;
            else
                Left.TextColor3 = Library.AccentColor;
                Left.TextTransparency = 1 - (82 / 255) * ItemAlpha;
                local Right = Item.RightLabel;
                local IsWaiting = ItemIndex == 0 and Overlay.Listening;
                local ValueText = ItemIndex == 0 and KeyText or ModeText;
                Right.Text = ValueText;
                local BaseColor = IsWaiting and Library.AccentColor or Library.FontColor;
                local BaseAlpha = IsWaiting and 255 or 235;
                local LightColor = Color3.fromRGB(
                    math.clamp(math.floor(BaseColor.R * 255 * 1.3), 0, 255),
                    math.clamp(math.floor(BaseColor.G * 255 * 1.3), 0, 255),
                    math.clamp(math.floor(BaseColor.B * 255 * 1.3), 0, 255)
                );
                Right.TextColor3 = BaseColor:Lerp(LightColor, HA);
                Right.TextTransparency = 1 - (BaseAlpha * ItemAlpha) / 255;
            end;
        end;
    end);
    return Overlay;
end;

function Library:OpenBindOverlay(Bind, X, Y, Anchor)
    if not Bind or Library.ActiveBindOverlay then
        return;
    end;
    local Overlay = EnsureBindOverlayUI();
    if Overlay.Active then
        Overlay.Closing = true;
        Overlay.Listening = false;
        Overlay.Bind = nil;
    end;
    Overlay.Bind = Bind;
    Overlay.Anchor = Anchor;
    Overlay.X = math.clamp(X, 0, math.max(0, (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X or 1920) - 150));
    Overlay.Y = math.clamp(Y, 0, math.max(0, (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.Y or 1080) - 80));
    Overlay.Closing = false;
    Overlay.Listening = false;
    Overlay.Active = true;
    Overlay.OpenAnim = 0;
    Overlay.ListenPulse = 0;
    Overlay.ItemAnims = { 0, 0, 0 };
    Overlay.HoverAnims = { 0, 0, 0 };
    Library.ActiveBindOverlay = Overlay;
    return Overlay;
end;

function Library:CloseBindOverlay()
    local Overlay = Library.ActiveBindOverlay;
    if not Overlay then
        return;
    end;
    Overlay.Closing = true;
    Overlay.Listening = false;
end;

function Library.HandleBindInput(Input, Processed)
    local UIT = Input.UserInputType;
    local X, Y = InputPosition(Input);
    local IsLMB = UIT == Enum.UserInputType.MouseButton1 or UIT == Enum.UserInputType.Touch;
    local IsRMB = UIT == Enum.UserInputType.MouseButton2;
    local IsKeyboard = UIT == Enum.UserInputType.Keyboard;

    local Overlay = Library.ActiveBindOverlay;
    if Overlay then
        local UI = Overlay.UI;
        local InPopup = PointInRect(X, Y, Overlay.X, Overlay.Y, 150, 80);
        if Overlay.Closing then
            if IsLMB or IsRMB then
                Library.ConsumedInput = true;
            end;
            return;
        end;
        if Overlay.Listening then
            if IsLMB then
                Library.ConsumedInput = true;
                if not InPopup then
                    Overlay.Listening = false;
                end;
                return;
            elseif IsRMB then
                Library.ConsumedInput = true;
                if Overlay.Bind then
                    Library:SetBindKey(Overlay.Bind, 'rmb');
                end;
                Overlay.Listening = false;
                return;
            elseif IsKeyboard then
                Library.ConsumedInput = true;
                local Token = TokenFromInput(Input);
                if Token == 'esc' then
                    Token = nil;
                end;
                if Overlay.Bind then
                    Library:SetBindKey(Overlay.Bind, Token);
                    if Token == nil then
                        Overlay.Bind.Active = false;
                    end;
                end;
                Overlay.Listening = false;
                return;
            end;
            Library.ConsumedInput = true;
            return;
        end;
        if IsLMB or IsRMB then
            Library.ConsumedInput = true;
            if not InPopup then
                Overlay.Closing = true;
                return;
            end;
            if IsRMB then
                return;
            end;
            for ItemIndex = 0, 2 do
                if PointInRect(X, Y, Overlay.X + 4, Overlay.Y + 4 + ItemIndex * 24, 142, 24) then
                    if ItemIndex == 0 then
                        Overlay.Listening = true;
                    elseif ItemIndex == 1 then
                        if Overlay.Bind then
                            Library:CycleBindMode(Overlay.Bind);
                        end;
                    elseif ItemIndex == 2 then
                        if Overlay.Bind then
                            Library:SetBindKey(Overlay.Bind, nil);
                            Overlay.Bind.Active = false;
                            Library:SetBindMode(Overlay.Bind, 'toggle');
                        end;
                        Overlay.Closing = true;
                    end;
                    return;
                end;
            end;
            return;
        end;
        if IsKeyboard then
            Library.ConsumedInput = true;
        end;
        return;
    end;

    local KeyPicker = Library.ActiveKeybind;
    if KeyPicker then
        if IsLMB then
            local Button = KeyPicker.Button;
            local Inside = false;
            if Button then
                local Pos, Size = Button.AbsolutePosition, Button.AbsoluteSize;
                Inside = PointInRect(X, Y, Pos.X, Pos.Y, Size.X, Size.Y);
            end;
            if not Inside then
                Library.ConsumedInput = true;
                Library:FinishKeybindCapture(KeyPicker, 'lmb');
            end;
            return;
        elseif IsRMB then
            Library.ConsumedInput = true;
            Library:FinishKeybindCapture(KeyPicker, 'rmb');
            return;
        elseif IsKeyboard then
            Library.ConsumedInput = true;
            local Token = TokenFromInput(Input);
            if Token == 'esc' then
                Token = nil;
            end;
            Library:FinishKeybindCapture(KeyPicker, Token);
            return;
        end;
        return;
    end;

    local ListeningBind = Library.ListeningBind;
    if ListeningBind then
        local Owner = ListeningBind.Owner;
        local function Refresh()
            if Owner and Owner.UpdateBindVisual then
                Owner:UpdateBindVisual();
            end;
        end;
        if IsLMB then
            local R = Library.ListeningBadgeRect;
            local InBadge = R and PointInRect(X, Y, R.X, R.Y, R.W, R.H);
            Library.ConsumedInput = true;
            if not InBadge then
                Library.ListeningBind = nil;
                Library.ListeningBadgeRect = nil;
                Refresh();
            end;
            return;
        elseif IsRMB then
            Library.ConsumedInput = true;
            Library.ListeningBind = nil;
            Library.ListeningBadgeRect = nil;
            Library:SetBindKey(ListeningBind, 'rmb');
            Refresh();
            return;
        elseif IsKeyboard then
            Library.ConsumedInput = true;
            Library.ListeningBind = nil;
            Library.ListeningBadgeRect = nil;
            local Token = TokenFromInput(Input);
            if Token == 'esc' then
                Token = nil;
            end;
            Library:SetBindKey(ListeningBind, Token);
            if Token == nil then
                ListeningBind.Active = false;
            end;
            Refresh();
            return;
        end;
        return;
    end;
end;

InputService.InputBegan:Connect(function(Input, Processed)
    Library.HandleBindInput(Input, Processed);
end);

local BaseAddons = {};
do
    local Funcs = {};

    function Funcs:AddColorPicker(Idx, Info)
        local ToggleLabel = self.TextLabel;
        assert(Info.Default, 'AddColorPicker: Missing default value.');

        local ColorPicker = {
            Value = Info.Default;
            Default = Info.Default;
            Transparency = Info.Transparency or 0;
            DefaultTransparency = Info.Transparency or 0;
            Type = 'ColorPicker';
            Title = type(Info.Title) == 'string' and Info.Title or 'Color picker',
            Callback = Info.Callback or function(Color) end;
        };

        function ColorPicker:SetHSVFromRGB(Color)
            local H, S, V = Color3.toHSV(Color);
            ColorPicker.Hue = H;
            ColorPicker.Sat = S;
            ColorPicker.Vib = V;
        end;

        ColorPicker:SetHSVFromRGB(ColorPicker.Value);
        local DisplayFrame = Library:Create('Frame', {
            BackgroundColor3 = ColorPicker.Value;
            BorderSizePixel = 0;
            Size = UDim2.new(0, 26, 0, 16);
            ZIndex = 6;
            Parent = ToggleLabel;
        });
        Library:AddCorner(DisplayFrame, 4);
        local CheckerFrame = Library:Create('ImageLabel', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Position = UDim2.new(0, 1, 0, 1);
            Size = UDim2.new(1, -2, 1, -2);
            ZIndex = 5;
            Image = 'http://www.roblox.com/asset/?id=12977615774';
            Visible = not not Info.Transparency;
            Parent = DisplayFrame;
        });
        Library:AddCorner(CheckerFrame, 3);

        local PickerW = Info.Transparency and 208 or 186;
        local PickerFrameOuter = Library:Create('Frame', {
            Name = 'Color';
            Active = true;
            BackgroundColor3 = Library.BackgroundColor;
            BackgroundTransparency = Library.Transparency.Popup;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(DisplayFrame.AbsolutePosition.X, DisplayFrame.AbsolutePosition.Y + DisplayFrame.AbsoluteSize.Y + 2),
            Size = UDim2.fromOffset(PickerW, 208);
            Visible = false;
            ClipsDescendants = true;
            ZIndex = 15;
            Parent = ScreenGui,
        });
        Library:AddCorner(PickerFrameOuter, Library.Rounding.Popup);
        Library:AddToRegistry(PickerFrameOuter, { BackgroundColor3 = 'BackgroundColor'; });
        DisplayFrame:GetPropertyChangedSignal('AbsolutePosition'):Connect(function()
            PickerFrameOuter.Position = UDim2.fromOffset(DisplayFrame.AbsolutePosition.X, DisplayFrame.AbsolutePosition.Y + DisplayFrame.AbsoluteSize.Y + 2);
        end)
        PickerFrameOuter:GetPropertyChangedSignal('Visible'):Connect(function()
            if PickerFrameOuter.Visible then
                Library.OpenedFrames[PickerFrameOuter] = true;
            else
                Library.OpenedFrames[PickerFrameOuter] = nil;
            end;
        end);

        local PickerFrameInner = Library:Create('Frame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 16;
            Parent = PickerFrameOuter;
        });
        local Highlight = Library:Create('Frame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(0, 0, 0, 0);
            ZIndex = 17;
            Parent = PickerFrameInner;
        });
        local SatVibMapOuter = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Position = UDim2.new(0, 8, 0, 8);
            Size = UDim2.new(0, 170, 0, 170);
            ZIndex = 17;
            Parent = PickerFrameInner;
        });
        Library:AddCorner(SatVibMapOuter, 4);
        local SatVibMapInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 18;
            ClipsDescendants = true;
            Parent = SatVibMapOuter;
        });
        Library:AddCorner(SatVibMapInner, 4);
        local SatVibMap = Library:Create('ImageLabel', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 18;
            Image = 'rbxassetid://4155801252';
            Parent = SatVibMapInner;
        });
        Library:AddCorner(SatVibMap, 4);
        local CursorOuter = Library:Create('ImageLabel', {
            AnchorPoint = Vector2.new(0.5, 0.5);
            Size = UDim2.new(0, 6, 0, 6);
            BackgroundTransparency = 1;
            Image = 'http://www.roblox.com/asset/?id=9619665977';
            ImageColor3 = Color3.new(0, 0, 0);
            ZIndex = 19;
            Parent = SatVibMap;
        });
        local CursorInner = Library:Create('ImageLabel', {
            Size = UDim2.new(0, CursorOuter.Size.X.Offset - 2, 0, CursorOuter.Size.Y.Offset - 2);
            Position = UDim2.new(0, 1, 0, 1);
            BackgroundTransparency = 1;
            Image = 'http://www.roblox.com/asset/?id=9619665977';
            ZIndex = 20;
            Parent = CursorOuter;
        })

        local HueSelectorOuter = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Position = UDim2.new(0, 8, 0, 186);
            Size = UDim2.new(0, 170, 0, 14);
            ZIndex = 17;
            Parent = PickerFrameInner;
        });
        Library:AddCorner(HueSelectorOuter, 4);

        local HueSelectorInner = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 18;
            Parent = HueSelectorOuter;
        });
        Library:AddCorner(HueSelectorInner, 4);

        local HueCursor = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            AnchorPoint = Vector2.new(0.5, 0.5);
            BorderSizePixel = 0;
            Position = UDim2.new(0, 0, 0.5, 0);
            Size = UDim2.new(0, 4, 0, 18);
            ZIndex = 19;
            Parent = HueSelectorInner;
        });
        Library:AddCorner(HueCursor, 2);
        local HueCursorStroke = Library:Create('UIStroke', {
            Color = Color3.new(0, 0, 0);
            Transparency = 120 / 255;
            Thickness = 1;
            Parent = HueCursor;
        });

        local HueBoxOuter = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Position = UDim2.fromOffset(8, 230),
            Size = UDim2.fromOffset(104, 24),
            Visible = false;
            ZIndex = 18,
            Parent = PickerFrameInner;
        });
        local HueBoxInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = Library.Transparency.Card;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 18,
            Parent = HueBoxOuter;
        });
        Library:AddCorner(HueBoxInner, 6);
        local HueBox = Library:Create('TextBox', {
            BackgroundTransparency = 1;
            Position = UDim2.new(0, 8, 0, 0);
            Size = UDim2.new(1, -12, 1, 0);
            Font = Library.Font;
            PlaceholderColor3 = Library.AccentColor;
            PlaceholderText = 'Hex color',
            Text = '#FFFFFF',
            TextColor3 = Library.FontColor;
            TextSize = Library.FontSize - 1;
            TextStrokeTransparency = 1;
            TextXAlignment = Enum.TextXAlignment.Center;
            ZIndex = 20,
            Parent = HueBoxInner;
        });

        local RgbBoxBase = Library:Create(HueBoxOuter:Clone(), {
            Position = UDim2.fromOffset(118, 230),
            Size = UDim2.fromOffset(104, 24),
            Parent = PickerFrameInner
        });
        local RgbBox = Library:Create(RgbBoxBase.Frame:FindFirstChild('TextBox'), {
            Text = '255, 255, 255',
            PlaceholderText = 'RGB color',
            TextColor3 = Library.FontColor
        });
        local TransparencyBoxOuter, TransparencyBoxInner, TransparencyCursor;

        if Info.Transparency then

            TransparencyBoxOuter = Library:Create('Frame', {
                BackgroundTransparency = 1;
                Position = UDim2.fromOffset(186, 8);
                Size = UDim2.fromOffset(14, 192);
                ZIndex = 19;
                ClipsDescendants = true;
                Parent = PickerFrameInner;
            });
            Library:AddCorner(TransparencyBoxOuter, 4);
            local TransparencyChecker = Library:Create('ImageLabel', {
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 1, 0);
                Image = 'http://www.roblox.com/asset/?id=12978095818';
                ZIndex = 19;
                Parent = TransparencyBoxOuter;
            });
            Library:AddCorner(TransparencyChecker, 4);
            TransparencyBoxInner = Library:Create('Frame', {
                BackgroundColor3 = ColorPicker.Value;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 1, 0);
                ZIndex = 20;
                Parent = TransparencyBoxOuter;
            });
            Library:AddCorner(TransparencyBoxInner, 4);
            local AlphaGradient = Library:Create('UIGradient', {
                Rotation = 90;
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(1, 1),
                });
                Parent = TransparencyBoxInner;
            });

            TransparencyCursor = Library:Create('Frame', {
                BackgroundColor3 = Color3.new(1, 1, 1);
                AnchorPoint = Vector2.new(0.5, 0.5);
                BorderSizePixel = 0;
                Size = UDim2.new(0, 18, 0, 4);
                ZIndex = 21;
                Parent = TransparencyBoxOuter;
            });
            Library:AddCorner(TransparencyCursor, 2);
            Library:Create('UIStroke', {
                Color = Color3.new(0, 0, 0);
                Transparency = 120 / 255;
                Thickness = 1;
                Parent = TransparencyCursor;
            });
        end;

        local DisplayLabel = Library:CreateLabel({
            Size = UDim2.new(1, -16, 0, 16);
            Position = UDim2.fromOffset(8, 7);
            Visible = false;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextSize = Library.FontSize - 1;
            Text = ColorPicker.Title,
            TextWrapped = false;
            TextTruncate = Enum.TextTruncate.AtEnd;
            ZIndex = 16;
            Parent = PickerFrameInner;
        });
        local ContextMenu = {}
        do
            ContextMenu.Options = {}
            ContextMenu.Container = Library:Create('Frame', {
                BorderColor3 = Color3.new(),
                ZIndex = 14,
                Visible = false,
                Parent = ScreenGui
            })

            ContextMenu.Inner = Library:Create('Frame', {
                BackgroundColor3 = Library.BackgroundColor;
                BackgroundTransparency = Library.Transparency.Popup;
                BorderSizePixel = 0;
                Size = UDim2.fromScale(1, 1);
                ZIndex = 15;
                Parent = ContextMenu.Container;
            });
            Library:AddCorner(ContextMenu.Inner, 8);
            Library:Create('UIListLayout', {
                Name = 'Layout',
                FillDirection = Enum.FillDirection.Vertical;
                SortOrder = Enum.SortOrder.LayoutOrder;
                Padding = UDim.new(0, 2);
                Parent = ContextMenu.Inner;
            });
            Library:Create('UIPadding', {
                Name = 'Padding',
                PaddingTop = UDim.new(0, 4),
                PaddingBottom = UDim.new(0, 4),
                PaddingLeft = UDim.new(0, 5),
                PaddingRight = UDim.new(0, 5),
                Parent = ContextMenu.Inner,
            });
            local function updateMenuPosition()
                ContextMenu.Container.Position = UDim2.fromOffset(
                    (DisplayFrame.AbsolutePosition.X + DisplayFrame.AbsoluteSize.X) + 4,
                    DisplayFrame.AbsolutePosition.Y + 1
                )
            end

            local function updateMenuSize()
                local menuWidth = 60
                for i, label in next, ContextMenu.Inner:GetChildren() do
                    if label:IsA('TextLabel') then
                        menuWidth = math.max(menuWidth, label.TextBounds.X)
                    end
                end

                ContextMenu.Container.Size = UDim2.fromOffset(
                    menuWidth + 10,
                    ContextMenu.Inner.Layout.AbsoluteContentSize.Y + 8
                )
            end

            DisplayFrame:GetPropertyChangedSignal('AbsolutePosition'):Connect(updateMenuPosition)
            ContextMenu.Inner.Layout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(updateMenuSize)

            task.spawn(updateMenuPosition)
            task.spawn(updateMenuSize)

            Library:AddToRegistry(ContextMenu.Inner, {
                BackgroundColor3 = 'BackgroundColor';
                BorderColor3 = 'OutlineColor';
            });

            function ContextMenu:Show()
                if Library:IsInsidePopup(DisplayFrame) then
                    Library:RaiseZLayer(self.Container, 800, 'OverlayZ');
                end;
                self.Container.Visible = true
            end

            function ContextMenu:Hide()
                self.Container.Visible = false
            end

            function ContextMenu:AddOption(Str, Callback)
                if type(Callback) ~= 'function' then
                    Callback = function() end
                end

                local Button = Library:CreateLabel({
                    Active = false;
                    Size = UDim2.new(1, 0, 0, 17);
                    TextSize = Library.FontSize - 1;
                    Text = Str;
                    TextColor3 = Library.AccentColor;
                    ZIndex = 16;
                    Parent = self.Inner;
                    TextXAlignment = Enum.TextXAlignment.Left,
                });
                Library.RegistryMap[Button].Properties.TextColor3 = 'AccentColor';
                Button.TextTransparency = 0.35;
                Button.MouseEnter:Connect(function()
                    Button.TextColor3 = Library.FontColor;
                    Button.TextTransparency = Library.Transparency.Text;
                    Library.RegistryMap[Button].Properties.TextColor3 = 'FontColor';
                end);
                Button.MouseLeave:Connect(function()
                    Button.TextColor3 = Library.AccentColor;
                    Button.TextTransparency = 0.35;
                    Library.RegistryMap[Button].Properties.TextColor3 = 'AccentColor';
                end);
                Button.InputBegan:Connect(function(Input)
                    if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                        return
                    end

                    Callback()
                end)
            end

            ContextMenu:AddOption('Copy color', function()
                Library.ColorClipboard = ColorPicker.Value
                Library:Notify('Copied color!', 2)
            end)

            ContextMenu:AddOption('Paste color', function()
                if not Library.ColorClipboard then
                    return Library:Notify('You have not copied a color!', 2)
                end
                ColorPicker:SetValueRGB(Library.ColorClipboard)
            end)

            ContextMenu:AddOption('Copy HEX', function()
                pcall(setclipboard, ColorPicker.Value:ToHex())
                Library:Notify('Copied hex code to clipboard!', 2)
            end)

            ContextMenu:AddOption('Copy RGB', function()
                pcall(setclipboard, table.concat({ math.floor(ColorPicker.Value.R * 255), math.floor(ColorPicker.Value.G * 255), math.floor(ColorPicker.Value.B * 255) }, ', '))
                Library:Notify('Copied RGB values to clipboard!', 2)
            end)

        end

        Library:AddToRegistry(PickerFrameInner, { BackgroundColor3 = 'BackgroundColor'; BorderColor3 = 'OutlineColor'; });
        Library:AddToRegistry(Highlight, { BackgroundColor3 = 'AccentColor'; });
        Library:AddToRegistry(SatVibMapInner, { BackgroundColor3 = 'BackgroundColor'; BorderColor3 = 'OutlineColor'; });
        Library:AddToRegistry(HueBoxInner, { BackgroundColor3 = 'MainColor'; BorderColor3 = 'OutlineColor'; });
        Library:AddToRegistry(RgbBoxBase.Frame, { BackgroundColor3 = 'MainColor'; BorderColor3 = 'OutlineColor'; });
        Library:AddToRegistry(RgbBox, { TextColor3 = 'FontColor', });
        Library:AddToRegistry(HueBox, { TextColor3 = 'FontColor', });

        local SequenceTable = {};
        for Hue = 0, 1, 0.1 do
            table.insert(SequenceTable, ColorSequenceKeypoint.new(Hue, Color3.fromHSV(Hue, 1, 1)));
        end;

        local HueSelectorGradient = Library:Create('UIGradient', {
            Color = ColorSequence.new(SequenceTable);
            Rotation = 0;
            Parent = HueSelectorInner;
        });
        HueBox.FocusLost:Connect(function(enter)
            if enter then
                local success, result = pcall(Color3.fromHex, HueBox.Text)
                if success and typeof(result) == 'Color3' then
                    ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color3.toHSV(result)
                end
            end

            ColorPicker:Display()
        end)

        RgbBox.FocusLost:Connect(function(enter)
            if enter then
                local r, g, b = RgbBox.Text:match('(%d+),%s*(%d+),%s*(%d+)')
                if r and g and b then
                    ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color3.toHSV(Color3.fromRGB(r, g, b))
                end
            end

            ColorPicker:Display()
        end)

        function ColorPicker:Display()
            ColorPicker.Value = Color3.fromHSV(ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib);
            SatVibMap.BackgroundColor3 = Color3.fromHSV(ColorPicker.Hue, 1, 1);

            Library:Create(DisplayFrame, {
                BackgroundColor3 = ColorPicker.Value;
                BackgroundTransparency = ColorPicker.Transparency;
                BorderColor3 = Library:GetDarkerColor(ColorPicker.Value);
            });
            if TransparencyBoxInner then
                TransparencyBoxInner.BackgroundColor3 = ColorPicker.Value;
                TransparencyCursor.Position = UDim2.new(0.5, 0, ColorPicker.Transparency, 0);
            end;

            CursorOuter.Position = UDim2.new(ColorPicker.Sat, 0, 1 - ColorPicker.Vib, 0);
            HueCursor.Position = UDim2.new(ColorPicker.Hue, 0, 0.5, 0);

            HueBox.Text = '#' .. ColorPicker.Value:ToHex()
            RgbBox.Text = table.concat({ math.floor(ColorPicker.Value.R * 255), math.floor(ColorPicker.Value.G * 255), math.floor(ColorPicker.Value.B * 255) }, ', ')

            Library:SafeCallback(ColorPicker.Callback, ColorPicker.Value);
            Library:SafeCallback(ColorPicker.Changed, ColorPicker.Value);
        end;

        function ColorPicker:OnChanged(Func)
            ColorPicker.Changed = Func;
            Func(ColorPicker.Value)
        end;

        function ColorPicker:Show()
            for Frame, Val in next, Library.OpenedFrames do
                if Frame.Name == 'Color' then
                    Frame.Visible = false;
                    Library.OpenedFrames[Frame] = nil;
                end;
            end;
            if Library:IsInsidePopup(DisplayFrame) then
                Library:RaiseZLayer(PickerFrameOuter, 800, 'OverlayZ');
            end;

            PickerFrameOuter.Visible = true;
            Library.OpenedFrames[PickerFrameOuter] = true;
        end;
        function ColorPicker:Hide()
            PickerFrameOuter.Visible = false;
            Library.OpenedFrames[PickerFrameOuter] = nil;
        end;
        function ColorPicker:SetValue(HSV, Transparency)
            local Color = Color3.fromHSV(HSV[1], HSV[2], HSV[3]);
            ColorPicker.Transparency = Transparency or 0;
            ColorPicker:SetHSVFromRGB(Color);
            ColorPicker:Display();
        end;

        function ColorPicker:SetValueRGB(Color, Transparency)
            ColorPicker.Transparency = Transparency or 0;
            ColorPicker:SetHSVFromRGB(Color);
            ColorPicker:Display();
        end;

        SatVibMap.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                local function UpdateColor(PosX, PosY)
                    local MinX = SatVibMap.AbsolutePosition.X;
                    local MaxX = MinX + SatVibMap.AbsoluteSize.X;
                    local MouseX = math.clamp(PosX, MinX, MaxX);

                    local MinY = SatVibMap.AbsolutePosition.Y;
                    local MaxY = MinY + SatVibMap.AbsoluteSize.Y;
                    local MouseY = math.clamp(PosY, MinY, MaxY);

                    ColorPicker.Sat = (MouseX - MinX) / (MaxX - MinX);
                    ColorPicker.Vib = 1 - ((MouseY - MinY) / (MaxY - MinY));
                    ColorPicker:Display();
                end

                UpdateColor(Input.Position.X, Input.Position.Y)

                local ChangedConn = InputService.InputChanged:Connect(function(Change)
                    if Change.UserInputType == Enum.UserInputType.MouseMovement or Change == Input then
                        UpdateColor(Change.Position.X, Change.Position.Y)
                    end
                end)

                local EndedConn
                EndedConn = InputService.InputEnded:Connect(function(EndInput)
                    if EndInput == Input or EndInput.UserInputType == Enum.UserInputType.Touch then
                        ChangedConn:Disconnect()
                        EndedConn:Disconnect()
                        Library:AttemptSave()
                    end
                end)
            end
        end);
        HueSelectorInner.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                local function UpdateHue(PosX)
                    local MinX = HueSelectorInner.AbsolutePosition.X;
                    local MaxX = MinX + HueSelectorInner.AbsoluteSize.X;
                    local MouseX = math.clamp(PosX, MinX, MaxX);

                    ColorPicker.Hue = ((MouseX - MinX) / (MaxX - MinX));
                    ColorPicker:Display();
                end

                UpdateHue(Input.Position.X)

                local ChangedConn = InputService.InputChanged:Connect(function(Change)
                    if Change.UserInputType == Enum.UserInputType.MouseMovement or Change == Input then
                        UpdateHue(Change.Position.X)
                    end
                end)

                local EndedConn
                EndedConn = InputService.InputEnded:Connect(function(EndInput)
                    if EndInput == Input or EndInput.UserInputType == Enum.UserInputType.Touch then
                        ChangedConn:Disconnect()
                        EndedConn:Disconnect()
                        Library:AttemptSave()
                    end
                end)
            end
        end);
        DisplayFrame.InputBegan:Connect(function(Input)
    if Input.UserInputType ~= Enum.UserInputType.MouseButton1
        and Input.UserInputType ~= Enum.UserInputType.Touch then
        return;
    end;
    if PickerFrameOuter.Visible then
        ColorPicker:Hide();
    else
        ColorPicker:Show();
    end;
end);

        Library:GiveSignal(InputService.InputBegan:Connect(function(Input, Processed)
            if Processed then return end;
            if not PickerFrameOuter.Visible then return end;
            if Input.UserInputType ~= Enum.UserInputType.MouseButton1
                and Input.UserInputType ~= Enum.UserInputType.Touch then
                return;
            end;

            local X, Y = InputPosition(Input);

            local PAbs, PSize = PickerFrameOuter.AbsolutePosition, PickerFrameOuter.AbsoluteSize;
            if PointInRect(X, Y, PAbs.X, PAbs.Y, PSize.X, PSize.Y) then
                return;
            end;

            local DAbs, DSize = DisplayFrame.AbsolutePosition, DisplayFrame.AbsoluteSize;
            if PointInRect(X, Y, DAbs.X, DAbs.Y, DSize.X, DSize.Y) then
                return;
            end;

            PickerFrameOuter.Visible = false;
        end));

        if TransparencyBoxInner then
            TransparencyBoxOuter.InputBegan:Connect(function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    local function UpdateAlpha(PosY)
                        local MinY = TransparencyBoxOuter.AbsolutePosition.Y;
                        local MaxY = MinY + TransparencyBoxOuter.AbsoluteSize.Y;
                        local MouseY = math.clamp(PosY, MinY, MaxY);

                        ColorPicker.Transparency = (MouseY - MinY) / (MaxY - MinY);
                        ColorPicker:Display();
                    end

                    UpdateAlpha(Input.Position.Y)

                    local ChangedConn = InputService.InputChanged:Connect(function(Change)
                        if Change.UserInputType == Enum.UserInputType.MouseMovement or Change == Input then
                            UpdateAlpha(Change.Position.Y)
                        end
                    end)

                    local EndedConn
                    EndedConn = InputService.InputEnded:Connect(function(EndInput)
                        if EndInput == Input or EndInput.UserInputType == Enum.UserInputType.Touch then
                            ChangedConn:Disconnect()
                            EndedConn:Disconnect()
                            Library:AttemptSave()
                        end
                    end)
                end
            end);
        end;

        Library:GiveSignal(InputService.InputBegan:Connect(function(Input)
            if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) then
                local AbsPos, AbsSize = PickerFrameOuter.AbsolutePosition, PickerFrameOuter.AbsoluteSize;
                local DFPos = DisplayFrame.AbsolutePosition;
                local DFSize = DisplayFrame.AbsoluteSize;

                if Mouse.X < AbsPos.X or Mouse.X > AbsPos.X + AbsSize.X
                    or Mouse.Y < DFPos.Y or Mouse.Y > AbsPos.Y + AbsSize.Y then

                    if not (Mouse.X >= DFPos.X and Mouse.X <= DFPos.X + DFSize.X
                        and Mouse.Y >= DFPos.Y and Mouse.Y <= DFPos.Y + DFSize.Y) then
                        ColorPicker:Hide();
                    end
                end;

                if not Library:IsMouseOverFrame(ContextMenu.Container) then
                    ContextMenu:Hide()
                end
            end;

            if Input.UserInputType == Enum.UserInputType.MouseButton2 and ContextMenu.Container.Visible then
                if not Library:IsMouseOverFrame(ContextMenu.Container) and not Library:IsMouseOverFrame(DisplayFrame) then
                    ContextMenu:Hide()
                end
            end
        end))

        function ColorPicker:GetTransparency()
            return ColorPicker.Transparency;
        end;

        function ColorPicker:OnTransparencyChanged(Func)
            ColorPicker.TransparencyChanged = Func;
            Func(ColorPicker.Transparency);
        end;

        local _OrigDisplay = ColorPicker.Display;
        ColorPicker.Display = function(self)
            _OrigDisplay(self);
            Library:SafeCallback(ColorPicker.TransparencyChanged, ColorPicker.Transparency);
        end;

        ColorPicker:Display();
        ColorPicker.DisplayFrame = DisplayFrame

        Options[Idx] = ColorPicker;

        return self;
    end;

    function Funcs:AddColorPickerAlpha(Idx, Info)
        Info = Info or {};
        if Info.Transparency == nil then
            Info.Transparency = 0;
        end;
        return Funcs.AddColorPicker(self, Idx, Info);
    end;

    function Funcs:AddKeyPicker(Idx, Info)
        Info = Info or {};
        local ParentObj = self;
        local Container = self.Container;
        local ParentCard = self;
        if self.Type == 'Toggle' or self.Type == 'Label' then
            ParentCard = self.ParentCard;
        elseif not self.Resize then
            ParentCard = self.ParentCard or self.Card;
        end;
        if not Container and ParentCard then
            Container = ParentCard.Container;
        end;
        assert(Info.Default ~= nil or Info.Key ~= nil, 'AddKeyPicker: Missing default value.');

        local KeyPicker = {
            Value = 'None';
            Default = Info.Default or Info.Key;
            DefaultMode = NormalizeLegacyMode(Info.Mode or 'Toggle');
            Toggled = false;
            Mode = NormalizeLegacyMode(Info.Mode or 'Toggle');
            Type = 'KeyPicker';
            Callback = Info.Callback or function(Value) end;
            ChangedCallback = Info.ChangedCallback or function(New) end;
            SyncToggleState = Info.SyncToggleState or false;
            ParentObject = ParentObj;
            _syncing = false;
        };
        local Bind = Library:CreateBind(KeyPicker, 'keypicker', {
            Key = Info.Default or Info.Key;
            Mode = BindModeFromLegacy(KeyPicker.Mode);
            Label = Info.Text or tostring(Idx);
            NoHUD = Info.NoUI or Info.NoHUD or false;
        });
        KeyPicker.Bind = Bind;
        KeyPicker.Value = Bind.Key or 'None';
        if Bind.Mode == 'always' then
            KeyPicker.Toggled = true;
        elseif ParentObj and ParentObj.Type == 'Toggle' and KeyPicker.SyncToggleState then
            KeyPicker.Toggled = ParentObj.Value and true or false;
            if Bind.Mode == 'toggle' then
                Bind.Active = KeyPicker.Toggled;
                Bind.Value = KeyPicker.Toggled;
            end;
        end;

        local Row, Button, ButtonLabel, SideLabel, Stroke, WaitGlow, Gradient;
        local Hovered = false;
        local Hover = 0;
        local Wait = 0;
        local Pulse = 0;

        local function UpdateVisual()
            if not Button then
                return;
            end;
            local IsWaiting = Library.ActiveKeybind == KeyPicker;
            local Main = Library.MainColor;
            local Accent = Library.AccentColor;
            local Font = Library.FontColor;
            local BgFactor = 1 + Hover * 0.05;
            Button.BackgroundColor3 = Color3.fromRGB(
                math.clamp(math.floor(Main.R * 255 * BgFactor), 0, 255),
                math.clamp(math.floor(Main.G * 255 * BgFactor), 0, 255),
                math.clamp(math.floor(Main.B * 255 * BgFactor), 0, 255)
            );
            Button.BackgroundTransparency = 1 - 82 / 255;
            if Wait > 0.01 then
                local PulseI = (math.sin(Pulse) * 0.5 + 0.5) * 0.4 + 0.6;
                local Shift = math.sin(Pulse * 0.5) * 0.5 + 0.5;
                local BaseAccent = ByteColor(Accent, 255);
                local ColL = LightenByteColor(BaseAccent, 1 + PulseI * 0.3);
                local ColR = DarkenByteColor(BaseAccent, 0.7 + PulseI * 0.2);
                local LeftCol = Shift > 0.5 and ColR or ColL;
                local RightCol = Shift > 0.5 and ColL or ColR;
                WaitGlow.Visible = true;
                WaitGlow.BackgroundTransparency = math.clamp(1 - Wait * 0.4, 0, 1);
                Gradient.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, ByteToColor3(LeftCol));
                    ColorSequenceKeypoint.new(1, ByteToColor3(RightCol));
                });
                local WaitingBorder = LightenByteColor(BaseAccent, 1 + PulseI * 0.2);
                Stroke.Color = ByteToColor3(WaitingBorder);
                Stroke.Transparency = math.clamp(1 - Wait, 0, 1);
            else
                WaitGlow.Visible = false;
                Stroke.Color = Library.Black;
                Stroke.Transparency = 1;
            end;
            local TextMix = math.max(Hover, Wait);
            local TextAlpha = 82 + (235 - 82) * TextMix;
            local TextColor = Accent:Lerp(Font, TextMix);
            local KeyText = IsWaiting and '...' or BindKeyName(Bind.Key);
            ButtonLabel.Text = KeyText;
            ButtonLabel.TextColor3 = TextColor;
            ButtonLabel.TextTransparency = math.clamp(1 - TextAlpha / 255, 0, 1);
            SideLabel.TextColor3 = TextColor;
            SideLabel.TextTransparency = math.clamp(1 - TextAlpha / 255, 0, 1);
        end;

        if not Info.NoUI and Container then
            Row = Library:Create('Frame', {
                Name = 'KeyPicker_' .. tostring(Idx);
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 0, 22);
                ZIndex = 5;
                Parent = Container;
            });
            Button = Library:Create('Frame', {
                Name = 'Keybind';
                BackgroundColor3 = Library.MainColor;
                BackgroundTransparency = 1 - 82 / 255;
                BorderSizePixel = 0;
                Position = UDim2.fromOffset(0, 0);
                Size = UDim2.fromOffset(80, 22);
                Active = true;
                ClipsDescendants = false;
                ZIndex = 6;
                Parent = Row;
            });
            Library:AddCorner(Button, Library.Rounding.Keybind);
            WaitGlow = Library:Create('Frame', {
                Name = 'WaitGlow';
                BackgroundColor3 = Color3.new(1, 1, 1);
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Position = UDim2.fromOffset(2, 2);
                Size = UDim2.new(1, -4, 1, -4);
                Visible = false;
                ZIndex = 7;
                Parent = Button;
            });
            Library:AddCorner(WaitGlow, math.max(0, Library.Rounding.Keybind - 2));
            Gradient = Library:Create('UIGradient', {
                Rotation = 0;
                Parent = WaitGlow;
            });
            ButtonLabel = Library:CreateLabel({
                Size = UDim2.fromScale(1, 1);
                TextSize = Library.FontSize;
                Text = BindKeyName(Bind.Key);
                TextWrapped = false;
                TextXAlignment = Enum.TextXAlignment.Center;
                TextYAlignment = Enum.TextYAlignment.Center;
                ZIndex = 8;
                Parent = Button;
            });
            Library:RemoveFromRegistry(ButtonLabel);
            SideLabel = Library:CreateLabel({
                Position = UDim2.fromOffset(88, 0);
                Size = UDim2.new(1, -98, 1, 0);
                TextSize = Library.FontSize;
                Text = Info.Text or '';
                TextWrapped = false;
                TextXAlignment = Enum.TextXAlignment.Left;
                TextYAlignment = Enum.TextYAlignment.Center;
                TextTruncate = Enum.TextTruncate.AtEnd;
                ZIndex = 6;
                Parent = Row;
            });
            Library:RemoveFromRegistry(SideLabel);
            Stroke = Library:Create('UIStroke', {
                Color = Library.Black;
                Thickness = 1;
                Transparency = 1;
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
                Parent = Button;
            });
            Button.MouseEnter:Connect(function()
                Hovered = true;
            end);
            Button.MouseLeave:Connect(function()
                Hovered = false;
            end);
            Button.InputBegan:Connect(function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    if Library.ConsumedInput or Library.ActiveBindOverlay or Library.ListeningBind then
                        return;
                    end;
                    if Library:IsBlockedByPopup(Button) then
                        return;
                    end;
                    if Library.ActiveKeybind == KeyPicker then
                        return;
                    end;
                    if Library.ActiveKeybind then
                        Library:CancelKeybindCapture();
                    end;
                    Library.ActiveKeybind = KeyPicker;
                    Library.ConsumedInput = true;
                    UpdateVisual();
                end;
            end);
            if ParentCard and ParentCard.AddBlank then
                ParentCard:AddBlank(Info.BlankSize or 8);
            end;
            if ParentCard and ParentCard.Resize then
                ParentCard:Resize();
            end;
            KeyPicker.Button = Button;
            KeyPicker.Row = Row;
            KeyPicker.ButtonLabel = ButtonLabel;
            KeyPicker.SideLabel = SideLabel;
            KeyPicker.Stroke = Stroke;
            KeyPicker.WaitGlow = WaitGlow;
            KeyPicker.Gradient = Gradient;
        end;

        function KeyPicker:UpdateVisual()
            UpdateVisual();
        end;

        function KeyPicker:RefreshWaitVisual()
            UpdateVisual();
        end;

        function KeyPicker:Update()
            if Info.NoUI then
                return;
            end;
            local State = KeyPicker:GetState();
            if KeyPicker.SyncToggleState and ParentObj and ParentObj.Type == 'Toggle' and not KeyPicker._syncing then
                if ParentObj.Value ~= State then
                    KeyPicker._syncing = true;
                    ParentObj:SetValue(State);
                    KeyPicker._syncing = false;
                end;
            end;
            UpdateVisual();
        end;

        function KeyPicker:GetState()
            if Bind.Mode == 'always' then
                return true;
            elseif Bind.Mode == 'hold on' or Bind.Mode == 'hold off' then
                return Bind.Value == true;
            end;
            return KeyPicker.Toggled == true;
        end;

        function KeyPicker:OnBindKeyChanged(Token)
            KeyPicker.Value = Token or 'None';
            UpdateVisual();
        end;

        function KeyPicker:OnBindModeChanged()
            KeyPicker.Mode = LegacyModeFromBind(Bind.Mode);
            KeyPicker:Update();
        end;

        function KeyPicker:OnBindStateChanged(Value)
            if KeyPicker.Toggled == Value then
                return;
            end;
            KeyPicker.Toggled = Value;
            if KeyPicker.SyncToggleState and ParentObj and ParentObj.Type == 'Toggle' and not KeyPicker._syncing then
                KeyPicker._syncing = true;
                ParentObj:SetValue(Value);
                KeyPicker._syncing = false;
            end;
            Library:SafeCallback(KeyPicker.Callback, Value);
            Library:SafeCallback(KeyPicker.Clicked, Value);
            KeyPicker:Update();
        end;

        function KeyPicker:ApplyCapturedKey(Token)
            Library:SetBindKey(Bind, Token);
            if Token == nil then
                Bind.Active = false;
                KeyPicker.Toggled = false;
            end;
            UpdateVisual();
            Library:SafeCallback(KeyPicker.ChangedCallback, KeyPicker.Value);
            Library:SafeCallback(KeyPicker.Changed, KeyPicker.Value);
            Library:AttemptSave();
            KeyPicker:Update();
        end;

        function KeyPicker:SetValue(Data)
            local Key, Mode;
            if type(Data) == 'table' then
                Key = Data[1];
                if Key == nil then
                    Key = Data.Key;
                end;
                Mode = Data[2];
                if Mode == nil then
                    Mode = Data.Mode;
                end;
            elseif type(Data) == 'string' then
                Key = Data;
            end;
            if Key ~= nil then
                Library:SetBindKey(Bind, Key == 'None' and nil or Key);
            end;
            if Mode ~= nil then
                KeyPicker.Mode = NormalizeLegacyMode(Mode);
                Library:SetBindMode(Bind, BindModeFromLegacy(KeyPicker.Mode));
            end;
            KeyPicker.Value = Bind.Key or 'None';
            KeyPicker:Update();
            Library:AttemptSave();
        end;

        function KeyPicker:OnClick(Callback)
            KeyPicker.Clicked = Callback;
        end;

        function KeyPicker:OnChanged(Callback)
            KeyPicker.Changed = Callback;
            Callback(KeyPicker.Value);
        end;

        function KeyPicker:DoClick()
            if ParentObj and ParentObj.Type == 'Toggle' and KeyPicker.SyncToggleState then
                ParentObj:SetValue(not ParentObj.Value);
                KeyPicker.Toggled = ParentObj.Value;
            end;
            Library:SafeCallback(KeyPicker.Callback, KeyPicker.Toggled);
            Library:SafeCallback(KeyPicker.Clicked, KeyPicker.Toggled);
        end;

        if ParentObj and ParentObj.Addons then
            table.insert(ParentObj.Addons, KeyPicker);
        end;
        table.insert(Library.KeyPickerList, KeyPicker);
        Options[Idx] = KeyPicker;

        if Button then
            Library:CreateTicker(function(_, Delta)
                if not Row then
                    return;
                end;
                Delta = Delta or 0;
                local IsWaiting = Library.ActiveKeybind == KeyPicker;
                if IsWaiting and not Library:IsAncestorVisible(Row) then
                    Library.ActiveKeybind = nil;
                    IsWaiting = false;
                    UpdateVisual();
                end;
                local HoveredActive = Hovered and not Library.ActiveBindOverlay and (Library.ActiveKeybind == nil or IsWaiting) and not Library.ListeningBind;
                Hover = Hover + ((HoveredActive and 1 or 0) - Hover) * math.min(12 * Delta, 1);
                Wait = Wait + ((IsWaiting and 1 or 0) - Wait) * math.min(12 * Delta, 1);
                if IsWaiting then
                    Pulse = Pulse + Delta * 3;
                    if Pulse > 6.28318 then
                        Pulse = Pulse - 6.28318;
                    end;
                end;
                UpdateVisual();
            end);
        end;
        UpdateVisual();

        return self;
    end;

    BaseAddons.__index = Funcs;
    BaseAddons.__namecall = function(Table, Key, ...)
        return Funcs[Key](...);
    end;
end;

local BaseCard = {};

do
    local Funcs = {};
    function Funcs:AddBlank(Size)
        local Card = self;
        local Container = Card.Container;
        Library:Create('Frame', {
            Name = 'Blank';
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 0, Size);
            ZIndex = 1;
            Parent = Container;
        });
    end;

    function Funcs:AddPopup(...)
        local A, B = ...;
        local Label, Width;
        if type(A) == 'table' then
            Label = A.Label or A[1];
            Width = A.Width or A[2];
        else
            Label = A;
            if type(B) == 'table' then
                Width = B.Width;
            else
                Width = B;
            end;
        end;
        Label = tostring(Label or '##popup');
        Width = tonumber(Width) or 200;

        local Card = self;
        local Container = Card.Container;
        assert(Container, 'AddPopup: no card container.');

        local Children = Container:GetChildren();
        local Row, BestOrder;
        for Idx = #Children, 1, -1 do
            local Child = Children[Idx];
            if Child:IsA('GuiObject') and Child.Name ~= 'Blank' and Child.Visible ~= false then
                local Order = Child.LayoutOrder or 0;
                if not BestOrder or Order > BestOrder then
                    Row = Child;
                    BestOrder = Order;
                end;
            end;
        end;
        if not Row then
            Row = Library:Create('Frame', {
                Name = 'PopupRow';
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 0, 16);
                ZIndex = 5;
                LayoutOrder = 1;
                Parent = Container;
            });
        elseif Row:GetAttribute('PopupRow') == 'Dropdown' or Row:GetAttribute('PopupRow') == 'Input' then
            local Siblings = Container:GetChildren();
            for Idx = #Siblings, 1, -1 do
                if Siblings[Idx] == Row then
                    for Back = Idx - 1, 1, -1 do
                        local Prev = Siblings[Back];
                        if Prev:IsA('GuiObject') and Prev.Name ~= 'Blank' and Prev.Visible ~= false then
                            if Prev:IsA('TextLabel') then
                                Row = Prev;
                            end;
                            break;
                        end;
                    end;
                    break;
                end;
            end;
        end;

        local RowH = Row.Size.Y.Offset;
        if Row.Size.Y.Scale > 0 then
            RowH = math.max(RowH, Row.AbsoluteSize.Y);
        end;
        if RowH <= 0 then RowH = 16; end;
        local DotsH = math.max(RowH, 16);

        local DotsHost = Library:Create('Frame', {
            Name = 'PopupDots';
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Active = true;
            Position = UDim2.fromOffset(0, 0);
            Size = UDim2.fromOffset(16, DotsH);
            ZIndex = 50;
            Parent = Row;
        });

        local function UpdateDotsHost()
            local CPos, CSize = Container.AbsolutePosition, Container.AbsoluteSize;
            local RPos, RSize = Row.AbsolutePosition, Row.AbsoluteSize;
            local X = (CPos.X + CSize.X - 16) - RPos.X;
            local Y = 0;
            if RSize.Y > 0 then
                Y = math.floor((RSize.Y - DotsH) * 0.5);
            end;
            DotsHost.Position = UDim2.fromOffset(math.floor(X), Y);
        end;
        UpdateDotsHost();
        Container:GetPropertyChangedSignal('AbsoluteSize'):Connect(UpdateDotsHost);
        Container:GetPropertyChangedSignal('AbsolutePosition'):Connect(UpdateDotsHost);
        Row:GetPropertyChangedSignal('AbsolutePosition'):Connect(UpdateDotsHost);
        Row:GetPropertyChangedSignal('AbsoluteSize'):Connect(UpdateDotsHost);

        local DotFrames = {};
        for I = 0, 2 do
            local Dot = Library:Create('Frame', {
                Name = 'Dot' .. tostring(I + 1);
                BackgroundColor3 = Library.AccentColor;
                BackgroundTransparency = Library.Transparency.Dim;
                BorderSizePixel = 0;
                AnchorPoint = Vector2.new(0.5, 0.5);
                Position = UDim2.new(0, 1 + I * 7, 0.5, 0);
                Size = UDim2.fromOffset(3, 3);
                ZIndex = 51;
                Parent = DotsHost;
            });
            Library:AddCorner(Dot, 999);
            Library:AddToRegistry(Dot, { BackgroundColor3 = 'AccentColor' });
            DotFrames[I + 1] = Dot;
        end;

        local PopupFrame = Library:Create('Frame', {
            Name = 'Popup_' .. Label;
            BackgroundColor3 = Library.BackgroundColor;
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Active = true;
            Position = UDim2.fromOffset(0, 0);
            Size = UDim2.fromOffset(Width, 0);
            ClipsDescendants = true;
            Visible = false;
            ZIndex = 600;
            Parent = ScreenGui;
        });
        PopupFrame:SetAttribute('PopupLayer', true);
        Library:AddCorner(PopupFrame, Library.Rounding.Popup);
        Library:AddToRegistry(PopupFrame, { BackgroundColor3 = 'BackgroundColor' });

        local Blocker = Library:Create('Frame', {
            Name = 'PopupBlocker';
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Active = true;
            Size = UDim2.fromScale(1, 1);
            Visible = false;
            ZIndex = 599;
            Parent = ScreenGui;
        });

        local Scroll = Library:Create('ScrollingFrame', {
            Name = 'Scroll';
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Active = true;
            Position = UDim2.fromOffset(10, 10);
            Size = UDim2.new(1, -20, 0, 0);
            CanvasSize = UDim2.new(0, 0, 0, 0);
            ScrollingDirection = Enum.ScrollingDirection.Y;
            ScrollBarThickness = 0;
            BottomImage = '';
            TopImage = '';
            ZIndex = 601;
            Parent = PopupFrame;
        });
        Library:Create('UIListLayout', {
            FillDirection = Enum.FillDirection.Vertical;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Parent = Scroll;
        });

        local Popup = {
            Label = Label;
            Width = Width;
            Frame = PopupFrame;
            Container = Scroll;
            Dots = DotsHost;
            DotsHost = DotsHost;
            Blocker = Blocker;
            ContentHeight = 0;
            FullHeight = 0;
            IsOpen = false;
            IsPopup = true;
        };

        local function RaisePopupZ(Inst)
            if not Inst:IsA('GuiObject') then return end;
            if Inst:GetAttribute('PopupZRaised') then return end;
            Inst:SetAttribute('PopupZRaised', true);
            Inst.ZIndex = 600 + math.max(1, tonumber(Inst.ZIndex) or 1);
        end;
        local function NormalizePopupZ()
            for _, Child in ipairs(Scroll:GetChildren()) do
                RaisePopupZ(Child);
                for _, Descendant in ipairs(Child:GetDescendants()) do
                    RaisePopupZ(Descendant);
                end;
            end;
        end;

        local OpenAnim;
        local function ApplyOpen()
            local Value = 0;
            if OpenAnim then Value = OpenAnim.Value or 0; end;
            local Eased = Library:OutCubic(Value);
            PopupFrame.Size = UDim2.fromOffset(Width, Popup.FullHeight * Eased);
            PopupFrame.BackgroundTransparency = 1 - (170 / 255) * Eased;
            if Value <= 0.001 and OpenAnim and OpenAnim.Target == 0 then
                PopupFrame.Visible = false;
                Blocker.Visible = false;
            end;
        end;

        local function UpdatePopupPosition()
            UpdateDotsHost();
            local Abs = DotsHost.AbsolutePosition;
            local Size = DotsHost.AbsoluteSize;
            PopupFrame.Position = UDim2.fromOffset(math.floor(Abs.X), math.floor(Abs.Y + Size.Y + 4));
        end;

        function Popup:Resize()
            NormalizePopupZ();
            local Size = 0;
            for _, Element in next, Scroll:GetChildren() do
                if (not Element:IsA('UIListLayout')) and Element:IsA('GuiObject') and Element.Visible then
                    Size = Size + Element.Size.Y.Offset;
                end;
            end;
            Popup.ContentHeight = Size;
            Popup.FullHeight = math.min(Size + 20, 400);
            Scroll.Size = UDim2.new(1, -20, 0, math.max(0, Popup.FullHeight - 20));
            Scroll.CanvasSize = UDim2.new(0, 0, 0, Size);
            ApplyOpen();
        end;

        local Hovered = false;
        local HoverAnim, DotOpenAnim;
        local function UpdateDotsVisual()
            local K = math.max(HoverAnim.Value, DotOpenAnim.Value);
            local T = Library.Transparency.Dim + (0 - Library.Transparency.Dim) * K;
            for _, Dot in ipairs(DotFrames) do
                Dot.BackgroundTransparency = T;
            end;
        end;
        HoverAnim = Library:CreateAnimation(12, 0, UpdateDotsVisual);
        DotOpenAnim = Library:CreateAnimation(10, 0, UpdateDotsVisual);
        OpenAnim = Library:CreateAnimation(14, 0, ApplyOpen);
        UpdateDotsVisual();

        local function AncestorsVisible(Obj)
            local Current = Obj;
            while Current and Current ~= ScreenGui do
                if Current:IsA('GuiObject') and Current.Visible == false then
                    return false;
                end;
                Current = Current.Parent;
            end;
            return true;
        end;

        local function SetOpen(Open)
            Open = Open == true;
            if Popup.IsOpen == Open then return end;
            if Open then
                local Active = Library.ActivePopup;
                if Active and Active ~= Popup and Active.Close then
                    Active:Close();
                end;
                Library.ActivePopup = Popup;
            elseif Library.ActivePopup == Popup then
                Library.ActivePopup = nil;
            end;
            Popup.IsOpen = Open;
            DotOpenAnim.Target = Open and 1 or 0;
            if Open then
                NormalizePopupZ();
                Popup:Resize();
                UpdatePopupPosition();
                OpenAnim.Speed = 14;
                OpenAnim.Target = 1;
                PopupFrame.Visible = true;
                Blocker.Visible = true;
            else
                OpenAnim.Speed = 16;
                OpenAnim.Target = 0;
            end;
        end;
        function Popup:Open() SetOpen(true) end;
        function Popup:Close() SetOpen(false) end;
        function Popup:Toggle() SetOpen(not Popup.IsOpen) end;
        function Popup:SetWidth(NewWidth)
            Width = tonumber(NewWidth) or Width;
            Popup.Width = Width;
            Popup:Resize();
        end;

        Blocker.InputBegan:Connect(function(Input)
    if not Popup.IsOpen then return end;
    if Input.UserInputType ~= Enum.UserInputType.MouseButton1
        and Input.UserInputType ~= Enum.UserInputType.Touch then
        return;
    end;

    if Library.ConsumedInput or Library.ActiveBindOverlay
        or Library.ListeningBind or Library.ActiveKeybind then
        return;
    end;

    local function Inside(X, Y)
        local P, S = PopupFrame.AbsolutePosition, PopupFrame.AbsoluteSize;
        if PointInRect(X, Y, P.X, P.Y, S.X, S.Y) then
            return true;
        end;
        if Library:IsPointerOverOpenedFrame(X, Y) then
            return true;
        end;
        if Library:IsPointerInBindOverlay(X, Y) then
            return true;
        end;
        return false;
    end;

    local MX, MY = Library:GetPointerPosition();
    local IX, IY = InputPosition(Input);
    if Inside(MX, MY) or Inside(IX, IY) then
        return;
    end;

    Library.ConsumedInput = true;
    Popup:Close();
end);

        DotsHost.MouseEnter:Connect(function()
            Hovered = true;
            HoverAnim.Target = 1;
        end);
        DotsHost.MouseLeave:Connect(function()
            Hovered = false;
            HoverAnim.Target = 0;
        end);
        DotsHost.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                Library.ConsumedInput = true;
                Popup:Toggle();
            end;
        end);

        Library:CreateTicker(function()
            if Popup.IsOpen then
                if not AncestorsVisible(DotsHost) then
                    Popup:Close();
                else
                    NormalizePopupZ();
                    UpdatePopupPosition();
                end;
            end;
        end);

        table.insert(Library.Popups, Popup);
        setmetatable(Popup, BaseCard);
        Popup:Resize();
        return Popup;
    end;

    function Funcs:AddRow(Columns)
        local Card = self
        local Container = Card.Container

        local ColumnsCount = type(Columns) == 'number' and math.max(1, Columns) or 2

        local RowOuter = Library:Create('Frame', {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            ZIndex = 1,
            Parent = Container
        })

        Library:Create('UIListLayout', {
            FillDirection = Enum.FillDirection.Horizontal,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 8),
            Parent = RowOuter
        })

        local Boxes = {}

        for i = 1, ColumnsCount do
            local Box = { Type = 'Card' }

            local BoxContainer = Library:Create('Frame', {
                BackgroundTransparency = 1,
                Size = UDim2.new(1 / ColumnsCount, -((ColumnsCount - 1) * 8) / ColumnsCount, 1, 0),
                ZIndex = 1,
                Parent = RowOuter
            })

            local BoxLayout = Library:Create('UIListLayout', {
                FillDirection = Enum.FillDirection.Vertical,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 4),
                Parent = BoxContainer
            })

            Box.Container = BoxContainer
            setmetatable(Box, BaseCard)

            function Box:Resize()
                local maxHeight = 0
                for _, child in next, RowOuter:GetChildren() do
                    if child:IsA('Frame') then
                        local layout = child:FindFirstChildOfClass('UIListLayout')
                        if layout and layout.AbsoluteContentSize.Y > maxHeight then
                            maxHeight = layout.AbsoluteContentSize.Y
                        end
                    end
                end
                RowOuter.Size = UDim2.new(1, 0, 0, maxHeight)
                if Card.Resize then
                    Card:Resize()
                end
            end

            BoxLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
                Box:Resize()
            end)

            table.insert(Boxes, Box)
        end

        Card:AddBlank(1)
        if Card.Resize then Card:Resize() end

        return unpack(Boxes)
    end;
    function Funcs:AddLabel(Text, DoesWrap)
        local Label = {};

        local Card = self;
        local Container = Card.Container;

        local TextLabel = Library:CreateLabel({
            Size = UDim2.new(1, 0, 0, 18);
            TextSize = Library.FontSize;
            Text = Text;
            TextWrapped = DoesWrap or false,
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 5;
            Parent = Container;
        });
        if DoesWrap then
            local Y = select(2, Library:GetTextBounds(Text, Library.Font, Library.FontSize, Vector2.new(TextLabel.AbsoluteSize.X, math.huge)))
            TextLabel.Size = UDim2.new(1, 0, 0, Y)
        else
            Library:Create('UIListLayout', {
                Padding = UDim.new(0, 4);
                FillDirection = Enum.FillDirection.Horizontal;
                HorizontalAlignment = Enum.HorizontalAlignment.Right;
                SortOrder = Enum.SortOrder.LayoutOrder;
                Parent = TextLabel;
            });
        end

        Label.TextLabel = TextLabel;
        Label.Container = Container;
        Label.ParentCard = Card;
        function Label:SetText(Text)
            TextLabel.Text = Text

            if DoesWrap then
                local Y = select(2, Library:GetTextBounds(Text, Library.Font, Library.FontSize, Vector2.new(TextLabel.AbsoluteSize.X, math.huge)))
                TextLabel.Size = UDim2.new(1, 0, 0, Y)
            end

            Card:Resize();
        end

        if (not DoesWrap) then
            setmetatable(Label, BaseAddons);
        end

        Card:AddBlank(8);
        Card:Resize();

        return Label;
    end;
    function Funcs:AddButton(...)
        local Button = {};
        local function ProcessButtonParams(Class, Obj, ...)
            local Props = select(1, ...)
            if type(Props) == 'table' then
                Obj.Text = Props.Text
                Obj.Func = Props.Func
                Obj.DoubleClick = Props.DoubleClick
                Obj.Tooltip = Props.Tooltip
            else
                Obj.Text = select(1, ...)
                Obj.Func = select(2, ...)
            end

            assert(type(Obj.Func) == 'function', 'AddButton: `Func` callback is missing.');
        end

        ProcessButtonParams('Button', Button, ...)

        local Card = self;
        local Container = Card.Container;

        local function CreateBaseButton(Button)
            local Outer = Library:Create('Frame', {
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 0, 24);
                ZIndex = 5;
            });
            local Inner = Library:Create('Frame', {
                BackgroundColor3 = Library.MainColor;
                BackgroundTransparency = Library.Transparency.Button;
                BorderSizePixel = 0;
                Size = UDim2.fromScale(1, 1);
                ZIndex = 6;
                Parent = Outer;
            });
            Library:AddCorner(Inner, Library.Rounding.Button);
            local Label = Library:CreateLabel({
                Size = UDim2.fromScale(1, 1);
                TextSize = Library.FontSize;
                Text = Button.Text;
                TextTruncate = Enum.TextTruncate.AtEnd;
                ZIndex = 7;
                Parent = Inner;
            });
            Library:AddToRegistry(Inner, {
                BackgroundColor3 = 'MainColor';
            });
            Library:RemoveFromRegistry(Label);
            Library:AddToRegistry(Label, { TextColor3 = 'FontColor' });
            local Stroke = Library:AddStroke(Inner, 'OutlineColor', 1 - 45 / 255, 1);
            local function UpdateButtonVisual()
                local Hover = Button._HoverAnim.Value;
                local Active = Button._ActiveAnim.Value;
                Inner.BackgroundColor3 = Library.MainColor:Lerp(Library.AccentColor, Active);
                local T = Library.Transparency.Button + (Library.Transparency.ButtonHover - Library.Transparency.Button) * Hover;
                Inner.BackgroundTransparency = T + (0 - T) * Active;
                Stroke.Transparency = (1 - 45 / 255) + ((1 - 90 / 255) - (1 - 45 / 255)) * Hover;
                local LT = Library.Transparency.Dim + (Library.Transparency.Text - Library.Transparency.Dim) * Hover;
                if not Button.Locked then
                    Label.TextColor3 = Library.FontColor:Lerp(Library.MainColor, Active);
                    Label.TextTransparency = LT + (0 - LT) * Active;
                end;
            end;
            Button._HoverAnim = Library:CreateAnimation(12, 0, UpdateButtonVisual);
            Button._ActiveAnim = Library:CreateAnimation(15, 0, UpdateButtonVisual);
            UpdateButtonVisual();

            local function SetHovered(Hovered)
                Button._HoverAnim.Target = Hovered and 1 or 0;
            end
            local function SetPressed(Pressed)
                Button._Pressed = Pressed
                Button._ActiveAnim.Target = Pressed and 1 or 0;
            end
            Outer.MouseEnter:Connect(function() SetHovered(true) end);
            Outer.MouseLeave:Connect(function()
                SetHovered(false);
                SetPressed(false);
            end);
            Outer.InputBegan:Connect(function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    SetPressed(true);
                    local EndConn;
                    EndConn = InputService.InputEnded:Connect(function(EndInput)
                        if EndInput.UserInputType == Enum.UserInputType.MouseButton1 or EndInput.UserInputType == Enum.UserInputType.Touch then
                            EndConn:Disconnect();
                            SetPressed(false);
                        end
                    end);
                    task.delay(0.6, function()
                        if EndConn then EndConn:Disconnect() end
                        SetPressed(false);
                    end);
                end
            end);

            return Outer, Inner, Label
        end

        local function InitEvents(Button)
            local function WaitForEvent(event, timeout, validator)
                local bindable = Instance.new('BindableEvent')
                local connection = event:Once(function(...)

                    if type(validator) == 'function' and validator(...) then
                        bindable:Fire(true)
                    else
                        bindable:Fire(false)
                    end
                end)
                task.delay(timeout, function()
                    connection:disconnect()
                    bindable:Fire(false)
                end)
                return bindable.Event:Wait()
            end

            local function ValidateClick(Input)
                if Library:MouseIsOverOpenedFrame(Button.Outer) then
                    return false
                end

                if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                    return false
                end

                return true
            end

            Button.Outer.InputBegan:Connect(function(Input)
                if not ValidateClick(Input) then return end

                if Button.Locked then return end

                if Button.DoubleClick then
                    Library:RemoveFromRegistry(Button.Label)
                    Library:AddToRegistry(Button.Label, { TextColor3 = 'AccentColor' })

                    Button.Label.TextColor3 = Library.AccentColor
                    Button.Label.Text = 'Are you sure?'
                    Button.Locked = true

                    local clicked = WaitForEvent(Button.Outer.InputBegan, 0.5, ValidateClick)

                    Library:RemoveFromRegistry(Button.Label)
                    Library:AddToRegistry(Button.Label, { TextColor3 = 'FontColor' })

                    Button.Label.TextColor3 = Library.FontColor
                    Button.Label.Text = Button.Text
                    task.defer(rawset, Button, 'Locked', false)

                    if clicked then
                        Library:SafeCallback(Button.Func)
                    end

                    return
                end

                Library:SafeCallback(Button.Func);
            end)
        end

        Button.Outer, Button.Inner, Button.Label = CreateBaseButton(Button)
        Button.Outer.Parent = Container

        InitEvents(Button)

        function Button:AddTooltip(tooltip)
            if type(tooltip) == 'string' then
                Library:AddToolTip(tooltip, self.Outer)
            end
            return self
        end

        function Button:AddButton(...)
            local SubButton = {}

            ProcessButtonParams('SubButton', SubButton, ...)

            self.Outer.Size = UDim2.new(0.5, -4, 0, 24)

            SubButton.Outer, SubButton.Inner, SubButton.Label = CreateBaseButton(SubButton)

            SubButton.Outer.Position = UDim2.new(1, 8, 0, 0)
            SubButton.Outer.Size = UDim2.new(0.5, -4, 0, 24)
            SubButton.Outer.Parent = self.Outer

            function SubButton:AddTooltip(tooltip)
                if type(tooltip) == 'string' then
                    Library:AddToolTip(tooltip, self.Outer)
                 end
                return SubButton
            end

            if type(SubButton.Tooltip) == 'string' then
                SubButton:AddTooltip(SubButton.Tooltip)
            end

            InitEvents(SubButton)
            return SubButton
        end

        if type(Button.Tooltip) == 'string' then
            Button:AddTooltip(Button.Tooltip)
        end

        Card:AddBlank(8);
        Card:Resize();

        return Button;
    end;

    function Funcs:AddDivider()
        local Card = self;
        local Container = self.Container

        local Divider = {
            Type = 'Divider',
        }

        Card:AddBlank(4);
        local DividerOuter = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 0, 9);
            ZIndex = 5;
            Parent = Container;
        });
        local DividerInner = Library:Create('Frame', {
            BackgroundColor3 = Library.AccentColor;
            BackgroundTransparency = Library.Transparency.Separator;
            BorderSizePixel = 0;
            Position = UDim2.new(0, 0, 0, 4);
            Size = UDim2.new(1, 0, 0, 1);
            ZIndex = 6;
            Parent = DividerOuter;
        });
        Library:AddToRegistry(DividerInner, {
            BackgroundColor3 = 'AccentColor';
        });
        Card:AddBlank(8);
        Card:Resize();
    end

    function Funcs:AddInput(Idx, Info)
        assert(Info.Text, 'AddInput: Missing `Text` string.')

        local Textbox = {
            Value = Info.Default or '';
            Default = Info.Default or '';
            Numeric = Info.Numeric or false;
            Finished = Info.Finished or false;
            Type = 'Input';
            Callback = Info.Callback or function(Value) end;
        };
        local Card = self;
        local Container = Card.Container;

        local InputLabel = Library:CreateLabel({
            Size = UDim2.new(1, 0, 0, 17);
            TextSize = Library.FontSize;
            Text = Info.Text;
            TextColor3 = Library.AccentColor;
            TextTransparency = Library.Transparency.Dim;
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 5;
            Parent = Container;
        });
        Library:RemoveFromRegistry(InputLabel);
        Library:AddToRegistry(InputLabel, { TextColor3 = 'AccentColor' });

        Card:AddBlank(2);

        local TextBoxOuter = Library:Create('Frame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 0, 24);
            ZIndex = 5;
            Parent = Container;
        });
        TextBoxOuter:SetAttribute('PopupRow', 'Input');
        local TextBoxInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = Library.Transparency.Button;
            BorderSizePixel = 0;
            Size = UDim2.fromScale(1, 1);
            ZIndex = 6;
            Parent = TextBoxOuter;
        });
        Library:AddCorner(TextBoxInner, Library.Rounding.Control);
        Library:AddToRegistry(TextBoxInner, {
            BackgroundColor3 = 'MainColor';
        });
        local InputHovered, InputFocused = false, false;
        local InputHoverAnim, InputActiveAnim;
        local InputStroke = Library:AddStroke(TextBoxInner, 'OutlineColor', 1 - 45 / 255, 1);
        local function UpdateInputVisual()
            local Hover = InputHoverAnim.Value;
            local Active = InputActiveAnim.Value;
            TextBoxInner.BackgroundColor3 = Library:LightenColor(Library.MainColor, 1 + 0.05 * Hover + 0.03 * Active);
            InputStroke.Color = Library.OutlineColor:Lerp(Library.AccentColor, Active);
            InputStroke.Transparency = (1 - 45 / 255) + ((1 - 90 / 255) - (1 - 45 / 255)) * Hover;
            InputStroke.Transparency = InputStroke.Transparency + (0 - InputStroke.Transparency) * Active;
            InputLabel.TextColor3 = Library.AccentColor:Lerp(Library.FontColor, math.max(Hover, Active));
            InputLabel.TextTransparency = Library.Transparency.Dim + (Library.Transparency.Text - Library.Transparency.Dim) * math.max(Hover, Active);
        end;
        InputHoverAnim = Library:CreateAnimation(12, 0, UpdateInputVisual);
        InputActiveAnim = Library:CreateAnimation(12, 0, UpdateInputVisual);
        TextBoxOuter.MouseEnter:Connect(function()
            InputHovered = true;
            InputHoverAnim.Target = 1;
        end);
        TextBoxOuter.MouseLeave:Connect(function()
            InputHovered = false;
            InputHoverAnim.Target = InputHovered and 1 or 0;
        end);
        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, TextBoxOuter)
        end

        local Container = Library:Create('Frame', {
            BackgroundTransparency = 1;
            ClipsDescendants = true;

            Position = UDim2.new(0, 8, 0, 0);
            Size = UDim2.new(1, -16, 1, 0);

            ZIndex = 7;
            Parent = TextBoxInner;
        })

        local Box = Library:Create('TextBox', {
            BackgroundTransparency = 1;

            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.fromScale(5, 1),

            Font = Library.Font;
            PlaceholderColor3 = Color3.fromRGB(190, 190, 190);
            PlaceholderText = Info.Placeholder or '';

            Text = Info.Default or '';
            TextColor3 = Library.FontColor;
            TextSize = Library.FontSize;
            TextStrokeTransparency = 0;
            TextXAlignment = Enum.TextXAlignment.Left;

            ZIndex = 7;
            Parent = Container;
        });

        Library:ApplyTextStroke(Box);
        function Textbox:SetValue(Text)
            if Info.MaxLength and #Text > Info.MaxLength then
                Text = Text:sub(1, Info.MaxLength);
            end;

            if Textbox.Numeric then
                if (not tonumber(Text)) and Text:len() > 0 then
                    Text = Textbox.Value
                end
            end

            Textbox.Value = Text;
            Box.Text = Text;

            Library:SafeCallback(Textbox.Callback, Textbox.Value);
            Library:SafeCallback(Textbox.Changed, Textbox.Value);
        end;

        if Textbox.Finished then
            Box.FocusLost:Connect(function(enter)
                if not enter then return end

                Textbox:SetValue(Box.Text);
                Library:AttemptSave();
            end)
        else
            Box:GetPropertyChangedSignal('Text'):Connect(function()
                Textbox:SetValue(Box.Text);
                Library:AttemptSave();
            end);
        end

        local function Update()
            local PADDING = 2
            local reveal = Container.AbsoluteSize.X

            if not Box:IsFocused() or Box.TextBounds.X <= reveal - 2 * PADDING then
                Box.Position = UDim2.new(0, PADDING, 0, 0)
            else
                local cursor = Box.CursorPosition
                if cursor ~= -1 then
                    local subtext = string.sub(Box.Text, 1, cursor-1)
                    local width = TextService:GetTextSize(subtext, Box.TextSize, Box.Font, Vector2.new(math.huge, math.huge)).X

                    local currentCursorPos = Box.Position.X.Offset + width

                    if currentCursorPos < PADDING then
                        Box.Position = UDim2.fromOffset(PADDING-width, 0)
                    elseif currentCursorPos > reveal - PADDING - 1 then
                        Box.Position = UDim2.fromOffset(reveal-width-PADDING-1, 0)
                    end
                end
            end
        end

        task.spawn(Update)

        Box:GetPropertyChangedSignal('Text'):Connect(Update)
        Box:GetPropertyChangedSignal('CursorPosition'):Connect(Update)
        Box.FocusLost:Connect(function()
            InputFocused = false;
            InputActiveAnim.Target = 0;
        end)
        Box.Focused:Connect(function()
            InputFocused = true;
            InputActiveAnim.Target = 1;
        end)
        UpdateInputVisual();

        Library:AddToRegistry(Box, {
            TextColor3 = 'FontColor';
        });

        function Textbox:OnChanged(Func)
            Textbox.Changed = Func;
            Func(Textbox.Value);
        end;

        Card:AddBlank(8);
        Card:Resize();

        Textbox.TextBoxOuter = TextBoxOuter;
        Textbox.TextBoxInner = TextBoxInner;
        Textbox.InputLabel = InputLabel;
        Textbox.Box = Box;
        Options[Idx] = Textbox;

        return Textbox;
    end;

    function Funcs:AddToggle(Idx, Info)
        assert(Info.Text, 'AddInput: Missing `Text` string.')

        local Toggle = {
            Value = Info.Default or false;
            Type = 'Toggle';

            Callback = Info.Callback or function(Value) end;
            Addons = {},
            Risky = Info.Risky,
            Hovered = false,
        };
        local Card = self;
        local Container = Card.Container;

        local ToggleOuter = Library:Create('Frame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.fromOffset(16, 16);
            ZIndex = 5;
            Parent = Container;
        });
        ToggleOuter:SetAttribute('PopupRow', 'Toggle');
        local ToggleInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = Library.Transparency.Card;
            BorderSizePixel = 0;
            Size = UDim2.fromScale(1, 1);
            ZIndex = 6;
            Parent = ToggleOuter;
        });
        Library:AddCorner(ToggleInner, Library.Rounding.Checkbox);
        Library:AddToRegistry(ToggleInner, {
            BackgroundColor3 = 'MainColor';
        });
        local ToggleMark = Library:Create('Frame', {
            Name = 'Mark';
            BackgroundColor3 = Library.AccentColor;
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.fromScale(1, 1);
            ZIndex = 7;
            Parent = ToggleInner;
        });
        Library:AddCorner(ToggleMark, Library.Rounding.Checkbox);
        Library:AddToRegistry(ToggleMark, { BackgroundColor3 = 'AccentColor' });
        local ToggleLabel = Library:CreateLabel({
            Position = UDim2.new(1, 8, 0, 0);
            Size = UDim2.new(0, 200, 1, 0);
            TextSize = Library.FontSize;
            Text = Info.Text;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextTruncate = Enum.TextTruncate.AtEnd;
            ZIndex = 6;
            Parent = ToggleInner;
        });
        Library:Create('UIListLayout', {
            Padding = UDim.new(0, 8);
            FillDirection = Enum.FillDirection.Horizontal;
            HorizontalAlignment = Enum.HorizontalAlignment.Right;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Parent = ToggleLabel;
        });

        local Badge = Library:Create('Frame', {
            Name = 'BindBadge';
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = 1 - 82 / 255;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(0, 0);
            Size = UDim2.fromOffset(0, 20);
            Visible = false;
            Active = true;
            ZIndex = 10;
            Parent = ToggleInner;
        });
        Library:AddCorner(Badge, Library.Rounding.Keybind);
        local BadgeStroke = Library:Create('UIStroke', {
            Color = Library.Black;
            Thickness = 1;
            Transparency = 1;
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
            Parent = Badge;
        });
        local BadgeLabel = Library:CreateLabel({
            Position = UDim2.fromOffset(4, 1);
            Size = UDim2.fromOffset(0, 18);
            TextSize = Library.FontSize;
            Text = 'none';
            TextWrapped = false;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextYAlignment = Enum.TextYAlignment.Center;
            ZIndex = 11;
            Parent = Badge;
        });
        Library:RemoveFromRegistry(BadgeLabel);

        local ToggleRegion = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(0, 160, 0, 16);
            Position = UDim2.fromOffset(0, 0);
            ZIndex = 9;
            Parent = ToggleOuter;
        });

        local Bind = Library:CreateBind(Toggle, 'toggle', {
            Key = Info.Key or Info.BindKey;
            Mode = Info.BindMode or Info.Mode;
            Excludes = Info.Excludes;
            Label = Info.Text;
            NoHUD = Info.NoHUD or Info.HideInKeybinds or false;
        });
        Toggle.Bind = Bind;
        if Bind.Mode == 'always' then
            Bind.Active = true;
            Bind.Value = true;
        elseif Bind.Mode == 'toggle' then
            Bind.Active = Toggle.Value and true or false;
            Bind.Value = Bind.Active;
        elseif Bind.Key == nil then
            Bind.Active = false;
            Bind.Value = false;
        end;

        local BadgeHovered = false;
        local CheckAnim, HoverAnim, BadgeHoverAnim, BadgeActiveAnim;
        local UpdateBadge, UpdateVisual;

        UpdateBadge = function()
            if not Badge then
                return;
            end;
            local Listening = Library.ListeningBind == Bind;
            local BadgeText = Listening and '...' or BindKeyName(Bind.Key);
            local KW, KH = Library:GetTextBounds(BadgeText, Library.Font, Library.FontSize);
            local LabelFull = Library:GetTextBounds(ToggleLabel.Text or Info.Text or '', Library.Font, Library.FontSize);
            local Width = Container.AbsoluteSize.X;
            if Width <= 0 then
                Width = 300;
            end;
            local LabelAvail = math.max(120, Width - 24);
            local DisplayedW = math.min(LabelFull, LabelAvail);
            local BadgeW = KW + 8;
            local BadgeH = KH + 2;
            local BadgeX = 24 + DisplayedW + 4;
            local BadgeY = (16 - BadgeH) / 2;
            local Show = (Bind.Key ~= nil or Listening) and (BadgeX + BadgeW < Width);
            Badge.Position = UDim2.fromOffset(BadgeX, BadgeY);
            Badge.Size = UDim2.fromOffset(BadgeW, BadgeH);
            Badge.Visible = Show;
            BadgeLabel.Text = BadgeText;
            BadgeLabel.Position = UDim2.fromOffset(4, 1);
            BadgeLabel.Size = UDim2.fromOffset(KW, KH);
            local BasePos = ToggleInner.AbsolutePosition;
            local Rect = { X = BasePos.X + BadgeX, Y = BasePos.Y + BadgeY, W = BadgeW, H = BadgeH };
            Bind.BadgeRect = Rect;
            if Listening then
                Library.ListeningBadgeRect = Rect;
            end;

            local OverlayBlocking = Library.ActiveBindOverlay ~= nil;
            BadgeHoverAnim.Target = ((BadgeHovered or Listening) and not OverlayBlocking) and 1 or 0;
            HoverAnim.Target = (Toggle.Hovered and not OverlayBlocking and Library.ActiveKeybind == nil and Library.ListeningBind == nil) and 1 or 0;
            BadgeActiveAnim.Target = Toggle.Value and 1 or 0;

            local Main = Library.MainColor;
            local Accent = Library.AccentColor;
            local Font = Library.FontColor;
            local BadgeHover = BadgeHoverAnim.Value;
            local Active = BadgeActiveAnim.Value;
            local BgBase = ByteColor(Main, 82);
            local Bg = LightenByteColor(BgBase, 1 + BadgeHover * 0.3);
            Badge.BackgroundColor3 = ByteToColor3(Bg);
            Badge.BackgroundTransparency = 1 - Bg.A / 255;
            local Border = MixByteColor({ R = 0, G = 0, B = 0, A = 0 }, ByteColor(Accent, 255), math.max(Active * 0.5, BadgeHover * 0.8));
            Border.A = math.max(Border.A, 30);
            if Listening then
                Border = MixByteColor(Border, ByteColor(Accent, 255), 0.6);
            end;
            BadgeStroke.Color = ByteToColor3(Border);
            BadgeStroke.Transparency = 1 - Border.A / 255;
            local KeyCol = MixByteColor(ByteColor(Accent, 82), ByteColor(Accent, 255), Active);
            KeyCol = MixByteColor(KeyCol, ByteColor(Font, 235), BadgeHover);
            if Listening then
                KeyCol = ByteColor(Accent, 255);
            end;
            BadgeLabel.TextColor3 = ByteToColor3(KeyCol);
            BadgeLabel.TextTransparency = 1 - KeyCol.A / 255;
        end;

        UpdateVisual = function()
            local Check = CheckAnim.Value;
            ToggleMark.BackgroundTransparency = 1 - Library.SmoothStep(0, 1, Check);
            ToggleLabel.TextTransparency = Library.Transparency.Dim + (Library.Transparency.Text - Library.Transparency.Dim) * math.max(Check, HoverAnim.Value);
            UpdateBadge();
        end;

        function Toggle:UpdateVisual()
            if UpdateVisual then
                UpdateVisual();
            end;
        end;

        function Toggle:UpdateBindVisual()
            UpdateBadge();
        end;

        CheckAnim = Library:CreateAnimation(8, Toggle.Value and 1 or 0, function()
            UpdateVisual();
        end);
        HoverAnim = Library:CreateAnimation(10, 0, function()
            UpdateVisual();
        end);
        BadgeHoverAnim = Library:CreateAnimation(12, 0, function()
            UpdateBadge();
        end);
        BadgeActiveAnim = Library:CreateAnimation(8, Toggle.Value and 1 or 0, function()
            UpdateBadge();
        end);

        local function UpdateToggleLabelWidth()
            local Width = Container.AbsoluteSize.X;
            if Width <= 0 then
                Width = 300;
            end;
            local LabelWidth = math.max(120, Width - 24);
            local AddonWidth = 0;
            for _, Child in next, ToggleLabel:GetChildren() do
                if not Child:IsA('UIListLayout') and Child:IsA('GuiObject') then
                    AddonWidth = AddonWidth + (Child.Size.X.Offset or 0) + 8;
                end;
            end;
            ToggleLabel.Size = UDim2.new(0, LabelWidth, 1, 0);
            local RegionWidth = math.max(16, 24 + LabelWidth - AddonWidth);
            ToggleRegion.Size = UDim2.new(0, math.min(Width, RegionWidth), 0, 16);
            UpdateBadge();
        end;
        Container:GetPropertyChangedSignal('AbsoluteSize'):Connect(UpdateToggleLabelWidth);
        task.defer(UpdateToggleLabelWidth);

        ToggleRegion.MouseEnter:Connect(function()
            Toggle.Hovered = true;
            UpdateBadge();
        end);
        ToggleRegion.MouseLeave:Connect(function()
            Toggle.Hovered = false;
            UpdateBadge();
        end);
        Badge.MouseEnter:Connect(function()
            BadgeHovered = true;
            UpdateBadge();
        end);
        Badge.MouseLeave:Connect(function()
            BadgeHovered = false;
            UpdateBadge();
        end);
        Badge.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                if Library.ConsumedInput or Library.ActiveKeybind or Library.ActiveBindOverlay then
                    return;
                end;
                if Library.ListeningBind == Bind then
                    return;
                end;
                if Library:IsBlockedByPopup(Badge) then
                    return;
                end;
                if Library.ListeningBind then
                    Library:CancelKeybindCapture();
                end;
                Library.ListeningBind = Bind;
                BadgeHovered = true;
                Library.ConsumedInput = true;
                UpdateBadge();
            end;
        end);

        function Toggle:UpdateColors()
            Toggle:UpdateVisual();
        end;

        function Toggle:Display()
            local On = Toggle.Value;
            CheckAnim.Target = On and 1 or 0;
            Toggle:UpdateVisual();
        end;

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func;
            Func(Toggle.Value);
        end;

        function Toggle:SetBind(Options)
            Options = Options or {};
            if Options.Key ~= nil or Options.BindKey ~= nil then
                Library:SetBindKey(Bind, Options.Key ~= nil and Options.Key or Options.BindKey);
            end;
            if Options.Mode ~= nil or Options.BindMode ~= nil then
                Library:SetBindMode(Bind, Options.Mode ~= nil and Options.Mode or Options.BindMode);
            end;
            if Options.Excludes ~= nil then
                Bind.Excludes = Options.Excludes;
            end;
            if Bind.Mode == 'toggle' or Bind.Mode == 'always' then
                Bind.Active = Toggle.Value and true or false;
                Bind.Value = Bind.Active;
            end;
            UpdateBadge();
            return Bind;
        end;

        function Toggle:SetValue(Bool)
            Bool = (not not Bool);
            Toggle.Value = Bool;
            Bind.Value = Bool;
            if Bind.Mode == 'toggle' then
                Bind.Active = Bool;
            end;
            if Bool then
                local Ex = Library:ResolveBind(Bind.Excludes);
                if Ex and (Ex.Value or Ex.Active or (Ex.Owner and Ex.Kind == 'toggle' and Ex.Owner.Value)) then
                    Ex.Active = false;
                    Library:ApplyBindValue(Ex, false);
                end;
            end;
            Toggle:Display();

            for _, Addon in next, Toggle.Addons do
                if Addon.Type == 'KeyPicker' and Addon.SyncToggleState then
                    if Addon.Mode == 'Toggle' then
                        Addon.Toggled = Bool;
                        if Addon.Bind then
                            Addon.Bind.Active = Bool;
                            Addon.Bind.Value = Bool;
                        end;
                    end;
                    if Addon.Update then
                        Addon:Update();
                    end;
                end;
            end;

            Library:SafeCallback(Toggle.Callback, Toggle.Value);
            Library:SafeCallback(Toggle.Changed, Toggle.Value);
            Library:UpdateDependencyBoxes();
        end;

        ToggleRegion.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                if Library.ConsumedInput or Library.ActiveKeybind or Library.ActiveBindOverlay or Library.ListeningBind then
                    return;
                end;
                if Library:MouseIsOverOpenedFrame(ToggleOuter) then
                    return;
                end;
                Toggle:SetValue(not Toggle.Value);
                Library:AttemptSave();
            elseif Input.UserInputType == Enum.UserInputType.MouseButton2 then
                if Library.ConsumedInput or Library.ActiveKeybind or Library.ActiveBindOverlay or Library.ListeningBind then
                    return;
                end;
                if Library:MouseIsOverOpenedFrame(ToggleOuter) then
                    return;
                end;
                local X, Y = InputPosition(Input);
                Library:OpenBindOverlay(Bind, X, Y, ToggleInner);
                Library.ConsumedInput = true;
            end;
        end);
        if Toggle.Risky then
            Library:RemoveFromRegistry(ToggleLabel);
            ToggleLabel.TextColor3 = Library.RiskColor;
            Library:AddToRegistry(ToggleLabel, { TextColor3 = 'RiskColor' });
        end;

        Toggle:Display();
        Card:AddBlank(Info.BlankSize or 8);
        Card:Resize();

        Toggle.TextLabel = ToggleLabel;
        Toggle.Container = Container;
        Toggle.ParentCard = Card;
        Toggle.ToggleInner = ToggleInner;
        Toggle.ToggleMark = ToggleMark;
        Toggle.ToggleOuter = ToggleOuter;
        Toggle.ToggleRegion = ToggleRegion;
        Toggle.Badge = Badge;
        Toggle.BadgeLabel = BadgeLabel;
        Toggle.Default = Info.Default or false;
        setmetatable(Toggle, BaseAddons);

        Toggles[Idx] = Toggle;

        Library:UpdateDependencyBoxes();

        return Toggle;
    end;

    function Funcs:AddSlider(Idx, Info)
        assert(Info.Default, 'AddSlider: Missing default value.');
        assert(Info.Text, 'AddSlider: Missing slider text.');
        assert(Info.Min, 'AddSlider: Missing minimum value.');
        assert(Info.Max, 'AddSlider: Missing maximum value.');
        assert(Info.Rounding, 'AddSlider: Missing rounding value.');
        local Slider = {
            Value = Info.Default;
            Default = Info.Default;
            Min = Info.Min;
            Max = Info.Max;
            Rounding = Info.Rounding;
            MaxSize = 232;
            Type = 'Slider';
            Callback = Info.Callback or function(Value) end;
        };

        local Card = self;
        local Container = Card.Container;

        local SliderOuter = Library:Create('Frame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 0, 31);
            ZIndex = 5;
            Parent = Container;
        });
        local SliderLabel;
        if not Info.Compact then
            SliderLabel = Library:CreateLabel({
                Position = UDim2.new(0, 0, 0, 0);
                Size = UDim2.new(1, -64, 0, 17);
                TextSize = Library.FontSize;
                Text = Info.Text;
                TextColor3 = Library.AccentColor;
                TextTransparency = Library.Transparency.Dim;
                TextXAlignment = Enum.TextXAlignment.Left;
                TextTruncate = Enum.TextTruncate.AtEnd;
                ZIndex = 9;
                Parent = SliderOuter;
            });
            Library:RemoveFromRegistry(SliderLabel);
            Library:AddToRegistry(SliderLabel, { TextColor3 = 'AccentColor' });
        end;
        local DisplayLabel = Library:CreateLabel({
            Position = Info.Compact and UDim2.new(0, 0, 0, 0) or UDim2.new(1, -64, 0, 0);
            Size = Info.Compact and UDim2.new(1, 0, 0, 17) or UDim2.new(0, 64, 0, 17);
            TextSize = Library.FontSize;
            TextColor3 = Library.AccentColor;
            TextTransparency = Library.Transparency.Dim;
            Text = 'Infinite';
            TextXAlignment = Enum.TextXAlignment.Right;
            ZIndex = 9;
            Parent = SliderOuter;
        });
        Library:RemoveFromRegistry(DisplayLabel);
        Library:AddToRegistry(DisplayLabel, { TextColor3 = 'AccentColor' });
        local SliderInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = Library.Transparency.Card;
            BorderSizePixel = 0;
            Position = UDim2.new(0, 0, 0, 21.5);
            Size = UDim2.new(1, 0, 0, 7);
            ClipsDescendants = true;
            ZIndex = 6;
            Parent = SliderOuter;
        });

        Library:AddCorner(SliderInner, 3.5);
        Library:AddToRegistry(SliderInner, {
            BackgroundColor3 = 'MainColor';
        });
        local function syncMaxSize()
            local w = SliderInner.AbsoluteSize.X
            if w > 0 and Slider.MaxSize ~= w then
                Slider.MaxSize = w
                Slider:Display()
            end
        end
        SliderInner:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncMaxSize)
        task.defer(syncMaxSize)
        local Fill = Library:Create('Frame', {
            BackgroundColor3 = Library.AccentColor;
            BorderSizePixel = 0;
            Size = UDim2.new(0, 0, 1, 0);
            ZIndex = 7;
            Parent = SliderInner;
        });
        Library:AddCorner(Fill, 3.5);
        Library:AddToRegistry(Fill, {
            BackgroundColor3 = 'AccentColor';
        });

        local SliderHit = Library:Create('Frame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Position = UDim2.new(0, 0, 0, 19);
            Size = UDim2.new(1, 0, 0, 12);
            ZIndex = 8;
            Parent = SliderOuter;
        });
        local IsSliderHovered = false;
        local IsSliderDragging = false;
        local SliderHoverAnim, SliderValueAnim;
        local function UpdateSliderVisual()
            local Hover = SliderHoverAnim and SliderHoverAnim.Value or 0;
            local Active = IsSliderDragging and 1 or 0;
            if SliderLabel then
                SliderLabel.TextColor3 = Library.AccentColor:Lerp(Library.FontColor, Hover);
                SliderLabel.TextTransparency = Library.Transparency.Dim + (Library.Transparency.Text - Library.Transparency.Dim) * Hover;
            end;
            local ValueHighlight = math.max(Hover * 0.65, Active * 0.85);
            DisplayLabel.TextTransparency = Library.Transparency.Dim + (0 - Library.Transparency.Dim) * ValueHighlight;
            local CurrentValue = SliderValueAnim and SliderValueAnim.Value or Slider.Value;
            local X = math.ceil(Library:MapValue(CurrentValue, Slider.Min, Slider.Max, 0, Slider.MaxSize));
            Fill.Size = UDim2.new(0, math.max(4, X), 1, 0);
            Fill.Visible = true;
        end;
        SliderHoverAnim = Library:CreateAnimation(12, 0, UpdateSliderVisual);
        SliderValueAnim = Library:CreateAnimation(20, Slider.Value, UpdateSliderVisual);
        SliderHit.MouseEnter:Connect(function()
            IsSliderHovered = true;
            SliderHoverAnim.Target = 1;
        end);
        SliderHit.MouseLeave:Connect(function()
            IsSliderHovered = false;
            SliderHoverAnim.Target = (IsSliderHovered or IsSliderDragging) and 1 or 0;
        end);
        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, SliderOuter)
        end

        function Slider:UpdateColors()
            UpdateSliderVisual();
        end;

        function Slider:Display()
            local Suffix = Info.Suffix or '';
            if Info.Compact then
                DisplayLabel.Text = Info.Text .. ': ' .. Slider.Value .. Suffix
            elseif Info.HideMax then
                DisplayLabel.Text = string.format('%s', Slider.Value .. Suffix)
            else
                DisplayLabel.Text = string.format('%s/%s', Slider.Value .. Suffix, Slider.Max .. Suffix);
            end

            if SliderValueAnim then
                SliderValueAnim.Target = Slider.Value;
            end;
            UpdateSliderVisual();
        end;
        function Slider:OnChanged(Func)
            Slider.Changed = Func;
            Func(Slider.Value);
        end;
        local function Round(Value)
            if Slider.Rounding == 0 then
                return math.floor(Value);
            end;

            return tonumber(string.format('%.' .. Slider.Rounding .. 'f', Value))
        end;
        function Slider:GetValueFromXOffset(X)
            return Round(Library:MapValue(X, 0, Slider.MaxSize, Slider.Min, Slider.Max));
        end;
        function Slider:SetValue(Str)
            local Num = tonumber(Str);
            if (not Num) then
                return;
            end;

            Num = math.clamp(Num, Slider.Min, Slider.Max);

            Slider.Value = Num;
            Slider:Display();

            Library:SafeCallback(Slider.Callback, Slider.Value);
            Library:SafeCallback(Slider.Changed, Slider.Value);
        end;
        SliderHit.InputBegan:Connect(function(Input)
            if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) and not Library:MouseIsOverOpenedFrame(SliderOuter) then
                IsSliderDragging = true;
                SliderHoverAnim.Target = 1;
                UpdateSliderVisual();
                local function UpdateSlider(PosX)
                    local gPos = SliderInner.AbsolutePosition.X

                    local Diff = PosX - gPos
                    local nX = math.clamp(Diff, 0, Slider.MaxSize)

                    local nValue = Slider:GetValueFromXOffset(nX);
                    local OldValue = Slider.Value;

                    Slider.Value = nValue;

                    Slider:Display();

                    if nValue ~= OldValue then
                        Library:SafeCallback(Slider.Callback, Slider.Value);
                        Library:SafeCallback(Slider.Changed, Slider.Value);
                    end;
                end

                UpdateSlider(Input.Position.X)

                local ChangedConn = InputService.InputChanged:Connect(function(Change)
                    if Change.UserInputType == Enum.UserInputType.MouseMovement or Change == Input then
                        UpdateSlider(Change.Position.X)
                    end
                end)

                local EndedConn
                EndedConn = InputService.InputEnded:Connect(function(EndInput)
                    if EndInput == Input or EndInput.UserInputType == Enum.UserInputType.Touch then
                        ChangedConn:Disconnect()
                        EndedConn:Disconnect()
                        IsSliderDragging = false;
                        SliderHoverAnim.Target = (IsSliderHovered or IsSliderDragging) and 1 or 0;
                        Library:AttemptSave()
                    end
                end)
            end;
        end);

        Slider:Display();
        Card:AddBlank(Info.BlankSize or 8);
        Card:Resize();

        Slider.SliderOuter = SliderOuter;
        Slider.SliderInner = SliderInner;
        Slider.SliderHit = SliderHit;
        Slider.Fill = Fill;
        Slider.DisplayLabel = DisplayLabel;
        Options[Idx] = Slider;

        return Slider;
    end;
    function Funcs:AddDropdown(Idx, Info)
        if Info.SpecialType == 'Player' then
            Info.Values = GetPlayersString();
            Info.AllowNull = true;
        elseif Info.SpecialType == 'Team' then
            Info.Values = GetTeamsString();
            Info.AllowNull = true;
        end;

        assert(Info.Values, 'AddDropdown: Missing dropdown value list.');
        assert(Info.AllowNull or Info.Default, 'AddDropdown: Missing default value. Pass `AllowNull` as true if this was intentional.')

        if (not Info.Text) then
            Info.Compact = true;
        end;

        local Dropdown = {
            Values = Info.Values;
            Value = Info.Multi and {};
            Default = Info.Default;
            Multi = Info.Multi;
            Type = 'Dropdown';
            SpecialType = Info.SpecialType;
            Callback = Info.Callback or function(Value) end;
        };

        local Card = self;
        local Container = Card.Container;

        local RelativeOffset = 0;
        if not Info.Compact then

            local DropdownLabel = Library:CreateLabel({
                Size = UDim2.new(1, 0, 0, 17);
                TextSize = Library.FontSize;
                Text = Info.Text;
                TextXAlignment = Enum.TextXAlignment.Left;
                ZIndex = 5;
                Parent = Container;
            });
            Card:AddBlank(2);
        end

        for _, Element in next, Container:GetChildren() do
            if not Element:IsA('UIListLayout') then
                RelativeOffset = RelativeOffset + Element.Size.Y.Offset;
            end;
        end;

        local DropdownOuter = Library:Create('Frame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 0, 20);
            ZIndex = 5;
            Parent = Container;
        });
        DropdownOuter:SetAttribute('PopupRow', Info.Compact and 'DropdownCompact' or 'Dropdown');
        local DropdownInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = Library.Transparency.Button;
            BorderSizePixel = 0;
            Size = UDim2.fromScale(1, 1);
            ZIndex = 6;
            Parent = DropdownOuter;
        });
        Library:AddCorner(DropdownInner, Library.Rounding.Combo);
        Library:AddToRegistry(DropdownInner, {
            BackgroundColor3 = 'MainColor';
        });

        local DropdownArrow = Library:Create('ImageLabel', {
            AnchorPoint = Vector2.new(0, 0.5);
            BackgroundTransparency = 1;
            Position = UDim2.new(1, -21, 0.5, 0);
            Size = UDim2.new(0, 12, 0, 12);
            Image = 'http://www.roblox.com/asset/?id=6282522798';
            ImageColor3 = Library.AccentColor;
            ImageTransparency = Library.Transparency.Dim;
            ZIndex = 8;
            Parent = DropdownInner;
        });
        Library:AddToRegistry(DropdownArrow, { ImageColor3 = 'AccentColor' });
        local ItemList = Library:CreateLabel({
            Position = UDim2.new(0, 8, 0, 0);
            Size = UDim2.new(1, -34, 1, 0);
            TextSize = Library.FontSize;
            Text = '--';
            TextColor3 = Library.AccentColor;
            TextTransparency = Library.Transparency.Dim;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextTruncate = Enum.TextTruncate.AtEnd;
            ZIndex = 7;
            Parent = DropdownInner;
        });
        Library:RemoveFromRegistry(ItemList);
        Library:AddToRegistry(ItemList, { TextColor3 = 'AccentColor' });
        local DropdownHovered = false;
        local DropdownHoverAnim;
        local function UpdateDropdownVisual()
            local Hover = DropdownHoverAnim and DropdownHoverAnim.Value or 0;
            DropdownInner.BackgroundTransparency = Library.Transparency.Button + (Library.Transparency.ButtonHover - Library.Transparency.Button) * Hover;
            ItemList.TextColor3 = Library.AccentColor:Lerp(Library.FontColor, Hover);
            ItemList.TextTransparency = Library.Transparency.Dim + (Library.Transparency.Text - Library.Transparency.Dim) * Hover;
        end;
        DropdownHoverAnim = Library:CreateAnimation(15, 0, UpdateDropdownVisual);
        DropdownOuter.MouseEnter:Connect(function()
            DropdownHovered = true;
            DropdownHoverAnim.Target = (DropdownHovered or Dropdown.IsOpen) and 1 or 0;
        end);
        DropdownOuter.MouseLeave:Connect(function()
            DropdownHovered = false;
            DropdownHoverAnim.Target = (DropdownHovered or Dropdown.IsOpen) and 1 or 0;
        end);
        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, DropdownOuter)
        end

        local MAX_DROPDOWN_ITEMS = 11;
        local DROPDOWN_ITEM_H = 22;
        local DROPDOWN_ITEM_GAP = 0;
        local DROPDOWN_PAD = 4;
        local ListOuter = Library:Create('Frame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            ZIndex = 20;
            Visible = false;
            Parent = ScreenGui;
        });
        local function RecalculateListPosition()
            ListOuter.Position = UDim2.fromOffset(DropdownOuter.AbsolutePosition.X, DropdownOuter.AbsolutePosition.Y + DropdownOuter.AbsoluteSize.Y + 4);
        end;

        local function RecalculateListSize(YSize)
            ListOuter.Size = UDim2.fromOffset(DropdownOuter.AbsoluteSize.X, YSize or (MAX_DROPDOWN_ITEMS * (DROPDOWN_ITEM_H + DROPDOWN_ITEM_GAP) - DROPDOWN_ITEM_GAP + DROPDOWN_PAD * 2))
        end;
        RecalculateListPosition();
        RecalculateListSize();

        DropdownOuter:GetPropertyChangedSignal('AbsolutePosition'):Connect(RecalculateListPosition);

        local ListInner = Library:Create('Frame', {
            Active = true;
            BackgroundColor3 = Library.BackgroundColor;
            BackgroundTransparency = Library.Transparency.Popup;
            BorderSizePixel = 0;
            Size = UDim2.fromScale(1, 1);
            ClipsDescendants = true;
            ZIndex = 21;
            Parent = ListOuter;
        });
        Library:AddCorner(ListInner, Library.Rounding.Combo);
        Library:AddToRegistry(ListInner, {
            BackgroundColor3 = 'BackgroundColor';
        });
        local ListOpenAnim;
        local DropdownItems = {};
        local function UpdateListOpenAnim(Value)
            Value = Value or ListOpenAnim.Value;
            local Ease = Library:OutCubic(Value);
            local FullH = ListOuter.Size.Y.Offset;
            ListInner.Size = UDim2.new(1, 0, 0, math.max(1, FullH * Ease));
            ListInner.BackgroundTransparency = 1 - (170 / 255) * Ease;
            if Value <= 0.001 and ListOpenAnim.Target == 0 then
                ListOuter.Visible = false;
            end;
        end;
        ListOpenAnim = Library:CreateAnimation(14, 0, UpdateListOpenAnim);
        Library:CreateTicker(function(_, Delta)
            if not ListOuter.Visible then return end;
            local Value = ListOpenAnim.Value;
            local Ease = Library:OutCubic(Value);
            local Count = #DropdownItems;
            for Index, Item in ipairs(DropdownItems) do
                local Delay = Count > 1 and (0.5 * Index / (Count - 1)) or 0;
                local Progress = math.clamp((Value - Delay) / 0.5, 0, 1);
                Item.Progress = math.min(Item.Progress + 18 * Delta, Progress);
                local ItemEase = Library:OutCubic(Item.Progress);
                local ItemAlpha = ItemEase * Ease;
                local Slide = (1 - ItemEase) * 8;
                Item.Update(ItemAlpha, Slide);
            end;
        end);
        local Scrolling = Library:Create('ScrollingFrame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            CanvasSize = UDim2.new(0, 0, 0, 0);
            Position = UDim2.fromOffset(DROPDOWN_PAD, DROPDOWN_PAD);
            Size = UDim2.new(1, -DROPDOWN_PAD * 2, 1, -DROPDOWN_PAD * 2);
            ZIndex = 21;
            Parent = ListInner;

            TopImage = 'rbxasset://textures/ui/Scroll/scroll-middle.png',
            BottomImage = 'rbxasset://textures/ui/Scroll/scroll-middle.png',

            ScrollBarThickness = 6,
            ScrollBarImageColor3 = Library.AccentColor,
        });
        Library:AddToRegistry(Scrolling, {
            ScrollBarImageColor3 = 'AccentColor'
        })

        Library:Create('UIListLayout', {
            Padding = UDim.new(0, DROPDOWN_ITEM_GAP);
            FillDirection = Enum.FillDirection.Vertical;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Parent = Scrolling;
        });
        function Dropdown:Display()
            local Values = Dropdown.Values;
            local Str = '';

            if Info.Multi then
                for Idx, Value in next, Values do
                    if Dropdown.Value[Value] then
                        Str = Str .. Value .. ', ';
                    end;
                end;

                Str = Str:sub(1, #Str - 2);
            else
                Str = Dropdown.Value or '';
            end;

            ItemList.Text = (Str == '' and '--' or Str);
        end;
        function Dropdown:GetActiveValues()
            if Info.Multi then
                local T = {};
                for Value, Bool in next, Dropdown.Value do
                    table.insert(T, Value);
                end;

                return T;
            else
                return Dropdown.Value and 1 or 0;
            end;
        end;

        function Dropdown:BuildDropdownList()
            local Values = Dropdown.Values;
            local Buttons = {};

            for _, Element in next, Scrolling:GetChildren() do
                if not Element:IsA('UIListLayout') then
                    Element:Destroy();
                end;
            end;

            DropdownItems = {};
            local Count = 0;

            for Idx, Value in next, Values do
                local Table = {};
                Count = Count + 1;

                local Button = Library:Create('Frame', {
                    BackgroundTransparency = 1;
                    BorderSizePixel = 0;
                    Size = UDim2.new(1, 0, 0, DROPDOWN_ITEM_H);
                    ZIndex = 23;
                    Active = true,
                    Parent = Scrolling;
                });
                Library:AddCorner(Button, Library.Rounding.Combo);
                local HoverBg = Library:Create('Frame', {
                    BackgroundColor3 = Library.MainColor;
                    BackgroundTransparency = 1;
                    BorderSizePixel = 0;
                    Position = UDim2.fromOffset(0, 8);
                    Size = UDim2.fromScale(1, 1);
                    ZIndex = 23;
                    Parent = Button;
                });
                Library:AddCorner(HoverBg, Library.Rounding.Combo);
                Library:AddToRegistry(HoverBg, { BackgroundColor3 = 'MainColor' });
                local CheckBox = Library:Create('Frame', {
                    BackgroundColor3 = Library.MainColor;
                    BackgroundTransparency = 1;
                    BorderSizePixel = 0;
                    Position = UDim2.new(0, 4, 0.5, -6);
                    Size = UDim2.fromOffset(12, 12);
                    ZIndex = 24;
                    Parent = Button;
                });
                Library:AddCorner(CheckBox, Library.Rounding.Checkbox);
                Library:AddToRegistry(CheckBox, { BackgroundColor3 = 'MainColor' });
                local CheckMark = Library:Create('Frame', {
                    BackgroundColor3 = Library.AccentColor;
                    BackgroundTransparency = 1;
                    BorderSizePixel = 0;
                    Size = UDim2.fromScale(1, 1);
                    ZIndex = 25;
                    Parent = CheckBox;
                });
                Library:AddCorner(CheckMark, Library.Rounding.Checkbox);
                Library:AddToRegistry(CheckMark, { BackgroundColor3 = 'AccentColor' });
                local ButtonLabel = Library:CreateLabel({
                    Active = false;
                    Position = UDim2.new(0, 22, 0, 0);
                    Size = UDim2.new(1, -28, 1, 0);
                    TextSize = Library.FontSize;
                    Text = Value;
                    TextColor3 = Library.FontColor;
                    TextTransparency = 1;
                    TextXAlignment = Enum.TextXAlignment.Left;
                    TextTruncate = Enum.TextTruncate.AtEnd;
                    ZIndex = 25;
                    Parent = Button;
                });
                Library:RemoveFromRegistry(ButtonLabel);
                Library:AddToRegistry(ButtonLabel, { TextColor3 = 'FontColor' });

                local Selected;

                if Info.Multi then
                    Selected = Dropdown.Value[Value];
                else
                    Selected = Dropdown.Value == Value;
                end;

                local ItemHoverAnim, ItemSelectAnim;
                local ItemAlpha, ItemSlide = 0, 8;
                local ItemState = { Progress = 0 };
                local function UpdateItemVisual()
                    local Hover = ItemHoverAnim and ItemHoverAnim.Value or 0;
                    local SelectValue = ItemSelectAnim and ItemSelectAnim.Value or 0;
                    local HoverEase = 1 - (1 - Hover) ^ 2;
                    local CheckT = SmoothStep(0, 1, SelectValue);
                    HoverBg.BackgroundTransparency = 1 - (125 / 255) * HoverEase * ItemAlpha;
                    HoverBg.Position = UDim2.fromOffset(0, ItemSlide);
                    CheckBox.Position = UDim2.new(0, 4, 0.5, -6 + ItemSlide);
                    CheckBox.BackgroundTransparency = 1 - (82 / 255) * ItemAlpha;
                    CheckMark.BackgroundTransparency = 1 - CheckT * ItemAlpha;
                    ButtonLabel.Position = UDim2.new(0, 22, 0, ItemSlide);
                    ButtonLabel.TextTransparency = 1 - (235 / 255) * ItemAlpha;
                    local Color = Library.FontColor;
                    if CheckT > 0.5 then
                        Color = Color:Lerp(Library.AccentColor, (CheckT - 0.5) * 0.6);
                    end;
                    Color = Color:Lerp(Library:LightenColor(Library.FontColor, 1.2), HoverEase);
                    ButtonLabel.TextColor3 = Color;
                end;
                ItemState.Update = function(Alpha, Slide)
                    ItemAlpha = Alpha;
                    ItemSlide = Slide;
                    UpdateItemVisual();
                end;
                DropdownItems[Count] = ItemState;
                ItemHoverAnim = Library:CreateAnimation(18, 0, UpdateItemVisual);
                ItemSelectAnim = Library:CreateAnimation(12, 0, UpdateItemVisual);
                function Table:UpdateButton()
                    if Info.Multi then
                        Selected = Dropdown.Value[Value];
                    else
                        Selected = Dropdown.Value == Value;
                    end;
                    ItemHoverAnim.Target = Table.Hovered and 1 or 0;
                    ItemSelectAnim.Target = Selected and 1 or 0;
                    UpdateItemVisual();
                end;
                Button.MouseEnter:Connect(function()
                    Table.Hovered = true;
                    Table:UpdateButton();
                end);
                Button.MouseLeave:Connect(function()
                    Table.Hovered = false;
                    Table:UpdateButton();
                end);
                ButtonLabel.InputBegan:Connect(function(Input)
                    if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) then
                        local Try = not Selected;

                        if Dropdown:GetActiveValues() == 1 and (not Try) and (not Info.AllowNull) then
                        else
                            if Info.Multi then
                                Selected = Try;

                                if Selected then
                                    Dropdown.Value[Value] = true;
                                else
                                    Dropdown.Value[Value] = nil;
                                end;
                            else
                                Selected = Try;

                                if Selected then
                                    Dropdown.Value = Value;
                                else
                                    Dropdown.Value = nil;
                                end;

                                for _, OtherButton in next, Buttons do
                                    OtherButton:UpdateButton();
                                end;
                            end;

                            Table:UpdateButton();
                            Dropdown:Display();

                            Library:SafeCallback(Dropdown.Callback, Dropdown.Value);
                            Library:SafeCallback(Dropdown.Changed, Dropdown.Value);

                            Library:AttemptSave();
                        end;
                    end;
                end);

                Table:UpdateButton();
                Dropdown:Display();

                Buttons[Button] = Table;
            end;
            Scrolling.CanvasSize = UDim2.fromOffset(0, Count * (DROPDOWN_ITEM_H + DROPDOWN_ITEM_GAP));

            local ListHeight = Count > 0 and math.min(Count * (DROPDOWN_ITEM_H + DROPDOWN_ITEM_GAP) - DROPDOWN_ITEM_GAP + DROPDOWN_PAD * 2, 255) or 0;
            RecalculateListSize(ListHeight);
        end;

        function Dropdown:SetValues(NewValues)
            if NewValues then
                Dropdown.Values = NewValues;
            end;

            Dropdown:BuildDropdownList();
        end;

        function Dropdown:OpenDropdown()
            Dropdown.IsOpen = true;
            if Library:IsInsidePopup(DropdownOuter) then
                Library:RaiseZLayer(ListOuter, 800, 'OverlayZ');
            end;
            ListOuter.Visible = true;
            Library.OpenedFrames[ListOuter] = true;
            DropdownArrow.Rotation = 180;
            ListOpenAnim.Speed = 14;
            ListOpenAnim.Target = 1;
            DropdownHoverAnim.Target = 1;
            UpdateListOpenAnim();
        end;

        function Dropdown:CloseDropdown()
            Dropdown.IsOpen = false;
            Library.OpenedFrames[ListOuter] = nil;
            DropdownArrow.Rotation = 0;
            ListOpenAnim.Speed = 16;
            ListOpenAnim.Target = 0;
            DropdownHoverAnim.Target = DropdownHovered and 1 or 0;
        end;

        function Dropdown:OnChanged(Func)
            Dropdown.Changed = Func;
            Func(Dropdown.Value);
        end;

        function Dropdown:SetValue(Val)
            if Dropdown.Multi then
                local nTable = {};
                for Value, Bool in next, Val do
                    if table.find(Dropdown.Values, Value) then
                        nTable[Value] = true
                    end;
                end;

                Dropdown.Value = nTable;
            else
                if (not Val) then
                    Dropdown.Value = nil;
                elseif table.find(Dropdown.Values, Val) then
                    Dropdown.Value = Val;
                end;
            end;

            Dropdown:BuildDropdownList();

            Library:SafeCallback(Dropdown.Callback, Dropdown.Value);
            Library:SafeCallback(Dropdown.Changed, Dropdown.Value);
        end;

        DropdownOuter.InputBegan:Connect(function(Input)
            if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) and not Library:MouseIsOverOpenedFrame(DropdownOuter) then
                if Dropdown.IsOpen then
                    Dropdown:CloseDropdown();
                else
                    Dropdown:OpenDropdown();
                end;
            end;
        end);
        InputService.InputBegan:Connect(function(Input)
            if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) then
                if not Dropdown.IsOpen then return end;
                local AbsPos, AbsSize = ListOuter.AbsolutePosition, ListOuter.AbsoluteSize;

                if Mouse.X < AbsPos.X or Mouse.X > AbsPos.X + AbsSize.X
                    or Mouse.Y < (AbsPos.Y - 20 - 1) or Mouse.Y > AbsPos.Y + AbsSize.Y then

                    Dropdown:CloseDropdown();
                end;
            end;
        end);
        Dropdown:BuildDropdownList();
        Dropdown:Display();

        local Defaults = {}

        if type(Info.Default) == 'string' then
            local Idx = table.find(Dropdown.Values, Info.Default)
            if Idx then
                table.insert(Defaults, Idx)
            end
        elseif type(Info.Default) == 'table' then
            for _, Value in next, Info.Default do
                local Idx = table.find(Dropdown.Values, Value)
                if Idx then
                    table.insert(Defaults, Idx)
                end
            end
        elseif type(Info.Default) == 'number' and Dropdown.Values[Info.Default] ~= nil then
            table.insert(Defaults, Info.Default)
        end

        if next(Defaults) then
            for i = 1, #Defaults do
                local Index = Defaults[i]
                if Info.Multi then
                    Dropdown.Value[Dropdown.Values[Index]] = true
                else
                    Dropdown.Value = Dropdown.Values[Index];
                end

                if (not Info.Multi) then break end
            end

            Dropdown:BuildDropdownList();
            Dropdown:Display();
        end

        Card:AddBlank(Info.BlankSize or 8);
        Card:Resize();

        Dropdown.DropdownOuter = DropdownOuter;
        Dropdown.DropdownInner = DropdownInner;
        Dropdown.DropdownArrow = DropdownArrow;
        Dropdown.ItemList = ItemList;
        Dropdown.ListOuter = ListOuter;
        Dropdown.ListInner = ListInner;
        Dropdown.Scrolling = Scrolling;
        Options[Idx] = Dropdown;

        return Dropdown;
    end;
    function Funcs:AddDependencyBox()
        local Depbox = {
            Dependencies = {};
        };

        local Card = self;
        local Container = Card.Container;

        local Holder = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 0, 0);
            Visible = false;
            Parent = Container;
        });
        local Frame = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 1, 0);
            Visible = true;
            Parent = Holder;
        });
        local Layout = Library:Create('UIListLayout', {
            FillDirection = Enum.FillDirection.Vertical;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Parent = Frame;
        });
        function Depbox:Resize()
            Holder.Size = UDim2.new(1, 0, 0, Layout.AbsoluteContentSize.Y);
            Card:Resize();
        end;

        Layout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
            Depbox:Resize();
        end);
        Holder:GetPropertyChangedSignal('Visible'):Connect(function()
            Depbox:Resize();
        end);
        function Depbox:Update()
            for _, Dependency in next, Depbox.Dependencies do
                local Elem = Dependency[1];
                local Value = Dependency[2];

                if Elem.Type == 'Toggle' and Elem.Value ~= Value then
                    Holder.Visible = false;
                    Depbox:Resize();
                    return;
                end;
            end;

            Holder.Visible = true;
            Depbox:Resize();
        end;

        function Depbox:SetupDependencies(Dependencies)
            for _, Dependency in next, Dependencies do
                assert(type(Dependency) == 'table', 'SetupDependencies: Dependency is not of type `table`.');
                assert(Dependency[1], 'SetupDependencies: Dependency is missing element argument.');
                assert(Dependency[2] ~= nil, 'SetupDependencies: Dependency is missing value argument.');
            end;

            Depbox.Dependencies = Dependencies;
            Depbox:Update();
        end;

        Depbox.Container = Frame;

        setmetatable(Depbox, BaseCard);

        table.insert(Library.DependencyBoxes, Depbox);

        return Depbox;
    end;

    BaseCard.__index = Funcs;
    BaseCard.__namecall = function(Table, Key, ...)
        return Funcs[Key](...);
    end;
end;
do
    Library.NotificationArea = Library:Create('Frame', {
        BackgroundTransparency = 1;
        Position = UDim2.new(0, Library.NotifyConfig.PositionX, 0, Library.NotifyConfig.PositionY);
        Size = UDim2.new(0, 300, 1, -Library.NotifyConfig.PositionY);
        ZIndex = 100;
        Parent = ScreenGui;
    });
    Library.NotifLayout = Library:Create('UIListLayout', {
        Padding = UDim.new(0, 4);
        FillDirection = Enum.FillDirection.Vertical;
        SortOrder = Enum.SortOrder.LayoutOrder;
        Parent = Library.NotificationArea;
    });
    local function Library_UpdateNotifAlignment()
        local cfg = Library.NotifyConfig
        local area = Library.NotificationArea
        local layout = Library.NotifLayout

        area.Position = UDim2.new(0, cfg.PositionX, 0, cfg.PositionY)
        area.Size     = UDim2.new(0, 300, 1, -cfg.PositionY)

        local align = cfg.Alignment or 'Left'
        if align == 'Left' then
            layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
            area.AnchorPoint = Vector2.new(0, 0)
        elseif align == 'Right' then
            layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
            area.AnchorPoint = Vector2.new(0, 0)
        elseif align == 'Center' then
            layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
            area.AnchorPoint = Vector2.new(0, 0)
        end
    end
    Library.UpdateNotifAlignment = Library_UpdateNotifAlignment
    Library_UpdateNotifAlignment()

    if not Library.LogoAsset and Library.ResolveLogo then
        pcall(function()
            Library:ResolveLogo();
        end);
    end;

    local WatermarkOuter = Library:Create('Frame', {
        Name = 'Watermark';
        AnchorPoint = Vector2.new(1, 0);
        BackgroundColor3 = Library.BackgroundColor;
        BackgroundTransparency = 1 - 175 / 255;
        BorderSizePixel = 0;
        Position = UDim2.new(1, -10, 0, 10);
        Size = UDim2.fromOffset(0, 24);
        Visible = false;
        ZIndex = 200;
        Parent = ScreenGui;
    });
    Library:AddCorner(WatermarkOuter, 8);

    local function NewWatermarkPill()
        local Pill = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = 1 - 82 / 255;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(2, 2);
            Size = UDim2.fromOffset(0, 20);
            ZIndex = 202;
            Parent = WatermarkOuter;
        });
        Library:AddCorner(Pill, 6);
        return Pill;
    end;

    local function NewWatermarkLabel(Parent, Text)
        local Label = Library:CreateLabel({
            Position = UDim2.fromOffset(8, 0);
            Size = UDim2.fromOffset(0, 20);
            TextSize = Library.FontSize;
            Text = Text or '';
            TextWrapped = false;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextYAlignment = Enum.TextYAlignment.Center;
            ZIndex = 203;
            Parent = Parent;
        });
        Library:RemoveFromRegistry(Label);
        return Label;
    end;

    local LogoPill = NewWatermarkPill();
    LogoPill.ZIndex = 202;
    local LogoNameLabel = NewWatermarkLabel(LogoPill, 'velocity.cat');
    local WatermarkLogoImage, WatermarkLogoFallback;
    if Library.LogoAsset then
        local LogoProps = {
            Name = 'WatermarkLogo';
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = 1;
            Image = Library.LogoAsset;
            ImageColor3 = Library.MainColor;
            ImageTransparency = 0;
            ScaleType = Enum.ScaleType.Fit;
            Position = UDim2.fromOffset(7, 4);
            Size = UDim2.fromOffset(15, 12);
            ZIndex = 204;
            Parent = LogoPill;
        };
        if Library.LogoAssetNeedsCrop then
            LogoProps.ImageRectOffset = Library.LogoCropOffset;
            LogoProps.ImageRectSize = Library.LogoCropSize;
        end;
        WatermarkLogoImage = Library:Create('ImageLabel', LogoProps);
    else
        WatermarkLogoFallback = Library:CreateLabel({
            Name = 'WatermarkLogoFallback';
            Position = UDim2.fromOffset(7, 4);
            Size = UDim2.fromOffset(15, 12);
            Text = 'A';
            Font = Enum.Font.GothamBold;
            TextSize = 13;
            TextColor3 = Library.MainColor;
            TextXAlignment = Enum.TextXAlignment.Center;
            TextYAlignment = Enum.TextYAlignment.Center;
            ZIndex = 204;
            Parent = LogoPill;
        });
        Library:RemoveFromRegistry(WatermarkLogoFallback);
    end;

    local UserPill = NewWatermarkPill();
    local UserLabel = NewWatermarkLabel(UserPill, 'developer');
    local MapPill = NewWatermarkPill();
    local MapLabel = NewWatermarkLabel(MapPill, '');
    local PingPill = NewWatermarkPill();
    local PingValueLabel = NewWatermarkLabel(PingPill, '0');
    local PingUnitLabel = NewWatermarkLabel(PingPill, ' ms');
    local VelocityPill = NewWatermarkPill();
    local VelocityValueLabel = NewWatermarkLabel(VelocityPill, '0');
    local VelocityUnitLabel = NewWatermarkLabel(VelocityPill, ' u/s');
    local FpsPill = NewWatermarkPill();
    local FpsValueLabel = NewWatermarkLabel(FpsPill, '60');
    local FpsUnitLabel = NewWatermarkLabel(FpsPill, ' fps');
    local TickPill = NewWatermarkPill();
    local TickValueLabel = NewWatermarkLabel(TickPill, '0');
    local TickUnitLabel = NewWatermarkLabel(TickPill, ' tick');
    local TimePill = NewWatermarkPill();
    local TimeLabel = NewWatermarkLabel(TimePill, '00:00');
    local CustomPill = NewWatermarkPill();
    local CustomLabel = NewWatermarkLabel(CustomPill, '');

    Library.Watermark = WatermarkOuter;
    Library.WatermarkText = CustomLabel;

    local StatsService = nil;
    pcall(function()
        StatsService = game:GetService('Stats');
    end);

    local SmoothedWatermarkW = 0;
    local SmoothedFps = 0;
    local SmoothedVelocity = 0;

    local function WatermarkHidePill(Pill)
        Pill.Visible = false;
    end;

    local function WatermarkStylePill(Pill, Width, OffsetX)
        Pill.Visible = true;
        Pill.Position = UDim2.fromOffset(OffsetX, 2);
        Pill.Size = UDim2.fromOffset(Width, 20);
        Pill.BackgroundColor3 = Library.MainColor;
        Pill.BackgroundTransparency = 1 - 82 / 255;
    end;

    Library:CreateTicker(function(_, Delta)
        Delta = Delta or 0;
        local Opts = Library.WatermarkOptions;
        if not Opts then
            return;
        end;
        if not Opts.Enabled then
            WatermarkOuter.Visible = false;
            return;
        end;
        local Main = Library.MainColor;
        local Back = Library.BackgroundColor;
        local Accent = Library.AccentColor;
        local Font = Library.FontColor;
        local FontSize = Library.FontSize;

        local function Measure(Text)
            local W, H = Library:GetTextBounds(Text, Library.Font, FontSize);
            return W, H;
        end;

        local TimeText = os.date('%H:%M');
        local FrameRate = (Delta > 0) and (1 / Delta) or (SmoothedFps > 0 and SmoothedFps or 60);
        if SmoothedFps == 0 then
            SmoothedFps = FrameRate;
        end;
        SmoothedFps = SmoothedFps + (FrameRate - SmoothedFps) * math.min(2 * Delta, 1);
        local FpsText = string.format('%.0f', SmoothedFps);

        local PingValue = 0;
        if StatsService and StatsService.Network then
            local OkItem, Item = pcall(function()
                return StatsService.Network.ServerStatsItem['Data Ping'];
            end);
            if OkItem and Item then
                local OkVal, Val = pcall(function()
                    return Item:GetValue();
                end);
                if OkVal and type(Val) == 'number' then
                    PingValue = math.floor(Val + 0.5);
                end;
            end;
        end;
        local PingText = string.format('%d', math.clamp(PingValue, 0, 9999));

        local HasVelocity = false;
        local VelocityText = '0';
        if Opts.ShowVelocity then
            local Character = LocalPlayer and LocalPlayer.Character;
            local RootPart = Character and Character:FindFirstChild('HumanoidRootPart');
            local Humanoid = Character and Character:FindFirstChildOfClass('Humanoid');
            local Alive = RootPart ~= nil
                and (Humanoid == nil or (Humanoid.Health or 0) > 0);
            if Alive then
                local Vec = RootPart.AssemblyLinearVelocity or RootPart.Velocity;
                local Speed = 0;
                if Vec and type(Vec.X) == 'number' and type(Vec.Z) == 'number' then
                    Speed = math.sqrt(Vec.X * Vec.X + Vec.Z * Vec.Z);
                end;
                SmoothedVelocity = SmoothedVelocity + (Speed - SmoothedVelocity) * math.min(8 * Delta, 1);
                VelocityText = string.format('%.0f', SmoothedVelocity);
                HasVelocity = true;
            else
                SmoothedVelocity = 0;
            end;
        else
            SmoothedVelocity = 0;
        end;

        local MapText = Library.WatermarkMap;
        if MapText == nil then
            MapText = game.PlaceId ~= nil and tostring(game.PlaceId) or nil;
        elseif MapText == false or MapText == true then
            MapText = nil;
        else
            MapText = tostring(MapText);
        end;
        if MapText == '' then
            MapText = nil;
        end;
        local HasMap = Opts.ShowMap and MapText ~= nil;

        local BrandText = tostring(Library.WatermarkName or 'velocity.cat');
        local NameW = Measure(BrandText);
        local LogoPillW = 7 + 15 + 7 + NameW + 8;
        local UserText = tostring(Library.WatermarkUser or 'developer');
        local UserW = Measure(UserText);
        local MapW = HasMap and Measure(MapText) or 0;
        local PingVW, PingUW = Measure(PingText), Measure(' ms');
        local VelVW, VelUW = Measure(VelocityText), Measure(' u/s');
        local FpsVW, FpsUW = Measure(FpsText), Measure(' fps');
        local TickValText, TickText = '0', ' tick';
        local TickVW, TickUW = 0, 0;
        local HasTick = false;
        local TimeW = Measure(TimeText);
        local CustomText = tostring(Opts.CustomText or '');
        local CustomW = Measure(CustomText);

        local TargetW = 2 + LogoPillW + 2;
        if Opts.Custom then
            TargetW = TargetW + CustomW + 16 + 2;
        else
            if Opts.ShowUser then
                TargetW = TargetW + UserW + 16 + 2;
            end;
            if HasMap then
                TargetW = TargetW + MapW + 16 + 2;
            end;
            if Opts.ShowPing then
                TargetW = TargetW + PingVW + PingUW + 16 + 2;
            end;
            if HasVelocity then
                TargetW = TargetW + VelVW + VelUW + 16 + 2;
            end;
            if Opts.ShowFps then
                TargetW = TargetW + FpsVW + FpsUW + 16 + 2;
            end;
            if HasTick then
                TargetW = TargetW + TickVW + TickUW + 16 + 2;
            end;
            if Opts.ShowTime then
                TargetW = TargetW + TimeW + 16 + 2;
            end;
        end;
        if SmoothedWatermarkW == 0 then
            SmoothedWatermarkW = TargetW;
        end;
        SmoothedWatermarkW = SmoothedWatermarkW + (TargetW - SmoothedWatermarkW) * math.min(8 * Delta, 1);

        WatermarkOuter.Visible = true;
        WatermarkOuter.BackgroundColor3 = Back;
        WatermarkOuter.BackgroundTransparency = 1 - 175 / 255;
        WatermarkOuter.Size = UDim2.fromOffset(SmoothedWatermarkW, 24);

        local Cx = 2;
        LogoPill.Visible = true;
        LogoPill.Position = UDim2.fromOffset(Cx, 2);
        LogoPill.Size = UDim2.fromOffset(LogoPillW, 20);
        LogoPill.BackgroundColor3 = Accent;
        LogoPill.BackgroundTransparency = 0;
        if WatermarkLogoImage then
            WatermarkLogoImage.ImageColor3 = Main;
        end;
        if WatermarkLogoFallback then
            WatermarkLogoFallback.TextColor3 = Main;
        end;
        LogoNameLabel.Text = BrandText;
        LogoNameLabel.Position = UDim2.fromOffset(29, 0);
        LogoNameLabel.Size = UDim2.fromOffset(NameW, 20);
        LogoNameLabel.TextColor3 = Main;
        LogoNameLabel.TextTransparency = 0;
        Cx = Cx + LogoPillW + 2;

        local function DrawTextPill(Pill, Label, Text, TextW)
            WatermarkStylePill(Pill, TextW + 16, Cx);
            Label.Text = Text;
            Label.Position = UDim2.fromOffset(8, 0);
            Label.Size = UDim2.fromOffset(TextW, 20);
            Label.TextColor3 = Accent;
            Label.TextTransparency = 0;
            Cx = Cx + TextW + 16 + 2;
        end;

        local function DrawSplitPill(Pill, ValueLabel, UnitLabel, ValueText, UnitText, VW, UW)
            WatermarkStylePill(Pill, VW + UW + 16, Cx);
            ValueLabel.Text = ValueText;
            ValueLabel.Position = UDim2.fromOffset(8, 0);
            ValueLabel.Size = UDim2.fromOffset(VW, 20);
            ValueLabel.TextColor3 = Accent;
            ValueLabel.TextTransparency = 0;
            UnitLabel.Text = UnitText;
            UnitLabel.Position = UDim2.fromOffset(8 + VW, 0);
            UnitLabel.Size = UDim2.fromOffset(UW, 20);
            UnitLabel.TextColor3 = Accent;
            UnitLabel.TextTransparency = 1 - 82 / 255;
            Cx = Cx + VW + UW + 16 + 2;
        end;

        UserPill.Visible = false;
        MapPill.Visible = false;
        PingPill.Visible = false;
        VelocityPill.Visible = false;
        FpsPill.Visible = false;
        TickPill.Visible = false;
        TimePill.Visible = false;
        CustomPill.Visible = false;

        if Opts.Custom then
            DrawTextPill(CustomPill, CustomLabel, CustomText, CustomW);
        else
            if Opts.ShowUser then
                DrawTextPill(UserPill, UserLabel, UserText, UserW);
            end;
            if HasMap then
                DrawTextPill(MapPill, MapLabel, MapText, MapW);
            end;
            if Opts.ShowPing then
                DrawSplitPill(PingPill, PingValueLabel, PingUnitLabel, PingText, ' ms', PingVW, PingUW);
            end;
            if HasVelocity then
                DrawSplitPill(VelocityPill, VelocityValueLabel, VelocityUnitLabel, VelocityText, ' u/s', VelVW, VelUW);
            end;
            if Opts.ShowFps then
                DrawSplitPill(FpsPill, FpsValueLabel, FpsUnitLabel, FpsText, ' fps', FpsVW, FpsUW);
            end;
            if HasTick then
                DrawSplitPill(TickPill, TickValueLabel, TickUnitLabel, TickValText, TickText, TickVW, TickUW);
            end;
            if Opts.ShowTime then
                DrawTextPill(TimePill, TimeLabel, TimeText, TimeW);
            end;
        end;
    end);

    local KeybindOuter = Library:Create('Frame', {
        Name = 'Keybinds';
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(10, 0);
        Size = UDim2.fromOffset(0, 0);
        Visible = false;
        ZIndex = 100;
        Parent = ScreenGui;
    });
    Library.KeybindFrame = KeybindOuter;
    Library.KeybindContainer = KeybindOuter;

    local Header = Library:Create('Frame', {
        Name = 'Header';
        BackgroundColor3 = Library.BackgroundColor;
        BackgroundTransparency = 1 - 175 / 255;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(0, 0);
        Size = UDim2.fromOffset(0, 24);
        ZIndex = 101;
        Parent = KeybindOuter;
    });
    Library:AddCorner(Header, 8);
    local IconBox = Library:Create('Frame', {
        Name = 'Icon';
        BackgroundColor3 = Library.AccentColor;
        BackgroundTransparency = 0;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(2, 2);
        Size = UDim2.fromOffset(20, 20);
        ZIndex = 102;
        Parent = Header;
    });
    Library:AddCorner(IconBox, 6);
    local IconHost = Library:Create('Frame', {
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(4, 5);
        Size = UDim2.fromOffset(12, 12);
        ZIndex = 103;
        Parent = IconBox;
    });
    local IconDots = {};
    local IconDotLayout = {
        { 0, 1 }, { 3.3, 1 }, { 6.6, 1 }, { 9.9, 1 };
        { 0, 4.3 }, { 3.3, 4.3 }, { 6.6, 4.3 }, { 9.9, 4.3 };
        { 0, 7.6 }, { 3.3, 7.6 }, { 6.6, 7.6, 5.4 };
    };
    for _, Layout in ipairs(IconDotLayout) do
        local Dot = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = 0;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(Layout[1], Layout[2]);
            Size = UDim2.fromOffset(Layout[3] or 2.1, 2.1);
            ZIndex = 103;
            Parent = IconHost;
        });
        Library:AddCorner(Dot, 1);
        table.insert(IconDots, Dot);
    end;
    local HeaderPill = Library:Create('Frame', {
        Name = 'HeaderPill';
        BackgroundColor3 = Library.MainColor;
        BackgroundTransparency = 1 - 82 / 255;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(24, 2);
        Size = UDim2.fromOffset(0, 20);
        ZIndex = 102;
        Parent = Header;
    });
    Library:AddCorner(HeaderPill, 6);
    local HeaderLabel = Library:CreateLabel({
        Position = UDim2.fromOffset(32, 0);
        Size = UDim2.fromOffset(0, 24);
        TextSize = Library.FontSize;
        Text = 'keybinds';
        TextWrapped = false;
        TextXAlignment = Enum.TextXAlignment.Left;
        TextYAlignment = Enum.TextYAlignment.Center;
        ZIndex = 103;
        Parent = Header;
    });
    Library:RemoveFromRegistry(HeaderLabel);

    local KeybindRowStates = {};
    Library.KeybindRows = KeybindRowStates;

    local function GetKeybindRowState(Bind)
        local State = KeybindRowStates[Bind.Id];
        if State then
            return State;
        end;
        local Row = Library:Create('Frame', {
            Name = 'Row_' .. tostring(Bind.Id);
            BackgroundColor3 = Library.BackgroundColor;
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(0, 0);
            Size = UDim2.fromOffset(0, 21);
            Visible = false;
            ZIndex = 104;
            Parent = KeybindOuter;
        });
        Library:AddCorner(Row, 8);
        local NamePill = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(2, 2);
            Size = UDim2.fromOffset(0, 17);
            ZIndex = 105;
            Parent = Row;
        });
        Library:AddCorner(NamePill, 6);
        local ValuePill = Library:Create('Frame', {
            BackgroundColor3 = Library.AccentColor;
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(0, 2);
            Size = UDim2.fromOffset(0, 17);
            Visible = false;
            ZIndex = 105;
            Parent = Row;
        });
        Library:AddCorner(ValuePill, 6);
        local NameLabel = Library:CreateLabel({
            Position = UDim2.fromOffset(10, 0);
            Size = UDim2.fromOffset(0, 22);
            TextSize = Library.FontSize;
            Text = '';
            TextWrapped = false;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextYAlignment = Enum.TextYAlignment.Center;
            ZIndex = 106;
            Parent = Row;
        });
        Library:RemoveFromRegistry(NameLabel);
        local ValueLabel = Library:CreateLabel({
            Position = UDim2.fromOffset(0, 0);
            Size = UDim2.fromOffset(0, 22);
            TextSize = Library.FontSize;
            Text = '';
            TextWrapped = false;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextYAlignment = Enum.TextYAlignment.Center;
            Visible = false;
            ZIndex = 106;
            Parent = Row;
        });
        Library:RemoveFromRegistry(ValueLabel);
        State = {
            Bind = Bind;
            Row = Row;
            NamePill = NamePill;
            NameLabel = NameLabel;
            ValuePill = ValuePill;
            ValueLabel = ValueLabel;
            Alpha = NewTween();
            Offset = NewSpring(0);
            Seen = false;
        };
        KeybindRowStates[Bind.Id] = State;
        return State;
    end;

    local KeybindContainerFade = NewTween();
    local KeybindBaseY = NewSpring(0);

    Library:CreateTicker(function(_, Delta)
        Delta = Delta or 0;
        local Registry = Library.BindRegistry;
        local Entries = {};
        if Library.ShowToggleFrameInKeybinds ~= false then
            local KeybindMode = Library.KeybindMode or 'Active';
            for Index = 1, #Registry do
                local Bind = Registry[Index];
                local Show = Bind.Key ~= nil and not Bind.NoHUD;
                if Show and KeybindMode ~= 'All' then
                    Show = Bind.Active == true;
                end;
                if Show then
                    local Name = Bind.Label;
                    if Name == nil and Bind.Owner and Bind.Owner.TextLabel then
                        Name = Bind.Owner.TextLabel.Text;
                    end;
                    if Name ~= nil and tostring(Name) ~= '' then
                        table.insert(Entries, Bind);
                        if #Entries >= 32 then
                            break;
                        end;
                    end;
                end;
            end;
        end;

        local DesiredAlpha = #Entries > 0 and 1 or 0;
        if KeybindContainerFade.Target ~= DesiredAlpha then
            FadeStart(KeybindContainerFade, DesiredAlpha, 0.2);
        end;
        TweenStep(KeybindContainerFade, Delta);
        if not TweenVisible(KeybindContainerFade) then
            KeybindOuter.Visible = false;
            return;
        end;
        local MasterAlpha = math.clamp(KeybindContainerFade.Value, 0, 1) * (1 - math.clamp(Library.KeybindTransparency or 0, 0, 1));
        if MasterAlpha <= 0.001 then
            KeybindOuter.Visible = false;
            return;
        end;

        local ScreenH = 1080;
        local Camera = workspace.CurrentCamera;
        if Camera and Camera.ViewportSize and type(Camera.ViewportSize.Y) == 'number' and Camera.ViewportSize.Y > 0 then
            ScreenH = Camera.ViewportSize.Y;
        end;
        local TotalH = 24 + 3 + (#Entries * (21 + 3));
        local TargetBaseY = ScreenH * 0.5 - TotalH * 0.5;
        KeybindBaseY.Target = TargetBaseY;
        SpringStep(KeybindBaseY, Delta);

        local Main = Library.MainColor;
        local Back = Library.BackgroundColor;
        local Accent = Library.AccentColor;
        local FontSize = Library.FontSize;
        local function Measure(Text)
            local W, H = Library:GetTextBounds(Text, Library.Font, FontSize);
            return W, H;
        end;

        KeybindOuter.Visible = true;
        KeybindOuter.Position = UDim2.fromOffset(10, KeybindBaseY.Value);

        local HeaderTW = Measure('keybinds');
        local HeaderW = 2 + 20 + 2 + HeaderTW + 16 + 2;
        Header.Position = UDim2.fromOffset(0, 0);
        Header.Size = UDim2.fromOffset(HeaderW, 24);
        Header.BackgroundColor3 = Back;
        Header.BackgroundTransparency = 1 - (175 / 255) * MasterAlpha;
        IconBox.BackgroundColor3 = Accent;
        IconBox.BackgroundTransparency = 1 - MasterAlpha;
        for _, Dot in ipairs(IconDots) do
            Dot.BackgroundColor3 = Main;
            Dot.BackgroundTransparency = 1 - MasterAlpha;
        end;
        HeaderPill.Position = UDim2.fromOffset(24, 2);
        HeaderPill.Size = UDim2.fromOffset(HeaderTW + 16, 20);
        HeaderPill.BackgroundColor3 = Main;
        HeaderPill.BackgroundTransparency = 1 - (82 / 255) * MasterAlpha;
        HeaderLabel.Position = UDim2.fromOffset(32, 0);
        HeaderLabel.Size = UDim2.fromOffset(HeaderTW, 24);
        HeaderLabel.TextColor3 = Accent;
        HeaderLabel.TextTransparency = 1 - MasterAlpha;

        for _, State in pairs(KeybindRowStates) do
            State.Seen = false;
        end;

        local CurrentOffsetY = 24 + 3;
        for Index = 1, #Entries do
            local Bind = Entries[Index];
            local State = GetKeybindRowState(Bind);
            State.Bind = Bind;
            if (not State.Seen) and State.Alpha.Value <= 0.01 then
                SpringSnap(State.Offset, CurrentOffsetY);
            end;
            State.Seen = true;
            if State.Alpha.Target ~= 1 then
                FadeStart(State.Alpha, 1, 0.2);
            end;
            State.Offset.Target = CurrentOffsetY;
            TweenStep(State.Alpha, Delta);
            SpringStep(State.Offset, Delta);
            local RowAlpha = math.clamp(State.Alpha.Value, 0, 1) * MasterAlpha;
            local Name = tostring(Bind.Label or '');
            local HasValue = Bind.ValueText ~= nil and tostring(Bind.ValueText) ~= '';
            local ValueText = HasValue and tostring(Bind.ValueText) or '';
            local NameW = Measure(Name);
            local ValueW = HasValue and Measure(ValueText) or 0;
            local NamePillW = NameW + 16;
            local ValuePillW = ValueW + 16;
            local RowW = 2 + NamePillW + 2;
            if HasValue then
                RowW = RowW + ValuePillW + 2;
            end;
            local Row = State.Row;
            Row.Visible = RowAlpha > 0.001;
            Row.Position = UDim2.fromOffset(0, State.Offset.Value);
            Row.Size = UDim2.fromOffset(RowW, 21);
            Row.BackgroundColor3 = Back;
            Row.BackgroundTransparency = 1 - (175 / 255) * RowAlpha;
            State.NamePill.Visible = true;
            State.NamePill.Position = UDim2.fromOffset(2, 2);
            State.NamePill.Size = UDim2.fromOffset(NamePillW, 17);
            State.NamePill.BackgroundColor3 = Main;
            State.NamePill.BackgroundTransparency = 1 - (82 / 255) * RowAlpha;
            State.NameLabel.Visible = true;
            State.NameLabel.Text = Name;
            State.NameLabel.Position = UDim2.fromOffset(10, 0);
            State.NameLabel.Size = UDim2.fromOffset(NameW, 22);
            State.NameLabel.TextColor3 = Accent;
            local NameAlpha = (HasValue or Bind.Mode ~= 'toggle') and 255 or 82;
            State.NameLabel.TextTransparency = 1 - (NameAlpha / 255) * RowAlpha;
            if HasValue then
                local ValueX = 2 + NamePillW + 2;
                State.ValuePill.Visible = true;
                State.ValuePill.Position = UDim2.fromOffset(ValueX, 2);
                State.ValuePill.Size = UDim2.fromOffset(ValuePillW, 17);
                State.ValuePill.BackgroundColor3 = Accent;
                State.ValuePill.BackgroundTransparency = 1 - RowAlpha;
                State.ValueLabel.Visible = true;
                State.ValueLabel.Text = ValueText;
                State.ValueLabel.Position = UDim2.fromOffset(ValueX + 8, 0);
                State.ValueLabel.Size = UDim2.fromOffset(ValueW, 22);
                State.ValueLabel.TextColor3 = Main;
                State.ValueLabel.TextTransparency = 1 - RowAlpha;
            else
                State.ValuePill.Visible = false;
                State.ValueLabel.Visible = false;
            end;
            CurrentOffsetY = CurrentOffsetY + 21 + 3;
        end;

        for Id, State in pairs(KeybindRowStates) do
            if not State.Seen then
                if State.Alpha.Target ~= 0 then
                    FadeStart(State.Alpha, 0, 0.15);
                end;
                TweenStep(State.Alpha, Delta);
                SpringStep(State.Offset, Delta);
                if State.Alpha.Value <= 0.001 then
                    State.Row:Destroy();
                    KeybindRowStates[Id] = nil;
                else
                    local RowAlpha = math.clamp(State.Alpha.Value, 0, 1) * MasterAlpha;
                    local Bind = State.Bind;
                    local Name = tostring(Bind and Bind.Label or '');
                    local NameW = Measure(Name);
                    local RowW = 2 + (NameW + 16) + 2;
                    local Row = State.Row;
                    Row.Visible = RowAlpha > 0.001;
                    Row.Position = UDim2.fromOffset(0, State.Offset.Value);
                    Row.Size = UDim2.fromOffset(RowW, 21);
                    Row.BackgroundColor3 = Back;
                    Row.BackgroundTransparency = 1 - (175 / 255) * RowAlpha;
                    State.NamePill.Visible = false;
                    State.NameLabel.Visible = false;
                    State.ValuePill.Visible = false;
                    State.ValueLabel.Visible = false;
                end;
            end;
        end;
    end);
end;

function Library:SetKeybindMode(Mode)
    assert(Mode == 'All' or Mode == 'Active' or Mode == 'Toggled',
        "SetKeybindMode: Mode must be 'All', 'Active', or 'Toggled'");
    Library.KeybindMode = Mode;
    Library:RefreshKeybinds();
end;

function Library:RefreshKeybinds()
    for _, KeyPicker in ipairs(Library.KeyPickerList) do
        if not KeyPicker.NoUI and KeyPicker.Update then
            pcall(KeyPicker.Update, KeyPicker);
        end;
    end;
end;

function Library:SetWatermarkVisibility(Bool)
    Library.WatermarkOptions.Enabled = not not Bool;
    if Library.Watermark then
        Library.Watermark.Visible = Bool and true or false;
    end;
end;

function Library:SetWatermarkOptions(Options)
    if type(Options) ~= 'table' then
        return;
    end;
    local Canonical = {
        Enabled = 'Enabled';
        ShowFps = 'ShowFps';
        ShowPing = 'ShowPing';
        ShowTime = 'ShowTime';
        ShowUser = 'ShowUser';
        ShowMap = 'ShowMap';
        ShowTick = 'ShowTick';
        ShowVelocity = 'ShowVelocity';
        Custom = 'Custom';
        CustomText = 'CustomText';
    };
    local Alias = {
        enabled = 'Enabled';
        showfps = 'ShowFps';
        showping = 'ShowPing';
        showtime = 'ShowTime';
        showuser = 'ShowUser';
        showmap = 'ShowMap';
        showtick = 'ShowTick';
        showvelocity = 'ShowVelocity';
        custom = 'Custom';
        customtext = 'CustomText';
    };
    for Key, Value in pairs(Options) do
        if Key == 'User' then
            Library.WatermarkUser = Value;
        elseif Key == 'Name' then
            Library.WatermarkName = Value;
        elseif Key == 'Map' then
            Library.WatermarkMap = Value;
        else
            local KeyName = tostring(Key);
            local Target = Canonical[KeyName] or Alias[KeyName:lower()];
            if Target then
                Library.WatermarkOptions[Target] = Value;
            end;
        end;
    end;
end;

function Library:SetWatermark(Text)
    if Text == nil or Text == '' then
        Library.WatermarkOptions.Custom = false;
        Library.WatermarkOptions.CustomText = '';
        return;
    end;
    local Value = tostring(Text);
    Library.WatermarkOptions.Custom = true;
    Library.WatermarkOptions.CustomText = Value;
    Library.WatermarkOptions.Enabled = true;
    if Library.WatermarkText then
        Library.WatermarkText.Text = Value;
    end;
end;
function Library:Notify(Text, Time)
    local cfg     = Library.NotifyConfig
    local barSide = cfg.BarSide   or 'Left'
    local align   = cfg.Alignment or 'Left'

    local XSize, YSize = Library:GetTextBounds(Text, Library.Font, Library.FontSize)
    YSize = YSize + 7

    local BAR_THIN  = 3
    local BAR_THICK = 3

    local innerPosX  = (barSide == 'Left')   and 1 or 1
    local innerPosY  = (barSide == 'Top')    and BAR_THICK or 1
    local innerSizeW = (barSide == 'Left' or barSide == 'Right') and -2 or -2
    local innerSizeH = (barSide == 'Top' or barSide == 'Bottom') and -(BAR_THICK + 1) or -2

    local labelPosX  = (barSide == 'Left')  and BAR_THIN + 2 or 4
    local labelSizeW = (barSide == 'Left' or barSide == 'Right') and -(BAR_THIN + 4) or -4

    local outerAnchor = Vector2.new(0, 0)
    local outerPosX   = 0
    if align == 'Center' then
        outerAnchor = Vector2.new(0.5, 0)
        outerPosX   = 0
    elseif align == 'Right' then
        outerAnchor = Vector2.new(1, 0)
        outerPosX   = 0
    end

    local NotifyOuter = Library:Create('Frame', {
        BackgroundTransparency = 1;
        AnchorPoint = outerAnchor;
        BorderSizePixel = 0;
        Position     = (align == 'Center')
            and UDim2.new(0.5, 0, 0, 0)
            or  (align == 'Right' and UDim2.new(1, 0, 0, 0) or UDim2.new(0, 0, 0, 0));
        Size = UDim2.new(0, 0, 0, YSize);
        ClipsDescendants = true;
        ZIndex = 100;
        Parent = Library.NotificationArea;
    });
    local NotifyInner = Library:Create('Frame', {
        BackgroundColor3 = Library.BackgroundColor;
        BackgroundTransparency = 1 - (205 / 255);
        BorderSizePixel = 0;
        Size = UDim2.new(1, 0, 1, 0);
        ZIndex = 101;
        Parent = NotifyOuter;
    });
    Library:AddCorner(NotifyInner, Library.Rounding.Popup);
    NotifyInner.BackgroundTransparency = math.max(Library.NotifyConfig.Transparency or 0, 1 - (205 / 255));
    Library:AddToRegistry(NotifyInner, {
        BackgroundColor3 = 'BackgroundColor';
    }, true);
    local _tn = NotifyInner.BackgroundTransparency

    local InnerFrame = Library:Create('Frame', {
        BackgroundColor3 = Library.BackgroundColor;
        BorderSizePixel = 0;
        BackgroundTransparency = 1;
        Position = UDim2.new(0, 0, 0, 0);
        Size     = UDim2.new(1, 0, 1, 0);
        ZIndex = 102;
        Parent = NotifyInner;
    });
    local Gradient = Library:Create('UIGradient', {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Library:GetDarkerColor(Library.BackgroundColor)),
            ColorSequenceKeypoint.new(1, Library.BackgroundColor),
        });
        Transparency = NumberSequence.new(1);
        Rotation = -90;
        Parent = InnerFrame;
    });
    Library:AddToRegistry(Gradient, {
        Color = function()
            return ColorSequence.new({
                ColorSequenceKeypoint.new(0, Library:GetDarkerColor(Library.BackgroundColor)),
                ColorSequenceKeypoint.new(1, Library.BackgroundColor),
            });
        end
    });
    Library:AddToRegistry(InnerFrame, {
        BackgroundColor3 = 'BackgroundColor';
    }, true);
    local NotifyLabel = Library:CreateLabel({
        Position = UDim2.new(0, 14, 0, 0);
        Size     = UDim2.new(1, -26, 1, 0);
        Text     = Text;
        Font     = Enum.Font.GothamMedium;
        TextXAlignment = (align == 'Center')
            and Enum.TextXAlignment.Center
            or  Enum.TextXAlignment.Left;
        TextSize = Library.FontSize;
        ZIndex   = 103;
        Parent   = NotifyInner;
    });
    local AccentBar = Library:Create('Frame', {
        BackgroundColor3 = Library.AccentColor;
        BorderSizePixel  = 0;
        ZIndex           = 104;
        Parent           = NotifyOuter;
    });
    Library:AddCorner(AccentBar, 2);
    if barSide == 'Left' then
        AccentBar.Position = UDim2.new(0, 4, 0, 5)
        AccentBar.Size     = UDim2.new(0, 3, 1, -10)
    elseif barSide == 'Right' then
        AccentBar.Position = UDim2.new(1, -7, 0, 5)
        AccentBar.Size     = UDim2.new(0, 3, 1, -10)
    elseif barSide == 'Top' then
        AccentBar.Position = UDim2.new(0, 5, 0, 4)
        AccentBar.Size     = UDim2.new(1, -10, 0, 2)
    elseif barSide == 'Bottom' then
        AccentBar.Position = UDim2.new(0, 5, 1, -6)
        AccentBar.Size     = UDim2.new(1, -10, 0, 2)
    end

    Library:AddToRegistry(AccentBar, {
        BackgroundColor3 = 'AccentColor';
    }, true);
    local finalWidth = XSize + 28
    pcall(NotifyOuter.TweenSize, NotifyOuter,
        UDim2.new(0, finalWidth, 0, YSize), 'Out', 'Quad', 0.4, true);
    task.spawn(function()
        wait(Time or 5);
        pcall(NotifyOuter.TweenSize, NotifyOuter,
            UDim2.new(0, 0, 0, YSize), 'Out', 'Quad', 0.4, true);
        wait(0.4);
        NotifyOuter:Destroy();
    end);
end;

function Library:CreateWindow(...)

    Library:ResolveLogo();
    if Library.ThemePresets[Library.ThemePresetIndex] then
        Library:ApplyThemePreset(Library.ThemePresetIndex, true);
    end;

    local Arguments = { ... }
    local Config = { AnchorPoint = Vector2.zero }

    if type(...) == 'table' then
        Config = ...;
    else
        Config.Title = Arguments[1]
        Config.AutoShow = Arguments[2] or false;
    end

    if type(Config.Title) ~= 'string' then Config.Title = 'No title' end
    if type(Config.TabPadding) ~= 'number' then Config.TabPadding = 0 end
    if type(Config.MenuFadeTime) ~= 'number' then Config.MenuFadeTime = 0.2 end
if Config.Subtitle ~= nil and type(Config.Subtitle) ~= 'string' then Config.Subtitle = nil end

    if typeof(Config.Size) ~= 'UDim2' then Config.Size = UDim2.fromOffset(700, 450) end
    if typeof(Config.Position) ~= 'UDim2' then Config.Position = UDim2.fromOffset(175, 50) end

    if InputService.TouchEnabled then
        local vp = workspace.CurrentCamera.ViewportSize
        local maxWidth = math.min(Config.Size.X.Offset, vp.X - 20)

        local maxHeight = math.min(Config.Size.Y.Offset, vp.Y - 60)
        Config.Size = UDim2.fromOffset(maxWidth, maxHeight)
    end

    if Config.Center then
        Config.AnchorPoint = Vector2.new(0.5, 0.5)
        Config.Position = UDim2.fromScale(0.5, 0.5)
    end

    if Config.WireframeDrag ~= nil then
        Library.WireframeDrag = Config.WireframeDrag
    end

    local Window = {
        Title = Config.Title;
        Tabs = {};
        ActiveTab = nil;
        ActiveSection = nil;
    };

    local Outer = Library:Create('Frame', {
        AnchorPoint = Config.AnchorPoint,
        BackgroundTransparency = 1,
        BorderSizePixel = 0;
        Position = Config.Position,
        Size = Config.Size,
        Visible = false;
        ZIndex = 1;
        Parent = ScreenGui;
    });

    Library:MakeDraggable(Outer, function(Input)
        local Size = Outer.AbsoluteSize;
        local RelX = Input.Position.X - Outer.AbsolutePosition.X;
        local RelY = Input.Position.Y - Outer.AbsolutePosition.Y;
        if RelY <= 8 or RelX <= 8 or RelX >= Size.X - 8 or RelY >= Size.Y - 8 then
            return true;
        end;
        if RelX >= 50 and RelX <= 58 then
            return true;
        end;
        if RelY >= 43 and RelY <= 51 then
            return true;
        end;
        if RelY <= 43 and RelX > Size.X - 51 and RelX <= Size.X - 43 then
            return true;
        end;
        if RelX < 50 and RelY < 43 then
            return true;
        end;
        return false;
    end, true);

    if Config.Resizable then
        Library:MakeResizable(Outer, Config.MinSize, Config.MaxSize)
    end

    local Inner = Library:Create('Frame', {
        Name = "Inner",
        BackgroundColor3 = Library.BackgroundColor;
        BackgroundTransparency = Library.Transparency.Window;
        BorderColor3 = Library.OutlineColor;
        BorderMode = Enum.BorderMode.Inset;
        AnchorPoint = Vector2.new(0.5, 0.5);
        Position = UDim2.fromScale(0.5, 0.5);
        Size = UDim2.fromScale(1, 1);
        ClipsDescendants = true;
        ZIndex = 1;
        Parent = Outer;
    });
    Library:AddCorner(Inner, Library.Rounding.Window);
    Library:AddToRegistry(Inner, {
        BackgroundColor3 = 'BackgroundColor';
        BorderColor3 = 'OutlineColor';
    });

    local Body = Library:Create('Frame', {
        Name = 'Body';
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(0, 0);
        Size = UDim2.fromOffset(Outer.AbsoluteSize.X, Outer.AbsoluteSize.Y);
        ZIndex = 1;
        Parent = Inner;
    });

    local RevealAnim;
    local function SyncWindowReveal()
        local Abs = Outer.AbsoluteSize;
        local W, H = Abs.X, Abs.Y;
        if W <= 0 or H <= 0 then
            W, H = Config.Size.X.Offset, Config.Size.Y.Offset;
            if W <= 0 or H <= 0 then W, H = 700, 450; end;
        end;
        local R = Library:OutCubic(RevealAnim and RevealAnim.Value or 0);
        local SizeX = math.max(1, W * R);
        local SizeY = math.max(1, H * R);
        Inner.Size = UDim2.fromOffset(SizeX, SizeY);
        Body.Size = UDim2.fromOffset(W, H);
        Body.Position = UDim2.fromOffset(math.floor((SizeX - W) * 0.5), math.floor((SizeY - H) * 0.5));
        Inner.BackgroundTransparency = 1 - (175 / 255) * R;
        Outer:SetAttribute('Reveal', R);
    end;
    RevealAnim = Library:CreateAnimation(14, 0, function()
        if RevealAnim.Value <= 0.001 and RevealAnim.Target == 0 then
            Outer.Visible = false;
        end;
        SyncWindowReveal();
    end);
    Outer:GetPropertyChangedSignal('Size'):Connect(SyncWindowReveal);
    SyncWindowReveal();

    local Sidebar = Library:Create('Frame', {
        Name = 'Sidebar';
        BackgroundTransparency = 1;
        Position = UDim2.fromOffset(8, 8);
        Size = UDim2.new(0, 42, 1, -16);
        ZIndex = 2;
        Parent = Body;
    });

    local LogoCard = Library:Create('Frame', {
        Name = 'Logo';
        BackgroundColor3 = Library.MainColor;
        BackgroundTransparency = Library.Transparency.Card;
        BorderSizePixel = 0;
        Size = UDim2.fromOffset(42, 35);
        ZIndex = 2;
        Parent = Sidebar;
    });
    Library:AddCorner(LogoCard, Library.Rounding.Card);
    Library:AddToRegistry(LogoCard, { BackgroundColor3 = 'MainColor' });

    local LogoPill = Library:Create('Frame', {
        Name = 'LogoPill';
        BackgroundColor3 = Library.AccentColor;
        BackgroundTransparency = 0;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(4, 4);
        Size = UDim2.fromOffset(34, 27);
        ZIndex = 3;
        Parent = LogoCard;
    });
    Library:AddCorner(LogoPill, Library.Rounding.Button);
    Library:AddToRegistry(LogoPill, { BackgroundColor3 = 'AccentColor' });

    local LogoImage;
    local LogoSize = Library.CustomLogoSize or Vector2.new(24, 18);
    if Library.LogoAsset then

        local LogoProps = {
            Name = 'LogoImage';
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = 1;
            Image = Library.LogoAsset;
            ImageColor3 = Library.MainColor;
            ImageTransparency = 0;
            ScaleType = Enum.ScaleType.Fit;
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(LogoSize.X, LogoSize.Y);
            ZIndex = 4;
            Parent = LogoPill;
        };
        if Library.LogoAssetNeedsCrop then
            LogoProps.ImageRectOffset = Library.LogoCropOffset;
            LogoProps.ImageRectSize = Library.LogoCropSize;
        end;
        LogoImage = Library:Create('ImageLabel', LogoProps);
        Library:AddToRegistry(LogoImage, { ImageColor3 = 'MainColor' });

        Library:Create('UIAspectRatioConstraint', {
        AspectRatio = 17 / 14,
        AspectType = Enum.AspectType.FitWithinMaxSize,
        DominantAxis = Enum.DominantAxis.Width,
        Parent = LogoImage,
    });
    else

        LogoImage = Library:CreateLabel({
            Name = 'LogoFallback';
            Size = UDim2.fromScale(1, 1);
            Text = 'A';
            Font = Enum.Font.GothamBold;
            TextSize = Library.FontSize + 2;
            TextColor3 = Library.MainColor;
            TextXAlignment = Enum.TextXAlignment.Center;
            TextYAlignment = Enum.TextYAlignment.Center;
            ZIndex = 4;
            Parent = LogoPill;
        });
        Library:AddToRegistry(LogoImage, { TextColor3 = 'MainColor' });
    end;

    local TabArea = Library:Create('ScrollingFrame', {
        Name = 'TabArea';
        BackgroundColor3 = Library.MainColor;
        BackgroundTransparency = Library.Transparency.Card;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(0, 43);
        Size = UDim2.new(0, 42, 1, -43);
        CanvasSize = UDim2.new(0, 0, 0, 0);
        ScrollingDirection = Enum.ScrollingDirection.Y;
        ScrollBarThickness = 0;
        BottomImage = '';
        TopImage = '';
        ZIndex = 2;
        Parent = Sidebar;
    });
    Library:AddCorner(TabArea, Library.Rounding.Card);
    Library:AddToRegistry(TabArea, { BackgroundColor3 = 'MainColor' });
    Library:Create('UIPadding', {
        PaddingTop = UDim.new(0, 4);
        Parent = TabArea;
    });
    local TabListLayout = Library:Create('UIListLayout', {
        Padding = UDim.new(0, 4);
        FillDirection = Enum.FillDirection.Vertical;
        HorizontalAlignment = Enum.HorizontalAlignment.Center;
        SortOrder = Enum.SortOrder.LayoutOrder;
        Parent = TabArea;
    });
    TabListLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
        TabArea.CanvasSize = UDim2.fromOffset(0, TabListLayout.AbsoluteContentSize.Y + 8);
    end);

    local SwatchCount = 0;
    for _ in next, Library.ThemePresets do SwatchCount = SwatchCount + 1; end;
    local SwatchDotD = 6;
    local SwatchDotGap = 3;
    local SwatchBlockH = SwatchCount * SwatchDotD + (SwatchCount - 1) * SwatchDotGap;
    local SwatchArea = Library:Create('Frame', {
        Name = 'ThemeSwatches';
        BackgroundTransparency = 1;
        AnchorPoint = Vector2.new(0.5, 1);

        Position = UDim2.new(0.5, 0, 1, -49);
        Size = UDim2.fromOffset(12, SwatchBlockH);
        ZIndex = 5;
        Parent = Sidebar;
    });
    Library:Create('UIListLayout', {
        Padding = UDim.new(0, SwatchDotGap);
        FillDirection = Enum.FillDirection.Vertical;
        HorizontalAlignment = Enum.HorizontalAlignment.Center;
        SortOrder = Enum.SortOrder.LayoutOrder;
        Parent = SwatchArea;
    });

    for Idx, Preset in next, Library.ThemePresets do
        local SwatchButton = Library:Create('Frame', {
            Name = 'Swatch' .. Idx;
            BackgroundTransparency = 1;
            Size = UDim2.fromOffset(12, SwatchDotD);
            LayoutOrder = Idx;
            ZIndex = 5;
            Parent = SwatchArea;
        });

        local SwatchRing = Library:Create('Frame', {
            BackgroundColor3 = Preset.Accent;
            BackgroundTransparency = 1 - 200 / 255;
            BorderSizePixel = 0;
            AnchorPoint = Vector2.new(0.5, 0.5);
            Position = UDim2.fromScale(0.5, 0.5);
            Size = UDim2.fromOffset(9, 9);
            ZIndex = 5;
            Parent = SwatchButton;
        });
        Library:AddCorner(SwatchRing, 999);
        local SwatchDot = Library:Create('Frame', {
            BackgroundColor3 = Preset.Accent;
            BorderSizePixel = 0;
            AnchorPoint = Vector2.new(0.5, 0.5);
            Position = UDim2.fromScale(0.5, 0.5);
            Size = UDim2.fromOffset(SwatchDotD, SwatchDotD);
            ZIndex = 6;
            Parent = SwatchButton;
        });
        Library:AddCorner(SwatchDot, 999);
        local SwatchAnim = Library:CreateAnimation(14, 0, function(Value)

            local DotSize = SwatchDotD + 1.5 * Value;
            local RingSize = 9 + 1.5 * Value;
            SwatchDot.Size = UDim2.fromOffset(DotSize, DotSize);
            SwatchRing.Size = UDim2.fromOffset(RingSize, RingSize);
        end);
        Library.ThemeSwatches[Idx] = { Ring = SwatchRing, Dot = SwatchDot, Button = SwatchButton, Preset = Preset, Anim = SwatchAnim, Hovered = false };
        SwatchButton.MouseEnter:Connect(function()
            Library.ThemeSwatches[Idx].Hovered = true;
            Library:RefreshThemeSwatches();
        end);
        SwatchButton.MouseLeave:Connect(function()
            Library.ThemeSwatches[Idx].Hovered = false;
            Library:RefreshThemeSwatches();
        end);
        SwatchButton.InputBegan:Connect(function(Input)
            if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) and not Library:MouseIsOverOpenedFrame(SwatchButton) then
                Library:ApplyThemePreset(Idx);
            end
        end);
    end
    Library:RefreshThemeSwatches();

    local Avatar = Library:Create('Frame', {
        Name = 'Avatar';
        BackgroundColor3 = Library.MainColor;
        BackgroundTransparency = Library.Transparency.Card;
        BorderSizePixel = 0;
        AnchorPoint = Vector2.new(0.5, 1);
        Position = UDim2.new(0.5, 0, 1, -4);
        Size = UDim2.fromOffset(35, 35);
        ClipsDescendants = true;
        ZIndex = 5;
        Parent = Sidebar;
    });
    Library:AddCorner(Avatar, 7);
    Library:AddToRegistry(Avatar, { BackgroundColor3 = 'MainColor' });
    local AvatarImage = Library:Create('ImageLabel', {
        Name = 'Portrait';
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Size = UDim2.fromScale(1, 1);
        Position = UDim2.fromOffset(0, 0);
        Image = '';
        ImageTransparency = 0;
        ScaleType = Enum.ScaleType.Crop;
        Visible = false;
        ZIndex = 6;
        Parent = Avatar;
    });
    local AvatarLabel = Library:CreateLabel({
        Name = 'Initial';
        Size = UDim2.fromScale(1, 1);
        Text = (LocalPlayer and tostring(LocalPlayer.Name):sub(1, 1):upper()) or 'U';
        Font = Enum.Font.GothamBold;
        TextSize = Library.FontSize;
        TextXAlignment = Enum.TextXAlignment.Center;
        TextYAlignment = Enum.TextYAlignment.Center;
        ZIndex = 7;
        Parent = Avatar;
    });
    local function SetAvatarImage(Image)
        if type(Image) == 'string' and #Image > 0 then
            AvatarImage.Image = Image;
            AvatarImage.Visible = true;
            AvatarLabel.Visible = false;
            return true;
        end;
        return false;
    end;
    local function LoadPortrait()
        if not (LocalPlayer and LocalPlayer.UserId) then
            return false;
        end;
        local Ok, Content = pcall(function()
            return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150);
        end);
        if Ok and SetAvatarImage(Content) then
            return true;
        end;
        return false;
    end;
    task.spawn(function()
        local ok, DisplayName = pcall(function()
            return LocalPlayer.DisplayName
        end)
        if ok and type(DisplayName) == 'string' and #DisplayName > 0 then
            AvatarLabel.Text = DisplayName:sub(1, 1):upper()
        end
        LoadPortrait();
    end)

    local SectionBar = Library:Create('Frame', {
        Name = 'SectionTabsBar';
        BackgroundColor3 = Library.MainColor;
        BackgroundTransparency = Library.Transparency.Card;
        BorderSizePixel = 0;
        Position = UDim2.new(0, 58, 0, 8);
        Size = UDim2.new(1, -109, 0, 35);
        ZIndex = 2;
        Parent = Body;
    });
    Library:AddCorner(SectionBar, Library.Rounding.Card);
    Library:AddToRegistry(SectionBar, { BackgroundColor3 = 'MainColor' });
    Library:Create('UIPadding', {
        PaddingLeft = UDim.new(0, 4);
        PaddingRight = UDim.new(0, 4);
        PaddingTop = UDim.new(0, 4);
        PaddingBottom = UDim.new(0, 4);
        Parent = SectionBar;
    });
    local SectionPill = Library:Create('Frame', {
        Name = 'ActivePill';
        BackgroundColor3 = Library.AccentColor;
        BackgroundTransparency = 0;
        BorderSizePixel = 0;
        Position = UDim2.new(0, 0, 0, 0);
        Size = UDim2.new(1, 0, 1, 0);
        Visible = false;
        ZIndex = 3;
        Parent = SectionBar;
    });
    Library:AddCorner(SectionPill, Library.Rounding.Button);
    Library:AddToRegistry(SectionPill, { BackgroundColor3 = 'AccentColor' });

    local TopUtil = Library:Create('Frame', {
        Name = 'TopUtil';
        BackgroundColor3 = Library.MainColor;
        BackgroundTransparency = Library.Transparency.Card;
        BorderSizePixel = 0;
        Position = UDim2.new(1, -43, 0, 8);
        Size = UDim2.fromOffset(35, 35);
        ZIndex = 2;
        Parent = Body;
    });
    Library:AddCorner(TopUtil, Library.Rounding.Card);
    Library:AddToRegistry(TopUtil, { BackgroundColor3 = 'MainColor' });
    local SearchButton = Library:Create('Frame', {
        Name = 'SearchButton';
        BackgroundColor3 = Library.MainColor;
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(4, 4);
        Size = UDim2.fromOffset(27, 27);
        ZIndex = 3;
        Parent = TopUtil;
    });
    Library:AddCorner(SearchButton, Library.Rounding.Button);
    Library:AddToRegistry(SearchButton, { BackgroundColor3 = 'MainColor' });

    local SearchRing = Library:Create('Frame', {
        Name = 'SearchRing';
        BackgroundTransparency = 1;
        Position = UDim2.fromOffset(8, 8);
        Size = UDim2.fromOffset(8, 8);
        ZIndex = 4;
        Parent = SearchButton;
    });
    Library:AddCorner(SearchRing, 999);
    local SearchRingStroke = Library:AddStroke(SearchRing, 'FontColor', 1 - 82 / 255, 1.5);
    local SearchHandle = Library:Create('Frame', {
        Name = 'SearchHandle';
        BackgroundColor3 = Library.FontColor;
        BackgroundTransparency = 1 - 82 / 255;
        BorderSizePixel = 0;
        AnchorPoint = Vector2.new(0.5, 0.5);
        Position = UDim2.fromOffset(17, 17);
        Size = UDim2.fromOffset(1.5, 4.5);
        Rotation = -45;
        ZIndex = 4;
        Parent = SearchButton;
    });
    Library:AddCorner(SearchHandle, 999);
    Library:AddToRegistry(SearchHandle, { BackgroundColor3 = 'FontColor' });
    local SearchHoverAnim;
    local function UpdateSearchVisual()
        local Hover = SearchHoverAnim.Value;
        SearchButton.BackgroundTransparency = 1 - (120 / 255) * Hover;
        local IconAlpha = Library.Transparency.Dim + (Library.Transparency.Text - Library.Transparency.Dim) * Hover;
        SearchHandle.BackgroundTransparency = IconAlpha;
        if SearchRingStroke then SearchRingStroke.Transparency = IconAlpha; end;
    end;
    SearchHoverAnim = Library:CreateAnimation(14, 0, UpdateSearchVisual);
    SearchButton.MouseEnter:Connect(function()
        SearchHoverAnim.Target = 1;
    end);
    SearchButton.MouseLeave:Connect(function()
        SearchHoverAnim.Target = 0;
    end);
    UpdateSearchVisual();

    local MainSectionOuter = Library:Create('Frame', {
        Name = 'Content';
        BackgroundTransparency = 1;
        Position = UDim2.new(0, 58, 0, 51);
        Size = UDim2.new(1, -66, 1, -59);
        ZIndex = 2;
        Parent = Body;
    });
    local TabContainer = Library:Create('Frame', {
        Name = 'TabContainer';
        BackgroundTransparency = 1;
        Position = UDim2.new(0, 0, 0, 0);
        Size = UDim2.new(1, 0, 1, 0);
        ZIndex = 2;
        Parent = MainSectionOuter;
    });

    local ActiveSectionCount = 0;
    local SectionPillPlaced = false;
    local function UpdateSectionPillLayout(Value)
        local Count = ActiveSectionCount;
        if Count <= 0 then return end;
        local Index = math.clamp(Value - 1, 0, Count - 1);
        SectionPill.Position = UDim2.new(Index / Count, 0, 0, 0);
        SectionPill.Size = UDim2.new(1 / Count, 0, 1, 0);
    end;
    local SectionPillAnim = Library:CreateAnimation(18, 1, function(Value)
        UpdateSectionPillLayout(Value);
    end);
    local function SnapSectionPill(Index, Count)
        ActiveSectionCount = Count;
        SectionPillPlaced = true;
        SectionPill.Visible = Count > 0;
        SectionPillAnim.Value = Index;
        SectionPillAnim.Target = Index;
        UpdateSectionPillLayout(Index);
    end;
    local function SlideSectionPill(Index, Count)
        if SectionPillPlaced and ActiveSectionCount == Count then
            SectionPillAnim.Target = Index;
        else
            SnapSectionPill(Index, Count);
        end;
    end;

    function Window:SetWindowTitle(Title)
        Window.Title = Title;
    end;
    function Library:SetNotifyTransparency(v)
    v = math.clamp(v or 0, 0, 1)
    Library.NotifyConfig.Transparency = v
    for _, gui in next, Library.NotificationArea:GetChildren() do
        if gui:IsA('Frame') then
            local inner = gui:FindFirstChildOfClass('Frame')
            if inner then
                inner.BackgroundTransparency = math.max(v, 1 - (205 / 255))
                local innerFrame = inner:FindFirstChildOfClass('Frame')
                if innerFrame then
                    innerFrame.BackgroundTransparency = 1
                end
            end
        end
    end
end

function Library:SetKeybindTransparency(v)
    v = math.clamp(v or 0, 0, 1)
    Library.KeybindTransparency = v
end

    function Window:AddTab(Name, TabOptions)
        TabOptions = type(TabOptions) == 'table' and TabOptions or {};
        local Tab = {
            Name = tostring(Name);
            Cards = {};
            TabCards = {};
            Sections = {};
            DefaultSectionName = tostring(TabOptions.DefaultSection or Name);
        };
        local IconIndex = Library:GetIconIndex(TabOptions.Icon or Name);

        local TabButton = Library:Create('Frame', {
            Name = 'Tab_' .. tostring(Name);
            BackgroundColor3 = Library.BackgroundColor;
            BackgroundTransparency = 1;
            Size = UDim2.fromOffset(35, 35);
            ZIndex = 2;
            Parent = TabArea;
        });
        Library:AddCorner(TabButton, Library.Rounding.Button);
        Library:AddToRegistry(TabButton, {
            BackgroundColor3 = 'BackgroundColor';
        });
        local TabButtonBlocker = Library:Create('Frame', {
            BackgroundColor3 = Library.AccentColor;
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.fromScale(1, 1);
            ZIndex = 3;
            Parent = TabButton;
        });
        Library:AddCorner(TabButtonBlocker, Library.Rounding.Button);
        Library:AddToRegistry(TabButtonBlocker, { BackgroundColor3 = 'AccentColor' });

        local TabIcon, TabIconGlyph;
        if Library.IconSheetAsset then
            TabIcon = Library:Create('ImageLabel', {
                Name = 'TabIcon';
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Position = UDim2.fromOffset(6.5, 6.5);
                Size = UDim2.fromOffset(22, 22);
                Image = Library.IconSheetAsset;
                ImageRectOffset = Vector2.new(IconIndex * Library.IconSheetSize, 0);
                ImageRectSize = Vector2.new(Library.IconSheetSize, Library.IconSheetSize);
                ScaleType = Enum.ScaleType.Fit;
                ImageColor3 = Library.AccentColor;
                ImageTransparency = Library.Transparency.Dim;
                ZIndex = 4;
                Parent = TabButton;
            });
            Library:AddToRegistry(TabIcon, { ImageColor3 = 'AccentColor' });
        else
            TabIconGlyph = Library:CreateLabel({
                Name = 'TabIcon';
                Size = UDim2.fromScale(1, 1);
                Text = tostring(Name):sub(1, 1):upper();
                Font = Enum.Font.GothamBold;
                TextSize = Library.FontSize + 2;
                TextColor3 = Library.AccentColor;
                TextTransparency = Library.Transparency.Dim;
                TextXAlignment = Enum.TextXAlignment.Center;
                TextYAlignment = Enum.TextYAlignment.Center;
                ZIndex = 4;
                Parent = TabButton;
            });
            Library:AddToRegistry(TabIconGlyph, { TextColor3 = 'AccentColor' });
        end;
        Library:AddToolTip(tostring(Name), TabButton);

        local IsActive = false;
        local IsHovered = false;
        local HoverAnim, ActiveAnim;

        local function UpdateTabVisual()
            local Hover = HoverAnim.Value;
            local Active = ActiveAnim.Value;

            TabButton.BackgroundTransparency = 1;
            TabButtonBlocker.BackgroundTransparency = 1 - Active;

            local IconColor = Library.AccentColor:Lerp(Library.MainColor, Active);
            local IconAlpha = Library.Transparency.Dim * (1 - Hover);
            IconAlpha = IconAlpha + (0 - IconAlpha) * Active;
            if TabIcon then
                TabIcon.ImageColor3 = IconColor;
                TabIcon.ImageTransparency = IconAlpha;
            else
                TabIconGlyph.TextColor3 = IconColor;
                TabIconGlyph.TextTransparency = IconAlpha;
            end;
        end;

        local function UpdateTabRegistry()
            if TabIcon then
                Library.RegistryMap[TabIcon].Properties.ImageColor3 = IsActive and 'MainColor' or 'AccentColor';
            else
                Library.RegistryMap[TabIconGlyph].Properties.TextColor3 = IsActive and 'MainColor' or 'AccentColor';
            end;
        end;

        local function UpdateTabHover()
            HoverAnim.Target = (IsHovered and not IsActive) and 1 or 0;
        end;

        HoverAnim = Library:CreateAnimation(12, 0, function() UpdateTabVisual(); end);
        ActiveAnim = Library:CreateAnimation(10, 0, function() UpdateTabVisual(); end);

        TabButton.MouseEnter:Connect(function()
            IsHovered = true;
            UpdateTabHover();
        end);
        TabButton.MouseLeave:Connect(function()
            IsHovered = false;
            UpdateTabHover();
        end);

        local TabFrame = Library:Create('Frame', {
            Name = 'TabFrame',
            BackgroundTransparency = 1;
            Position = UDim2.new(0, 0, 0, 0);
            Size = UDim2.new(1, 0, 1, 0);
            Visible = false;
            ZIndex = 2;
            Parent = TabContainer;
        });
        Tab.TabFrame = TabFrame;

        local SectionOrder = 0;
        local ActiveSection = nil;
        local SectionFuncs = {};

        local function SortSections()
            table.sort(Tab.Sections, function(A, B)
                if A.LayoutOrder == B.LayoutOrder then
                    return A.Order < B.Order;
                end;
                return A.LayoutOrder < B.LayoutOrder;
            end);
            local Count = #Tab.Sections;
            for Idx, Sec in ipairs(Tab.Sections) do
                Sec.Index = Idx;
                Sec.Button.LayoutOrder = Idx;
                Sec.Button.Position = UDim2.new((Idx - 1) / Count, 0, 0, 0);
                Sec.Button.Size = UDim2.new(1 / Count, 0, 1, 0);
            end;
            if Window.ActiveTab == Tab and ActiveSection then
                SnapSectionPill(ActiveSection.Index, Count);
            end;
        end;

        local function CreateSection(SectionName, IsImplicit)
            local Sec = {
                Name = tostring(SectionName);
                ParentTab = Tab;
                Cards = Tab.Cards;
                TabCards = Tab.TabCards;
                Order = SectionOrder + 1;
                LayoutOrder = SectionOrder + 1;
                Index = #Tab.Sections + 1;
                Implicit = IsImplicit == true;
                HasContent = false;
            };
            SectionOrder = SectionOrder + 1;

            local SectionButton = Library:Create('Frame', {
                Name = 'Section_' .. tostring(SectionName);
                BackgroundColor3 = Library.BackgroundColor;
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 1, 0);
                Visible = false;
                ZIndex = 4;
                Parent = SectionBar;
            });
            Library:AddCorner(SectionButton, Library.Rounding.Button);
            Library:AddToRegistry(SectionButton, { BackgroundColor3 = 'BackgroundColor' });
            local SectionLabel = Library:CreateLabel({
                Size = UDim2.fromScale(1, 1);
                TextSize = Library.FontSize;
                Text = tostring(SectionName);
                TextColor3 = Library.AccentColor;
                TextTransparency = Library.Transparency.Dim;
                TextXAlignment = Enum.TextXAlignment.Center;
                TextYAlignment = Enum.TextYAlignment.Center;
                TextTruncate = Enum.TextTruncate.AtEnd;
                ZIndex = 5;
                Parent = SectionButton;
            });
            Library:RemoveFromRegistry(SectionLabel);
            Library:AddToRegistry(SectionLabel, { TextColor3 = 'AccentColor' });

            local SectionFrame = Library:Create('Frame', {
                Name = 'SectionFrame',
                BackgroundTransparency = 1;
                Position = UDim2.new(0, 0, 0, 0);
                Size = UDim2.new(1, 0, 1, 0);
                Visible = false;
                ZIndex = 2;
                Parent = TabFrame;
            });

            local LeftSide = Library:Create('ScrollingFrame', {
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Position = UDim2.new(0, 0, 0, 0);
                Size = UDim2.new(0.5, -4, 1, 0);
                CanvasSize = UDim2.new(0, 0, 0, 0);
                BottomImage = '';
                TopImage = '';
                ScrollBarThickness = 0;
                ZIndex = 2;
                Parent = SectionFrame;
            });
            local RightSide = Library:Create('ScrollingFrame', {
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Position = UDim2.new(0.5, 4, 0, 0);
                Size = UDim2.new(0.5, -4, 1, 0);
                CanvasSize = UDim2.new(0, 0, 0, 0);
                BottomImage = '';
                TopImage = '';
                ScrollBarThickness = 0;
                ZIndex = 2;
                Parent = SectionFrame;
            });
            Library:Create('UIListLayout', {
                Padding = UDim.new(0, 8);
                FillDirection = Enum.FillDirection.Vertical;
                SortOrder = Enum.SortOrder.LayoutOrder;
                HorizontalAlignment = Enum.HorizontalAlignment.Center;
                Parent = LeftSide;
            });
            Library:Create('UIListLayout', {
                Padding = UDim.new(0, 8);
                FillDirection = Enum.FillDirection.Vertical;
                SortOrder = Enum.SortOrder.LayoutOrder;
                HorizontalAlignment = Enum.HorizontalAlignment.Center;
                Parent = RightSide;
            });
            for _, Side in next, { LeftSide, RightSide } do
                Side:WaitForChild('UIListLayout'):GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
                    Side.CanvasSize = UDim2.fromOffset(0, Side.UIListLayout.AbsoluteContentSize.Y);
                end);
            end;

            local SecIsActive = false;
            local SecIsHovered = false;
            local SecHoverAnim, SecActiveAnim;

            local function UpdateSectionVisual()
                local Hover = SecHoverAnim.Value;
                local Active = SecActiveAnim.Value;

                SectionButton.BackgroundTransparency = 1 - (90 / 255) * Hover;

                local TextColor = Library.AccentColor:Lerp(Library.MainColor, Active);
                TextColor = TextColor:Lerp(Library.FontColor, Hover * 0.35);
                local TextAlpha = Library.Transparency.Dim;
                TextAlpha = TextAlpha + (0 - TextAlpha) * Active;
                TextAlpha = TextAlpha + (Library.Transparency.Text - TextAlpha) * (Hover * 0.35);
                SectionLabel.TextColor3 = TextColor;
                SectionLabel.TextTransparency = TextAlpha;
            end;

            local function UpdateSectionRegistry()
                Library.RegistryMap[SectionLabel].Properties.TextColor3 = SecIsActive and 'MainColor' or 'AccentColor';
            end;

            local function UpdateSectionHover()
                SecHoverAnim.Target = (SecIsHovered and not SecIsActive) and 1 or 0;
            end;

            SecHoverAnim = Library:CreateAnimation(14, 0, function() UpdateSectionVisual(); end);
            SecActiveAnim = Library:CreateAnimation(12, 0, function() UpdateSectionVisual(); end);

            SectionButton.MouseEnter:Connect(function()
                SecIsHovered = true;
                UpdateSectionHover();
            end);
            SectionButton.MouseLeave:Connect(function()
                SecIsHovered = false;
                UpdateSectionHover();
            end);

            function Sec:Show(Animate)
                for _, OtherSec in ipairs(Tab.Sections) do
                    if OtherSec ~= Sec then
                        OtherSec:Hide();
                    end;
                end;
                SecIsActive = true;
                UpdateSectionRegistry();
                UpdateSectionHover();
                SecActiveAnim.Target = 1;
                ActiveSection = Sec;
                Tab.ActiveSection = Sec;
                if Window.ActiveTab == Tab then
                    Window.ActiveSection = Sec;
                    SectionFrame.Visible = true;
                    local Count = #Tab.Sections;
                    if Animate then
                        SlideSectionPill(Sec.Index, Count);
                    else
                        SnapSectionPill(Sec.Index, Count);
                    end;
                else
                    SectionFrame.Visible = false;
                end;
            end;
            function Sec:Hide()
                SecIsActive = false;
                UpdateSectionRegistry();
                UpdateSectionHover();
                SecActiveAnim.Target = 0;
                SectionFrame.Visible = false;
            end;
            function Sec:SetLayoutOrder(Position)
                Sec.LayoutOrder = Position;
                SortSections();
            end;

            SectionButton.InputBegan:Connect(function(Input)
                if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) and not Library:MouseIsOverOpenedFrame(SectionButton) then
                    Sec:Show(true);
                end;
            end);

            Sec.Button = SectionButton;
            Sec.Label = SectionLabel;
            Sec.Frame = SectionFrame;
            Sec.LeftSide = LeftSide;
            Sec.RightSide = RightSide;
            for Key, Fn in next, SectionFuncs do
                Sec[Key] = Fn;
            end;
            setmetatable(Sec, BaseCard);
            table.insert(Tab.Sections, Sec);
            Sec.Button.Visible = (Window.ActiveTab == Tab);
            if Window.ActiveTab == Tab then
                SortSections();
                if ActiveSection == nil then
                    Sec:Show(false);
                end;
            end;
            return Sec;
        end;

        local function GetDefaultSection()
            local Existing = Tab.Sections[1];
            if not Existing then
                Existing = CreateSection(Tab.DefaultSectionName, true);
            end;
            return Existing;
        end;

        function Tab:AddSection(SectionName)
            if Tab.Panel then
                Tab.Panel.Frame.Visible = false;
            end;
            local First = Tab.Sections[1];
            if #Tab.Sections == 1 and First and First.Implicit and not First.HasContent then
                First.Implicit = false;
                First.Name = tostring(SectionName);
                First.Button.Name = 'Section_' .. tostring(SectionName);
                First.Label.Text = tostring(SectionName);
                return First;
            end;
            return CreateSection(SectionName, false);
        end;
        Tab.AddSubTab = Tab.AddSection;

        function Tab:AddCard(Info)
            return GetDefaultSection():AddCard(Info);
        end;
        function Tab:AddLeftCard(Name)
            return GetDefaultSection():AddLeftCard(Name);
        end;
        function Tab:AddRightCard(Name)
            return GetDefaultSection():AddRightCard(Name);
        end;
        function Tab:AddTabCard(Info)
            return GetDefaultSection():AddTabCard(Info);
        end;
        function Tab:AddLeftTabCard(Name)
            return GetDefaultSection():AddLeftTabCard(Name);
        end;
        function Tab:AddRightTabCard(Name)
            return GetDefaultSection():AddRightTabCard(Name);
        end;

        function Tab:AddPanel()
            if Tab.Panel then
                return Tab.Panel;
            end;
            local Panel = {};
            local Frame = Library:Create('Frame', {
                Name = 'Panel';
                BackgroundColor3 = Library.MainColor;
                BackgroundTransparency = Library.Transparency.Card;
                BorderSizePixel = 0;
                Size = UDim2.fromScale(1, 1);
                ZIndex = 2;
                Parent = TabFrame;
            });
            Library:AddCorner(Frame, Library.Rounding.Card);
            Library:AddToRegistry(Frame, { BackgroundColor3 = 'MainColor' });
            local Container = Library:Create('Frame', {
                Name = 'Container';
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Position = UDim2.fromOffset(10, 10);
                Size = UDim2.new(1, -20, 1, -20);
                ZIndex = 3;
                Parent = Frame;
            });
            Panel.Frame = Frame;
            Panel.Container = Container;
            Tab.Panel = Panel;
            return Panel;
        end;

        function Tab:ShowTab()
            for _, OtherTab in next, Window.Tabs do
                if OtherTab ~= Tab then
                    OtherTab:HideTab();
                end;
            end;

            IsActive = true;
            UpdateTabRegistry();
            UpdateTabHover();
            ActiveAnim.Target = 1;
            TabFrame.Visible = true;

            Window.ActiveTab = Tab;
            Window.ActiveSection = nil;
            for _, OtherTab in next, Window.Tabs do
                if OtherTab ~= Tab then
                    for _, OtherSec in ipairs(OtherTab.Sections) do
                        OtherSec.Button.Visible = false;
                        OtherSec:Hide();
                    end;
                end;
            end;
            local Count = #Tab.Sections;
            for Idx, Sec in ipairs(Tab.Sections) do
                Sec.Index = Idx;
                Sec.Button.LayoutOrder = Idx;
                Sec.Button.Position = UDim2.new((Idx - 1) / Count, 0, 0, 0);
                Sec.Button.Size = UDim2.new(1 / Count, 0, 1, 0);
                Sec.Button.Visible = true;
                Sec:Hide();
            end;
            ActiveSection = nil;
            local First = Tab.Sections[1];
            if First then
                First:Show(false);
            else
                ActiveSectionCount = 0;
                SectionPill.Visible = false;
            end;
            if Tab.Panel then
                Tab.Panel.Frame.Visible = (#Tab.Sections == 0);
            end;
        end;
        function Tab:HideTab()
            IsActive = false;
            UpdateTabRegistry();
            UpdateTabHover();
            ActiveAnim.Target = 0;
            TabFrame.Visible = false;

            for _, Sec in ipairs(Tab.Sections) do
                Sec:Hide();
                Sec.Button.Visible = false;
            end;
            if Window.ActiveTab == Tab then
                Window.ActiveTab = nil;
                Window.ActiveSection = nil;
                ActiveSection = nil;
                ActiveSectionCount = 0;
                SectionPill.Visible = false;
            end;
        end;
        function Tab:SetLayoutOrder(Position)
            TabButton.LayoutOrder = Position;
            TabListLayout:ApplyLayout();
        end;

        function SectionFuncs.AddCard(self, Info)
            local Card = {};
            local BoxOuter = Library:Create('Frame', {
                Name = 'Card_' .. tostring(Info.Name or '');
                BackgroundColor3 = Library.MainColor;
                BackgroundTransparency = Library.Transparency.Card;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 0, 507);
                ZIndex = 2;
                Parent = Info.Side == 1 and self.LeftSide or self.RightSide;
            });
            Library:AddCorner(BoxOuter, Library.Rounding.Card);
            Library:AddToRegistry(BoxOuter, {
                BackgroundColor3 = 'MainColor';
            });
            local BoxInner = Library:Create('Frame', {
                BackgroundTransparency = 1;
                Size = UDim2.fromScale(1, 1);
                ZIndex = 4;
                Parent = BoxOuter;
            });
            local Container = Library:Create('Frame', {
                BackgroundTransparency = 1;
                Position = UDim2.new(0, 10, 0, 10);
                Size = UDim2.new(1, -20, 0, 0);
                ZIndex = 1;
                Parent = BoxInner;
            });
            Library:Create('UIListLayout', {
                FillDirection = Enum.FillDirection.Vertical;
                SortOrder = Enum.SortOrder.LayoutOrder;
                Parent = Container;
            });
            function Card:Resize()
                local Size = 0;
                for _, Element in next, Card.Container:GetChildren() do
                    if (not Element:IsA('UIListLayout')) and Element.Visible then
                        Size = Size + Element.Size.Y.Offset;
                    end;
                end;

                Container.Size = UDim2.new(1, -20, 0, Size);

                BoxOuter.Size = UDim2.new(1, 0, 0, 10 + Size + 10);
            end;

            Card.Container = Container;
            setmetatable(Card, BaseCard);
            Card:Resize();

            self.ParentTab.Cards[Info.Name] = Card;
            self.HasContent = true;

            return Card;
        end;

        function SectionFuncs.AddLeftCard(self, Name)
            return self:AddCard({ Side = 1; Name = Name; });
        end;

        function SectionFuncs.AddRightCard(self, Name)
            return self:AddCard({ Side = 2; Name = Name; });
        end;

        function SectionFuncs.AddTabCard(self, Info)
            local TabCard = {
                Tabs = {};
            };

            local BoxOuter = Library:Create('Frame', {
                Name = 'TabCard_' .. tostring(Info.Name or '');
                BackgroundColor3 = Library.MainColor;
                BackgroundTransparency = Library.Transparency.Card;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 0, 0);
                ZIndex = 2;
                Parent = Info.Side == 1 and self.LeftSide or self.RightSide;
            });
            Library:AddCorner(BoxOuter, Library.Rounding.Card);
            Library:AddToRegistry(BoxOuter, {
                BackgroundColor3 = 'MainColor';
            });
            local BoxInner = Library:Create('Frame', {
                BackgroundTransparency = 1;
                Size = UDim2.fromScale(1, 1);
                ZIndex = 4;
                Parent = BoxOuter;
            });
            local TabCardButtons = Library:Create('Frame', {
                Name = 'Tabs';
                BackgroundColor3 = Library.MainColor;
                BackgroundTransparency = Library.Transparency.Card;
                BorderSizePixel = 0;

                Position = UDim2.new(0, 8, 0, 8);
                Size = UDim2.new(1, -16, 0, 35);
                ZIndex = 5;
                Parent = BoxInner;
            });
            Library:AddCorner(TabCardButtons, Library.Rounding.Card);
            Library:AddToRegistry(TabCardButtons, { BackgroundColor3 = 'MainColor' });
            Library:Create('UIPadding', {
                PaddingLeft = UDim.new(0, 4);
                PaddingRight = UDim.new(0, 4);
                PaddingTop = UDim.new(0, 4);
                PaddingBottom = UDim.new(0, 4);
                Parent = TabCardButtons;
            });

            local TabCardPill = Library:Create('Frame', {
                Name = 'ActivePill';
                BackgroundColor3 = Library.AccentColor;
                BackgroundTransparency = 0;
                BorderSizePixel = 0;
                Position = UDim2.new(0, 0, 0, 0);
                Size = UDim2.new(1, 0, 1, 0);
                Visible = false;
                ZIndex = 6;
                Parent = TabCardButtons;
            });
            Library:AddCorner(TabCardPill, Library.Rounding.Button);
            Library:AddToRegistry(TabCardPill, { BackgroundColor3 = 'AccentColor' });
            local TabCardTabCount = 0;
            local TabCardTabs = {};
            local PillPlaced = false;

            local function UpdatePillLayout(Value)
                local Count = TabCardTabCount;
                if Count <= 0 then return end;

                local Index = Value - 1;
                TabCardPill.Position = UDim2.new(Index / Count, 0, 0, 0);
                TabCardPill.Size = UDim2.new(1 / Count, 0, 1, 0);
            end;

            local PillAnim = Library:CreateAnimation(18, 1, function(Value)
                UpdatePillLayout(Value);
            end);

            function TabCard:AddTab(Name)
                local Tab = {};
                local Button = Library:Create('Frame', {
                    Name = 'Tab_' .. tostring(Name);
                    BackgroundColor3 = Library.BackgroundColor;
                    BackgroundTransparency = 1;
                    BorderSizePixel = 0;
                    Size = UDim2.new(1, 0, 1, 0);
                    ZIndex = 7;
                    Parent = TabCardButtons;
                });
                Library:AddCorner(Button, Library.Rounding.Button);
                Library:AddToRegistry(Button, {
                    BackgroundColor3 = 'BackgroundColor';
                });
                local ButtonLabel = Library:CreateLabel({
                    Size = UDim2.new(1, 0, 1, 0);
                    TextSize = Library.FontSize;
                    Text = Name;
                    TextColor3 = Library.AccentColor;
                    TextTransparency = Library.Transparency.Dim;
                    TextXAlignment = Enum.TextXAlignment.Center;
                    ZIndex = 8;
                    Parent = Button;
                });
                Library:RemoveFromRegistry(ButtonLabel);
                Library:AddToRegistry(ButtonLabel, { TextColor3 = 'AccentColor' });
                local Container = Library:Create('Frame', {
                    BackgroundTransparency = 1;
                    Position = UDim2.new(0, 10, 0, 51);
                    Size = UDim2.new(1, -20, 0, 0);
                    ZIndex = 1;
                    Visible = false;
                    Parent = BoxInner;
                });
                Library:Create('UIListLayout', {
                    FillDirection = Enum.FillDirection.Vertical;
                    SortOrder = Enum.SortOrder.LayoutOrder;
                    Parent = Container;
                });

                local IsActive = false;
                local IsHovered = false;
                local HoverAnim, ActiveAnim;

                local function UpdateButtonVisual()
                    local Hover = HoverAnim.Value;
                    local Active = ActiveAnim.Value;

                    Button.BackgroundTransparency = 1 - (90 / 255) * Hover;

                    local TextColor = Library.AccentColor:Lerp(Library.MainColor, Active);
                    TextColor = TextColor:Lerp(Library.FontColor, Hover * 0.35);
                    local TextAlpha = Library.Transparency.Dim;
                    TextAlpha = TextAlpha + (0 - TextAlpha) * Active;
                    TextAlpha = TextAlpha + (Library.Transparency.Text - TextAlpha) * (Hover * 0.35);
                    ButtonLabel.TextColor3 = TextColor;
                    ButtonLabel.TextTransparency = TextAlpha;
                end;

                local function UpdateButtonRegistry()
                    Library.RegistryMap[ButtonLabel].Properties.TextColor3 = IsActive and 'MainColor' or 'AccentColor';
                end;

                local function UpdateButtonHover()
                    HoverAnim.Target = (IsHovered and not IsActive) and 1 or 0;
                end;

                HoverAnim = Library:CreateAnimation(14, 0, function() UpdateButtonVisual(); end);
                ActiveAnim = Library:CreateAnimation(12, 0, function() UpdateButtonVisual(); end);

                Button.MouseEnter:Connect(function()
                    IsHovered = true;
                    UpdateButtonHover();
                end);
                Button.MouseLeave:Connect(function()
                    IsHovered = false;
                    UpdateButtonHover();
                end);

                function Tab:Show()
                    for _, OtherTab in next, TabCard.Tabs do
                        if OtherTab ~= Tab then
                            OtherTab:Hide();
                        end;
                    end;

                    Container.Visible = true;
                    IsActive = true;
                    UpdateButtonRegistry();
                    UpdateButtonHover();
                    ActiveAnim.Target = 1;

                    TabCardPill.Visible = true;
                    local TargetIndex = Tab.Index;
                    if not PillPlaced then
                        PillPlaced = true;
                        PillAnim.Value = TargetIndex;
                        PillAnim.Target = TargetIndex;
                        UpdatePillLayout(TargetIndex);
                    else
                        PillAnim.Target = TargetIndex;
                    end;

                    Tab:Resize();
                end;
                function Tab:Hide()
                    Container.Visible = false;
                    IsActive = false;
                    UpdateButtonRegistry();
                    UpdateButtonHover();
                    ActiveAnim.Target = 0;
                end;
                function Tab:Resize()
                    local TabCount = TabCardTabCount;
                    if TabCount <= 0 then return end;

                    for Idx, OtherTab in ipairs(TabCardTabs) do
                        OtherTab.Button.Position = UDim2.new((Idx - 1) / TabCount, 0, 0, 0);
                        OtherTab.Button.Size = UDim2.new(1 / TabCount, 0, 1, 0);
                    end;

                    if PillPlaced then
                        UpdatePillLayout(PillAnim.Value);
                    end;

                    if (not Container.Visible) then
                        return;
                    end;

                    local Size = 0;

                    for _, Element in next, Tab.Container:GetChildren() do
                        if (not Element:IsA('UIListLayout')) and Element.Visible then
                            Size = Size + Element.Size.Y.Offset;
                        end;
                    end;

                    Container.Size = UDim2.new(1, -20, 0, Size);
                    BoxOuter.Size = UDim2.new(1, 0, 0, 51 + Size + 10);
                end;
                Button.InputBegan:Connect(function(Input)
                    if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) and not Library:MouseIsOverOpenedFrame(Button) then
                        Tab:Show();
                        Tab:Resize();
                    end;
                end);

                Tab.Container = Container;
                Tab.Button = Button;
                TabCard.Tabs[Name] = Tab;
                TabCardTabCount = TabCardTabCount + 1;
                Tab.Index = TabCardTabCount;
                TabCardTabs[TabCardTabCount] = Tab;

                setmetatable(Tab, BaseCard);

                Tab:Resize();

                if TabCardTabCount == 1 then
                    Tab:Show();
                end;

                return Tab;
            end;

            self.ParentTab.TabCards[Info.Name or ''] = TabCard;
            self.HasContent = true;

            return TabCard;
        end;

        function SectionFuncs.AddLeftTabCard(self, Name)
            return self:AddTabCard({ Name = Name, Side = 1; });
        end;

        function SectionFuncs.AddRightTabCard(self, Name)
            return self:AddTabCard({ Name = Name, Side = 2; });
        end;
        TabButton.InputBegan:Connect(function(Input)
            if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) and not Library:MouseIsOverOpenedFrame(TabButton) then
                Tab:ShowTab();
            end;
        end);
        if #TabContainer:GetChildren() == 1 then
            Tab:ShowTab();
        end;
        Window.Tabs[Name] = Tab;
        return Tab;
    end;

    function Window:SetOpen(Open)
        if Open then
            Outer.Visible = true;
            RevealAnim.Speed = 14;
            RevealAnim.Target = 1;
        else
            RevealAnim.Speed = 16;
            RevealAnim.Target = 0;
        end;
    end;
    Window.Body = Body;
    Window.Inner = Inner;
    table.insert(Library.Windows, Window);

    local ModalElement = Library:Create('TextButton', {
        BackgroundTransparency = 1;
        Size = UDim2.new(0, 0, 0, 0);
        Visible = true;
        Text = '';
        Modal = false;
        Parent = ScreenGui;
    });
    function Library:Toggle()
        Library.Toggled = not Library.Toggled;
        ModalElement.Modal = Library.Toggled;
        for _, W in next, Library.Windows do
            if W.SetOpen then
                W:SetOpen(Library.Toggled);
            end;
        end;
    end

    Library:GiveSignal(InputService.InputBegan:Connect(function(Input, Processed)
        if Library.ConsumedInput or Library.ActiveKeybind or Library.ListeningBind or Library.ActiveBindOverlay then
            return;
        end;
        if Input.UserInputType ~= Enum.UserInputType.Keyboard then
            return;
        end;
        local Pressed = Input.KeyCode and NormalizeBindKey(Input.KeyCode.Name);
        if type(Library.ToggleKeybind) == 'table' and Library.ToggleKeybind.Type == 'KeyPicker' then
            local Bind = Library.ToggleKeybind.Bind;
            if (Bind and Bind.Key ~= nil and Pressed == Bind.Key) or (type(Library.ToggleKeybind.Value) == 'string' and NormalizeBindKey(Library.ToggleKeybind.Value) == Pressed) then
                task.spawn(Library.Toggle);
            end;
        elseif type(Library.ToggleKeybind) == 'string' then
            if Pressed ~= nil and NormalizeBindKey(Library.ToggleKeybind) == Pressed then
                task.spawn(Library.Toggle);
            end;
        elseif Input.KeyCode == Enum.KeyCode.RightControl or (Input.KeyCode == Enum.KeyCode.RightShift and (not Processed)) then
            task.spawn(Library.Toggle);
        end;
    end))

    if Config.AutoShow then task.spawn(Library.Toggle) end

    Window.Holder = Outer;
    return Window;
end;

Library:StartIntro();

local function OnPlayerChange()
    local PlayerList = GetPlayersString();
    for _, Value in next, Options do
        if Value.Type == 'Dropdown' and Value.SpecialType == 'Player' then
            Value:SetValues(PlayerList);
        end;
    end;
end;

Players.PlayerAdded:Connect(OnPlayerChange);
Players.PlayerRemoving:Connect(OnPlayerChange);

if InputService.TouchEnabled then
    local MobileGui = Instance.new("ScreenGui")
    MobileGui.Name = "AlacrityMobileUI"
    MobileGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    ProtectGui(MobileGui)
    MobileGui.Parent = CoreGui

    local BTN_W, BTN_H = 88, 30
    local BTN_GAP      = 40

    local function CreateMobileButton(name, text, startPos)
        local Outer = Library:Create('Frame', {
            Name             = name .. "Outer",
            BackgroundColor3 = Library.BackgroundColor,
            BackgroundTransparency = Library.Transparency.Popup,
            BorderSizePixel  = 0,
            Position         = startPos,
            Size             = UDim2.new(0, BTN_W, 0, BTN_H),
            ZIndex           = 300,
            Parent           = MobileGui,
            Active           = true,
        })
        Library:AddCorner(Outer, Library.Rounding.Button)
        Library:AddToRegistry(Outer, { BackgroundColor3 = 'BackgroundColor' })

        local Inner = Library:Create('Frame', {
            Name             = name .. "Inner",
            BackgroundTransparency = 1,
            BorderSizePixel  = 0,
            Position         = UDim2.new(0, 1, 0, 1),
            Size             = UDim2.new(1, -2, 1, -2),
            ZIndex           = 302,
            Parent           = Outer,
        })

        local Btn = Library:Create('TextButton', {
            Name                = name .. "Btn",
            BackgroundTransparency = 1,
            Size                = UDim2.new(1, 0, 1, 0),
            Font                = Enum.Font.GothamMedium,
            Text                = text,
            TextColor3          = Library.FontColor,
            TextSize            = Library.FontSize,
            ZIndex              = 304,
            Parent              = Inner,
            Active              = true,
        })
        Library:AddToRegistry(Btn, { TextColor3 = 'FontColor' })

        return Outer, Btn
    end

    local ToggleOuter, ToggleBtn = CreateMobileButton("Toggle", "Toggle UI",  UDim2.new(0, 10, 0, 10))
    local LockOuter,   LockBtn  = CreateMobileButton("Lock",   "Unlock UI",  UDim2.new(0, 10, 0, 10 + BTN_H + (BTN_GAP - BTN_H)))

    local IsUnlocked = false

    local function BindMobileButtonAction(Btn, Outer, ClickAction)
        local dragging  = false
        local dragInput = nil
        local dragStart = nil
        local startPos  = nil
        local hasMoved  = false

        Btn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
                dragging  = true
                hasMoved  = false
                dragStart = input.Position
                startPos  = Outer.Position
                dragInput = input

                local connection
                connection = input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                        connection:Disconnect()
                        if not hasMoved then
                            ClickAction()
                        end
                    end
                end)
            end
        end)

        InputService.InputChanged:Connect(function(input)
            if input == dragInput and dragging then
                local delta = input.Position - dragStart
                if delta.Magnitude > 3 then
                    hasMoved = true
                end
                if IsUnlocked and hasMoved then
                    Outer.Position = UDim2.new(
                        startPos.X.Scale, startPos.X.Offset + delta.X,
                        startPos.Y.Scale, startPos.Y.Offset + delta.Y
                    )
                end
            end
        end)
    end

    BindMobileButtonAction(ToggleBtn, ToggleOuter, function()
        Library:Toggle()
    end)

    BindMobileButtonAction(LockBtn, LockOuter, function()
        IsUnlocked = not IsUnlocked
        LockBtn.Text = IsUnlocked and "Lock UI" or "Unlock UI"
        LockBtn.TextColor3 = IsUnlocked
            and Library.AccentColor
            or  Color3.fromRGB(255, 255, 255)
    end)

    local _origUpdate = Library.UpdateColorsUsingRegistry
    Library.UpdateColorsUsingRegistry = function(self)
        _origUpdate(self)
    end
end

getgenv().Library = Library
return Library
