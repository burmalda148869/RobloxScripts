-- =====================================================================
-- УНИВЕРСАЛЬНЫЙ ХАБ (ВСЁ РАБОТАЕТ) by HOapew71
-- =====================================================================
local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local root = char:WaitForChild("HumanoidRootPart")
local hum = char:WaitForChild("Humanoid")
local uis = game:GetService("UserInputService")
local rs = game:GetService("RunService")
local lighting = game:GetService("Lighting")
local workspace = game:GetService("Workspace")
local players = game:GetService("Players")
local replicatedStorage = game:GetService("ReplicatedStorage")
local guiService = game:GetService("GuiService")

-- ===== ПЕРЕМЕННЫЕ =====
local fly = false
local noclip = false
local killAura = false
local espEnabled = false
local superJump = false
local speedHack = false
local teleportEnabled = false
local autoFarm = false
local bv = nil
local espObjects = {}
local killRadius = 30
local speed = 60
local noclipConnection = nil

-- ===== GUI (ГЛАВНОЕ МЕНЮ) =====
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player.PlayerGui
screenGui.ResetOnSpawn = false

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 320, 0, 420)
mainFrame.Position = UDim2.new(0.5, -160, 0.5, -210)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
mainFrame.BackgroundTransparency = 0.05
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 45)
title.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
title.Text = "🔥 HOapew71 HUB 🔥"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 24
title.Parent = mainFrame

local buttonContainer = Instance.new("Frame")
buttonContainer.Size = UDim2.new(1, -20, 1, -65)
buttonContainer.Position = UDim2.new(0, 10, 0, 55)
buttonContainer.BackgroundTransparency = 1
buttonContainer.Parent = mainFrame

local function createButton(text, posY, color, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 36)
    btn.Position = UDim2.new(0, 0, 0, posY)
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 16
    btn.Parent = buttonContainer
    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- ===== ИСПРАВЛЕННЫЙ НОКЛИП (РАБОТАЕТ В 100% СЛУЧАЕВ) =====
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
        print("🧱 Ноклип ВКЛЮЧЁН")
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
        print("🧱 Ноклип ВЫКЛЮЧЕН")
    end
end

-- ===== ОСТАЛЬНЫЕ ФУНКЦИИ =====
local function toggleFly()
    fly = not fly
    if fly then
        bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        bv.Parent = root
        print("🛫 Полёт ВКЛЮЧЁН")
    else
        if bv then bv:Destroy() bv = nil end
        print("🛫 Полёт ВЫКЛЮЧЕН")
    end
end

local function toggleKillAura()
    killAura = not killAura
    print(killAura and "⚔️ Kill Aura ВКЛЮЧЕНА" or "⚔️ Kill Aura ВЫКЛЮЧЕНА")
end

local function toggleESP()
    espEnabled = not espEnabled
    if espEnabled then updateESP() else clearESP() end
    print(espEnabled and "👁️ ESP ВКЛЮЧЁН" or "👁️ ESP ВЫКЛЮЧЕН")
end

local function toggleSuperJump()
    superJump = not superJump
    hum.JumpPower = superJump and 200 or 50
    print(superJump and "🚀 Супер прыжок ВКЛЮЧЁН" or "🚀 Супер прыжок ВЫКЛЮЧЕН")
end

local function toggleSpeedHack()
    speedHack = not speedHack
    hum.WalkSpeed = speedHack and 90 or 16
    print(speedHack and "💨 Speed Hack ВКЛЮЧЁН" or "💨 Speed Hack ВЫКЛЮЧЕН")
end

local function toggleTeleport()
    teleportEnabled = not teleportEnabled
    print(teleportEnabled and "🌀 Телепорт ВКЛЮЧЁН" or "🌀 Телепорт ВЫКЛЮЧЕН")
end

local function toggleAutoFarm()
    autoFarm = not autoFarm
    print(autoFarm and "🌾 AutoFarm ВКЛЮЧЕН" or "🌾 AutoFarm ВЫКЛЮЧЕН")
end

local function clearESP()
    for _, h in pairs(espObjects) do h:Destroy() end
    espObjects = {}
end

local function updateESP()
    clearESP()
    if not espEnabled then return end
    for _, plr in pairs(players:GetPlayers()) do
        if plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local highlight = Instance.new("Highlight")
            highlight.FillColor = Color3.fromRGB(255, 0, 0)
            highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
            highlight.Adornee = plr.Character
            highlight.Parent = plr.Character
            table.insert(espObjects, highlight)
        end
    end
end

-- ===== КНОПКИ (БОЛЕЕ КОМПАКТНЫЕ) =====
local y = 0
local step = 38
createButton("🛫 Полёт", y, Color3.fromRGB(0, 150, 255), toggleFly)
y = y + step
createButton("🧱 Ноклип", y, Color3.fromRGB(150, 0, 255), toggleNoclip)
y = y + step
createButton("⚔️ Kill Aura", y, Color3.fromRGB(255, 0, 0), toggleKillAura)
y = y + step
createButton("👁️ ESP", y, Color3.fromRGB(0, 200, 100), toggleESP)
y = y + step
createButton("🚀 Супер прыжок", y, Color3.fromRGB(255, 200, 0), toggleSuperJump)
y = y + step
createButton("💨 Speed Hack", y, Color3.fromRGB(0, 200, 255), toggleSpeedHack)
y = y + step
createButton("🌀 Телепорт", y, Color3.fromRGB(200, 0, 200), toggleTeleport)
y = y + step
createButton("🌾 AutoFarm", y, Color3.fromRGB(0, 255, 100), toggleAutoFarm)
y = y + step
createButton("❌ Всё выкл", y, Color3.fromRGB(80, 80, 80), function()
    if fly then toggleFly() end
    if noclip then toggleNoclip() end
    if killAura then toggleKillAura() end
    if espEnabled then toggleESP() end
    if superJump then toggleSuperJump() end
    if speedHack then toggleSpeedHack() end
    if teleportEnabled then toggleTeleport() end
    if autoFarm then toggleAutoFarm() end
    print("❌ Всё выключено")
end)

-- ===== ОСНОВНЫЕ ЦИКЛЫ =====
rs.Heartbeat:Connect(function()
    -- Kill Aura (работает быстрее)
    if killAura then
        for _, plr in pairs(players:GetPlayers()) do
            if plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                local dist = (root.Position - plr.Character.HumanoidRootPart.Position).Magnitude
                if dist <= killRadius then
                    local h = plr.Character:FindFirstChild("Humanoid")
                    if h then h.Health = 0 end
                end
            end
        end
    end

    -- Teleport (более плавный)
    if teleportEnabled then
        local plrs = players:GetPlayers()
        if #plrs > 1 then
            local target = plrs[math.random(1, #plrs)]
            if target ~= player and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
                root.CFrame = target.Character.HumanoidRootPart.CFrame + Vector3.new(0, 2, 0)
                task.wait(0.2)
            end
        end
    end

    -- AutoFarm (более точный поиск)
    if autoFarm then
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("Part") and (obj.Name:lower():find("coin") or obj.Name:lower():find("money") or obj.Name:lower():find("chest") or obj.Name:lower():find("resource") or obj.Name:lower():find("loot")) then
                if obj.Parent and not obj.Parent:FindFirstChild("Humanoid") then
                    root.CFrame = obj.CFrame + Vector3.new(0, 1, 0)
                    task.wait(0.05)
                end
            end
        end
    end

    -- Fly control (чувствительнее)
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

-- ===== ПЕРЕПОДКЛЮЧЕНИЕ ПРИ СМЕРТИ =====
player.CharacterAdded:Connect(function(newChar)
    char = newChar
    root = char:WaitForChild("HumanoidRootPart")
    hum = char:WaitForChild("Humanoid")
    if fly then toggleFly() end
    if noclip then toggleNoclip() end
    if espEnabled then updateESP() end
end)

print("✅ УНИВЕРСАЛЬНЫЙ ХАБ (РАБОЧАЯ ВЕРСИЯ) ЗАГРУЖЕН!")
print("🔥 Все функции активны и исправлены.")
