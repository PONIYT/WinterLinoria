--[[
    WinterLinoria UI Library (Modern Frost Edition)
    100% LinoriaLib API compatible (Toggles, Options, SaveManager, ThemeManager, Addons, DependencyBoxes)
    Completely redesigned with a modern widescreen frosted-glass sidebar layout, pill switches,
    glowing slider thumbs, toast notifications with progress bars, aurora gradients, and falling snow.
]]

local InputService = game:GetService('UserInputService');
local TextService = game:GetService('TextService');
local CoreGui = game:GetService('CoreGui');
local Teams = game:GetService('Teams');
local Players = game:GetService('Players');
local RunService = game:GetService('RunService');
local TweenService = game:GetService('TweenService');
local RenderStepped = RunService.RenderStepped;
local LocalPlayer = Players.LocalPlayer;
local Mouse = LocalPlayer:GetMouse();

local ProtectGui = protectgui or (syn and syn.protect_gui) or (function() end);

local ScreenGui = Instance.new('ScreenGui');
ScreenGui.Name = 'WinterLinoria';
ScreenGui.ResetOnSpawn = false;
ProtectGui(ScreenGui);

ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global;
local ParentSuccess = pcall(function()
    ScreenGui.Parent = (gethui and gethui()) or CoreGui;
end);
if not ParentSuccess then
    ScreenGui.Parent = LocalPlayer:WaitForChild('PlayerGui');
end;

local Toggles = {};
local Options = {};

local GlobalEnv = (getgenv and getgenv()) or _G;
GlobalEnv.Toggles = Toggles;
GlobalEnv.Options = Options;

local Library = {
    Registry = {};
    RegistryMap = {};

    HudRegistry = {};

    -- Winter Frost Default Palette
    FontColor = Color3.fromRGB(236, 246, 255);
    SubFontColor = Color3.fromRGB(148, 174, 206);
    MainColor = Color3.fromRGB(18, 28, 48);
    BackgroundColor = Color3.fromRGB(10, 16, 29);
    AccentColor = Color3.fromRGB(92, 225, 230);
    AccentColorSecondary = Color3.fromRGB(122, 162, 247);
    OutlineColor = Color3.fromRGB(44, 68, 106);
    RiskColor = Color3.fromRGB(255, 107, 139);

    Black = Color3.fromRGB(6, 10, 18);
    Font = Enum.Font.GothamMedium;
    TitleFont = Enum.Font.GothamBold;

    SnowflakesEnabled = true;

    OpenedFrames = {};
    DependencyBoxes = {};

    Signals = {};
    ScreenGui = ScreenGui;
};

local RainbowStep = 0;
local Hue = 0;

table.insert(Library.Signals, RenderStepped:Connect(function(Delta)
    RainbowStep = RainbowStep + Delta;

    if RainbowStep >= (1 / 60) then
        RainbowStep = 0;

        Hue = Hue + (1 / 400);

        if Hue > 1 then
            Hue = 0;
        end;

        Library.CurrentRainbowHue = Hue;
        Library.CurrentRainbowColor = Color3.fromHSV(Hue, 0.8, 1);
    end;
end));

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

    return _Instance;
end;

function Library:AddCorner(Parent, Radius)
    return Library:Create('UICorner', {
        CornerRadius = UDim.new(0, Radius or 8);
        Parent = Parent;
    });
end;

function Library:AddStroke(Parent, ColorKey, Thickness, Transparency, IsHud)
    local StrokeColor = type(ColorKey) == 'string' and Library[ColorKey] or ColorKey or Library.OutlineColor;
    local Stroke = Library:Create('UIStroke', {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
        Color = StrokeColor;
        Thickness = Thickness or 1;
        Transparency = Transparency or 0.15;
        Parent = Parent;
    });

    if type(ColorKey) == 'string' then
        Library:AddToRegistry(Stroke, { Color = ColorKey }, IsHud);
    end;

    return Stroke;
end;

function Library:AddAccentGradient(Parent, Rotation, IsHud)
    local Grad = Library:Create('UIGradient', {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Library.AccentColor),
            ColorSequenceKeypoint.new(1, Library.AccentColorSecondary),
        });
        Rotation = Rotation or 0;
        Parent = Parent;
    });

    Library:AddToRegistry(Grad, {
        Color = function()
            return ColorSequence.new({
                ColorSequenceKeypoint.new(0, Library.AccentColor),
                ColorSequenceKeypoint.new(1, Library.AccentColorSecondary),
            });
        end;
    }, IsHud);

    return Grad;
end;

function Library:AddSurfaceGradient(Parent, Rotation, IsHud)
    local Grad = Library:Create('UIGradient', {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Library:GetLighterColor(Library.MainColor, 1.14)),
            ColorSequenceKeypoint.new(1, Library.BackgroundColor),
        });
        Rotation = Rotation or 135;
        Parent = Parent;
    });

    Library:AddToRegistry(Grad, {
        Color = function()
            return ColorSequence.new({
                ColorSequenceKeypoint.new(0, Library:GetLighterColor(Library.MainColor, 1.14)),
                ColorSequenceKeypoint.new(1, Library.BackgroundColor),
            });
        end;
    }, IsHud);

    return Grad;
end;

function Library:AddCardGradient(Parent, Rotation, IsHud)
    local Grad = Library:Create('UIGradient', {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Library:GetLighterColor(Library.MainColor, 1.2)),
            ColorSequenceKeypoint.new(1, Library:GetDarkerColor(Library.MainColor, 1.18)),
        });
        Rotation = Rotation or 150;
        Parent = Parent;
    });

    Library:AddToRegistry(Grad, {
        Color = function()
            return ColorSequence.new({
                ColorSequenceKeypoint.new(0, Library:GetLighterColor(Library.MainColor, 1.2)),
                ColorSequenceKeypoint.new(1, Library:GetDarkerColor(Library.MainColor, 1.18)),
            });
        end;
    }, IsHud);

    return Grad;
end;

function Library:AddControlGradient(Parent, Rotation, IsHud)
    local Grad = Library:Create('UIGradient', {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Library:GetLighterColor(Library.MainColor, 1.26)),
            ColorSequenceKeypoint.new(1, Library:GetDarkerColor(Library.MainColor, 1.08)),
        });
        Rotation = Rotation or 90;
        Parent = Parent;
    });

    Library:AddToRegistry(Grad, {
        Color = function()
            return ColorSequence.new({
                ColorSequenceKeypoint.new(0, Library:GetLighterColor(Library.MainColor, 1.26)),
                ColorSequenceKeypoint.new(1, Library:GetDarkerColor(Library.MainColor, 1.08)),
            });
        end;
    }, IsHud);

    return Grad;
end;

function Library:ApplyTextStroke(Inst)
    Inst.TextStrokeTransparency = 1;
end;

function Library:CreateLabel(Properties, IsHud)
    local _Instance = Library:Create('TextLabel', {
        BackgroundTransparency = 1;
        Font = Library.Font;
        TextColor3 = Library.FontColor;
        TextSize = 13;
        TextStrokeTransparency = 1;
    });

    Library:AddToRegistry(_Instance, {
        TextColor3 = 'FontColor';
    }, IsHud);

    return Library:Create(_Instance, Properties);
end;

function Library:MakeDraggable(Instance, Cutoff)
    Instance.Active = true;

    Instance.InputBegan:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1 then
            local ObjPos = Vector2.new(
                Mouse.X - Instance.AbsolutePosition.X,
                Mouse.Y - Instance.AbsolutePosition.Y
            );

            if ObjPos.Y > (Cutoff or 48) then
                return;
            end;

            while InputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
                Instance.Position = UDim2.new(
                    0,
                    Mouse.X - ObjPos.X + (Instance.Size.X.Offset * Instance.AnchorPoint.X),
                    0,
                    Mouse.Y - ObjPos.Y + (Instance.Size.Y.Offset * Instance.AnchorPoint.Y)
                );

                RenderStepped:Wait();
            end;
        end;
    end);
end;

function Library:AddToolTip(InfoStr, HoverInstance)
    local X, Y = Library:GetTextBounds(InfoStr, Library.Font, 12);
    local Tooltip = Library:Create('Frame', {
        BackgroundColor3 = Color3.new(1, 1, 1);
        BorderSizePixel = 0;

        Size = UDim2.fromOffset(X + 18, Y + 12);
        ZIndex = 100;
        Parent = Library.ScreenGui;

        Visible = false;
    });

    Library:AddCorner(Tooltip, 8);
    Library:AddSurfaceGradient(Tooltip, 135);
    Library:AddStroke(Tooltip, 'AccentColor', 1, 0.35);

    local Label = Library:CreateLabel({
        Position = UDim2.fromOffset(9, 0);
        Size = UDim2.new(1, -18, 1, 0);
        TextSize = 12;
        Text = InfoStr;
        TextColor3 = Library.FontColor;
        TextXAlignment = Enum.TextXAlignment.Left;
        ZIndex = Tooltip.ZIndex + 1;

        Parent = Tooltip;
    });

    Library:AddToRegistry(Label, {
        TextColor3 = 'FontColor';
    });

    local IsHovering = false;

    HoverInstance.MouseEnter:Connect(function()
        if Library:MouseIsOverOpenedFrame() then
            return;
        end;

        IsHovering = true;

        Tooltip.Position = UDim2.fromOffset(Mouse.X + 14, Mouse.Y + 14);
        Tooltip.Visible = true;

        while IsHovering do
            RunService.Heartbeat:Wait();
            Tooltip.Position = UDim2.fromOffset(Mouse.X + 14, Mouse.Y + 14);
        end;
    end);

    HoverInstance.MouseLeave:Connect(function()
        IsHovering = false;
        Tooltip.Visible = false;
    end);
end;

function Library:OnHighlight(HighlightInstance, Instance, Properties, PropertiesDefault)
    local HoverTweenInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out);

    HighlightInstance.MouseEnter:Connect(function()
        local Reg = Library.RegistryMap[Instance];
        local TweenGoals = {};

        for Property, ColorIdx in next, Properties do
            local TargetVal = Library[ColorIdx] or ColorIdx;

            if typeof(TargetVal) == 'Color3' or type(TargetVal) == 'number' then
                TweenGoals[Property] = TargetVal;
            else
                Instance[Property] = TargetVal;
            end;

            if Reg and Reg.Properties[Property] then
                Reg.Properties[Property] = ColorIdx;
            end;
        end;

        if next(TweenGoals) then
            TweenService:Create(Instance, HoverTweenInfo, TweenGoals):Play();
        end;
    end);

    HighlightInstance.MouseLeave:Connect(function()
        local Reg = Library.RegistryMap[Instance];
        local TweenGoals = {};

        for Property, ColorIdx in next, PropertiesDefault do
            local TargetVal = Library[ColorIdx] or ColorIdx;

            if typeof(TargetVal) == 'Color3' or type(TargetVal) == 'number' then
                TweenGoals[Property] = TargetVal;
            else
                Instance[Property] = TargetVal;
            end;

            if Reg and Reg.Properties[Property] then
                Reg.Properties[Property] = ColorIdx;
            end;
        end;

        if next(TweenGoals) then
            TweenService:Create(Instance, HoverTweenInfo, TweenGoals):Play();
        end;
    end);
end;

function Library:MouseIsOverOpenedFrame()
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

function Library:UpdateDependencyBoxes()
    for _, Depbox in next, Library.DependencyBoxes do
        Depbox:Update();
    end;
end;

function Library:MapValue(Value, MinA, MaxA, MinB, MaxB)
    return (1 - ((Value - MinA) / (MaxA - MinA))) * MinB + ((Value - MinA) / (MaxA - MinA)) * MaxB;
end;

function Library:GetTextBounds(Text, Font, Size, Resolution)
    local Bounds = TextService:GetTextSize(Text, Size, Font, Resolution or Vector2.new(1920, 1080));
    return Bounds.X, Bounds.Y;
end;

function Library:GetDarkerColor(Color, Factor)
    local H, S, V = Color3.toHSV(Color);
    return Color3.fromHSV(H, S, math.clamp(V / (Factor or 1.5), 0, 1));
end;

function Library:GetLighterColor(Color, Factor)
    local H, S, V = Color3.toHSV(Color);
    return Color3.fromHSV(H, math.clamp(S * 0.9, 0, 1), math.clamp(V * (Factor or 1.2), 0, 1));
end;

Library.AccentColorDark = Library:GetDarkerColor(Library.AccentColor);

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
    for _, Object in next, Library.Registry do
        for Property, ColorIdx in next, Object.Properties do
            if type(ColorIdx) == 'string' then
                Object.Instance[Property] = Library[ColorIdx];
            elseif type(ColorIdx) == 'function' then
                Object.Instance[Property] = ColorIdx();
            end;
        end;
    end;
end;

function Library:GiveSignal(Signal)
    table.insert(Library.Signals, Signal);
end;

function Library:SetSnowflakesEnabled(State)
    Library.SnowflakesEnabled = not not State;
    if Library.SnowContainer then
        Library.SnowContainer.Visible = Library.SnowflakesEnabled;
    end;
end;

function Library:Unload()
    for Idx = #Library.Signals, 1, -1 do
        local Connection = table.remove(Library.Signals, Idx);
        Connection:Disconnect();
    end;

    if Library.OnUnload then
        Library.OnUnload();
    end;

    ScreenGui:Destroy();
end;

function Library:OnUnload(Callback)
    Library.OnUnload = Callback;
end;

Library:GiveSignal(ScreenGui.DescendantRemoving:Connect(function(Instance)
    if Library.RegistryMap[Instance] then
        Library:RemoveFromRegistry(Instance);
    end;
end));

local BaseAddons = {};

do
    local Funcs = {};

    function Funcs:AddColorPicker(Idx, Info)
        local AddonParent = self.AddonParent or self.TextLabel;

        assert(Info.Default, 'AddColorPicker: Missing default value.');

        local ColorPicker = {
            Value = Info.Default;
            Transparency = Info.Transparency or 0;
            Type = 'ColorPicker';
            Title = type(Info.Title) == 'string' and Info.Title or 'Color picker';
            Callback = Info.Callback or function(Color) end;
        };

        function ColorPicker:SetHSVFromRGB(Color)
            local H, S, V = Color3.toHSV(Color);

            ColorPicker.Hue = H;
            ColorPicker.Sat = S;
            ColorPicker.Vib = V;
        end;

        ColorPicker:SetHSVFromRGB(ColorPicker.Value);

        -- Modern Pill Color Swatch
        local DisplayFrame = Library:Create('Frame', {
            BackgroundColor3 = ColorPicker.Value;
            BorderSizePixel = 0;
            Size = UDim2.new(0, 26, 0, 16);
            LayoutOrder = 10;
            ZIndex = 7;
            Parent = AddonParent;
        });

        Library:AddCorner(DisplayFrame, 8);
        local DisplayStroke = Library:AddStroke(DisplayFrame, Color3.new(1, 1, 1), 1, 0.55);

        local CheckerFrame = Library:Create('ImageLabel', {
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 6;
            Image = 'http://www.roblox.com/asset/?id=12977615774';
            Visible = not not Info.Transparency;
            Parent = DisplayFrame;
        });
        Library:AddCorner(CheckerFrame, 8);

        local PickerFrameOuter = Library:Create('Frame', {
            Name = 'Color';
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(DisplayFrame.AbsolutePosition.X, DisplayFrame.AbsolutePosition.Y + 24);
            Size = UDim2.fromOffset(238, Info.Transparency and 286 or 264);
            Visible = false;
            ZIndex = 15;
            Parent = ScreenGui;
        });

        Library:AddCorner(PickerFrameOuter, 12);
        Library:AddSurfaceGradient(PickerFrameOuter, 140);
        Library:AddStroke(PickerFrameOuter, 'OutlineColor', 1, 0.1);

        DisplayFrame:GetPropertyChangedSignal('AbsolutePosition'):Connect(function()
            PickerFrameOuter.Position = UDim2.fromOffset(DisplayFrame.AbsolutePosition.X, DisplayFrame.AbsolutePosition.Y + 24);
        end);

        local PickerFrameInner = Library:Create('Frame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            ClipsDescendants = true;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 16;
            Parent = PickerFrameOuter;
        });
        Library:AddCorner(PickerFrameInner, 12);

        local DisplayLabel = Library:CreateLabel({
            Size = UDim2.new(1, -20, 0, 18);
            Position = UDim2.fromOffset(10, 8);
            Font = Library.TitleFont;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextSize = 13;
            Text = ColorPicker.Title;
            TextWrapped = false;
            ZIndex = 17;
            Parent = PickerFrameInner;
        });

        local SatVibMapOuter = Library:Create('Frame', {
            BackgroundColor3 = Library.BackgroundColor;
            BorderSizePixel = 0;
            Position = UDim2.new(0, 10, 0, 32);
            Size = UDim2.new(0, 194, 0, 194);
            ZIndex = 17;
            Parent = PickerFrameInner;
        });
        Library:AddCorner(SatVibMapOuter, 8);
        Library:AddStroke(SatVibMapOuter, 'OutlineColor', 1, 0.2);

        local SatVibMapInner = Library:Create('Frame', {
            BackgroundColor3 = Library.BackgroundColor;
            BorderSizePixel = 0;
            ClipsDescendants = true;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 18;
            Parent = SatVibMapOuter;
        });
        Library:AddCorner(SatVibMapInner, 8);

        local SatVibMap = Library:Create('ImageLabel', {
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 18;
            Image = 'rbxassetid://4155801252';
            Parent = SatVibMapInner;
        });

        local CursorOuter = Library:Create('Frame', {
            AnchorPoint = Vector2.new(0.5, 0.5);
            Size = UDim2.new(0, 10, 0, 10);
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            ZIndex = 19;
            Parent = SatVibMap;
        });
        Library:AddCorner(CursorOuter, 5);
        Library:AddStroke(CursorOuter, Color3.new(0, 0, 0), 1.5, 0.2);

        local HueSelectorOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            Position = UDim2.new(0, 212, 0, 32);
            Size = UDim2.new(0, 16, 0, 194);
            ZIndex = 17;
            Parent = PickerFrameInner;
        });
        Library:AddCorner(HueSelectorOuter, 8);
        Library:AddStroke(HueSelectorOuter, 'OutlineColor', 1, 0.2);

        local HueSelectorInner = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 18;
            Parent = HueSelectorOuter;
        });
        Library:AddCorner(HueSelectorInner, 8);

        local HueCursor = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            AnchorPoint = Vector2.new(0.5, 0.5);
            BorderSizePixel = 0;
            Position = UDim2.new(0.5, 0, 0, 0);
            Size = UDim2.new(1, 4, 0, 5);
            ZIndex = 19;
            Parent = HueSelectorInner;
        });
        Library:AddCorner(HueCursor, 3);
        Library:AddStroke(HueCursor, Color3.new(0, 0, 0), 1, 0.3);

        local HueBoxOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(10, 234);
            Size = UDim2.new(0.5, -14, 0, 22);
            ZIndex = 18;
            Parent = PickerFrameInner;
        });
        Library:AddCorner(HueBoxOuter, 6);
        Library:AddControlGradient(HueBoxOuter, 90);
        Library:AddStroke(HueBoxOuter, 'OutlineColor', 1, 0.2);

        local HueBox = Library:Create('TextBox', {
            BackgroundTransparency = 1;
            Position = UDim2.new(0, 8, 0, 0);
            Size = UDim2.new(1, -12, 1, 0);
            Font = Library.Font;
            PlaceholderColor3 = Library.SubFontColor;
            PlaceholderText = 'Hex';
            Text = '#FFFFFF';
            TextColor3 = Library.FontColor;
            TextSize = 12;
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 20;
            Parent = HueBoxOuter;
        });

        local RgbBoxOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            Position = UDim2.new(0.5, 4, 0, 234);
            Size = UDim2.new(0.5, -14, 0, 22);
            ZIndex = 18;
            Parent = PickerFrameInner;
        });
        Library:AddCorner(RgbBoxOuter, 6);
        Library:AddControlGradient(RgbBoxOuter, 90);
        Library:AddStroke(RgbBoxOuter, 'OutlineColor', 1, 0.2);

        local RgbBox = Library:Create('TextBox', {
            BackgroundTransparency = 1;
            Position = UDim2.new(0, 8, 0, 0);
            Size = UDim2.new(1, -12, 1, 0);
            Font = Library.Font;
            PlaceholderColor3 = Library.SubFontColor;
            PlaceholderText = 'RGB';
            Text = '255, 255, 255';
            TextColor3 = Library.FontColor;
            TextSize = 12;
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 20;
            Parent = RgbBoxOuter;
        });

        local TransparencyBoxOuter, TransparencyBoxInner, TransparencyCursor;

        if Info.Transparency then
            TransparencyBoxOuter = Library:Create('Frame', {
                BackgroundColor3 = Library.BackgroundColor;
                BorderSizePixel = 0;
                Position = UDim2.fromOffset(10, 262);
                Size = UDim2.new(1, -20, 0, 14);
                ZIndex = 19;
                Parent = PickerFrameInner;
            });
            Library:AddCorner(TransparencyBoxOuter, 7);
            Library:AddStroke(TransparencyBoxOuter, 'OutlineColor', 1, 0.2);

            TransparencyBoxInner = Library:Create('Frame', {
                BackgroundColor3 = ColorPicker.Value;
                BorderSizePixel = 0;
                ClipsDescendants = true;
                Size = UDim2.new(1, 0, 1, 0);
                ZIndex = 19;
                Parent = TransparencyBoxOuter;
            });
            Library:AddCorner(TransparencyBoxInner, 7);

            Library:Create('ImageLabel', {
                BackgroundTransparency = 1;
                Size = UDim2.new(1, 0, 1, 0);
                Image = 'http://www.roblox.com/asset/?id=12978095818';
                ZIndex = 20;
                Parent = TransparencyBoxInner;
            });

            TransparencyCursor = Library:Create('Frame', {
                BackgroundColor3 = Color3.new(1, 1, 1);
                AnchorPoint = Vector2.new(0.5, 0.5);
                BorderSizePixel = 0;
                Position = UDim2.new(1, 0, 0.5, 0);
                Size = UDim2.new(0, 5, 1, 2);
                ZIndex = 21;
                Parent = TransparencyBoxInner;
            });
            Library:AddCorner(TransparencyCursor, 3);
            Library:AddStroke(TransparencyCursor, Color3.new(0, 0, 0), 1, 0.3);
        end;

        local ContextMenu = {};
        do
            ContextMenu.Options = {};
            ContextMenu.Container = Library:Create('Frame', {
                BackgroundColor3 = Color3.new(1, 1, 1);
                BorderSizePixel = 0;
                ZIndex = 14;
                Visible = false;
                Parent = ScreenGui;
            });
            Library:AddCorner(ContextMenu.Container, 10);
            Library:AddSurfaceGradient(ContextMenu.Container, 135);
            Library:AddStroke(ContextMenu.Container, 'OutlineColor', 1, 0.15);

            ContextMenu.Inner = Library:Create('Frame', {
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Size = UDim2.fromScale(1, 1);
                ZIndex = 15;
                Parent = ContextMenu.Container;
            });

            Library:Create('UIListLayout', {
                Name = 'Layout';
                Padding = UDim.new(0, 2);
                FillDirection = Enum.FillDirection.Vertical;
                SortOrder = Enum.SortOrder.LayoutOrder;
                Parent = ContextMenu.Inner;
            });

            Library:Create('UIPadding', {
                Name = 'Padding';
                PaddingLeft = UDim.new(0, 8);
                PaddingRight = UDim.new(0, 8);
                PaddingTop = UDim.new(0, 5);
                PaddingBottom = UDim.new(0, 5);
                Parent = ContextMenu.Inner;
            });

            local function updateMenuPosition()
                ContextMenu.Container.Position = UDim2.fromOffset(
                    (DisplayFrame.AbsolutePosition.X + DisplayFrame.AbsoluteSize.X) + 8,
                    DisplayFrame.AbsolutePosition.Y
                );
            end;

            local function updateMenuSize()
                local menuWidth = 80;
                for _, label in next, ContextMenu.Inner:GetChildren() do
                    if label:IsA('TextLabel') then
                        menuWidth = math.max(menuWidth, label.TextBounds.X);
                    end;
                end;

                ContextMenu.Container.Size = UDim2.fromOffset(
                    menuWidth + 20,
                    ContextMenu.Inner.Layout.AbsoluteContentSize.Y + 12
                );
            end;

            DisplayFrame:GetPropertyChangedSignal('AbsolutePosition'):Connect(updateMenuPosition);
            ContextMenu.Inner.Layout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(updateMenuSize);

            task.spawn(updateMenuPosition);
            task.spawn(updateMenuSize);

            function ContextMenu:Show()
                self.Container.Visible = true;
            end;

            function ContextMenu:Hide()
                self.Container.Visible = false;
            end;

            function ContextMenu:AddOption(Str, Callback)
                if type(Callback) ~= 'function' then
                    Callback = function() end;
                end;

                local Button = Library:CreateLabel({
                    Active = false;
                    Size = UDim2.new(1, 0, 0, 20);
                    TextSize = 12;
                    Text = Str;
                    ZIndex = 16;
                    Parent = self.Inner;
                    TextXAlignment = Enum.TextXAlignment.Left;
                });

                Library:OnHighlight(Button, Button,
                    { TextColor3 = 'AccentColor' },
                    { TextColor3 = 'FontColor' }
                );

                Button.InputBegan:Connect(function(Input)
                    if Input.UserInputType ~= Enum.UserInputType.MouseButton1 then
                        return;
                    end;

                    Callback();
                    ContextMenu:Hide();
                end);
            end;

            ContextMenu:AddOption('Copy color', function()
                Library.ColorClipboard = ColorPicker.Value;
                Library:Notify('Copied color!', 2);
            end);

            ContextMenu:AddOption('Paste color', function()
                if not Library.ColorClipboard then
                    return Library:Notify('You have not copied a color!', 2);
                end;
                ColorPicker:SetValueRGB(Library.ColorClipboard);
            end);

            ContextMenu:AddOption('Copy HEX', function()
                pcall(setclipboard, ColorPicker.Value:ToHex());
                Library:Notify('Copied hex code to clipboard!', 2);
            end);

            ContextMenu:AddOption('Copy RGB', function()
                pcall(setclipboard, table.concat({ math.floor(ColorPicker.Value.R * 255), math.floor(ColorPicker.Value.G * 255), math.floor(ColorPicker.Value.B * 255) }, ', '));
                Library:Notify('Copied RGB values to clipboard!', 2);
            end);
        end;

        Library:AddToRegistry(SatVibMapOuter, { BackgroundColor3 = 'BackgroundColor' });
        Library:AddToRegistry(SatVibMapInner, { BackgroundColor3 = 'BackgroundColor' });
        Library:AddToRegistry(RgbBox, { TextColor3 = 'FontColor' });
        Library:AddToRegistry(HueBox, { TextColor3 = 'FontColor' });

        local SequenceTable = {};
        for HStep = 0, 1, 0.1 do
            table.insert(SequenceTable, ColorSequenceKeypoint.new(HStep, Color3.fromHSV(HStep, 1, 1)));
        end;

        Library:Create('UIGradient', {
            Color = ColorSequence.new(SequenceTable);
            Rotation = 90;
            Parent = HueSelectorInner;
        });

        HueBox.FocusLost:Connect(function(enter)
            if enter then
                local success, result = pcall(Color3.fromHex, HueBox.Text);
                if success and typeof(result) == 'Color3' then
                    ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color3.toHSV(result);
                end;
            end;

            ColorPicker:Display();
        end);

        RgbBox.FocusLost:Connect(function(enter)
            if enter then
                local r, g, b = RgbBox.Text:match('(%d+),%s*(%d+),%s*(%d+)');
                if r and g and b then
                    ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color3.toHSV(Color3.fromRGB(r, g, b));
                end;
            end;

            ColorPicker:Display();
        end);

        function ColorPicker:Display()
            ColorPicker.Value = Color3.fromHSV(ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib);
            SatVibMap.BackgroundColor3 = Color3.fromHSV(ColorPicker.Hue, 1, 1);

            DisplayFrame.BackgroundColor3 = ColorPicker.Value;
            DisplayFrame.BackgroundTransparency = ColorPicker.Transparency;

            if TransparencyBoxInner then
                TransparencyBoxInner.BackgroundColor3 = ColorPicker.Value;
                TransparencyCursor.Position = UDim2.new(1 - ColorPicker.Transparency, 0, 0.5, 0);
            end;

            CursorOuter.Position = UDim2.new(ColorPicker.Sat, 0, 1 - ColorPicker.Vib, 0);
            HueCursor.Position = UDim2.new(0.5, 0, ColorPicker.Hue, 0);

            HueBox.Text = '#' .. ColorPicker.Value:ToHex();
            RgbBox.Text = table.concat({ math.floor(ColorPicker.Value.R * 255), math.floor(ColorPicker.Value.G * 255), math.floor(ColorPicker.Value.B * 255) }, ', ');

            Library:SafeCallback(ColorPicker.Callback, ColorPicker.Value);
            Library:SafeCallback(ColorPicker.Changed, ColorPicker.Value);
        end;

        function ColorPicker:OnChanged(Func)
            ColorPicker.Changed = Func;
            Func(ColorPicker.Value);
        end;

        function ColorPicker:Show()
            for Frame in next, Library.OpenedFrames do
                if Frame.Name == 'Color' then
                    Frame.Visible = false;
                    Library.OpenedFrames[Frame] = nil;
                end;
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
            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                while InputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
                    local MinX = SatVibMap.AbsolutePosition.X;
                    local MaxX = MinX + SatVibMap.AbsoluteSize.X;
                    local MouseX = math.clamp(Mouse.X, MinX, MaxX);

                    local MinY = SatVibMap.AbsolutePosition.Y;
                    local MaxY = MinY + SatVibMap.AbsoluteSize.Y;
                    local MouseY = math.clamp(Mouse.Y, MinY, MaxY);

                    ColorPicker.Sat = (MouseX - MinX) / (MaxX - MinX);
                    ColorPicker.Vib = 1 - ((MouseY - MinY) / (MaxY - MinY));
                    ColorPicker:Display();

                    RenderStepped:Wait();
                end;

                Library:AttemptSave();
            end;
        end);

        HueSelectorInner.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                while InputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
                    local MinY = HueSelectorInner.AbsolutePosition.Y;
                    local MaxY = MinY + HueSelectorInner.AbsoluteSize.Y;
                    local MouseY = math.clamp(Mouse.Y, MinY, MaxY);

                    ColorPicker.Hue = ((MouseY - MinY) / (MaxY - MinY));
                    ColorPicker:Display();

                    RenderStepped:Wait();
                end;

                Library:AttemptSave();
            end;
        end);

        DisplayFrame.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 and not Library:MouseIsOverOpenedFrame() then
                if PickerFrameOuter.Visible then
                    ColorPicker:Hide();
                else
                    ContextMenu:Hide();
                    ColorPicker:Show();
                end;
            elseif Input.UserInputType == Enum.UserInputType.MouseButton2 and not Library:MouseIsOverOpenedFrame() then
                ContextMenu:Show();
                ColorPicker:Hide();
            end;
        end);

        if TransparencyBoxInner then
            TransparencyBoxInner.InputBegan:Connect(function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                    while InputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
                        local MinX = TransparencyBoxInner.AbsolutePosition.X;
                        local MaxX = MinX + TransparencyBoxInner.AbsoluteSize.X;
                        local MouseX = math.clamp(Mouse.X, MinX, MaxX);

                        ColorPicker.Transparency = 1 - ((MouseX - MinX) / (MaxX - MinX));

                        ColorPicker:Display();

                        RenderStepped:Wait();
                    end;

                    Library:AttemptSave();
                end;
            end);
        end;

        Library:GiveSignal(InputService.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                local AbsPos, AbsSize = PickerFrameOuter.AbsolutePosition, PickerFrameOuter.AbsoluteSize;

                if Mouse.X < AbsPos.X or Mouse.X > AbsPos.X + AbsSize.X
                    or Mouse.Y < (AbsPos.Y - 24) or Mouse.Y > AbsPos.Y + AbsSize.Y then

                    ColorPicker:Hide();
                end;

                if not Library:IsMouseOverFrame(ContextMenu.Container) then
                    ContextMenu:Hide();
                end;
            end;

            if Input.UserInputType == Enum.UserInputType.MouseButton2 and ContextMenu.Container.Visible then
                if not Library:IsMouseOverFrame(ContextMenu.Container) and not Library:IsMouseOverFrame(DisplayFrame) then
                    ContextMenu:Hide();
                end;
            end;
        end));

        ColorPicker:Display();
        ColorPicker.DisplayFrame = DisplayFrame;

        Options[Idx] = ColorPicker;

        return self;
    end;

    function Funcs:AddKeyPicker(Idx, Info)
        local ParentObj = self;
        local AddonParent = self.AddonParent or self.TextLabel;

        assert(Info.Default, 'AddKeyPicker: Missing default value.');

        local KeyPicker = {
            Value = Info.Default;
            Toggled = false;
            Mode = Info.Mode or 'Toggle';
            Type = 'KeyPicker';
            Callback = Info.Callback or function(Value) end;
            ChangedCallback = Info.ChangedCallback or function(New) end;

            SyncToggleState = Info.SyncToggleState or false;
        };

        if KeyPicker.SyncToggleState then
            Info.Modes = { 'Toggle' };
            Info.Mode = 'Toggle';
        end;

        local PickOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            AutomaticSize = Enum.AutomaticSize.X;
            Size = UDim2.new(0, 34, 0, 20);
            LayoutOrder = 20;
            ZIndex = 7;
            Parent = AddonParent;
        });

        Library:AddCorner(PickOuter, 6);
        Library:AddControlGradient(PickOuter, 90);
        local PickStroke = Library:AddStroke(PickOuter, 'OutlineColor', 1, 0.2);

        Library:Create('UIPadding', {
            PaddingLeft = UDim.new(0, 7);
            PaddingRight = UDim.new(0, 7);
            Parent = PickOuter;
        });

        Library:OnHighlight(PickOuter, PickStroke,
            { Color = 'AccentColor', Transparency = 0 },
            { Color = 'OutlineColor', Transparency = 0.2 }
        );

        local DisplayLabel = Library:CreateLabel({
            AutomaticSize = Enum.AutomaticSize.X;
            Size = UDim2.new(0, 0, 1, 0);
            TextSize = 11;
            Font = Library.TitleFont;
            Text = Info.Default;
            ZIndex = 8;
            Parent = PickOuter;
        });

        local ModeSelectOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(PickOuter.AbsolutePosition.X + PickOuter.AbsoluteSize.X + 8, PickOuter.AbsolutePosition.Y);
            Size = UDim2.new(0, 76, 0, 68);
            Visible = false;
            ZIndex = 14;
            Parent = ScreenGui;
        });

        Library:AddCorner(ModeSelectOuter, 10);
        Library:AddSurfaceGradient(ModeSelectOuter, 135);
        Library:AddStroke(ModeSelectOuter, 'OutlineColor', 1, 0.15);

        PickOuter:GetPropertyChangedSignal('AbsolutePosition'):Connect(function()
            ModeSelectOuter.Position = UDim2.fromOffset(PickOuter.AbsolutePosition.X + PickOuter.AbsoluteSize.X + 8, PickOuter.AbsolutePosition.Y);
        end);

        local ModeSelectInner = Library:Create('Frame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 15;
            Parent = ModeSelectOuter;
        });

        Library:Create('UIListLayout', {
            Padding = UDim.new(0, 2);
            FillDirection = Enum.FillDirection.Vertical;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Parent = ModeSelectInner;
        });

        Library:Create('UIPadding', {
            PaddingTop = UDim.new(0, 5);
            PaddingBottom = UDim.new(0, 5);
            Parent = ModeSelectInner;
        });

        local ContainerLabel = Library:CreateLabel({
            TextXAlignment = Enum.TextXAlignment.Left;
            Size = UDim2.new(1, 0, 0, 20);
            TextSize = 12;
            Visible = false;
            ZIndex = 110;
            Parent = Library.KeybindContainer;
        }, true);

        local Modes = Info.Modes or { 'Always', 'Toggle', 'Hold' };
        local ModeButtons = {};

        for _, Mode in next, Modes do
            local ModeButton = {};

            local Label = Library:CreateLabel({
                Active = false;
                Size = UDim2.new(1, 0, 0, 18);
                TextSize = 12;
                Text = Mode;
                ZIndex = 16;
                Parent = ModeSelectInner;
            });

            function ModeButton:Select()
                for _, Button in next, ModeButtons do
                    Button:Deselect();
                end;

                KeyPicker.Mode = Mode;

                Label.TextColor3 = Library.AccentColor;
                Library.RegistryMap[Label].Properties.TextColor3 = 'AccentColor';

                ModeSelectOuter.Visible = false;
            end;

            function ModeButton:Deselect()
                KeyPicker.Mode = nil;

                Label.TextColor3 = Library.FontColor;
                Library.RegistryMap[Label].Properties.TextColor3 = 'FontColor';
            end;

            Label.InputBegan:Connect(function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                    ModeButton:Select();
                    Library:AttemptSave();
                end;
            end);

            if Mode == KeyPicker.Mode then
                ModeButton:Select();
            end;

            ModeButtons[Mode] = ModeButton;
        end;

        function KeyPicker:Update()
            if Info.NoUI then
                return;
            end;

            local State = KeyPicker:GetState();

            ContainerLabel.Text = string.format('[%s]  %s  (%s)', KeyPicker.Value, Info.Text, KeyPicker.Mode);

            ContainerLabel.Visible = true;
            ContainerLabel.TextColor3 = State and Library.AccentColor or Library.FontColor;

            Library.RegistryMap[ContainerLabel].Properties.TextColor3 = State and 'AccentColor' or 'FontColor';

            local YSize = 0;
            local XSize = 0;

            for _, Label in next, Library.KeybindContainer:GetChildren() do
                if Label:IsA('TextLabel') and Label.Visible then
                    YSize = YSize + 20;
                    if (Label.TextBounds.X > XSize) then
                        XSize = Label.TextBounds.X;
                    end;
                end;
            end;

            Library.KeybindFrame.Size = UDim2.new(0, math.max(XSize + 28, 225), 0, YSize + 40);
        end;

        function KeyPicker:GetState()
            if KeyPicker.Mode == 'Always' then
                return true;
            elseif KeyPicker.Mode == 'Hold' then
                if KeyPicker.Value == 'None' then
                    return false;
                end;

                local Key = KeyPicker.Value;

                if Key == 'MB1' or Key == 'MB2' then
                    return Key == 'MB1' and InputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
                        or Key == 'MB2' and InputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2);
                else
                    return InputService:IsKeyDown(Enum.KeyCode[KeyPicker.Value]);
                end;
            else
                return KeyPicker.Toggled;
            end;
        end;

        function KeyPicker:SetValue(Data)
            local Key, Mode = Data[1], Data[2];
            DisplayLabel.Text = Key;
            KeyPicker.Value = Key;
            ModeButtons[Mode]:Select();
            KeyPicker:Update();
        end;

        function KeyPicker:OnClick(Callback)
            KeyPicker.Clicked = Callback;
        end;

        function KeyPicker:OnChanged(Callback)
            KeyPicker.Changed = Callback;
            Callback(KeyPicker.Value);
        end;

        if ParentObj.Addons then
            table.insert(ParentObj.Addons, KeyPicker);
        end;

        function KeyPicker:DoClick()
            if ParentObj.Type == 'Toggle' and KeyPicker.SyncToggleState then
                ParentObj:SetValue(not ParentObj.Value);
            end;

            Library:SafeCallback(KeyPicker.Callback, KeyPicker.Toggled);
            Library:SafeCallback(KeyPicker.Clicked, KeyPicker.Toggled);
        end;

        local Picking = false;

        PickOuter.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 and not Library:MouseIsOverOpenedFrame() then
                Picking = true;

                DisplayLabel.Text = '...';

                local Break;
                local Text = '';

                task.spawn(function()
                    while (not Break) do
                        if Text == '...' then
                            Text = '';
                        end;

                        Text = Text .. '.';
                        DisplayLabel.Text = Text;

                        task.wait(0.35);
                    end;
                end);

                task.wait(0.18);

                local Event;
                Event = InputService.InputBegan:Connect(function(Input)
                    local Key;

                    if Input.UserInputType == Enum.UserInputType.Keyboard then
                        Key = Input.KeyCode.Name;
                    elseif Input.UserInputType == Enum.UserInputType.MouseButton1 then
                        Key = 'MB1';
                    elseif Input.UserInputType == Enum.UserInputType.MouseButton2 then
                        Key = 'MB2';
                    end;

                    if not Key then return end;

                    Break = true;
                    Picking = false;

                    DisplayLabel.Text = Key;
                    KeyPicker.Value = Key;

                    Library:SafeCallback(KeyPicker.ChangedCallback, Input.KeyCode or Input.UserInputType);
                    Library:SafeCallback(KeyPicker.Changed, Input.KeyCode or Input.UserInputType);

                    Library:AttemptSave();

                    Event:Disconnect();
                end);
            elseif Input.UserInputType == Enum.UserInputType.MouseButton2 and not Library:MouseIsOverOpenedFrame() then
                ModeSelectOuter.Visible = true;
            end;
        end);

        Library:GiveSignal(InputService.InputBegan:Connect(function(Input)
            if (not Picking) then
                if KeyPicker.Mode == 'Toggle' then
                    local Key = KeyPicker.Value;

                    if Key == 'MB1' or Key == 'MB2' then
                        if Key == 'MB1' and Input.UserInputType == Enum.UserInputType.MouseButton1
                        or Key == 'MB2' and Input.UserInputType == Enum.UserInputType.MouseButton2 then
                            KeyPicker.Toggled = not KeyPicker.Toggled;
                            KeyPicker:DoClick();
                        end;
                    elseif Input.UserInputType == Enum.UserInputType.Keyboard then
                        if Input.KeyCode.Name == Key then
                            KeyPicker.Toggled = not KeyPicker.Toggled;
                            KeyPicker:DoClick();
                        end;
                    end;
                end;

                KeyPicker:Update();
            end;

            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                local AbsPos, AbsSize = ModeSelectOuter.AbsolutePosition, ModeSelectOuter.AbsoluteSize;

                if Mouse.X < AbsPos.X or Mouse.X > AbsPos.X + AbsSize.X
                    or Mouse.Y < (AbsPos.Y - 24) or Mouse.Y > AbsPos.Y + AbsSize.Y then

                    ModeSelectOuter.Visible = false;
                end;
            end;
        end));

        Library:GiveSignal(InputService.InputEnded:Connect(function(Input)
            if (not Picking) then
                KeyPicker:Update();
            end;
        end));

        KeyPicker:Update();

        Options[Idx] = KeyPicker;

        return self;
    end;

    BaseAddons.__index = Funcs;
    BaseAddons.__namecall = function(Table, Key, ...)
        return Funcs[Key](...);
    end;
end;

local BaseGroupbox = {};

do
    local Funcs = {};

    function Funcs:AddBlank(Size)
        local Groupbox = self;
        local Container = Groupbox.Container;

        Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 0, Size);
            ZIndex = 1;
            Parent = Container;
        });
    end;

    function Funcs:AddLabel(Text, DoesWrap)
        local Label = {};

        local Groupbox = self;
        local Container = Groupbox.Container;

        local Row = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 0, 22);
            ZIndex = 5;
            Parent = Container;
        });

        local TextLabel = Library:CreateLabel({
            Size = UDim2.new(1, 0, 1, 0);
            TextSize = 13;
            Text = Text;
            TextWrapped = DoesWrap or false;
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 5;
            Parent = Row;
        });

        local AddonHolder = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 6;
            Parent = Row;
        });

        if DoesWrap then
            local Y = select(2, Library:GetTextBounds(Text, Library.Font, 13, Vector2.new(math.max(Row.AbsoluteSize.X, 220), math.huge)));
            Row.Size = UDim2.new(1, 0, 0, Y + 4);
        else
            Library:Create('UIListLayout', {
                Padding = UDim.new(0, 6);
                FillDirection = Enum.FillDirection.Horizontal;
                HorizontalAlignment = Enum.HorizontalAlignment.Right;
                VerticalAlignment = Enum.VerticalAlignment.Center;
                SortOrder = Enum.SortOrder.LayoutOrder;
                Parent = AddonHolder;
            });
        end;

        Label.TextLabel = TextLabel;
        Label.AddonParent = AddonHolder;
        Label.Container = Container;

        function Label:SetText(NewText)
            TextLabel.Text = NewText;

            if DoesWrap then
                local Y = select(2, Library:GetTextBounds(NewText, Library.Font, 13, Vector2.new(math.max(Row.AbsoluteSize.X, 220), math.huge)));
                Row.Size = UDim2.new(1, 0, 0, Y + 4);
            end;

            Groupbox:Resize();
        end;

        if (not DoesWrap) then
            setmetatable(Label, BaseAddons);
        end;

        Groupbox:AddBlank(6);
        Groupbox:Resize();

        return Label;
    end;

    function Funcs:AddButton(...)
        local Button = {};
        local function ProcessButtonParams(Class, Obj, ...)
            local Props = select(1, ...);
            if type(Props) == 'table' then
                Obj.Text = Props.Text;
                Obj.Func = Props.Func;
                Obj.DoubleClick = Props.DoubleClick;
                Obj.Tooltip = Props.Tooltip;
            else
                Obj.Text = select(1, ...);
                Obj.Func = select(2, ...);
            end;

            assert(type(Obj.Func) == 'function', 'AddButton: `Func` callback is missing.');
        end;

        ProcessButtonParams('Button', Button, ...);

        local Groupbox = self;
        local Container = Groupbox.Container;

        local function CreateBaseButton(BtnObj)
            local Outer = Library:Create('Frame', {
                BackgroundColor3 = Color3.new(1, 1, 1);
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 0, 30);
                ZIndex = 5;
            });

            Library:AddCorner(Outer, 8);
            Library:AddControlGradient(Outer, 120);
            local OuterStroke = Library:AddStroke(Outer, 'OutlineColor', 1, 0.25);

            local HoverOverlay = Library:Create('Frame', {
                BackgroundColor3 = Color3.new(1, 1, 1);
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 1, 0);
                ZIndex = 6;
                Parent = Outer;
            });
            Library:AddCorner(HoverOverlay, 8);
            Library:AddAccentGradient(HoverOverlay, 0);

            local Label = Library:CreateLabel({
                Size = UDim2.new(1, 0, 1, 0);
                Font = Library.TitleFont;
                TextSize = 12;
                Text = BtnObj.Text;
                ZIndex = 7;
                Parent = HoverOverlay;
            });

            Library:OnHighlight(Outer, OuterStroke,
                { Color = 'AccentColor', Transparency = 0 },
                { Color = 'OutlineColor', Transparency = 0.25 }
            );

            Library:OnHighlight(Outer, HoverOverlay,
                { BackgroundTransparency = 0.82 },
                { BackgroundTransparency = 1 }
            );

            return Outer, HoverOverlay, Label;
        end;

        local function InitEvents(BtnObj)
            local function WaitForEvent(event, timeout, validator)
                local bindable = Instance.new('BindableEvent');
                local connection = event:Once(function(...)
                    if type(validator) == 'function' and validator(...) then
                        bindable:Fire(true);
                    else
                        bindable:Fire(false);
                    end;
                end);
                task.delay(timeout, function()
                    connection:Disconnect();
                    bindable:Fire(false);
                end);
                return bindable.Event:Wait();
            end;

            local function ValidateClick(Input)
                if Library:MouseIsOverOpenedFrame() then
                    return false;
                end;

                if Input.UserInputType ~= Enum.UserInputType.MouseButton1 then
                    return false;
                end;

                return true;
            end;

            BtnObj.Outer.InputBegan:Connect(function(Input)
                if not ValidateClick(Input) then return end;
                if BtnObj.Locked then return end;

                TweenService:Create(BtnObj.Inner, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.55 }):Play();
                task.delay(0.1, function()
                    if BtnObj.Inner and BtnObj.Inner.Parent then
                        TweenService:Create(BtnObj.Inner, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.82 }):Play();
                    end;
                end);

                if BtnObj.DoubleClick then
                    Library:RemoveFromRegistry(BtnObj.Label);
                    Library:AddToRegistry(BtnObj.Label, { TextColor3 = 'AccentColor' });

                    BtnObj.Label.TextColor3 = Library.AccentColor;
                    BtnObj.Label.Text = 'Click again?';
                    BtnObj.Locked = true;

                    local clicked = WaitForEvent(BtnObj.Outer.InputBegan, 0.5, ValidateClick);

                    Library:RemoveFromRegistry(BtnObj.Label);
                    Library:AddToRegistry(BtnObj.Label, { TextColor3 = 'FontColor' });

                    BtnObj.Label.TextColor3 = Library.FontColor;
                    BtnObj.Label.Text = BtnObj.Text;
                    task.defer(rawset, BtnObj, 'Locked', false);

                    if clicked then
                        Library:SafeCallback(BtnObj.Func);
                    end;

                    return;
                end;

                Library:SafeCallback(BtnObj.Func);
            end);
        end;

        Button.Outer, Button.Inner, Button.Label = CreateBaseButton(Button);
        Button.Outer.Parent = Container;

        InitEvents(Button);

        function Button:AddTooltip(tooltip)
            if type(tooltip) == 'string' then
                Library:AddToolTip(tooltip, self.Outer);
            end;
            return self;
        end;

        function Button:AddButton(...)
            local SubButton = {};

            ProcessButtonParams('SubButton', SubButton, ...);

            self.Outer.Size = UDim2.new(0.5, -4, 0, 30);

            SubButton.Outer, SubButton.Inner, SubButton.Label = CreateBaseButton(SubButton);

            SubButton.Outer.Position = UDim2.new(1, 8, 0, 0);
            SubButton.Outer.Size = UDim2.new(1, 0, 1, 0);
            SubButton.Outer.Parent = self.Outer;

            function SubButton:AddTooltip(tooltip)
                if type(tooltip) == 'string' then
                    Library:AddToolTip(tooltip, self.Outer);
                end;
                return SubButton;
            end;

            if type(SubButton.Tooltip) == 'string' then
                SubButton:AddTooltip(SubButton.Tooltip);
            end;

            InitEvents(SubButton);
            return SubButton;
        end;

        if type(Button.Tooltip) == 'string' then
            Button:AddTooltip(Button.Tooltip);
        end;

        Groupbox:AddBlank(8);
        Groupbox:Resize();

        return Button;
    end;

    function Funcs:AddDivider()
        local Groupbox = self;
        local Container = self.Container;

        Groupbox:AddBlank(4);
        local DividerOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 0, 1);
            ZIndex = 5;
            Parent = Container;
        });

        local DivGrad = Library:Create('UIGradient', {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Library.OutlineColor),
                ColorSequenceKeypoint.new(0.5, Library.AccentColor),
                ColorSequenceKeypoint.new(1, Library.OutlineColor),
            });
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.85),
                NumberSequenceKeypoint.new(0.5, 0.25),
                NumberSequenceKeypoint.new(1, 0.85),
            });
            Parent = DividerOuter;
        });

        Library:AddToRegistry(DivGrad, {
            Color = function()
                return ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Library.OutlineColor),
                    ColorSequenceKeypoint.new(0.5, Library.AccentColor),
                    ColorSequenceKeypoint.new(1, Library.OutlineColor),
                });
            end;
        });

        Groupbox:AddBlank(9);
        Groupbox:Resize();
    end;

    function Funcs:AddInput(Idx, Info)
        assert(Info.Text, 'AddInput: Missing `Text` string.');

        local Textbox = {
            Value = Info.Default or '';
            Numeric = Info.Numeric or false;
            Finished = Info.Finished or false;
            Type = 'Input';
            Callback = Info.Callback or function(Value) end;
        };

        local Groupbox = self;
        local Container = Groupbox.Container;

        Library:CreateLabel({
            Size = UDim2.new(1, 0, 0, 16);
            TextSize = 12;
            Text = Info.Text;
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 5;
            Parent = Container;
        });

        Groupbox:AddBlank(4);

        local TextBoxOuter = Library:Create('Frame', {
            BackgroundColor3 = Library.BackgroundColor;
            BackgroundTransparency = 0.25;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 0, 30);
            ZIndex = 5;
            Parent = Container;
        });

        Library:AddCorner(TextBoxOuter, 8);
        local TextBoxStroke = Library:AddStroke(TextBoxOuter, 'OutlineColor', 1, 0.25);
        Library:AddToRegistry(TextBoxOuter, { BackgroundColor3 = 'BackgroundColor' });

        Library:OnHighlight(TextBoxOuter, TextBoxStroke,
            { Color = 'AccentColor', Transparency = 0.1 },
            { Color = 'OutlineColor', Transparency = 0.25 }
        );

        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, TextBoxOuter);
        end;

        local TextContainer = Library:Create('Frame', {
            BackgroundTransparency = 1;
            ClipsDescendants = true;

            Position = UDim2.new(0, 10, 0, 0);
            Size = UDim2.new(1, -20, 1, 0);

            ZIndex = 7;
            Parent = TextBoxOuter;
        });

        local Box = Library:Create('TextBox', {
            BackgroundTransparency = 1;

            Position = UDim2.fromOffset(0, 0);
            Size = UDim2.fromScale(5, 1);

            Font = Library.Font;
            PlaceholderColor3 = Library.SubFontColor;
            PlaceholderText = Info.Placeholder or 'Type here...';

            Text = Info.Default or '';
            TextColor3 = Library.FontColor;
            TextSize = 13;
            TextXAlignment = Enum.TextXAlignment.Left;

            ZIndex = 7;
            Parent = TextContainer;
        });

        Box.Focused:Connect(function()
            TweenService:Create(TextBoxStroke, TweenInfo.new(0.16), { Color = Library.AccentColor, Transparency = 0 }):Play();
        end);

        Box.FocusLost:Connect(function()
            TweenService:Create(TextBoxStroke, TweenInfo.new(0.16), { Color = Library.OutlineColor, Transparency = 0.25 }):Play();
        end);

        function Textbox:SetValue(Text)
            if Info.MaxLength and #Text > Info.MaxLength then
                Text = Text:sub(1, Info.MaxLength);
            end;

            if Textbox.Numeric then
                if (not tonumber(Text)) and Text:len() > 0 then
                    Text = Textbox.Value;
                end;
            end;

            Textbox.Value = Text;
            Box.Text = Text;

            Library:SafeCallback(Textbox.Callback, Textbox.Value);
            Library:SafeCallback(Textbox.Changed, Textbox.Value);
        end;

        if Textbox.Finished then
            Box.FocusLost:Connect(function(enter)
                if not enter then return end;

                Textbox:SetValue(Box.Text);
                Library:AttemptSave();
            end);
        else
            Box:GetPropertyChangedSignal('Text'):Connect(function()
                Textbox:SetValue(Box.Text);
                Library:AttemptSave();
            end);
        end;

        local function Update()
            local PADDING = 2;
            local reveal = TextContainer.AbsoluteSize.X;

            if not Box:IsFocused() or Box.TextBounds.X <= reveal - 2 * PADDING then
                Box.Position = UDim2.new(0, PADDING, 0, 0);
            else
                local cursor = Box.CursorPosition;
                if cursor ~= -1 then
                    local subtext = string.sub(Box.Text, 1, cursor - 1);
                    local width = TextService:GetTextSize(subtext, Box.TextSize, Box.Font, Vector2.new(math.huge, math.huge)).X;

                    local currentCursorPos = Box.Position.X.Offset + width;

                    if currentCursorPos < PADDING then
                        Box.Position = UDim2.fromOffset(PADDING - width, 0);
                    elseif currentCursorPos > reveal - PADDING - 1 then
                        Box.Position = UDim2.fromOffset(reveal - width - PADDING - 1, 0);
                    end;
                end;
            end;
        end;

        task.spawn(Update);

        Box:GetPropertyChangedSignal('Text'):Connect(Update);
        Box:GetPropertyChangedSignal('CursorPosition'):Connect(Update);
        Box.FocusLost:Connect(Update);
        Box.Focused:Connect(Update);

        Library:AddToRegistry(Box, {
            TextColor3 = 'FontColor';
        });

        function Textbox:OnChanged(Func)
            Textbox.Changed = Func;
            Func(Textbox.Value);
        end;

        Groupbox:AddBlank(8);
        Groupbox:Resize();

        Options[Idx] = Textbox;

        return Textbox;
    end;

    -- MODERN PILL SWITCH TOGGLE
    function Funcs:AddToggle(Idx, Info)
        assert(Info.Text, 'AddToggle: Missing `Text` string.');

        local Toggle = {
            Value = Info.Default or false;
            Type = 'Toggle';

            Callback = Info.Callback or function(Value) end;
            Addons = {};
            Risky = Info.Risky;
        };

        local Groupbox = self;
        local Container = Groupbox.Container;

        local Row = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 0, 28);
            ZIndex = 5;
            Parent = Container;
        });
        Library:AddCorner(Row, 7);
        Library:AddToRegistry(Row, { BackgroundColor3 = 'MainColor' });

        local ToggleLabel = Library:CreateLabel({
            Size = UDim2.new(1, -60, 1, 0);
            Position = UDim2.new(0, 4, 0, 0);
            TextSize = 13;
            Text = Info.Text;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextTruncate = Enum.TextTruncate.AtEnd;
            ZIndex = 6;
            Parent = Row;
        });

        local RightHolder = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Position = UDim2.new(0, 0, 0, 0);
            Size = UDim2.new(1, -4, 1, 0);
            ZIndex = 6;
            Parent = Row;
        });

        Library:Create('UIListLayout', {
            Padding = UDim.new(0, 6);
            FillDirection = Enum.FillDirection.Horizontal;
            HorizontalAlignment = Enum.HorizontalAlignment.Right;
            VerticalAlignment = Enum.VerticalAlignment.Center;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Parent = RightHolder;
        });

        -- Pill Switch Track
        local SwitchTrack = Library:Create('Frame', {
            BackgroundColor3 = Library.BackgroundColor;
            BorderSizePixel = 0;
            Size = UDim2.new(0, 38, 0, 20);
            LayoutOrder = 999;
            ZIndex = 6;
            Parent = RightHolder;
        });
        Library:AddCorner(SwitchTrack, 10);
        local SwitchStroke = Library:AddStroke(SwitchTrack, 'OutlineColor', 1, 0.25);
        Library:AddToRegistry(SwitchTrack, { BackgroundColor3 = 'BackgroundColor' });

        -- Active Gradient Fill inside Track
        local SwitchFill = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BackgroundTransparency = Toggle.Value and 0 or 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 7;
            Parent = SwitchTrack;
        });
        Library:AddCorner(SwitchFill, 10);
        Library:AddAccentGradient(SwitchFill, 0);

        -- Sliding Snow-White Circular Knob
        local SwitchKnob = Library:Create('Frame', {
            AnchorPoint = Vector2.new(0, 0.5);
            BackgroundColor3 = Color3.fromRGB(244, 250, 255);
            BorderSizePixel = 0;
            Position = Toggle.Value and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0);
            Size = UDim2.fromOffset(14, 14);
            ZIndex = 8;
            Parent = SwitchTrack;
        });
        Library:AddCorner(SwitchKnob, 7);

        local ClickRegion = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 6;
            Parent = Row;
        });

        Library:OnHighlight(Row, Row,
            { BackgroundTransparency = 0.55 },
            { BackgroundTransparency = 1 }
        );

        function Toggle:UpdateColors()
            Toggle:Display();
        end;

        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, Row);
        end;

        local ToggleTween = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out);

        function Toggle:Display()
            TweenService:Create(SwitchFill, ToggleTween, {
                BackgroundTransparency = Toggle.Value and 0 or 1;
            }):Play();

            TweenService:Create(SwitchKnob, ToggleTween, {
                Position = Toggle.Value and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0);
            }):Play();

            SwitchStroke.Color = Toggle.Value and Library.AccentColor or Library.OutlineColor;
            Library.RegistryMap[SwitchStroke].Properties.Color = Toggle.Value and 'AccentColor' or 'OutlineColor';
        end;

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func;
            Func(Toggle.Value);
        end;

        function Toggle:SetValue(Bool)
            Bool = (not not Bool);

            Toggle.Value = Bool;
            Toggle:Display();

            for _, Addon in next, Toggle.Addons do
                if Addon.Type == 'KeyPicker' and Addon.SyncToggleState then
                    Addon.Toggled = Bool;
                    Addon:Update();
                end;
            end;

            Library:SafeCallback(Toggle.Callback, Toggle.Value);
            Library:SafeCallback(Toggle.Changed, Toggle.Value);
            Library:UpdateDependencyBoxes();
        end;

        local function OnToggleClick(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 and not Library:MouseIsOverOpenedFrame() then
                Toggle:SetValue(not Toggle.Value);
                Library:AttemptSave();
            end;
        end;

        ClickRegion.InputBegan:Connect(OnToggleClick);
        SwitchTrack.InputBegan:Connect(OnToggleClick);

        if Toggle.Risky then
            Library:RemoveFromRegistry(ToggleLabel);
            ToggleLabel.TextColor3 = Library.RiskColor;
            Library:AddToRegistry(ToggleLabel, { TextColor3 = 'RiskColor' });
        end;

        Toggle:Display();
        Groupbox:AddBlank(Info.BlankSize or 6);
        Groupbox:Resize();

        Toggle.TextLabel = ToggleLabel;
        Toggle.AddonParent = RightHolder;
        Toggle.Container = Container;
        setmetatable(Toggle, BaseAddons);

        Toggles[Idx] = Toggle;

        Library:UpdateDependencyBoxes();

        return Toggle;
    end;

    -- MODERN SLIM TRACK + GLOWING THUMB SLIDER
    function Funcs:AddSlider(Idx, Info)
        assert(Info.Default, 'AddSlider: Missing default value.');
        assert(Info.Text, 'AddSlider: Missing slider text.');
        assert(Info.Min, 'AddSlider: Missing minimum value.');
        assert(Info.Max, 'AddSlider: Missing maximum value.');
        assert(Info.Rounding, 'AddSlider: Missing rounding value.');

        local Slider = {
            Value = Info.Default;
            Min = Info.Min;
            Max = Info.Max;
            Rounding = Info.Rounding;
            MaxSize = 232;
            Type = 'Slider';
            Callback = Info.Callback or function(Value) end;
        };

        local Groupbox = self;
        local Container = Groupbox.Container;

        local HeaderRow = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 0, 18);
            ZIndex = 5;
            Parent = Container;
        });

        if not Info.Compact then
            Library:CreateLabel({
                Size = UDim2.new(1, -60, 1, 0);
                TextSize = 13;
                Text = Info.Text;
                TextXAlignment = Enum.TextXAlignment.Left;
                ZIndex = 5;
                Parent = HeaderRow;
            });
        end;

        local ValuePill = Library:Create('Frame', {
            AnchorPoint = Vector2.new(1, 0.5);
            BackgroundColor3 = Library.BackgroundColor;
            BackgroundTransparency = 0.2;
            BorderSizePixel = 0;
            AutomaticSize = Enum.AutomaticSize.X;
            Position = UDim2.new(1, 0, 0.5, 0);
            Size = UDim2.new(0, 28, 0, 18);
            ZIndex = 6;
            Parent = HeaderRow;
        });
        Library:AddCorner(ValuePill, 6);
        Library:AddStroke(ValuePill, 'OutlineColor', 1, 0.35);
        Library:AddToRegistry(ValuePill, { BackgroundColor3 = 'BackgroundColor' });

        Library:Create('UIPadding', {
            PaddingLeft = UDim.new(0, 7);
            PaddingRight = UDim.new(0, 7);
            Parent = ValuePill;
        });

        local DisplayLabel = Library:CreateLabel({
            AutomaticSize = Enum.AutomaticSize.X;
            Size = UDim2.new(0, 0, 1, 0);
            Font = Library.TitleFont;
            TextSize = 11;
            TextColor3 = Library.AccentColor;
            Text = '0';
            ZIndex = 7;
            Parent = ValuePill;
        });
        Library.RegistryMap[DisplayLabel].Properties.TextColor3 = 'AccentColor';

        Groupbox:AddBlank(6);

        -- Hitbox wrapper for easy dragging
        local SliderHitbox = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 0, 16);
            ZIndex = 5;
            Parent = Container;
        });

        local SliderTrack = Library:Create('Frame', {
            AnchorPoint = Vector2.new(0, 0.5);
            BackgroundColor3 = Library.BackgroundColor;
            BorderSizePixel = 0;
            Position = UDim2.new(0, 0, 0.5, 0);
            Size = UDim2.new(1, 0, 0, 6);
            ZIndex = 6;
            Parent = SliderHitbox;
        });

        Library:AddCorner(SliderTrack, 3);
        local TrackStroke = Library:AddStroke(SliderTrack, 'OutlineColor', 1, 0.35);
        Library:AddToRegistry(SliderTrack, { BackgroundColor3 = 'BackgroundColor' });

        local Fill = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            Size = UDim2.new(0, 0, 1, 0);
            ZIndex = 7;
            Parent = SliderTrack;
        });
        Library:AddCorner(Fill, 3);
        Library:AddAccentGradient(Fill, 0);

        local Thumb = Library:Create('Frame', {
            AnchorPoint = Vector2.new(0.5, 0.5);
            BackgroundColor3 = Color3.fromRGB(246, 252, 255);
            BorderSizePixel = 0;
            Position = UDim2.new(1, 0, 0.5, 0);
            Size = UDim2.fromOffset(13, 13);
            ZIndex = 8;
            Parent = Fill;
        });
        Library:AddCorner(Thumb, 7);
        Library:AddStroke(Thumb, 'AccentColor', 2, 0.1);

        Library:OnHighlight(SliderHitbox, TrackStroke,
            { Color = 'AccentColor', Transparency = 0.1 },
            { Color = 'OutlineColor', Transparency = 0.35 }
        );

        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, SliderHitbox);
        end;

        function Slider:UpdateColors()
            -- Managed via registry
        end;

        function Slider:Display()
            local Suffix = Info.Suffix or '';

            if Info.Compact then
                DisplayLabel.Text = Info.Text .. ': ' .. Slider.Value .. Suffix;
            elseif Info.HideMax then
                DisplayLabel.Text = string.format('%s', Slider.Value .. Suffix);
            else
                DisplayLabel.Text = string.format('%s / %s', Slider.Value .. Suffix, Slider.Max .. Suffix);
            end;

            local Percent = math.clamp((Slider.Value - Slider.Min) / (Slider.Max - Slider.Min), 0, 1);
            Fill.Size = UDim2.new(Percent, 0, 1, 0);
        end;

        function Slider:OnChanged(Func)
            Slider.Changed = Func;
            Func(Slider.Value);
        end;

        local function Round(Value)
            if Slider.Rounding == 0 then
                return math.floor(Value);
            end;

            return tonumber(string.format('%.' .. Slider.Rounding .. 'f', Value));
        end;

        function Slider:GetValueFromXOffset(X)
            local TrackWidth = SliderTrack.AbsoluteSize.X > 0 and SliderTrack.AbsoluteSize.X or Slider.MaxSize;
            return Round(Library:MapValue(X, 0, TrackWidth, Slider.Min, Slider.Max));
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

        SliderHitbox.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 and not Library:MouseIsOverOpenedFrame() then
                TweenService:Create(Thumb, TweenInfo.new(0.12), { Size = UDim2.fromOffset(16, 16) }):Play();

                while InputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
                    local TrackWidth = SliderTrack.AbsoluteSize.X > 0 and SliderTrack.AbsoluteSize.X or Slider.MaxSize;
                    local nX = math.clamp(Mouse.X - SliderTrack.AbsolutePosition.X, 0, TrackWidth);

                    local nValue = Slider:GetValueFromXOffset(nX);
                    local OldValue = Slider.Value;
                    Slider.Value = nValue;

                    Slider:Display();

                    if nValue ~= OldValue then
                        Library:SafeCallback(Slider.Callback, Slider.Value);
                        Library:SafeCallback(Slider.Changed, Slider.Value);
                    end;

                    RenderStepped:Wait();
                end;

                TweenService:Create(Thumb, TweenInfo.new(0.12), { Size = UDim2.fromOffset(13, 13) }):Play();
                Library:AttemptSave();
            end;
        end);

        Slider:Display();
        Groupbox:AddBlank(Info.BlankSize or 8);
        Groupbox:Resize();

        Options[Idx] = Slider;

        return Slider;
    end;

    -- MODERN FLOATING DROPDOWN
    function Funcs:AddDropdown(Idx, Info)
        if Info.SpecialType == 'Player' then
            Info.Values = GetPlayersString();
            Info.AllowNull = true;
        elseif Info.SpecialType == 'Team' then
            Info.Values = GetTeamsString();
            Info.AllowNull = true;
        end;

        assert(Info.Values, 'AddDropdown: Missing dropdown value list.');
        assert(Info.AllowNull or Info.Default, 'AddDropdown: Missing default value. Pass `AllowNull` as true if this was intentional.');

        if (not Info.Text) then
            Info.Compact = true;
        end;

        local Dropdown = {
            Values = Info.Values;
            Value = Info.Multi and {};
            Multi = Info.Multi;
            Type = 'Dropdown';
            SpecialType = Info.SpecialType;
            Callback = Info.Callback or function(Value) end;
        };

        local Groupbox = self;
        local Container = Groupbox.Container;

        if not Info.Compact then
            Library:CreateLabel({
                Size = UDim2.new(1, 0, 0, 16);
                TextSize = 12;
                Text = Info.Text;
                TextXAlignment = Enum.TextXAlignment.Left;
                ZIndex = 5;
                Parent = Container;
            });

            Groupbox:AddBlank(4);
        end;

        local DropdownOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 0, 30);
            ZIndex = 5;
            Parent = Container;
        });

        Library:AddCorner(DropdownOuter, 8);
        Library:AddControlGradient(DropdownOuter, 120);
        local DropdownStroke = Library:AddStroke(DropdownOuter, 'OutlineColor', 1, 0.25);

        local DropdownArrow = Library:Create('ImageLabel', {
            AnchorPoint = Vector2.new(0, 0.5);
            BackgroundTransparency = 1;
            Position = UDim2.new(1, -22, 0.5, 0);
            Size = UDim2.new(0, 12, 0, 12);
            Image = 'http://www.roblox.com/asset/?id=6282522798';
            ImageColor3 = Library.FontColor;
            ZIndex = 8;
            Parent = DropdownOuter;
        });
        Library:AddToRegistry(DropdownArrow, { ImageColor3 = 'FontColor' });

        local ItemList = Library:CreateLabel({
            Position = UDim2.new(0, 10, 0, 0);
            Size = UDim2.new(1, -34, 1, 0);
            TextSize = 13;
            Text = '--';
            TextXAlignment = Enum.TextXAlignment.Left;
            TextTruncate = Enum.TextTruncate.AtEnd;
            ZIndex = 7;
            Parent = DropdownOuter;
        });

        Library:OnHighlight(DropdownOuter, DropdownStroke,
            { Color = 'AccentColor', Transparency = 0 },
            { Color = 'OutlineColor', Transparency = 0.25 }
        );

        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, DropdownOuter);
        end;

        local MAX_DROPDOWN_ITEMS = 7;

        local ListOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            ZIndex = 20;
            Visible = false;
            Parent = ScreenGui;
        });

        Library:AddCorner(ListOuter, 10);
        Library:AddSurfaceGradient(ListOuter, 140);
        Library:AddStroke(ListOuter, 'OutlineColor', 1, 0.15);

        local function RecalculateListPosition()
            ListOuter.Position = UDim2.fromOffset(DropdownOuter.AbsolutePosition.X, DropdownOuter.AbsolutePosition.Y + DropdownOuter.Size.Y.Offset + 6);
        end;

        local function RecalculateListSize(YSize)
            ListOuter.Size = UDim2.fromOffset(DropdownOuter.AbsoluteSize.X, YSize or (MAX_DROPDOWN_ITEMS * 26 + 10));
        end;

        RecalculateListPosition();
        RecalculateListSize();

        DropdownOuter:GetPropertyChangedSignal('AbsolutePosition'):Connect(RecalculateListPosition);
        DropdownOuter:GetPropertyChangedSignal('AbsoluteSize'):Connect(function()
            ListOuter.Size = UDim2.fromOffset(DropdownOuter.AbsoluteSize.X, ListOuter.Size.Y.Offset);
        end);

        local Scrolling = Library:Create('ScrollingFrame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            CanvasSize = UDim2.new(0, 0, 0, 0);
            Position = UDim2.fromOffset(5, 5);
            Size = UDim2.new(1, -10, 1, -10);
            ZIndex = 21;
            Parent = ListOuter;

            TopImage = 'rbxasset://textures/ui/Scroll/scroll-middle.png';
            BottomImage = 'rbxasset://textures/ui/Scroll/scroll-middle.png';

            ScrollBarThickness = 3;
            ScrollBarImageColor3 = Library.AccentColor;
        });

        Library:AddToRegistry(Scrolling, {
            ScrollBarImageColor3 = 'AccentColor';
        });

        Library:Create('UIListLayout', {
            Padding = UDim.new(0, 3);
            FillDirection = Enum.FillDirection.Vertical;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Parent = Scrolling;
        });

        function Dropdown:Display()
            local Values = Dropdown.Values;
            local Str = '';

            if Info.Multi then
                for _, Value in next, Values do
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

                for Value in next, Dropdown.Value do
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

            local Count = 0;

            for _, Value in next, Values do
                local Table = {};

                Count = Count + 1;

                local Button = Library:Create('Frame', {
                    BackgroundColor3 = Library.MainColor;
                    BackgroundTransparency = 0.65;
                    BorderSizePixel = 0;
                    Size = UDim2.new(1, -2, 0, 24);
                    ZIndex = 23;
                    Active = true;
                    Parent = Scrolling;
                });
                Library:AddCorner(Button, 6);

                Library:AddToRegistry(Button, {
                    BackgroundColor3 = 'MainColor';
                });

                local ActiveDot = Library:Create('Frame', {
                    AnchorPoint = Vector2.new(0, 0.5);
                    BackgroundColor3 = Color3.new(1, 1, 1);
                    BorderSizePixel = 0;
                    Position = UDim2.new(0, 7, 0.5, 0);
                    Size = UDim2.fromOffset(5, 5);
                    Visible = false;
                    ZIndex = 25;
                    Parent = Button;
                });
                Library:AddCorner(ActiveDot, 3);
                Library:AddAccentGradient(ActiveDot, 45);

                local ButtonLabel = Library:CreateLabel({
                    Active = false;
                    Size = UDim2.new(1, -22, 1, 0);
                    Position = UDim2.new(0, 10, 0, 0);
                    TextSize = 12;
                    Text = Value;
                    TextXAlignment = Enum.TextXAlignment.Left;
                    ZIndex = 25;
                    Parent = Button;
                });

                Library:OnHighlight(Button, Button,
                    { BackgroundTransparency = 0.15 },
                    { BackgroundTransparency = 0.65 }
                );

                local Selected;

                if Info.Multi then
                    Selected = Dropdown.Value[Value];
                else
                    Selected = Dropdown.Value == Value;
                end;

                function Table:UpdateButton()
                    if Info.Multi then
                        Selected = Dropdown.Value[Value];
                    else
                        Selected = Dropdown.Value == Value;
                    end;

                    ActiveDot.Visible = not not Selected;
                    ButtonLabel.Position = Selected and UDim2.new(0, 18, 0, 0) or UDim2.new(0, 10, 0, 0);
                    ButtonLabel.TextColor3 = Selected and Library.AccentColor or Library.FontColor;
                    Library.RegistryMap[ButtonLabel].Properties.TextColor3 = Selected and 'AccentColor' or 'FontColor';
                end;

                Button.InputBegan:Connect(function(Input)
                    if Input.UserInputType == Enum.UserInputType.MouseButton1 then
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

            Scrolling.CanvasSize = UDim2.fromOffset(0, (Count * 27) + 2);

            local Y = math.clamp(Count * 27, 0, MAX_DROPDOWN_ITEMS * 27) + 12;
            RecalculateListSize(Y);
        end;

        function Dropdown:SetValues(NewValues)
            if NewValues then
                Dropdown.Values = NewValues;
            end;

            Dropdown:BuildDropdownList();
        end;

        function Dropdown:OpenDropdown()
            ListOuter.Visible = true;
            Library.OpenedFrames[ListOuter] = true;
            TweenService:Create(DropdownArrow, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Rotation = 180 }):Play();
        end;

        function Dropdown:CloseDropdown()
            ListOuter.Visible = false;
            Library.OpenedFrames[ListOuter] = nil;
            TweenService:Create(DropdownArrow, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Rotation = 0 }):Play();
        end;

        function Dropdown:OnChanged(Func)
            Dropdown.Changed = Func;
            Func(Dropdown.Value);
        end;

        function Dropdown:SetValue(Val)
            if Dropdown.Multi then
                local nTable = {};

                for Value in next, Val do
                    if table.find(Dropdown.Values, Value) then
                        nTable[Value] = true;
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
            if Input.UserInputType == Enum.UserInputType.MouseButton1 and not Library:MouseIsOverOpenedFrame() then
                if ListOuter.Visible then
                    Dropdown:CloseDropdown();
                else
                    Dropdown:OpenDropdown();
                end;
            end;
        end);

        Library:GiveSignal(InputService.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                local AbsPos, AbsSize = ListOuter.AbsolutePosition, ListOuter.AbsoluteSize;

                if Mouse.X < AbsPos.X or Mouse.X > AbsPos.X + AbsSize.X
                    or Mouse.Y < (AbsPos.Y - 36) or Mouse.Y > AbsPos.Y + AbsSize.Y then

                    Dropdown:CloseDropdown();
                end;
            end;
        end));

        Dropdown:BuildDropdownList();
        Dropdown:Display();

        local Defaults = {};

        if type(Info.Default) == 'string' then
            local IdxFound = table.find(Dropdown.Values, Info.Default);
            if IdxFound then
                table.insert(Defaults, IdxFound);
            end;
        elseif type(Info.Default) == 'table' then
            for _, Value in next, Info.Default do
                local IdxFound = table.find(Dropdown.Values, Value);
                if IdxFound then
                    table.insert(Defaults, IdxFound);
                end;
            end;
        elseif type(Info.Default) == 'number' and Dropdown.Values[Info.Default] ~= nil then
            table.insert(Defaults, Info.Default);
        end;

        if next(Defaults) then
            for i = 1, #Defaults do
                local Index = Defaults[i];
                if Info.Multi then
                    Dropdown.Value[Dropdown.Values[Index]] = true;
                else
                    Dropdown.Value = Dropdown.Values[Index];
                end;

                if (not Info.Multi) then break end;
            end;

            Dropdown:BuildDropdownList();
            Dropdown:Display();
        end;

        Groupbox:AddBlank(Info.BlankSize or 8);
        Groupbox:Resize();

        Options[Idx] = Dropdown;

        return Dropdown;
    end;

    function Funcs:AddDependencyBox()
        local Depbox = {
            Dependencies = {};
        };

        local Groupbox = self;
        local Container = Groupbox.Container;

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
            Groupbox:Resize();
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

        setmetatable(Depbox, BaseGroupbox);

        table.insert(Library.DependencyBoxes, Depbox);

        return Depbox;
    end;

    BaseGroupbox.__index = Funcs;
    BaseGroupbox.__namecall = function(Table, Key, ...)
        return Funcs[Key](...);
    end;
end;

-- < Floating HUD: Modern Toast Notifications, Pill Watermark, Frosted Keybind Card >
do
    Library.NotificationArea = Library:Create('Frame', {
        AnchorPoint = Vector2.new(1, 1);
        BackgroundTransparency = 1;
        Position = UDim2.new(1, -18, 1, -18);
        Size = UDim2.new(0, 320, 0, 300);
        ZIndex = 100;
        Parent = ScreenGui;
    });

    Library:Create('UIListLayout', {
        Padding = UDim.new(0, 8);
        FillDirection = Enum.FillDirection.Vertical;
        HorizontalAlignment = Enum.HorizontalAlignment.Right;
        VerticalAlignment = Enum.VerticalAlignment.Bottom;
        SortOrder = Enum.SortOrder.LayoutOrder;
        Parent = Library.NotificationArea;
    });

    -- Modern Floating Pill Watermark
    local WatermarkOuter = Library:Create('Frame', {
        BackgroundColor3 = Color3.new(1, 1, 1);
        BorderSizePixel = 0;
        ClipsDescendants = true;
        Position = UDim2.new(0, 18, 0, 16);
        Size = UDim2.new(0, 230, 0, 30);
        ZIndex = 200;
        Visible = false;
        Parent = ScreenGui;
    });

    Library:AddCorner(WatermarkOuter, 15);
    Library:AddSurfaceGradient(WatermarkOuter, 135, true);
    local WatermarkStroke = Library:AddStroke(WatermarkOuter, 'OutlineColor', 1.2, 0.15, true);
    Library:AddAccentGradient(WatermarkStroke, 0, true);

    local WatermarkDot = Library:Create('Frame', {
        AnchorPoint = Vector2.new(0, 0.5);
        BackgroundColor3 = Color3.new(1, 1, 1);
        BorderSizePixel = 0;
        Position = UDim2.new(0, 11, 0.5, 0);
        Size = UDim2.fromOffset(8, 8);
        ZIndex = 202;
        Parent = WatermarkOuter;
    });
    Library:AddCorner(WatermarkDot, 4);
    Library:AddAccentGradient(WatermarkDot, 45, true);

    local WatermarkLabel = Library:CreateLabel({
        Position = UDim2.new(0, 26, 0, 0);
        Size = UDim2.new(1, -36, 1, 0);
        Font = Library.TitleFont;
        TextSize = 12;
        TextXAlignment = Enum.TextXAlignment.Left;
        ZIndex = 203;
        Parent = WatermarkOuter;
    }, true);

    Library.Watermark = WatermarkOuter;
    Library.WatermarkText = WatermarkLabel;
    Library:MakeDraggable(Library.Watermark);

    -- Floating Frosted Keybind Card
    local KeybindOuter = Library:Create('Frame', {
        AnchorPoint = Vector2.new(0, 0.5);
        BackgroundColor3 = Color3.new(1, 1, 1);
        BorderSizePixel = 0;
        ClipsDescendants = true;
        Position = UDim2.new(0, 18, 0.5, 0);
        Size = UDim2.new(0, 225, 0, 40);
        Visible = false;
        ZIndex = 100;
        Parent = ScreenGui;
    });

    Library:AddCorner(KeybindOuter, 12);
    Library:AddSurfaceGradient(KeybindOuter, 145, true);
    Library:AddStroke(KeybindOuter, 'OutlineColor', 1, 0.15, true);

    local KeybindAccent = Library:Create('Frame', {
        BackgroundColor3 = Color3.new(1, 1, 1);
        BorderSizePixel = 0;
        Position = UDim2.new(0, 12, 0, 11);
        Size = UDim2.new(0, 3, 0, 14);
        ZIndex = 103;
        Parent = KeybindOuter;
    });
    Library:AddCorner(KeybindAccent, 2);
    Library:AddAccentGradient(KeybindAccent, 90, true);

    Library:CreateLabel({
        Size = UDim2.new(1, -24, 0, 24);
        Position = UDim2.fromOffset(22, 6);
        Font = Library.TitleFont;
        TextSize = 13;
        TextXAlignment = Enum.TextXAlignment.Left;
        Text = 'Keybinds';
        ZIndex = 104;
        Parent = KeybindOuter;
    }, true);

    local KeybindContainer = Library:Create('Frame', {
        BackgroundTransparency = 1;
        Size = UDim2.new(1, 0, 1, -34);
        Position = UDim2.new(0, 0, 0, 34);
        ZIndex = 102;
        Parent = KeybindOuter;
    });

    Library:Create('UIListLayout', {
        FillDirection = Enum.FillDirection.Vertical;
        SortOrder = Enum.SortOrder.LayoutOrder;
        Parent = KeybindContainer;
    });

    Library:Create('UIPadding', {
        PaddingLeft = UDim.new(0, 12);
        PaddingRight = UDim.new(0, 12);
        Parent = KeybindContainer;
    });

    Library.KeybindFrame = KeybindOuter;
    Library.KeybindContainer = KeybindContainer;
    Library:MakeDraggable(KeybindOuter);
end;

function Library:SetWatermarkVisibility(Bool)
    Library.Watermark.Visible = Bool;
end;

function Library:SetWatermark(Text)
    local X = select(1, Library:GetTextBounds(Text, Library.TitleFont, 12));
    Library.Watermark.Size = UDim2.new(0, X + 40, 0, 30);
    Library:SetWatermarkVisibility(true);

    Library.WatermarkText.Text = Text;
end;

function Library:Notify(Text, Time)
    local Duration = Time or 4;
    local XSize, YSize = Library:GetTextBounds(Text, Library.Font, 13);
    local CardWidth = math.max(XSize + 36, 180);
    local CardHeight = math.max(YSize + 22, 38);

    local NotifyOuter = Library:Create('Frame', {
        BackgroundColor3 = Color3.new(1, 1, 1);
        BorderSizePixel = 0;
        Size = UDim2.new(0, 0, 0, CardHeight);
        ClipsDescendants = true;
        ZIndex = 100;
        Parent = Library.NotificationArea;
    });

    Library:AddCorner(NotifyOuter, 10);
    Library:AddSurfaceGradient(NotifyOuter, 140, true);
    Library:AddStroke(NotifyOuter, 'OutlineColor', 1, 0.15, true);

    Library:CreateLabel({
        Position = UDim2.new(0, 14, 0, -2);
        Size = UDim2.new(1, -24, 1, -4);
        Text = Text;
        TextXAlignment = Enum.TextXAlignment.Left;
        TextSize = 13;
        ZIndex = 103;
        Parent = NotifyOuter;
    }, true);

    -- Shrinking Aurora Progress Bar at the bottom of the toast
    local ProgressBar = Library:Create('Frame', {
        AnchorPoint = Vector2.new(0, 1);
        BackgroundColor3 = Color3.new(1, 1, 1);
        BorderSizePixel = 0;
        Position = UDim2.new(0, 0, 1, 0);
        Size = UDim2.new(1, 0, 0, 3);
        ZIndex = 104;
        Parent = NotifyOuter;
    });
    Library:AddAccentGradient(ProgressBar, 0, true);

    TweenService:Create(NotifyOuter, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, CardWidth, 0, CardHeight);
    }):Play();

    TweenService:Create(ProgressBar, TweenInfo.new(Duration, Enum.EasingStyle.Linear), {
        Size = UDim2.new(0, 0, 0, 3);
    }):Play();

    task.spawn(function()
        task.wait(Duration);

        TweenService:Create(NotifyOuter, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
            Size = UDim2.new(0, 0, 0, CardHeight);
        }):Play();

        task.wait(0.3);

        NotifyOuter:Destroy();
    end);
end;

-- < MODERN WIDESCREEN FROST WINDOW >
function Library:CreateWindow(...)
    local Arguments = { ... };
    local Config = { AnchorPoint = Vector2.zero };

    if type(...) == 'table' then
        Config = ...;
    else
        Config.Title = Arguments[1];
        Config.AutoShow = Arguments[2] or false;
    end;

    if type(Config.Title) ~= 'string' then Config.Title = 'WinterLinoria' end;
    if type(Config.SubTitle) ~= 'string' then Config.SubTitle = 'FROST EDITION' end;
    if type(Config.MenuFadeTime) ~= 'number' then Config.MenuFadeTime = 0.22 end;
    if Config.Snowflakes ~= nil then Library.SnowflakesEnabled = not not Config.Snowflakes end;

    if typeof(Config.Position) ~= 'UDim2' then Config.Position = UDim2.fromOffset(140, 80) end;
    if typeof(Config.Size) ~= 'UDim2' then Config.Size = UDim2.fromOffset(720, 480) end;

    if Config.Center then
        Config.AnchorPoint = Vector2.new(0.5, 0.5);
        Config.Position = UDim2.fromScale(0.5, 0.5);
    end;

    local Window = {
        Tabs = {};
    };

    local SidebarWidth = 172;

    local Outer = Library:Create('Frame', {
        AnchorPoint = Config.AnchorPoint;
        BackgroundColor3 = Color3.new(1, 1, 1);
        BorderSizePixel = 0;
        ClipsDescendants = true;
        Position = Config.Position;
        Size = Config.Size;
        Visible = false;
        ZIndex = 1;
        Parent = ScreenGui;
    });

    Library:AddCorner(Outer, 14);
    Library:AddSurfaceGradient(Outer, 140);
    local OuterStroke = Library:AddStroke(Outer, 'OutlineColor', 1.3, 0.1);
    Library:AddAccentGradient(OuterStroke, 45);

    Library:MakeDraggable(Outer, 52);

    -- Soft Ambient Aurora Glow (top edge)
    local AuroraGlow = Library:Create('Frame', {
        BackgroundColor3 = Color3.new(1, 1, 1);
        BackgroundTransparency = 0;
        BorderSizePixel = 0;
        Size = UDim2.new(1, 0, 0, 110);
        ZIndex = 1;
        Parent = Outer;
    });
    local AuroraGrad = Library:AddAccentGradient(AuroraGlow, 90);
    AuroraGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.84),
        NumberSequenceKeypoint.new(1, 1),
    });

    -- Ambient Falling Snowflakes Layer
    local SnowContainer = Library:Create('Frame', {
        Name = 'SnowContainer';
        BackgroundTransparency = 1;
        ClipsDescendants = true;
        Size = UDim2.new(1, 0, 1, 0);
        Visible = Library.SnowflakesEnabled;
        ZIndex = 1;
        Parent = Outer;
    });
    Library.SnowContainer = SnowContainer;

    local Snowflakes = {};
    for _ = 1, 30 do
        local Size = math.random(2, 4);
        local Flake = Library:Create('Frame', {
            Name = 'Snowflake';
            BackgroundColor3 = Color3.fromRGB(224, 242, 255);
            BackgroundTransparency = math.random(58, 84) / 100;
            BorderSizePixel = 0;
            Size = UDim2.fromOffset(Size, Size);
            Position = UDim2.fromScale(math.random(), math.random());
            ZIndex = 1;
            Parent = SnowContainer;
        });
        Library:AddCorner(Flake, Size);

        table.insert(Snowflakes, {
            Frame = Flake;
            X = math.random();
            Y = math.random();
            Speed = math.random(16, 38) / 1000;
            DriftPhase = math.random() * math.pi * 2;
            DriftAmp = math.random(8, 20) / 1000;
        });
    end;

    local SnowTime = 0;
    Library:GiveSignal(RenderStepped:Connect(function(Delta)
        if not Outer.Visible or not Library.SnowflakesEnabled then
            return;
        end;

        SnowTime = SnowTime + Delta;
        for _, Flake in next, Snowflakes do
            Flake.Y = Flake.Y + (Flake.Speed * Delta);
            if Flake.Y > 1.02 then
                Flake.Y = -0.02;
                Flake.X = math.random();
            end;

            local OffsetX = Flake.X + math.sin(SnowTime * 1.15 + Flake.DriftPhase) * Flake.DriftAmp;
            Flake.Frame.Position = UDim2.fromScale(OffsetX, Flake.Y);
        end;
    end));

    -- LEFT FROSTED SIDEBAR
    local Sidebar = Library:Create('Frame', {
        BackgroundColor3 = Library.BackgroundColor;
        BackgroundTransparency = 0.22;
        BorderSizePixel = 0;
        Size = UDim2.new(0, SidebarWidth, 1, 0);
        ZIndex = 2;
        Parent = Outer;
    });
    Library:AddToRegistry(Sidebar, { BackgroundColor3 = 'BackgroundColor' });

    -- Subtle vertical frost divider between sidebar and content
    local SidebarDivider = Library:Create('Frame', {
        BackgroundColor3 = Library.OutlineColor;
        BackgroundTransparency = 0.45;
        BorderSizePixel = 0;
        Position = UDim2.new(1, -1, 0, 0);
        Size = UDim2.new(0, 1, 1, 0);
        ZIndex = 3;
        Parent = Sidebar;
    });
    Library:AddToRegistry(SidebarDivider, { BackgroundColor3 = 'OutlineColor' });

    -- Brand Header in Sidebar
    local BrandArea = Library:Create('Frame', {
        BackgroundTransparency = 1;
        Position = UDim2.new(0, 14, 0, 14);
        Size = UDim2.new(1, -28, 0, 44);
        ZIndex = 3;
        Parent = Sidebar;
    });

    local BrandBadge = Library:Create('Frame', {
        AnchorPoint = Vector2.new(0, 0.5);
        BackgroundColor3 = Color3.new(1, 1, 1);
        BorderSizePixel = 0;
        Position = UDim2.new(0, 0, 0.5, 0);
        Size = UDim2.fromOffset(30, 30);
        ZIndex = 4;
        Parent = BrandArea;
    });
    Library:AddCorner(BrandBadge, 9);
    Library:AddAccentGradient(BrandBadge, 45);

    Library:CreateLabel({
        Size = UDim2.new(1, 0, 1, 0);
        Font = Library.TitleFont;
        TextSize = 15;
        TextColor3 = Color3.fromRGB(10, 18, 32);
        Text = '*';
        ZIndex = 5;
        Parent = BrandBadge;
    });

    local WindowLabel = Library:CreateLabel({
        Position = UDim2.new(0, 39, 0, 3);
        Size = UDim2.new(1, -39, 0, 18);
        Font = Library.TitleFont;
        TextSize = 14;
        Text = Config.Title;
        TextXAlignment = Enum.TextXAlignment.Left;
        TextTruncate = Enum.TextTruncate.AtEnd;
        ZIndex = 4;
        Parent = BrandArea;
    });

    local SubTitleLabel = Library:CreateLabel({
        Position = UDim2.new(0, 39, 0, 22);
        Size = UDim2.new(1, -39, 0, 14);
        Font = Library.TitleFont;
        TextSize = 10;
        TextColor3 = Library.AccentColor;
        Text = Config.SubTitle;
        TextXAlignment = Enum.TextXAlignment.Left;
        TextTruncate = Enum.TextTruncate.AtEnd;
        ZIndex = 4;
        Parent = BrandArea;
    });
    Library.RegistryMap[SubTitleLabel].Properties.TextColor3 = 'AccentColor';

    -- Sidebar Navigation Tabs List
    local TabArea = Library:Create('ScrollingFrame', {
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.new(0, 10, 0, 72);
        Size = UDim2.new(1, -20, 1, -138);
        CanvasSize = UDim2.new(0, 0, 0, 0);
        ScrollBarThickness = 0;
        ZIndex = 3;
        Parent = Sidebar;
    });

    local TabListLayout = Library:Create('UIListLayout', {
        Padding = UDim.new(0, 6);
        FillDirection = Enum.FillDirection.Vertical;
        SortOrder = Enum.SortOrder.LayoutOrder;
        Parent = TabArea;
    });

    TabListLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
        TabArea.CanvasSize = UDim2.fromOffset(0, TabListLayout.AbsoluteContentSize.Y + 8);
    end);

    -- Bottom User Profile Card in Sidebar
    local ProfileCard = Library:Create('Frame', {
        AnchorPoint = Vector2.new(0, 1);
        BackgroundColor3 = Color3.new(1, 1, 1);
        BackgroundTransparency = 0.45;
        BorderSizePixel = 0;
        Position = UDim2.new(0, 10, 1, -12);
        Size = UDim2.new(1, -20, 0, 44);
        ZIndex = 3;
        Parent = Sidebar;
    });
    Library:AddCorner(ProfileCard, 10);
    Library:AddCardGradient(ProfileCard, 135);
    Library:AddStroke(ProfileCard, 'OutlineColor', 1, 0.35);

    local AvatarImg = Library:Create('ImageLabel', {
        AnchorPoint = Vector2.new(0, 0.5);
        BackgroundColor3 = Library.BackgroundColor;
        BorderSizePixel = 0;
        Position = UDim2.new(0, 7, 0.5, 0);
        Size = UDim2.fromOffset(28, 28);
        ZIndex = 4;
        Parent = ProfileCard;
    });
    Library:AddCorner(AvatarImg, 14);
    Library:AddStroke(AvatarImg, 'AccentColor', 1.2, 0.2);

    task.spawn(function()
        local ok, thumb = pcall(function()
            return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100);
        end);
        if ok and thumb then
            AvatarImg.Image = thumb;
        end;
    end);

    Library:CreateLabel({
        Position = UDim2.new(0, 42, 0, 7);
        Size = UDim2.new(1, -48, 0, 15);
        Font = Library.TitleFont;
        TextSize = 12;
        Text = LocalPlayer.DisplayName;
        TextXAlignment = Enum.TextXAlignment.Left;
        TextTruncate = Enum.TextTruncate.AtEnd;
        ZIndex = 4;
        Parent = ProfileCard;
    });

    local StatusText = Library:CreateLabel({
        Position = UDim2.new(0, 42, 0, 22);
        Size = UDim2.new(1, -48, 0, 14);
        TextSize = 10;
        TextColor3 = Library.AccentColor;
        Text = '@' .. LocalPlayer.Name;
        TextXAlignment = Enum.TextXAlignment.Left;
        TextTruncate = Enum.TextTruncate.AtEnd;
        ZIndex = 4;
        Parent = ProfileCard;
    });
    Library.RegistryMap[StatusText].Properties.TextColor3 = 'AccentColor';

    -- RIGHT CONTENT HEADER
    local ContentHeader = Library:Create('Frame', {
        BackgroundTransparency = 1;
        Position = UDim2.new(0, SidebarWidth, 0, 0);
        Size = UDim2.new(1, -SidebarWidth, 0, 50);
        ZIndex = 3;
        Parent = Outer;
    });

    local ActiveTabTitle = Library:CreateLabel({
        Position = UDim2.new(0, 18, 0, 0);
        Size = UDim2.new(1, -70, 1, 0);
        Font = Library.TitleFont;
        TextSize = 17;
        Text = '';
        TextXAlignment = Enum.TextXAlignment.Left;
        ZIndex = 4;
        Parent = ContentHeader;
    });

    local HeaderLine = Library:Create('Frame', {
        AnchorPoint = Vector2.new(0, 1);
        BackgroundColor3 = Library.OutlineColor;
        BackgroundTransparency = 0.55;
        BorderSizePixel = 0;
        Position = UDim2.new(0, 16, 1, 0);
        Size = UDim2.new(1, -32, 0, 1);
        ZIndex = 3;
        Parent = ContentHeader;
    });
    Library:AddToRegistry(HeaderLine, { BackgroundColor3 = 'OutlineColor' });

    -- Minimize / Hide button
    local CloseBtn = Library:Create('Frame', {
        AnchorPoint = Vector2.new(1, 0.5);
        BackgroundColor3 = Library.MainColor;
        BackgroundTransparency = 0.35;
        BorderSizePixel = 0;
        Position = UDim2.new(1, -16, 0.5, 0);
        Size = UDim2.fromOffset(26, 26);
        ZIndex = 4;
        Parent = ContentHeader;
    });
    Library:AddCorner(CloseBtn, 8);
    local CloseStroke = Library:AddStroke(CloseBtn, 'OutlineColor', 1, 0.3);
    Library:AddToRegistry(CloseBtn, { BackgroundColor3 = 'MainColor' });

    Library:CreateLabel({
        Size = UDim2.new(1, 0, 1, 0);
        Font = Library.TitleFont;
        TextSize = 14;
        Text = '-';
        ZIndex = 5;
        Parent = CloseBtn;
    });

    Library:OnHighlight(CloseBtn, CloseStroke,
        { Color = 'AccentColor', Transparency = 0 },
        { Color = 'OutlineColor', Transparency = 0.3 }
    );

    CloseBtn.InputBegan:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1 then
            task.spawn(Library.Toggle);
        end;
    end);

    -- RIGHT TAB CONTENT CONTAINER
    local TabContainer = Library:Create('Frame', {
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.new(0, SidebarWidth + 6, 0, 54);
        Size = UDim2.new(1, -(SidebarWidth + 12), 1, -60);
        ZIndex = 2;
        Parent = Outer;
    });

    function Window:SetWindowTitle(Title)
        WindowLabel.Text = Title;
    end;

    function Window:AddTab(Name)
        local Tab = {
            Groupboxes = {};
            Tabboxes = {};
        };

        local TabButton = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            ClipsDescendants = true;
            Size = UDim2.new(1, 0, 0, 34);
            ZIndex = 3;
            Parent = TabArea;
        });

        Library:AddCorner(TabButton, 9);
        local TabStroke = Library:AddStroke(TabButton, 'AccentColor', 1, 1);

        local ActiveOverlay = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 3;
            Parent = TabButton;
        });
        Library:AddCorner(ActiveOverlay, 9);
        Library:AddAccentGradient(ActiveOverlay, 0);

        local ActivePill = Library:Create('Frame', {
            AnchorPoint = Vector2.new(0, 0.5);
            BackgroundColor3 = Color3.new(1, 1, 1);
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Position = UDim2.new(0, 4, 0.5, 0);
            Size = UDim2.new(0, 3, 0, 16);
            ZIndex = 5;
            Parent = TabButton;
        });
        Library:AddCorner(ActivePill, 2);
        Library:AddAccentGradient(ActivePill, 90);

        local TabButtonLabel = Library:CreateLabel({
            Position = UDim2.new(0, 14, 0, 0);
            Size = UDim2.new(1, -20, 1, 0);
            TextSize = 13;
            TextColor3 = Library.SubFontColor;
            Text = Name;
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 4;
            Parent = TabButton;
        });

        local TabFrame = Library:Create('Frame', {
            Name = 'TabFrame';
            BackgroundTransparency = 1;
            Position = UDim2.new(0, 0, 0, 0);
            Size = UDim2.new(1, 0, 1, 0);
            Visible = false;
            ZIndex = 2;
            Parent = TabContainer;
        });

        local LeftSide = Library:Create('ScrollingFrame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Position = UDim2.new(0, 8, 0, 4);
            Size = UDim2.new(0.5, -13, 1, -8);
            CanvasSize = UDim2.new(0, 0, 0, 0);
            BottomImage = '';
            TopImage = '';
            ScrollBarThickness = 0;
            ZIndex = 2;
            Parent = TabFrame;
        });

        local RightSide = Library:Create('ScrollingFrame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Position = UDim2.new(0.5, 5, 0, 4);
            Size = UDim2.new(0.5, -13, 1, -8);
            CanvasSize = UDim2.new(0, 0, 0, 0);
            BottomImage = '';
            TopImage = '';
            ScrollBarThickness = 0;
            ZIndex = 2;
            Parent = TabFrame;
        });

        Library:Create('UIListLayout', {
            Padding = UDim.new(0, 12);
            FillDirection = Enum.FillDirection.Vertical;
            SortOrder = Enum.SortOrder.LayoutOrder;
            HorizontalAlignment = Enum.HorizontalAlignment.Center;
            Parent = LeftSide;
        });

        Library:Create('UIListLayout', {
            Padding = UDim.new(0, 12);
            FillDirection = Enum.FillDirection.Vertical;
            SortOrder = Enum.SortOrder.LayoutOrder;
            HorizontalAlignment = Enum.HorizontalAlignment.Center;
            Parent = RightSide;
        });

        for _, Side in next, { LeftSide, RightSide } do
            Library:Create('UIPadding', {
                PaddingTop = UDim.new(0, 2);
                PaddingBottom = UDim.new(0, 10);
                PaddingLeft = UDim.new(0, 2);
                PaddingRight = UDim.new(0, 2);
                Parent = Side;
            });

            Side:WaitForChild('UIListLayout'):GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
                Side.CanvasSize = UDim2.fromOffset(0, Side.UIListLayout.AbsoluteContentSize.Y + 14);
            end);
        end;

        local TabTween = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out);

        function Tab:ShowTab()
            for _, OtherTab in next, Window.Tabs do
                OtherTab:HideTab();
            end;

            ActiveTabTitle.Text = Name;

            TweenService:Create(ActiveOverlay, TabTween, { BackgroundTransparency = 0.84 }):Play();
            TweenService:Create(ActivePill, TabTween, { BackgroundTransparency = 0 }):Play();
            TweenService:Create(TabStroke, TabTween, { Transparency = 0.45 }):Play();
            TweenService:Create(TabButtonLabel, TabTween, {
                Position = UDim2.new(0, 18, 0, 0);
                TextColor3 = Library.FontColor;
            }):Play();

            TabButtonLabel.Font = Library.TitleFont;
            Library.RegistryMap[TabButtonLabel].Properties.TextColor3 = 'FontColor';
            TabFrame.Visible = true;
        end;

        function Tab:HideTab()
            TweenService:Create(ActiveOverlay, TabTween, { BackgroundTransparency = 1 }):Play();
            TweenService:Create(ActivePill, TabTween, { BackgroundTransparency = 1 }):Play();
            TweenService:Create(TabStroke, TabTween, { Transparency = 1 }):Play();
            TweenService:Create(TabButtonLabel, TabTween, {
                Position = UDim2.new(0, 14, 0, 0);
                TextColor3 = Library.SubFontColor;
            }):Play();

            TabButtonLabel.Font = Library.Font;
            Library.RegistryMap[TabButtonLabel].Properties.TextColor3 = 'SubFontColor';
            TabFrame.Visible = false;
        end;

        function Tab:SetLayoutOrder(Position)
            TabButton.LayoutOrder = Position;
            TabListLayout:ApplyLayout();
        end;

        -- MODERN FLOATING FROST CARD (GROUPBOX)
        function Tab:AddGroupbox(Info)
            local Groupbox = {};

            local BoxOuter = Library:Create('Frame', {
                BackgroundColor3 = Color3.new(1, 1, 1);
                BackgroundTransparency = 0.22;
                BorderSizePixel = 0;
                ClipsDescendants = true;
                Size = UDim2.new(1, -2, 0, 180);
                ZIndex = 3;
                Parent = Info.Side == 1 and LeftSide or RightSide;
            });

            Library:AddCorner(BoxOuter, 12);
            Library:AddCardGradient(BoxOuter, 150);
            Library:AddStroke(BoxOuter, 'OutlineColor', 1, 0.3);

            local CardAccent = Library:Create('Frame', {
                BackgroundColor3 = Color3.new(1, 1, 1);
                BorderSizePixel = 0;
                Position = UDim2.new(0, 12, 0, 13);
                Size = UDim2.new(0, 3, 0, 13);
                ZIndex = 5;
                Parent = BoxOuter;
            });
            Library:AddCorner(CardAccent, 2);
            Library:AddAccentGradient(CardAccent, 90);

            Library:CreateLabel({
                Size = UDim2.new(1, -28, 0, 22);
                Position = UDim2.new(0, 22, 0, 9);
                Font = Library.TitleFont;
                TextSize = 13;
                Text = Info.Name;
                TextXAlignment = Enum.TextXAlignment.Left;
                ZIndex = 5;
                Parent = BoxOuter;
            });

            local CardLine = Library:Create('Frame', {
                BackgroundColor3 = Library.OutlineColor;
                BackgroundTransparency = 0.55;
                BorderSizePixel = 0;
                Position = UDim2.new(0, 12, 0, 36);
                Size = UDim2.new(1, -24, 0, 1);
                ZIndex = 4;
                Parent = BoxOuter;
            });
            Library:AddToRegistry(CardLine, { BackgroundColor3 = 'OutlineColor' });

            local Container = Library:Create('Frame', {
                BackgroundTransparency = 1;
                Position = UDim2.new(0, 12, 0, 44);
                Size = UDim2.new(1, -24, 1, -48);
                ZIndex = 4;
                Parent = BoxOuter;
            });

            Library:Create('UIListLayout', {
                FillDirection = Enum.FillDirection.Vertical;
                SortOrder = Enum.SortOrder.LayoutOrder;
                Parent = Container;
            });

            function Groupbox:Resize()
                local Size = 0;

                for _, Element in next, Groupbox.Container:GetChildren() do
                    if (not Element:IsA('UIListLayout')) and Element.Visible then
                        Size = Size + Element.Size.Y.Offset;
                    end;
                end;

                BoxOuter.Size = UDim2.new(1, -2, 0, 48 + Size + 6);
            end;

            Groupbox.Container = Container;
            setmetatable(Groupbox, BaseGroupbox);

            Groupbox:AddBlank(2);
            Groupbox:Resize();

            Tab.Groupboxes[Info.Name] = Groupbox;

            return Groupbox;
        end;

        function Tab:AddLeftGroupbox(Name)
            return Tab:AddGroupbox({ Side = 1; Name = Name; });
        end;

        function Tab:AddRightGroupbox(Name)
            return Tab:AddGroupbox({ Side = 2; Name = Name; });
        end;

        -- MODERN SEGMENTED TABBOX CARD
        function Tab:AddTabbox(Info)
            local Tabbox = {
                Tabs = {};
            };

            local BoxOuter = Library:Create('Frame', {
                BackgroundColor3 = Color3.new(1, 1, 1);
                BackgroundTransparency = 0.22;
                BorderSizePixel = 0;
                ClipsDescendants = true;
                Size = UDim2.new(1, -2, 0, 0);
                ZIndex = 3;
                Parent = Info.Side == 1 and LeftSide or RightSide;
            });

            Library:AddCorner(BoxOuter, 12);
            Library:AddCardGradient(BoxOuter, 150);
            Library:AddStroke(BoxOuter, 'OutlineColor', 1, 0.3);

            local SegmentedBg = Library:Create('Frame', {
                BackgroundColor3 = Library.BackgroundColor;
                BackgroundTransparency = 0.35;
                BorderSizePixel = 0;
                Position = UDim2.new(0, 10, 0, 10);
                Size = UDim2.new(1, -20, 0, 28);
                ZIndex = 5;
                Parent = BoxOuter;
            });
            Library:AddCorner(SegmentedBg, 8);
            Library:AddToRegistry(SegmentedBg, { BackgroundColor3 = 'BackgroundColor' });

            local TabboxButtons = Library:Create('Frame', {
                BackgroundTransparency = 1;
                Position = UDim2.new(0, 3, 0, 3);
                Size = UDim2.new(1, -6, 1, -6);
                ZIndex = 6;
                Parent = SegmentedBg;
            });

            Library:Create('UIListLayout', {
                FillDirection = Enum.FillDirection.Horizontal;
                HorizontalAlignment = Enum.HorizontalAlignment.Left;
                SortOrder = Enum.SortOrder.LayoutOrder;
                Parent = TabboxButtons;
            });

            function Tabbox:AddTab(SubTabName)
                local SubTab = {};

                local Button = Library:Create('Frame', {
                    BackgroundColor3 = Color3.new(1, 1, 1);
                    BackgroundTransparency = 1;
                    BorderSizePixel = 0;
                    Size = UDim2.new(0.5, 0, 1, 0);
                    ZIndex = 6;
                    Parent = TabboxButtons;
                });
                Library:AddCorner(Button, 6);
                Library:AddAccentGradient(Button, 0);

                local ButtonLabel = Library:CreateLabel({
                    Size = UDim2.new(1, 0, 1, 0);
                    TextSize = 12;
                    Text = SubTabName;
                    TextXAlignment = Enum.TextXAlignment.Center;
                    ZIndex = 7;
                    Parent = Button;
                });

                local Container = Library:Create('Frame', {
                    BackgroundTransparency = 1;
                    Position = UDim2.new(0, 12, 0, 46);
                    Size = UDim2.new(1, -24, 1, -50);
                    ZIndex = 4;
                    Visible = false;
                    Parent = BoxOuter;
                });

                Library:Create('UIListLayout', {
                    FillDirection = Enum.FillDirection.Vertical;
                    SortOrder = Enum.SortOrder.LayoutOrder;
                    Parent = Container;
                });

                function SubTab:Show()
                    for _, Other in next, Tabbox.Tabs do
                        Other:Hide();
                    end;

                    Container.Visible = true;
                    TweenService:Create(Button, TweenInfo.new(0.18), { BackgroundTransparency = 0.78 }):Play();
                    ButtonLabel.Font = Library.TitleFont;
                    ButtonLabel.TextColor3 = Library.FontColor;
                    Library.RegistryMap[ButtonLabel].Properties.TextColor3 = 'FontColor';

                    SubTab:Resize();
                end;

                function SubTab:Hide()
                    Container.Visible = false;
                    TweenService:Create(Button, TweenInfo.new(0.18), { BackgroundTransparency = 1 }):Play();
                    ButtonLabel.Font = Library.Font;
                    ButtonLabel.TextColor3 = Library.SubFontColor;
                    Library.RegistryMap[ButtonLabel].Properties.TextColor3 = 'SubFontColor';
                end;

                function SubTab:Resize()
                    local TabCount = 0;

                    for _ in next, Tabbox.Tabs do
                        TabCount = TabCount + 1;
                    end;

                    for _, Btn in next, TabboxButtons:GetChildren() do
                        if not Btn:IsA('UIListLayout') then
                            Btn.Size = UDim2.new(1 / TabCount, 0, 1, 0);
                        end;
                    end;

                    if (not Container.Visible) then
                        return;
                    end;

                    local Size = 0;

                    for _, Element in next, SubTab.Container:GetChildren() do
                        if (not Element:IsA('UIListLayout')) and Element.Visible then
                            Size = Size + Element.Size.Y.Offset;
                        end;
                    end;

                    BoxOuter.Size = UDim2.new(1, -2, 0, 50 + Size + 6);
                end;

                Button.InputBegan:Connect(function(Input)
                    if Input.UserInputType == Enum.UserInputType.MouseButton1 and not Library:MouseIsOverOpenedFrame() then
                        SubTab:Show();
                        SubTab:Resize();
                    end;
                end);

                SubTab.Container = Container;
                Tabbox.Tabs[SubTabName] = SubTab;

                setmetatable(SubTab, BaseGroupbox);

                SubTab:AddBlank(2);
                SubTab:Resize();

                if #TabboxButtons:GetChildren() == 2 then
                    SubTab:Show();
                end;

                return SubTab;
            end;

            Tab.Tabboxes[Info.Name or ''] = Tabbox;

            return Tabbox;
        end;

        function Tab:AddLeftTabbox(Name)
            return Tab:AddTabbox({ Name = Name; Side = 1; });
        end;

        function Tab:AddRightTabbox(Name)
            return Tab:AddTabbox({ Name = Name; Side = 2; });
        end;

        TabButton.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                Tab:ShowTab();
            end;
        end);

        if #TabContainer:GetChildren() == 1 then
            Tab:ShowTab();
        end;

        Window.Tabs[Name] = Tab;
        return Tab;
    end;

    local ModalElement = Library:Create('TextButton', {
        BackgroundTransparency = 1;
        Size = UDim2.new(0, 0, 0, 0);
        Visible = true;
        Text = '';
        Modal = false;
        Parent = ScreenGui;
    });

    local TransparencyCache = {};
    local Toggled = false;
    local Fading = false;

    function Library:Toggle()
        if Fading then
            return;
        end;

        local FadeTime = Config.MenuFadeTime;
        Fading = true;
        Toggled = (not Toggled);
        ModalElement.Modal = Toggled;

        if Toggled then
            Outer.Visible = true;

            if Drawing then
                task.spawn(function()
                    local State = InputService.MouseIconEnabled;

                    local Cursor = Drawing.new('Triangle');
                    Cursor.Thickness = 1;
                    Cursor.Filled = true;
                    Cursor.Visible = true;

                    local CursorOutline = Drawing.new('Triangle');
                    CursorOutline.Thickness = 1;
                    CursorOutline.Filled = false;
                    CursorOutline.Color = Color3.new(0, 0, 0);
                    CursorOutline.Visible = true;

                    while Toggled and ScreenGui.Parent do
                        InputService.MouseIconEnabled = false;

                        local mPos = InputService:GetMouseLocation();

                        Cursor.Color = Library.AccentColor;

                        Cursor.PointA = Vector2.new(mPos.X, mPos.Y);
                        Cursor.PointB = Vector2.new(mPos.X + 16, mPos.Y + 6);
                        Cursor.PointC = Vector2.new(mPos.X + 6, mPos.Y + 16);

                        CursorOutline.PointA = Cursor.PointA;
                        CursorOutline.PointB = Cursor.PointB;
                        CursorOutline.PointC = Cursor.PointC;

                        RenderStepped:Wait();
                    end;

                    InputService.MouseIconEnabled = State;

                    Cursor:Remove();
                    CursorOutline:Remove();
                end);
            end;
        end;

        for _, Desc in next, Outer:GetDescendants() do
            local Properties = {};

            if Desc:IsA('ImageLabel') then
                table.insert(Properties, 'ImageTransparency');
                table.insert(Properties, 'BackgroundTransparency');
            elseif Desc:IsA('TextLabel') or Desc:IsA('TextBox') then
                table.insert(Properties, 'TextTransparency');
            elseif Desc:IsA('Frame') or Desc:IsA('ScrollingFrame') then
                table.insert(Properties, 'BackgroundTransparency');
            elseif Desc:IsA('UIStroke') then
                table.insert(Properties, 'Transparency');
            end;

            local Cache = TransparencyCache[Desc];

            if (not Cache) then
                Cache = {};
                TransparencyCache[Desc] = Cache;
            end;

            for _, Prop in next, Properties do
                if not Cache[Prop] then
                    Cache[Prop] = Desc[Prop];
                end;

                if Cache[Prop] == 1 then
                    continue;
                end;

                TweenService:Create(Desc, TweenInfo.new(FadeTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { [Prop] = Toggled and Cache[Prop] or 1 }):Play();
            end;
        end;

        task.wait(FadeTime);

        Outer.Visible = Toggled;

        Fading = false;
    end;

    Library:GiveSignal(InputService.InputBegan:Connect(function(Input, Processed)
        if type(Library.ToggleKeybind) == 'table' and Library.ToggleKeybind.Type == 'KeyPicker' then
            if Input.UserInputType == Enum.UserInputType.Keyboard and Input.KeyCode.Name == Library.ToggleKeybind.Value then
                task.spawn(Library.Toggle);
            end;
        elseif Input.KeyCode == Enum.KeyCode.RightControl or (Input.KeyCode == Enum.KeyCode.RightShift and (not Processed)) then
            task.spawn(Library.Toggle);
        end;
    end));

    if Config.AutoShow then task.spawn(Library.Toggle) end;

    Window.Holder = Outer;

    return Window;
end;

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

GlobalEnv.Library = Library;
return Library;
