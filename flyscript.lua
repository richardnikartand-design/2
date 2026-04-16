-- FLY SCRIPT (CFrame-based, менее заметен для античита)
local player = game.Players.LocalPlayer
local mouse = player:GetMouse()
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local flying = false
local speed = 2
local bodyVelocity = nil

local function getRoot()
    local char = player.Character
    if not char then return nil end
    return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
end

local function startFly()
    local root = getRoot()
    if not root then return end
    local humanoid = player.Character:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    -- Отключаем гравитацию и контроль
    humanoid.PlatformStand = true
    humanoid.AutoRotate = false
    
    -- Сохраняем оригинальную скорость ходьбы
    humanoid.WalkSpeed = 0
    humanoid.JumpPower = 0
    
    flying = true
end

local function stopFly()
    local root = getRoot()
    local humanoid = player.Character and player.Character:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.PlatformStand = false
        humanoid.AutoRotate = true
        humanoid.WalkSpeed = 16
        humanoid.JumpPower = 50
    end
    flying = false
end

-- Перемещение через CFrame
local function updateFly()
    if not flying then return end
    local root = getRoot()
    if not root then return end
    
    local move = Vector3.new(0,0,0)
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + Vector3.new(0,0,-1) end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move + Vector3.new(0,0,1) end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move + Vector3.new(-1,0,0) end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + Vector3.new(1,0,0) end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0,1,0) end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then move = move + Vector3.new(0,-1,0) end
    
    if move.Magnitude > 0 then
        move = move.Unit
    end
    
    local camera = workspace.CurrentCamera
    local forward = camera.CFrame.LookVector
    local right = camera.CFrame.RightVector
    local up = camera.CFrame.UpVector
    
    local velocity = (forward * move.Z + right * move.X + up * move.Y) * speed
    root.CFrame = root.CFrame + velocity
end

-- Включение/выключение по клавише X
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.X then
        if flying then
            stopFly()
        else
            startFly()
        end
    end
end)

RunService.Heartbeat:Connect(updateFly)

player.CharacterAdded:Connect(function()
    if flying then
        task.wait(0.2)
        startFly()
    end
end)

print("FLY SCRIPT LOADED. Press X to toggle fly. Move with WASD + Space/Shift")
