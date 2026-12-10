
-- LocalScript в StarterPlayerScripts
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera
local scriptUnhooked = false

-- Глобальные настройки
local currentThemeColor = Color3.fromRGB(138, 43, 226) 
local activeHighlights = {}
local espTags = {}
local showESPNames = true
local showESPHealth = true
local showESPDistance = true
local showESPTagBackground = true

-- ЖЕСТКО ЗАДАННЫЕ КЛАВИШИ
local menuToggleKey = Enum.KeyCode.RightControl
local espKeybind = Enum.KeyCode.E
local aimKeybind = Enum.KeyCode.Q

-- ==========================================
-- 1. ИНТЕРФЕЙС (UI)
-- ==========================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "LYNACY"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 9999
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = player:WaitForChild("PlayerGui")

local fovCircle = Instance.new("Frame")
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Size = UDim2.new(0, 500, 0, 500) 
fovCircle.BackgroundTransparency = 1
fovCircle.Visible = false
fovCircle.Parent = screenGui
Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(1, 0)

local fovStroke = Instance.new("UIStroke")
fovStroke.Color = currentThemeColor
fovStroke.Thickness = 2
fovStroke.Transparency = 0.3
fovStroke.Parent = fovCircle

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 460, 0, 360) 
mainFrame.Position = UDim2.new(0.5, -230, 0, 50) 
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 20, 35)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = false 
mainFrame.ClipsDescendants = true 
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)

local uiScale = Instance.new("UIScale")
uiScale.Parent = mainFrame

local uiStroke = Instance.new("UIStroke", mainFrame)
uiStroke.Color = currentThemeColor
uiStroke.Thickness = 2

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 40)
header.BackgroundColor3 = currentThemeColor
header.BorderSizePixel = 0
header.Parent = mainFrame
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -62, 1, 0)
title.BackgroundTransparency = 1
title.Text = "LYNACY"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 22
title.Parent = header

local settingsBtn = Instance.new("TextButton")
settingsBtn.Name = "SettingsButton"
settingsBtn.Size = UDim2.fromOffset(42, 34)
settingsBtn.Position = UDim2.new(1, -50, 0, 7)
settingsBtn.BackgroundColor3 = Color3.fromRGB(70, 45, 115)
settingsBtn.BackgroundTransparency = 0
settingsBtn.Text = "⚙️"
settingsBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
settingsBtn.Font = Enum.Font.GothamBold
settingsBtn.TextSize = 12
settingsBtn.ZIndex = 5
Instance.new("UICorner", settingsBtn).CornerRadius = UDim.new(0, 7)
settingsBtn.Parent = header

local resizeGrip = Instance.new("TextButton")
resizeGrip.Size = UDim2.new(0, 15, 0, 15)
resizeGrip.Position = UDim2.new(1, -15, 1, -15)
resizeGrip.BackgroundTransparency = 1
resizeGrip.Text = "◢"
resizeGrip.TextColor3 = Color3.fromRGB(150, 150, 150)
resizeGrip.TextSize = 20
resizeGrip.Parent = mainFrame

-- Главная страница
local mainPage = Instance.new("Frame")
mainPage.Size = UDim2.new(1, 0, 1, -40)
mainPage.Position = UDim2.new(0, 0, 0, 40)
mainPage.BackgroundTransparency = 1
mainPage.Parent = mainFrame

local leftColumn = Instance.new("ScrollingFrame")
leftColumn.Size = UDim2.new(0.5, -15, 1, 0)
leftColumn.Position = UDim2.new(0, 10, 0, 5)
leftColumn.BackgroundTransparency = 1
leftColumn.Parent = mainPage

local rightColumn = Instance.new("ScrollingFrame")
rightColumn.Size = UDim2.new(0.5, -15, 1, 0)
rightColumn.Position = UDim2.new(0.5, 5, 0, 5)
rightColumn.BackgroundTransparency = 1
rightColumn.Parent = mainPage

local function setupColumnLayout(column)
    column.CanvasSize = UDim2.new(0, 0, 0, 0)
    column.AutomaticCanvasSize = Enum.AutomaticSize.Y
    column.ScrollingDirection = Enum.ScrollingDirection.Y
    column.ScrollBarThickness = 4
    column.ScrollBarImageColor3 = Color3.fromRGB(82, 231, 255)
    column.Active = true
    column.ClipsDescendants = true
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = column
end
setupColumnLayout(leftColumn)
setupColumnLayout(rightColumn)

-- Страница настроек
local settingsPage = Instance.new("ScrollingFrame")
settingsPage.Size = UDim2.new(1, 0, 1, -40)
settingsPage.Position = UDim2.new(0, 0, 0, 40)
settingsPage.BackgroundTransparency = 1
settingsPage.CanvasSize = UDim2.new(0, 0, 0, 0)
settingsPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
settingsPage.ScrollingDirection = Enum.ScrollingDirection.Y
settingsPage.ScrollBarThickness = 4
settingsPage.ScrollBarImageColor3 = Color3.fromRGB(82, 231, 255)
settingsPage.Active = true
settingsPage.Visible = false 
settingsPage.Parent = mainFrame

local function createSectionLabel(parent, text, order)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.95, 0, 0, 25)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(180, 100, 255)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 16
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.LayoutOrder = order
    lbl.Parent = parent
    return lbl
end

local function createButton(parent, text, order)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.95, 0, 0, 32)
    btn.BackgroundColor3 = Color3.fromRGB(45, 35, 60)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 14
    btn.LayoutOrder = order
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    return btn
end

local function createSlider(parent, text, order, defaultValuePercent)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.95, 0, 0, 20)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(200, 180, 255)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.LayoutOrder = order
    lbl.Parent = parent

    local bar = Instance.new("TextButton")
    bar.Size = UDim2.new(0.95, 0, 0, 12)
    bar.BackgroundColor3 = Color3.fromRGB(60, 50, 80)
    bar.Text = ""
    bar.LayoutOrder = order + 1
    bar.Parent = parent
    Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 6)
    
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(defaultValuePercent, 0, 1, 0)
    fill.BackgroundColor3 = currentThemeColor
    fill.BorderSizePixel = 0
    fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 6)
    
    return bar, fill, lbl
end

-- Отдельная вкладка SPIN
local spinPage = Instance.new("ScrollingFrame")
spinPage.Name = "SpinPage"
spinPage.Size = UDim2.new(1, 0, 1, -48)
spinPage.Position = UDim2.new(0, 0, 0, 48)
spinPage.BackgroundTransparency = 1
spinPage.CanvasSize = UDim2.new(0, 0, 0, 0)
spinPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
spinPage.ScrollingDirection = Enum.ScrollingDirection.Y
spinPage.ScrollBarThickness = 4
spinPage.ScrollBarImageColor3 = Color3.fromRGB(82, 231, 255)
spinPage.Active = true
spinPage.Visible = false
spinPage.Parent = mainFrame

local spinLayout = Instance.new("UIListLayout")
spinLayout.Padding = UDim.new(0, 10)
spinLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
spinLayout.SortOrder = Enum.SortOrder.LayoutOrder
spinLayout.Parent = spinPage

local spinPadding = Instance.new("UIPadding")
spinPadding.PaddingTop = UDim.new(0, 18)
spinPadding.Parent = spinPage

local spinSection = createSectionLabel(leftColumn, "🌀 SPIN", 8)
local spinToggleButton = createButton(leftColumn, "SPIN: ВЫКЛ", 9)
local spinSpeedBar, spinSpeedFill, spinSpeedLabel = createSlider(leftColumn, "Скорость вращения: 8 об/с", 10, 7/29)
local spinHint = createSectionLabel(leftColumn, "Персонаж продолжает двигаться обычным образом. Скорость вращения настраивается ползунком.", 12)
spinHint.TextWrapped = true
spinHint.TextSize = 12

-- Сборка главной
createSectionLabel(leftColumn, "ESP (Подсветка)", 1)
local espButton = createButton(leftColumn, "ESP: ВЫКЛ [E]", 2)
local enemyOnlyButton = createButton(leftColumn, "☠ ТОЛЬКО ВРАГИ: ВЫКЛ", 3)
createSectionLabel(leftColumn, "PLAYER OVERLAY", 4)
local nameTagButton = createButton(leftColumn, "Имена: ВКЛ", 5)
local healthTagButton = createButton(leftColumn, "Здоровье: ВКЛ", 6)
local distanceTagButton = createButton(leftColumn, "Дистанция: ВКЛ", 7)
local espInfoLabel = createSectionLabel(leftColumn, "NEON ESP  •  OUTLINE + TAGS", 8)
espInfoLabel.TextSize = 11

createSectionLabel(rightColumn, "AIM BOT", 1)
local aimButton = createButton(rightColumn, "AIM: ВЫКЛ [Q]", 2)
local triggerBotButton = createButton(rightColumn, "TRIGGERBOT: ВЫКЛ", 3)
local triggerDelayBar, triggerDelayFill, triggerDelayLabel = createSlider(rightColumn, "Задержка до выстрела: 0.15с", 4, 0.2222)
local aimPartButton = createButton(rightColumn, "Целиться в: Head", 6)
local lockTargetButton = createButton(rightColumn, "Держать цель: ВЫКЛ", 7)
local wallCheckButton = createButton(rightColumn, "Сквозь стены: ВЫКЛ", 8)
local teamCheckButton = createButton(rightColumn, "Team Check: ВКЛ", 9)

local fovBar, fovFill, fovLabel = createSlider(rightColumn, "Размер FOV: 250", 10, 0.5)
local smoothBar, smoothFill, smoothLabel = createSlider(rightColumn, "Плавность: 0.2", 12, 0.2)
local bhopButton = createButton(rightColumn, "BHOP: ВЫКЛ", 14)
local strafeButton = createButton(rightColumn, "STRAFE: ВЫКЛ", 15)
local bhopSpeedBar, bhopSpeedFill, bhopSpeedLabel = createSlider(rightColumn, "Скорость BHOP: 1.5x (до 10x)", 16, 0.0556)

-- Сборка настроек
local settingsLayout = Instance.new("UIListLayout")
settingsLayout.Padding = UDim.new(0, 10)
settingsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
settingsLayout.SortOrder = Enum.SortOrder.LayoutOrder
settingsLayout.Parent = settingsPage

local paddingSettings = Instance.new("UIPadding")
paddingSettings.PaddingTop = UDim.new(0, 10)
paddingSettings.Parent = settingsPage

local scaleLabel = Instance.new("TextLabel")
scaleLabel.Size = UDim2.new(0.9, 0, 0, 20)
scaleLabel.BackgroundTransparency = 1
scaleLabel.Text = "Размер меню: 100%"
scaleLabel.TextColor3 = Color3.fromRGB(200, 180, 255)
scaleLabel.Font = Enum.Font.GothamBold
scaleLabel.TextSize = 14
scaleLabel.LayoutOrder = 1
scaleLabel.Parent = settingsPage

local scaleBar = Instance.new("TextButton")
scaleBar.Size = UDim2.new(0.9, 0, 0, 15)
scaleBar.BackgroundColor3 = Color3.fromRGB(60, 50, 80)
scaleBar.Text = ""
scaleBar.LayoutOrder = 2
scaleBar.Parent = settingsPage
Instance.new("UICorner", scaleBar).CornerRadius = UDim.new(0, 6)
local scaleFill = Instance.new("Frame")
scaleFill.Size = UDim2.new(0.5, 0, 1, 0) 
scaleFill.BackgroundColor3 = currentThemeColor
scaleFill.BorderSizePixel = 0
scaleFill.Parent = scaleBar
Instance.new("UICorner", scaleFill).CornerRadius = UDim.new(0, 6)

local colorLabel = Instance.new("TextLabel")
colorLabel.Size = UDim2.new(0.9, 0, 0, 25)
colorLabel.BackgroundTransparency = 1
colorLabel.Text = "Цвет темы и ESP:"
colorLabel.TextColor3 = Color3.fromRGB(200, 180, 255)
colorLabel.Font = Enum.Font.GothamBold
colorLabel.TextSize = 14
colorLabel.TextXAlignment = Enum.TextXAlignment.Left
colorLabel.LayoutOrder = 3
colorLabel.Parent = settingsPage

local colorFrame = Instance.new("Frame")
colorFrame.Size = UDim2.new(0.9, 0, 0, 48)
colorFrame.BackgroundTransparency = 1
colorFrame.LayoutOrder = 4
colorFrame.Parent = settingsPage

local colorLayout = Instance.new("UIListLayout")
colorLayout.FillDirection = Enum.FillDirection.Horizontal
colorLayout.Padding = UDim.new(0, 10)
colorLayout.Parent = colorFrame

local colors = {
    {name = "Фиолетовый", icon = "✦", color = Color3.fromRGB(138, 43, 226)},
    {name = "Красный", icon = "♥", color = Color3.fromRGB(220, 50, 50)},
    {name = "Синий", icon = "◆", color = Color3.fromRGB(50, 100, 220)},
    {name = "Зеленый", icon = "❖", color = Color3.fromRGB(50, 200, 50)},
    {name = "Чёрный", icon = "◉", color = Color3.fromRGB(20, 20, 20)}
}

local colorButtons = {}
for i, cData in ipairs(colors) do
    local cBtn = Instance.new("TextButton")
    cBtn.Size = UDim2.new(0, 42, 0, 42)
    cBtn.BackgroundColor3 = cData.color
    cBtn.Text = cData.icon
    cBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    cBtn.TextSize = 21
    cBtn.Font = Enum.Font.GothamBold
    cBtn.AutoButtonColor = true
    cBtn.Parent = colorFrame
    Instance.new("UICorner", cBtn).CornerRadius = UDim.new(0, 12)
    local swatchStroke = Instance.new("UIStroke")
    swatchStroke.Color = Color3.fromRGB(235, 243, 255)
    swatchStroke.Thickness = 1.5
    swatchStroke.Transparency = 0.2
    swatchStroke.Parent = cBtn
    table.insert(colorButtons, cBtn)
end

local keybindButton = createButton(settingsPage, "Клавиша меню: RightControl", 5)
local espTagBackgroundButton = createButton(settingsPage, "Плашка ника: ВКЛ", 6)
local backBtn = createButton(settingsPage, "Назад", 7)
local unhookButton = createButton(settingsPage, "✖  UNHOOK — ВЫЙТИ", 8)
unhookButton.BackgroundColor3 = Color3.fromRGB(190, 35, 55)
unhookButton.TextColor3 = Color3.fromRGB(255, 245, 245)
backBtn.Size = UDim2.new(0.9, 0, 0, 35)

-- Система конфигов: имена, сохранение, загрузка и удаление.
local configSection = createSectionLabel(settingsPage, "CONFIGS  •  СОХРАНЕНИЕ НАСТРОЕК", 9)

local configNameBox = Instance.new("TextBox")
configNameBox.Name = "ConfigNameBox"
configNameBox.Size = UDim2.new(0.9, 0, 0, 34)
configNameBox.BackgroundColor3 = Color3.fromRGB(18, 23, 38)
configNameBox.BorderSizePixel = 0
configNameBox.Text = "Мой конфиг"
configNameBox.PlaceholderText = "Название конфига"
configNameBox.PlaceholderColor3 = Color3.fromRGB(145, 155, 175)
configNameBox.TextColor3 = Color3.fromRGB(255, 255, 255)
configNameBox.Font = Enum.Font.Gotham
configNameBox.TextSize = 13
configNameBox.ClearTextOnFocus = false
configNameBox.LayoutOrder = 10
configNameBox.Parent = settingsPage
Instance.new("UICorner", configNameBox).CornerRadius = UDim.new(0, 8)
local configNameStroke = Instance.new("UIStroke")
configNameStroke.Color = Color3.fromRGB(160, 104, 255)
configNameStroke.Transparency = 0.55
configNameStroke.Thickness = 1
configNameStroke.Parent = configNameBox

local configSaveButton = createButton(settingsPage, "СОХРАНИТЬ КОНФИГ", 11)
local configLoadButton = createButton(settingsPage, "ЗАГРУЗИТЬ ВЫБРАННЫЙ", 12)
local configDeleteButton = createButton(settingsPage, "УДАЛИТЬ ВЫБРАННЫЙ", 13)
local configRefreshButton = createButton(settingsPage, "ОБНОВИТЬ СПИСОК", 14)

local configList = Instance.new("ScrollingFrame")
configList.Name = "ConfigList"
configList.Size = UDim2.new(0.9, 0, 0, 96)
configList.BackgroundColor3 = Color3.fromRGB(10, 14, 25)
configList.BackgroundTransparency = 0.08
configList.BorderSizePixel = 0
configList.CanvasSize = UDim2.new(0, 0, 0, 0)
configList.AutomaticCanvasSize = Enum.AutomaticSize.Y
configList.ScrollingDirection = Enum.ScrollingDirection.Y
configList.ScrollBarThickness = 3
configList.ScrollBarImageColor3 = Color3.fromRGB(82, 231, 255)
configList.LayoutOrder = 15
configList.Parent = settingsPage
Instance.new("UICorner", configList).CornerRadius = UDim.new(0, 9)
local configListPadding = Instance.new("UIPadding")
configListPadding.PaddingTop = UDim.new(0, 5)
configListPadding.PaddingBottom = UDim.new(0, 5)
configListPadding.PaddingLeft = UDim.new(0, 5)
configListPadding.PaddingRight = UDim.new(0, 5)
configListPadding.Parent = configList
local configListLayout = Instance.new("UIListLayout")
configListLayout.Padding = UDim.new(0, 4)
configListLayout.SortOrder = Enum.SortOrder.LayoutOrder
configListLayout.Parent = configList

local configStatusLabel = Instance.new("TextLabel")
configStatusLabel.Name = "ConfigStatus"
configStatusLabel.Size = UDim2.new(0.9, 0, 0, 30)
configStatusLabel.BackgroundTransparency = 1
configStatusLabel.Text = "Конфиги сохраняются в DataStore игры."
configStatusLabel.TextColor3 = Color3.fromRGB(180, 205, 235)
configStatusLabel.Font = Enum.Font.Gotham
configStatusLabel.TextSize = 11
configStatusLabel.TextWrapped = true
configStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
configStatusLabel.LayoutOrder = 16
configStatusLabel.Parent = settingsPage


-- ==========================================
-- NEON LIQUID GLASS SKIN (только визуальная часть)
-- ==========================================
local UI_BG = Color3.fromRGB(7, 9, 16)
local UI_PANEL = Color3.fromRGB(13, 17, 29)
local UI_CARD = Color3.fromRGB(18, 23, 38)
local UI_TEXT = Color3.fromRGB(255, 255, 255)
local UI_MUTED = Color3.fromRGB(205, 218, 240)
local UI_CYAN = Color3.fromRGB(82, 231, 255)
local UI_VIOLET = Color3.fromRGB(160, 104, 255)

local function addCorner(object, radius)
    local corner = object:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = object
    return corner
end

local function addStroke(object, color, thickness, transparency)
    local stroke = object:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
    stroke.Color = color
    stroke.Thickness = thickness
    stroke.Transparency = transparency or 0
    stroke.Parent = object
    return stroke
end

local function addGradient(object, first, second, rotation)
    local gradient = object:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, first),
        ColorSequenceKeypoint.new(0.52, second),
        ColorSequenceKeypoint.new(1, first)
    })
    gradient.Rotation = rotation or 0
    gradient.Parent = object
    return gradient
end

mainFrame.ZIndex = 0
mainFrame.BackgroundColor3 = UI_BG
mainFrame.BackgroundTransparency = 0.04
mainFrame.Size = UDim2.fromOffset(570, 470)
mainFrame.Position = UDim2.new(0.5, -285, 0, 55)
addCorner(mainFrame, 18)
uiStroke.Color = UI_VIOLET
uiStroke.Thickness = 1.5
uiStroke.Transparency = 0.12
addGradient(mainFrame, Color3.fromRGB(7, 10, 19), Color3.fromRGB(17, 13, 32), 35)

-- Фоновый слой для луны и звёзд. Он находится за элементами интерфейса.
local ambient = Instance.new("Frame")
ambient.Name = "AmbientBackground"
ambient.Size = UDim2.fromScale(1, 1)
ambient.Position = UDim2.fromScale(0, 0)
ambient.BackgroundTransparency = 1
ambient.BorderSizePixel = 0
ambient.ClipsDescendants = true
ambient.Active = false
ambient.ZIndex = 0
ambient.Parent = mainFrame

-- Лунная ночь: большой полумесяц, мерцающие звёзды и мягкое свечение.
local moonGlow = Instance.new("Frame")
moonGlow.Name = "MoonGlow"
moonGlow.AnchorPoint = Vector2.new(0.5, 0.5)
moonGlow.Position = UDim2.new(0.82, 0, 0.78, 0)
moonGlow.Size = UDim2.fromOffset(190, 190)
moonGlow.BackgroundColor3 = Color3.fromRGB(113, 143, 205)
moonGlow.BackgroundTransparency = 0.94
moonGlow.BorderSizePixel = 0
moonGlow.ZIndex = 0
moonGlow.Parent = ambient
addCorner(moonGlow, 100)
addStroke(moonGlow, UI_CYAN, 2, 0.78)
local moon = Instance.new("TextLabel")
moon.Name = "MoonCrescent"
moon.BackgroundTransparency = 1
moon.AnchorPoint = Vector2.new(0.5, 0.5)
moon.Position = UDim2.new(0.80, 0, 0.77, 0)
moon.Size = UDim2.fromOffset(150, 150)
moon.Text = "☾"
moon.Font = Enum.Font.Gotham
moon.TextSize = 142
moon.TextColor3 = Color3.fromRGB(190, 214, 255)
moon.TextTransparency = 0.12
moon.TextStrokeColor3 = UI_CYAN
moon.TextStrokeTransparency = 0.72
moon.ZIndex = 0
moon.Parent = ambient
TweenService:Create(moon, TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {TextTransparency = 0.32, Rotation = 5}):Play()
for i = 1, 72 do
    local star = Instance.new("TextLabel")
    star.Name = "Star" .. i
    star.BackgroundTransparency = 1
    star.AnchorPoint = Vector2.new(0.5, 0.5)

    local x = ((i * 37) % 97) / 100
    local y = ((i * 61) % 91) / 100
    local basePosition = UDim2.new(x, 0, y, 0)
    star.Position = basePosition
    star.Size = UDim2.fromOffset(10, 10)
    star.Text = "●"
    star.Font = Enum.Font.GothamBold
    star.TextSize = 6 + (i % 3)
    star.TextColor3 = i % 2 == 0 and UI_CYAN or Color3.fromRGB(211, 199, 255)
    star.TextTransparency = 0.28 + (i % 4) * 0.09
    star.ZIndex = 0
    star.Parent = ambient

    -- Каждая точка медленно дрейфует и плавно мерцает в своём ритме.
    local driftTime = 3.8 + (i % 7) * 0.55
    local driftX = (i % 2 == 0 and 1 or -1) * (3 + (i % 4) * 1.5)
    local driftY = (i % 3 == 0 and -1 or 1) * (4 + (i % 5))
    local twinkle = TweenService:Create(
        star,
        TweenInfo.new(driftTime, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        {
            Position = UDim2.new(x, driftX, y, driftY),
            TextTransparency = 0.82,
            TextSize = 4 + (i % 3)
        }
    )
    twinkle:Play()
end

header.BackgroundColor3 = UI_PANEL
header.BackgroundTransparency = 0.05
header.Size = UDim2.new(1, 0, 0, 48)
addCorner(header, 18)
addGradient(header, Color3.fromRGB(23, 28, 48), Color3.fromRGB(39, 22, 65), 0)
local headerLine = Instance.new("Frame")
headerLine.Name = "NeonHeaderLine"
headerLine.Position = UDim2.new(0, 18, 1, -2)
headerLine.Size = UDim2.new(1, -36, 0, 1)
headerLine.BorderSizePixel = 0
headerLine.BackgroundColor3 = UI_CYAN
headerLine.BackgroundTransparency = 0.18
headerLine.Parent = header
addGradient(headerLine, UI_VIOLET, UI_CYAN, 0)

title.Text = "L Y N A C Y"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextStrokeColor3 = UI_CYAN
title.TextStrokeTransparency = 0.38
title.TextSize = 17
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Position = UDim2.fromOffset(18, 0)
settingsBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
settingsBtn.TextStrokeColor3 = UI_CYAN
settingsBtn.TextStrokeTransparency = 0.25
settingsBtn.TextSize = 25
TweenService:Create(title, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {TextStrokeTransparency = 0.12}):Play()
resizeGrip.TextColor3 = Color3.fromRGB(255, 255, 255)
resizeGrip.TextStrokeColor3 = UI_CYAN
resizeGrip.TextStrokeTransparency = 0.25
-- Плавное перетаскивание панели за шапку.
local draggingWindow = false
local dragStart, frameStart
local moveTween
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingWindow = true
        dragStart = UserInputService:GetMouseLocation()
        frameStart = mainFrame.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if draggingWindow and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = UserInputService:GetMouseLocation() - dragStart
        local target = UDim2.new(frameStart.X.Scale, frameStart.X.Offset + delta.X, frameStart.Y.Scale, frameStart.Y.Offset + delta.Y)
        if moveTween then moveTween:Cancel() end
        moveTween = TweenService:Create(mainFrame, TweenInfo.new(0.075, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = target})
        moveTween:Play()
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then draggingWindow = false end
end)

mainPage.Position = UDim2.new(0, 0, 0, 48)
mainPage.Size = UDim2.new(1, 0, 1, -48)
settingsPage.Position = UDim2.new(0, 0, 0, 48)
settingsPage.Size = UDim2.new(1, 0, 1, -48)

for _, column in ipairs({leftColumn, rightColumn}) do
    column.BackgroundColor3 = UI_PANEL
    column.BackgroundTransparency = 0.22
    column.BorderSizePixel = 0
    addCorner(column, 13)
    addStroke(column, Color3.fromRGB(80, 105, 145), 1, 0.72)
end
leftColumn.Position = UDim2.new(0, 12, 0, 9)
leftColumn.Size = UDim2.new(0.43, -15, 1, -18)
rightColumn.Position = UDim2.new(0.43, 6, 0, 9)
rightColumn.Size = UDim2.new(0.57, -18, 1, -18)

for _, object in ipairs(mainFrame:GetDescendants()) do
    if object:IsA("TextLabel") then
        object.TextColor3 = Color3.fromRGB(255, 255, 255)
        object.TextStrokeColor3 = Color3.fromRGB(90, 220, 255)
        object.TextStrokeTransparency = 0.58
        object.Font = Enum.Font.GothamMedium
        if object.TextSize < 16 then object.TextSize = 13 end
        object.BackgroundTransparency = 1
    elseif object:IsA("TextButton") then
        object.AutoButtonColor = false
        object.Font = Enum.Font.GothamSemibold
        object.TextColor3 = Color3.fromRGB(255, 255, 255)
        object.TextStrokeColor3 = Color3.fromRGB(100, 225, 255)
        object.TextStrokeTransparency = 0.48
        object.TextTransparency = 0
        object.TextSize = 13
        object.BackgroundColor3 = UI_CARD
        object.BorderSizePixel = 0
        if object ~= resizeGrip and object ~= settingsBtn and object ~= scaleBar and object ~= fovBar and object ~= smoothBar then
            addCorner(object, 9)
            addStroke(object, Color3.fromRGB(93, 111, 153), 1, 0.72)
        end
    end
end

for _, button in ipairs({espButton, enemyOnlyButton, nameTagButton, healthTagButton, distanceTagButton, aimButton, aimPartButton, lockTargetButton, wallCheckButton, teamCheckButton, keybindButton, espTagBackgroundButton, backBtn, bhopButton, strafeButton, triggerBotButton, spinToggleButton}) do
    button.Size = UDim2.new(0.91, 0, 0, 35)
    button.BackgroundColor3 = Color3.fromRGB(22, 30, 49)
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextStrokeColor3 = UI_CYAN
    button.TextStrokeTransparency = 0.38
    button.TextTransparency = 0
    addGradient(button, Color3.fromRGB(22, 31, 51), Color3.fromRGB(38, 28, 65), 0)
    local outline = addStroke(button, UI_VIOLET, 1, 0.66)
    button.MouseEnter:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.16, Enum.EasingStyle.Quad), {
            BackgroundColor3 = Color3.fromRGB(32, 39, 61)
        }):Play()
        TweenService:Create(outline, TweenInfo.new(0.16), {
            Transparency = 0.12, Color = UI_CYAN
        }):Play()
    end)
    button.MouseLeave:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
            BackgroundColor3 = UI_CARD
        }):Play()
        TweenService:Create(outline, TweenInfo.new(0.2), {
            Transparency = 0.66, Color = UI_VIOLET
        }):Play()
    end)
end

unhookButton.Size = UDim2.new(0.9, 0, 0, 38)
unhookButton.BackgroundColor3 = Color3.fromRGB(180, 28, 48)
unhookButton.TextColor3 = Color3.fromRGB(255, 245, 245)
unhookButton.TextStrokeTransparency = 0.35
addGradient(unhookButton, Color3.fromRGB(205, 35, 55), Color3.fromRGB(105, 12, 30), 0)
addStroke(unhookButton, Color3.fromRGB(255, 95, 115), 1.5, 0.12)

for _, bar in ipairs({fovBar, smoothBar, scaleBar, bhopSpeedBar, triggerDelayBar, spinSpeedBar}) do
    bar.BackgroundColor3 = Color3.fromRGB(29, 36, 55)
    bar.BorderSizePixel = 0
    addCorner(bar, 8)
    addStroke(bar, currentThemeColor, 1, 0.65)
end
local initialSliderBrightColor = currentThemeColor:Lerp(Color3.fromRGB(255, 255, 255), 0.18)
for _, fill in ipairs({fovFill, smoothFill, scaleFill, bhopSpeedFill, triggerDelayFill, spinSpeedFill}) do
    fill.BackgroundColor3 = currentThemeColor
    addCorner(fill, 8)
    addGradient(fill, currentThemeColor, initialSliderBrightColor, 0)
end
for _, label in ipairs({fovLabel, smoothLabel, scaleLabel, bhopSpeedLabel, triggerDelayLabel, spinSpeedLabel}) do
    label.TextColor3 = initialSliderBrightColor
end

for i, colorButton in ipairs(colorButtons) do
    colorButton.BackgroundColor3 = colors[i].color
    colorButton.Text = colors[i].icon
    colorButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    colorButton.TextSize = 21
    colorButton.TextStrokeTransparency = 0.15
    colorButton.Size = UDim2.fromOffset(42, 42)
    addStroke(colorButton, Color3.fromRGB(235, 243, 255), 1.5, 0.2)
end
for _, section in ipairs({leftColumn, rightColumn}) do
    for _, child in ipairs(section:GetChildren()) do
        if child:IsA("TextLabel") then
            child.TextColor3 = Color3.fromRGB(255, 255, 255)
            child.TextStrokeColor3 = UI_CYAN
            child.TextStrokeTransparency = 0.35
            child.Font = Enum.Font.GothamBold
            child.TextSize = 14
        end
    end
end

-- Неоновое кольцо FOV: показывается только при включённом AIM.
local fovGlow = Instance.new("UIStroke")
fovGlow.Color = UI_CYAN
fovGlow.Thickness = 5
fovGlow.Transparency = 0.82
fovGlow.Parent = fovCircle
fovStroke.Color = UI_CYAN
fovStroke.Thickness = 1.8
fovStroke.Transparency = 0.08
TweenService:Create(fovStroke, TweenInfo.new(1.25, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
    Transparency = 0.48, Thickness = 2.8
}):Play()
TweenService:Create(fovGlow, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
    Transparency = 0.94, Thickness = 8
}):Play()

-- Компактный HUD с пингом и FPS, показывается когда меню скрыто.
local statsHud = Instance.new("Frame")
statsHud.Name = "LynacyStatsHUD"
statsHud.AnchorPoint = Vector2.new(0.5, 0)
statsHud.Position = UDim2.new(0.5, 0, 0, 12)
statsHud.Size = UDim2.fromOffset(230, 34)
statsHud.BackgroundColor3 = Color3.fromRGB(8, 12, 24)
statsHud.BackgroundTransparency = 0.12
statsHud.Visible = false
statsHud.Parent = screenGui
addCorner(statsHud, 12)
local statsStroke = addStroke(statsHud, currentThemeColor, 1.5, 0.12)
local statsText = Instance.new("TextLabel")
statsText.BackgroundTransparency = 1
statsText.Size = UDim2.fromScale(1, 1)
statsText.Font = Enum.Font.GothamBold
statsText.TextSize = 13
statsText.TextColor3 = Color3.fromRGB(235, 244, 255)
statsText.Text = "☾  PING -- ms     FPS --"
statsText.Parent = statsHud
local frameCounter, fpsValue, fpsElapsed = 0, 60, 0
RunService.RenderStepped:Connect(function(dt)
    if scriptUnhooked then return end
    frameCounter += 1
    fpsElapsed += dt
    if fpsElapsed >= 0.5 then
        fpsValue = math.floor(frameCounter / fpsElapsed + 0.5)
        frameCounter, fpsElapsed = 0, 0
        local ping = 0
        pcall(function()
            local stats = game:GetService("Stats")
            local item = stats.Network.ServerStatsItem["Data Ping"]
            ping = math.floor(item:GetValue() + 0.5)
        end)
        statsText.Text = string.format("☾  PING %d ms     FPS %d", ping, fpsValue)
    end
end)

-- Плавное появление/скрытие панели.
local menuShown = true
local expandedMenuSize = mainFrame.Size
local menuTween
local touchGui = player:WaitForChild("PlayerGui"):FindFirstChild("TouchGui")
local touchGuiWasEnabled = touchGui and touchGui.Enabled

local function setMenuVisible(visible)
    touchGui = player:WaitForChild("PlayerGui"):FindFirstChild("TouchGui") or touchGui
    if touchGui then
        if visible then
            touchGuiWasEnabled = touchGui.Enabled
            touchGui.Enabled = false
        elseif touchGuiWasEnabled ~= nil then
            touchGui.Enabled = touchGuiWasEnabled
        end
    end

    if menuTween then menuTween:Cancel() end
    if visible then
        statsHud.Visible = false
        menuShown = true
        mainFrame.Visible = true
        mainFrame.Size = UDim2.fromOffset(expandedMenuSize.X.Offset, 0)
        mainFrame.BackgroundTransparency = 0.3
        menuTween = TweenService:Create(mainFrame, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = expandedMenuSize,
            BackgroundTransparency = 0.04
        })
        menuTween:Play()
    else
        menuShown = false
        menuTween = TweenService:Create(mainFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
            Size = UDim2.fromOffset(expandedMenuSize.X.Offset, 0),
            BackgroundTransparency = 0.35
        })
        menuTween:Play()
        menuTween.Completed:Once(function()
            if not menuShown then mainFrame.Visible = false; statsHud.Visible = true end
            mainFrame.Size = expandedMenuSize
            mainFrame.BackgroundTransparency = 0.04
        end)
    end
end

-- ==========================================
-- 2. ЛОГИКА НАСТРОЕК
-- ==========================================

local function updateThemeColor(newColor)
    currentThemeColor = newColor
    if statsStroke then statsStroke.Color = newColor end
    header.BackgroundColor3 = newColor
    uiStroke.Color = newColor
    -- Все ползунки используют выбранный цвет темы, включая ранее пропущенные.
    fovStroke.Color = newColor
    local sliderBars = {fovBar, smoothBar, scaleBar, bhopSpeedBar, triggerDelayBar, spinSpeedBar}
    local sliderFills = {fovFill, smoothFill, scaleFill, bhopSpeedFill, triggerDelayFill, spinSpeedFill}
    local sliderLabels = {fovLabel, smoothLabel, scaleLabel, bhopSpeedLabel, triggerDelayLabel, spinSpeedLabel}
    local brightThemeColor = newColor:Lerp(Color3.fromRGB(255, 255, 255), 0.18)
    for _, bar in ipairs(sliderBars) do
        local trackStroke = bar:FindFirstChildOfClass("UIStroke")
        if trackStroke then trackStroke.Color = newColor end
    end
    for _, fill in ipairs(sliderFills) do
        fill.BackgroundColor3 = newColor
        local gradient = fill:FindFirstChildOfClass("UIGradient")
        if gradient then gradient.Color = ColorSequence.new(newColor, brightThemeColor) end
    end
    for _, label in ipairs(sliderLabels) do
        label.TextColor3 = brightThemeColor
    end
    
    if espButton.BackgroundColor3 ~= Color3.fromRGB(45, 35, 60) then espButton.BackgroundColor3 = newColor end
    if enemyOnlyButton.BackgroundColor3 ~= Color3.fromRGB(22, 30, 49) then enemyOnlyButton.BackgroundColor3 = newColor end
    if aimButton.BackgroundColor3 ~= Color3.fromRGB(45, 35, 60) then aimButton.BackgroundColor3 = newColor end
    if lockTargetButton.BackgroundColor3 ~= Color3.fromRGB(45, 35, 60) then lockTargetButton.BackgroundColor3 = newColor end
    if wallCheckButton.BackgroundColor3 ~= Color3.fromRGB(45, 35, 60) then wallCheckButton.BackgroundColor3 = newColor end
    if teamCheckButton.BackgroundColor3 ~= Color3.fromRGB(45, 35, 60) then teamCheckButton.BackgroundColor3 = newColor end

    for _, tag in pairs(espTags) do
        if tag.edge then tag.edge.Color = newColor end
        if tag.name then tag.name.TextStrokeColor3 = newColor end
        if tag.info then tag.info.TextStrokeColor3 = newColor end
    end

    for _, highlight in ipairs(activeHighlights) do
        if highlight and highlight.Parent then
            highlight.FillColor = newColor
            if newColor == Color3.fromRGB(20, 20, 20) then
                highlight.OutlineColor = Color3.fromRGB(100, 100, 100)
            else
                highlight.OutlineColor = Color3.new(
                    math.min(newColor.R * 1.3, 1),
                    math.min(newColor.G * 1.3, 1),
                    math.min(newColor.B * 1.3, 1)
                )
            end
        end
    end
end

for i, cBtn in ipairs(colorButtons) do
    cBtn.MouseButton1Click:Connect(function()
        updateThemeColor(colors[i].color)
    end)
end

settingsBtn.MouseButton1Click:Connect(function()
    if settingsPage.Visible then
        settingsPage.Visible = false
        mainPage.Visible = true
    else
        mainPage.Visible = false
        settingsPage.Visible = true
    end
end)



backBtn.MouseButton1Click:Connect(function()
    settingsPage.Visible = false
    mainPage.Visible = true
end)

local isAiming = false

-- Обработка ввода
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if scriptUnhooked then return end
    -- ПКМ включает прицеливание; обрабатываем до проверки gameProcessed.
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        isAiming = true
        return
    end

    -- Если печатаем в чате, не реагируем на горячие клавиши.
    if gameProcessed then return end

    -- Обработка клавиш
    if input.KeyCode == menuToggleKey then
        setMenuVisible(not menuShown)
    elseif input.KeyCode == espKeybind then
        espButton:Activate() 
    elseif input.KeyCode == aimKeybind then
        aimButton:Activate() 
    end

end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
    if scriptUnhooked then return end
    if input.UserInputType == Enum.UserInputType.MouseButton2 then 
        isAiming = false 
    end
end)

-- Ползунки и ресайз
local draggingScale = false
local draggingResize = false
local draggingFOV = false
local draggingSmooth = false
local draggingBhopSpeed = false
local draggingTriggerDelay = false
local draggingSpinSpeed = false

scaleBar.MouseButton1Down:Connect(function() 
    draggingScale = true 
    mainFrame.Draggable = false
end)
fovBar.MouseButton1Down:Connect(function() 
    draggingFOV = true 
    mainFrame.Draggable = false
end)
smoothBar.MouseButton1Down:Connect(function() 
    draggingSmooth = true 
    mainFrame.Draggable = false
end)
bhopSpeedBar.MouseButton1Down:Connect(function()
    draggingBhopSpeed = true
    mainFrame.Draggable = false
end)
triggerDelayBar.MouseButton1Down:Connect(function()
    draggingTriggerDelay = true
    mainFrame.Draggable = false
end)
spinSpeedBar.MouseButton1Down:Connect(function()
    draggingSpinSpeed = true
    mainFrame.Draggable = false
end)

local startSize = nil
local startMouse = nil
resizeGrip.MouseButton1Down:Connect(function()
    draggingResize = true
    mainFrame.Draggable = false
    startSize = mainFrame.AbsoluteSize
    startMouse = UserInputService:GetMouseLocation()
end)

-- ==========================================
-- 3. ЛОГИКА ESP И AIM
-- ==========================================
local espEnabled = false
local enemyOnlyESP = false
local showESPBoxes = true
local espMaxDistance = 500
local bhopSpeedMultiplier = 1.5
local bhopEnabled = false
local triggerBotEnabled = false
local triggerDelay = 0.15
local triggerTargetPlayer = nil
local triggerTargetSince = 0
local nextTriggerShot = 0
local strafeEnabled = false
local spinEnabled = false
local spinSpeed = 8
local spinAngle = 0
local spinHumanoid = nil
local spinPreviousAutoRotate = true
local aimEnabled = false
isAiming = false
local ignoreWalls = false
local holdTargetEnabled = false
local teamCheckEnabled = true
local aimSmoothness = 0.2
local fovRadius = 250 
local currentTargetCharacter = nil 
local aimPartsCycle = {"Head", "Torso", "HumanoidRootPart", "Random"}
local currentAimPartIndex = 1
local currentAimPartMode = aimPartsCycle[currentAimPartIndex]

local function isSameTeam(targetPlayer)
    -- Если Team не назначена хотя бы одному игроку, не считаем их союзниками.
    return targetPlayer ~= nil
        and player.Team ~= nil
        and targetPlayer.Team ~= nil
        and targetPlayer.Team == player.Team
end

-- Дополнительные элементы визуального ESP.

local function getTargetPart(char)
    if not char then return nil end
    if currentAimPartMode == "Head" then
        return char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
    elseif currentAimPartMode == "Torso" then
        return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
    elseif currentAimPartMode == "Random" then
        local parts = {"Head", "UpperTorso", "Torso", "HumanoidRootPart"}
        local validParts = {}
        for _, pName in ipairs(parts) do
            local part = char:FindFirstChild(pName)
            if part then table.insert(validParts, part) end
        end
        if #validParts > 0 then return validParts[math.random(1, #validParts)] end
        return char:FindFirstChild("HumanoidRootPart")
    else
        return char:FindFirstChild("HumanoidRootPart")
    end
end

local function removeESPTag(character)
    local tag = espTags[character]
    if tag then
        if tag.gui then tag.gui:Destroy() end
        espTags[character] = nil
    end
end

local function createESPTag(character)
    if not character or espTags[character] then return end
    local head = character:FindFirstChild("Head")
    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not head or not root or not humanoid then return end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "LynacyESPTag"
    billboard.Adornee = head
    billboard.AlwaysOnTop = true
    billboard.LightInfluence = 0
    billboard.MaxDistance = 2500
    billboard.Size = UDim2.fromOffset(112, 32)
    billboard.StudsOffset = Vector3.new(0, 2.0, 0)
    billboard.Parent = screenGui

    local holder = Instance.new("Frame")
    holder.Name = "Tag"
    holder.Size = UDim2.fromScale(1, 1)
    holder.BackgroundColor3 = Color3.fromRGB(7, 11, 20)
    holder.BackgroundTransparency = showESPTagBackground and 0.18 or 1
    holder.BorderSizePixel = 0
    holder.Parent = billboard
    addCorner(holder, 8)
    local edge = addStroke(holder, UI_CYAN, 0.8, 0.28)
    edge.Enabled = showESPTagBackground

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Name = "PlayerName"
    nameLabel.BackgroundTransparency = 1
    nameLabel.Position = UDim2.fromOffset(3, 0)
    nameLabel.Size = UDim2.new(1, -6, 0, 13)
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextSize = 9
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextStrokeColor3 = UI_CYAN
    nameLabel.TextStrokeTransparency = 0.28
    nameLabel.TextXAlignment = Enum.TextXAlignment.Center
    local targetPlayer = Players:GetPlayerFromCharacter(character)
    nameLabel.Text = targetPlayer and targetPlayer.DisplayName or character.Name
    nameLabel.Parent = holder

    local infoLabel = Instance.new("TextLabel")
    infoLabel.Name = "PlayerInfo"
    infoLabel.BackgroundTransparency = 1
    infoLabel.Position = UDim2.fromOffset(3, 13)
    infoLabel.Size = UDim2.new(1, -6, 0, 10)
    infoLabel.Font = Enum.Font.GothamMedium
    infoLabel.TextSize = 8
    infoLabel.TextColor3 = Color3.fromRGB(245, 250, 255)
    infoLabel.TextStrokeColor3 = UI_VIOLET
    infoLabel.TextStrokeTransparency = 0.35
    infoLabel.TextXAlignment = Enum.TextXAlignment.Center
    infoLabel.Text = "100 HP  •  0 studs"
    infoLabel.Parent = holder

    local healthBack = Instance.new("Frame")
    healthBack.Name = "HealthBack"
    healthBack.Position = UDim2.new(0, 5, 1, -5)
    healthBack.Size = UDim2.new(1, -10, 0, 2)
    healthBack.BackgroundColor3 = Color3.fromRGB(38, 45, 61)
    healthBack.BorderSizePixel = 0
    healthBack.Parent = holder
    addCorner(healthBack, 4)

    local healthFill = Instance.new("Frame")
    healthFill.Name = "HealthFill"
    healthFill.Size = UDim2.fromScale(1, 1)
    healthFill.BackgroundColor3 = Color3.fromRGB(92, 255, 190)
    healthFill.BorderSizePixel = 0
    healthFill.Parent = healthBack
    addCorner(healthFill, 4)
    addGradient(healthFill, UI_CYAN, Color3.fromRGB(100, 255, 185), 0)

    espTags[character] = {
        gui = billboard, holder = holder, name = nameLabel, info = infoLabel,
        healthFill = healthFill, edge = edge, humanoid = humanoid, root = root
    }
end

local function toggleESP(character, state)
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end
    if character == player.Character then return end
    local existing = character:FindFirstChild("ESPHighlight")
    local targetPlayer = Players:GetPlayerFromCharacter(character)
    local isEnemy = targetPlayer and targetPlayer ~= player and not isSameTeam(targetPlayer)
    if state and enemyOnlyESP and not isEnemy then
        if existing then existing:Destroy() end
        removeESPTag(character)
        return
    end

    if state then
        if not existing then
            local highlight = Instance.new("Highlight")
            highlight.Name = "ESPHighlight"
            highlight.Adornee = character
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.FillColor = currentThemeColor
            highlight.FillTransparency = 0.78
            if currentThemeColor == Color3.fromRGB(20, 20, 20) then
                highlight.OutlineColor = Color3.fromRGB(220, 230, 255)
            else
                highlight.OutlineColor = Color3.new(
                    math.min(currentThemeColor.R * 1.45, 1),
                    math.min(currentThemeColor.G * 1.45, 1),
                    math.min(currentThemeColor.B * 1.45, 1)
                )
            end
            highlight.OutlineTransparency = 0.02
            highlight.Parent = character
            table.insert(activeHighlights, highlight)
        end
        createESPTag(character)
    else
        if existing then
            existing:Destroy()
            for i, v in ipairs(activeHighlights) do
                if v == existing then table.remove(activeHighlights, i) break end
            end
        end
        removeESPTag(character)
    end
end

local function refreshESPTagVisibility()
    for _, tag in pairs(espTags) do
        if tag.gui and tag.gui.Parent then
            tag.name.Visible = showESPNames
            tag.info.Visible = showESPHealth or showESPDistance
            tag.healthFill.Parent.Visible = showESPHealth
        end
    end
end

RunService.RenderStepped:Connect(function()
    if scriptUnhooked then return end
    if not espEnabled then return end
    local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    for character, tag in pairs(espTags) do
        if not character.Parent or not tag.gui.Parent or not tag.humanoid.Parent or not tag.root.Parent then
            removeESPTag(character)
        else
            local distance = myRoot and (tag.root.Position - myRoot.Position).Magnitude or math.huge
            local inRange = distance <= espMaxDistance
            tag.gui.Enabled = inRange
            local outline = character:FindFirstChild("ESPHighlight")
            if outline then outline.Enabled = showESPBoxes and inRange end

            local health = math.max(0, tag.humanoid.Health)
            local maxHealth = math.max(1, tag.humanoid.MaxHealth)
            local ratio = math.clamp(health / maxHealth, 0, 1)
            tag.healthFill.Size = UDim2.fromScale(ratio, 1)
            if ratio > 0.6 then
                tag.healthFill.BackgroundColor3 = Color3.fromRGB(92, 255, 190)
            elseif ratio > 0.3 then
                tag.healthFill.BackgroundColor3 = Color3.fromRGB(255, 205, 90)
            else
                tag.healthFill.BackgroundColor3 = Color3.fromRGB(255, 90, 125)
            end
            local info = {}
            if showESPHealth then table.insert(info, string.format("%d HP", math.floor(health))) end
            if showESPDistance and myRoot then
                table.insert(info, string.format("%d studs", math.floor(distance)))
            end
            tag.info.Text = table.concat(info, "  •  ")
            tag.info.Visible = #info > 0
            tag.name.Visible = showESPNames
            tag.healthFill.Parent.Visible = showESPHealth
            tag.edge.Color = currentThemeColor
        end
    end
end)

local function updateAllESP()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and p.Character then
            toggleESP(p.Character, espEnabled)
        end
    end
end

-- Подключаем ESP к каждому игроку, включая тех, кто зашёл уже после включения ESP.
-- Ждём загрузки частей персонажа, потому что CharacterAdded срабатывает раньше их появления.
local trackedPlayers = {}
local function trackPlayer(targetPlayer)
    if scriptUnhooked then return end
    if targetPlayer == player or trackedPlayers[targetPlayer] then return end
    trackedPlayers[targetPlayer] = true

    targetPlayer.CharacterAdded:Connect(function(char)
        task.spawn(function()
            local deadline = os.clock() + 12
            repeat
                if scriptUnhooked or not char.Parent then return end
                if char:FindFirstChild("Head") and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChildOfClass("Humanoid") then
                    if espEnabled and targetPlayer.Parent == Players then toggleESP(char, true) end
                    return
                end
                task.wait(0.2)
            until os.clock() >= deadline
        end)
    end)

    if targetPlayer.Character and espEnabled then
        local char = targetPlayer.Character
        task.spawn(function()
            local deadline = os.clock() + 12
            repeat
                if not char.Parent then return end
                if char:FindFirstChild("Head") and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChildOfClass("Humanoid") then
                    if espEnabled then toggleESP(char, true) end
                    return
                end
                task.wait(0.2)
            until os.clock() >= deadline
        end)
    end
end

for _, existingPlayer in ipairs(Players:GetPlayers()) do trackPlayer(existingPlayer) end
Players.PlayerAdded:Connect(trackPlayer)
Players.PlayerRemoving:Connect(function(leavingPlayer)
    trackedPlayers[leavingPlayer] = nil
    if leavingPlayer.Character then toggleESP(leavingPlayer.Character, false) end
end)

enemyOnlyButton.MouseButton1Click:Connect(function()
    enemyOnlyESP = not enemyOnlyESP
    enemyOnlyButton.Text = enemyOnlyESP and "☠ ТОЛЬКО ВРАГИ: ВКЛ" or "☠ ТОЛЬКО ВРАГИ: ВЫКЛ"
    enemyOnlyButton.BackgroundColor3 = enemyOnlyESP and currentThemeColor or Color3.fromRGB(22, 30, 49)
    if espEnabled then updateAllESP() end
end)

espButton.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    espButton.Text = espEnabled and "ESP: ВКЛ [E]" or "ESP: ВЫКЛ [E]"
    espButton.BackgroundColor3 = espEnabled and currentThemeColor or Color3.fromRGB(45, 35, 60)
    updateAllESP()
end)

nameTagButton.MouseButton1Click:Connect(function()
    showESPNames = not showESPNames
    nameTagButton.Text = showESPNames and "Имена: ВКЛ" or "Имена: ВЫКЛ"
    refreshESPTagVisibility()
end)

healthTagButton.MouseButton1Click:Connect(function()
    showESPHealth = not showESPHealth
    healthTagButton.Text = showESPHealth and "Здоровье: ВКЛ" or "Здоровье: ВЫКЛ"
    refreshESPTagVisibility()
end)

distanceTagButton.MouseButton1Click:Connect(function()
    showESPDistance = not showESPDistance
    distanceTagButton.Text = showESPDistance and "Дистанция: ВКЛ" or "Дистанция: ВЫКЛ"
    refreshESPTagVisibility()
end)

espTagBackgroundButton.MouseButton1Click:Connect(function()
    showESPTagBackground = not showESPTagBackground
    espTagBackgroundButton.Text = showESPTagBackground and "Плашка ника: ВКЛ" or "Плашка ника: ВЫКЛ"
    for _, tag in pairs(espTags) do
        if tag.holder and tag.holder.Parent then
            tag.holder.BackgroundTransparency = showESPTagBackground and 0.18 or 1
        end
        if tag.edge then tag.edge.Enabled = showESPTagBackground end
    end
end)

bhopButton.MouseButton1Click:Connect(function()
    bhopEnabled = not bhopEnabled
    bhopButton.Text = bhopEnabled and "BHOP: ВКЛ" or "BHOP: ВЫКЛ"
    bhopButton.BackgroundColor3 = bhopEnabled and currentThemeColor or Color3.fromRGB(22, 30, 49)
end)

strafeButton.MouseButton1Click:Connect(function()
    strafeEnabled = not strafeEnabled
    strafeButton.Text = strafeEnabled and "STRAFE: ВКЛ" or "STRAFE: ВЫКЛ"
    strafeButton.BackgroundColor3 = strafeEnabled and currentThemeColor or Color3.fromRGB(22, 30, 49)
end)

spinToggleButton.MouseButton1Click:Connect(function()
    spinEnabled = not spinEnabled
    spinToggleButton.Text = spinEnabled and "SPIN: ВКЛ" or "SPIN: ВЫКЛ"
    spinToggleButton.BackgroundColor3 = spinEnabled and currentThemeColor or Color3.fromRGB(22, 30, 49)
end)

triggerBotButton.MouseButton1Click:Connect(function()
    triggerBotEnabled = not triggerBotEnabled
    triggerBotButton.Text = triggerBotEnabled and "TRIGGERBOT: ВКЛ (по прицелу)" or "TRIGGERBOT: ВЫКЛ"
    triggerBotButton.BackgroundColor3 = triggerBotEnabled and currentThemeColor or Color3.fromRGB(22, 30, 49)
    triggerTargetPlayer = nil
    triggerTargetSince = 0
    nextTriggerShot = 0
end)

aimButton.MouseButton1Click:Connect(function()
    aimEnabled = not aimEnabled
    aimButton.Text = aimEnabled and "AIM: ВКЛ [Q]" or "AIM: ВЫКЛ [Q]"
    aimButton.BackgroundColor3 = aimEnabled and currentThemeColor or Color3.fromRGB(45, 35, 60)
    fovCircle.Visible = aimEnabled
    if not aimEnabled then currentTargetCharacter = nil end
end)

aimPartButton.MouseButton1Click:Connect(function()
    currentAimPartIndex = currentAimPartIndex + 1
    if currentAimPartIndex > #aimPartsCycle then currentAimPartIndex = 1 end
    currentAimPartMode = aimPartsCycle[currentAimPartIndex]
    aimPartButton.Text = "Целиться в: " .. currentAimPartMode
    currentTargetCharacter = nil
end)

wallCheckButton.MouseButton1Click:Connect(function()
    ignoreWalls = not ignoreWalls
    wallCheckButton.Text = ignoreWalls and "Сквозь стены: ВКЛ" or "Сквозь стены: ВЫКЛ"
    wallCheckButton.BackgroundColor3 = ignoreWalls and currentThemeColor or Color3.fromRGB(45, 35, 60)
end)

lockTargetButton.MouseButton1Click:Connect(function()
    holdTargetEnabled = not holdTargetEnabled
    lockTargetButton.Text = holdTargetEnabled and "Держать цель: ВКЛ" or "Держать цель: ВЫКЛ"
    lockTargetButton.BackgroundColor3 = holdTargetEnabled and currentThemeColor or Color3.fromRGB(45, 35, 60)
end)

teamCheckButton.MouseButton1Click:Connect(function()
    teamCheckEnabled = not teamCheckEnabled
    teamCheckButton.Text = teamCheckEnabled and "Team Check: ВКЛ" or "Team Check: ВЫКЛ"
    teamCheckButton.BackgroundColor3 = teamCheckEnabled and currentThemeColor or Color3.fromRGB(45, 35, 60)
    currentTargetCharacter = nil 
end)

-- ==========================================
-- CONFIG SYSTEM (серверное сохранение через DataStore)
-- ==========================================
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local configRemote = ReplicatedStorage:WaitForChild("LYNACYConfigRemote", 10)
local configRequestBusy = false
local selectedConfigName = nil

local function setConfigStatus(message, isError)
    configStatusLabel.Text = message
    configStatusLabel.TextColor3 = isError
        and Color3.fromRGB(255, 145, 155)
        or Color3.fromRGB(160, 235, 205)
end

local function getCurrentConfig()
    return {
        version = 1,
        theme = {
            r = currentThemeColor.R,
            g = currentThemeColor.G,
            b = currentThemeColor.B
        },
        espEnabled = espEnabled,
        enemyOnlyESP = enemyOnlyESP,
        showESPBoxes = showESPBoxes,
        showESPNames = showESPNames,
        showESPHealth = showESPHealth,
        showESPDistance = showESPDistance,
        showESPTagBackground = showESPTagBackground,
        aimEnabled = aimEnabled,
        triggerBotEnabled = triggerBotEnabled,
        ignoreWalls = ignoreWalls,
        holdTargetEnabled = holdTargetEnabled,
        teamCheckEnabled = teamCheckEnabled,
        bhopEnabled = bhopEnabled,
        strafeEnabled = strafeEnabled,
        spinEnabled = spinEnabled,
        fovRadius = fovRadius,
        aimSmoothness = aimSmoothness,
        bhopSpeedMultiplier = bhopSpeedMultiplier,
        triggerDelay = triggerDelay,
        spinSpeed = spinSpeed,
        espMaxDistance = espMaxDistance,
        aimPartMode = currentAimPartMode,
        uiScale = uiScale.Scale
    }
end

local function updateConfigList(names)
    for _, child in ipairs(configList:GetChildren()) do
        if child:IsA("TextButton") or child.Name == "EmptyConfigLabel" then
            child:Destroy()
        end
    end

    if #names == 0 then
        local emptyLabel = Instance.new("TextLabel")
        emptyLabel.Name = "EmptyConfigLabel"
        emptyLabel.Size = UDim2.new(1, -6, 0, 26)
        emptyLabel.LayoutOrder = 1
        emptyLabel.BackgroundTransparency = 1
        emptyLabel.Text = "Список конфигов пуст"
        emptyLabel.TextColor3 = Color3.fromRGB(165, 175, 195)
        emptyLabel.Font = Enum.Font.Gotham
        emptyLabel.TextSize = 11
        emptyLabel.Parent = configList
        return
    end

    for index, name in ipairs(names) do
        local item = Instance.new("TextButton")
        item.Name = "ConfigItem_" .. tostring(index)
        item.Size = UDim2.new(1, -6, 0, 27)
        item.LayoutOrder = index
        item.BackgroundColor3 = Color3.fromRGB(22, 30, 49)
        item.BorderSizePixel = 0
        item.AutoButtonColor = false
        item.Text = "  " .. name
        item.TextXAlignment = Enum.TextXAlignment.Left
        item.TextColor3 = Color3.fromRGB(235, 242, 255)
        item.Font = Enum.Font.Gotham
        item.TextSize = 12
        item.Parent = configList
        Instance.new("UICorner", item).CornerRadius = UDim.new(0, 6)
        local itemStroke = Instance.new("UIStroke")
        itemStroke.Color = UI_VIOLET
        itemStroke.Transparency = 0.7
        itemStroke.Thickness = 1
        itemStroke.Parent = item

        item.MouseButton1Click:Connect(function()
            configNameBox.Text = name
            selectedConfigName = name
            setConfigStatus("Выбран конфиг: " .. name, false)
        end)
        item.MouseEnter:Connect(function()
            item.BackgroundColor3 = Color3.fromRGB(35, 42, 64)
            itemStroke.Transparency = 0.25
            itemStroke.Color = UI_CYAN
        end)
        item.MouseLeave:Connect(function()
            item.BackgroundColor3 = Color3.fromRGB(22, 30, 49)
            itemStroke.Transparency = 0.7
            itemStroke.Color = UI_VIOLET
        end)
    end
end

local function invokeConfigServer(action, name, config)
    if not configRemote or not configRemote:IsA("RemoteFunction") then
        setConfigStatus("Не найден LYNACYConfigRemote. Добавь серверный скрипт из второго файла.", true)
        return nil
    end
    local ok, response = pcall(function()
        return configRemote:InvokeServer(action, name, config)
    end)
    if not ok then
        setConfigStatus("Ошибка связи с сервером: " .. tostring(response), true)
        return nil
    end
    if type(response) ~= "table" then
        setConfigStatus("Сервер вернул некорректный ответ.", true)
        return nil
    end
    return response
end

local function refreshConfigList()
    if configRequestBusy then return end
    configRequestBusy = true
    task.spawn(function()
        local response = invokeConfigServer("list")
        if response and response.ok then
            updateConfigList(response.names or {})
            setConfigStatus("Найдено конфигов: " .. tostring(#(response.names or {})), false)
        elseif response then
            setConfigStatus(response.message or "Не удалось получить список конфигов.", true)
        end
        configRequestBusy = false
    end)
end

local function setToggleVisual(button, enabled, onText, offText, offColor)
    button.Text = enabled and onText or offText
    button.BackgroundColor3 = enabled and currentThemeColor or offColor
end

local function applyConfig(config)
    if type(config) ~= "table" then
        setConfigStatus("Конфиг повреждён или имеет неверный формат.", true)
        return false
    end

    local theme = config.theme
    if type(theme) == "table"
        and type(theme.r) == "number"
        and type(theme.g) == "number"
        and type(theme.b) == "number" then
        updateThemeColor(Color3.new(
            math.clamp(theme.r, 0, 1),
            math.clamp(theme.g, 0, 1),
            math.clamp(theme.b, 0, 1)
        ))
    end

    local function readBool(key, current)
        if type(config[key]) == "boolean" then return config[key] end
        return current
    end
    local function readNumber(key, current, minimum, maximum)
        local value = config[key]
        if type(value) == "number" and value == value then
            return math.clamp(value, minimum, maximum)
        end
        return current
    end

    espEnabled = readBool("espEnabled", espEnabled)
    enemyOnlyESP = readBool("enemyOnlyESP", enemyOnlyESP)
    showESPBoxes = readBool("showESPBoxes", showESPBoxes)
    showESPNames = readBool("showESPNames", showESPNames)
    showESPHealth = readBool("showESPHealth", showESPHealth)
    showESPDistance = readBool("showESPDistance", showESPDistance)
    showESPTagBackground = readBool("showESPTagBackground", showESPTagBackground)
    aimEnabled = readBool("aimEnabled", aimEnabled)
    triggerBotEnabled = readBool("triggerBotEnabled", triggerBotEnabled)
    ignoreWalls = readBool("ignoreWalls", ignoreWalls)
    holdTargetEnabled = readBool("holdTargetEnabled", holdTargetEnabled)
    teamCheckEnabled = readBool("teamCheckEnabled", teamCheckEnabled)
    bhopEnabled = readBool("bhopEnabled", bhopEnabled)
    strafeEnabled = readBool("strafeEnabled", strafeEnabled)
    spinEnabled = readBool("spinEnabled", spinEnabled)

    fovRadius = readNumber("fovRadius", fovRadius, 50, 600)
    aimSmoothness = readNumber("aimSmoothness", aimSmoothness, 0.05, 1)
    bhopSpeedMultiplier = readNumber("bhopSpeedMultiplier", bhopSpeedMultiplier, 1, 10)
    triggerDelay = readNumber("triggerDelay", triggerDelay, 0.05, 0.5)
    spinSpeed = readNumber("spinSpeed", spinSpeed, 1, 30)
    espMaxDistance = readNumber("espMaxDistance", espMaxDistance, 50, 5000)
    uiScale.Scale = readNumber("uiScale", uiScale.Scale, 0.5, 1.5)

    if type(config.aimPartMode) == "string" then
        for index, mode in ipairs(aimPartsCycle) do
            if mode == config.aimPartMode then
                currentAimPartIndex = index
                currentAimPartMode = mode
                break
            end
        end
    end

    -- Синхронизируем шкалы и подписи с загруженными значениями.
    fovFill.Size = UDim2.new((fovRadius - 50) / 550, 0, 1, 0)
    fovLabel.Text = "Размер FOV: " .. math.floor(fovRadius)
    smoothFill.Size = UDim2.new(1 - aimSmoothness, 0, 1, 0)
    smoothLabel.Text = string.format("Плавность: %.2f", aimSmoothness)
    bhopSpeedFill.Size = UDim2.new((bhopSpeedMultiplier - 1) / 9, 0, 1, 0)
    bhopSpeedLabel.Text = string.format("Скорость BHOP: %.1fx", bhopSpeedMultiplier)
    triggerDelayFill.Size = UDim2.new((triggerDelay - 0.05) / 0.45, 0, 1, 0)
    triggerDelayLabel.Text = string.format("Задержка TRIGGER: %.2fс", triggerDelay)
    spinSpeedFill.Size = UDim2.new((spinSpeed - 1) / 29, 0, 1, 0)
    spinSpeedLabel.Text = string.format("Скорость вращения: %.1f об/с", spinSpeed)
    scaleFill.Size = UDim2.new(uiScale.Scale - 0.5, 0, 1, 0)
    scaleLabel.Text = "Размер меню: " .. math.floor(uiScale.Scale * 100) .. "%"
    fovCircle.Size = UDim2.fromOffset(fovRadius * 2, fovRadius * 2)
    fovCircle.Visible = aimEnabled

    aimButton.Text = aimEnabled and "AIM: ВКЛ [Q]" or "AIM: ВЫКЛ [Q]"
    aimButton.BackgroundColor3 = aimEnabled and currentThemeColor or Color3.fromRGB(45, 35, 60)
    espButton.Text = espEnabled and "ESP: ВКЛ [E]" or "ESP: ВЫКЛ [E]"
    espButton.BackgroundColor3 = espEnabled and currentThemeColor or Color3.fromRGB(45, 35, 60)
    enemyOnlyButton.Text = enemyOnlyESP and "☠ ТОЛЬКО ВРАГИ: ВКЛ" or "☠ ТОЛЬКО ВРАГИ: ВЫКЛ"
    enemyOnlyButton.BackgroundColor3 = enemyOnlyESP and currentThemeColor or Color3.fromRGB(22, 30, 49)
    nameTagButton.Text = showESPNames and "Имена: ВКЛ" or "Имена: ВЫКЛ"
    healthTagButton.Text = showESPHealth and "Здоровье: ВКЛ" or "Здоровье: ВЫКЛ"
    distanceTagButton.Text = showESPDistance and "Дистанция: ВКЛ" or "Дистанция: ВЫКЛ"
    espTagBackgroundButton.Text = showESPTagBackground and "Плашка ника: ВКЛ" or "Плашка ника: ВЫКЛ"
    setToggleVisual(bhopButton, bhopEnabled, "BHOP: ВКЛ", "BHOP: ВЫКЛ", Color3.fromRGB(22, 30, 49))
    setToggleVisual(strafeButton, strafeEnabled, "STRAFE: ВКЛ", "STRAFE: ВЫКЛ", Color3.fromRGB(22, 30, 49))
    setToggleVisual(spinToggleButton, spinEnabled, "SPIN: ВКЛ", "SPIN: ВЫКЛ", Color3.fromRGB(22, 30, 49))
    setToggleVisual(triggerBotButton, triggerBotEnabled, "TRIGGERBOT: ВКЛ (по прицелу)", "TRIGGERBOT: ВЫКЛ", Color3.fromRGB(22, 30, 49))
    setToggleVisual(wallCheckButton, ignoreWalls, "Сквозь стены: ВКЛ", "Сквозь стены: ВЫКЛ", Color3.fromRGB(45, 35, 60))
    setToggleVisual(lockTargetButton, holdTargetEnabled, "Держать цель: ВКЛ", "Держать цель: ВЫКЛ", Color3.fromRGB(45, 35, 60))
    setToggleVisual(teamCheckButton, teamCheckEnabled, "Team Check: ВКЛ", "Team Check: ВЫКЛ", Color3.fromRGB(45, 35, 60))
    aimPartButton.Text = "Целиться в: " .. currentAimPartMode

    currentTargetCharacter = nil
    triggerTargetPlayer = nil
    triggerTargetSince = 0
    nextTriggerShot = 0
    updateAllESP()
    refreshESPTagVisibility()
    for _, tag in pairs(espTags) do
        if tag.holder and tag.holder.Parent then
            tag.holder.BackgroundTransparency = showESPTagBackground and 0.18 or 1
        end
        if tag.edge then tag.edge.Enabled = showESPTagBackground end
    end
    return true
end

configSaveButton.MouseButton1Click:Connect(function()
    if configRequestBusy then return end
    local name = string.gsub(configNameBox.Text or "", "^%s*(.-)%s*$", "%1")
    if name == "" then
        setConfigStatus("Введи название конфига.", true)
        return
    end
    configRequestBusy = true
    task.spawn(function()
        setConfigStatus("Сохраняю конфиг...", false)
        local response = invokeConfigServer("save", name, getCurrentConfig())
        if response and response.ok then
            selectedConfigName = name
            setConfigStatus("Конфиг «" .. name .. "» сохранён.", false)
        elseif response then
            setConfigStatus(response.message or "Не удалось сохранить конфиг.", true)
        end
        configRequestBusy = false
        if response and response.ok then
            refreshConfigList()
        end
    end)
end)

configLoadButton.MouseButton1Click:Connect(function()
    if configRequestBusy then return end
    local name = selectedConfigName or string.gsub(configNameBox.Text or "", "^%s*(.-)%s*$", "%1")
    if name == "" then
        setConfigStatus("Выбери конфиг из списка или введи его название.", true)
        return
    end
    configRequestBusy = true
    task.spawn(function()
        setConfigStatus("Загружаю конфиг...", false)
        local response = invokeConfigServer("load", name)
        if response and response.ok and applyConfig(response.config) then
            selectedConfigName = name
            configNameBox.Text = name
            setConfigStatus("Конфиг «" .. name .. "» загружен.", false)
        elseif response then
            setConfigStatus(response.message or "Не удалось загрузить конфиг.", true)
        end
        configRequestBusy = false
    end)
end)

configDeleteButton.MouseButton1Click:Connect(function()
    if configRequestBusy then return end
    local name = selectedConfigName or string.gsub(configNameBox.Text or "", "^%s*(.-)%s*$", "%1")
    if name == "" then
        setConfigStatus("Выбери конфиг, который нужно удалить.", true)
        return
    end
    configRequestBusy = true
    task.spawn(function()
        setConfigStatus("Удаляю конфиг...", false)
        local response = invokeConfigServer("delete", name)
        if response and response.ok then
            selectedConfigName = nil
            updateConfigList(response.names or {})
            if response.deleted then
                setConfigStatus("Конфиг «" .. name .. "» удалён.", false)
            else
                setConfigStatus("Конфиг «" .. name .. "» не найден.", true)
            end
        elseif response then
            setConfigStatus(response.message or "Не удалось удалить конфиг.", true)
        end
        configRequestBusy = false
    end)
end)

configRefreshButton.MouseButton1Click:Connect(refreshConfigList)
configNameBox:GetPropertyChangedSignal("Text"):Connect(function()
    if selectedConfigName and configNameBox.Text ~= selectedConfigName then
        selectedConfigName = nil
    end
end)
task.delay(1, refreshConfigList)

-- BHOP + air-strafe: управление горизонтальной скоростью персонажа.
RunService.Heartbeat:Connect(function(dt)
    if scriptUnhooked then return end
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root or humanoid.Health <= 0 then return end

    local cameraNow = Workspace.CurrentCamera
    if not cameraNow then return end

    local onGround = humanoid.FloorMaterial ~= Enum.Material.Air
    local holdingJump = UserInputService:IsKeyDown(Enum.KeyCode.Space)
    local moveDirection = humanoid.MoveDirection

    if bhopEnabled and holdingJump then
        if onGround then
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
        if moveDirection.Magnitude > 0.05 then
            local velocity = root.AssemblyLinearVelocity
            local horizontal = Vector3.new(velocity.X, 0, velocity.Z)
            local targetSpeed = math.max(humanoid.WalkSpeed, 1) * bhopSpeedMultiplier
            if horizontal.Magnitude < targetSpeed then
                local wanted = moveDirection.Unit * targetSpeed
                local blend = math.clamp(dt * 9, 0, 1)
                local updated = horizontal:Lerp(wanted, blend)
                root.AssemblyLinearVelocity = Vector3.new(updated.X, velocity.Y, updated.Z)
            end
        end
    end

    if strafeEnabled and not onGround then
        local side = 0
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then side = side - 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then side = side + 1 end
        if side ~= 0 then
            local velocity = root.AssemblyLinearVelocity
            local right = cameraNow.CFrame.RightVector
            local lateral = Vector3.new(right.X, 0, right.Z)
            if lateral.Magnitude > 0.001 then
                lateral = lateral.Unit * side
                local horizontal = Vector3.new(velocity.X, 0, velocity.Z)
                local updated = horizontal + lateral * (110 * dt)
                local maxSpeed = math.max(humanoid.WalkSpeed * math.max(3, bhopSpeedMultiplier), 45)
                if updated.Magnitude > maxSpeed then updated = updated.Unit * maxSpeed end
                root.AssemblyLinearVelocity = Vector3.new(updated.X, velocity.Y, updated.Z)
            end
        end
    end
    -- SPIN: вращает персонажа вокруг вертикальной оси, сохраняя скорость и направление движения.
    if spinEnabled then
        if spinHumanoid ~= humanoid then
            if spinHumanoid and spinHumanoid.Parent then
                spinHumanoid.AutoRotate = spinPreviousAutoRotate
            end
            spinHumanoid = humanoid
            spinPreviousAutoRotate = humanoid.AutoRotate
            humanoid.AutoRotate = false
        end
        spinAngle = (spinAngle + math.rad(360 * spinSpeed) * dt) % (math.pi * 2)
        root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, spinAngle, 0)
    elseif spinHumanoid then
        if spinHumanoid.Parent then
            spinHumanoid.AutoRotate = spinPreviousAutoRotate
        end
        spinHumanoid = nil
    end

    -- Triggerbot: начинает отсчёт, только когда центр прицела удерживается на враге.
    -- После заданной задержки выполняет выстрел; смена цели/уход с цели сбрасывает таймер.
    if triggerBotEnabled then
        local equippedTool = character:FindFirstChildWhichIsA("Tool")
        local targetPlayer = nil
        local now = os.clock()
        if equippedTool then
            local viewport = cameraNow.ViewportSize
            local ray = cameraNow:ViewportPointToRay(viewport.X * 0.5, viewport.Y * 0.5)
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = {character}
            local hit = Workspace:Raycast(ray.Origin, ray.Direction * 1200, params)
            if hit then
                local targetModel = hit.Instance:FindFirstAncestorOfClass("Model")
                while targetModel and not targetPlayer do
                    targetPlayer = Players:GetPlayerFromCharacter(targetModel)
                    if not targetPlayer then
                        local parent = targetModel.Parent
                        targetModel = parent and parent:FindFirstAncestorOfClass("Model") or nil
                    end
                end
                local targetHumanoid = targetModel and targetModel:FindFirstChildOfClass("Humanoid")
                local validEnemy = targetPlayer and targetPlayer ~= player
                    and targetHumanoid and targetHumanoid.Health > 0
                    and (not teamCheckEnabled or not isSameTeam(targetPlayer))
                if not validEnemy then targetPlayer = nil end
            end
        end

        if targetPlayer then
            if triggerTargetPlayer ~= targetPlayer then
                triggerTargetPlayer = targetPlayer
                triggerTargetSince = now
            elseif now - triggerTargetSince >= triggerDelay and now >= nextTriggerShot then
                pcall(function() equippedTool:Activate() end)
                nextTriggerShot = now + 0.12
            end
        else
            triggerTargetPlayer = nil
            triggerTargetSince = 0
        end
    else
        triggerTargetPlayer = nil
        triggerTargetSince = 0
    end
end)

-- ==========================================
-- 4. ГЛАВНЫЙ ЦИКЛ
-- ==========================================
RunService.RenderStepped:Connect(function()
    if scriptUnhooked then return end
    if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
        if draggingScale or draggingResize or draggingFOV or draggingSmooth or draggingBhopSpeed or draggingTriggerDelay or draggingSpinSpeed then
            draggingScale = false
            draggingResize = false
            draggingFOV = false
            draggingSmooth = false
            draggingBhopSpeed = false
            draggingTriggerDelay = false
            draggingSpinSpeed = false
            mainFrame.Draggable = false 
        end
    end

    if aimEnabled then
        local mouseLoc = UserInputService:GetMouseLocation()
        fovCircle.Position = UDim2.fromOffset(mouseLoc.X, mouseLoc.Y)
    end

    if draggingFOV then
        local mouse = UserInputService:GetMouseLocation()
        local clickX = math.clamp(mouse.X - fovBar.AbsolutePosition.X, 0, fovBar.AbsoluteSize.X)
        local percent = clickX / fovBar.AbsoluteSize.X
        fovFill.Size = UDim2.new(percent, 0, 1, 0)
        fovRadius = 50 + (550 * percent)
        fovLabel.Text = "Размер FOV: " .. math.floor(fovRadius)
        fovCircle.Size = UDim2.new(0, fovRadius * 2, 0, fovRadius * 2)
    end

    if draggingSmooth then
        local mouse = UserInputService:GetMouseLocation()
        local clickX = math.clamp(mouse.X - smoothBar.AbsolutePosition.X, 0, smoothBar.AbsoluteSize.X)
        local percent = clickX / smoothBar.AbsoluteSize.X
        smoothFill.Size = UDim2.new(percent, 0, 1, 0)
        aimSmoothness = 1 - percent
        if aimSmoothness < 0.05 then aimSmoothness = 0.05 end
        smoothLabel.Text = string.format("Плавность: %.2f", aimSmoothness)
    end

    if draggingBhopSpeed then
        local mouse = UserInputService:GetMouseLocation()
        local clickX = math.clamp(mouse.X - bhopSpeedBar.AbsolutePosition.X, 0, bhopSpeedBar.AbsoluteSize.X)
        local percent = clickX / bhopSpeedBar.AbsoluteSize.X
        bhopSpeedFill.Size = UDim2.new(percent, 0, 1, 0)
        bhopSpeedMultiplier = 1 + percent * 9
        bhopSpeedLabel.Text = string.format("Скорость BHOP: %.1fx", bhopSpeedMultiplier)
    end

    if draggingTriggerDelay then
        local mouse = UserInputService:GetMouseLocation()
        local clickX = math.clamp(mouse.X - triggerDelayBar.AbsolutePosition.X, 0, triggerDelayBar.AbsoluteSize.X)
        local percent = clickX / triggerDelayBar.AbsoluteSize.X
        triggerDelayFill.Size = UDim2.new(percent, 0, 1, 0)
        triggerDelay = 0.05 + percent * 0.45
        triggerDelayLabel.Text = string.format("Задержка TRIGGER: %.2fс", triggerDelay)
    end

    if draggingSpinSpeed then
        local mouse = UserInputService:GetMouseLocation()
        local clickX = math.clamp(mouse.X - spinSpeedBar.AbsolutePosition.X, 0, spinSpeedBar.AbsoluteSize.X)
        local percent = clickX / spinSpeedBar.AbsoluteSize.X
        spinSpeedFill.Size = UDim2.new(percent, 0, 1, 0)
        spinSpeed = 1 + percent * 29
        spinSpeedLabel.Text = string.format("Скорость вращения: %.1f об/с", spinSpeed)
    end

    if draggingScale then
        local mouse = UserInputService:GetMouseLocation()
        local clickX = math.clamp(mouse.X - scaleBar.AbsolutePosition.X, 0, scaleBar.AbsoluteSize.X)
        local percent = clickX / scaleBar.AbsoluteSize.X
        scaleFill.Size = UDim2.new(percent, 0, 1, 0)
        local scaleValue = 0.5 + percent
        uiScale.Scale = scaleValue
        scaleLabel.Text = "Размер меню: " .. math.floor(scaleValue * 100) .. "%"
    end

    if draggingResize then
        local mouse = UserInputService:GetMouseLocation()
        local deltaX = (mouse.X - startMouse.X) / uiScale.Scale
        local deltaY = (mouse.Y - startMouse.Y) / uiScale.Scale
        
        local newWidth = math.max(300, startSize.X / uiScale.Scale + deltaX)
        local newHeight = math.max(200, startSize.Y / uiScale.Scale + deltaY)
        local targetSize = UDim2.fromOffset(newWidth, newHeight)
        mainFrame.Size = mainFrame.Size:Lerp(targetSize, 0.38)
        expandedMenuSize = targetSize
    end

    -- Аимбот
    if not aimEnabled or not isAiming or not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then 
        currentTargetCharacter = nil
        return 
    end
    
    local closestTargetCharacter = nil
    
    local function checkTargetValid(char)
        if not char or not char.Parent then return false end
        if not char:FindFirstChild("HumanoidRootPart") or not char:FindFirstChild("Humanoid") then return false end
        if char.Humanoid.Health <= 0 then return false end 
        
        local targetPlayer = Players:GetPlayerFromCharacter(char)
        if targetPlayer and teamCheckEnabled and isSameTeam(targetPlayer) then
            return false
        end
        
        local targetPart = getTargetPart(char)
        if not targetPart then return false end
        
        local mousePos = UserInputService:GetMouseLocation()
        local screenCenter = Vector2.new(mousePos.X, mousePos.Y)
        
        local screenPos, onScreen = camera:WorldToViewportPoint(targetPart.Position)
        if not onScreen then return false end
        
        local screenPos2D = Vector2.new(screenPos.X, screenPos.Y)
        local distanceToCenter = (screenPos2D - screenCenter).Magnitude
        
        if distanceToCenter > fovRadius then return false end 
        
        if not ignoreWalls then
            local rayOrigin = camera.CFrame.Position
            local rayDirection = (targetPart.Position - rayOrigin)
            local raycastParams = RaycastParams.new()
            raycastParams.FilterDescendantsInstances = {player.Character, camera}
            raycastParams.FilterType = Enum.RaycastFilterType.Exclude
            
            local result = Workspace:Raycast(rayOrigin, rayDirection, raycastParams)
            if result and not result.Instance:IsDescendantOf(char) then return false end
        end
        return true
    end
    
    if holdTargetEnabled and currentTargetCharacter then
        if checkTargetValid(currentTargetCharacter) then
            closestTargetCharacter = currentTargetCharacter
        else
            currentTargetCharacter = nil
        end
    end
    
    if not closestTargetCharacter then
        local shortestDistance = fovRadius 
        local mousePos = UserInputService:GetMouseLocation()
        local screenCenter = Vector2.new(mousePos.X, mousePos.Y)
        
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player and p.Character and checkTargetValid(p.Character) then
                local targetPart = getTargetPart(p.Character)
                local screenPos = camera:WorldToViewportPoint(targetPart.Position)
                
                local screenPos2D = Vector2.new(screenPos.X, screenPos.Y)
                local distanceToCenter = (screenPos2D - screenCenter).Magnitude
                
                if distanceToCenter < shortestDistance then
                    shortestDistance = distanceToCenter
                    closestTargetCharacter = p.Character 
                    currentTargetCharacter = p.Character 
                end
            end
        end
    end

    if closestTargetCharacter then
        local targetPart = getTargetPart(closestTargetCharacter)
        if targetPart then
            local targetCFrame = CFrame.lookAt(camera.CFrame.Position, targetPart.Position)
            camera.CFrame = camera.CFrame:Lerp(targetCFrame, 1 - aimSmoothness)
        end
    end
end)


-- Полное отключение интерфейса и логики скрипта.
unhookButton.MouseButton1Click:Connect(function()
    if scriptUnhooked then return end
    scriptUnhooked = true
    espEnabled = false
    aimEnabled = false
    isAiming = false
    bhopEnabled = false
    strafeEnabled = false
    spinEnabled = false
    if spinHumanoid and spinHumanoid.Parent then
        spinHumanoid.AutoRotate = spinPreviousAutoRotate
    end
    spinHumanoid = nil
    triggerBotEnabled = false
    triggerTargetPlayer = nil
    triggerTargetSince = 0
    fovCircle.Visible = false

    for character, tag in pairs(espTags) do
        if tag.gui then tag.gui:Destroy() end
        espTags[character] = nil
    end
    for _, highlight in ipairs(activeHighlights) do
        if highlight and highlight.Parent then highlight:Destroy() end
    end
    table.clear(activeHighlights)

    screenGui:Destroy()
end)
