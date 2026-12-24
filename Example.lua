-- WinterLinoria Showcase Example
-- Replace `repo` with your own GitHub raw URL when hosting!

local repo = 'https://raw.githubusercontent.com/YOUR_USER/WinterLinoria/main/'

local Library = loadstring(game:HttpGet(repo .. 'Library.lua'))()
local ThemeManager = loadstring(game:HttpGet(repo .. 'addons/ThemeManager.lua'))()
local SaveManager = loadstring(game:HttpGet(repo .. 'addons/SaveManager.lua'))()

local Window = Library:CreateWindow({
    Title = 'WinterUI',
    SubTitle = 'FROST EDITION',
    Center = true,
    AutoShow = true,
    Size = UDim2.fromOffset(720, 480),
    MenuFadeTime = 0.22,
    Snowflakes = true,
})

local Tabs = {
    Main = Window:AddTab('Main'),
    Visuals = Window:AddTab('Visuals'),
    ['UI Settings'] = Window:AddTab('UI Settings'),
}

local LeftGroupBox = Tabs.Main:AddLeftGroupbox('Frost Controls')

LeftGroupBox:AddToggle('WinterToggle', {
    Text = 'Enable Frost Mode',
    Default = true,
    Tooltip = 'Toggles the main frosted feature',
    Callback = function(Value)
        print('[cb] WinterToggle:', Value)
    end
}):AddColorPicker('FrostColor', {
    Default = Color3.fromRGB(92, 225, 230),
    Title = 'Frost Accent',
    Transparency = 0,
})

LeftGroupBox:AddToggle('RiskyToggle', {
    Text = 'Blizzard Overdrive',
    Default = false,
    Risky = true,
    Tooltip = 'Marked as risky in frostbite coral',
}):AddKeyPicker('OverdriveBind', {
    Default = 'MB2',
    SyncToggleState = true,
    Mode = 'Toggle',
    Text = 'Blizzard Overdrive',
})

LeftGroupBox:AddButton({
    Text = 'Freeze',
    Func = function()
        Library:Notify('Frost pulse triggered!', 3)
    end,
    Tooltip = 'Triggers a frost notification'
}):AddButton({
    Text = 'Reset',
    Func = function()
        Library:Notify('Settings reset!', 2)
    end,
    DoubleClick = true,
    Tooltip = 'Double-click to confirm reset'
})

LeftGroupBox:AddDivider()

LeftGroupBox:AddSlider('SnowIntensity', {
    Text = 'Snowfall Intensity',
    Default = 65,
    Min = 0,
    Max = 100,
    Rounding = 0,
    Suffix = '%',
    Callback = function(Value)
        print('[cb] SnowIntensity:', Value)
    end
})

LeftGroupBox:AddInput('CustomTag', {
    Default = 'Frost',
    Text = 'Watermark Tag',
    Placeholder = 'Enter custom tag...',
    Callback = function(Value)
        print('[cb] CustomTag:', Value)
    end
})

local RightGroupBox = Tabs.Main:AddRightGroupbox('Selections')

RightGroupBox:AddDropdown('FrostPreset', {
    Values = { 'Glacier', 'Aurora', 'Arctic Night', 'Snowstorm' },
    Default = 1,
    Multi = false,
    Text = 'Atmosphere Preset',
    Tooltip = 'Pick a winter preset',
})

RightGroupBox:AddDropdown('MultiEffects', {
    Values = { 'Snowflakes', 'Ice Glow', 'Aurora Bar', 'Frost Mist' },
    Default = { 'Snowflakes', 'Aurora Bar' },
    Multi = true,
    Text = 'Active Effects',
})

RightGroupBox:AddDropdown('PlayerTarget', {
    SpecialType = 'Player',
    Text = 'Target Player',
})

RightGroupBox:AddToggle('ShowExtras', { Text = 'Show Extra Sliders', Default = false })
local Depbox = RightGroupBox:AddDependencyBox()
Depbox:AddSlider('BlurAmount', { Text = 'Frost Blur', Default = 12, Min = 0, Max = 30, Rounding = 1 })
Depbox:SetupDependencies({ { Toggles.ShowExtras, true } })

local TabBox = Tabs.Visuals:AddLeftTabbox()
local Tab1 = TabBox:AddTab('ESP')
Tab1:AddToggle('EspEnabled', { Text = 'Enable ESP', Default = true })
local Tab2 = TabBox:AddTab('Chams')
Tab2:AddToggle('ChamsEnabled', { Text = 'Ice Chams', Default = false })

-- Watermark
Library:SetWatermarkVisibility(true)
local FrameTimer = tick()
local FrameCounter = 0
local FPS = 60

local WatermarkConnection = game:GetService('RunService').RenderStepped:Connect(function()
    FrameCounter += 1
    if (tick() - FrameTimer) >= 1 then
        FPS = FrameCounter
        FrameTimer = tick()
        FrameCounter = 0
    end

    Library:SetWatermark(('WinterLinoria | %s fps | %s ms'):format(
        math.floor(FPS),
        math.floor(game:GetService('Stats').Network.ServerStatsItem['Data Ping']:GetValue())
    ))
end)

Library.KeybindFrame.Visible = true

Library:OnUnload(function()
    WatermarkConnection:Disconnect()
    Library.Unloaded = true
end)

-- UI Settings
local MenuGroup = Tabs['UI Settings']:AddLeftGroupbox('Menu')
MenuGroup:AddToggle('SnowflakesToggle', {
    Text = 'Falling Snowflakes',
    Default = true,
    Callback = function(Value)
        Library:SetSnowflakesEnabled(Value)
    end
})
MenuGroup:AddButton('Unload', function() Library:Unload() end)
MenuGroup:AddLabel('Menu bind'):AddKeyPicker('MenuKeybind', { Default = 'End', NoUI = true, Text = 'Menu keybind' })
Library.ToggleKeybind = Options.MenuKeybind

ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({ 'MenuKeybind', 'SnowflakesToggle' })

ThemeManager:SetFolder('WinterLinoria')
SaveManager:SetFolder('WinterLinoria/default-game')

SaveManager:BuildConfigSection(Tabs['UI Settings'])
ThemeManager:ApplyToTab(Tabs['UI Settings'])
SaveManager:LoadAutoloadConfig()
