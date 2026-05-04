--[[
    Universal God Mode (бесконечные жизни)
    Для Delta Executor (Android)
    Одна перетаскиваемая кнопка ⚡
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- Состояние
local godMode = false

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "GodMode"
gui.ResetOnSpawn = false
gui.Parent = player:FindFirstChild("PlayerGui") or game:GetService("CoreGui")

local mainBtn = Instance.new("TextButton")
mainBtn.Size = UDim2.new(0, 55, 0, 55)
mainBtn.Position = UDim2.new(0.5, -27, 0.75, 0)
mainBtn.Text = "💀"
mainBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
mainBtn.TextColor3 = Color3.new(1, 1, 1)
mainBtn.Font = Enum.Font.SourceSansBold
mainBtn.TextSize = 24
mainBtn.BorderSizePixel = 0
mainBtn.ZIndex = 100
mainBtn.Parent = gui
Instance.new("UICorner", mainBtn).CornerRadius = UDim.new(0, 27)

-- Функция защиты персонажа
local function protectCharacter(character)
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end

    -- Защита от урона
    humanoid:GetPropertyChangedSignal("Health"):Connect(function()
        if godMode and humanoid.Health > 0 then
            humanoid.Health = humanoid.MaxHealth
        end
    end)

    -- Убираем урон от падения
    humanoid.UseJumpPower = true
    humanoid.JumpPower = 0  -- чтобы не получать урон от падения
    humanoid.FloorMaterial = Enum.Material.Plastic
    humanoid.HipHeight = 0
end

-- Применяем к текущему персонажу
if player.Character then
    protectCharacter(player.Character)
end
player.CharacterAdded:Connect(protectCharacter)

-- Клик по кнопке
mainBtn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        godMode = not godMode
        mainBtn.Text = godMode and "👑" or "💀"
        mainBtn.BackgroundColor3 = godMode and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(50, 50, 50)

        -- Применяем эффект сразу
        local char = player.Character
        if char and godMode then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.MaxHealth = math.max(hum.MaxHealth, 9999)
                hum.Health = hum.MaxHealth
            end
        end
    end
end)

-- Непрерывное обновление здоровья
RunService.Heartbeat:Connect(function()
    if not godMode then return end
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 then
        hum.MaxHealth = math.max(hum.MaxHealth, 9999)
        hum.Health = hum.MaxHealth
    end
end)

-- Перемещение кнопки
local dragObj, dragStart, objStart, pressTime = nil, nil, nil, 0
local isDrag = false

mainBtn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        pressTime, isDrag = tick(), false
        dragObj, dragStart, objStart = mainBtn, i.Position or UIS:GetMouseLocation(), mainBtn.Position
    end
end)

UIS.InputChanged:Connect(function(i)
    if dragObj and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
        local pos = i.Position or UIS:GetMouseLocation()
        local d = pos - dragStart
        if d.Magnitude > 8 then isDrag = true end
        if isDrag then
            dragObj.Position = UDim2.new(objStart.X.Scale, objStart.X.Offset + d.X, objStart.Y.Scale, objStart.Y.Offset + d.Y)
        end
    end
end)

UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        if not isDrag and tick() - pressTime < 0.35 and dragObj == mainBtn then
            -- Переключатель уже обработан выше
        end
        dragObj, isDrag = nil, false
    end
end)

print("✅ God Mode готов! Тап по кнопке 💀 включает бессмертие.")
