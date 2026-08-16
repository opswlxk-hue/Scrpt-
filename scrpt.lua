--[[
    زر Roblox GUI أنيق - قابل للسحب بإصبع واحد فقط، مع دعم الماوس
    مدمج معه وظيفة الإطلاق الخارقة (Shoot Murderer)
--]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

----------------------------------------------------------------
-- 1) وظيفة الإطلاق الخارقة
----------------------------------------------------------------
local function ShootMurderer()
    local character = player.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local gun = character:FindFirstChild("Gun") or player.Backpack:FindFirstChild("Gun")
    if not gun then return end

    if gun.Parent == player.Backpack then humanoid:EquipTool(gun) end
    
    local murdererChar = nil
    local shortestDist = math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and p.Character then
            local char = p.Character
            if char:FindFirstChild("Knife") or (p:FindFirstChild("Backpack") and p.Backpack:FindFirstChild("Knife")) then
                local root = char:FindFirstChild("HumanoidRootPart")
                local myRoot = character:FindFirstChild("HumanoidRootPart")
                if root and myRoot then
                    local dist = (root.Position - myRoot.Position).Magnitude
                    if dist < shortestDist then shortestDist = dist; murdererChar = char end
                end
            end
        end
    end
    
    if not murdererChar then return end
    local targetPart = murdererChar:FindFirstChild("UpperTorso") or murdererChar:FindFirstChild("HumanoidRootPart")
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    local origin = rootPart and rootPart.CFrame or CFrame.new()
    
    local velocity = targetPart.AssemblyLinearVelocity or Vector3.new(0, 0, 0)
    local dist = (targetPart.Position - origin.Position).Magnitude
    local predictedPosition = targetPart.Position + (velocity * (dist / 350) * 1.2)
    
    local shootRemote = gun:FindFirstChild("Shoot")
    if shootRemote and shootRemote:IsA("RemoteEvent") then
        shootRemote:FireServer(origin, CFrame.new(predictedPosition))
        task.spawn(function()
            task.wait(0.03) -- سرعة خارقة
            if gun and gun.Parent == character then humanoid:UnequipTools() end
        end)
    end
end

----------------------------------------------------------------
-- 2) إنشاء الواجهة
----------------------------------------------------------------
local screenGui = Instance.new("ScreenGui", playerGui)
screenGui.Name = "MurdererShooterGui"
screenGui.ResetOnSpawn = false -- لن يختفي عند الموت لأن الزر سيظل موجوداً في الـ PlayerGui

local button = Instance.new("ImageButton", screenGui)
button.Name = "MainButton"
button.Size = UDim2.new(0, 150, 0, 60)
button.Position = UDim2.new(0.5, -75, 0.5, -30)
button.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
button.BackgroundTransparency = 0.2
button.AutoButtonColor = false
button.ZIndex = 2

local textLabel = Instance.new("TextLabel", button)
textLabel.Size = UDim2.new(1, 0, 1, 0)
textLabel.Text = "Shoot Murderer"
textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
textLabel.Font = Enum.Font.SourceSansBold
textLabel.TextSize = 18
textLabel.BackgroundTransparency = 1

Instance.new("UICorner", button).CornerRadius = UDim.new(0, 12)
local stroke = Instance.new("UIStroke", button)
stroke.Color = Color3.fromRGB(255, 0, 0)
stroke.Thickness = 3

----------------------------------------------------------------
-- 3) منطق السحب والضغط
----------------------------------------------------------------
local dragging = false
local activeInput = nil
local dragStartInputPos = nil
local dragStartButtonPos = nil

button.InputBegan:Connect(function(input)
    if dragging then return end
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        activeInput = input
        dragStartInputPos = input.Position
        dragStartButtonPos = button.Position
        TweenService:Create(button, TweenInfo.new(0.1), {Size = UDim2.new(0, 140, 0, 55)}):Play()
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == activeInput and dragging then
        local delta = input.Position - dragStartInputPos
        button.Position = UDim2.new(dragStartButtonPos.X.Scale, dragStartButtonPos.X.Offset + delta.X, dragStartButtonPos.Y.Scale, dragStartButtonPos.Y.Offset + delta.Y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input == activeInput then
        TweenService:Create(button, TweenInfo.new(0.1), {Size = UDim2.new(0, 150, 0, 60)}):Play()
        local delta = (input.Position - dragStartInputPos).Magnitude
        if delta < 15 then ShootMurderer() end
        dragging = false
        activeInput = nil
    end
end)
