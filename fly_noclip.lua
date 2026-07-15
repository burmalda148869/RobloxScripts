-- Fly + Noclip (только нужное) by HOapew71
local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local root = char:WaitForChild("HumanoidRootPart")
local hum = char:WaitForChild("Humanoid")

local fly = false
local noclip = false
local speed = 60
local bv = nil

local function toggleFly(state)
    fly = state
    if fly then
        bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        bv.Parent = root
        print("✈️ Fly ON")
    else
        if bv then bv:Destroy() bv = nil end
        print("✈️ Fly OFF")
    end
end

local function toggleNoclip(state)
    noclip = state
    for _, s in pairs(Enum.HumanoidStateType:GetEnumItems()) do
        hum:SetStateEnabled(s, not noclip)
    end
    print(noclip and "🧱 Noclip ON" or "🧱 Noclip OFF")
end

local uis = game:GetService("UserInputService")
local rs = game:GetService("RunService")

uis.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.F then
        local newState = not fly
        toggleFly(newState)
        toggleNoclip(newState)
    end
end)

rs.Heartbeat:Connect(function()
    if not fly or not bv then return end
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
end)

player.CharacterAdded:Connect(function(newChar)
    char = newChar
    root = char:WaitForChild("HumanoidRootPart")
    hum = char:WaitForChild("Humanoid")
    if fly then
        toggleFly(true)
        toggleNoclip(true)
    end
end)

print("✅ Fly + Noclip загружены! Нажми F для включения.")
