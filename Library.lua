--[[
    WinterLinoria UI Library (ClickGUI Glass Edition)
    100% LinoriaLib API compatible (Toggles, Options, SaveManager, ThemeManager, Addons, DependencyBoxes)
    Inspired by modern multi-panel frosted glass ClickGUIs with winter aurora gradients,
    independent draggable category panels, glowing active module rows, live search bar, and falling snow.
]]

local InputService = game:GetService('UserInputService');
local TextService = game:GetService('TextService');
local CoreGui = game:GetService('CoreGui');
local Teams = game:GetService('Teams');
local Players = game:GetService('Players');
local RunService = game:GetService('RunService');
local TweenService = game:GetService('TweenService');
local Lighting = game:GetService('Lighting');
local RenderStepped = RunService.RenderStepped;
local LocalPlayer = Players.LocalPlayer;
local Mouse = LocalPlayer:GetMouse();

local ProtectGui = protectgui or (syn and syn.protect_gui) or (function() end);

local ScreenGui = Instance.new('ScreenGui');
ScreenGui.Name = 'WinterLinoria';
ScreenGui.ResetOnSpawn = false;
ProtectGui(ScreenGui);

ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling;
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
    SearchItems = {};
    SheenGradients = {};
    ArrayListItems = {};

    -- Winter Frost Dark Glass Palette
    FontColor = Color3.fromRGB(238, 245, 255);
    SubFontColor = Color3.fromRGB(165, 180, 200);
    MainColor = Color3.fromRGB(18, 23, 34);
    BackgroundColor = Color3.fromRGB(11, 14, 22);
    AccentColor = Color3.fromRGB(110, 220, 255);
    AccentColorSecondary = Color3.fromRGB(145, 165, 255);
    OutlineColor = Color3.fromRGB(58, 74, 102);
    RiskColor = Color3.fromRGB(255, 112, 142);

    Black = Color3.fromRGB(7, 9, 14);
    Font = Enum.Font.GothamMedium;
    TitleFont = Enum.Font.GothamBold;
    FontFace = nil;
    TitleFontFace = nil;

    SnowflakesEnabled = true;
    BlurEnabled = true;
    BlurSize = 24;
    SheenEnabled = true;
    ArrayListEnabled = false;

    OpenedFrames = {};
    DependencyBoxes = {};

    Signals = {};
    ScreenGui = ScreenGui;
};

pcall(function()
    Library.FontFace = Font.new('rbxasset://fonts/families/Montserrat.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal);
    Library.TitleFontFace = Font.new('rbxasset://fonts/families/Montserrat.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal);
end);

local BlurEffect = Instance.new('BlurEffect');
BlurEffect.Name = 'WinterLinoriaBlur';
BlurEffect.Size = 0;
BlurEffect.Enabled = false;
pcall(function()
    BlurEffect.Parent = Lighting;
end);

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
        CornerRadius = UDim.new(0, Radius or 10);
        Parent = Parent;
    });
end;

function Library:AddStroke(Parent, ColorKey, Thickness, Transparency, IsHud)
    local StrokeColor = type(ColorKey) == 'string' and Library[ColorKey] or ColorKey or Library.OutlineColor;
    local Stroke = Library:Create('UIStroke', {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
        Color = StrokeColor;
        Thickness = Thickness or 1;
        Transparency = Transparency or 0.55;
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

function Library:AddGlassGradient(Parent, Rotation, IsHud)
    local Grad = Library:Create('UIGradient', {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Library:GetLighterColor(Library.MainColor, 1.15)),
            ColorSequenceKeypoint.new(0.55, Library.BackgroundColor),
            ColorSequenceKeypoint.new(1, Library:GetDarkerColor(Library.BackgroundColor, 1.15)),
        });
        Rotation = Rotation or 135;
        Parent = Parent;
    });

    Library:AddToRegistry(Grad, {
        Color = function()
            return ColorSequence.new({
                ColorSequenceKeypoint.new(0, Library:GetLighterColor(Library.MainColor, 1.15)),
                ColorSequenceKeypoint.new(0.55, Library.BackgroundColor),
                ColorSequenceKeypoint.new(1, Library:GetDarkerColor(Library.BackgroundColor, 1.15)),
            });
        end;
    }, IsHud);

    return Grad;
end;

function Library:AddGlassSheen(Parent, Radius, PhaseOffset)
    -- Crisp diagonal frosted-glass reflection beam + subtle top rim highlight
    local Sheen = Library:Create('Frame', {
        Name = 'GlassSheen';
        BackgroundColor3 = Color3.fromRGB(185, 232, 255);
        BackgroundTransparency = 0;
        BorderSizePixel = 0;
        Size = UDim2.new(1, 0, 1, 0);
        ZIndex = 1;
        Parent = Parent;
    });
    Library:AddCorner(Sheen, Radius or 14);

    local SheenGrad = Library:Create('UIGradient', {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 210, 255)),
            ColorSequenceKeypoint.new(0.45, Color3.fromRGB(235, 248, 255)),
            ColorSequenceKeypoint.new(0.55, Color3.fromRGB(160, 225, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 180, 255)),
        });
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.32, 0.99),
            NumberSequenceKeypoint.new(0.46, 0.84),
            NumberSequenceKeypoint.new(0.50, 0.75),
            NumberSequenceKeypoint.new(0.54, 0.85),
            NumberSequenceKeypoint.new(0.68, 0.99),
            NumberSequenceKeypoint.new(1, 1),
        });
        Rotation = 124;
        Offset = Vector2.new(0, 0);
        Parent = Sheen;
    });

    -- Soft top glass edge bevel highlight
    local TopRim = Library:Create('Frame', {
        BackgroundColor3 = Color3.fromRGB(235, 248, 255);
        BackgroundTransparency = 0;
        BorderSizePixel = 0;
        Position = UDim2.new(0, 10, 0, 0);
        Size = UDim2.new(1, -20, 0, 1);
        ZIndex = 2;
        Parent = Parent;
    });
    Library:Create('UIGradient', {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.35, 0.55),
            NumberSequenceKeypoint.new(0.65, 0.55),
            NumberSequenceKeypoint.new(1, 1),
        });
        Parent = TopRim;
    });

    table.insert(Library.SheenGradients, {
        Frame = Sheen;
        Gradient = SheenGrad;
        Phase = PhaseOffset or (#Library.SheenGradients * 0.7);
    });

    return Sheen;
end;

local TWEEN_FAST = TweenInfo.new(0.14, Enum.EasingStyle.Quint, Enum.EasingDirection.Out);
local TWEEN_SMOOTH = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out);
local TWEEN_EXPO = TweenInfo.new(0.32, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out);
local TWEEN_SPRING = TweenInfo.new(0.30, Enum.EasingStyle.Back, Enum.EasingDirection.Out);
local TWEEN_CLOSE = TweenInfo.new(0.18, Enum.EasingStyle.Exponential, Enum.EasingDirection.In);
local TWEEN_SLIDER = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out);

local ActiveTweens = setmetatable({}, { __mode = 'k' });

function Library:Tween(Inst, Info, Props)
    if not Inst then return nil end;
    local Prev = ActiveTweens[Inst];
    if Prev then
        Prev:Cancel();
    end;
    local Tw = TweenService:Create(Inst, Info or TWEEN_SMOOTH, Props);
    ActiveTweens[Inst] = Tw;
    Tw:Play();
    return Tw;
end;

function Library:ApplyTextStroke(Inst)
    Inst.TextStrokeTransparency = 1;
end;

function Library:ApplyFont(Inst, IsBold)
    local Face = IsBold and Library.TitleFontFace or Library.FontFace;
    if Face then
        pcall(function()
            Inst.FontFace = Face;
        end);
    else
        Inst.Font = IsBold and Library.TitleFont or Library.Font;
    end;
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

    local Result = Library:Create(_Instance, Properties);
    local IsBold = (Properties and Properties.Font == Library.TitleFont);
    Library:ApplyFont(Result, IsBold);

    return Result;
end;

function Library:MakeDraggable(Instance, Cutoff, OnDragStart)
    Instance.Active = true;

    Instance.InputBegan:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1 then
            local ObjPos = Vector2.new(
                Mouse.X - Instance.AbsolutePosition.X,
                Mouse.Y - Instance.AbsolutePosition.Y
            );

            if ObjPos.Y > (Cutoff or 42) then
                return;
            end;

            if OnDragStart then
                OnDragStart();
            end;

            local DragScale = Instance:FindFirstChild('_DragScale');
            if DragScale then
                Library:Tween(DragScale, TWEEN_SPRING, { Scale = 1.018 });
            end;

            local CurX = Instance.AbsolutePosition.X + (Instance.AbsoluteSize.X * Instance.AnchorPoint.X);
            local CurY = Instance.AbsolutePosition.Y + (Instance.AbsoluteSize.Y * Instance.AnchorPoint.Y);
            local TargetX, TargetY = CurX, CurY;

            while InputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
                local dt = RenderStepped:Wait();
                TargetX = Mouse.X - ObjPos.X + (Instance.AbsoluteSize.X * Instance.AnchorPoint.X);
                TargetY = Mouse.Y - ObjPos.Y + (Instance.AbsoluteSize.Y * Instance.AnchorPoint.Y);

                local Alpha = 1 - math.exp(-math.min(dt, 0.05) * 26);
                CurX = CurX + (TargetX - CurX) * Alpha;
                CurY = CurY + (TargetY - CurY) * Alpha;

                Instance.Position = UDim2.new(0, CurX, 0, CurY);
            end;

            -- Smooth short inertia settle on release
            if DragScale then
                Library:Tween(DragScale, TWEEN_EXPO, { Scale = 1 });
            end;
            Library:Tween(Instance, TWEEN_FAST, {
                Position = UDim2.new(0, TargetX, 0, TargetY);
            });
        end;
    end);
end;

function Library:AddToolTip(InfoStr, HoverInstance)
    local X, Y = Library:GetTextBounds(InfoStr, Library.Font, 12);
    local Tooltip = Library:Create('Frame', {
        BackgroundColor3 = Color3.new(1, 1, 1);
        BackgroundTransparency = 0.08;
        BorderSizePixel = 0;

        Size = UDim2.fromOffset(X + 18, Y + 12);
        ZIndex = 120;
        Parent = Library.ScreenGui;

        Visible = false;
    });

    Library:AddCorner(Tooltip, 8);
    Library:AddGlassGradient(Tooltip, 135);
    Library:AddStroke(Tooltip, 'OutlineColor', 1, 0.35);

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
    local HoverTweenInfo = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out);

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
    for Frame in next, Library.OpenedFrames do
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

function Library:RegisterSearchItem(Text, Instances, Groupbox)
    table.insert(Library.SearchItems, {
        Text = string.lower(tostring(Text or ''));
        Instances = Instances;
        Groupbox = Groupbox;
    });
end;

function Library:ApplySearchFilter(Query)
    local q = string.lower((Query or ''):gsub('^%s*(.-)%s*$', '%1'));
    local TouchedGroupboxes = {};
    local MatchCount = 0;

    for _, Item in next, Library.SearchItems do
        local Match = (q == '') or (string.find(Item.Text, q, 1, true) ~= nil);
        if Match and q ~= '' then
            MatchCount = MatchCount + 1;
        end;
        for _, Inst in next, Item.Instances do
            if Inst and Inst.Parent then
                Inst.Visible = Match;
            end;
        end;
        if Item.Groupbox then
            TouchedGroupboxes[Item.Groupbox] = true;
        end;
    end;

    for Groupbox in next, TouchedGroupboxes do
        if Groupbox.Resize then
            Groupbox:Resize();
        end;
    end;

    return MatchCount;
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

function Library:SetBlurEnabled(State)
    Library.BlurEnabled = not not State;
    if not Library.BlurEnabled then
        TweenService:Create(BlurEffect, TweenInfo.new(0.2), { Size = 0 }):Play();
        task.delay(0.21, function()
            if not Library.BlurEnabled and BlurEffect then
                BlurEffect.Enabled = false;
            end;
        end);
    elseif Library.IsOpen then
        BlurEffect.Enabled = true;
        TweenService:Create(BlurEffect, TweenInfo.new(0.25), { Size = Library.BlurSize or 24 }):Play();
    end;
end;

function Library:SetBlurSize(Size)
    Library.BlurSize = math.clamp(tonumber(Size) or 24, 0, 56);
    if Library.BlurEnabled and Library.IsOpen then
        Library:Tween(BlurEffect, TWEEN_SMOOTH, { Size = Library.BlurSize });
    end;
end;

function Library:SetSheenEnabled(State)
    Library.SheenEnabled = not not State;
    for _, Entry in next, Library.SheenGradients do
        if Entry.Frame and Entry.Frame.Parent then
            Entry.Frame.Visible = Library.SheenEnabled;
        end;
    end;
end;

function Library:SetArrayListVisibility(State)
    Library.ArrayListEnabled = not not State;
    if Library.ArrayListFrame then
        Library.ArrayListFrame.Visible = Library.ArrayListEnabled;
        if Library.ArrayListEnabled then
            Library:UpdateArrayList();
        end;
    end;
end;

local ArrayListPills = {};

function Library:UpdateArrayList()
    if not Library.ArrayListFrame then return end;

    local ActiveList = {};
    local ActiveSet = {};
    for Idx, Toggle in next, Toggles do
        if Toggle.Value and Toggle.DisplayName and not Toggle.NoArrayList then
            local Width = select(1, Library:GetTextBounds(Toggle.DisplayName, Library.TitleFont, 12));
            table.insert(ActiveList, { Idx = Idx; Name = Toggle.DisplayName; Width = Width });
            ActiveSet[Idx] = true;
        end;
    end;

    -- Smoothly slide out disabled pills
    for Idx, Pill in next, ArrayListPills do
        if not ActiveSet[Idx] then
            ArrayListPills[Idx] = nil;
            if Pill and Pill.Parent then
                Library:Tween(Pill, TWEEN_CLOSE, { Size = UDim2.fromOffset(0, 22) });
                task.delay(0.19, function()
                    if Pill and Pill.Parent then
                        Pill:Destroy();
                    end;
                end);
            end;
        end;
    end;

    table.sort(ActiveList, function(a, b)
        if a.Width == b.Width then
            return a.Name < b.Name;
        end;
        return a.Width > b.Width;
    end);

    for i, Entry in next, ActiveList do
        local TargetW = Entry.Width + 22;
        local Existing = ArrayListPills[Entry.Idx];
        if Existing and Existing.Parent then
            Existing.LayoutOrder = i;
        else
            local Pill = Library:Create('Frame', {
                BackgroundColor3 = Color3.new(1, 1, 1);
                BackgroundTransparency = 0.16;
                BorderSizePixel = 0;
                ClipsDescendants = true;
                LayoutOrder = i;
                Size = UDim2.fromOffset(0, 22);
                ZIndex = 100;
                Parent = Library.ArrayListFrame;
            });
            Library:AddCorner(Pill, 6);
            Library:AddGlassGradient(Pill, 135, true);
            Library:AddStroke(Pill, 'OutlineColor', 1, 0.5, true);

            local AccentBar = Library:Create('Frame', {
                AnchorPoint = Vector2.new(1, 0.5);
                BackgroundColor3 = Color3.new(1, 1, 1);
                BorderSizePixel = 0;
                Position = UDim2.new(1, -3, 0.5, 0);
                Size = UDim2.new(0, 3, 0, 13);
                ZIndex = 102;
                Parent = Pill;
            });
            Library:AddCorner(AccentBar, 2);
            Library:AddAccentGradient(AccentBar, 90, true);

            Library:CreateLabel({
                Position = UDim2.new(0, 8, 0, 0);
                Size = UDim2.new(1, -16, 1, 0);
                Font = Library.TitleFont;
                TextSize = 12;
                Text = Entry.Name;
                TextXAlignment = Enum.TextXAlignment.Left;
                ZIndex = 102;
                Parent = Pill;
            }, true);

            ArrayListPills[Entry.Idx] = Pill;
            Library:Tween(Pill, TWEEN_EXPO, { Size = UDim2.fromOffset(TargetW, 22) });
        end;
    end;
end;

function Library:Unload()
    for Idx = #Library.Signals, 1, -1 do
        local Connection = table.remove(Library.Signals, Idx);
        Connection:Disconnect();
    end;

    if BlurEffect then
        pcall(function() BlurEffect:Destroy() end);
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

        -- Sleek circular color dot swatch
        local DisplayFrame = Library:Create('Frame', {
            BackgroundColor3 = ColorPicker.Value;
            BorderSizePixel = 0;
            Size = UDim2.new(0, 14, 0, 14);
            LayoutOrder = 10;
            ZIndex = 9;
            Parent = AddonParent;
        });

        Library:AddCorner(DisplayFrame, 7);
        Library:AddStroke(DisplayFrame, Color3.new(1, 1, 1), 1, 0.45);

        local CheckerFrame = Library:Create('ImageLabel', {
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 8;
            Image = 'http://www.roblox.com/asset/?id=12977615774';
            Visible = not not Info.Transparency;
            Parent = DisplayFrame;
        });
        Library:AddCorner(CheckerFrame, 7);

        local PickerFrameOuter = Library:Create('Frame', {
            Name = 'Color';
            BackgroundColor3 = Color3.new(1, 1, 1);
            BackgroundTransparency = 0.08;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(DisplayFrame.AbsolutePosition.X, DisplayFrame.AbsolutePosition.Y + 22);
            Size = UDim2.fromOffset(228, Info.Transparency and 276 or 254);
            Visible = false;
            ZIndex = 35;
            Parent = ScreenGui;
        });

        Library:AddCorner(PickerFrameOuter, 12);
        Library:AddGlassGradient(PickerFrameOuter, 140);
        Library:AddStroke(PickerFrameOuter, 'OutlineColor', 1, 0.35);

        DisplayFrame:GetPropertyChangedSignal('AbsolutePosition'):Connect(function()
            PickerFrameOuter.Position = UDim2.fromOffset(DisplayFrame.AbsolutePosition.X, DisplayFrame.AbsolutePosition.Y + 22);
        end);

        local PickerFrameInner = Library:Create('Frame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            ClipsDescendants = true;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 36;
            Parent = PickerFrameOuter;
        });
        Library:AddCorner(PickerFrameInner, 12);

        Library:CreateLabel({
            Size = UDim2.new(1, -20, 0, 18);
            Position = UDim2.fromOffset(10, 8);
            Font = Library.TitleFont;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextSize = 12;
            Text = ColorPicker.Title;
            TextWrapped = false;
            ZIndex = 37;
            Parent = PickerFrameInner;
        });

        local SatVibMapOuter = Library:Create('Frame', {
            BackgroundColor3 = Library.BackgroundColor;
            BorderSizePixel = 0;
            Position = UDim2.new(0, 10, 0, 30);
            Size = UDim2.new(0, 186, 0, 186);
            ZIndex = 37;
            Parent = PickerFrameInner;
        });
        Library:AddCorner(SatVibMapOuter, 8);
        Library:AddStroke(SatVibMapOuter, 'OutlineColor', 1, 0.35);

        local SatVibMapInner = Library:Create('Frame', {
            BackgroundColor3 = Library.BackgroundColor;
            BorderSizePixel = 0;
            ClipsDescendants = true;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 38;
            Parent = SatVibMapOuter;
        });
        Library:AddCorner(SatVibMapInner, 8);

        local SatVibMap = Library:Create('ImageLabel', {
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 38;
            Image = 'rbxassetid://4155801252';
            Parent = SatVibMapInner;
        });

        local CursorOuter = Library:Create('Frame', {
            AnchorPoint = Vector2.new(0.5, 0.5);
            Size = UDim2.new(0, 10, 0, 10);
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            ZIndex = 39;
            Parent = SatVibMap;
        });
        Library:AddCorner(CursorOuter, 5);
        Library:AddStroke(CursorOuter, Color3.new(0, 0, 0), 1.5, 0.2);

        local HueSelectorOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            Position = UDim2.new(0, 203, 0, 30);
            Size = UDim2.new(0, 15, 0, 186);
            ZIndex = 37;
            Parent = PickerFrameInner;
        });
        Library:AddCorner(HueSelectorOuter, 7);
        Library:AddStroke(HueSelectorOuter, 'OutlineColor', 1, 0.35);

        local HueSelectorInner = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 38;
            Parent = HueSelectorOuter;
        });
        Library:AddCorner(HueSelectorInner, 7);

        local HueCursor = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            AnchorPoint = Vector2.new(0.5, 0.5);
            BorderSizePixel = 0;
            Position = UDim2.new(0.5, 0, 0, 0);
            Size = UDim2.new(1, 4, 0, 5);
            ZIndex = 39;
            Parent = HueSelectorInner;
        });
        Library:AddCorner(HueCursor, 3);
        Library:AddStroke(HueCursor, Color3.new(0, 0, 0), 1, 0.3);

        local HueBoxOuter = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = 0.25;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(10, 224);
            Size = UDim2.new(0.5, -13, 0, 22);
            ZIndex = 38;
            Parent = PickerFrameInner;
        });
        Library:AddCorner(HueBoxOuter, 6);
        Library:AddStroke(HueBoxOuter, 'OutlineColor', 1, 0.45);
        Library:AddToRegistry(HueBoxOuter, { BackgroundColor3 = 'MainColor' });

        local HueBox = Library:Create('TextBox', {
            BackgroundTransparency = 1;
            Position = UDim2.new(0, 7, 0, 0);
            Size = UDim2.new(1, -10, 1, 0);
            Font = Library.Font;
            PlaceholderColor3 = Library.SubFontColor;
            PlaceholderText = 'Hex';
            Text = '#FFFFFF';
            TextColor3 = Library.FontColor;
            TextSize = 11;
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 40;
            Parent = HueBoxOuter;
        });

        local RgbBoxOuter = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = 0.25;
            BorderSizePixel = 0;
            Position = UDim2.new(0.5, 3, 0, 224);
            Size = UDim2.new(0.5, -13, 0, 22);
            ZIndex = 38;
            Parent = PickerFrameInner;
        });
        Library:AddCorner(RgbBoxOuter, 6);
        Library:AddStroke(RgbBoxOuter, 'OutlineColor', 1, 0.45);
        Library:AddToRegistry(RgbBoxOuter, { BackgroundColor3 = 'MainColor' });

        local RgbBox = Library:Create('TextBox', {
            BackgroundTransparency = 1;
            Position = UDim2.new(0, 7, 0, 0);
            Size = UDim2.new(1, -10, 1, 0);
            Font = Library.Font;
            PlaceholderColor3 = Library.SubFontColor;
            PlaceholderText = 'RGB';
            Text = '255, 255, 255';
            TextColor3 = Library.FontColor;
            TextSize = 11;
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 40;
            Parent = RgbBoxOuter;
        });

        local TransparencyBoxOuter, TransparencyBoxInner, TransparencyCursor;

        if Info.Transparency then
            TransparencyBoxOuter = Library:Create('Frame', {
                BackgroundColor3 = Library.BackgroundColor;
                BorderSizePixel = 0;
                Position = UDim2.fromOffset(10, 252);
                Size = UDim2.new(1, -20, 0, 14);
                ZIndex = 39;
                Parent = PickerFrameInner;
            });
            Library:AddCorner(TransparencyBoxOuter, 7);
            Library:AddStroke(TransparencyBoxOuter, 'OutlineColor', 1, 0.35);

            TransparencyBoxInner = Library:Create('Frame', {
                BackgroundColor3 = ColorPicker.Value;
                BorderSizePixel = 0;
                ClipsDescendants = true;
                Size = UDim2.new(1, 0, 1, 0);
                ZIndex = 39;
                Parent = TransparencyBoxOuter;
            });
            Library:AddCorner(TransparencyBoxInner, 7);

            Library:Create('ImageLabel', {
                BackgroundTransparency = 1;
                Size = UDim2.new(1, 0, 1, 0);
                Image = 'http://www.roblox.com/asset/?id=12978095818';
                ZIndex = 40;
                Parent = TransparencyBoxInner;
            });

            TransparencyCursor = Library:Create('Frame', {
                BackgroundColor3 = Color3.new(1, 1, 1);
                AnchorPoint = Vector2.new(0.5, 0.5);
                BorderSizePixel = 0;
                Position = UDim2.new(1, 0, 0.5, 0);
                Size = UDim2.new(0, 5, 1, 2);
                ZIndex = 41;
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
                BackgroundTransparency = 0.08;
                BorderSizePixel = 0;
                ZIndex = 34;
                Visible = false;
                Parent = ScreenGui;
            });
            Library:AddCorner(ContextMenu.Container, 10);
            Library:AddGlassGradient(ContextMenu.Container, 135);
            Library:AddStroke(ContextMenu.Container, 'OutlineColor', 1, 0.35);

            ContextMenu.Inner = Library:Create('Frame', {
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Size = UDim2.fromScale(1, 1);
                ZIndex = 35;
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
                    ZIndex = 36;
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

            local PickerScale = PickerFrameOuter:FindFirstChild('_PopScale') or Library:Create('UIScale', {
                Name = '_PopScale';
                Scale = 1;
                Parent = PickerFrameOuter;
            });
            PickerScale.Scale = 0.90;
            PickerFrameOuter.Visible = true;
            Library.OpenedFrames[PickerFrameOuter] = true;
            Library:Tween(PickerScale, TWEEN_SPRING, { Scale = 1 });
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
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = 0.25;
            BorderSizePixel = 0;
            AutomaticSize = Enum.AutomaticSize.X;
            Size = UDim2.new(0, 26, 0, 17);
            LayoutOrder = 20;
            ZIndex = 9;
            Parent = AddonParent;
        });

        Library:AddCorner(PickOuter, 5);
        local PickStroke = Library:AddStroke(PickOuter, 'OutlineColor', 1, 0.45);
        Library:AddToRegistry(PickOuter, { BackgroundColor3 = 'MainColor' });

        Library:Create('UIPadding', {
            PaddingLeft = UDim.new(0, 5);
            PaddingRight = UDim.new(0, 5);
            Parent = PickOuter;
        });

        Library:OnHighlight(PickOuter, PickStroke,
            { Color = 'AccentColor', Transparency = 0.1 },
            { Color = 'OutlineColor', Transparency = 0.45 }
        );

        local DisplayLabel = Library:CreateLabel({
            AutomaticSize = Enum.AutomaticSize.X;
            Size = UDim2.new(0, 0, 1, 0);
            TextSize = 10;
            Font = Library.TitleFont;
            Text = Info.Default;
            ZIndex = 10;
            Parent = PickOuter;
        });

        local ModeSelectOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BackgroundTransparency = 0.08;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(PickOuter.AbsolutePosition.X + PickOuter.AbsoluteSize.X + 8, PickOuter.AbsolutePosition.Y);
            Size = UDim2.new(0, 74, 0, 66);
            Visible = false;
            ZIndex = 34;
            Parent = ScreenGui;
        });

        Library:AddCorner(ModeSelectOuter, 10);
        Library:AddGlassGradient(ModeSelectOuter, 135);
        Library:AddStroke(ModeSelectOuter, 'OutlineColor', 1, 0.35);

        PickOuter:GetPropertyChangedSignal('AbsolutePosition'):Connect(function()
            ModeSelectOuter.Position = UDim2.fromOffset(PickOuter.AbsolutePosition.X + PickOuter.AbsoluteSize.X + 8, PickOuter.AbsolutePosition.Y);
        end);

        local ModeSelectInner = Library:Create('Frame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 35;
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
            Size = UDim2.new(1, 0, 0, 19);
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
                ZIndex = 36;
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
                    YSize = YSize + 19;
                    if (Label.TextBounds.X > XSize) then
                        XSize = Label.TextBounds.X;
                    end;
                end;
            end;

            Library.KeybindFrame.Size = UDim2.new(0, math.max(XSize + 26, 200), 0, YSize + 38);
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

        return Library:Create('Frame', {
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
            Position = UDim2.new(0, 6, 0, 0);
            Size = UDim2.new(1, -12, 1, 0);
            TextSize = 12;
            TextColor3 = Library.SubFontColor;
            Text = Text;
            TextWrapped = DoesWrap or false;
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 6;
            Parent = Row;
        });
        Library.RegistryMap[TextLabel].Properties.TextColor3 = 'SubFontColor';

        local AddonHolder = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Position = UDim2.new(0, 0, 0, 0);
            Size = UDim2.new(1, -6, 1, 0);
            ZIndex = 7;
            Parent = Row;
        });

        if DoesWrap then
            local Y = select(2, Library:GetTextBounds(Text, Library.Font, 12, Vector2.new(172, math.huge)));
            Row.Size = UDim2.new(1, 0, 0, Y + 4);
        else
            Library:Create('UIListLayout', {
                Padding = UDim.new(0, 5);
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
                local Y = select(2, Library:GetTextBounds(NewText, Library.Font, 12, Vector2.new(172, math.huge)));
                Row.Size = UDim2.new(1, 0, 0, Y + 4);
            end;

            Groupbox:Resize();
        end;

        if (not DoesWrap) then
            setmetatable(Label, BaseAddons);
        end;

        local Blank = Groupbox:AddBlank(2);
        Library:RegisterSearchItem(Text, { Row, Blank }, Groupbox);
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

        local RowHolder = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 0, 26);
            ZIndex = 5;
            Parent = Container;
        });

        local function CreateBaseButton(BtnObj)
            local Outer = Library:Create('Frame', {
                BackgroundColor3 = Color3.fromRGB(255, 255, 255);
                BackgroundTransparency = 0.92;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 1, 0);
                ZIndex = 6;
            });

            Library:AddCorner(Outer, 7);
            local OuterStroke = Library:AddStroke(Outer, 'OutlineColor', 1, 0.55);

            local HoverOverlay = Library:Create('Frame', {
                BackgroundColor3 = Color3.new(1, 1, 1);
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 1, 0);
                ZIndex = 7;
                Parent = Outer;
            });
            Library:AddCorner(HoverOverlay, 7);
            Library:AddAccentGradient(HoverOverlay, 0);

            local Label = Library:CreateLabel({
                Size = UDim2.new(1, 0, 1, 0);
                Font = Library.Font;
                TextSize = 12;
                Text = BtnObj.Text;
                ZIndex = 8;
                Parent = HoverOverlay;
            });

            Library:OnHighlight(Outer, OuterStroke,
                { Color = 'AccentColor', Transparency = 0.2 },
                { Color = 'OutlineColor', Transparency = 0.55 }
            );

            Library:OnHighlight(Outer, HoverOverlay,
                { BackgroundTransparency = 0.84 },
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

                local BtnScale = BtnObj.Outer:FindFirstChild('_ClickScale') or Library:Create('UIScale', {
                    Name = '_ClickScale';
                    Scale = 1;
                    Parent = BtnObj.Outer;
                });
                Library:Tween(BtnScale, TWEEN_FAST, { Scale = 0.95 });
                Library:Tween(BtnObj.Inner, TWEEN_FAST, { BackgroundTransparency = 0.62 });
                task.delay(0.11, function()
                    if BtnScale and BtnScale.Parent then
                        Library:Tween(BtnScale, TWEEN_SPRING, { Scale = 1 });
                    end;
                    if BtnObj.Inner and BtnObj.Inner.Parent then
                        Library:Tween(BtnObj.Inner, TWEEN_SMOOTH, { BackgroundTransparency = 0.84 });
                    end;
                end);

                if BtnObj.DoubleClick then
                    Library:RemoveFromRegistry(BtnObj.Label);
                    Library:AddToRegistry(BtnObj.Label, { TextColor3 = 'AccentColor' });

                    BtnObj.Label.TextColor3 = Library.AccentColor;
                    BtnObj.Label.Text = 'Sure?';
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
        Button.Outer.Parent = RowHolder;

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

            self.Outer.Size = UDim2.new(0.5, -4, 1, 0);

            SubButton.Outer, SubButton.Inner, SubButton.Label = CreateBaseButton(SubButton);

            SubButton.Outer.Position = UDim2.new(0.5, 4, 0, 0);
            SubButton.Outer.Size = UDim2.new(0.5, -4, 1, 0);
            SubButton.Outer.Parent = RowHolder;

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

        local Blank = Groupbox:AddBlank(6);
        Library:RegisterSearchItem(Button.Text, { RowHolder, Blank }, Groupbox);
        Groupbox:Resize();

        return Button;
    end;

    function Funcs:AddDivider()
        local Groupbox = self;
        local Container = self.Container;

        Groupbox:AddBlank(3);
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
                NumberSequenceKeypoint.new(0, 0.9),
                NumberSequenceKeypoint.new(0.5, 0.45),
                NumberSequenceKeypoint.new(1, 0.9),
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

        Groupbox:AddBlank(5);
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

        local Holder = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 0, 44);
            ZIndex = 5;
            Parent = Container;
        });

        Library:CreateLabel({
            Position = UDim2.new(0, 6, 0, 0);
            Size = UDim2.new(1, -12, 0, 15);
            TextSize = 11;
            TextColor3 = Library.SubFontColor;
            Text = Info.Text;
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 6;
            Parent = Holder;
        });

        local TextBoxOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.fromRGB(255, 255, 255);
            BackgroundTransparency = 0.93;
            BorderSizePixel = 0;
            Position = UDim2.new(0, 0, 0, 17);
            Size = UDim2.new(1, 0, 0, 26);
            ZIndex = 6;
            Parent = Holder;
        });

        Library:AddCorner(TextBoxOuter, 7);
        local TextBoxStroke = Library:AddStroke(TextBoxOuter, 'OutlineColor', 1, 0.55);

        Library:OnHighlight(TextBoxOuter, TextBoxStroke,
            { Color = 'AccentColor', Transparency = 0.25 },
            { Color = 'OutlineColor', Transparency = 0.55 }
        );

        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, TextBoxOuter);
        end;

        local TextContainer = Library:Create('Frame', {
            BackgroundTransparency = 1;
            ClipsDescendants = true;

            Position = UDim2.new(0, 8, 0, 0);
            Size = UDim2.new(1, -16, 1, 0);

            ZIndex = 7;
            Parent = TextBoxOuter;
        });

        local Box = Library:Create('TextBox', {
            BackgroundTransparency = 1;

            Position = UDim2.fromOffset(0, 0);
            Size = UDim2.fromScale(5, 1);

            Font = Library.Font;
            PlaceholderColor3 = Library.SubFontColor;
            PlaceholderText = Info.Placeholder or 'Type...';

            Text = Info.Default or '';
            TextColor3 = Library.FontColor;
            TextSize = 12;
            TextXAlignment = Enum.TextXAlignment.Left;

            ZIndex = 8;
            Parent = TextContainer;
        });

        Box.Focused:Connect(function()
            TweenService:Create(TextBoxStroke, TweenInfo.new(0.15), { Color = Library.AccentColor, Transparency = 0.1 }):Play();
        end);

        Box.FocusLost:Connect(function()
            TweenService:Create(TextBoxStroke, TweenInfo.new(0.15), { Color = Library.OutlineColor, Transparency = 0.55 }):Play();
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

        local Blank = Groupbox:AddBlank(4);
        Library:RegisterSearchItem(Info.Text, { Holder, Blank }, Groupbox);
        Groupbox:Resize();

        Options[Idx] = Textbox;

        return Textbox;
    end;

    -- CLICKGUI STYLE MODULE TOGGLE ROW (Clean text when OFF, glowing glass pill + switch when ON!)
    function Funcs:AddToggle(Idx, Info)
        assert(Info.Text, 'AddToggle: Missing `Text` string.');

        local Toggle = {
            Value = Info.Default or false;
            Type = 'Toggle';
            DisplayName = Info.Text;
            NoArrayList = Info.NoArrayList or false;

            Callback = Info.Callback or function(Value) end;
            Addons = {};
            Risky = Info.Risky;
        };

        local Groupbox = self;
        local Container = Groupbox.Container;

        local Row = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = Toggle.Value and 0.90 or 0.74;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 0, 28);
            ZIndex = 5;
            Parent = Container;
        });
        Library:AddCorner(Row, 7);
        Library:AddToRegistry(Row, { BackgroundColor3 = 'MainColor' });
        local RowStroke = Library:AddStroke(Row, Toggle.Value and 'AccentColor' or 'OutlineColor', 1, Toggle.Value and 0.42 or 0.76);

        local ActiveBg = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BackgroundTransparency = Toggle.Value and 0.82 or 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 5;
            Parent = Row;
        });
        Library:AddCorner(ActiveBg, 7);
        Library:AddAccentGradient(ActiveBg, 0);

        -- Sleek glowing left accent bar when active
        local ActiveBar = Library:Create('Frame', {
            AnchorPoint = Vector2.new(0, 0.5);
            BackgroundColor3 = Color3.new(1, 1, 1);
            BackgroundTransparency = Toggle.Value and 0.1 or 1;
            BorderSizePixel = 0;
            Position = UDim2.new(0, 3, 0.5, 0);
            Size = Toggle.Value and UDim2.fromOffset(2, 14) or UDim2.fromOffset(2, 0);
            ZIndex = 7;
            Parent = Row;
        });
        Library:AddCorner(ActiveBar, 2);
        Library:AddAccentGradient(ActiveBar, 90);

        local ToggleLabel = Library:CreateLabel({
            Size = UDim2.new(1, -56, 1, 0);
            Position = UDim2.new(0, Toggle.Value and 11 or 9, 0, 0);
            TextSize = 12;
            Font = Toggle.Value and Library.TitleFont or Library.Font;
            TextColor3 = Toggle.Value and Library.FontColor or Library.SubFontColor;
            Text = Info.Text;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextTruncate = Enum.TextTruncate.AtEnd;
            ZIndex = 7;
            Parent = Row;
        });

        local RightHolder = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Position = UDim2.new(0, 0, 0, 0);
            Size = UDim2.new(1, -7, 1, 0);
            ZIndex = 8;
            Parent = Row;
        });

        Library:Create('UIListLayout', {
            Padding = UDim.new(0, 5);
            FillDirection = Enum.FillDirection.Horizontal;
            HorizontalAlignment = Enum.HorizontalAlignment.Right;
            VerticalAlignment = Enum.VerticalAlignment.Center;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Parent = RightHolder;
        });

        -- Always-visible sleek pill switch (frosted recessed track when OFF, icy gradient when ON)
        local SwitchTrack = Library:Create('Frame', {
            BackgroundColor3 = Library.BackgroundColor;
            BackgroundTransparency = 0.18;
            BorderSizePixel = 0;
            Size = UDim2.new(0, 26, 0, 14);
            LayoutOrder = 999;
            ZIndex = 8;
            Parent = RightHolder;
        });
        Library:AddCorner(SwitchTrack, 7);
        Library:AddToRegistry(SwitchTrack, { BackgroundColor3 = 'BackgroundColor' });
        local SwitchStroke = Library:AddStroke(SwitchTrack, Toggle.Value and 'AccentColor' or 'OutlineColor', 1, Toggle.Value and 0.2 or 0.42);

        local SwitchFill = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BackgroundTransparency = Toggle.Value and 0.06 or 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 8;
            Parent = SwitchTrack;
        });
        Library:AddCorner(SwitchFill, 7);
        Library:AddAccentGradient(SwitchFill, 0);

        local SwitchKnob = Library:Create('Frame', {
            AnchorPoint = Vector2.new(0, 0.5);
            BackgroundColor3 = Toggle.Value and Color3.fromRGB(250, 253, 255) or Color3.fromRGB(178, 196, 218);
            BackgroundTransparency = 0;
            BorderSizePixel = 0;
            Position = Toggle.Value and UDim2.new(1, -12, 0.5, 0) or UDim2.new(0, 2, 0.5, 0);
            Size = UDim2.fromOffset(10, 10);
            ZIndex = 9;
            Parent = SwitchTrack;
        });
        Library:AddCorner(SwitchKnob, 5);

        local IsHovered = false;

        function Toggle:Display()
            local Active = Toggle.Value;

            Library:Tween(Row, TWEEN_SMOOTH, {
                BackgroundTransparency = Active and 0.90 or (IsHovered and 0.56 or 0.74);
            });

            Library:Tween(ActiveBg, TWEEN_SMOOTH, {
                BackgroundTransparency = Active and 0.82 or 1;
            });

            Library:Tween(ActiveBar, TWEEN_SPRING, {
                BackgroundTransparency = Active and 0.08 or 1;
                Size = Active and UDim2.fromOffset(2, 14) or UDim2.fromOffset(2, 0);
            });

            Library:Tween(RowStroke, TWEEN_SMOOTH, {
                Color = Active and Library.AccentColor or Library.OutlineColor;
                Transparency = Active and 0.42 or (IsHovered and 0.52 or 0.76);
            });
            if Library.RegistryMap[RowStroke] then
                Library.RegistryMap[RowStroke].Properties.Color = Active and 'AccentColor' or 'OutlineColor';
            end;

            Library:Tween(SwitchFill, TWEEN_SMOOTH, {
                BackgroundTransparency = Active and 0.06 or 1;
            });

            Library:Tween(SwitchStroke, TWEEN_SMOOTH, {
                Color = Active and Library.AccentColor or Library.OutlineColor;
                Transparency = Active and 0.2 or 0.42;
            });
            if Library.RegistryMap[SwitchStroke] then
                Library.RegistryMap[SwitchStroke].Properties.Color = Active and 'AccentColor' or 'OutlineColor';
            end;

            Library:Tween(SwitchKnob, TWEEN_SPRING, {
                BackgroundColor3 = Active and Color3.fromRGB(250, 253, 255) or Color3.fromRGB(178, 196, 218);
                BackgroundTransparency = 0;
                Position = Active and UDim2.new(1, -12, 0.5, 0) or UDim2.new(0, 2, 0.5, 0);
            });

            Library:ApplyFont(ToggleLabel, Active);
            Library:Tween(ToggleLabel, TWEEN_SMOOTH, {
                Position = UDim2.new(0, (Active or IsHovered) and 11 or 9, 0, 0);
                TextColor3 = (not Toggle.Risky) and (Active and Library.FontColor or (IsHovered and Library.FontColor or Library.SubFontColor)) or Library.RiskColor;
            });
            if not Toggle.Risky and Library.RegistryMap[ToggleLabel] then
                Library.RegistryMap[ToggleLabel].Properties.TextColor3 = Active and 'FontColor' or 'SubFontColor';
            end;
        end;

        Row.MouseEnter:Connect(function()
            IsHovered = true;
            Library:Tween(ToggleLabel, TWEEN_SMOOTH, { Position = UDim2.new(0, 11, 0, 0) });
            if not Toggle.Value then
                Library:Tween(Row, TWEEN_FAST, { BackgroundTransparency = 0.56 });
                Library:Tween(RowStroke, TWEEN_FAST, { Transparency = 0.52 });
                if not Toggle.Risky then
                    Library:Tween(ToggleLabel, TWEEN_FAST, { TextColor3 = Library.FontColor });
                end;
            end;
        end);

        Row.MouseLeave:Connect(function()
            IsHovered = false;
            if not Toggle.Value then
                Library:Tween(ToggleLabel, TWEEN_SMOOTH, { Position = UDim2.new(0, 9, 0, 0) });
                Library:Tween(Row, TWEEN_SMOOTH, { BackgroundTransparency = 0.74 });
                Library:Tween(RowStroke, TWEEN_SMOOTH, { Transparency = 0.76 });
                if not Toggle.Risky then
                    Library:Tween(ToggleLabel, TWEEN_SMOOTH, { TextColor3 = Library.SubFontColor });
                end;
            end;
        end);

        function Toggle:UpdateColors()
            Toggle:Display();
        end;

        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, Row);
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
            if Groupbox._UpdateBadge then
                Groupbox._UpdateBadge();
            end;
            if Library.ArrayListEnabled then
                Library:UpdateArrayList();
            end;
        end;

        -- Expandable ClickGUI Sub-Settings Drawer (Right-Click a module row!)
        local SubDrawerHolder = nil;
        local SubDrawerOpen = false;
        local SubIndicator = nil;

        function Toggle:AddSettings()
            if SubDrawerHolder then
                return Toggle.SettingsBox;
            end;

            SubIndicator = Library:CreateLabel({
                Size = UDim2.fromOffset(10, 14);
                TextSize = 10;
                TextColor3 = Library.SubFontColor;
                Text = 'v';
                LayoutOrder = 5;
                ZIndex = 9;
                Parent = RightHolder;
            });

            SubDrawerHolder = Library:Create('Frame', {
                BackgroundColor3 = Color3.fromRGB(255, 255, 255);
                BackgroundTransparency = 0.95;
                BorderSizePixel = 0;
                ClipsDescendants = true;
                Size = UDim2.new(1, 0, 0, 0);
                Visible = false;
                ZIndex = 5;
                Parent = Container;
            });
            Library:AddCorner(SubDrawerHolder, 7);
            Library:AddStroke(SubDrawerHolder, 'OutlineColor', 1, 0.65);

            local DrawerInner = Library:Create('Frame', {
                BackgroundTransparency = 1;
                Position = UDim2.new(0, 6, 0, 5);
                Size = UDim2.new(1, -12, 1, -10);
                ZIndex = 5;
                Parent = SubDrawerHolder;
            });

            local DrawerLayout = Library:Create('UIListLayout', {
                FillDirection = Enum.FillDirection.Vertical;
                SortOrder = Enum.SortOrder.LayoutOrder;
                Parent = DrawerInner;
            });

            local SettingsBox = {
                Container = DrawerInner;
            };

            function SettingsBox:Resize()
                if SubDrawerOpen then
                    local TargetH = DrawerLayout.AbsoluteContentSize.Y + 10;
                    Library:Tween(SubDrawerHolder, TWEEN_EXPO, { Size = UDim2.new(1, 0, 0, TargetH) });
                    task.delay(0.05, function() Groupbox:Resize() end);
                    task.delay(0.28, function() Groupbox:Resize() end);
                else
                    Library:Tween(SubDrawerHolder, TWEEN_CLOSE, { Size = UDim2.new(1, 0, 0, 0) });
                end;
                Groupbox:Resize();
            end;

            DrawerLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
                if SubDrawerOpen then
                    SettingsBox:Resize();
                end;
            end);

            setmetatable(SettingsBox, BaseGroupbox);
            Toggle.SettingsBox = SettingsBox;
            return SettingsBox;
        end;

        local LastToggleTick = 0;
        local function OnToggleClick(Input)
            if Library:MouseIsOverOpenedFrame() then return end;
            if (tick() - LastToggleTick) < 0.05 then return end;

            -- Ignore clicks that landed on ColorPicker / KeyPicker addons
            for _, Child in next, RightHolder:GetChildren() do
                if Child:IsA('Frame') and Child ~= SwitchTrack and Library:IsMouseOverFrame(Child) then
                    return;
                end;
            end;

            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                LastToggleTick = tick();
                Toggle:SetValue(not Toggle.Value);
                Library:AttemptSave();
            elseif Input.UserInputType == Enum.UserInputType.MouseButton2 and SubDrawerHolder then
                LastToggleTick = tick();
                SubDrawerOpen = not SubDrawerOpen;
                if SubIndicator then
                    Library:Tween(SubIndicator, TWEEN_SPRING, { Rotation = SubDrawerOpen and 180 or 0 });
                end;

                if SubDrawerOpen then
                    SubDrawerHolder.Visible = true;
                    Toggle.SettingsBox:Resize();
                else
                    Library:Tween(SubDrawerHolder, TWEEN_CLOSE, { Size = UDim2.new(1, 0, 0, 0) });
                    task.delay(0.19, function()
                        if not SubDrawerOpen and SubDrawerHolder and SubDrawerHolder.Parent then
                            SubDrawerHolder.Visible = false;
                            Groupbox:Resize();
                        end;
                    end);
                end;
            end;
        end;

        Row.InputBegan:Connect(OnToggleClick);
        SwitchTrack.InputBegan:Connect(OnToggleClick);
        SwitchKnob.InputBegan:Connect(OnToggleClick);

        if Toggle.Risky then
            Library:RemoveFromRegistry(ToggleLabel);
            ToggleLabel.TextColor3 = Library.RiskColor;
            Library:AddToRegistry(ToggleLabel, { TextColor3 = 'RiskColor' });
        end;

        Toggle:Display();
        local Blank = Groupbox:AddBlank(Info.BlankSize or 5);
        Library:RegisterSearchItem(Info.Text, { Row, Blank }, Groupbox);
        Groupbox:Resize();

        Toggle.TextLabel = ToggleLabel;
        Toggle.AddonParent = RightHolder;
        Toggle.Container = Container;
        setmetatable(Toggle, BaseAddons);

        Toggles[Idx] = Toggle;

        if Groupbox._RegisterToggle then
            Groupbox._RegisterToggle(Toggle);
        end;

        Library:UpdateDependencyBoxes();

        return Toggle;
    end;

    -- COMPACT GLASS SLIDER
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
            MaxSize = 180;
            Type = 'Slider';
            Callback = Info.Callback or function(Value) end;
        };

        local Groupbox = self;
        local Container = Groupbox.Container;

        local Holder = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 0, 34);
            ZIndex = 5;
            Parent = Container;
        });

        if not Info.Compact then
            Library:CreateLabel({
                Position = UDim2.new(0, 6, 0, 0);
                Size = UDim2.new(1, -52, 0, 16);
                TextSize = 11;
                TextColor3 = Library.SubFontColor;
                Text = Info.Text;
                TextXAlignment = Enum.TextXAlignment.Left;
                TextTruncate = Enum.TextTruncate.AtEnd;
                ZIndex = 6;
                Parent = Holder;
            });
        end;

        local DisplayLabel = Library:CreateLabel({
            Position = UDim2.new(0, 0, 0, 0);
            Size = UDim2.new(1, -6, 0, 16);
            Font = Library.TitleFont;
            TextSize = 11;
            TextColor3 = Library.AccentColor;
            TextXAlignment = Enum.TextXAlignment.Right;
            Text = '0';
            ZIndex = 6;
            Parent = Holder;
        });
        Library.RegistryMap[DisplayLabel].Properties.TextColor3 = 'AccentColor';

        local SliderHitbox = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Position = UDim2.new(0, 6, 0, 18);
            Size = UDim2.new(1, -12, 0, 14);
            ZIndex = 6;
            Parent = Holder;
        });

        local SliderTrack = Library:Create('Frame', {
            AnchorPoint = Vector2.new(0, 0.5);
            BackgroundColor3 = Color3.fromRGB(255, 255, 255);
            BackgroundTransparency = 0.88;
            BorderSizePixel = 0;
            Position = UDim2.new(0, 0, 0.5, 0);
            Size = UDim2.new(1, 0, 0, 4);
            ZIndex = 6;
            Parent = SliderHitbox;
        });
        Library:AddCorner(SliderTrack, 2);

        local Fill = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            Size = UDim2.new(0, 0, 1, 0);
            ZIndex = 7;
            Parent = SliderTrack;
        });
        Library:AddCorner(Fill, 2);
        Library:AddAccentGradient(Fill, 0);

        local Thumb = Library:Create('Frame', {
            AnchorPoint = Vector2.new(0.5, 0.5);
            BackgroundColor3 = Color3.fromRGB(246, 252, 255);
            BorderSizePixel = 0;
            Position = UDim2.new(1, 0, 0.5, 0);
            Size = UDim2.fromOffset(10, 10);
            ZIndex = 8;
            Parent = Fill;
        });
        Library:AddCorner(Thumb, 5);
        Library:AddStroke(Thumb, 'AccentColor', 1.5, 0.15);

        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, Holder);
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
                DisplayLabel.Text = string.format('%s/%s', Slider.Value .. Suffix, Slider.Max .. Suffix);
            end;

            local Percent = math.clamp((Slider.Value - Slider.Min) / (Slider.Max - Slider.Min), 0, 1);
            Library:Tween(Fill, TWEEN_SLIDER, { Size = UDim2.new(Percent, 0, 1, 0) });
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

        local Dragging = false;

        local function UpdateFromMouseX(MouseX)
            local TrackWidth = SliderTrack.AbsoluteSize.X > 0 and SliderTrack.AbsoluteSize.X or Slider.MaxSize;
            local nX = math.clamp(MouseX - SliderTrack.AbsolutePosition.X, 0, TrackWidth);

            local nValue = Slider:GetValueFromXOffset(nX);
            local OldValue = Slider.Value;
            Slider.Value = nValue;

            Slider:Display();

            if nValue ~= OldValue then
                Library:SafeCallback(Slider.Callback, Slider.Value);
                Library:SafeCallback(Slider.Changed, Slider.Value);
            end;
        end;

        local function StartDrag(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 and not Library:MouseIsOverOpenedFrame() then
                Dragging = true;
                Library:Tween(Thumb, TWEEN_FAST, { Size = UDim2.fromOffset(13, 13) });
                UpdateFromMouseX(Input.Position.X);
            end;
        end;

        SliderHitbox.InputBegan:Connect(StartDrag);
        SliderTrack.InputBegan:Connect(StartDrag);
        Fill.InputBegan:Connect(StartDrag);
        Thumb.InputBegan:Connect(StartDrag);

        Library:GiveSignal(InputService.InputChanged:Connect(function(Input)
            if Dragging and Input.UserInputType == Enum.UserInputType.MouseMovement then
                UpdateFromMouseX(Input.Position.X);
            end;
        end));

        Library:GiveSignal(InputService.InputEnded:Connect(function(Input)
            if Dragging and Input.UserInputType == Enum.UserInputType.MouseButton1 then
                Dragging = false;
                Library:Tween(Thumb, TWEEN_FAST, { Size = UDim2.fromOffset(10, 10) });
                Library:AttemptSave();
            end;
        end));

        Slider:Display();
        local Blank = Groupbox:AddBlank(Info.BlankSize or 4);
        Library:RegisterSearchItem(Info.Text, { Holder, Blank }, Groupbox);
        Groupbox:Resize();

        Options[Idx] = Slider;

        return Slider;
    end;

    -- COMPACT FLOATING GLASS DROPDOWN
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

        local Holder = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 0, Info.Compact and 26 or 44);
            ZIndex = 5;
            Parent = Container;
        });

        if not Info.Compact then
            Library:CreateLabel({
                Position = UDim2.new(0, 6, 0, 0);
                Size = UDim2.new(1, -12, 0, 15);
                TextSize = 11;
                TextColor3 = Library.SubFontColor;
                Text = Info.Text;
                TextXAlignment = Enum.TextXAlignment.Left;
                ZIndex = 6;
                Parent = Holder;
            });
        end;

        local DropdownOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.fromRGB(255, 255, 255);
            BackgroundTransparency = 0.93;
            BorderSizePixel = 0;
            Position = UDim2.new(0, 0, 0, Info.Compact and 0 or 17);
            Size = UDim2.new(1, 0, 0, 26);
            ZIndex = 6;
            Parent = Holder;
        });

        Library:AddCorner(DropdownOuter, 7);
        local DropdownStroke = Library:AddStroke(DropdownOuter, 'OutlineColor', 1, 0.55);

        local DropdownArrow = Library:Create('ImageLabel', {
            AnchorPoint = Vector2.new(0, 0.5);
            BackgroundTransparency = 1;
            Position = UDim2.new(1, -18, 0.5, 0);
            Size = UDim2.new(0, 10, 0, 10);
            Image = 'http://www.roblox.com/asset/?id=6282522798';
            ImageColor3 = Library.SubFontColor;
            ZIndex = 8;
            Parent = DropdownOuter;
        });
        Library:AddToRegistry(DropdownArrow, { ImageColor3 = 'SubFontColor' });

        local ItemList = Library:CreateLabel({
            Position = UDim2.new(0, 8, 0, 0);
            Size = UDim2.new(1, -28, 1, 0);
            TextSize = 12;
            Text = '--';
            TextXAlignment = Enum.TextXAlignment.Left;
            TextTruncate = Enum.TextTruncate.AtEnd;
            ZIndex = 7;
            Parent = DropdownOuter;
        });

        Library:OnHighlight(DropdownOuter, DropdownStroke,
            { Color = 'AccentColor', Transparency = 0.25 },
            { Color = 'OutlineColor', Transparency = 0.55 }
        );

        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, DropdownOuter);
        end;

        local MAX_DROPDOWN_ITEMS = 7;

        local ListOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BackgroundTransparency = 0.06;
            BorderSizePixel = 0;
            ZIndex = 30;
            Visible = false;
            Parent = ScreenGui;
        });

        Library:AddCorner(ListOuter, 10);
        Library:AddGlassGradient(ListOuter, 140);
        Library:AddStroke(ListOuter, 'OutlineColor', 1, 0.35);

        local function RecalculateListPosition()
            ListOuter.Position = UDim2.fromOffset(DropdownOuter.AbsolutePosition.X, DropdownOuter.AbsolutePosition.Y + DropdownOuter.Size.Y.Offset + 5);
        end;

        local TargetListHeight = MAX_DROPDOWN_ITEMS * 24 + 10;

        local function RecalculateListSize(YSize)
            TargetListHeight = YSize or (MAX_DROPDOWN_ITEMS * 24 + 10);
            if ListOuter.Visible then
                ListOuter.Size = UDim2.fromOffset(DropdownOuter.AbsoluteSize.X, TargetListHeight);
            end;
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
            Position = UDim2.fromOffset(4, 4);
            Size = UDim2.new(1, -8, 1, -8);
            ZIndex = 31;
            Parent = ListOuter;

            TopImage = 'rbxasset://textures/ui/Scroll/scroll-middle.png';
            BottomImage = 'rbxasset://textures/ui/Scroll/scroll-middle.png';

            ScrollBarThickness = 2;
            ScrollBarImageColor3 = Library.AccentColor;
        });

        Library:AddToRegistry(Scrolling, {
            ScrollBarImageColor3 = 'AccentColor';
        });

        Library:Create('UIListLayout', {
            Padding = UDim.new(0, 2);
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
                    BackgroundColor3 = Color3.new(1, 1, 1);
                    BackgroundTransparency = 1;
                    BorderSizePixel = 0;
                    Size = UDim2.new(1, -2, 0, 22);
                    ZIndex = 33;
                    Active = true;
                    Parent = Scrolling;
                });
                Library:AddCorner(Button, 6);

                local ButtonLabel = Library:CreateLabel({
                    Active = false;
                    Size = UDim2.new(1, -14, 1, 0);
                    Position = UDim2.new(0, 8, 0, 0);
                    TextSize = 12;
                    Text = Value;
                    TextXAlignment = Enum.TextXAlignment.Left;
                    ZIndex = 35;
                    Parent = Button;
                });

                Library:OnHighlight(Button, Button,
                    { BackgroundTransparency = 0.9 },
                    { BackgroundTransparency = 1 }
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

                    ButtonLabel.Font = Selected and Library.TitleFont or Library.Font;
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

            Scrolling.CanvasSize = UDim2.fromOffset(0, (Count * 24) + 2);

            local Y = math.clamp(Count * 24, 0, MAX_DROPDOWN_ITEMS * 24) + 10;
            RecalculateListSize(Y);
        end;

        function Dropdown:SetValues(NewValues)
            if NewValues then
                Dropdown.Values = NewValues;
            end;

            Dropdown:BuildDropdownList();
        end;

        function Dropdown:OpenDropdown()
            ListOuter.ClipsDescendants = true;
            ListOuter.Size = UDim2.fromOffset(DropdownOuter.AbsoluteSize.X, 0);
            ListOuter.Visible = true;
            Library.OpenedFrames[ListOuter] = true;
            Library:Tween(ListOuter, TWEEN_EXPO, { Size = UDim2.fromOffset(DropdownOuter.AbsoluteSize.X, TargetListHeight) });
            Library:Tween(DropdownArrow, TWEEN_SPRING, { Rotation = 180 });
        end;

        function Dropdown:CloseDropdown()
            if not ListOuter.Visible then return end;
            Library.OpenedFrames[ListOuter] = nil;
            Library:Tween(DropdownArrow, TWEEN_SMOOTH, { Rotation = 0 });
            Library:Tween(ListOuter, TWEEN_CLOSE, { Size = UDim2.fromOffset(DropdownOuter.AbsoluteSize.X, 0) });
            task.delay(0.19, function()
                if not Library.OpenedFrames[ListOuter] and ListOuter and ListOuter.Parent then
                    ListOuter.Visible = false;
                end;
            end);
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
                    or Mouse.Y < (AbsPos.Y - 32) or Mouse.Y > AbsPos.Y + AbsSize.Y then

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

        local Blank = Groupbox:AddBlank(Info.BlankSize or 4);
        Library:RegisterSearchItem(Info.Text or Idx, { Holder, Blank }, Groupbox);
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

-- < Floating HUD: Top-Center Glass Watermark Pill, Bottom-Right Toasts, Keybinds Card >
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

    -- Top-Center Sleek Glass Watermark Pill (just like reference screenshot!)
    local WatermarkOuter = Library:Create('Frame', {
        AnchorPoint = Vector2.new(0.5, 0);
        BackgroundColor3 = Color3.new(1, 1, 1);
        BackgroundTransparency = 0.14;
        BorderSizePixel = 0;
        ClipsDescendants = true;
        Position = UDim2.new(0.5, 0, 0, 14);
        Size = UDim2.new(0, 260, 0, 30);
        ZIndex = 200;
        Visible = false;
        Parent = ScreenGui;
    });

    Library:AddCorner(WatermarkOuter, 12);
    Library:AddGlassGradient(WatermarkOuter, 135, true);
    Library:AddGlassSheen(WatermarkOuter, 12, 0);
    Library:AddStroke(WatermarkOuter, 'OutlineColor', 1, 0.4, true);

    -- Active Modules ArrayList HUD (Top-Right Waterfall)
    local ArrayListFrame = Library:Create('Frame', {
        Name = 'ArrayListHUD';
        AnchorPoint = Vector2.new(1, 0);
        BackgroundTransparency = 1;
        Position = UDim2.new(1, -16, 0, 14);
        Size = UDim2.new(0, 220, 0, 400);
        Visible = Library.ArrayListEnabled;
        ZIndex = 100;
        Parent = ScreenGui;
    });

    Library:Create('UIListLayout', {
        Padding = UDim.new(0, 4);
        FillDirection = Enum.FillDirection.Vertical;
        HorizontalAlignment = Enum.HorizontalAlignment.Right;
        SortOrder = Enum.SortOrder.LayoutOrder;
        Parent = ArrayListFrame;
    });

    Library.ArrayListFrame = ArrayListFrame;

    local WatermarkDot = Library:Create('Frame', {
        AnchorPoint = Vector2.new(0, 0.5);
        BackgroundColor3 = Color3.new(1, 1, 1);
        BorderSizePixel = 0;
        Position = UDim2.new(0, 12, 0.5, 0);
        Size = UDim2.fromOffset(7, 7);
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
        BackgroundTransparency = 0.14;
        BorderSizePixel = 0;
        ClipsDescendants = true;
        Position = UDim2.new(0, 18, 0.5, 0);
        Size = UDim2.new(0, 200, 0, 38);
        Visible = false;
        ZIndex = 100;
        Parent = ScreenGui;
    });

    Library:AddCorner(KeybindOuter, 12);
    Library:AddGlassGradient(KeybindOuter, 145, true);
    Library:AddStroke(KeybindOuter, 'OutlineColor', 1, 0.45, true);

    Library:CreateLabel({
        Size = UDim2.new(1, -24, 0, 24);
        Position = UDim2.fromOffset(12, 6);
        Font = Library.TitleFont;
        TextSize = 12;
        TextXAlignment = Enum.TextXAlignment.Left;
        Text = 'Keybinds';
        ZIndex = 104;
        Parent = KeybindOuter;
    }, true);

    local KeybindContainer = Library:Create('Frame', {
        BackgroundTransparency = 1;
        Size = UDim2.new(1, 0, 1, -32);
        Position = UDim2.new(0, 0, 0, 32);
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
    local XSize, YSize = Library:GetTextBounds(Text, Library.Font, 12);
    local CardWidth = math.max(XSize + 34, 175);
    local CardHeight = math.max(YSize + 20, 36);

    local NotifyOuter = Library:Create('Frame', {
        BackgroundColor3 = Color3.new(1, 1, 1);
        BackgroundTransparency = 0.12;
        BorderSizePixel = 0;
        Size = UDim2.new(0, 0, 0, CardHeight);
        ClipsDescendants = true;
        ZIndex = 100;
        Parent = Library.NotificationArea;
    });

    Library:AddCorner(NotifyOuter, 10);
    Library:AddGlassGradient(NotifyOuter, 140, true);
    Library:AddStroke(NotifyOuter, 'OutlineColor', 1, 0.4, true);

    Library:CreateLabel({
        Position = UDim2.new(0, 14, 0, -1);
        Size = UDim2.new(1, -24, 1, -4);
        Text = Text;
        TextXAlignment = Enum.TextXAlignment.Left;
        TextSize = 12;
        ZIndex = 103;
        Parent = NotifyOuter;
    }, true);

    local ProgressBar = Library:Create('Frame', {
        AnchorPoint = Vector2.new(0, 1);
        BackgroundColor3 = Color3.new(1, 1, 1);
        BorderSizePixel = 0;
        Position = UDim2.new(0, 0, 1, 0);
        Size = UDim2.new(1, 0, 0, 2);
        ZIndex = 104;
        Parent = NotifyOuter;
    });
    Library:AddAccentGradient(ProgressBar, 0, true);

    TweenService:Create(NotifyOuter, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, CardWidth, 0, CardHeight);
    }):Play();

    TweenService:Create(ProgressBar, TweenInfo.new(Duration, Enum.EasingStyle.Linear), {
        Size = UDim2.new(0, 0, 0, 2);
    }):Play();

    task.spawn(function()
        task.wait(Duration);

        TweenService:Create(NotifyOuter, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
            Size = UDim2.new(0, 0, 0, CardHeight);
        }):Play();

        task.wait(0.27);

        NotifyOuter:Destroy();
    end);
end;

-- < MULTI-PANEL FLOATING GLASS CLICKGUI WINDOW >
function Library:CreateWindow(...)
    local Arguments = { ... };
    local Config = {};

    if type(...) == 'table' then
        Config = ...;
    else
        Config.Title = Arguments[1];
        Config.AutoShow = Arguments[2] or false;
    end;

    if type(Config.Title) ~= 'string' then Config.Title = 'WinterUI' end;
    if type(Config.PanelWidth) ~= 'number' then Config.PanelWidth = 198 end;
    if type(Config.PanelHeight) ~= 'number' then Config.PanelHeight = 430 end;
    if type(Config.PanelGap) ~= 'number' then Config.PanelGap = 12 end;
    if Config.Snowflakes ~= nil then Library.SnowflakesEnabled = not not Config.Snowflakes end;

    local Window = {
        Tabs = {};
        PanelList = {};
    };

    -- Full-screen overlay container for panels + search bar + ambient snow
    local RootOverlay = Library:Create('Frame', {
        Name = 'ClickGUIRoot';
        BackgroundTransparency = 1;
        Size = UDim2.fromScale(1, 1);
        Visible = false;
        ZIndex = 1;
        Parent = ScreenGui;
    });

    -- Seamless full-screen frosted dark vignette (extends past topbar inset without breaking Mouse.Y!)
    local Backdrop = Library:Create('Frame', {
        BackgroundColor3 = Color3.fromRGB(5, 9, 18);
        BackgroundTransparency = 0.78;
        BorderSizePixel = 0;
        Position = UDim2.new(0, 0, 0, -64);
        Size = UDim2.new(1, 0, 1, 128);
        ZIndex = 1;
        Parent = RootOverlay;
    });

    -- Ambient Falling Snowflakes across the ClickGUI
    local SnowContainer = Library:Create('Frame', {
        Name = 'SnowContainer';
        BackgroundTransparency = 1;
        ClipsDescendants = true;
        Size = UDim2.fromScale(1, 1);
        Visible = Library.SnowflakesEnabled;
        ZIndex = 2;
        Parent = RootOverlay;
    });
    Library.SnowContainer = SnowContainer;

    local Snowflakes = {};
    local MathSin = math.sin;
    local MathRandom = math.random;
    local FromScale = UDim2.fromScale;
    local Vec2New = Vector2.new;

    for _ = 1, 22 do
        local Size = MathRandom(2, 4);
        local Flake = Library:Create('Frame', {
            Name = 'Snowflake';
            BackgroundColor3 = Color3.fromRGB(220, 240, 255);
            BackgroundTransparency = MathRandom(58, 84) / 100;
            BorderSizePixel = 0;
            Size = UDim2.fromOffset(Size, Size);
            Position = FromScale(MathRandom(), MathRandom());
            ZIndex = 2;
            Parent = SnowContainer;
        });
        Library:AddCorner(Flake, Size);

        table.insert(Snowflakes, {
            Frame = Flake;
            X = MathRandom();
            Y = MathRandom();
            Speed = MathRandom(14, 32) / 1000;
            DriftPhase = MathRandom() * math.pi * 2;
            DriftAmp = MathRandom(6, 15) / 1000;
        });
    end;

    local SnowTime = 0;
    local SheenAccum = 0;
    Library:GiveSignal(RenderStepped:Connect(function(Delta)
        local MenuOpen = RootOverlay.Visible;
        local WatermarkVisible = Library.Watermark and Library.Watermark.Visible;
        if not MenuOpen and not WatermarkVisible then
            return;
        end;

        SnowTime = SnowTime + Delta;

        -- Optimized Falling Snowflakes (only when menu is open)
        if MenuOpen and Library.SnowflakesEnabled then
            local t = SnowTime * 1.1;
            for i = 1, #Snowflakes do
                local Flake = Snowflakes[i];
                local ny = Flake.Y + (Flake.Speed * Delta);
                if ny > 1.02 then
                    ny = -0.02;
                    Flake.X = MathRandom();
                end;
                Flake.Y = ny;
                Flake.Frame.Position = FromScale(Flake.X + MathSin(t + Flake.DriftPhase) * Flake.DriftAmp, ny);
            end;
        end;

        -- Smoothly gliding 30Hz Glass Sheen across panels & watermark
        if Library.SheenEnabled then
            SheenAccum = SheenAccum + Delta;
            if SheenAccum >= (1 / 30) then
                SheenAccum = 0;
                local st = SnowTime * 0.95;
                for i = 1, #Library.SheenGradients do
                    local Entry = Library.SheenGradients[i];
                    local Grad = Entry.Gradient;
                    if Grad and Grad.Parent then
                        local Shift = MathSin(st + Entry.Phase) * 0.72;
                        Grad.Offset = Vec2New(Shift, Shift * 0.55);
                    end;
                end;
            end;
        end;
    end));

    -- Scale wrapper for buttery open/close pop animation
    local PanelsStage = Library:Create('Frame', {
        AnchorPoint = Vector2.new(0.5, 0.5);
        BackgroundTransparency = 1;
        Position = UDim2.fromScale(0.5, 0.5);
        Size = UDim2.fromScale(1, 1);
        ZIndex = 3;
        Parent = RootOverlay;
    });

    local StageScale = Library:Create('UIScale', {
        Scale = 1;
        Parent = PanelsStage;
    });

    -- Bottom-Center Floating Glass Search Bar (smooth focus expand + match badge!)
    local SearchOuter = Library:Create('Frame', {
        AnchorPoint = Vector2.new(0.5, 0);
        BackgroundColor3 = Color3.new(1, 1, 1);
        BackgroundTransparency = 0.12;
        BorderSizePixel = 0;
        ClipsDescendants = true;
        Position = UDim2.new(0.5, 0, 0.5, (Config.PanelHeight / 2) + 22);
        Size = UDim2.fromOffset(248, 34);
        ZIndex = 10;
        Parent = PanelsStage;
    });
    Library:AddCorner(SearchOuter, 11);
    Library:AddGlassGradient(SearchOuter, 135);
    Library:AddGlassSheen(SearchOuter, 11, 2.5);
    local SearchStroke = Library:AddStroke(SearchOuter, 'OutlineColor', 1, 0.42);

    Library:CreateLabel({
        Position = UDim2.new(0, 12, 0, 0);
        Size = UDim2.new(0, 16, 1, 0);
        Font = Library.TitleFont;
        TextSize = 12;
        TextColor3 = Library.SubFontColor;
        Text = 'Q';
        ZIndex = 12;
        Parent = SearchOuter;
    });

    local SearchBox = Library:Create('TextBox', {
        BackgroundTransparency = 1;
        Position = UDim2.new(0, 32, 0, 0);
        Size = UDim2.new(1, -80, 1, 0);
        Font = Library.Font;
        PlaceholderColor3 = Library.SubFontColor;
        PlaceholderText = 'Search modules...';
        Text = '';
        TextColor3 = Library.FontColor;
        TextSize = 12;
        TextXAlignment = Enum.TextXAlignment.Left;
        ClearTextOnFocus = false;
        ZIndex = 12;
        Parent = SearchOuter;
    });
    Library:AddToRegistry(SearchBox, { TextColor3 = 'FontColor' });
    Library:ApplyFont(SearchBox, false);

    local SearchCountLabel = Library:CreateLabel({
        Position = UDim2.new(1, -50, 0, 0);
        Size = UDim2.new(0, 26, 1, 0);
        Font = Library.TitleFont;
        TextSize = 11;
        TextColor3 = Library.AccentColor;
        Text = '';
        TextXAlignment = Enum.TextXAlignment.Right;
        Visible = false;
        ZIndex = 12;
        Parent = SearchOuter;
    });
    Library.RegistryMap[SearchCountLabel].Properties.TextColor3 = 'AccentColor';

    local ClearBtn = Library:CreateLabel({
        Position = UDim2.new(1, -22, 0, 0);
        Size = UDim2.new(0, 16, 1, 0);
        Font = Library.TitleFont;
        TextSize = 13;
        TextColor3 = Library.SubFontColor;
        Text = 'x';
        Visible = false;
        ZIndex = 12;
        Parent = SearchOuter;
    });

    ClearBtn.InputBegan:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1 then
            SearchBox.Text = '';
        end;
    end);

    SearchBox.Focused:Connect(function()
        Library:Tween(SearchStroke, TWEEN_FAST, { Color = Library.AccentColor, Transparency = 0.1 });
        Library:Tween(SearchOuter, TWEEN_EXPO, { Size = UDim2.fromOffset(286, 34) });
    end);

    SearchBox.FocusLost:Connect(function()
        Library:Tween(SearchStroke, TWEEN_SMOOTH, { Color = Library.OutlineColor, Transparency = 0.42 });
        if SearchBox.Text == '' then
            Library:Tween(SearchOuter, TWEEN_EXPO, { Size = UDim2.fromOffset(248, 34) });
        end;
    end);

    SearchBox:GetPropertyChangedSignal('Text'):Connect(function()
        local Matches = Library:ApplySearchFilter(SearchBox.Text);
        local HasQuery = SearchBox.Text ~= '';
        ClearBtn.Visible = HasQuery;
        SearchCountLabel.Visible = HasQuery;
        SearchCountLabel.Text = tostring(Matches);
    end);

    local function LayoutPanels(Animated)
        local Count = #Window.PanelList;
        if Count == 0 then return end;

        local TotalWidth = (Count * Config.PanelWidth) + ((Count - 1) * Config.PanelGap);
        local StartX = -TotalWidth / 2;

        for i, PanelData in next, Window.PanelList do
            if not PanelData.Dragged then
                local XOffset = StartX + (i - 1) * (Config.PanelWidth + Config.PanelGap);
                local TargetPos = UDim2.new(0.5, XOffset, 0.5, -Config.PanelHeight / 2);
                if Animated then
                    TweenService:Create(PanelData.Frame, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = TargetPos }):Play();
                else
                    PanelData.Frame.Position = TargetPos;
                end;
            end;
        end;
    end;

    function Library:ResetPanels()
        for _, PanelData in next, Window.PanelList do
            PanelData.Dragged = false;
            if PanelData.Collapsed then
                PanelData.Collapsed = false;
                TweenService:Create(PanelData.Frame, TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                    Size = UDim2.fromOffset(Config.PanelWidth, Config.PanelHeight);
                }):Play();
            end;
        end;
        LayoutPanels(true);
    end;

    function Window:SetWindowTitle(Title)
        Config.Title = Title;
    end;

    local CategoryGlyphs = {
        ['Combat'] = '+';
        ['Movement'] = '>>';
        ['Render'] = '*';
        ['Visuals'] = '*';
        ['Player'] = '@';
        ['Utilities'] = '#';
        ['Misc'] = '#';
        ['UI Settings'] = '=';
    };

    local TopPanelZ = 10;

    -- Each Tab becomes its own floating frosted-glass vertical panel!
    function Window:AddTab(Name)
        local Tab = {
            Groupboxes = {};
            Tabboxes = {};
        };

        TopPanelZ = TopPanelZ + 1;
        local Panel = Library:Create('Frame', {
            Name = 'Panel_' .. Name;
            BackgroundColor3 = Color3.new(1, 1, 1);
            BackgroundTransparency = 0.06;
            BorderSizePixel = 0;
            ClipsDescendants = true;
            Size = UDim2.fromOffset(Config.PanelWidth, Config.PanelHeight);
            ZIndex = TopPanelZ;
            Parent = PanelsStage;
        });

        Library:AddCorner(Panel, 14);
        Library:AddGlassGradient(Panel, 145);
        Library:AddGlassSheen(Panel, 14, #Window.PanelList * 0.85);
        local PanelStroke = Library:AddStroke(Panel, 'OutlineColor', 1, 0.42);
        local PanelScale = Library:Create('UIScale', {
            Name = '_DragScale';
            Scale = 1;
            Parent = Panel;
        });

        Library:OnHighlight(Panel, PanelStroke,
            { Color = 'AccentColor', Transparency = 0.2 },
            { Color = 'OutlineColor', Transparency = 0.42 }
        );

        local PanelData = {
            Frame = Panel;
            Scale = PanelScale;
            Dragged = false;
            Collapsed = false;
        };
        table.insert(Window.PanelList, PanelData);
        LayoutPanels();

        Library:MakeDraggable(Panel, 40, function()
            PanelData.Dragged = true;
            TopPanelZ = TopPanelZ + 1;
            Panel.ZIndex = TopPanelZ;
        end);

        Panel.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                TopPanelZ = TopPanelZ + 1;
                Panel.ZIndex = TopPanelZ;
            end;
        end);

        -- Panel Header (Right-click to smoothly roll up / unroll!)
        local Header = Library:Create('Frame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 0, 40);
            ZIndex = 6;
            Parent = Panel;
        });

        Header.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton2 then
                PanelData.Collapsed = not PanelData.Collapsed;
                local TargetHeight = PanelData.Collapsed and 40 or Config.PanelHeight;
                Library:Tween(Panel, TWEEN_EXPO, {
                    Size = UDim2.fromOffset(Config.PanelWidth, TargetHeight);
                });
            end;
        end);

        Library:CreateLabel({
            Position = UDim2.new(0, 14, 0, 0);
            Size = UDim2.new(1, -68, 1, 0);
            Font = Library.TitleFont;
            TextSize = 14;
            Text = Name;
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 7;
            Parent = Header;
        });

        -- Live active module counter pill in panel header
        local PanelToggles = {};
        local CountBadge = Library:Create('Frame', {
            AnchorPoint = Vector2.new(1, 0.5);
            BackgroundColor3 = Color3.new(1, 1, 1);
            BackgroundTransparency = 0.86;
            BorderSizePixel = 0;
            Position = UDim2.new(1, -34, 0.5, 0);
            Size = UDim2.fromOffset(20, 16);
            Visible = false;
            ZIndex = 7;
            Parent = Header;
        });
        Library:AddCorner(CountBadge, 8);
        Library:AddAccentGradient(CountBadge, 0);

        local CountLabel = Library:CreateLabel({
            Size = UDim2.fromScale(1, 1);
            Font = Library.TitleFont;
            TextSize = 10;
            TextColor3 = Library.AccentColor;
            Text = '0';
            ZIndex = 8;
            Parent = CountBadge;
        });
        Library.RegistryMap[CountLabel].Properties.TextColor3 = 'AccentColor';

        local function UpdatePanelBadge()
            local ActiveCount = 0;
            for i = 1, #PanelToggles do
                if PanelToggles[i].Value then
                    ActiveCount = ActiveCount + 1;
                end;
            end;
            CountBadge.Visible = ActiveCount > 0;
            CountLabel.Text = tostring(ActiveCount);
        end;

        local Glyph = CategoryGlyphs[Name] or '•';
        local GlyphLabel = Library:CreateLabel({
            Position = UDim2.new(1, -28, 0, 0);
            Size = UDim2.new(0, 16, 1, 0);
            Font = Library.TitleFont;
            TextSize = 13;
            TextColor3 = Library.AccentColor;
            Text = Glyph;
            TextXAlignment = Enum.TextXAlignment.Right;
            ZIndex = 7;
            Parent = Header;
        });
        Library.RegistryMap[GlyphLabel].Properties.TextColor3 = 'AccentColor';

        -- Subtle frost hairline under header
        local HeaderSep = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            Position = UDim2.new(0, 12, 0, 39);
            Size = UDim2.new(1, -24, 0, 1);
            ZIndex = 6;
            Parent = Panel;
        });
        local SepGrad = Library:Create('UIGradient', {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Library.AccentColor),
                ColorSequenceKeypoint.new(1, Library.AccentColorSecondary),
            });
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.65),
                NumberSequenceKeypoint.new(0.5, 0.8),
                NumberSequenceKeypoint.new(1, 0.95),
            });
            Parent = HeaderSep;
        });
        Library:AddToRegistry(SepGrad, {
            Color = function()
                return ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Library.AccentColor),
                    ColorSequenceKeypoint.new(1, Library.AccentColorSecondary),
                });
            end;
        });

        -- Scrollable Module List inside Panel
        local PanelScroll = Library:Create('ScrollingFrame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Position = UDim2.new(0, 8, 0, 44);
            Size = UDim2.new(1, -16, 1, -52);
            CanvasSize = UDim2.new(0, 0, 0, 0);
            BottomImage = '';
            TopImage = '';
            ScrollBarThickness = 2;
            ScrollBarImageColor3 = Library.AccentColor;
            ScrollBarImageTransparency = 0.5;
            ZIndex = 5;
            Parent = Panel;
        });
        Library:AddToRegistry(PanelScroll, { ScrollBarImageColor3 = 'AccentColor' });

        local PanelListLayout = Library:Create('UIListLayout', {
            Padding = UDim.new(0, 5);
            FillDirection = Enum.FillDirection.Vertical;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Parent = PanelScroll;
        });

        Library:Create('UIPadding', {
            PaddingLeft = UDim.new(0, 3);
            PaddingRight = UDim.new(0, 3);
            PaddingTop = UDim.new(0, 2);
            PaddingBottom = UDim.new(0, 4);
            Parent = PanelScroll;
        });

        PanelListLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
            PanelScroll.CanvasSize = UDim2.fromOffset(0, PanelListLayout.AbsoluteContentSize.Y + 10);
        end);

        function Tab:ShowTab()
            -- All panels are visible together in ClickGUI mode
        end;

        function Tab:HideTab()
        end;

        function Tab:SetLayoutOrder(Position)
            -- Optional ordering support
        end;

        -- Seamless Section (Groupbox) inside the Panel — NO nested square boxes!
        function Tab:AddGroupbox(Info)
            local Groupbox = {};
            local ShowHeader = Info.Name and Info.Name ~= '' and Info.Name ~= Name;

            local SectionOuter = Library:Create('Frame', {
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 0, 0);
                ZIndex = 5;
                Parent = PanelScroll;
            });

            local TopOffset = 0;
            if ShowHeader then
                Library:CreateLabel({
                    Size = UDim2.new(1, -12, 0, 18);
                    Position = UDim2.new(0, 6, 0, 2);
                    Font = Library.TitleFont;
                    TextSize = 10;
                    TextColor3 = Library.AccentColor;
                    Text = string.upper(Info.Name);
                    TextXAlignment = Enum.TextXAlignment.Left;
                    ZIndex = 6;
                    Parent = SectionOuter;
                });
                TopOffset = 20;
            end;

            local Container = Library:Create('Frame', {
                BackgroundTransparency = 1;
                Position = UDim2.new(0, 0, 0, TopOffset);
                Size = UDim2.new(1, 0, 1, -TopOffset);
                ZIndex = 5;
                Parent = SectionOuter;
            });

            Library:Create('UIListLayout', {
                FillDirection = Enum.FillDirection.Vertical;
                SortOrder = Enum.SortOrder.LayoutOrder;
                Parent = Container;
            });

            local ResizeQueued = false;
            function Groupbox:Resize()
                if ResizeQueued then return end;
                ResizeQueued = true;
                task.defer(function()
                    ResizeQueued = false;
                    if not SectionOuter or not SectionOuter.Parent then return end;
                    local Size = 0;

                    for _, Element in next, Groupbox.Container:GetChildren() do
                        if (not Element:IsA('UIListLayout')) and Element.Visible then
                            Size = Size + Element.Size.Y.Offset;
                        end;
                    end;

                    SectionOuter.Size = UDim2.new(1, 0, 0, TopOffset + Size + 4);
                end);
            end;

            Groupbox._UpdateBadge = UpdatePanelBadge;
            Groupbox._RegisterToggle = function(Tgl)
                table.insert(PanelToggles, Tgl);
                UpdatePanelBadge();
            end;

            Groupbox.Container = Container;
            setmetatable(Groupbox, BaseGroupbox);

            Groupbox:Resize();

            Tab.Groupboxes[Info.Name] = Groupbox;

            return Groupbox;
        end;

        function Tab:AddLeftGroupbox(GroupName)
            return Tab:AddGroupbox({ Side = 1; Name = GroupName; });
        end;

        function Tab:AddRightGroupbox(GroupName)
            return Tab:AddGroupbox({ Side = 2; Name = GroupName; });
        end;

        -- Compact Segmented Tabbox inside the Panel
        function Tab:AddTabbox(Info)
            local Tabbox = {
                Tabs = {};
            };

            local BoxOuter = Library:Create('Frame', {
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 0, 0);
                ZIndex = 5;
                Parent = PanelScroll;
            });

            local SegmentedBg = Library:Create('Frame', {
                BackgroundColor3 = Color3.fromRGB(255, 255, 255);
                BackgroundTransparency = 0.93;
                BorderSizePixel = 0;
                Position = UDim2.new(0, 0, 0, 2);
                Size = UDim2.new(1, 0, 0, 24);
                ZIndex = 6;
                Parent = BoxOuter;
            });
            Library:AddCorner(SegmentedBg, 7);

            local TabboxButtons = Library:Create('Frame', {
                BackgroundTransparency = 1;
                Position = UDim2.new(0, 2, 0, 2);
                Size = UDim2.new(1, -4, 1, -4);
                ZIndex = 7;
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
                    ZIndex = 7;
                    Parent = TabboxButtons;
                });
                Library:AddCorner(Button, 6);
                Library:AddAccentGradient(Button, 0);

                local ButtonLabel = Library:CreateLabel({
                    Size = UDim2.new(1, 0, 1, 0);
                    TextSize = 11;
                    Text = SubTabName;
                    TextXAlignment = Enum.TextXAlignment.Center;
                    ZIndex = 8;
                    Parent = Button;
                });

                local Container = Library:Create('Frame', {
                    BackgroundTransparency = 1;
                    Position = UDim2.new(0, 0, 0, 30);
                    Size = UDim2.new(1, 0, 1, -30);
                    ZIndex = 5;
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
                    TweenService:Create(Button, TweenInfo.new(0.18), { BackgroundTransparency = 0.8 }):Play();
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

                    BoxOuter.Size = UDim2.new(1, 0, 0, 34 + Size + 4);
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

                SubTab:Resize();

                if #TabboxButtons:GetChildren() == 2 then
                    SubTab:Show();
                end;

                return SubTab;
            end;

            Tab.Tabboxes[Info.Name or ''] = Tabbox;

            return Tabbox;
        end;

        function Tab:AddLeftTabbox(BoxName)
            return Tab:AddTabbox({ Name = BoxName; Side = 1; });
        end;

        function Tab:AddRightTabbox(BoxName)
            return Tab:AddTabbox({ Name = BoxName; Side = 2; });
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

    local Toggled = false;
    local Fading = false;

    local SearchBasePos = SearchOuter.Position;

    function Library:Toggle()
        if Fading then
            return;
        end;

        Fading = true;
        Toggled = (not Toggled);
        Library.IsOpen = Toggled;
        ModalElement.Modal = Toggled;

        if Toggled then
            RootOverlay.Visible = true;
            StageScale.Scale = 0.96;
            Backdrop.BackgroundTransparency = 1;

            if Library.BlurEnabled then
                BlurEffect.Enabled = true;
                Library:Tween(BlurEffect, TWEEN_EXPO, { Size = Library.BlurSize or 24 });
            end;

            Library:Tween(StageScale, TWEEN_EXPO, { Scale = 1 });
            Library:Tween(Backdrop, TWEEN_SMOOTH, { BackgroundTransparency = 0.78 });

            -- Staggered waterfall cascade pop-in for every panel!
            for i, PanelData in next, Window.PanelList do
                if PanelData.Scale then
                    PanelData.Scale.Scale = 0.90;
                    task.delay((i - 1) * 0.032, function()
                        if Toggled and PanelData.Scale and PanelData.Scale.Parent then
                            Library:Tween(PanelData.Scale, TWEEN_SPRING, { Scale = 1 });
                        end;
                    end);
                end;
            end;

            -- Glide search bar up smoothly
            SearchOuter.Position = UDim2.new(SearchBasePos.X.Scale, SearchBasePos.X.Offset, SearchBasePos.Y.Scale, SearchBasePos.Y.Offset + 18);
            Library:Tween(SearchOuter, TWEEN_EXPO, { Position = SearchBasePos });

            task.wait(0.28);
        else
            if Library.BlurEnabled then
                Library:Tween(BlurEffect, TWEEN_CLOSE, { Size = 0 });
            end;

            for _, PanelData in next, Window.PanelList do
                if PanelData.Scale then
                    Library:Tween(PanelData.Scale, TWEEN_CLOSE, { Scale = 0.92 });
                end;
            end;

            Library:Tween(SearchOuter, TWEEN_CLOSE, {
                Position = UDim2.new(SearchBasePos.X.Scale, SearchBasePos.X.Offset, SearchBasePos.Y.Scale, SearchBasePos.Y.Offset + 14);
            });
            Library:Tween(StageScale, TWEEN_CLOSE, { Scale = 0.94 });
            Library:Tween(Backdrop, TWEEN_CLOSE, { BackgroundTransparency = 1 });

            task.wait(0.20);
            RootOverlay.Visible = false;
            if BlurEffect then
                BlurEffect.Enabled = false;
            end;
        end;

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

    function Library:PlayIntro(Title, SubTitle, OnComplete)
        local IntroRoot = Library:Create('Frame', {
            Name = 'WinterIntro';
            BackgroundTransparency = 1;
            Size = UDim2.fromScale(1, 1);
            ZIndex = 250;
            Parent = ScreenGui;
        });

        local IntroBackdrop = Library:Create('Frame', {
            BackgroundColor3 = Color3.fromRGB(6, 10, 18);
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.fromScale(1, 1);
            ZIndex = 250;
            Parent = IntroRoot;
        });

        local Card = Library:Create('Frame', {
            AnchorPoint = Vector2.new(0.5, 0.5);
            BackgroundColor3 = Color3.new(1, 1, 1);
            BackgroundTransparency = 0.06;
            BorderSizePixel = 0;
            ClipsDescendants = true;
            Position = UDim2.fromScale(0.5, 0.5);
            Size = UDim2.fromOffset(310, 106);
            ZIndex = 252;
            Parent = IntroRoot;
        });
        Library:AddCorner(Card, 16);
        Library:AddGlassGradient(Card, 138);
        Library:AddStroke(Card, 'AccentColor', 1.2, 0.35);

        -- Animated diagonal sheen across the loading card
        local IntroSheen = Library:Create('Frame', {
            BackgroundColor3 = Color3.fromRGB(235, 246, 255);
            BackgroundTransparency = 0;
            BorderSizePixel = 0;
            Size = UDim2.fromScale(1, 1);
            ZIndex = 253;
            Parent = Card;
        });
        Library:AddCorner(IntroSheen, 16);
        local IntroSheenGrad = Library:Create('UIGradient', {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.35, 0.98),
                NumberSequenceKeypoint.new(0.5, 0.72),
                NumberSequenceKeypoint.new(0.65, 0.98),
                NumberSequenceKeypoint.new(1, 1),
            });
            Rotation = 124;
            Offset = Vector2.new(-0.9, -0.5);
            Parent = IntroSheen;
        });

        local CardScale = Library:Create('UIScale', {
            Scale = 0.84;
            Parent = Card;
        });

        -- Rotating frost diamond emblem
        local EmblemOuter = Library:Create('Frame', {
            AnchorPoint = Vector2.new(0.5, 0.5);
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            Position = UDim2.new(0, 34, 0, 38);
            Rotation = 45;
            Size = UDim2.fromOffset(26, 26);
            ZIndex = 255;
            Parent = Card;
        });
        Library:AddCorner(EmblemOuter, 6);
        Library:AddAccentGradient(EmblemOuter, 45);

        local EmblemInner = Library:Create('Frame', {
            AnchorPoint = Vector2.new(0.5, 0.5);
            BackgroundColor3 = Library.BackgroundColor;
            BorderSizePixel = 0;
            Position = UDim2.fromScale(0.5, 0.5);
            Size = UDim2.fromOffset(12, 12);
            ZIndex = 256;
            Parent = EmblemOuter;
        });
        Library:AddCorner(EmblemInner, 3);

        Library:CreateLabel({
            Position = UDim2.new(0, 62, 0, 17);
            Size = UDim2.new(1, -120, 0, 22);
            Font = Library.TitleFont;
            TextSize = 17;
            Text = Title or Config.Title or 'WinterUI';
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 255;
            Parent = Card;
        });

        local StatusLabel = Library:CreateLabel({
            Position = UDim2.new(0, 62, 0, 40);
            Size = UDim2.new(1, -120, 0, 16);
            TextSize = 11;
            TextColor3 = Library.SubFontColor;
            Text = SubTitle or 'Initializing frost engine...';
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 255;
            Parent = Card;
        });

        local PercentLabel = Library:CreateLabel({
            Position = UDim2.new(1, -60, 0, 22);
            Size = UDim2.new(0, 44, 0, 20);
            Font = Library.TitleFont;
            TextSize = 13;
            TextColor3 = Library.AccentColor;
            Text = '0%';
            TextXAlignment = Enum.TextXAlignment.Right;
            ZIndex = 255;
            Parent = Card;
        });

        -- Sleek progress bar track
        local Track = Library:Create('Frame', {
            BackgroundColor3 = Color3.fromRGB(255, 255, 255);
            BackgroundTransparency = 0.88;
            BorderSizePixel = 0;
            Position = UDim2.new(0, 18, 1, -22);
            Size = UDim2.new(1, -36, 0, 5);
            ZIndex = 255;
            Parent = Card;
        });
        Library:AddCorner(Track, 3);

        local Fill = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            Size = UDim2.new(0, 0, 1, 0);
            ZIndex = 256;
            Parent = Track;
        });
        Library:AddCorner(Fill, 3);
        Library:AddAccentGradient(Fill, 0);

        -- Animate Intro Sequence
        if Library.BlurEnabled then
            BlurEffect.Enabled = true;
            Library:Tween(BlurEffect, TWEEN_EXPO, { Size = Library.BlurSize or 24 });
        end;

        Library:Tween(IntroBackdrop, TWEEN_SMOOTH, { BackgroundTransparency = 0.55 });
        Library:Tween(CardScale, TWEEN_SPRING, { Scale = 1 });
        TweenService:Create(IntroSheenGrad, TweenInfo.new(1.25, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
            Offset = Vector2.new(0.9, 0.5);
        }):Play();
        TweenService:Create(EmblemOuter, TweenInfo.new(1.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Rotation = 225;
        }):Play();

        local Steps = {
            { Pct = 0.34, Text = 'Loading frost shaders...', Wait = 0.34 },
            { Pct = 0.72, Text = 'Mounting modules...', Wait = 0.36 },
            { Pct = 1.00, Text = 'Ready!', Wait = 0.32 },
        };

        for _, Step in ipairs(Steps) do
            StatusLabel.Text = Step.Text;
            Library:Tween(Fill, TWEEN_EXPO, { Size = UDim2.new(Step.Pct, 0, 1, 0) });
            PercentLabel.Text = tostring(math.floor(Step.Pct * 100)) .. '%';
            task.wait(Step.Wait);
        end;

        -- Smooth exit & handoff
        Library:Tween(CardScale, TWEEN_CLOSE, { Scale = 0.88 });
        Library:Tween(IntroBackdrop, TWEEN_CLOSE, { BackgroundTransparency = 1 });
        task.wait(0.20);

        IntroRoot:Destroy();

        if OnComplete then
            OnComplete();
        end;
    end;

    if Config.AutoShow then
        task.spawn(function()
            if Config.Intro ~= false then
                Library:PlayIntro(Config.Title, Config.IntroText, function()
                    Library:Toggle();
                end);
            else
                Library:Toggle();
            end;
        end);
    end;

    Window.Holder = RootOverlay;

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
