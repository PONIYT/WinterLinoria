-- WinterLinoria ClickGUI Glass Edition Showcase
-- Replace `repo` with your own GitHub raw URL when hosting!

local repo = 'https://raw.githubusercontent.com/YOUR_USER/WinterLinoria/main/'

local Library = loadstring(game:HttpGet(repo .. 'Library.lua'))()
local ThemeManager = loadstring(game:HttpGet(repo .. 'addons/ThemeManager.lua'))()
local SaveManager = loadstring(game:HttpGet(repo .. 'addons/SaveManager.lua'))()

local Window = Library:CreateWindow({
    Title = 'WinterUI',
    AutoShow = true,
    PanelWidth = 198,
    PanelHeight = 430,
    PanelGap = 12,
    Snowflakes = true,
})

local Tabs = {
    Combat = Window:AddTab('Combat'),
    Movement = Window:AddTab('Movement'),
    Render = Window:AddTab('Render'),
    Player = Window:AddTab('Player'),
    ['UI Settings'] = Window:AddTab('UI Settings'),
}

-- 1. Combat Panel
local CombatGroup = Tabs.Combat:AddLeftGroupbox('Combat')
CombatGroup:AddToggle('AimBot', { Text = 'AimBot', Default = false })
CombatGroup:AddToggle('Aura', { Text = 'Aura', Default = false })
CombatGroup:AddToggle('AutoArmor', { Text = 'AutoArmor', Default = false })
CombatGroup:AddToggle('AutoCrystal', { Text = 'AutoCrystal', Default = true })
CombatGroup:AddToggle('AutoSwap', { Text = 'AutoSwap', Default = true })
CombatGroup:AddToggle('AutoTotem', { Text = 'AutoTotem', Default = false })
CombatGroup:AddToggle('BackTracks', { Text = 'BackTracks', Default = false })
CombatGroup:AddToggle('NoFriendDamage', { Text = 'NoFriendDamage', Default = true })
CombatGroup:AddToggle('NoVelocity', { Text = 'NoVelocity', Default = false })
CombatGroup:AddSlider('AimFOV', { Text = 'Aim FOV', Default = 120, Min = 10, Max = 360, Rounding = 0, Suffix = '°' })

-- 2. Movement Panel
local MoveGroup = Tabs.Movement:AddLeftGroupbox('Movement')
MoveGroup:AddToggle('AirStuck', { Text = 'AirStuck', Default = false })
MoveGroup:AddToggle('AutoSprint', { Text = 'AutoSprint', Default = true })
MoveGroup:AddToggle('Blink', { Text = 'Blink', Default = false }):AddKeyPicker('BlinkKey', { Default = 'MB2', SyncToggleState = true, Mode = 'Toggle', Text = 'Blink' })
MoveGroup:AddToggle('BunnyHop', { Text = 'BunnyHop', Default = false })
MoveGroup:AddToggle('FastFall', { Text = 'FastFall', Default = false })
MoveGroup:AddToggle('FreeCamera', { Text = 'FreeCamera', Default = false })
MoveGroup:AddToggle('GuiMove', { Text = 'GuiMove', Default = true })
MoveGroup:AddToggle('NoSlow', { Text = 'NoSlow', Default = false })
MoveGroup:AddToggle('NoWeb', { Text = 'NoWeb', Default = true })
MoveGroup:AddSlider('WalkSpeed', { Text = 'Speed', Default = 24, Min = 16, Max = 80, Rounding = 0 })

-- 3. Render Panel
local RenderGroup = Tabs.Render:AddLeftGroupbox('Render')
RenderGroup:AddToggle('Ambience', { Text = 'Ambience', Default = true }):AddColorPicker('AmbienceColor', { Default = Color3.fromRGB(110, 220, 255), Title = 'Ambience Color' })
RenderGroup:AddToggle('ArmorDurability', { Text = 'ArmorDurability', Default = false })
RenderGroup:AddToggle('Arrows', { Text = 'Arrows', Default = true })
RenderGroup:AddToggle('Beautifully', { Text = 'Beautifully', Default = true })
RenderGroup:AddToggle('BlockESP', { Text = 'BlockESP', Default = false })
RenderGroup:AddToggle('Brightness', { Text = 'Brightness', Default = false })
RenderGroup:AddToggle('CameraTweaks', { Text = 'CameraTweaks', Default = true })
RenderGroup:AddToggle('ChinaHat', { Text = 'ChinaHat', Default = false })
RenderGroup:AddDropdown('Atmosphere', { Values = { 'Winter Frost', 'Aurora', 'Arctic Night', 'Snowstorm' }, Default = 1, Text = 'Atmosphere' })

-- 4. Player Panel
local PlayerGroup = Tabs.Player:AddLeftGroupbox('Player')
PlayerGroup:AddToggle('AntiAFK', { Text = 'AntiAFK', Default = false })
PlayerGroup:AddToggle('AutoAccept', { Text = 'AutoAccept', Default = false })
PlayerGroup:AddToggle('AutoEat', { Text = 'AutoEat', Default = false })
PlayerGroup:AddToggle('AutoMine', { Text = 'AutoMine', Default = false })
PlayerGroup:AddToggle('AutoSell', { Text = 'AutoSell', Default = false })
PlayerGroup:AddToggle('AutoTool', { Text = 'AutoTool', Default = false })
PlayerGroup:AddToggle('ChestStealer', { Text = 'ChestStealer', Default = false })
PlayerGroup:AddButton({
    Text = 'Test Notification',
    Func = function()
        Library:Notify('WinterUI glass toast!', 3)
    end
})

-- Top-Center Watermark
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

    local ping = 0
    pcall(function()
        ping = math.floor(game:GetService('Stats').Network.ServerStatsItem['Data Ping']:GetValue())
    end)

    Library:SetWatermark(('WinterUI  •  %s fps  •  %s  •  %s ms'):format(
        math.floor(FPS),
        os.date('%H:%M'),
        ping
    ))
end)

Library:OnUnload(function()
    WatermarkConnection:Disconnect()
    Library.Unloaded = true
end)

-- 5. UI Settings Panel (Menu + ThemeManager + SaveManager)
local MenuGroup = Tabs['UI Settings']:AddLeftGroupbox('Menu')
MenuGroup:AddToggle('SnowflakesToggle', {
    Text = 'Snowflakes',
    Default = true,
    Callback = function(Value)
        Library:SetSnowflakesEnabled(Value)
    end
})
MenuGroup:AddButton('Unload', function() Library:Unload() end)
MenuGroup:AddLabel('Menu bind'):AddKeyPicker('MenuKeybind', { Default = 'RightShift', NoUI = true, Text = 'Menu keybind' })
Library.ToggleKeybind = Options.MenuKeybind

ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({ 'MenuKeybind', 'SnowflakesToggle' })

ThemeManager:SetFolder('WinterLinoria')
SaveManager:SetFolder('WinterLinoria/default-game')

ThemeManager:ApplyToTab(Tabs['UI Settings'])
SaveManager:BuildConfigSection(Tabs['UI Settings'])
SaveManager:LoadAutoloadConfig()
