-- Wexside Liquid Glass v3.2 | Author: Shrikxx | Swill Way
-- v3.2 FIX: forward-declare updateModuleList, sword-логика выше рендера,
--           защита resetSwordOffset, корректный порядок объявлений.
-- Меню открывается по кнопке и по RightShift. Sword Offset работает.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = Workspace.CurrentCamera

-- ==========================================
-- ТЕМА
-- ==========================================
local Theme = {
    Background   = Color3.fromRGB(8, 8, 14),
    Glass        = Color3.fromRGB(18, 18, 28),
    GlassLight   = Color3.fromRGB(28, 28, 42),
    Element      = Color3.fromRGB(40, 40, 58),
    ElementHover = Color3.fromRGB(56, 56, 80),
    Accent       = Color3.fromRGB(138, 92, 246),
    Accent2      = Color3.fromRGB(79, 70, 229),
    Accent3      = Color3.fromRGB(236, 72, 153),
    Text         = Color3.fromRGB(245, 245, 255),
    TextDim      = Color3.fromRGB(140, 140, 165),
    Success      = Color3.fromRGB(34, 197, 94),
    Warning      = Color3.fromRGB(250, 204, 21),
    Danger       = Color3.fromRGB(239, 68, 68),
    Stroke       = Color3.fromRGB(255, 255, 255),
}

local Tween = TweenService
local TI_Fast   = TweenInfo.new(0.14, Enum.EasingStyle.Quad,  Enum.EasingDirection.Out)
local TI_Smooth = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local TI_Bounce = TweenInfo.new(0.42, Enum.EasingStyle.Back,  Enum.EasingDirection.Out)

-- ==========================================
-- ЗВУКИ
-- ==========================================
local function createUISound(id, vol)
    local s = Instance.new("Sound")
    s.SoundId = "rbxassetid://" .. id
    s.Volume = vol or 0.3
    s.Parent = SoundService
    return s
end
local sfx = {
    hover  = createUISound("12221967", 0.08),
    click  = createUISound("12221969", 0.15),
    toggle = createUISound("12221967", 0.18),
}
local function playSfx(name)
    local s = sfx[name]
    if s then
        local c = s:Clone(); c.Parent = SoundService; c:Play()
        task.delay(1, function() c:Destroy() end)
    end
end

-- ==========================================
-- ХЕЛПЕРЫ
-- ==========================================
local function corner(parent, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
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

local function gradient(parent, c1, c2, rot, trans)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2)
    g.Rotation = rot or 45
    if trans then g.Transparency = trans end
    g.Parent = parent
    return g
end

local function createScreenGui(name, order)
    local gui = Instance.new("ScreenGui")
    gui.Name = name
    gui.ResetOnSpawn = false
    gui.DisplayOrder = order or 999999
    gui.IgnoreGuiInset = true
    local ok = pcall(function() gui.Parent = CoreGui end)
    if not ok then gui.Parent = PlayerGui end
    return gui
end

local function createWexsideLogo(parent, size, zindex)
    local baseZ = zindex or ((parent.ZIndex or 1) + 1)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(0, size, 0, size)
    f.BackgroundTransparency = 1
    f.ZIndex = baseZ
    f.Parent = parent
    local function part(pos, sz, rot, z, c1, c2)
        local p = Instance.new("Frame")
        p.Size = UDim2.new(sz[1], 0, sz[2], 0)
        p.Position = UDim2.new(pos[1], 0, pos[2], 0)
        p.Rotation = rot
        p.BackgroundColor3 = c1
        p.ZIndex = z
        p.Parent = f
        corner(p, 4)
        gradient(p, c1, c2, rot)
    end
    part({0.325,0.05}, {0.35,0.35}, 45, baseZ+1, Theme.Accent, Theme.Accent2)
    part({0.1,0.3}, {0.35,0.5}, -20, baseZ+1, Theme.Accent, Theme.Accent2)
    part({0.55,0.3}, {0.35,0.5}, 20, baseZ+1, Theme.Accent, Theme.Accent2)
    part({0.425,0.4}, {0.15,0.2}, 0, baseZ+1, Theme.Accent2, Theme.Accent)
    return f
end

-- ==========================================
-- ТУЛТИП
-- ==========================================
local tooltipGui = createScreenGui("wexTooltip", 1000002)
local tooltip = Instance.new("Frame")
tooltip.Size = UDim2.new(0, 150, 0, 26)
tooltip.BackgroundColor3 = Theme.Background
tooltip.BackgroundTransparency = 0.1
tooltip.Visible = false
tooltip.ZIndex = 9999
tooltip.Parent = tooltipGui
corner(tooltip, 6); stroke(tooltip, Theme.Accent, 1, 0.3)
local tooltipText = Instance.new("TextLabel")
tooltipText.Size = UDim2.new(1, -12, 1, 0)
tooltipText.Position = UDim2.new(0, 6, 0, 0)
tooltipText.BackgroundTransparency = 1
tooltipText.Text = ""
tooltipText.TextColor3 = Theme.Text
tooltipText.Font = Enum.Font.GothamMedium
tooltipText.TextSize = 11
tooltipText.ZIndex = 10000
tooltipText.Parent = tooltip
local function attachTooltip(element, text)
    element.MouseEnter:Connect(function()
        tooltipText.Text = text
        local width = math.max(80, #text * 7 + 16)
        tooltip.Size = UDim2.new(0, width, 0, 26)
        tooltip.Position = UDim2.new(0, element.AbsolutePosition.X, 0, element.AbsolutePosition.Y - 30)
        tooltip.Visible = true
    end)
    element.MouseLeave:Connect(function() tooltip.Visible = false end)
end

-- ==========================================
-- BLUR
-- ==========================================
local blurEffect = Instance.new("BlurEffect")
blurEffect.Size = 0
blurEffect.Parent = Lighting

-- ==========================================
-- КНОПКА ВЫЗОВА
-- ==========================================
local buttonGui = createScreenGui("wexButtonGui", 1000000)
local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(0, 56, 0, 56)
toggleButton.Position = UDim2.new(1, -76, 0, 22)
toggleButton.BackgroundColor3 = Theme.Glass
toggleButton.BackgroundTransparency = 0.1
toggleButton.Text = ""
toggleButton.AutoButtonColor = false
toggleButton.Active = true
toggleButton.ZIndex = 10
toggleButton.Parent = buttonGui
corner(toggleButton, 28)
local btnStroke = stroke(toggleButton, Theme.Accent, 2, 0.2)
gradient(toggleButton, Theme.Accent, Theme.Accent2, 45, NumberSequence.new(0.75))
local glow = Instance.new("Frame")
glow.Size = UDim2.new(1, 14, 1, 14)
glow.Position = UDim2.new(0, -7, 0, -7)
glow.BackgroundColor3 = Theme.Accent
glow.BackgroundTransparency = 0.85
glow.ZIndex = 9
glow.Parent = toggleButton
corner(glow, 35)
createWexsideLogo(toggleButton, 32, 12).Position = UDim2.new(0.5, -16, 0.5, -16)

task.spawn(function()
    while toggleButton.Parent do
        Tween:Create(glow, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {BackgroundTransparency = 0.95}):Play()
        task.wait(1.2)
        Tween:Create(glow, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {BackgroundTransparency = 0.78}):Play()
        task.wait(1.2)
    end
end)

local draggingBtn, dragMoved = false, false
local dragStartBtn, startPosBtn
local DRAG_THRESHOLD = 6
toggleButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingBtn = true; dragMoved = false
        dragStartBtn = input.Position; startPosBtn = toggleButton.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if not draggingBtn then return end
    if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
    local delta = input.Position - dragStartBtn
    if not dragMoved and (math.abs(delta.X) > DRAG_THRESHOLD or math.abs(delta.Y) > DRAG_THRESHOLD) then dragMoved = true end
    if dragMoved then
        toggleButton.Position = UDim2.new(startPosBtn.X.Scale, startPosBtn.X.Offset + delta.X, startPosBtn.Y.Scale, startPosBtn.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then draggingBtn = false end
end)
toggleButton.MouseEnter:Connect(function()
    playSfx("hover")
    Tween:Create(toggleButton, TI_Fast, {Size = UDim2.new(0, 62, 0, 62), BackgroundTransparency = 0}):Play()
    Tween:Create(btnStroke, TI_Fast, {Transparency = 0, Thickness = 2.5}):Play()
end)
toggleButton.MouseLeave:Connect(function()
    Tween:Create(toggleButton, TI_Fast, {Size = UDim2.new(0, 56, 0, 56), BackgroundTransparency = 0.1}):Play()
    Tween:Create(btnStroke, TI_Fast, {Transparency = 0.2, Thickness = 2}):Play()
end)

-- ==========================================
-- ГЛАВНОЕ ОКНО
-- ==========================================
local gui = createScreenGui("wexMain", 999998)
gui.Enabled = false

local MIN_W, MIN_H = 480, 340
local MAX_W, MAX_H = 1100, 720
local currentW, currentH = 680, 480

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, currentW, 0, currentH)
mainFrame.Position = UDim2.new(0.5, -currentW/2, 0.5, -currentH/2)
mainFrame.BackgroundColor3 = Theme.Glass
mainFrame.BackgroundTransparency = 0.08
mainFrame.BorderSizePixel = 0
mainFrame.Parent = gui
corner(mainFrame, 18)
stroke(mainFrame, Theme.Accent, 1.5, 0.4)
gradient(mainFrame, Theme.Glass, Theme.Background, 135)
mainFrame.Active = true; mainFrame.Draggable = true

task.spawn(function()
    local angle = 0
    while mainFrame.Parent do
        task.wait(0.05)
        angle = (angle + 3) % 360
        local g = mainFrame:FindFirstChildOfClass("UIGradient")
        if g then g.Rotation = angle end
    end
end)

-- Ресайз
local resizeHandle = Instance.new("TextButton")
resizeHandle.Size = UDim2.new(0, 20, 0, 20)
resizeHandle.Position = UDim2.new(1, -24, 1, -24)
resizeHandle.BackgroundTransparency = 1
resizeHandle.Text = ""
resizeHandle.ZIndex = 100
resizeHandle.Parent = mainFrame
for i = 1, 3 do
    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 4, 0, 4)
    dot.Position = UDim2.new(1, -6 - i*5, 1, -6 - i*5)
    dot.BackgroundColor3 = Theme.Accent
    dot.BackgroundTransparency = 0.3 + i*0.1
    dot.ZIndex = 101
    dot.Parent = mainFrame
    corner(dot, 2)
end
local resizing = false
local resizeStart, startSize
resizeHandle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        resizing = true; resizeStart = input.Position; startSize = mainFrame.AbsoluteSize
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if not resizing then return end
    if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
    local delta = input.Position - resizeStart
    local newW = math.clamp(startSize.X + delta.X, MIN_W, MAX_W)
    local newH = math.clamp(startSize.Y + delta.Y, MIN_H, MAX_H)
    mainFrame.Size = UDim2.new(0, newW, 0, newH)
    currentW, currentH = newW, newH
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then resizing = false end
end)

-- Топ-бар
local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 56)
topBar.BackgroundColor3 = Theme.GlassLight
topBar.BackgroundTransparency = 0.2
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame
corner(topBar, 18); stroke(topBar, Theme.Stroke, 1, 0.85)
local topGrad = Instance.new("UIGradient")
topGrad.Color = ColorSequence.new(Theme.Accent, Theme.Accent2)
topGrad.Rotation = 0
topGrad.Transparency = NumberSequence.new(0.92)
topGrad.Parent = topBar

local topBarBottom = Instance.new("Frame")
topBarBottom.Size = UDim2.new(1, 0, 0, 18)
topBarBottom.Position = UDim2.new(0, 0, 1, -18)
topBarBottom.BackgroundColor3 = Theme.GlassLight
topBarBottom.BackgroundTransparency = 0.2
topBarBottom.BorderSizePixel = 0
topBarBottom.ZIndex = topBar.ZIndex
topBarBottom.Parent = topBar

createWexsideLogo(topBar, 30, 5).Position = UDim2.new(0, 18, 0.5, -15)

local logoText = Instance.new("TextLabel")
logoText.Size = UDim2.new(0, 220, 0, 24)
logoText.Position = UDim2.new(0, 58, 0.5, -12)
logoText.BackgroundTransparency = 1
logoText.Text = "WEXSIDE"
logoText.TextColor3 = Theme.Text
logoText.Font = Enum.Font.GothamBold
logoText.TextSize = 18
logoText.TextXAlignment = Enum.TextXAlignment.Left
logoText.ZIndex = 5
logoText.Parent = topBar

local versionTag = Instance.new("TextLabel")
versionTag.Size = UDim2.new(0, 60, 0, 18)
versionTag.Position = UDim2.new(0, 150, 0.5, -9)
versionTag.BackgroundColor3 = Theme.Accent
versionTag.BackgroundTransparency = 0.7
versionTag.Text = "v3.2"
versionTag.TextColor3 = Theme.Text
versionTag.Font = Enum.Font.GothamBold
versionTag.TextSize = 10
versionTag.ZIndex = 5
versionTag.Parent = topBar
corner(versionTag, 6); stroke(versionTag, Theme.Accent, 1, 0.4)

local searchBox = Instance.new("Frame")
searchBox.Size = UDim2.new(0, 200, 0, 32)
searchBox.Position = UDim2.new(0.5, -30, 0.5, -16)
searchBox.BackgroundColor3 = Theme.Background
searchBox.BackgroundTransparency = 0.4
searchBox.ZIndex = 5
searchBox.Parent = topBar
corner(searchBox, 8); stroke(searchBox, Theme.Stroke, 1, 0.85)
local searchIcon = Instance.new("TextLabel")
searchIcon.Size = UDim2.new(0, 24, 1, 0)
searchIcon.Position = UDim2.new(0, 6, 0, 0)
searchIcon.BackgroundTransparency = 1
searchIcon.Text = "🔍"
searchIcon.TextColor3 = Theme.TextDim
searchIcon.TextSize = 12
searchIcon.ZIndex = 6
searchIcon.Parent = searchBox
local searchInput = Instance.new("TextBox")
searchInput.Size = UDim2.new(1, -34, 1, 0)
searchInput.Position = UDim2.new(0, 30, 0, 0)
searchInput.BackgroundTransparency = 1
searchInput.PlaceholderText = "Поиск функций..."
searchInput.PlaceholderColor3 = Theme.TextDim
searchInput.Text = ""
searchInput.TextColor3 = Theme.Text
searchInput.Font = Enum.Font.GothamMedium
searchInput.TextSize = 12
searchInput.TextXAlignment = Enum.TextXAlignment.Left
searchInput.ClearTextOnFocus = false
searchInput.ZIndex = 6
searchInput.Parent = searchBox

local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 28, 0, 28)
minimizeBtn.Position = UDim2.new(1, -76, 0.5, -14)
minimizeBtn.BackgroundColor3 = Theme.Warning
minimizeBtn.BackgroundTransparency = 0.3
minimizeBtn.Text = "–"
minimizeBtn.TextColor3 = Theme.Text
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.TextSize = 14
minimizeBtn.AutoButtonColor = false
minimizeBtn.ZIndex = 5
minimizeBtn.Parent = topBar
corner(minimizeBtn, 8)
local minimized = false
minimizeBtn.MouseButton1Click:Connect(function()
    playSfx("click")
    minimized = not minimized
    if minimized then mainFrame.Size = UDim2.new(0, currentW, 0, 56)
    else mainFrame.Size = UDim2.new(0, currentW, 0, currentH) end
end)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -40, 0.5, -14)
closeBtn.BackgroundColor3 = Theme.Danger
closeBtn.BackgroundTransparency = 0.3
closeBtn.Text = "✕"
closeBtn.TextColor3 = Theme.Text
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.AutoButtonColor = false
closeBtn.ZIndex = 5
closeBtn.Parent = topBar
corner(closeBtn, 8)
closeBtn.MouseEnter:Connect(function()
    playSfx("hover")
    Tween:Create(closeBtn, TI_Fast, {BackgroundTransparency = 0}):Play()
end)
closeBtn.MouseLeave:Connect(function()
    Tween:Create(closeBtn, TI_Fast, {BackgroundTransparency = 0.3}):Play()
end)
closeBtn.MouseButton1Click:Connect(function()
    playSfx("click")
    gui.Enabled = false
    toggleButton.Visible = true
    Tween:Create(blurEffect, TI_Smooth, {Size = 0}):Play()
end)

-- Левая панель
local leftPanel = Instance.new("Frame")
leftPanel.Size = UDim2.new(0, 180, 1, -76)
leftPanel.Position = UDim2.new(0, 10, 0, 66)
leftPanel.BackgroundColor3 = Theme.GlassLight
leftPanel.BackgroundTransparency = 0.4
leftPanel.BorderSizePixel = 0
leftPanel.Parent = mainFrame
corner(leftPanel, 14); stroke(leftPanel, Theme.Stroke, 1, 0.85)

local tabsFrame = Instance.new("Frame")
tabsFrame.Size = UDim2.new(1, -16, 1, -20)
tabsFrame.Position = UDim2.new(0, 8, 0, 10)
tabsFrame.BackgroundTransparency = 1
tabsFrame.Parent = leftPanel

-- Правая панель (нужна до updateModuleList)
local rightPanel = Instance.new("Frame")
rightPanel.Size = UDim2.new(1, -210, 1, -76)
rightPanel.Position = UDim2.new(0, 200, 0, 66)
rightPanel.BackgroundColor3 = Theme.GlassLight
rightPanel.BackgroundTransparency = 0.4
rightPanel.BorderSizePixel = 0
rightPanel.Parent = mainFrame
corner(rightPanel, 14); stroke(rightPanel, Theme.Stroke, 1, 0.85)

local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, -14, 1, -14)
scrollFrame.Position = UDim2.new(0, 7, 0, 7)
scrollFrame.BackgroundTransparency = 1
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollFrame.ScrollBarThickness = 4
scrollFrame.ScrollBarImageColor3 = Theme.Accent
scrollFrame.ScrollBarImageTransparency = 0.3
scrollFrame.ScrollingDirection = Enum.ScrollingDirection.Y
scrollFrame.Parent = rightPanel

local moduleContainer = Instance.new("Frame")
moduleContainer.Size = UDim2.new(1, 0, 0, 0)
moduleContainer.BackgroundTransparency = 1
moduleContainer.Parent = scrollFrame

-- Модалка настроек
local settingsModal = Instance.new("Frame")
settingsModal.Size = UDim2.new(0, 320, 0, 400)
settingsModal.Position = UDim2.new(0.5, -160, 0.5, -200)
settingsModal.BackgroundColor3 = Theme.Background
settingsModal.BackgroundTransparency = 0.05
settingsModal.BorderSizePixel = 0
settingsModal.Visible = false
settingsModal.ZIndex = 50
settingsModal.Parent = gui
corner(settingsModal, 14); stroke(settingsModal, Theme.Accent, 1.5, 0.3)
gradient(settingsModal, Theme.Glass, Theme.Background, 135)
settingsModal.Active = true; settingsModal.Draggable = true

local settingsTitle = Instance.new("TextLabel")
settingsTitle.Size = UDim2.new(1, -50, 0, 32)
settingsTitle.Position = UDim2.new(0, 16, 0, 12)
settingsTitle.BackgroundTransparency = 1
settingsTitle.Text = "Настройки"
settingsTitle.TextColor3 = Theme.Text
settingsTitle.Font = Enum.Font.GothamBold
settingsTitle.TextSize = 15
settingsTitle.TextXAlignment = Enum.TextXAlignment.Left
settingsTitle.ZIndex = 51
settingsTitle.Parent = settingsModal

local settingsClose = Instance.new("TextButton")
settingsClose.Size = UDim2.new(0, 26, 0, 26)
settingsClose.Position = UDim2.new(1, -38, 0, 15)
settingsClose.BackgroundColor3 = Theme.Danger
settingsClose.BackgroundTransparency = 0.3
settingsClose.Text = "✕"
settingsClose.TextColor3 = Theme.Text
settingsClose.Font = Enum.Font.GothamBold
settingsClose.TextSize = 12
settingsClose.AutoButtonColor = false
settingsClose.ZIndex = 51
settingsClose.Parent = settingsModal
corner(settingsClose, 6)
settingsClose.MouseButton1Click:Connect(function()
    playSfx("click")
    settingsModal.Visible = false
end)

local settingsContent = Instance.new("ScrollingFrame")
settingsContent.Size = UDim2.new(1, -24, 1, -60)
settingsContent.Position = UDim2.new(0, 12, 0, 50)
settingsContent.BackgroundTransparency = 1
settingsContent.ScrollBarThickness = 3
settingsContent.ScrollBarImageColor3 = Theme.Accent
settingsContent.CanvasSize = UDim2.new(0, 0, 0, 0)
settingsContent.ZIndex = 51
settingsContent.Parent = settingsModal

-- ==========================================
-- КОМПОНЕНТЫ НАСТРОЕК
-- ==========================================
local function createSlider(parent, text, min, max, default, callback, step)
    step = step or 1
    local c = Instance.new("Frame")
    c.Size = UDim2.new(1, -8, 0, 48)
    c.BackgroundTransparency = 1
    c.ZIndex = 52
    c.Parent = parent
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -50, 0, 16)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Theme.Text
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 52
    label.Parent = c
    local vL = Instance.new("TextLabel")
    vL.Size = UDim2.new(0, 44, 0, 16)
    vL.Position = UDim2.new(1, -44, 0, 0)
    vL.BackgroundColor3 = Theme.Accent
    vL.BackgroundTransparency = 0.85
    vL.Text = tostring(default)
    vL.TextColor3 = Theme.Accent
    vL.Font = Enum.Font.GothamBold
    vL.TextSize = 11
    vL.ZIndex = 52
    vL.Parent = c
    corner(vL, 4)
    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, 0, 0, 6)
    bar.Position = UDim2.new(0, 0, 0, 28)
    bar.BackgroundColor3 = Theme.Element
    bar.ZIndex = 52
    bar.Parent = c
    corner(bar, 3)
    local fill = Instance.new("Frame")
    local r = (default - min) / (max - min)
    fill.Size = UDim2.new(r, 0, 1, 0)
    fill.BackgroundColor3 = Theme.Accent
    fill.ZIndex = 52
    fill.Parent = bar
    corner(fill, 3); gradient(fill, Theme.Accent, Theme.Accent3, 0)
    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 12, 0, 12)
    knob.Position = UDim2.new(r, -6, 0.5, -6)
    knob.BackgroundColor3 = Theme.Text
    knob.ZIndex = 53
    knob.Parent = bar
    corner(knob, 6); stroke(knob, Theme.Accent, 2, 0)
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
            local val = min + (max - min) * rel
            val = math.floor(val / step + 0.5) * step
            val = math.clamp(val, min, max)
            fill.Size = UDim2.new((val - min) / (max - min), 0, 1, 0)
            knob.Position = UDim2.new((val - min) / (max - min), -6, 0.5, -6)
            vL.Text = tostring(val)
            callback(val)
        end
    end)
end

local function createCheckbox(parent, text, default, callback)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(1, -8, 0, 32)
    c.BackgroundTransparency = 1
    c.ZIndex = 52
    c.Parent = parent
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -34, 1, 0)
    label.Position = UDim2.new(0, 28, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Theme.Text
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 52
    label.Parent = c
    local box = Instance.new("TextButton")
    box.Size = UDim2.new(0, 20, 0, 20)
    box.Position = UDim2.new(0, 0, 0.5, -10)
    box.BackgroundColor3 = default and Theme.Accent or Theme.Element
    box.Text = default and "✓" or ""
    box.TextColor3 = Theme.Text
    box.Font = Enum.Font.GothamBold
    box.TextSize = 11
    box.AutoButtonColor = false
    box.ZIndex = 52
    box.Parent = c
    corner(box, 5)
    box.MouseButton1Click:Connect(function()
        playSfx("click")
        local state = not (box.Text == "✓")
        Tween:Create(box, TI_Fast, {BackgroundColor3 = state and Theme.Accent or Theme.Element}):Play()
        box.Text = state and "✓" or ""
        callback(state)
    end)
end

local function createColorPicker(parent, text, default, callback)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(1, -8, 0, 64)
    c.BackgroundTransparency = 1
    c.ZIndex = 52
    c.Parent = parent
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 16)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Theme.Text
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 52
    label.Parent = c
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, 0, 0, 32)
    scroll.Position = UDim2.new(0, 0, 0, 20)
    scroll.BackgroundTransparency = 1
    scroll.CanvasSize = UDim2.new(0, 0, 0, 34)
    scroll.ScrollBarThickness = 2
    scroll.ScrollBarImageColor3 = Theme.Accent
    scroll.ZIndex = 52
    scroll.Parent = c
    local colors = {
        Color3.fromRGB(255,0,0), Color3.fromRGB(0,0,255), Color3.fromRGB(0,255,0),
        Color3.fromRGB(255,255,0), Color3.fromRGB(150,0,255), Color3.fromRGB(255,100,200),
        Color3.fromRGB(255,150,0), Color3.fromRGB(255,255,255), Color3.fromRGB(0,255,255),
        Color3.fromRGB(100,255,100),
    }
    local x = 0
    for _, col in ipairs(colors) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 28, 0, 28)
        btn.Position = UDim2.new(0, x, 0, 0)
        btn.BackgroundColor3 = col
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.ZIndex = 53
        btn.Parent = scroll
        corner(btn, 6); stroke(btn, Theme.Stroke, 1, 0.3)
        btn.MouseButton1Click:Connect(function()
            playSfx("click")
            callback(col)
        end)
        x = x + 34
    end
end

local function createDropdown(parent, text, options, default, callback)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(1, -8, 0, 46)
    c.BackgroundTransparency = 1
    c.ZIndex = 52
    c.Parent = parent
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 16)
    label.Text = text .. ": " .. tostring(default)
    label.TextColor3 = Theme.Text
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 52
    label.Parent = c
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 26)
    btn.Position = UDim2.new(0, 0, 0, 20)
    btn.BackgroundColor3 = Theme.Element
    btn.Text = "Выбрать ▾"
    btn.TextColor3 = Theme.Text
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 12
    btn.AutoButtonColor = false
    btn.ZIndex = 52
    btn.Parent = c
    corner(btn, 6)
    local drop = Instance.new("Frame")
    drop.Size = UDim2.new(1, 0, 0, #options * 28)
    drop.Position = UDim2.new(0, 0, 0, 48)
    drop.BackgroundColor3 = Theme.GlassLight
    drop.BackgroundTransparency = 0.05
    drop.BorderSizePixel = 0
    drop.Visible = false
    drop.ZIndex = 60
    drop.Parent = c
    corner(drop, 8); stroke(drop, Theme.Stroke, 1, 0.7)
    for i, opt in ipairs(options) do
        local ob = Instance.new("TextButton")
        ob.Size = UDim2.new(1, 0, 0, 28)
        ob.Position = UDim2.new(0, 0, 0, (i - 1) * 28)
        ob.BackgroundColor3 = Theme.GlassLight
        ob.BackgroundTransparency = 1
        ob.Text = opt
        ob.TextColor3 = Theme.Text
        ob.Font = Enum.Font.GothamMedium
        ob.TextSize = 12
        ob.AutoButtonColor = false
        ob.ZIndex = 61
        ob.Parent = drop
        ob.MouseEnter:Connect(function()
            playSfx("hover")
            Tween:Create(ob, TI_Fast, {BackgroundColor3 = Theme.ElementHover, BackgroundTransparency = 0}):Play()
        end)
        ob.MouseLeave:Connect(function()
            Tween:Create(ob, TI_Fast, {BackgroundColor3 = Theme.GlassLight, BackgroundTransparency = 1}):Play()
        end)
        ob.MouseButton1Click:Connect(function()
            playSfx("click")
            label.Text = text .. ": " .. opt
            drop.Visible = false
            callback(opt)
        end)
    end
    btn.MouseButton1Click:Connect(function()
        playSfx("click")
        drop.Visible = not drop.Visible
    end)
end

local function createActionButton(parent, text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -8, 0, 32)
    btn.BackgroundColor3 = Theme.Accent
    btn.BackgroundTransparency = 0.2
    btn.Text = text
    btn.TextColor3 = Theme.Text
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.AutoButtonColor = false
    btn.ZIndex = 52
    btn.Parent = parent
    corner(btn, 8); stroke(btn, Theme.Accent, 1, 0.3)
    btn.MouseEnter:Connect(function()
        playSfx("hover")
        Tween:Create(btn, TI_Fast, {BackgroundTransparency = 0}):Play()
    end)
    btn.MouseLeave:Connect(function()
        Tween:Create(btn, TI_Fast, {BackgroundTransparency = 0.2}):Play()
    end)
    btn.MouseButton1Click:Connect(function()
        playSfx("click")
        callback()
    end)
end

-- ==========================================
-- ФУНКЦИИ
-- ==========================================
local functions = {
    Combat = {
        ["Attack Aura"] = {
            desc = "Автоудар + приоритет на того, кого ударил.",
            settings = {radius = 30},
            enabled = false,
            priorityTarget = nil, lastHitTime = 0
        },
        ["Sword Offset"] = {
            desc = "Меняет позицию меча в руке.",
            settings = {x = 0, y = 0, z = 0, rx = 0, ry = 0, rz = 0},
            enabled = false,
        },
    },
    Movement = {
        ["Speed"] = {desc = "Изменяет скорость передвижения.", settings = {speed = 16}, enabled = false},
        ["Super Jump"] = {desc = "Изменяет силу прыжка.", settings = {power = 50}, enabled = false},
        ["Fly"] = {desc = "Полёт (WASD + Space/Ctrl).", settings = {speed = 50}, enabled = false},
    },
    Player = {
        ["Auto Buff"] = {desc = "Кидает баффы.", settings = {cooldown = 5}, enabled = false},
        ["Auto Eat"] = {desc = "Автоматически ест еду.", settings = {foodType = "Any"}, enabled = false},
        ["Auto Leave"] = {desc = "Кидает перл при низком HP.", settings = {hp = 30}, enabled = false},
    },
    Misc = {
        ["Fullbright"] = {desc = "Убирает тьму.", settings = {brightness = 3}, enabled = false},
        ["Anti AFK"] = {desc = "Не кикает за неактивность.", settings = {interval = 60}, enabled = false},
    },
    Visuals = {
        ["Custom Sky"] = {desc = "Меняет цвет неба.", settings = {color = Color3.new(0, 1, 1)}, enabled = false},
        ["ESP"] = {desc = "Подсвечивает игроков.", settings = {color = Color3.new(1, 1, 0)}, enabled = false},
        ["Target ESP"] = {desc = "Летают штуки вокруг цели.", settings = {mode = "Мечи", color = Color3.new(1, 0.5, 0)}, enabled = false},
        ["Target HUD"] = {desc = "Инфо о таргете.", settings = {color = Color3.new(1, 1, 1)}, enabled = false},
        ["Optimization"] = {desc = "Реальная оптимизация (кэш + очистка).", settings = {textures = true, effects = false, particles = false}, enabled = false},
    }
}

-- ==========================================
-- SWORD OFFSET (выше рендера!)
-- ==========================================
local swordFunc = functions.Combat["Sword Offset"]

local function getGrip()
    local char = LocalPlayer.Character
    if not char then return nil end
    local rightHand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
    if not rightHand then return nil end
    local grip = rightHand:FindFirstChild("RightGrip")
    if grip and (grip:IsA("Motor6D") or grip:IsA("Weld")) then return grip end
    for _, m in ipairs(rightHand:GetChildren()) do
        if m:IsA("Motor6D") and m.Name:lower():find("grip") then return m end
    end
    return nil
end

local function buildOffsetCFrame(s)
    return CFrame.new(s.x / 10, s.y / 10, s.z / 10)
        * CFrame.Angles(math.rad(s.rx), math.rad(s.ry), math.rad(s.rz))
end

local function applySwordOffset()
    local grip = getGrip()
    if not grip then return end
    if not grip:GetAttribute("WexOrigC0") then
        grip:SetAttribute("WexOrigC0", grip.C0)
    end
    local orig = grip:GetAttribute("WexOrigC0")
    if swordFunc.enabled then
        grip.C0 = orig * buildOffsetCFrame(swordFunc.settings)
    else
        grip.C0 = orig
    end
end

-- forward declare updateModuleList ПЕРЕД resetSwordOffset
local updateModuleList

local function resetSwordOffset()
    swordFunc.settings.x = 0; swordFunc.settings.y = 0; swordFunc.settings.z = 0
    swordFunc.settings.rx = 0; swordFunc.settings.ry = 0; swordFunc.settings.rz = 0
    local grip = getGrip()
    if grip and grip:GetAttribute("WexOrigC0") then
        grip.C0 = grip:GetAttribute("WexOrigC0")
    end
    if updateModuleList and currentTab == "Combat" then updateModuleList() end
end

local function hookCharacter(char)
    local rightHand = char:WaitForChild("RightHand", 5) or char:WaitForChild("Right Arm", 5)
    if not rightHand then return end
    rightHand.ChildAdded:Connect(function(child)
        if child.Name == "RightGrip" or (child:IsA("Motor6D") and child.Name:lower():find("grip")) then
            task.wait(0.05)
            if swordFunc.enabled then applySwordOffset() end
        end
    end)
end

if LocalPlayer.Character then hookCharacter(LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(hookCharacter)

RunService.Heartbeat:Connect(function()
    if swordFunc.enabled then applySwordOffset() end
end)

-- ==========================================
-- РЕНДЕР СПИСКА (объявление через присвоение)
-- ==========================================
local currentSearch = ""
local currentTab = "Combat"

updateModuleList = function()
    for _, ch in ipairs(moduleContainer:GetChildren()) do
        if ch:IsA("Frame") then ch:Destroy() end
    end
    local tabFuncs = functions[currentTab]
    local y = 0
    local has = false
    local query = string.lower(currentSearch)

    for name, data in pairs(tabFuncs) do
        if query == "" or string.find(string.lower(name), query, 1, true) or string.find(string.lower(data.desc), query, 1, true) then
            has = true
            local card = Instance.new("Frame")
            card.Size = UDim2.new(1, -8, 0, 62)
            card.Position = UDim2.new(0, 4, 0, y)
            card.BackgroundColor3 = Theme.GlassLight
            card.BackgroundTransparency = 0.5
            card.BorderSizePixel = 0
            card.Parent = moduleContainer
            corner(card, 12); stroke(card, Theme.Stroke, 1, 0.85)

            local activityBar = Instance.new("Frame")
            activityBar.Size = UDim2.new(0, 3, 0, data.enabled and 34 or 0)
            activityBar.Position = UDim2.new(0, 0, 0.5, data.enabled and -17 or 0)
            activityBar.BackgroundColor3 = Theme.Accent
            activityBar.Name = "ActivityBar"
            activityBar.Parent = card
            corner(activityBar, 2)
            if data.enabled then
                card.BackgroundTransparency = 0.35
                gradient(activityBar, Theme.Accent, Theme.Accent3, 90)
            end

            local nameLabel = Instance.new("TextLabel")
            nameLabel.Size = UDim2.new(0.55, 0, 0, 18)
            nameLabel.Position = UDim2.new(0, 14, 0, 8)
            nameLabel.BackgroundTransparency = 1
            nameLabel.Text = name
            nameLabel.TextColor3 = Theme.Text
            nameLabel.TextXAlignment = Enum.TextXAlignment.Left
            nameLabel.Font = Enum.Font.GothamBold
            nameLabel.TextSize = 13
            nameLabel.Parent = card

            local descLabel = Instance.new("TextLabel")
            descLabel.Size = UDim2.new(0.6, 0, 0, 14)
            descLabel.Position = UDim2.new(0, 14, 0, 32)
            descLabel.BackgroundTransparency = 1
            descLabel.Text = data.desc
            descLabel.TextColor3 = Theme.TextDim
            descLabel.TextXAlignment = Enum.TextXAlignment.Left
            descLabel.Font = Enum.Font.Gotham
            descLabel.TextSize = 10
            descLabel.Parent = card

            local gearBtn = Instance.new("TextButton")
            gearBtn.Size = UDim2.new(0, 26, 0, 26)
            gearBtn.Position = UDim2.new(1, -102, 0.5, -13)
            gearBtn.BackgroundColor3 = Theme.Element
            gearBtn.Text = "⚙"
            gearBtn.TextColor3 = Theme.TextDim
            gearBtn.Font = Enum.Font.GothamBold
            gearBtn.TextSize = 13
            gearBtn.AutoButtonColor = false
            gearBtn.ZIndex = 5
            gearBtn.Parent = card
            corner(gearBtn, 8)
            attachTooltip(gearBtn, "Настройки")
            gearBtn.MouseEnter:Connect(function()
                playSfx("hover")
                Tween:Create(gearBtn, TI_Fast, {TextColor3 = Theme.Accent, BackgroundColor3 = Theme.ElementHover}):Play()
            end)
            gearBtn.MouseLeave:Connect(function()
                Tween:Create(gearBtn, TI_Fast, {TextColor3 = Theme.TextDim, BackgroundColor3 = Theme.Element}):Play()
            end)

            local toggle = Instance.new("TextButton")
            toggle.Size = UDim2.new(0, 52, 0, 26)
            toggle.Position = UDim2.new(1, -70, 0.5, -13)
            toggle.BackgroundColor3 = data.enabled and Theme.Success or Theme.Element
            toggle.Text = data.enabled and "ON" or "OFF"
            toggle.TextColor3 = Theme.Text
            toggle.Font = Enum.Font.GothamBold
            toggle.TextSize = 10
            toggle.AutoButtonColor = false
            toggle.ZIndex = 5
            toggle.Parent = card
            corner(toggle, 13)

            toggle.MouseButton1Click:Connect(function()
                playSfx("toggle")
                data.enabled = not data.enabled
                Tween:Create(toggle, TI_Fast, {BackgroundColor3 = data.enabled and Theme.Success or Theme.Element}):Play()
                toggle.Text = data.enabled and "ON" or "OFF"
                if data.enabled then
                    Tween:Create(activityBar, TI_Smooth, {Size = UDim2.new(0, 3, 0, 34), Position = UDim2.new(0, 0, 0.5, -17)}):Play()
                    Tween:Create(card, TI_Smooth, {BackgroundTransparency = 0.35}):Play()
                else
                    Tween:Create(activityBar, TI_Smooth, {Size = UDim2.new(0, 3, 0, 0), Position = UDim2.new(0, 0, 0.5, 0)}):Play()
                    Tween:Create(card, TI_Smooth, {BackgroundTransparency = 0.5}):Play()
                    if data == swordFunc then resetSwordOffset() end
                end
            end)

            card.MouseEnter:Connect(function()
                if not data.enabled then Tween:Create(card, TI_Fast, {BackgroundTransparency = 0.35}):Play() end
            end)
            card.MouseLeave:Connect(function()
                if not data.enabled then Tween:Create(card, TI_Fast, {BackgroundTransparency = 0.5}):Play() end
            end)

            gearBtn.MouseButton1Click:Connect(function()
                playSfx("click")
                settingsModal.Visible = true
                settingsTitle.Text = "Настройки: " .. name
                for _, cc in ipairs(settingsContent:GetChildren()) do cc:Destroy() end
                local sy = 0
                local hasS = false

                for sName, sVal in pairs(data.settings) do
                    hasS = true
                    if sName == "color" then
                        createColorPicker(settingsContent, "Цвет", sVal, function(c) data.settings.color = c end)
                        sy = sy + 68
                    elseif sName == "mode" then
                        createDropdown(settingsContent, "Режим", {"Мечи", "Призраки", "Кольцо"}, sVal, function(o) data.settings.mode = o end)
                        sy = sy + 52
                    elseif type(sVal) == "number" then
                        local min, max, step = 1, 100, 1
                        if data == swordFunc then
                            if sName == "x" or sName == "y" or sName == "z" then
                                min, max, step = -50, 50, 1
                            elseif sName == "rx" or sName == "ry" or sName == "rz" then
                                min, max, step = -180, 180, 5
                            end
                        end
                        createSlider(settingsContent, sName, min, max, sVal, function(v) data.settings[sName] = v end, step)
                        sy = sy + 52
                    elseif type(sVal) == "boolean" then
                        createCheckbox(settingsContent, sName, sVal, function(s) data.settings[sName] = s end)
                        sy = sy + 36
                    end
                end

                if data == swordFunc then
                    sy = sy + 40
                    createActionButton(settingsContent, "🔄 Сбросить", function()
                        resetSwordOffset()
                        settingsModal.Visible = false
                    end)
                end

                if not hasS and data ~= swordFunc then
                    local e = Instance.new("TextLabel")
                    e.Size = UDim2.new(1, 0, 0, 40)
                    e.BackgroundTransparency = 1
                    e.Text = "Нет настроек"
                    e.TextColor3 = Theme.TextDim
                    e.Font = Enum.Font.Gotham
                    e.TextSize = 12
                    e.ZIndex = 52
                    e.Parent = settingsContent
                    sy = 40
                end
                settingsContent.CanvasSize = UDim2.new(0, 0, 0, sy)
            end)

            y = y + 68
        end
    end
    if not has then
        local e = Instance.new("TextLabel")
        e.Size = UDim2.new(1, 0, 0, 80)
        e.BackgroundTransparency = 1
        e.Text = query ~= "" and "Ничего не найдено" or "Функции появятся в следующем обновлении ;("
        e.TextColor3 = Theme.TextDim
        e.Font = Enum.Font.Gotham
        e.TextSize = 12
        e.Parent = moduleContainer
        y = 80
    end
    moduleContainer.Size = UDim2.new(1, 0, 0, y)
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, y)
end

-- ==========================================
-- ТАБЫ (после updateModuleList!)
-- ==========================================
local tabIcons = {Combat = "⚔", Movement = "🏃", Player = "👤", Misc = "🎲", Visuals = "👁"}
local tabs = {"Combat", "Movement", "Player", "Misc", "Visuals"}
local tabButtons = {}

for i, tabName in ipairs(tabs) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 42)
    btn.Position = UDim2.new(0, 0, 0, (i - 1) * 48)
    btn.BackgroundColor3 = (tabName == currentTab) and Theme.Element or Theme.GlassLight
    btn.BackgroundTransparency = (tabName == currentTab) and 0 or 1
    btn.Text = "  " .. (tabIcons[tabName] or "") .. "  " .. tabName
    btn.TextColor3 = (tabName == currentTab) and Theme.Text or Theme.TextDim
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.AutoButtonColor = false
    btn.Parent = tabsFrame
    corner(btn, 10)
    if tabName == currentTab then
        local ind = Instance.new("Frame")
        ind.Size = UDim2.new(0, 4, 0, 22)
        ind.Position = UDim2.new(0, -1, 0.5, -11)
        ind.BackgroundColor3 = Theme.Accent
        ind.Name = "Indicator"
        ind.Parent = btn
        corner(ind, 2)
    end
    btn.MouseEnter:Connect(function()
        playSfx("hover")
        if currentTab ~= tabName then
            Tween:Create(btn, TI_Fast, {BackgroundColor3 = Theme.ElementHover, BackgroundTransparency = 0.3, TextColor3 = Theme.Text}):Play()
        end
    end)
    btn.MouseLeave:Connect(function()
        if currentTab ~= tabName then
            Tween:Create(btn, TI_Fast, {BackgroundColor3 = Theme.GlassLight, BackgroundTransparency = 1, TextColor3 = Theme.TextDim}):Play()
        end
    end)
    btn.MouseButton1Click:Connect(function()
        if currentTab == tabName then return end
        playSfx("click")
        currentTab = tabName
        for name, b in pairs(tabButtons) do
            local active = (name == currentTab)
            Tween:Create(b, TI_Fast, {
                BackgroundColor3 = active and Theme.Element or Theme.GlassLight,
                BackgroundTransparency = active and 0 or 1,
                TextColor3 = active and Theme.Text or Theme.TextDim,
            }):Play()
            local ind = b:FindFirstChild("Indicator")
            if active and not ind then
                local n = Instance.new("Frame")
                n.Size = UDim2.new(0, 4, 0, 22)
                n.Position = UDim2.new(0, -1, 0.5, -11)
                n.BackgroundColor3 = Theme.Accent
                n.Name = "Indicator"
                n.Parent = b
                corner(n, 2)
            elseif not active and ind then
                ind:Destroy()
            end
        end
        updateModuleList()
    end)
    tabButtons[tabName] = btn
end

searchInput:GetPropertyChangedSignal("Text"):Connect(function()
    currentSearch = searchInput.Text
    if updateModuleList then updateModuleList() end
end)

-- ==========================================
-- WATERMARK
-- ==========================================
local hudGui = createScreenGui("wexHUD", 999997)
local watermark = Instance.new("Frame")
watermark.Size = UDim2.new(0, 300, 0, 28)
watermark.Position = UDim2.new(0, 12, 0, 12)
watermark.BackgroundColor3 = Theme.Glass
watermark.BackgroundTransparency = 0.2
watermark.Parent = hudGui
corner(watermark, 10); stroke(watermark, Theme.Accent, 1, 0.4)
local wmG = Instance.new("UIGradient")
wmG.Color = ColorSequence.new(Theme.Accent, Theme.Accent2)
wmG.Rotation = 0
wmG.Transparency = NumberSequence.new(0.85)
wmG.Parent = watermark
createWexsideLogo(watermark, 18, 3).Position = UDim2.new(0, 8, 0.5, -9)
local wmText = Instance.new("TextLabel")
wmText.Size = UDim2.new(1, -34, 1, 0)
wmText.Position = UDim2.new(0, 32, 0, 0)
wmText.BackgroundTransparency = 1
wmText.Text = "WEXSIDE LIQUID"
wmText.TextColor3 = Theme.Text
wmText.Font = Enum.Font.GothamBold
wmText.TextSize = 11
wmText.TextXAlignment = Enum.TextXAlignment.Left
wmText.ZIndex = 3
wmText.Parent = watermark
local fpsAccum, fpsFrames = 0, 0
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
-- ATTACK AURA
-- ==========================================
local targetEntity = nil
local attackAura = functions.Combat["Attack Aura"]

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if attackAura.enabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local closest, dist = nil, attackAura.settings.radius
            local myPos = LocalPlayer.Character.HumanoidRootPart.Position
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
                    local d = (p.Character.HumanoidRootPart.Position - myPos).Magnitude
                    if d < dist then dist = d; closest = p end
                end
            end
            if closest then
                attackAura.priorityTarget = closest
                attackAura.lastHitTime = tick()
            end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.05)
        local char = LocalPlayer.Character
        if attackAura.enabled and char and char:FindFirstChild("HumanoidRootPart") then
            local myPos = char.HumanoidRootPart.Position
            local target = nil
            if attackAura.priorityTarget and attackAura.priorityTarget.Character then
                local pt = attackAura.priorityTarget
                local ptHrp = pt.Character:FindFirstChild("HumanoidRootPart")
                local ptHum = pt.Character:FindFirstChild("Humanoid")
                if ptHrp and ptHum and ptHum.Health > 0 then
                    local d = (ptHrp.Position - myPos).Magnitude
                    if d <= attackAura.settings.radius and (tick() - attackAura.lastHitTime) < 5 then
                        target = pt
                    else
                        attackAura.priorityTarget = nil
                    end
                else
                    attackAura.priorityTarget = nil
                end
            end
            if not target then
                local closest, dist = nil, attackAura.settings.radius
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
                        local d = (p.Character.HumanoidRootPart.Position - myPos).Magnitude
                        if d < dist then dist = d; closest = p end
                    end
                end
                target = closest
            end
            if target then
                targetEntity = target
                local tPos = target.Character.HumanoidRootPart.Position
                char.HumanoidRootPart.CFrame = CFrame.lookAt(myPos, tPos)
                Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, tPos)
                if char:FindFirstChild("Humanoid") then char.Humanoid.AutoRotate = false end
            end
        else
            if char and char:FindFirstChild("Humanoid") then char.Humanoid.AutoRotate = true end
        end
    end
end)

-- ==========================================
-- SPEED / JUMP / FLY
-- ==========================================
local speedFunc = functions.Movement["Speed"]
local jumpFunc = functions.Movement["Super Jump"]
local flyFunc = functions.Movement["Fly"]

local flyBodyVelocity, flyBodyGyro, flyConnection
local function stopFly()
    if flyBodyVelocity then flyBodyVelocity:Destroy() end
    if flyBodyGyro then flyBodyGyro:Destroy() end
    if flyConnection then flyConnection:Disconnect() end
    flyBodyVelocity, flyBodyGyro, flyConnection = nil, nil, nil
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("Humanoid") then char.Humanoid.PlatformStand = false end
end
local function startFly()
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChild("Humanoid")
    if not hrp or not hum then return end
    hum.PlatformStand = true
    flyBodyVelocity = Instance.new("BodyVelocity")
    flyBodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    flyBodyVelocity.Velocity = Vector3.zero
    flyBodyVelocity.Parent = hrp
    flyBodyGyro = Instance.new("BodyGyro")
    flyBodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    flyBodyGyro.P = 1000
    flyBodyGyro.CFrame = hrp.CFrame
    flyBodyGyro.Parent = hrp
    flyConnection = RunService.RenderStepped:Connect(function()
        if not flyFunc.enabled or not hrp.Parent then stopFly(); return end
        local move = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0, 1, 0) end
        if move.Magnitude > 0 then move = move.Unit end
        flyBodyVelocity.Velocity = move * flyFunc.settings.speed
        flyBodyGyro.CFrame = Camera.CFrame
    end)
end

RunService.Heartbeat:Connect(function()
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChild("Humanoid")
        if hum then
            hum.WalkSpeed = speedFunc.enabled and speedFunc.settings.speed or 16
            hum.JumpPower = jumpFunc.enabled and jumpFunc.settings.power or 50
        end
    end
    if flyFunc.enabled and not flyBodyVelocity then startFly()
    elseif not flyFunc.enabled and flyBodyVelocity then stopFly() end
end)

-- ==========================================
-- CUSTOM SKY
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
        oldAmbient, oldOutdoor = nil, nil
    end
end)

-- ==========================================
-- ESP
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
-- TARGET ESP
-- ==========================================
local targetEspFunc = functions.Visuals["Target ESP"]
local MAX_PARTS = 32
local partPool = {}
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
            p.Shape = Enum.PartType.Block
            p.Size = Vector3.new(0.15, 0.8, 0.15)
            p.CFrame = CFrame.lookAt(pos, center)
            p.Color = color; p.Material = Enum.Material.Neon; p.Transparency = 0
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
            p.Color = color; p.Material = Enum.Material.ForceField; p.Transparency = 0.5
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
            p.Color = color; p.Material = Enum.Material.Neon; p.Transparency = 0
            p.Parent = Workspace
        end
    end
end)

-- ==========================================
-- FULLBRIGHT
-- ==========================================
local fullbrightFunc = functions.Misc["Fullbright"]
local oldBrightness, oldClockTime, oldFogEnd
RunService.Heartbeat:Connect(function()
    if fullbrightFunc.enabled then
        if not oldBrightness then
            oldBrightness = Lighting.Brightness
            oldClockTime = Lighting.ClockTime
            oldFogEnd = Lighting.FogEnd
        end
        Lighting.Brightness = fullbrightFunc.settings.brightness
        Lighting.ClockTime = 12
        Lighting.FogEnd = 1e6
        Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
    elseif oldBrightness then
        Lighting.Brightness = oldBrightness
        Lighting.ClockTime = oldClockTime
        Lighting.FogEnd = oldFogEnd
        oldBrightness, oldClockTime, oldFogEnd = nil, nil, nil
    end
end)

-- ==========================================
-- ANTI-AFK
-- ==========================================
local antiAfkFunc = functions.Misc["Anti AFK"]
task.spawn(function()
    while true do
        task.wait(antiAfkFunc.enabled and antiAfkFunc.settings.interval or 60)
        if antiAfkFunc.enabled then
            pcall(function()
                local vu = game:GetService("VirtualUser")
                vu:CaptureController()
                vu:ClickButton2(Vector2.new())
            end)
        end
    end
end)

-- ==========================================
-- ОПТИМИЗАЦИЯ
-- ==========================================
local optFunc = functions.Visuals["Optimization"]
local optTextures, optEffects, optParticles = {}, {}, {}
local optConnection, optScanned = nil, false

local function optRegisterTextures(root)
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("Decal") or d:IsA("Texture") then
            if d.Transparency < 1 and not optTextures[d] then
                optTextures[d] = d.Transparency; d.Transparency = 1
            end
        end
    end
end
local function optRegisterEffects()
    for _, e in ipairs(Lighting:GetChildren()) do
        if e:IsA("PostEffect") and e.Enabled and not optEffects[e] then
            optEffects[e] = true; e.Enabled = false
        end
    end
end
local function optRegisterParticles(root)
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles") then
            if d.Enabled and not optParticles[d] then
                optParticles[d] = true; d.Enabled = false
            end
        end
    end
end
local function optEnable()
    if optScanned then return end
    optScanned = true
    if optFunc.settings.textures then optRegisterTextures(Workspace) end
    if optFunc.settings.effects then optRegisterEffects() end
    if optFunc.settings.particles then optRegisterParticles(Workspace) end
    optConnection = Workspace.DescendantAdded:Connect(function(d)
        if not optFunc.enabled then return end
        if optFunc.settings.textures and (d:IsA("Decal") or d:IsA("Texture")) then
            if d.Transparency < 1 and not optTextures[d] then
                optTextures[d] = d.Transparency; d.Transparency = 1
            end
        elseif optFunc.settings.particles and (d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles")) then
            if d.Enabled and not optParticles[d] then
                optParticles[d] = true; d.Enabled = false
            end
        end
    end)
end
local function optDisable()
    optScanned = false
    if optConnection then optConnection:Disconnect(); optConnection = nil end
    for d, t in pairs(optTextures) do
        if d and d.Parent then d.Transparency = t end
    end
    optTextures = {}
    for e in pairs(optEffects) do
        if e and e.Parent then e.Enabled = true end
    end
    optEffects = {}
    for d in pairs(optParticles) do
        if d and d.Parent then d.Enabled = true end
    end
    optParticles = {}
end
RunService.Heartbeat:Connect(function()
    if optFunc.enabled then optEnable()
    elseif optScanned then optDisable() end
end)

-- ==========================================
-- TARGET HUD
-- ==========================================
local targetHudFunc = functions.Visuals["Target HUD"]
local targetHud = Instance.new("Frame")
targetHud.Size = UDim2.new(0, 220, 0, 70)
targetHud.Position = UDim2.new(0.5, -110, 0.82, 0)
targetHud.BackgroundColor3 = Theme.Glass
targetHud.BackgroundTransparency = 0.1
targetHud.Visible = false
targetHud.Parent = hudGui
corner(targetHud, 12); stroke(targetHud, Theme.Accent, 1.5, 0.2)
gradient(targetHud, Theme.Glass, Theme.Background, 135)
local targetHudName = Instance.new("TextLabel")
targetHudName.Size = UDim2.new(1, -20, 0, 20)
targetHudName.Position = UDim2.new(0, 10, 0, 6)
targetHudName.BackgroundTransparency = 1
targetHudName.Text = "Target"
targetHudName.TextColor3 = Theme.Text
targetHudName.Font = Enum.Font.GothamBold
targetHudName.TextSize = 13
targetHudName.TextXAlignment = Enum.TextXAlignment.Left
targetHudName.Parent = targetHud
local targetHudBar = Instance.new("Frame")
targetHudBar.Size = UDim2.new(1, -20, 0, 8)
targetHudBar.Position = UDim2.new(0, 10, 0, 34)
targetHudBar.BackgroundColor3 = Theme.Element
targetHudBar.Parent = targetHud
corner(targetHudBar, 4)
local targetHudFill = Instance.new("Frame")
targetHudFill.Size = UDim2.new(1, 0, 1, 0)
targetHudFill.BackgroundColor3 = Theme.Success
targetHudFill.Parent = targetHudBar
corner(targetHudFill, 4); gradient(targetHudFill, Theme.Success, Theme.Accent, 0)
local targetHudHP = Instance.new("TextLabel")
targetHudHP.Size = UDim2.new(1, -20, 0, 14)
targetHudHP.Position = UDim2.new(0, 10, 0, 46)
targetHudHP.BackgroundTransparency = 1
targetHudHP.Text = "HP: 100"
targetHudHP.TextColor3 = Theme.TextDim
targetHudHP.Font = Enum.Font.GothamMedium
targetHudHP.TextSize = 10
targetHudHP.TextXAlignment = Enum.TextXAlignment.Left
targetHudHP.Parent = targetHud

RunService.RenderStepped:Connect(function()
    if targetHudFunc.enabled and targetEntity and targetEntity.Character then
        local hum = targetEntity.Character:FindFirstChild("Humanoid")
        if hum and hum.Health > 0 then
            targetHud.Visible = true
            targetHudName.Text = targetEntity.Name
            local ratio = hum.Health / hum.MaxHealth
            targetHudFill.Size = UDim2.new(ratio, 0, 1, 0)
            targetHudHP.Text = string.format("HP: %d / %d", math.floor(hum.Health), math.floor(hum.MaxHealth))
            targetHudFill.BackgroundColor3 = ratio > 0.5 and Theme.Success or (ratio > 0.25 and Theme.Warning or Theme.Danger)
            return
        end
    end
    targetHud.Visible = false
end)

-- ==========================================
-- ФИНАЛЬНЫЕ ПРИВЯЗКИ
-- ==========================================
updateModuleList()

local function toggleMenu()
    gui.Enabled = not gui.Enabled
    toggleButton.Visible = not gui.Enabled
    if gui.Enabled then
        Tween:Create(blurEffect, TI_Smooth, {Size = 18}):Play()
        mainFrame.Size = UDim2.new(0, currentW * 0.92, 0, currentH * 0.92)
        Tween:Create(mainFrame, TI_Bounce, {Size = UDim2.new(0, currentW, 0, currentH)}):Play()
    else
        Tween:Create(blurEffect, TI_Smooth, {Size = 0}):Play()
    end
end

toggleButton.MouseButton1Click:Connect(function()
    if dragMoved then return end
    playSfx("click")
    toggleMenu()
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then toggleMenu() end
end)
