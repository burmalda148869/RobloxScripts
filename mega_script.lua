local btnESP = createButton("👁️ ESP", 0.55, Color3.fromRGB(0, 200, 100), function()
    toggleESP(not espEnabled)
    btnESP.Parent.BackgroundColor3 = espEnabled and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(0, 200, 100)
end)

local btnOff = createButton("❌ Отключить всё", 0.67, Color3.fromRGB(100, 100, 100), function()
    disableAll()
    btnFly.Parent.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
    btnNoclip.Parent.BackgroundColor3 = Color3.fromRGB(150, 0, 255)
    btnKill.Parent.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    btnJump.Parent.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
    btnESP.Parent.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
end)

-- ОБНОВЛЕНИЕ ESP ПРИ ПОЯВЛЕНИИ НОВЫХ ИГРОКОВ
game.Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function()
        wait(1)
        if espEnabled then updateESP() end
    end)
end)

-- ПОЛЁТ
local uis = game:GetService("UserInputService")
game:GetService("RunService").Heartbeat:Connect(function()
    if fly and bv then
        local move = Vector3.new()
        if uis:IsKeyDown(Enum.KeyCode.W) then move = move + root.CFrame.LookVector end
        if uis:IsKeyDown(Enum.KeyCode.S) then move = move - root.CFrame.LookVector end
        if uis:IsKeyDown(Enum.KeyCode.A) then move = move - root.CFrame.RightVector end
        if uis:IsKeyDown(Enum.KeyCode.D) then move = move + root.CFrame.RightVector end
        if uis:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0, 1, 0) end
        if uis:IsKeyDown(Enum.KeyCode.LeftShift) then move = move - Vector3.new(0, 1, 0) end
        if move.Magnitude > 0 then
            bv.Velocity = move.Unit * speed
        else
            bv.Velocity = Vector3.new()
        end
    end
end)

-- KILL AURA
game:GetService("RunService").Heartbeat:Connect(function()
    if not killAura then return end
    for _, plr in pairs(game.Players:GetPlayers()) do
        if plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local dist = (root.Position - plr.Character.HumanoidRootPart.Position).Magnitude
            if dist <= killRadius then
                local targetHum = plr.Character:FindFirstChild("Humanoid")
                if targetHum then targetHum.Health = 0 end
            end
        end
    end
end)

-- ПЕРЕПОДКЛЮЧЕНИЕ ПРИ СМЕРТИ
player.CharacterAdded:Connect(function(newChar)
    char = newChar
    root = char:WaitForChild("HumanoidRootPart")
    hum = char:WaitForChild("Humanoid")
    if fly then toggleFly(true) end
    if noclip then toggleNoclip(true) end
    if espEnabled then updateESP() end
end)

print("✅ MEGA SCRIPT с ESP загружен! Используй кнопки на экране.")
-- MEGA SCRIPT (ESP + Fly + Noclip + Kill Aura + Super Jump) by HOapew71
local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local root = char:WaitForChild("HumanoidRootPart")
local hum = char:WaitForChild("Humanoid")

-- ПЕРЕМЕННЫЕ
local fly = false
local noclip = false
local killAura = false
local superJump = false
local espEnabled = false
local speed = 60
local bv = nil
local killRadius = 30
local espObjects = {}

-- СОЗДАЁМ ГРАФИЧЕСКОЕ МЕНЮ (GUI)
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player.PlayerGui

local function createButton(text, posY, color, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 150, 0, 40)
    frame.Position = UDim2.new(0.8, 0, posY, 0)
    frame.BackgroundColor3 = color
    frame.BackgroundTransparency = 0.3
    frame.Parent = screenGui
    
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 1, 0)
    button.BackgroundColor3 = color
    button.Text = text
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.Font = Enum.Font.SourceSans
    button.TextScaled = true
    button.Parent = frame
    
    button.MouseButton1Click:Connect(callback)
    return button
end

-- ФУНКЦИИ
local function toggleFly(state)
    fly = state
    if fly then
        bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        bv.Parent = root
    else
        if bv then bv:Destroy() bv = nil end
    end
end

local function toggleNoclip(state)
    noclip = state
    for _, s in pairs(Enum.HumanoidStateType:GetEnumItems()) do
        hum:SetStateEnabled(s, not noclip)
    end
end

local function toggleKillAura(state)
    killAura = state
end

local function toggleSuperJump(state)
    superJump = state
    if superJump then
        hum.JumpPower = 150
    else
        hum.JumpPower = 50
    end
end

local function toggleESP(state)
    espEnabled = state
    if espEnabled then
        updateESP()
    else
        clearESP()
    end
end

local function clearESP()
    for _, h in pairs(espObjects) do
        h:Destroy()
    end
    espObjects = {}
end

local function updateESP()
    clearESP()
    if not espEnabled then return end
    for _, plr in pairs(game.Players:GetPlayers()) do
        if plr ~= player then
            local charESP = plr.Character
            if charESP and charESP:FindFirstChild("HumanoidRootPart") then
                local highlight = Instance.new("Highlight")
                highlight.FillColor = Color3.fromRGB(255, 0, 0)
                highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                highlight.Adornee = charESP
                highlight.Parent = charESP
                table.insert(espObjects, highlight)
            end
        end
    end
end

local function disableAll()
    toggleFly(false)
    toggleNoclip(false)
    toggleKillAura(false)
    toggleSuperJump(false)
    toggleESP(false)
end

-- КНОПКИ
local btnFly = createButton("🛫 Полёт", 0.15, Color3.fromRGB(0, 150, 255), function()
    toggleFly(not fly)
    btnFly.Parent.BackgroundColor3 = fly and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(0, 150, 255)
end)

local btnNoclip = createButton("🧱 Ноклип", 0.25, Color3.fromRGB(150, 0, 255), function()
    toggleNoclip(not noclip)
    btnNoclip.Parent.BackgroundColor3 = noclip and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(150, 0, 255)
end)

local btnKill = createButton("⚔️ Kill Aura", 0.35, Color3.fromRGB(255, 0, 0), function()
    toggleKillAura(not killAura)
    btnKill.Parent.BackgroundColor3 = killAura and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
end)

local btnJump = createButton("🚀 Супер прыжок", 0.45, Color3.fromRGB(255, 200, 0), function()
    toggleSuperJump(not superJump)
    btnJump.Parent.BackgroundColor3 = superJump and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 200, 0)
end)
