-- Wexside Liquid Glass | Author: Shrikxx | Swill Way
-- Полная переработка: Liquid Glass UI + иконка + оптимизация + приоритетный таргет

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = Workspace.CurrentCamera

-- ==========================================
-- ПАЛИТРА LIQUID GLASS WEXSIDE
-- ==========================================
local Theme = {
    Background   = Color3.fromRGB(14, 14, 20),
    Glass        = Color3.fromRGB(30, 30, 45),
    GlassLight   = Color3.fromRGB(40, 40, 60),
    Element      = Color3.fromRGB(35, 35, 50),
    ElementHover = Color3.fromRGB(50, 50, 70),
    Accent       = Color3.fromRGB(138, 92, 246), -- Фиолетовый из лого
    Accent2      = Color3.fromRGB(79, 70, 229),  -- Тёмно-синий
    Text         = Color3.fromRGB(245, 245, 255),
    TextDim      = Color3.fromRGB(150, 150, 170),
    Success      = Color3.fromRGB(34, 197, 94),
    Danger       = Color3.fromRGB(239, 68, 68),
    Stroke       = Color3.fromRGB(255, 255, 255),
}

local Tween = TweenService

-- ==========================================
-- ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ UI
-- ==========================================
local function corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = parent
    return c
end

local function stroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or Theme.Stroke
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0.5
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function gradient(parent, c1, c2, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2)
    g.Rotation = rot or 45
    g.Parent = parent
    return g
end

-- Эффект Liquid Glass: размытие фона
local function applyGlassBlur(parent, size)
    local blur = Instance.new("BlurEffect")
    blur.Size = size or 10
    blur.Parent = Lighting
    return blur
end

local function createScreenGui(name)
    local gui = Instance.new("ScreenGui")
    gui.Name = name
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 999999
    gui.IgnoreGuiInset = true
    local ok = pcall(function() gui.Parent = CoreGui end)
    if not ok then gui.Parent = PlayerGui end
    return gui
end

-- ==========================================
-- КАСТОМНАЯ ИКОНКА WEXSIDE (Векторная)
-- ==========================================
local function createWexsideLogo(parent, size)
    local logoFrame = Instance.new("Frame")
    logoFrame.Size = UDim2.new(0, size, 0, size)
    logoFrame.BackgroundTransparency = 1
    logoFrame.Parent = parent

    -- Верхний ромб
    local topDiamond = Instance.new("Frame")
    topDiamond.Size = UDim2.new(0.35, 0, 0.35, 0)
    topDiamond.Position = UDim2.new(0.325, 0, 0.05, 0)
    topDiamond.Rotation = 45
    topDiamond.BackgroundColor3 = Theme.Accent
    topDiamond.Parent = logoFrame
    corner(topDiamond, 4)
    gradient(topDiamond, Theme.Accent, Theme.Accent2, 45)

    -- Левый "W" угол
    local leftW = Instance.new("Frame")
    leftW.Size = UDim2.new(0.35, 0, 0.5, 0)
    leftW.Position = UDim2.new(0.1, 0, 0.3, 0)
    leftW.Rotation = -20
    leftW.BackgroundColor3 = Theme.Accent
    leftW.Parent = logoFrame
    corner(leftW, 6)
    gradient(leftW, Theme.Accent, Theme.Accent2, 90)

    -- Правый "W" угол
    local rightW = Instance.new("Frame")
    rightW.Size = UDim2.new(0.35, 0, 0.5, 0)
    rightW.Position = UDim2.new(0.55, 0, 0.3, 0)
    rightW.Rotation = 20
    rightW.BackgroundColor3 = Theme.Accent
    rightW.Parent = logoFrame
    corner(rightW, 6)
    gradient(rightW, Theme.Accent, Theme.Accent2, -90)

    -- Центральный соединитель
    local centerConn = Instance.new("Frame")
    centerConn.Size = UDim2.new(0.15, 0, 0.2, 0)
    centerConn.Position = UDim2.new(0.425, 0, 0.4, 0)
    centerConn.BackgroundColor3 = Theme.Accent2
    centerConn.Parent = logoFrame
    corner(centerConn, 4)

    return logoFrame
end

-- ==========================================
-- ПРИВЕТСТВИЕ
-- ==========================================
local welcomeGui = createScreenGui("wexWelcome")
local welcome = Instance.new("Frame")
welcome.Size = UDim2.new(0, 340, 0, 70)
welcome.Position = UDim2.new(0.5, -170, 0.08, 0)
welcome.BackgroundColor3 = Theme.Glass
welcome.BackgroundTransparency = 0.2
welcome.Parent = welcomeGui
corner(welcome, 12)
stroke(welcome, Theme.Stroke, 1, 0.7)
gradient(welcome, Theme.Accent, Theme.Accent2, 0)

createWexsideLogo(welcome, 40).Position = UDim2.new(0, 15, 0.5, -20)

local welcomeTitle = Instance.new("TextLabel")
welcomeTitle.Size = UDim2.new(1, -80, 0, 22)
welcomeTitle.Position = UDim2.new(0, 65, 0, 10)
welcomeTitle.BackgroundTransparency = 1
welcomeTitle.Text = "WEXSIDE"
welcomeTitle.TextColor3 = Theme.Text
welcomeTitle.Font = Enum.Font.GothamBold
welcomeTitle.TextSize = 18
welcomeTitle.TextXAlignment = Enum.TextXAlignment.Left
welcomeTitle.Parent = welcome

local welcomeSub = Instance.new("TextLabel")
welcomeSub.Size = UDim2.new(1, -80, 0, 16)
welcomeSub.Position = UDim2.new(0, 65, 0, 32)
welcomeSub.BackgroundTransparency = 1
welcomeSub.Text = "Добро пожаловать! Liquid Glass Edition."
welcomeSub.TextColor3 = Theme.TextDim
welcomeSub.Font = Enum.Font.Gotham
welcomeSub.TextSize = 12
welcomeSub.TextXAlignment = Enum.TextXAlignment.Left
welcomeSub.Parent = welcome

task.delay(4, function()
    Tween:Create(welcome, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
    Tween:Create(welcomeTitle, TweenInfo.new(0.5), {TextTransparency = 1}):Play()
    Tween:Create(welcomeSub, TweenInfo.new(0.5), {TextTransparency = 1}):Play()
    task.wait(0.6)
    welcomeGui:Destroy()
end)

-- ==========================================
-- КНОПКА ВЫЗОВА (иконка Wexside)
-- ==========================================
local buttonGui = createScreenGui("wexButtonGui")
local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(0, 64, 0, 64)
toggleButton.Position = UDim2.new(1, -90, 1, -90)
toggleButton.BackgroundColor3 = Theme.Glass
toggleButton.BackgroundTransparency = 0.2
toggleButton.Text = ""
toggleButton.AutoButtonColor = false
toggleButton.Parent = buttonGui
corner(toggleButton, 32)
stroke(toggleButton, Theme.Accent, 2, 0.3)
gradient(toggleButton, Theme.Accent, Theme.Accent2, 45)

createWexsideLogo(toggleButton, 36).Position = UDim2.new(0.5, -18, 0.5, -18)

toggleButton.MouseEnter:Connect(function()
    Tween:Create(toggleButton, TweenInfo.new(0.15), {Size = UDim2.new(0, 68, 0, 68)}):Play()
end)
toggleButton.MouseLeave:Connect(function()
    Tween:Create(toggleButton, TweenInfo.new(0.15), {Size = UDim2.new(0, 64, 0, 64)}):Play()
end)

-- ==========================================
-- ГЛАВНОЕ ОКНО (Liquid Glass)
-- ==========================================
local gui = createScreenGui("wexMain")
gui.Enabled = false

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 640, 0, 440)
mainFrame.Position = UDim2.new(0.5, -320, 0.5, -220)
mainFrame.BackgroundColor3 = Theme.Glass
mainFrame.BackgroundTransparency = 0.15
mainFrame.BorderSizePixel = 0
mainFrame.Parent = gui
corner(mainFrame, 16)
stroke(mainFrame, Theme.Stroke, 1, 0.7)
gradient(mainFrame, Theme.Glass, Theme.Background, 135)
mainFrame.Active = true; mainFrame.Draggable = true

-- Верхняя панель
local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 50)
topBar.BackgroundColor3 = Theme.GlassLight
topBar.BackgroundTransparency = 0.2
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame
corner(topBar, 16); stroke(topBar, Theme.Stroke, 1, 0.8)

createWexsideLogo(topBar, 28).Position = UDim2.new(0, 16, 0.5, -14)

local logoText = Instance.new("TextLabel")
logoText.Size = UDim2.new(0, 200, 0, 20)
logoText.Position = UDim2.new(0, 54, 0, 15)
logoText.BackgroundTransparency = 1
logoText.Text = "WEXSIDE"
logoText.TextColor3 = Theme.Text
logoText.Font = Enum.Font.GothamBold
logoText.TextSize = 16
logoText.TextXAlignment = Enum.TextXAlignment.Left
logoText.Parent = topBar

local versionText = Instance.new("TextLabel")
versionText.Size = UDim2.new(0, 80, 0, 20)
versionText.Position = UDim2.new(1, -100, 0, 15)
versionText.BackgroundTransparency = 1
versionText.Text = "BETA v1.1"
versionText.TextColor3 = Theme.TextDim
versionText.Font = Enum.Font.Gotham
versionText.TextSize = 10
versionText.TextXAlignment = Enum.TextXAlignment.Right
versionText.Parent = topBar

-- Кнопка закрытия (фикс)
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -36, 0.5, -12)
closeBtn.BackgroundColor3 = Theme.Danger
closeBtn.Text = "✕"
closeBtn.TextColor3 = Theme.Text
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.AutoButtonColor = false
closeBtn.Parent = topBar
corner(closeBtn, 6)
closeBtn.MouseButton1Click:Connect(function()
    gui.Enabled = false
    toggleButton.Visible = true
end)

-- Левая панель (табы)
local leftPanel = Instance.new("Frame")
leftPanel.Size = UDim2.new(0, 160, 1, -70)
leftPanel.Position = UDim2.new(0, 10, 0, 60)
leftPanel.BackgroundColor3 = Theme.GlassLight
leftPanel.BackgroundTransparency = 0.3
leftPanel.BorderSizePixel = 0
leftPanel.Parent = mainFrame
corner(leftPanel, 12); stroke(leftPanel, Theme.Stroke, 1, 0.8)

local tabsFrame = Instance.new("Frame")
tabsFrame.Size = UDim2.new(1, -16, 1, -20)
tabsFrame.Position = UDim2.new(0, 8, 0, 10)
tabsFrame.BackgroundTransparency = 1
tabsFrame.Parent = leftPanel

local tabs = {"Combat", "Movement", "Player", "Misc", "Visuals"}
local currentTab = "Combat"
local tabButtons = {}

for i, tabName in ipairs(tabs) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 36)
    btn.Position = UDim2.new(0, 0, 0, (i - 1) * 42)
    btn.BackgroundColor3 = (tabName == currentTab) and Theme.Element or Theme.GlassLight
    btn.BackgroundTransparency = (tabName == currentTab) and 0 or 0.5
    btn.Text = "  " .. tabName
    btn.TextColor3 = (tabName == currentTab) and Theme.Text or Theme.TextDim
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 13
    btn.AutoButtonColor = false
    btn.Parent = tabsFrame
    corner(btn, 8)

    if tabName == currentTab then
        local indicator = Instance.new("Frame")
        indicator.Size = UDim2.new(0, 3, 0, 18)
        indicator.Position = UDim2.new(0, -1, 0.5, -9)
        indicator.BackgroundColor3 = Theme.Accent
        indicator.Name = "Indicator"
        indicator.Parent = btn
        corner(indicator, 2)
    end

    btn.MouseEnter:Connect(function()
        if currentTab ~= tabName then
            Tween:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = Theme.ElementHover, BackgroundTransparency = 0}):Play()
        end
    end)
    btn.MouseLeave:Connect(function()
        if currentTab ~= tabName then
            Tween:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = Theme.GlassLight, BackgroundTransparency = 0.5}):Play()
        end
    end)

    btn.MouseButton1Click:Connect(function()
        currentTab = tabName
        for name, b in pairs(tabButtons) do
            local active = (name == currentTab)
            b.BackgroundColor3 = active and Theme.Element or Theme.GlassLight
            b.BackgroundTransparency = active and 0 or 0.5
            b.TextColor3 = active and Theme.Text or Theme.TextDim
            local ind = b:FindFirstChild("Indicator")
            if active and not ind then
                local newInd = Instance.new("Frame")
                newInd.Size = UDim2.new(0, 3, 0, 18)
                newInd.Position = UDim2.new(0, -1, 0.5, -9)
                newInd.BackgroundColor3 = Theme.Accent
                newInd.Name = "Indicator"
                newInd.Parent = b
                corner(newInd, 2)
            elseif not active and ind then
                ind:Destroy()
            end
        end
        updateModuleList()
    end)
    tabButtons[tabName] = btn
end

-- Правая панель
local rightPanel = Instance.new("Frame")
rightPanel.Size = UDim2.new(1, -190, 1, -70)
rightPanel.Position = UDim2.new(0, 180, 0, 60)
rightPanel.BackgroundColor3 = Theme.GlassLight
rightPanel.BackgroundTransparency = 0.3
rightPanel.BorderSizePixel = 0
rightPanel.Parent = mainFrame
corner(rightPanel, 12); stroke(rightPanel, Theme.Stroke, 1, 0.8)

local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, -12, 1, -12)
scrollFrame.Position = UDim2.new(0, 6, 0, 6)
scrollFrame.BackgroundTransparency = 1
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollFrame.ScrollBarThickness = 4
scrollFrame.ScrollBarImageColor3 = Theme.Accent
scrollFrame.Parent = rightPanel

local moduleContainer = Instance.new("Frame")
moduleContainer.Size = UDim2.new(1, 0, 0, 0)
moduleContainer.BackgroundTransparency = 1
moduleContainer.Parent = scrollFrame

-- ==========================================
-- МОДАЛКА НАСТРОЕК
-- ==========================================
local settingsModal = Instance.new("Frame")
settingsModal.Size = UDim2.new(0, 300, 0, 340)
settingsModal.Position = UDim2.new(0.5, -150, 0.5, -170)
settingsModal.BackgroundColor3 = Theme.Glass
settingsModal.BackgroundTransparency = 0.1
settingsModal.BorderSizePixel = 0
settingsModal.Visible = false
settingsModal.ZIndex = 10
settingsModal.Parent = gui
corner(settingsModal, 14); stroke(settingsModal, Theme.Accent, 1.5, 0.5)
gradient(settingsModal, Theme.Glass, Theme.Background, 135)

local settingsTitle = Instance.new("TextLabel")
settingsTitle.Size = UDim2.new(1, -50, 0, 30)
settingsTitle.Position = UDim2.new(0, 14, 0, 10)
settingsTitle.BackgroundTransparency = 1
settingsTitle.Text = "Настройки"
settingsTitle.TextColor3 = Theme.Text
settingsTitle.Font = Enum.Font.GothamBold
settingsTitle.TextSize = 15
settingsTitle.TextXAlignment = Enum.TextXAlignment.Left
settingsTitle.Parent = settingsModal

local settingsClose = Instance.new("TextButton")
settingsClose.Size = UDim2.new(0, 28, 0, 28)
settingsClose.Position = UDim2.new(1, -38, 0, 10)
settingsClose.BackgroundColor3 = Theme.Danger
settingsClose.Text = "✕"
settingsClose.TextColor3 = Theme.Text
settingsClose.Font = Enum.Font.GothamBold
settingsClose.TextSize = 12
settingsClose.AutoButtonColor = false
settingsClose.Parent = settingsModal
corner(settingsClose, 6)
settingsClose.MouseButton1Click:Connect(function() settingsModal.Visible = false end)

local settingsContent = Instance.new("ScrollingFrame")
settingsContent.Size = UDim2.new(1, -20, 1, -55)
settingsContent.Position = UDim2.new(0, 10, 0, 46)
settingsContent.BackgroundTransparency = 1
settingsContent.ScrollBarThickness = 3
settingsContent.ScrollBarImageColor3 = Theme.Accent
settingsContent.CanvasSize = UDim2.new(0, 0, 0, 0)
settingsContent.Parent = settingsModal

-- ==========================================
-- КОМПОНЕНТЫ НАСТРОЕК (Glass)
-- ==========================================
local function createSlider(parent, text, min, max, default, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -10, 0, 44)
    container.BackgroundTransparency = 1
    container.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -40, 0, 16)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Theme.Text
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = container

    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0, 40, 0, 16)
    valueLabel.Position = UDim2.new(1, -40, 0, 0)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = tostring(default)
    valueLabel.TextColor3 = Theme.Accent
    valueLabel.Font = Enum.Font.GothamBold
    valueLabel.TextSize = 12
    valueLabel.Parent = container

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, 0, 0, 6)
    bar.Position = UDim2.new(0, 0, 0, 24)
    bar.BackgroundColor3 = Theme.Element
    bar.Parent = container
    corner(bar, 3)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Theme.Accent
    fill.Parent = bar
    corner(fill, 3)
    gradient(fill, Theme.Accent, Theme.Accent2, 0)

    local dragging = false
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local rel = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            local val = math.floor(min + (max - min) * rel)
            fill.Size = UDim2.new(rel, 0, 1, 0)
            valueLabel.Text = tostring(val)
            callback(val)
        end
    end)
end

local function createCheckbox(parent, text, default, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -10, 0, 30)
    container.BackgroundTransparency = 1
    container.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -34, 1, 0)
    label.Position = UDim2.new(0, 26, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Theme.Text
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = container

    local box = Instance.new("TextButton")
    box.Size = UDim2.new(0, 20, 0, 20)
    box.Position = UDim2.new(0, 0, 0.5, -10)
    box.BackgroundColor3 = default and Theme.Accent or Theme.Element
    box.Text = default and "✓" or ""
    box.TextColor3 = Theme.Text
    box.Font = Enum.Font.GothamBold
    box.TextSize = 11
    box.AutoButtonColor = false
    box.Parent = container
    corner(box, 5)

    box.MouseButton1Click:Connect(function()
        local state = not (box.Text == "✓")
        Tween:Create(box, TweenInfo.new(0.12), {BackgroundColor3 = state and Theme.Accent or Theme.Element}):Play()
        box.Text = state and "✓" or ""
        callback(state)
    end)
end

local function createColorPicker(parent, text, default, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -10, 0, 64)
    container.BackgroundTransparency = 1
    container.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 16)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Theme.Text
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = container

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, 0, 0, 32)
    scroll.Position = UDim2.new(0, 0, 0, 20)
    scroll.BackgroundTransparency = 1
    scroll.CanvasSize = UDim2.new(0, 0, 0, 34)
    scroll.ScrollBarThickness = 2
    scroll.ScrollBarImageColor3 = Theme.Accent
    scroll.Parent = container

    local colors = {
        Color3.fromRGB(255, 0, 0), Color3.fromRGB(0, 0, 255),
        Color3.fromRGB(0, 255, 0), Color3.fromRGB(255, 255, 0),
        Color3.fromRGB(150, 0, 255), Color3.fromRGB(255, 100, 200),
        Color3.fromRGB(255, 150, 0), Color3.fromRGB(255, 255, 255),
    }
    local x = 0
    for _, c in ipairs(colors) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 28, 0, 28)
        btn.Position = UDim2.new(0, x, 0, 0)
        btn.BackgroundColor3 = c
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.Parent = scroll
        corner(btn, 6); stroke(btn, Theme.Stroke, 1, 0.3)
        btn.MouseButton1Click:Connect(function() callback(c) end)
        x = x + 34
    end
end

local function createDropdown(parent, text, options, default, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -10, 0, 44)
    container.BackgroundTransparency = 1
    container.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 16)
    label.Text = text .. ": " .. tostring(default)
    label.TextColor3 = Theme.Text
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = container

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 24)
    btn.Position = UDim2.new(0, 0, 0, 20)
    btn.BackgroundColor3 = Theme.Element
    btn.Text = "Выбрать"
    btn.TextColor3 = Theme.Text
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 12
    btn.AutoButtonColor = false
    btn.Parent = container
    corner(btn, 6)

    local drop = Instance.new("Frame")
    drop.Size = UDim2.new(1, 0, 0, #options * 26)
    drop.Position = UDim2.new(0, 0, 0, 46)
    drop.BackgroundColor3 = Theme.GlassLight
    drop.BackgroundTransparency = 0.1
    drop.BorderSizePixel = 0
    drop.Visible = false
    drop.ZIndex = 5
    drop.Parent = container
    corner(drop, 6); stroke(drop, Theme.Stroke, 1, 0.7)

    for i, opt in ipairs(options) do
        local ob = Instance.new("TextButton")
        ob.Size = UDim2.new(1, 0, 0, 26)
        ob.Position = UDim2.new(0, 0, 0, (i - 1) * 26)
        ob.BackgroundColor3 = Theme.GlassLight
        ob.BackgroundTransparency = 0.5
        ob.Text = opt
        ob.TextColor3 = Theme.Text
        ob.Font = Enum.Font.GothamMedium
        ob.TextSize = 12
        ob.AutoButtonColor = false
        ob.ZIndex = 6
        ob.Parent = drop
        ob.MouseEnter:Connect(function()
            Tween:Create(ob, TweenInfo.new(0.1), {BackgroundColor3 = Theme.ElementHover, BackgroundTransparency = 0}):Play()
        end)
        ob.MouseLeave:Connect(function()
            Tween:Create(ob, TweenInfo.new(0.1), {BackgroundColor3 = Theme.GlassLight, BackgroundTransparency = 0.5}):Play()
        end)
        ob.MouseButton1Click:Connect(function()
            label.Text = text .. ": " .. opt
            drop.Visible = false
            callback(opt)
        end)
    end

    btn.MouseButton1Click:Connect(function() drop.Visible = not drop.Visible end)
end

-- ==========================================
-- ФУНКЦИИ (с приоритетом таргета)
-- ==========================================
local functions = {
    Combat = {
        ["Attack Aura"] = {
            desc = "Приоритетный таргет: кого ударил — тот в фокусе.",
            settings = {radius = 30},
            enabled = false,
            -- ПРИОРИТЕТНЫЙ ТАРГЕТ
            priorityTarget = nil,
            lastHitTime = 0
        },
    },
    Movement = {
        ["Speed"] = {desc = "Изменяет скорость.", settings = {speed = 16}, enabled = false},
        ["Super Jump"] = {desc = "Изменяет силу прыжка.", settings = {power = 50}, enabled = false},
    },
    Player = {
        ["Auto Buff"] = {desc = "Кидает баффы (разработка).", settings = {cooldown = 5}, enabled = false},
        ["Auto Eat"] = {desc = "Ест еду (разработка).", settings = {foodType = "Any"}, enabled = false},
        ["Auto Leave"] = {desc = "Кидает перл (разработка).", settings = {hp = 30}, enabled = false},
    },
    Misc = {},
    Visuals = {
        ["Custom Sky"] = {desc = "Меняет цвет неба.", settings = {color = Color3.new(0, 1, 1)}, enabled = false},
        ["ESP"] = {desc = "Подсвечивает игроков.", settings = {color = Color3.new(1, 1, 0)}, enabled = false},
        ["Target ESP"] = {desc = "Летают штуки.", settings = {mode = "Мечи", color = Color3.new(1, 0.5, 0)}, enabled = false},
        ["Target HUD"] = {desc = "Инфо о таргете.", settings = {color = Color3.new(1, 1, 1)}, enabled = false},
        ["Optimization"] = {desc = "Оптимизация.", settings = {textures = true, lighting = false}, enabled = false},
    }
}

-- ==========================================
-- РЕНДЕР СПИСКА (с оптимизацией кэша)
-- ==========================================
local cardCache = {}

function updateModuleList()
    for _, child in ipairs(moduleContainer:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    cardCache = {}

    local tabFuncs = functions[currentTab]
    local y = 0
    local has = false

    for name, data in pairs(tabFuncs) do
        has = true
        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, -8, 0, 52)
        card.Position = UDim2.new(0, 4, 0, y)
        card.BackgroundColor3 = Theme.GlassLight
        card.BackgroundTransparency = 0.4
        card.BorderSizePixel = 0
        card.Parent = moduleContainer
        corner(card, 10); stroke(card, Theme.Stroke, 1, 0.8)

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(0.55, 0, 0, 18)
        nameLabel.Position = UDim2.new(0, 12, 0, 6)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = name
        nameLabel.TextColor3 = Theme.Text
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextSize = 13
        nameLabel.Parent = card

        local descLabel = Instance.new("TextLabel")
        descLabel.Size = UDim2.new(0.6, 0, 0, 14)
        descLabel.Position = UDim2.new(0, 12, 0, 26)
        descLabel.BackgroundTransparency = 1
        descLabel.Text = data.desc
        descLabel.TextColor3 = Theme.TextDim
        descLabel.TextXAlignment = Enum.TextXAlignment.Left
        descLabel.Font = Enum.Font.Gotham
        descLabel.TextSize = 10
        descLabel.Parent = card

        local gearBtn = Instance.new("TextButton")
        gearBtn.Size = UDim2.new(0, 24, 0, 24)
        gearBtn.Position = UDim2.new(1, -92, 0.5, -12)
        gearBtn.BackgroundColor3 = Theme.Element
        gearBtn.Text = "⚙"
        gearBtn.TextColor3 = Theme.TextDim
        gearBtn.Font = Enum.Font.GothamBold
        gearBtn.TextSize = 12
        gearBtn.AutoButtonColor = false
        gearBtn.Parent = card
        corner(gearBtn, 6)
        gearBtn.MouseEnter:Connect(function()
            Tween:Create(gearBtn, TweenInfo.new(0.1), {TextColor3 = Theme.Accent, BackgroundColor3 = Theme.ElementHover}):Play()
        end)
        gearBtn.MouseLeave:Connect(function()
            Tween:Create(gearBtn, TweenInfo.new(0.1), {TextColor3 = Theme.TextDim, BackgroundColor3 = Theme.Element}):Play()
        end)

        local toggle = Instance.new("TextButton")
        toggle.Size = UDim2.new(0, 46, 0, 24)
        toggle.Position = UDim2.new(1, -62, 0.5, -12)
        toggle.BackgroundColor3 = data.enabled and Theme.Success or Theme.Element
        toggle.Text = data.enabled and "ON" or "OFF"
        toggle.TextColor3 = Theme.Text
        toggle.Font = Enum.Font.GothamBold
        toggle.TextSize = 10
        toggle.AutoButtonColor = false
        toggle.Parent = card
        corner(toggle, 12)

        toggle.MouseButton1Click:Connect(function()
            data.enabled = not data.enabled
            Tween:Create(toggle, TweenInfo.new(0.15), {
                BackgroundColor3 = data.enabled and Theme.Success or Theme.Element
            }):Play()
            toggle.Text = data.enabled and "ON" or "OFF"
        end)

        gearBtn.MouseButton1Click:Connect(function()
            settingsModal.Visible = true
            settingsTitle.Text = "Настройки: " .. name
            for _, c in ipairs(settingsContent:GetChildren()) do c:Destroy() end
            local sy = 0
            for sName, sVal in pairs(data.settings) do
                if sName == "color" then
                    createColorPicker(settingsContent, "Цвет", sVal, function(c) data.settings.color = c end)
                    sy = sy + 64
                elseif sName == "mode" then
                    createDropdown(settingsContent, "Режим", {"Мечи", "Призраки", "Кольцо"}, sVal, function(o) data.settings.mode = o end)
                    sy = sy + 48
                elseif type(sVal) == "number" then
                    createSlider(settingsContent, sName, 1, 100, sVal, function(v) data.settings[sName] = v end)
                    sy = sy + 48
                elseif type(sVal) == "boolean" then
                    createCheckbox(settingsContent, sName, sVal, function(s) data.settings[sName] = s end)
                    sy = sy + 32
                end
            end
            settingsContent.CanvasSize = UDim2.new(0, 0, 0, sy)
        end)

        cardCache[name] = {card = card, toggle = toggle}
        y = y + 58
    end

    if not has then
        local empty = Instance.new("TextLabel")
        empty.Size = UDim2.new(1, 0, 0, 60)
        empty.BackgroundTransparency = 1
        empty.Text = "Функции появятся в следующем обновлении ;("
        empty.TextColor3 = Theme.TextDim
        empty.Font = Enum.Font.Gotham
        empty.TextSize = 12
        empty.Parent = moduleContainer
        y = 60
    end
    moduleContainer.Size = UDim2.new(1, 0, 0, y)
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, y)
end

-- ==========================================
-- HUD / WATERMARK (оптимизированный)
-- ==========================================
local hudGui = createScreenGui("wexHUD")
local watermark = Instance.new("Frame")
watermark.Size = UDim2.new(0, 290, 0, 26)
watermark.Position = UDim2.new(0, 12, 0, 12)
watermark.BackgroundColor3 = Theme.Glass
watermark.BackgroundTransparency = 0.2
watermark.Parent = hudGui
corner(watermark, 8); stroke(watermark, Theme.Accent, 1, 0.5)
gradient(watermark, Theme.Accent, Theme.Accent2, 0).Transparency = NumberSequence.new(0.85)

createWexsideLogo(watermark, 16).Position = UDim2.new(0, 8, 0.5, -8)

local wmText = Instance.new("TextLabel")
wmText.Size = UDim2.new(1, -30, 1, 0)
wmText.Position = UDim2.new(0, 30, 0, 0)
wmText.BackgroundTransparency = 1
wmText.Text = "WEXSIDE LIQUID"
wmText.TextColor3 = Theme.Text
wmText.Font = Enum.Font.GothamBold
wmText.TextSize = 11
wmText.TextXAlignment = Enum.TextXAlignment.Left
wmText.Parent = watermark

-- Оптимизация FPS счетчика
local fpsAccum, fpsFrames = 0, 0
local lastUpdate = 0
RunService.RenderStepped:Connect(function(dt)
    fpsAccum = fpsAccum + dt
    fpsFrames = fpsFrames + 1
    if fpsAccum >= 0.5 then
        local fps = math.floor(fpsFrames / fpsAccum)
        wmText.Text = string.format("WEXSIDE LIQUID  |  %d FPS", fps)
        fpsAccum, fpsFrames = 0, 0
    end
end)

-- ==========================================
-- ЛОГИКА: ПРИОРИТЕТНЫЙ ТАРГЕТ ATTACK AURA
-- ==========================================
local targetEntity = nil
local attackAura = functions.Combat["Attack Aura"]
local lastClickTime = 0

-- Отслеживание клика (удар) для установки приоритета
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        lastClickTime = tick()
        -- Если есть цель в радиусе — ставим приоритет
        if attackAura.enabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local closest = nil
            local dist = attackAura.settings.radius
            local myPos = LocalPlayer.Character.HumanoidRootPart.Position
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
                    local d = (p.Character.HumanoidRootPart.Position - myPos).Magnitude
                    if d < dist then
                        dist = d
                        closest = p
                    end
                end
            end
            if closest then
                attackAura.priorityTarget = closest
                attackAura.lastHitTime = tick()
            end
        end
    end
end)

-- Основной цикл Attack Aura с приоритетом
task.spawn(function()
    while true do
        task.wait(0.05) -- Оптимизация: 20 тиков в секунду вместо каждого кадра
        if attackAura.enabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local myPos = LocalPlayer.Character.HumanoidRootPart.Position
            local target = nil
            
            -- Проверяем приоритетного таргета
            if attackAura.priorityTarget and attackAura.priorityTarget.Character then
                local pt = attackAura.priorityTarget
                local ptHrp = pt.Character:FindFirstChild("HumanoidRootPart")
                local ptHum = pt.Character:FindFirstChild("Humanoid")
                if ptHrp and ptHum and ptHum.Health > 0 then
                    local d = (ptHrp.Position - myPos).Magnitude
                    -- Если цель в радиусе и не прошло 5 секунд с последнего удара
                    if d <= attackAura.settings.radius and (tick() - attackAura.lastHitTime) < 5 then
                        target = pt
                    else
                        attackAura.priorityTarget = nil
                    end
                else
                    attackAura.priorityTarget = nil
                end
            end
            
            -- Если нет приоритета, ищем ближайшего
            if not target then
                local closest = nil
                local dist = attackAura.settings.radius
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
                        local d = (p.Character.HumanoidRootPart.Position - myPos).Magnitude
                        if d < dist then
                            dist = d
                            closest = p
                        end
                    end
                end
                target = closest
            end
            
            if target then
                targetEntity = target
                local targetPos = target.Character.HumanoidRootPart.Position
                LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.lookAt(myPos, targetPos)
                Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, targetPos)
                if LocalPlayer.Character.Humanoid then
                    LocalPlayer.Character.Humanoid.AutoRotate = false
                end
            end
        else
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
                LocalPlayer.Character.Humanoid.AutoRotate = true
            end
        end
    end
end)

-- ==========================================
-- ОПТИМИЗАЦИЯ: SPEED/JUMP (кэширование)
-- ==========================================
local speedFunc = functions.Movement["Speed"]
local jumpFunc = functions.Movement["Super Jump"]

RunService.Heartbeat:Connect(function()
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChild("Humanoid")
        if hum then
            hum.WalkSpeed = speedFunc.enabled and speedFunc.settings.speed or 16
            hum.JumpPower = jumpFunc.enabled and jumpFunc.settings.power or 50
        end
    end
end)

-- ==========================================
-- ОПТИМИЗАЦИЯ: CUSTOM SKY
-- ==========================================
local oldAmbient, oldOutdoor
local skyFunc = functions.Visuals["Custom Sky"]

RunService.Heartbeat:Connect(function()
    if skyFunc.enabled then
        if not oldAmbient then
            oldAmbient = Lighting.Ambient
            oldOutdoor = Lighting.OutdoorAmbient
        end
        Lighting.Ambient = skyFunc.settings.color
        Lighting.OutdoorAmbient = skyFunc.settings.color
    elseif oldAmbient then
        Lighting.Ambient = oldAmbient
        Lighting.OutdoorAmbient = oldOutdoor
        oldAmbient = nil
        oldOutdoor = nil
    end
end)

-- ==========================================
-- ОПТИМИЗАЦИЯ: ESP (кэш highlight)
-- ==========================================
local espFunc = functions.Visuals["ESP"]
local espCache = {}

RunService.Heartbeat:Connect(function()
    if espFunc.enabled then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local h = espCache[p]
                if not h or not h.Parent then
                    h = Instance.new("Highlight")
                    h.Name = "wexESP"
                    h.OutlineColor = espFunc.settings.color
                    h.FillTransparency = 0.5
                    h.Parent = p.Character
                    espCache[p] = h
                end
                h.FillColor = espFunc.settings.color
                h.OutlineColor = espFunc.settings.color
            end
        end
    else
        for p, h in pairs(espCache) do
            if h and h.Parent then h:Destroy() end
            espCache[p] = nil
        end
    end
end)

-- ==========================================
-- ОПТИМИЗАЦИЯ: TARGET ESP (лимит партов)
-- ==========================================
local targetParts = {}
local targetEspFunc = functions.Visuals["Target ESP"]
local MAX_PARTS = 32
local partPool = {}

-- Предсоздание пула партов для оптимизации
for i = 1, MAX_PARTS do
    local p = Instance.new("Part")
    p.Size = Vector3.new(0.1, 0.1, 0.1)
    p.Anchored = true
    p.CanCollide = false
    p.Material = Enum.Material.Neon
    p.Parent = nil
    table.insert(partPool, p)
end

RunService.RenderStepped:Connect(function()
    -- Скрываем все парты из пула
    for _, p in ipairs(partPool) do
        if p.Parent then p.Parent = nil end
    end

    if not (targetEspFunc.enabled and targetEntity and targetEntity.Character) then return end
    local hrp = targetEntity.Character:FindFirstChild("HumanoidRootPart")
    local head = targetEntity.Character:FindFirstChild("Head")
    if not (hrp and head) then return end

    local mode = targetEspFunc.settings.mode
    local t = tick()
    local height = (head.Position - hrp.Position).Magnitude
    local center = hrp.Position + Vector3.new(0, height * 0.5, 0)
    local color = targetEspFunc.settings.color
    local count = 0

    if mode == "Мечи" then
        for i = 1, 8 do
            if count >= MAX_PARTS then break end
            count = count + 1
            local a = (i / 8) * math.pi * 2 + t * 2
            local pos = center + Vector3.new(math.cos(a) * 1.5, math.sin(t * 3 + i) * 0.2, math.sin(a) * 1.5)
            local p = partPool[count]
            p.Size = Vector3.new(0.15, 0.8, 0.15)
            p.CFrame = CFrame.lookAt(pos, center)
            p.Color = color
            p.Material = Enum.Material.Neon
            p.Parent = Workspace
        end
    elseif mode == "Призраки" then
        for i = 1, 10 do
            if count >= MAX_PARTS then break end
            count = count + 1
            local a = (i / 10) * math.pi * 2 + t * 1.5
            local pos = center + Vector3.new(math.cos(a) * 1.2, math.sin(t * 1.8 + i) * 0.8, math.sin(a) * 1.2)
            local p = partPool[count]
            p.Shape = Enum.PartType.Ball
            p.Size = Vector3.new(0.3, 0.3, 0.3)
            p.Position = pos
            p.Color = color
            p.Material = Enum.Material.ForceField
            p.Transparency = 0.5
            p.Parent = Workspace
        end
    elseif mode == "Кольцо" then
        for i = 1, 32 do
            if count >= MAX_PARTS then break end
            count = count + 1
            local a = (i / 32) * math.pi * 2 + t * 3
            local pos = hrp.Position + Vector3.new(math.cos(a) * 1.8, math.sin(t * 2 + i) * 0.1, math.sin(a) * 1.8)
            local p = partPool[count]
            p.Shape = Enum.PartType.Block
            p.Size = Vector3.new(0.1, 0.1, 0.1)
            p.Position = pos
            p.Color = color
            p.Material = Enum.Material.Neon
            p.Transparency = 0
            p.Parent = Workspace
        end
    end
end)

-- ==========================================
-- ФИНАЛЬНЫЕ ПРИВЯЗКИ (фикс закрытия)
-- ==========================================
updateModuleList()

local function toggleMenu()
    gui.Enabled = not gui.Enabled
    toggleButton.Visible = not gui.Enabled
end

toggleButton.MouseButton1Click:Connect(toggleMenu)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        toggleMenu()
    end
end)