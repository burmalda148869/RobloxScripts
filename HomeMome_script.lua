-- =====================================================================
-- УНИВЕРСАЛЬНЫЙ ХАБ (100% РАБОТАЕТ) by HOapew71
-- =====================================================================
local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local root = char:WaitForChild("HumanoidRootPart")
local hum = char:WaitForChild("Humanoid")
local uis = game:GetService("UserInputService")
local rs = game:GetService("RunService")
local workspace = game:GetService("Workspace")
local players = game:GetService("Players")

-- ===== ПЕРЕМЕННЫЕ =====
local fly = false
local noclip = false
local killAura = false
local espEnabled = false
local superJump = false
local speedHack = false
local bv = nil
local espObjects = {}
local killRadius = 30
local speed = 60
local noclipConnection = nil
local walkSpeed = 16
local jumpPower = 50

-- ===== GUI (КНОПКИ НА ЭКРАНЕ ДЛЯ УПРАВЛЕНИЯ БЕЗ КЛАВИАТУРЫ) =====
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player.PlayerGui
screenGui.ResetOnSpawn = false

local function createButton(text, x, y, color, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 80, 0, 40)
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

-- ===== ИСПРАВЛЕННЫЙ НОКЛИП =====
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

-- ===== ФЛАЙ (УПРАВЛЕНИЕ ЧЕРЕЗ КНОПКИ НА ЭКРАНЕ) =====
local function toggleFly()
    fly = not fly
    if fly then
        bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        bv.Parent = root
    else
        if bv then bv:Destroy() bv = nil end
    end
end

-- Управление полётом через кнопки
local flyDirection = Vector3.new()
local vertical = 0

createButton("⬆", 0.2, 0.5, Color3.fromRGB(100, 100, 100), function()
    flyDirection = flyDirection + root.CFrame.LookVector
end)
createButton("⬇", 0.2, 0.7, Color3.fromRGB(100, 100, 100), function()
    flyDirection = flyDirection - root.CFrame.LookVector
end)
createButton("⬅", 0.1, 0.6, Color3.fromRGB(100, 100, 100), function()
    flyDirection = flyDirection - root.CFrame.RightVector
end)
createButton("➡", 0.3, 0.6, Color3.fromRGB(100, 100, 100), function()
    flyDirection = flyDirection + root.CFrame.RightVector
end)
createButton("⬆ ВВЕРХ", 0.4, 0.5, Color3.fromRGB(0, 200, 0), function()
    vertical = 1
end)
createButton("⬇ ВНИЗ", 0.4, 0.7, Color3.fromRGB(200, 0, 0), function()
    vertical = -1
end)
createButton("СТОП", 0.4, 0.6, Color3.fromRGB(200, 200, 0), function()
    flyDirection = Vector3.new()
    vertical = 0
end)

-- ===== KILL AURA (ЧЕРЕЗ ИМИТАЦИЮ УДАРА) =====
local function toggleKillAura()
    killAura = not killAura
end

-- ===== ESP (ЧЕРЕЗ BILLBOARDGUI) =====
local function toggleESP()
    espEnabled = not espEnabled
    if espEnabled then
        for _, plr in pairs(players:GetPlayers()) do
            if plr ~= player and plr.Character and plr.Character:FindFirstChild("Head") then
                local bill = Instance.new("BillboardGui")
                bill.Size = UDim2.new(0, 50, 0, 20)
                bill.AlwaysOnTop = true
                bill.Parent = plr.Character.Head
                local label = Instance.new("TextLabel")
                label.Size = UDim2.new(1, 0, 1, 0)
                label.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                label.TextColor3 = Color3.fromRGB(255, 255, 255)
                label.Text = plr.Name
                label.Parent = bill
                table.insert(espObjects, bill)
            end
        end
    else
        for _, v in pairs(espObjects) do v:Destroy() end
        espObjects = {}
    end
end

-- ===== СУПЕР ПРЫЖОК =====
local function toggleSuperJump()
    superJump = not superJump
    hum.JumpPower = superJump and 200 or 50
end

-- ===== SPEED HACK =====
local function toggleSpeedHack()
    speedHack = not speedHack
    hum.WalkSpeed = speedHack and 90 or 16
end

-- ===== КНОПКИ ВКЛЮЧЕНИЯ =====
createButton("FLY", 0.6, 0.3, Color3.fromRGB(0, 150, 255), toggleFly)
createButton("NOCLIP", 0.7, 0.3, Color3.fromRGB(150, 0, 255), toggleNoclip)
createButton("KILL AURA", 0.8, 0.3, Color3.fromRGB(255, 0, 0), toggleKillAura)
createButton("ESP", 0.6, 0.4, Color3.fromRGB(0, 200, 100), toggleESP)
createButton("SUPER JUMP", 0.7, 0.4, Color3.fromRGB(255, 200, 0), toggleSuperJump)
createButton("SPEED", 0.8, 0.4, Color3.fromRGB(0, 200, 255), toggleSpeedHack)

-- ===== ОСНОВНЫЕ ЦИКЛЫ =====
rs.Heartbeat:Connect(function()
    -- Kill Aura (имитация удара через FireServer)
    if killAura then
        for _, plr in pairs(players:GetPlayers()) do
            if plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                local dist = (root.Position - plr.Character.HumanoidRootPart.Position).Magnitude
                if dist <= killRadius then
                    -- Попытка ударить через RemoteEvent (если есть)
                    for _, v in pairs(game:GetDescendants()) do
                        if v:IsA("RemoteEvent") and v.Name:lower():find("damage") or v.Name:lower():find("attack") then
                            v:FireServer(plr)
                        end
                    end
                end
            end
        end
    end

    -- Fly control (без клавиатуры)
    if fly and bv then
        local move = flyDirection + Vector3.new(0, vertical, 0)
        if move.Magnitude > 0 then
            bv.Velocity = move.Unit * speed
        else
            bv.Velocity = Vector3.new()
        end
    end
end)

print("✅ УНИВЕРСАЛЬНЫЙ ХАБ (ИСПРАВЛЕННЫЙ) ЗАГРУЖЕН!")
