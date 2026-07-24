-- =====================================================================
-- АВТОФАРМ МОНЕТ by HOapew71
-- =====================================================================
local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local root = char:WaitForChild("HumanoidRootPart")
local hum = char:WaitForChild("Humanoid")
local rs = game:GetService("RunService")
local ws = game:GetService("Workspace")

-- ===== ПЕРЕМЕННЫЕ =====
local autoFarm = false
local farmRadius = 100

-- ===== GUI =====
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player.PlayerGui
screenGui.ResetOnSpawn = false

local function createButton(text, x, y, color, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 120, 0, 40)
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

-- ===== АВТОФАРМ МОНЕТ =====
local function toggleAutoFarm()
    autoFarm = not autoFarm
    print(autoFarm and "🪙 Автофарм монет ВКЛ" or "🪙 Автофарм монет ВЫКЛ")
end

createButton("🪙 Фарм монет", 0.1, 0.1, Color3.fromRGB(255, 215, 0), toggleAutoFarm)

-- ===== ОСНОВНОЙ ЦИКЛ =====
rs.Heartbeat:Connect(function()
    if autoFarm and root then
        for _, obj in pairs(ws:GetDescendants()) do
            if obj:IsA("BasePart") and obj.Name:lower():find("coin") then
                if obj.Parent and not obj.Parent:FindFirstChild("Humanoid") then
                    local dist = (root.Position - obj.Position).Magnitude
                    if dist <= farmRadius then
                        root.CFrame = obj.CFrame + Vector3.new(0, 1, 0)
                        task.wait(0.1)
                        -- Попытка собрать (если есть инструмент)
                        local tool = char:FindFirstChildOfClass("Tool")
                        if tool then
                            tool:Activate()
                        end
                    end
                end
            end
        end
    end
end)

print("✅ Автофарм монет загружен! Нажми кнопку для включения.")
