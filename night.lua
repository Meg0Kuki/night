-- 99 Nights in the Forest — Улучшенный скрипт
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local root = character:WaitForChild("HumanoidRootPart")

local settings = {
    autoChop = false,
    autoFuel = false,
    autoCook = false,
    killAura = false,
    autoPlant = false,
    godMode = false,
    speed = 50,
    jump = 80,
}

local connections = {}

-- Удаление скрипта
local function destroyScript()
    for _, conn in pairs(connections) do
        conn:Disconnect()
    end
    if ScreenGui then ScreenGui:Destroy() end
    print("Скрипт удалён!")
end

-- Простая GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "NightsScript"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = player:WaitForChild("PlayerGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 320, 0, 580)
Frame.Position = UDim2.new(0.75, 0, 0.1, 0)
Frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Frame.BorderSizePixel = 0
Frame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 50)
Title.BackgroundColor3 = Color3.fromRGB(0, 120, 0)
Title.Text = "99 Nights Script v2"
Title.TextColor3 = Color3.new(1,1,1)
Title.TextScaled = true
Title.Parent = Frame

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 4)
list.Parent = Frame

local function CreateBtn(text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 45)
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    btn.Text = text
    btn.TextColor3 = Color3.new(1,1,1)
    btn.TextScaled = true
    btn.Parent = Frame
    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- Улучшенные функции

local function getCampfire()
    return Workspace:FindFirstChild("Campfire", true) or Workspace:FindFirstChild("Fire", true)
end

-- Авто рубка деревьев (лучше поиск)
local function AutoChop()
    while settings.autoChop do
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj.Name:lower():find("tree") or obj.Name:lower():find("log") or 
               (obj:IsA("Model") and obj:FindFirstChild("Trunk")) then
                
                local part = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart")
                if part and (part.Position - root.Position).Magnitude < 60 then
                    -- Симуляция удара (если нет Remote — хотя бы телепорт + клик)
                    root.CFrame = part.CFrame * CFrame.new(0, 0, 5)
                    wait(0.1)
                end
            end
        end
        wait(0.3)
    end
end

-- Автоподпитка костра
local function AutoFuel()
    while settings.autoFuel do
        local fire = getCampfire()
        if fire then
            -- Попытка найти логи рядом и "положить" их
            for _, log in ipairs(Workspace:GetDescendants()) do
                if log.Name:lower():find("log") and (log.Position - fire.Position).Magnitude < 30 then
                    root.CFrame = log.CFrame * CFrame.new(0, 5, 0)
                    wait(0.2)
                end
            end
        end
        wait(4)
    end
end

-- Kill Aura
local function KillAura()
    while settings.killAura do
        for _, enemy in ipairs(Workspace:GetDescendants()) do
            local hum = enemy:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 and enemy ~= character then
                local eRoot = enemy:FindFirstChild("HumanoidRootPart")
                if eRoot and (eRoot.Position - root.Position).Magnitude < 35 then
                    root.CFrame = eRoot.CFrame * CFrame.new(0, 0, 3)
                    -- Здесь можно добавить mouse1click() если эксплойтер позволяет
                    wait(0.15)
                end
            end
        end
        wait(0.1)
    end
end

-- Автопосадка вокруг костра
local function AutoPlantCircle()
    while settings.autoPlant do
        local fire = getCampfire()
        if fire then
            local center = fire.Position
            for i = 0, 11 do
                local rad = i * (math.pi * 2 / 12)
                local pos = center + Vector3.new(math.cos(rad) * 10, 3, math.sin(rad) * 10)
                root.CFrame = CFrame.new(pos)
                wait(0.4) -- время на посадку
            end
        end
        wait(8)
    end
end

-- Bring All
local function BringAll(typeName)
    for _, item in ipairs(Workspace:GetDescendants()) do
        if item.Name:lower():find(typeName) then
            local part = item:FindFirstChild("HumanoidRootPart") or item:FindFirstChildWhichIsA("BasePart")
            if part then
                root.CFrame = part.CFrame * CFrame.new(0, 8, 0)
                wait(0.15)
            end
        end
    end
end

-- God Mode
local function GodMode()
    while settings.godMode do
        if humanoid then
            humanoid.Health = humanoid.MaxHealth
            humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        end
        wait(0.2)
    end
end

-- Кнопки
CreateBtn("Авто Рубка Деревьев: OFF", function(btn)
    settings.autoChop = not settings.autoChop
    btn.Text = "Авто Рубка Деревьев: " .. (settings.autoChop and "ON" or "OFF")
    if settings.autoChop then table.insert(connections, RunService.Heartbeat:Connect(AutoChop)) end
end)

CreateBtn("Автоподпитка Костра: OFF", function(btn)
    settings.autoFuel = not settings.autoFuel
    btn.Text = "Автоподпитка Костра: " .. (settings.autoFuel and "ON" or "OFF")
    if settings.autoFuel then table.insert(connections, RunService.Heartbeat:Connect(AutoFuel)) end
end)

CreateBtn("Автоприготовление: OFF", function(btn)
    settings.autoCook = not settings.autoCook
    btn.Text = "Автоприготовление: " .. (settings.autoCook and "ON" or "OFF")
    -- Добавь свою логику приготовления если найдёшь Remote
end)

CreateBtn("Kill Aura: OFF", function(btn)
    settings.killAura = not settings.killAura
    btn.Text = "Kill Aura: " .. (settings.killAura and "ON" or "OFF")
    if settings.killAura then table.insert(connections, RunService.Heartbeat:Connect(KillAura)) end
end)

CreateBtn("Автосадка Саженцев (круг): OFF", function(btn)
    settings.autoPlant = not settings.autoPlant
    btn.Text = "Автосадка Саженцев: " .. (settings.autoPlant and "ON" or "OFF")
    if settings.autoPlant then table.insert(connections, RunService.Heartbeat:Connect(AutoPlantCircle)) end
end)

CreateBtn("Принести ВСЮ ЕДУ", function() BringAll("food") end)
CreateBtn("Принести ВЕСЬ ЛОМ", function() BringAll("scrap") end)

CreateBtn("ТП к Костру", function()
    local fire = getCampfire()
    if fire then root.CFrame = fire.CFrame * CFrame.new(8, 0, 0) end
end)

CreateBtn("ТП к Детям", function()
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v.Name:lower():find("kid") or v.Name:lower():find("child") then
            local p = v:FindFirstChild("HumanoidRootPart") or v.PrimaryPart
            if p then root.CFrame = p.CFrame end
        end
    end
end)

CreateBtn("Режим Бога: OFF", function(btn)
    settings.godMode = not settings.godMode
    btn.Text = "Режим Бога: " .. (settings.godMode and "ON" or "OFF")
    if settings.godMode then table.insert(connections, RunService.Heartbeat:Connect(GodMode)) end
end)

CreateBtn("Скорость +", function() settings.speed = settings.speed + 10; humanoid.WalkSpeed = settings.speed end)
CreateBtn("Скорость -", function() settings.speed = math.max(16, settings.speed - 10); humanoid.WalkSpeed = settings.speed end)
CreateBtn("Прыжок +", function() settings.jump = settings.jump + 20; humanoid.JumpPower = settings.jump end)

CreateBtn("УБРАТЬ СКРИПТ", destroyScript)

print("Скрипт загружен! Нажми УБРАТЬ СКРИПТ чтобы удалить.")

-- Постоянное обновление скорости
table.insert(connections, RunService.RenderStepped:Connect(function()
    if humanoid then
        humanoid.WalkSpeed = settings.speed
        humanoid.JumpPower = settings.jump
    end
end))
