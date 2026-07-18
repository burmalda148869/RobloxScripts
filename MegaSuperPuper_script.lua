-- СКРИПТ "ДВИЖУХА" (без глитча) by HOapew71
local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local root = char:WaitForChild("HumanoidRootPart")
local hum = char:WaitForChild("Humanoid")
local lighting = game:GetService("Lighting")
local workspace = game:GetService("Workspace")
local players = game:GetService("Players")
local replicatedStorage = game:GetService("ReplicatedStorage")
local uis = game:GetService("UserInputService")
local rs = game:GetService("RunService")

-- ===== 1. ПОЛЁТ =====
local fly = true
local bv = Instance.new("BodyVelocity")
bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
bv.Parent = root

-- ===== 2. НОКЛИП =====
for _, s in pairs(Enum.HumanoidStateType:GetEnumItems()) do
    hum:SetStateEnabled(s, false)
end

-- ===== 3. КРАСНЫЙ ТЕКСТ =====
local function showWarning()
    local gui = Instance.new("ScreenGui")
    gui.Parent = player.PlayerGui
    gui.ResetOnSpawn = false
    local text = Instance.new("TextLabel")
    text.Size = UDim2.new(0, 650, 0, 120)
    text.Position = UDim2.new(0.5, -325, 0.5, -60)
    text.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    text.BackgroundTransparency = 0.4
    text.BorderSizePixel = 4
    text.BorderColor3 = Color3.fromRGB(255, 0, 0)
    text.Text = "Ну что, доигрался со скриптиками?))"
    text.TextColor3 = Color3.fromRGB(255, 0, 0)
    text.TextScaled = true
    text.Font = Enum.Font.Bangers
    text.Parent = gui
    spawn(function()
        for _ = 1, 12 do
            text.Visible = not text.Visible
            task.wait(0.25)
        end
        gui:Destroy()
    end)
end
showWarning()

-- ===== 4. СИРЕНА =====
local sound = Instance.new("Sound")
sound.SoundId = "rbxassetid://9120325124"
sound.Volume = 10
sound.Looped = true
sound.Parent = workspace
sound:Play()
game:GetService("Debris"):AddItem(sound, 10)

-- ===== 5. КРАСНЫЙ СКАЙБОКС =====
local sky = Instance.new("Sky")
sky.SkyboxBk = "rbxassetid://999999999"
sky.SkyboxDn = "rbxassetid://999999999"
sky.SkyboxFt = "rbxassetid://999999999"
sky.SkyboxLf = "rbxassetid://999999999"
sky.SkyboxRt = "rbxassetid://999999999"
sky.SkyboxUp = "rbxassetid://999999999"
sky.Parent = lighting
lighting.Ambient = Color3.fromRGB(255, 0, 0)
lighting.Brightness = 5
lighting.ClockTime = 0

-- ===== 6. ТЕЛЕПОРТ ВСЕХ =====
for _, plr in pairs(players:GetPlayers()) do
    if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
        plr.Character.HumanoidRootPart.CFrame = CFrame.new(0, 50, 0)
    end
end

-- ===== 7. ПОЛЁТ ДЛЯ ВСЕХ =====
for _, plr in pairs(players:GetPlayers()) do
    if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
        local b = Instance.new("BodyVelocity")
        b.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        b.Velocity = Vector3.new(0, 40, 0)
        b.Parent = plr.Character.HumanoidRootPart
        game:GetService("Debris"):AddItem(b, 3)
    end
end

-- ===== 8. СПАМ В ЧАТЕ =====
for i = 1, 25 do
    game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer("🔥 ДВИЖУХА! 🔥", "All")
    task.wait(0.05)
end

-- ===== 9. УПРАВЛЕНИЕ ПОЛЁТОМ =====
rs.Heartbeat:Connect(function()
    if fly and bv then
        local move = Vector3.new()
        if uis:IsKeyDown(Enum.KeyCode.W) then move = move + root.CFrame.LookVector end
        if uis:IsKeyDown(Enum.KeyCode.S) then move = move - root.CFrame.LookVector end
        if uis:IsKeyDown(Enum.KeyCode.A) then move = move - root.CFrame.RightVector end
        if uis:IsKeyDown(Enum.KeyCode.D) then move = move + root.CFrame.RightVector end
        if uis:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0, 1, 0) end
        if uis:IsKeyDown(Enum.KeyCode.LeftShift) then move = move - Vector3.new(0, 1, 0) end
        if move.Magnitude > 0 then
            bv.Velocity = move.Unit * 60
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
end)

print("🔥 ДВИЖУХА ЗАПУЩЕНА! БЕЗ ГЛИТЧА!")
