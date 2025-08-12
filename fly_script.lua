-- LocalScript (StarterPlayerScripts)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
 
local player = Players.LocalPlayer
 
-- Ayarlar
local FlySpeed = 60              -- Uçarken yatay hız
local VerticalSpeed = 60         -- Yukarı/aşağı hız
local ToggleKeybind = Enum.KeyCode.F -- isteğe bağlı kısayol (düğmeye alternatif)
 
-- Koyu tema GUI oluşturma
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FlyToggleGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")
 
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 160, 0, 44)
frame.Position = UDim2.new(0.02, 0, 0.02, 0)
frame.AnchorPoint = Vector2.new(0,0)
frame.BackgroundTransparency = 0.15
frame.BackgroundColor3 = Color3.fromRGB(25,25,25)
frame.BorderSizePixel = 0
frame.Parent = screenGui
frame.ZIndex = 2
frame.ClipsDescendants = true
 
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -8, 0, 20)
title.Position = UDim2.new(0, 4, 0, 4)
title.BackgroundTransparency = 1
title.Text = "Fly"
title.TextColor3 = Color3.fromRGB(255,255,255)
title.Font = Enum.Font.GothamSemibold
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame
 
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, -8, 0, 20)
toggleBtn.Position = UDim2.new(0, 4, 0, 20)
toggleBtn.Text = "Aç"
toggleBtn.Font = Enum.Font.Gotham
toggleBtn.TextSize = 16
toggleBtn.TextColor3 = Color3.fromRGB(255,255,255)
toggleBtn.BackgroundTransparency = 0.1
toggleBtn.BackgroundColor3 = Color3.fromRGB(40,40,40)
toggleBtn.BorderSizePixel = 0
toggleBtn.Parent = frame
 
-- Uçma mantığı (Local)
local flying = false
local bv -- BodyVelocity
local upDown = 0
local moveVec = Vector3.new(0,0,0)
local rootPart, humanoid
 
local function createBV(part)
    if not part then return end
    if bv and bv.Parent then bv:Destroy() end
    bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1e5,1e5,1e5)
    bv.Velocity = Vector3.new(0,0,0)
    bv.P = 3000
    bv.Parent = part
end
 
local function enableFly(char)
    if not char then return end
    rootPart = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
    humanoid = char:FindFirstChildOfClass("Humanoid")
    if not rootPart then return end
    createBV(rootPart)
    flying = true
end
 
local function disableFly()
    flying = false
    if bv and bv.Parent then
        bv:Destroy()
        bv = nil
    end
end
 
-- Input handling
local keys = {}
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.UserInputType == Enum.UserInputType.Keyboard then
        keys[input.KeyCode] = true
        if input.KeyCode == ToggleKeybind then
            -- kısayol ile toggle
            if flying then disableFly() toggleBtn.Text = "Aç" else
                if player.Character then enableFly(player.Character) toggleBtn.Text = "Kapat" end
            end
        end
        if input.KeyCode == Enum.KeyCode.Space then upDown = 1 end
        if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.LeftShift then upDown = -1 end
    end
end)
 
UserInputService.InputEnded:Connect(function(input, gameProcessed)
    if input.UserInputType == Enum.UserInputType.Keyboard then
        keys[input.KeyCode] = nil
        if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.LeftShift then
            upDown = 0
        end
    end
end)
 
-- GUI butonuna tıklama
toggleBtn.MouseButton1Click:Connect(function()
    if flying then
        disableFly()
        toggleBtn.Text = "Aç"
    else
        if player.Character then
            enableFly(player.Character)
            toggleBtn.Text = "Kapat"
        end
    end
end)
 
-- Karakter değişince güvenli kapatma / yeniden bağlama
local function onCharacterAdded(char)
    disableFly()
    -- kısa gecikme ile root hazır olunca otomatik fly açmak istersen burayı düzenle
    char:WaitForChild("Humanoid", 5)
    char:WaitForChild("HumanoidRootPart", 5)
end
 
player.CharacterAdded:Connect(onCharacterAdded)
if player.Character then onCharacterAdded(player.Character) end
 
-- Ana döngü: uçuş vektörünü hesaplar
RunService.RenderStepped:Connect(function(dt)
    if not flying or not bv or not rootPart then return end
 
    -- yön vektörü (kamera bazlı)
    local camera = workspace.CurrentCamera
    local forward = camera.CFrame.LookVector
    local right = camera.CFrame.RightVector
 
    local move = Vector3.new(0,0,0)
    if keys[Enum.KeyCode.W] then move = move + Vector3.new(forward.X, 0, forward.Z) end
    if keys[Enum.KeyCode.S] then move = move - Vector3.new(forward.X, 0, forward.Z) end
    if keys[Enum.KeyCode.A] then move = move - Vector3.new(right.X, 0, right.Z) end
    if keys[Enum.KeyCode.D] then move = move + Vector3.new(right.X, 0, right.Z) end
 
    move = move.Unit ~= move and move.Unit or move -- normalize only if non-zero
    local horizVel = move * FlySpeed
 
    local vertVel = Vector3.new(0, upDown * VerticalSpeed, 0)
 
    -- hedef hız: yatay + dikey
    local targetVel = Vector3.new(horizVel.X, vertVel.Y, horizVel.Z)
 
    -- uygulama
    bv.Velocity = targetVel
end)
 
-- Oyuncu öldüğünde veya humanoid yoksa kapat
RunService.Heartbeat:Connect(function()
    if player.Character then
        local h = player.Character:FindFirstChildOfClass("Humanoid")
        if h and h.Health <= 0 and flying then
            disableFly()
            toggleBtn.Text = "Aç"
        end
    end
end)
