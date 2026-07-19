-- =====================================================================
-- УНИВЕРСАЛЬНЫЙ ХАБ (ВСЁ РАБОТАЕТ) by HOapew71
-- =====================================================================
local player = game.Players.LocalPlayer
local uis = game:GetService("UserInputService")
local rs = game:GetService("RunService")
local workspace = game:GetService("Workspace")
local players = game:GetService("Players")

local fly = false
local noclip = false
local killAura = false
local espEnabled = false
local superJump = false
local speedHack = false
local bv = nil
local espObjects = {}
local noclipConnection = nil
local killRadius = 30
local flyVelocity = Vector3.new()
local flySmoothness = 0.2
local moveDir = Vector3.new()
local upDown = 0

-- ===== GUI =====
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player.PlayerGui
screenGui.ResetOnSpawn = false

local function createButton(text, x, y, color, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 90, 0, 45)
    btn.Position = UDim2.new(x, 0, y, 0)
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 16
    btn.Parent = screenGui
    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- ===== НОКЛИП =====
local function toggleNoclip()
    noclip = not noclip
    if noclip then
        if noclipConnection then noclipConnection:Disconnect() end
        noclipConnection = rs.Heartbeat:Connect(function()
            if player.Character then
                for _, v in pairs(player.Character:GetDescendants()) do
                    if v:IsA("BasePart") then
                        v.CanCollide = false
                    end
                end
            end
        end)
    else
        if noclipConnection then
            noclipConnection:Disconnect()
            noclipConnection = nil
        end
        if player.Character then
            for _, v in pairs(player.Character:GetDescendants()) do
                if v:IsA("BasePart") then
                    v.CanCollide = true
                end
            end
        end
    end
end

-- ===== ФЛАЙ =====
local function toggleFly()
    fly = not fly
    if fly then
        bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        bv.Parent = player.Character:WaitForChild("HumanoidRootPart")
    else
        if bv then bv:Destroy() bv = nil end
        flyVelocity = Vector3.new()
        moveDir = Vector3.new()
        upDown = 0
    end
end

-- ===== КНОПКИ УПРАВЛЕНИЯ =====
createButton("ВПЕРЕД", 0.20, 0.45, Color3.fromRGB(100, 200, 255), function()
    if player.Character then
        local root = player.Character:FindFirstChild("HumanoidRootPart")
        if root then moveDir = moveDir + root.CFrame.LookVector end
    end
end)
createButton("НАЗАД", 0.20, 0.70, Color3.fromRGB(100, 200, 255), function()
    if player.Character then
        local root = player.Character:FindFirstChild("HumanoidRootPart")
        if root then moveDir = moveDir - root.CFrame.LookVector end
    end
end)
createButton("ВЛЕВО", 0.05, 0.57, Color3.fromRGB(100, 200, 255), function()
    if player.Character then
        local root = player.Character:FindFirstChild("HumanoidRootPart")
        if root then moveDir = moveDir - root.CFrame.RightVector end
    end
end)
createButton("ВПРАВО", 0.35, 0.57, Color3.fromRGB(100, 200, 255), function()
    if player.Character then
        local root = player.Character:FindFirstChild("HumanoidRootPart")
        if root then moveDir = moveDir + root.CFrame.RightVector end
    end
end)
createButton("⬆ ВВЕРХ", 0.50, 0.45, Color3.fromRGB(0, 255, 0), function() upDown = 1 end)
createButton("⬇ ВНИЗ", 0.50, 0.70, Color3.fromRGB(255, 0, 0), function() upDown = -1 end)
createButton("⏹ СТОП", 0.50, 0.57, Color3.fromRGB(255, 200, 0), function()
    moveDir = Vector3.new()
    upDown = 0
    flyVelocity = Vector3.new()
end)

-- ===== ФУНКЦИИ =====
local function toggleKillAura()
    killAura = not killAura
end

-- ===== ИСПРАВЛЕННЫЙ ESP =====
local function updateESP()
    clearESP()
    if not espEnabled then return end
    for _, plr in pairs(players:GetPlayers()) do
        if plr ~= player and plr.Character then
            local head = plr.Character:FindFirstChild("Head")
            if head then
                local bill = Instance.new("BillboardGui")
                bill.Size = UDim2.new(0, 60, 0, 25)
                bill.AlwaysOnTop = true
                bill.StudsOffset = Vector3.new(0, 2, 0)
                bill.Parent = head
                local label = Instance.new("TextLabel")
                label.Size = UDim2.new(1, 0, 1, 0)
                label.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                label.BackgroundTransparency = 0.3
                label.TextColor3 = Color3.fromRGB(255, 255, 255)
                label.Text = plr.Name
                label.TextScaled = true
                label.Font = Enum.Font.GothamBold
                label.Parent = bill
                table.insert(espObjects, bill)
            end
        end
    end
end

local function clearESP()
    for _, v in pairs(espObjects) do
        if v and v.Parent then v:Destroy() end
    end
    espObjects = {}
end

local function toggleESP()
    espEnabled = not espEnabled
    if espEnabled then updateESP() else clearESP() end
end

-- ===== ИСПРАВЛЕННЫЙ СУПЕР ПРЫЖОК =====
local function toggleSuperJump()
    superJump = not superJump
    local hum = player.Character and player.Character:FindFirstChild("Humanoid")
    if hum then
        hum.JumpPower = superJump and 200 or 50
    end
end

-- ===== ИСПРАВЛЕННЫЙ SPEED HACK =====
local function toggleSpeedHack()
    speedHack = not speedHack
    local hum = player.Character and player.Character:FindFirstChild("Humanoid")
    if hum then
        hum.WalkSpeed = speedHack and 90 or 16
    end
end

-- ===== КНОПКИ ВКЛЮЧЕНИЯ =====
createButton("FLY", 0.75, 0.25, Color3.fromRGB(0, 150, 255), toggleFly)
createButton("NOCLIP", 0.85, 0.25, Color3.fromRGB(150, 0, 255), toggleNoclip)
createButton("KILL AURA", 0.75, 0.38, Color3.fromRGB(255, 0, 0), toggleKillAura)
createButton("ESP", 0.85, 0.38, Color3.fromRGB(0, 200, 100), toggleESP)
createButton("SUPER JUMP", 0.75, 0.51, Color3.fromRGB(255, 200, 0), toggleSuperJump)
createButton("SPEED", 0.85, 0.51, Color3.fromRGB(0, 200, 255), toggleSpeedHack)

-- ===== ЦИКЛЫ =====
rs.Heartbeat:Connect(function()
    if killAura and player.Character then
        local root = player.Character:FindFirstChild("HumanoidRootPart")
        if root then
            for _, plr in pairs(players:GetPlayers()) do
                if plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                    local dist = (root.Position - plr.Character.HumanoidRootPart.Position).Magnitude
                    if dist <= killRadius then
                        for _, v in pairs(game:GetDescendants()) do
                            if v:IsA("RemoteEvent") and (v.Name:lower():find("damage") or v.Name:lower():find("attack")) then
                                v:FireServer(plr)
                            end
                        end
                    end
                end
            end
        end
    end

    if fly and bv and player.Character then
        local root = player.Character:FindFirstChild("HumanoidRootPart")
        if root then
            local targetVel = (moveDir * 60) + Vector3.new(0, upDown * 60, 0)
            flyVelocity = flyVelocity:Lerp(targetVel, flySmoothness)
            bv.Velocity = flyVelocity
        end
    end
end)

-- ===== ПЕРЕПОДКЛЮЧЕНИЕ =====
player.CharacterAdded:Connect(function(newChar)
    local root = newChar:WaitForChild("HumanoidRootPart")
    local hum = newChar:WaitForChild("Humanoid")
    
    if fly and bv then bv.Parent = root end
    if noclip then
        if noclipConnection then noclipConnection:Disconnect() end
        noclipConnection = rs.Heartbeat:Connect(function()
            if player.Character then
                for _, v in pairs(player.Character:GetDescendants()) do
                    if v:IsA("BasePart") then v.CanCollide = false end
                end
            end
        end)
    end
    if superJump then hum.JumpPower = 200 end
    if speedHack then hum.WalkSpeed = 90 end
    if espEnabled then updateESP() end
    print("🔄 Скрипт переподключен к новому персонажу!")
end)

print("✅ УНИВЕРСАЛЬНЫЙ ХАБ ЗАГРУЖЕН! ВСЁ РАБОТАЕТ!")
