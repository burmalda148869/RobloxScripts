-- =====================================================================
-- 99 NIGHTS ULTRA SCRIPT (ПЛАВНЫЙ ИНТЕРФЕЙС + ВОДОПАД)
-- =====================================================================
local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local root = char:WaitForChild("HumanoidRootPart")
local hum = char:WaitForChild("Humanoid")
local rs = game:GetService("RunService")
local ws = game:GetService("Workspace")
local uis = game:GetService("UserInputService")
local ts = game:GetService("TweenService")

-- ===== ПЕРЕМЕННЫЕ =====
local farmAura = false
local fly = false
local bv = nil
local speed = 60
local flyDir = Vector3.new()
local flyUp = 0
local farmRadius = 1000
local scriptVisible = true

-- ===== ГЛАВНОЕ ОКНО (ВЕСЬ СКРИПТ) =====
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player.PlayerGui
screenGui.ResetOnSpawn = false

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 600, 0, 400)
mainFrame.Position = UDim2.new(0.5, -300, 0.5, -200)
mainFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
mainFrame.BackgroundTransparency = 0.2
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

-- ===== ФОН (ВОДОПАД) =====
local background = Instance.new("ImageLabel")
background.Size = UDim2.new(1, 0, 1, 0)
background.Image = "rbxassetid://142084522" -- ID водопада (можно заменить)
background.ScaleType = Enum.ScaleType.Fit
background.Parent = mainFrame

-- ===== ПЛАВНЫЙ ЗАГОЛОВОК =====
local titleFrame = Instance.new("Frame")
titleFrame.Size = UDim2.new(1, 0, 0, 50)
titleFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
titleFrame.BackgroundTransparency = 0.4
titleFrame.Parent = mainFrame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 1, 0)
title.BackgroundTransparency = 1
title.Text = "🏕️ 99 NIGHTS ULTRA"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 24
title.TextScaled = true
title.Parent = titleFrame

-- ===== КНОПКА СВЕРНУТЬ ВСЁ =====
local minimizeAllBtn = Instance.new("TextButton")
minimizeAllBtn.Size = UDim2.new(0, 30, 0, 30)
minimizeAllBtn.Position = UDim2.new(1, -35, 0, 10)
minimizeAllBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
minimizeAllBtn.Text = "—"
minimizeAllBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeAllBtn.Font = Enum.Font.GothamBold
minimizeAllBtn.TextSize = 20
minimizeAllBtn.Parent = titleFrame
minimizeAllBtn.MouseButton1Click:Connect(function()
    scriptVisible = not scriptVisible
    mainFrame.Visible = scriptVisible
    minimizeAllBtn.Text = scriptVisible and "—" or "+"
end)

-- ===== КОНТЕЙНЕР ДЛЯ ОКОН =====
local container = Instance.new("Frame")
container.Size = UDim2.new(1, -20, 1, -70)
container.Position = UDim2.new(0, 10, 0, 60)
container.BackgroundTransparency = 1
container.Parent = mainFrame

-- ===== ФУНКЦИЯ СОЗДАНИЯ ПЛАВНОГО ОКНА =====
local function createSmoothWindow(titleText, x, y, width, height)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, width, 0, height)
    frame.Position = UDim2.new(x, 0, y, 0)
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    frame.BackgroundTransparency = 0.3
    frame.BorderSizePixel = 1
    frame.BorderColor3 = Color3.fromRGB(100, 100, 150)
    frame.ClipsDescendants = true
    frame.Parent = container

    -- Плавная анимация появления
    frame.BackgroundTransparency = 1
    ts:Create(frame, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        BackgroundTransparency = 0.3
    }):Play()

    -- Заголовок
    local titleBar = Instance.new("TextLabel")
    titleBar.Size = UDim2.new(1, 0, 0, 25)
    titleBar.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
    titleBar.BackgroundTransparency = 0.5
    titleBar.Text = titleText
    titleBar.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleBar.Font = Enum.Font.GothamBold
    titleBar.TextSize = 14
    titleBar.Parent = frame

    -- Кнопка свернуть окно
    local minimizeBtn = Instance.new("TextButton")
    minimizeBtn.Size = UDim2.new(0, 20, 0, 20)
    minimizeBtn.Position = UDim2.new(1, -22, 0, 2)
    minimizeBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    minimizeBtn.Text = "—"
    minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    minimizeBtn.Font = Enum.Font.GothamBold
    minimizeBtn.TextSize = 16
    minimizeBtn.Parent = titleBar
    minimizeBtn.MouseButton1Click:Connect(function()
        frame.Visible = not frame.Visible
        minimizeBtn.Text = frame.Visible and "—" or "+"
    end)

    local innerContainer = Instance.new("Frame")
    innerContainer.Size = UDim2.new(1, -10, 1, -35)
    innerContainer.Position = UDim2.new(0, 5, 0, 30)
    innerContainer.BackgroundTransparency = 1
    innerContainer.Parent = frame

    return frame, innerContainer
end

-- ===== ОКНО 1: УПРАВЛЕНИЕ ПОЛЁТОМ =====
local flyFrame, flyContainer = createSmoothWindow("🛫 ПОЛЁТ", 0, 0, 180, 200)

local function createFlyButton(text, x, y, w, h, color, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, w, 0, h)
    btn.Position = UDim2.new(x, 0, y, 0)
    btn.BackgroundColor3 = color
    btn.BackgroundTransparency = 0.2
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    btn.Parent = flyContainer
    btn.MouseButton1Down:Connect(callback)
    btn.MouseButton1Up:Connect(function()
        if text == "⬆" or text == "⬇" then
            flyUp = 0
        end
    end)
    return btn
end

createFlyButton("ВПЕРЁД", 0.1, 0.2, 60, 30, Color3.fromRGB(100, 200, 255), function()
    if root then flyDir = flyDir + root.CFrame.LookVector end
end)
createFlyButton("НАЗАД", 0.1, 0.6, 60, 30, Color3.fromRGB(100, 200, 255), function()
    if root then flyDir = flyDir - root.CFrame.LookVector end
end)
createFlyButton("ВЛЕВО", 0.0, 0.4, 50, 30, Color3.fromRGB(100, 200, 255), function()
    if root then flyDir = flyDir - root.CFrame.RightVector end
end)
createFlyButton("ВПРАВО", 0.3, 0.4, 50, 30, Color3.fromRGB(100, 200, 255), function()
    if root then flyDir = flyDir + root.CFrame.RightVector end
end)
createFlyButton("⬆", 0.5, 0.2, 40, 30, Color3.fromRGB(0, 255, 0), function() flyUp = 1 end)
createFlyButton("⬇", 0.5, 0.6, 40, 30, Color3.fromRGB(255, 0, 0), function() flyUp = -1 end)
createFlyButton("СТОП", 0.3, 0.7, 80, 25, Color3.fromRGB(255, 200, 0), function()
    flyDir = Vector3.new()
    flyUp = 0
end)

-- ===== ОКНО 2: РЕСУРСЫ К СЕБЕ =====
local teleFrame, teleContainer = createSmoothWindow("📦 РЕСУРСЫ К СЕБЕ", 0.32, 0, 180, 200)

local function createTeleButton(text, y, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 28)
    btn.Position = UDim2.new(0.05, 0, 0, y)
    btn.BackgroundColor3 = color
    btn.BackgroundTransparency = 0.2
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.Parent = teleContainer
    btn.MouseButton1Click:Connect(function()
        local resourceName = text:gsub("📦 ", "")
        teleportResourceToMe(resourceName)
    end)
    return btn
end

local function teleportResourceToMe(resource)
    local count = 0
    for _, obj in pairs(ws:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name:lower():find(resource:lower()) then
            if obj.Parent and not obj.Parent:FindFirstChild("Humanoid") then
                obj.CFrame = root.CFrame + Vector3.new(0, 2, 0) + Vector3.new(math.random(-2, 2), 0, math.random(-2, 2))
                count = count + 1
                wait(0.01)
            end
        end
    end
    print("📦 Телепортировано " .. count .. " объектов " .. resource)
end

createTeleButton("📦 Топливо", 0.05, Color3.fromRGB(200, 100, 0))
createTeleButton("📦 Еда", 0.15, Color3.fromRGB(0, 200, 0))
createTeleButton("📦 Железо", 0.25, Color3.fromRGB(150, 150, 150))
createTeleButton("📦 Дерево", 0.35, Color3.fromRGB(100, 50, 0))
createTeleButton("📦 Камень", 0.45, Color3.fromRGB(80, 80, 80))
createTeleButton("📦 ВСЁ", 0.55, Color3.fromRGB(200, 200, 0), function()
    local types = {"топливо", "еда", "железо", "дерево", "камень"}
    for _, t in pairs(types) do
        teleportResourceToMe(t)
        wait(0.1)
    end
end)

-- ===== ОКНО 3: АВТОРУБКА =====
local farmFrame, farmContainer = createSmoothWindow("🌲 АВТОРУБКА", 0.66, 0, 150, 100)

local farmBtn = Instance.new("TextButton")
farmBtn.Size = UDim2.new(0.8, 0, 0, 40)
farmBtn.Position = UDim2.new(0.1, 0, 0.2, 0)
farmBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
farmBtn.BackgroundTransparency = 0.2
farmBtn.Text = "ВКЛЮЧИТЬ"
farmBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
farmBtn.Font = Enum.Font.GothamBold
farmBtn.TextSize = 16
farmBtn.Parent = farmContainer

farmBtn.MouseButton1Click:Connect(function()
    farmAura = not farmAura
    farmBtn.Text = farmAura and "ВЫКЛЮЧИТЬ" or "ВКЛЮЧИТЬ"
    farmBtn.BackgroundColor3 = farmAura and Color3.fromRGB(200, 0, 0) or Color3.fromRGB(0, 150, 0)
end)

-- ===== КНОПКА ВКЛЮЧЕНИЯ ПОЛЁТА =====
local flyToggleBtn = Instance.new("TextButton")
flyToggleBtn.Size = UDim2.new(0, 120, 0, 30)
flyToggleBtn.Position = UDim2.new(0.8, 0, 0.92, 0)
flyToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
flyToggleBtn.BackgroundTransparency = 0.2
flyToggleBtn.Text = "ПОЛЁТ ВКЛ"
flyToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
flyToggleBtn.Font = Enum.Font.GothamBold
flyToggleBtn.TextSize = 14
flyToggleBtn.Parent = screenGui
flyToggleBtn.MouseButton1Click:Connect(function()
    toggleFly()
    flyToggleBtn.Text = fly and "ПОЛЁТ ВЫКЛ" or "ПОЛЁТ ВКЛ"
    flyToggleBtn.BackgroundColor3 = fly and Color3.fromRGB(200, 0, 0) or Color3.fromRGB(0, 150, 255)
end)

-- ===== ФУНКЦИИ =====
local function toggleFly()
    fly = not fly
    if fly then
        bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        bv.Parent = root
    else
        if bv then bv:Destroy() bv = nil end
        flyDir = Vector3.new()
        flyUp = 0
    end
end

-- Авторубка
rs.Heartbeat:Connect(function()
    if farmAura and root then
        for _, obj in pairs(ws:GetDescendants()) do
            if obj:IsA("BasePart") and (obj.Name:lower():find("tree") or obj.Name:lower():find("wood") or obj.Name:lower():find("log")) then
                if obj.Parent and not obj.Parent:FindFirstChild("Humanoid") then
                    local dist = (root.Position - obj.Position).Magnitude
                    if dist <= farmRadius then
                        obj:Destroy()
                        wait(0.01)
                    end
                end
            end
        end
    end
end)

-- Полёт
rs.Heartbeat:Connect(function()
    if fly and bv and root then
        local move = flyDir + Vector3.new(0, flyUp, 0)
        if move.Magnitude > 0 then
            bv.Velocity = move.Unit * speed
        else
            bv.Velocity = Vector3.new()
        end
    end
end)

-- ===== ПЕРЕПОДКЛЮЧЕНИЕ =====
player.CharacterAdded:Connect(function(newChar)
    char = newChar
    root = char:WaitForChild("HumanoidRootPart")
    hum = char:WaitForChild("Humanoid")
    if fly then
        bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        bv.Parent = root
    end
end)

print("✅ ULTRA SCRIPT С ПЛАВНЫМ ИНТЕРФЕЙСОМ ЗАГРУЖЕН!")
print("🌊 На фоне — водопад!")
print("🔄 Весь скрипт можно свернуть кнопкой '—'")
