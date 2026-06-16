local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local VirtualInputManager = game:GetService("VirtualInputManager")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")

local Settings = {
    Aimbot = true,
    AimbotMode = "Camera",
    AimbotKey = "MouseButton2",
    AimbotFOV = 250,
    AimbotSmooth = 0.12,
    AimbotVisibleOnly = false,

    Triggerbot = false,
    TriggerKey = "",
    TriggerDelay = 0.1,
    TriggerHoldDuration = 0.05,

    NoRecoil = false,
    RecoilStrength = 5,

    ESP = true,
    ESPBoxColor = Color3.new(0, 1, 0),
    ESPBoxFill = false,
    ESPBoxFillAlpha = 0.3,
    ESPVisibleCheck = false,
    ESPVisibleColor = Color3.new(0, 1, 0),
    ESPInvisibleColor = Color3.new(1, 0, 0),
    ESPName = true,
    ESPDistance = true,

    Skeleton = true,
    SkeletonColor = Color3.new(1, 1, 1),
    SkeletonThickness = 1.5,

    Snaplines = true,
    SnaplineColor = Color3.new(1, 1, 1),

    FOVCircle = true,
    FOVCircleColor = Color3.new(1, 1, 1),

    SoundESP = false,
    PlayerList = false,

    -- Nowe
    SpeedHack = false,
    SpeedValue = 50,
    Fly = false,
    FlyKey = "X",
    FlySpeed = 50,

    BunnyHop = false,
    BunnyHopKey = "Space",

    MenuKey = "Insert",
    ConfigName = "default",
}

local function getKeyCode(keyName)
    local success, result = pcall(function() return Enum.KeyCode[keyName] end)
    if success and result then return result end
    return nil
end

local function isKeyDown(keyName)
    if not keyName or keyName == "" then return true end
    local keyCode = getKeyCode(keyName)
    if keyCode then return UserInputService:IsKeyDown(keyCode) end
    if keyName == "MouseButton1" then return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) end
    if keyName == "MouseButton2" then return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) end
    return false
end

local function getAimPart(character)
    if not character then return nil end
    local head = character:FindFirstChild("Head")
    if head and head:IsA("BasePart") then return head end
    for _, part in ipairs(character:GetChildren()) do
        if part:IsA("BasePart") and part.Name:lower():find("head") then return part end
    end
    return character:FindFirstChild("HumanoidRootPart")
end

local function isVisible(targetPos)
    local origin = Camera.CFrame.Position
    local direction = (targetPos - origin).Unit * 500
    local ray = Ray.new(origin, direction)
    local hit = workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character})
    return not hit or (hit.Position - targetPos).Magnitude < 2
end

local function screenCenter()
    return Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
end

local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
ScreenGui.Name = "CMT_GUI"

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 480, 0, 560)
MainFrame.Position = UDim2.new(0.1, 0, 0.08, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
MainFrame.BorderSizePixel = 0
MainFrame.BackgroundTransparency = 0.02
MainFrame.ClipsDescendants = true
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 16)

local Shadow = Instance.new("Frame", MainFrame)
Shadow.Size = UDim2.new(1, 12, 1, 12)
Shadow.Position = UDim2.new(0, -6, 0, -6)
Shadow.BackgroundColor3 = Color3.new(0, 0, 0)
Shadow.BackgroundTransparency = 0.65
Shadow.ZIndex = -1
Instance.new("UICorner", Shadow).CornerRadius = UDim.new(0, 18)

local Header = Instance.new("Frame", MainFrame)
Header.Size = UDim2.new(1, 0, 0, 65)
Header.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 16)
local HeaderGradient = Instance.new("UIGradient", Header)
HeaderGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 130, 30)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 60, 0))
})
HeaderGradient.Rotation = 45
local Title = Instance.new("TextLabel", Header)
Title.Text = "CMT V.1"
Title.Size = UDim2.new(1, -30, 1, 0)
Title.Position = UDim2.new(0, 20, 0, 0)
Title.BackgroundTransparency = 1
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 24
Title.TextStrokeTransparency = 0.5
Title.TextStrokeColor3 = Color3.new(0, 0, 0)

local TabBar = Instance.new("Frame", MainFrame)
TabBar.Size = UDim2.new(1, 0, 0, 42)
TabBar.Position = UDim2.new(0, 0, 0, 65)
TabBar.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
local tabs = {"🎯 Aimbot", "👁️ Visuals", "⚙️ Misc", "💾 Config"}
local tabBtns = {}
local tabPages = {}
for i, name in ipairs(tabs) do
    local btn = Instance.new("TextButton", TabBar)
    btn.Size = UDim2.new(0, 110, 1, 0)
    btn.Position = UDim2.new(0, (i - 1) * 114 + 8, 0, 0)
    btn.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    btn.Text = name
    btn.TextColor3 = Color3.new(0.85, 0.85, 0.85)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.AutoButtonColor = false
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
    local btnGradient = Instance.new("UIGradient", btn)
    btnGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(45, 45, 55)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(35, 35, 45))
    })
    btnGradient.Rotation = 90

    -- Animacja hover (podświetlenie)
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(60, 60, 75)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(35, 35, 45)}):Play()
    end)

    btn.MouseButton1Click:Connect(function()
        local clickSound = Instance.new("Sound")
        clickSound.SoundId = "rbxassetid://9110382319" -- standardowy dźwięk UI
        clickSound.Volume = 0.5
        clickSound.Parent = btn
        clickSound:Play()
        game:GetService("Debris"):AddItem(clickSound, 1)

        local originalSize = btn.Size
        TweenService:Create(btn, TweenInfo.new(0.08), {Size = UDim2.new(0, 105, 1, -2)}):Play()
        TweenService:Create(btn, TweenInfo.new(0.08, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {Size = originalSize}):Play()

        for j, page in ipairs(tabPages) do
            page.Visible = (j == i)
            tabBtns[j].BackgroundColor3 = (j == i) and Color3.fromRGB(255, 120, 0) or Color3.fromRGB(35, 35, 45)
        end
    end)

    table.insert(tabBtns, btn)
end

local PageContainer = Instance.new("Frame", MainFrame)
PageContainer.Size = UDim2.new(1, 0, 1, -107)
PageContainer.Position = UDim2.new(0, 0, 0, 107)
PageContainer.BackgroundTransparency = 1

for i = 1, #tabs do
    local page = Instance.new("ScrollingFrame", PageContainer)
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 90)
    page.Visible = false
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.ScrollingDirection = Enum.ScrollingDirection.Y
    local listLayout = Instance.new("UIListLayout", page)
    listLayout.Padding = UDim.new(0, 6)
    listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    table.insert(tabPages, page)
end
tabPages[1].Visible = true
tabBtns[1].BackgroundColor3 = Color3.fromRGB(255, 120, 0)

local MadeBy = Instance.new("TextLabel", MainFrame)
MadeBy.Size = UDim2.new(0, 120, 0, 20)
MadeBy.Position = UDim2.new(1, -130, 1, -25)
MadeBy.BackgroundTransparency = 1
MadeBy.Text = "Made by Upi"
MadeBy.TextColor3 = Color3.fromRGB(120, 120, 120)
MadeBy.Font = Enum.Font.Gotham
MadeBy.TextSize = 11
MadeBy.TextXAlignment = Enum.TextXAlignment.Right
MadeBy.ZIndex = 10

local function playClickSound(parent)
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://9110382319"
    sound.Volume = 0.4
    sound.Parent = parent
    sound:Play()
    game:GetService("Debris"):AddItem(sound, 1)
end

local function animateButton(btn)
    local originalSize = btn.Size
    TweenService:Create(btn, TweenInfo.new(0.06), {Size = UDim2.new(0, btn.Size.X.Offset - 4, 0, btn.Size.Y.Offset - 2)}):Play()
    TweenService:Create(btn, TweenInfo.new(0.08, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {Size = originalSize}):Play()
end

local function addToggle(page, name, setting)
    local frame = Instance.new("Frame", page)
    frame.Size = UDim2.new(1, -20, 0, 44)
    frame.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
    local label = Instance.new("TextLabel", frame)
    label.Size = UDim2.new(0, 190, 1, 0)
    label.Position = UDim2.new(0, 14, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.new(0.92, 0.92, 0.92)
    label.Font = Enum.Font.Gotham
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    local btn = Instance.new("TextButton", frame)
    btn.Size = UDim2.new(0, 56, 0, 30)
    btn.Position = UDim2.new(1, -66, 0, 7)
    btn.BackgroundColor3 = Settings[setting] and Color3.fromRGB(0, 190, 80) or Color3.fromRGB(190, 45, 45)
    btn.Text = Settings[setting] and "ON" or "OFF"
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.AutoButtonColor = false
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 15)
    btn.MouseButton1Click:Connect(function()
        Settings[setting] = not Settings[setting]
        btn.Text = Settings[setting] and "ON" or "OFF"
        btn.BackgroundColor3 = Settings[setting] and Color3.fromRGB(0, 190, 80) or Color3.fromRGB(190, 45, 45)
        playClickSound(btn)
        animateButton(btn)
    end)
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundColor3 = Settings[setting] and Color3.fromRGB(0, 220, 100) or Color3.fromRGB(220, 60, 60)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundColor3 = Settings[setting] and Color3.fromRGB(0, 190, 80) or Color3.fromRGB(190, 45, 45)}):Play()
    end)
    return frame
end

local function addSlider(page, name, get, set, min, max, step)
    local frame = Instance.new("Frame", page)
    frame.Size = UDim2.new(1, -20, 0, 44)
    frame.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
    local label = Instance.new("TextLabel", frame)
    label.Size = UDim2.new(0, 180, 1, 0)
    label.Position = UDim2.new(0, 14, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name .. ": " .. string.format("%.2f", get())
    label.TextColor3 = Color3.new(0.92, 0.92, 0.92)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    local slider = Instance.new("TextButton", frame)
    slider.Size = UDim2.new(0, 140, 0, 20)
    slider.Position = UDim2.new(0, 190, 0, 12)
    slider.Text = ""
    slider.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    slider.AutoButtonColor = false
    Instance.new("UICorner", slider).CornerRadius = UDim.new(0, 10)
    local fill = Instance.new("Frame", slider)
    fill.Size = UDim2.new((get() - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(255, 120, 0)
    fill.BorderSizePixel = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 10)
    local dragging = false
    slider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            playClickSound(slider)
        end
    end)
    slider.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local mouseX = UserInputService:GetMouseLocation().X
            local relative = math.clamp((mouseX - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
            local value = min + relative * (max - min)
            set(math.floor(value / step) * step)
            fill.Size = UDim2.new((get() - min) / (max - min), 0, 1, 0)
            label.Text = name .. ": " .. string.format("%.2f", get())
        end
    end)
    return frame
end

local function addKeybind(page, name, setting)
    local frame = Instance.new("Frame", page)
    frame.Size = UDim2.new(1, -20, 0, 44)
    frame.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
    local label = Instance.new("TextLabel", frame)
    label.Size = UDim2.new(0, 140, 1, 0)
    label.Position = UDim2.new(0, 14, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.new(0.92, 0.92, 0.92)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    local btn = Instance.new("TextButton", frame)
    btn.Size = UDim2.new(0, 130, 0, 30)
    btn.Position = UDim2.new(1, -140, 0, 7)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    btn.Text = Settings[setting] or "..."
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 15)
    local waiting = false
    btn.MouseButton1Click:Connect(function()
        if waiting then return end
        waiting = true
        btn.Text = "..."
        playClickSound(btn)
        animateButton(btn)
        local conn
        conn = UserInputService.InputBegan:Connect(function(input)
            local keyName = input.KeyCode.Name
            if input.UserInputType == Enum.UserInputType.MouseButton1 then keyName = "MouseButton1"
            elseif input.UserInputType == Enum.UserInputType.MouseButton2 then keyName = "MouseButton2"
            end
            Settings[setting] = keyName
            btn.Text = keyName
            waiting = false
            conn:Disconnect()
        end)
    end)
    -- Hover
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(60, 60, 70)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(40, 40, 50)}):Play()
    end)
    return frame
end

addToggle(tabPages[1], "Aimbot", "Aimbot")
addKeybind(tabPages[1], "Aimbot Key", "AimbotKey")
local modeFrame = Instance.new("Frame", tabPages[1])
modeFrame.Size = UDim2.new(1, -20, 0, 44)
modeFrame.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
Instance.new("UICorner", modeFrame).CornerRadius = UDim.new(0, 10)
local modeLabel = Instance.new("TextLabel", modeFrame)
modeLabel.Size = UDim2.new(0, 140, 1, 0)
modeLabel.Position = UDim2.new(0, 14, 0, 0)
modeLabel.BackgroundTransparency = 1
modeLabel.Text = "Mode"
modeLabel.TextColor3 = Color3.new(0.92, 0.92, 0.92)
modeLabel.Font = Enum.Font.Gotham
modeLabel.TextSize = 13
local modeBtn = Instance.new("TextButton", modeFrame)
modeBtn.Size = UDim2.new(0, 130, 0, 30)
modeBtn.Position = UDim2.new(1, -140, 0, 7)
modeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
modeBtn.Text = Settings.AimbotMode
modeBtn.TextColor3 = Color3.new(1, 1, 1)
modeBtn.Font = Enum.Font.GothamBold
modeBtn.TextSize = 13
Instance.new("UICorner", modeBtn).CornerRadius = UDim.new(0, 15)
modeBtn.MouseButton1Click:Connect(function()
    local modes = {"Camera", "BodyGyro", "MouseMoveRel"}
    local idx = table.find(modes, Settings.AimbotMode) or 1
    idx = idx % #modes + 1
    Settings.AimbotMode = modes[idx]
    modeBtn.Text = modes[idx]
    playClickSound(modeBtn)
    animateButton(modeBtn)
end)
modeBtn.MouseEnter:Connect(function()
    TweenService:Create(modeBtn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(60, 60, 70)}):Play()
end)
modeBtn.MouseLeave:Connect(function()
    TweenService:Create(modeBtn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(40, 40, 50)}):Play()
end)
addToggle(tabPages[1], "Visible Only", "AimbotVisibleOnly")
addSlider(tabPages[1], "FOV", function() return Settings.AimbotFOV end, function(v) Settings.AimbotFOV = v end, 50, 500, 10)
addSlider(tabPages[1], "Smoothness", function() return Settings.AimbotSmooth end, function(v) Settings.AimbotSmooth = v end, 0.01, 0.5, 0.01)

addToggle(tabPages[2], "ESP", "ESP")
addToggle(tabPages[2], "Fill Box", "ESPBoxFill")
addToggle(tabPages[2], "Visibility Color", "ESPVisibleCheck")
addSlider(tabPages[2], "Fill Transparency", function() return Settings.ESPBoxFillAlpha end, function(v) Settings.ESPBoxFillAlpha = v end, 0.1, 1.0, 0.05)
addToggle(tabPages[2], "Skeleton", "Skeleton")
addToggle(tabPages[2], "Snaplines", "Snaplines")
addToggle(tabPages[2], "FOV Circle", "FOVCircle")
addToggle(tabPages[2], "Sound ESP", "SoundESP")
addToggle(tabPages[2], "Player List", "PlayerList")
local colorFrame = Instance.new("Frame", tabPages[2])
colorFrame.Size = UDim2.new(1, -20, 0, 44)
colorFrame.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
Instance.new("UICorner", colorFrame).CornerRadius = UDim.new(0, 10)
local colorLabel = Instance.new("TextLabel", colorFrame)
colorLabel.Size = UDim2.new(0, 140, 1, 0)
colorLabel.Position = UDim2.new(0, 14, 0, 0)
colorLabel.BackgroundTransparency = 1
colorLabel.Text = "Box Color"
colorLabel.TextColor3 = Color3.new(0.92, 0.92, 0.92)
colorLabel.Font = Enum.Font.Gotham
colorLabel.TextSize = 13
local colors = {Color3.new(1,0,0), Color3.new(0,1,0), Color3.new(0,0,1), Color3.new(1,1,0), Color3.new(1,0,1), Color3.new(0,1,1), Color3.new(1,1,1)}
local colorIndex = 2
local colorPreview = Instance.new("Frame", colorFrame)
colorPreview.Size = UDim2.new(0, 30, 0, 30)
colorPreview.Position = UDim2.new(0, 150, 0, 7)
colorPreview.BackgroundColor3 = Settings.ESPBoxColor
Instance.new("UICorner", colorPreview).CornerRadius = UDim.new(0, 8)
local nextColor = Instance.new("TextButton", colorFrame)
nextColor.Size = UDim2.new(0, 50, 0, 30)
nextColor.Position = UDim2.new(0, 190, 0, 7)
nextColor.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
nextColor.Text = "→"
nextColor.TextColor3 = Color3.new(1, 1, 1)
nextColor.Font = Enum.Font.GothamBold
nextColor.TextSize = 14
Instance.new("UICorner", nextColor).CornerRadius = UDim.new(0, 8)
nextColor.MouseButton1Click:Connect(function()
    colorIndex = colorIndex % #colors + 1
    Settings.ESPBoxColor = colors[colorIndex]
    colorPreview.BackgroundColor3 = colors[colorIndex]
    playClickSound(nextColor)
    animateButton(nextColor)
end)
nextColor.MouseEnter:Connect(function()
    TweenService:Create(nextColor, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(60, 60, 70)}):Play()
end)
nextColor.MouseLeave:Connect(function()
    TweenService:Create(nextColor, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(40, 40, 50)}):Play()
end)

addToggle(tabPages[3], "Triggerbot", "Triggerbot")
addKeybind(tabPages[3], "Trigger Key", "TriggerKey")
addSlider(tabPages[3], "Trigger Delay", function() return Settings.TriggerDelay end, function(v) Settings.TriggerDelay = v end, 0.01, 1.0, 0.01)
addToggle(tabPages[3], "No Recoil", "NoRecoil")
addSlider(tabPages[3], "Recoil Strength", function() return Settings.RecoilStrength end, function(v) Settings.RecoilStrength = v end, 1, 20, 1)
addToggle(tabPages[3], "Bunny Hop", "BunnyHop")
addKeybind(tabPages[3], "Bunny Key", "BunnyHopKey")

addToggle(tabPages[3], "Speed Hack", "SpeedHack")
addSlider(tabPages[3], "Speed Value", function() return Settings.SpeedValue end, function(v) Settings.SpeedValue = v end, 16, 200, 1)
addToggle(tabPages[3], "Fly", "Fly")
addKeybind(tabPages[3], "Fly Key", "FlyKey")
addSlider(tabPages[3], "Fly Speed", function() return Settings.FlySpeed end, function(v) Settings.FlySpeed = v end, 20, 200, 5)

local configNameBox = Instance.new("TextBox", tabPages[4])
configNameBox.Size = UDim2.new(1, -20, 0, 36)
configNameBox.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
configNameBox.TextColor3 = Color3.new(1, 1, 1)
configNameBox.Font = Enum.Font.Gotham
configNameBox.TextSize = 14
configNameBox.Text = Settings.ConfigName
configNameBox:GetPropertyChangedSignal("Text"):Connect(function() Settings.ConfigName = configNameBox.Text end)
local saveBtn = Instance.new("TextButton", tabPages[4])
saveBtn.Size = UDim2.new(1, -20, 0, 34)
saveBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
saveBtn.Text = "Save Config"
saveBtn.TextColor3 = Color3.new(1, 1, 1)
saveBtn.Font = Enum.Font.GothamBold
saveBtn.TextSize = 14
Instance.new("UICorner", saveBtn).CornerRadius = UDim.new(0, 15)
saveBtn.MouseButton1Click:Connect(function()
    local data = HttpService:JSONEncode(Settings)
    writefile("CMT_" .. Settings.ConfigName .. ".json", data)
    playClickSound(saveBtn)
    animateButton(saveBtn)
end)
saveBtn.MouseEnter:Connect(function()
    TweenService:Create(saveBtn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(60, 60, 70)}):Play()
end)
saveBtn.MouseLeave:Connect(function()
    TweenService:Create(saveBtn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(40, 40, 50)}):Play()
end)
local loadBtn = Instance.new("TextButton", tabPages[4])
loadBtn.Size = UDim2.new(1, -20, 0, 34)
loadBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
loadBtn.Text = "Load Config"
loadBtn.TextColor3 = Color3.new(1, 1, 1)
loadBtn.Font = Enum.Font.GothamBold
loadBtn.TextSize = 14
Instance.new("UICorner", loadBtn).CornerRadius = UDim.new(0, 15)
loadBtn.MouseButton1Click:Connect(function()
    pcall(function()
        local data = readfile("CMT_" .. Settings.ConfigName .. ".json")
        local parsed = HttpService:JSONDecode(data)
        for k, v in pairs(parsed) do if Settings[k] ~= nil then Settings[k] = v end end
    end)
    playClickSound(loadBtn)
    animateButton(loadBtn)
end)
loadBtn.MouseEnter:Connect(function()
    TweenService:Create(loadBtn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(60, 60, 70)}):Play()
end)
loadBtn.MouseLeave:Connect(function()
    TweenService:Create(loadBtn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(40, 40, 50)}):Play()
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == getKeyCode(Settings.MenuKey) then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

local fovCircle = Instance.new("ImageLabel", ScreenGui)
fovCircle.BackgroundTransparency = 1
fovCircle.Image = "rbxassetid://3570695787"
fovCircle.ImageColor3 = Settings.FOVCircleColor
fovCircle.ImageTransparency = 0.8
fovCircle.Visible = false

local snapline = Instance.new("Frame", ScreenGui)
snapline.BorderSizePixel = 0
snapline.BackgroundColor3 = Settings.SnaplineColor
snapline.Visible = false

local espObjects = {}
local function createESP(player)
    local billboard = Instance.new("BillboardGui", ScreenGui)
    billboard.Size = UDim2.new(0, 100, 0, 150)
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = 500

    local box = Instance.new("Frame", billboard)
    box.Size = UDim2.new(1, 0, 1, 0)
    box.BackgroundColor3 = Settings.ESPBoxFill and Settings.ESPBoxColor or Color3.new(0, 0, 0)
    box.BackgroundTransparency = Settings.ESPBoxFill and (1 - Settings.ESPBoxFillAlpha) or 0.9
    box.BorderSizePixel = 2
    box.BorderColor3 = Settings.ESPBoxColor

    local nameTag = Instance.new("TextLabel", billboard)
    nameTag.Size = UDim2.new(1, 0, 0, 24)
    nameTag.Position = UDim2.new(0, 0, 0, -30)
    nameTag.BackgroundTransparency = 1
    nameTag.TextColor3 = Color3.new(1, 1, 1)
    nameTag.Font = Enum.Font.GothamBold
    nameTag.TextSize = 16
    nameTag.TextStrokeTransparency = 0.7
    nameTag.Visible = Settings.ESPName

    local distTag = Instance.new("TextLabel", billboard)
    distTag.Size = UDim2.new(1, 0, 0, 24)
    distTag.Position = UDim2.new(0, 0, 0, 105)
    distTag.BackgroundTransparency = 1
    distTag.Text = ""
    distTag.TextColor3 = Color3.new(1, 1, 0)
    distTag.Font = Enum.Font.GothamBlack
    distTag.TextSize = 18
    distTag.TextStrokeTransparency = 0.5
    distTag.Visible = Settings.ESPDistance

    espObjects[player] = {
        billboard = billboard,
        box = box,
        nameTag = nameTag,
        distTag = distTag,
    }

    local conn
    conn = RunService.RenderStepped:Connect(function()
        if not Settings.ESP then
            billboard.Enabled = false
            return
        end
        local char = player.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then
            billboard.Enabled = false
            return
        end
        local hum = char:FindFirstChild("Humanoid")
        if not hum or hum.Health <= 0 then
            billboard.Enabled = false
            return
        end
        local root = char.HumanoidRootPart
        local head = getAimPart(char)
        local dist = (Camera.CFrame.Position - root.Position).Magnitude

        if Settings.ESPVisibleCheck then
            local visible = isVisible(root.Position)
            local col = visible and Settings.ESPVisibleColor or Settings.ESPInvisibleColor
            box.BackgroundColor3 = Settings.ESPBoxFill and col or Color3.new(0, 0, 0)
            box.BackgroundTransparency = Settings.ESPBoxFill and (1 - Settings.ESPBoxFillAlpha) or 0.9
            box.BorderColor3 = col
        else
            box.BackgroundColor3 = Settings.ESPBoxFill and Settings.ESPBoxColor or Color3.new(0, 0, 0)
            box.BackgroundTransparency = Settings.ESPBoxFill and (1 - Settings.ESPBoxFillAlpha) or 0.9
            box.BorderColor3 = Settings.ESPBoxColor
        end

        nameTag.Text = player.DisplayName
        nameTag.Visible = Settings.ESPName
        distTag.Text = string.format("%.0f m", dist)
        distTag.Visible = Settings.ESPDistance

        billboard.Enabled = true
        billboard.Adornee = head or root
    end)
    Players.PlayerRemoving:Connect(function(p)
        if p == player then
            conn:Disconnect()
            billboard:Destroy()
            espObjects[player] = nil
        end
    end)
end

for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then createESP(p) end
end
Players.PlayerAdded:Connect(function(p)
    if p ~= LocalPlayer then createESP(p) end
end)

local skeletonGui = Instance.new("ScreenGui", game.CoreGui)
skeletonGui.Name = "Skeleton"
skeletonGui.IgnoreGuiInset = true
local bones = {
    {"Head", "UpperTorso"},
    {"UpperTorso", "LowerTorso"},
    {"UpperTorso", "LeftUpperArm"},
    {"LeftUpperArm", "LeftLowerArm"},
    {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "RightUpperArm"},
    {"RightUpperArm", "RightLowerArm"},
    {"RightLowerArm", "RightHand"},
    {"LowerTorso", "LeftUpperLeg"},
    {"LeftUpperLeg", "LeftLowerLeg"},
    {"LeftLowerLeg", "LeftFoot"},
    {"LowerTorso", "RightUpperLeg"},
    {"RightUpperLeg", "RightLowerLeg"},
    {"RightLowerLeg", "RightFoot"}
}
local skeletonLines = {}
local function createSkeleton(player)
    local lines = {}
    for _ = 1, #bones do
        local line = Instance.new("Frame", skeletonGui)
        line.Size = UDim2.new(0, Settings.SkeletonThickness, 0, Settings.SkeletonThickness)
        line.BackgroundColor3 = Settings.SkeletonColor
        line.BorderSizePixel = 0
        line.AnchorPoint = Vector2.new(0.5, 0.5)
        line.Visible = false
        line.ZIndex = 10
        table.insert(lines, line)
    end
    skeletonLines[player] = lines
    local conn
    conn = RunService.RenderStepped:Connect(function()
        if not Settings.Skeleton or not player.Character then
            for _, l in ipairs(lines) do l.Visible = false end
            return
        end
        local hum = player.Character:FindFirstChild("Humanoid")
        if not hum or hum.Health <= 0 then
            for _, l in ipairs(lines) do l.Visible = false end
            return
        end
        local char = player.Character
        for i, pair in ipairs(bones) do
            local partA = char:FindFirstChild(pair[1])
            local partB = char:FindFirstChild(pair[2])
            if partA and partB then
                local posA, onA = Camera:WorldToViewportPoint(partA.Position)
                local posB, onB = Camera:WorldToViewportPoint(partB.Position)
                if onA and onB then
                    local cx, cy = (posA.X + posB.X) / 2, (posA.Y + posB.Y) / 2
                    local dx, dy = posB.X - posA.X, posB.Y - posA.Y
                    local len = math.sqrt(dx * dx + dy * dy)
                    local angle = math.deg(math.atan2(dy, dx))
                    lines[i].Size = UDim2.new(0, len, 0, Settings.SkeletonThickness)
                    lines[i].Position = UDim2.new(0, cx, 0, cy)
                    lines[i].Rotation = angle
                    lines[i].Visible = true
                else
                    lines[i].Visible = false
                end
            else
                lines[i].Visible = false
            end
        end
    end)
    Players.PlayerRemoving:Connect(function(p)
        if p == player then
            conn:Disconnect()
            for _, l in ipairs(lines) do l:Destroy() end
            skeletonLines[player] = nil
        end
    end)
end
for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then createSkeleton(p) end
end
Players.PlayerAdded:Connect(function(p)
    if p ~= LocalPlayer then createSkeleton(p) end
end)

local playerListFrame = Instance.new("Frame", ScreenGui)
playerListFrame.Size = UDim2.new(0, 200, 0, 250)
playerListFrame.Position = UDim2.new(0.8, 0, 0.3, 0)
playerListFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
playerListFrame.BackgroundTransparency = 0.2
Instance.new("UICorner", playerListFrame).CornerRadius = UDim.new(0, 8)
playerListFrame.Visible = Settings.PlayerList
local playerListScroller = Instance.new("ScrollingFrame", playerListFrame)
playerListScroller.Size = UDim2.new(1, 0, 1, 0)
playerListScroller.BackgroundTransparency = 1
playerListScroller.CanvasSize = UDim2.new(0, 0, 0, 0)
playerListScroller.AutomaticCanvasSize = Enum.AutomaticSize.Y
Instance.new("UIListLayout", playerListScroller).Padding = UDim.new(0, 2)

local soundIndicators = {}
local function processSoundESP()
    if not Settings.SoundESP then
        for _, ind in pairs(soundIndicators) do ind:Destroy() end
        soundIndicators = {}
        return
    end
end


local bodyGyro = nil
local origAutoRot = nil
local lockedTarget = nil

local function stopAimbot()
    if bodyGyro then bodyGyro:Destroy(); bodyGyro = nil end
    if LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChild("Humanoid")
        if hum and origAutoRot ~= nil then hum.AutoRotate = origAutoRot; origAutoRot = nil end
    end
    lockedTarget = nil
end

local function startBodyGyro()
    stopAimbot()
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then return end
    local hum = LocalPlayer.Character:FindFirstChild("Humanoid")
    if not hum then return end
    origAutoRot = hum.AutoRotate
    hum.AutoRotate = false
    bodyGyro = Instance.new("BodyGyro")
    bodyGyro.MaxTorque = Vector3.new(400000, 400000, 400000)
    bodyGyro.P = 3000; bodyGyro.D = 100
    bodyGyro.Parent = LocalPlayer.Character.HumanoidRootPart
end

local lastTriggerShot = tick()
local function triggerbot()
    if not Settings.Triggerbot then return end
    if not isKeyDown(Settings.TriggerKey) then return end
    if tick() - lastTriggerShot < Settings.TriggerDelay then return end
    local target = lockedTarget
    if target and target.Parent and target.Parent:FindFirstChild("Humanoid") and target.Parent.Humanoid.Health > 0 then
        pcall(function()
            VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, nil, 0)
            wait(Settings.TriggerHoldDuration)
            VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, nil, 0)
        end)
        lastTriggerShot = tick()
    end
end

local lastRecoilTime = tick()
local function noRecoil()
    if not Settings.NoRecoil then return end
    if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
        local dt = tick() - lastRecoilTime
        lastRecoilTime = tick()
        local pixels = Settings.RecoilStrength * dt * 60
        pcall(function()
            if mousemoverel then mousemoverel(0, pixels)
            else VirtualInputManager:SendMouseMoveEvent(0, pixels, false, nil) end
        end)
    end
end

local function findNewTarget()
    local best = nil
    local minDist = Settings.AimbotFOV
    local center = screenCenter()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hum = plr.Character:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 then
                local part = getAimPart(plr.Character)
                if part then
                    if Settings.AimbotVisibleOnly and not isVisible(part.Position) then continue end
                    local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                    if onScreen then
                        local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                        if dist < minDist then
                            minDist = dist
                            best = part
                        end
                    end
                end
            end
        end
    end
    return best
end

local function isTargetValid(target)
    if not target or not target.Parent then return false end
    local hum = target.Parent:FindFirstChild("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    local screenPos, onScreen = Camera:WorldToViewportPoint(target.Position)
    if not onScreen then return false end
    local dist = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter()).Magnitude
    return dist < Settings.AimbotFOV * 1.2
end

RunService.RenderStepped:Connect(function()
    -- FOV Circle
    fovCircle.Visible = Settings.FOVCircle
    if Settings.FOVCircle then
        local size = Settings.AimbotFOV * 2
        fovCircle.Size = UDim2.new(0, size, 0, size)
        fovCircle.Position = UDim2.new(0, Camera.ViewportSize.X/2 - size/2, 0, Camera.ViewportSize.Y/2 - size/2)
    end

    -- Aimbot + snapline
    if Settings.Aimbot and isKeyDown(Settings.AimbotKey) then
        if not isTargetValid(lockedTarget) then
            lockedTarget = findNewTarget()
        end
        local target = lockedTarget
        if target then
            local targetPos = target.Position
            -- Snapline
            if Settings.Snaplines then
                local screenPos, onScreen = Camera:WorldToViewportPoint(targetPos)
                if onScreen then
                    local centerX, centerY = Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2
                    local dx, dy = screenPos.X - centerX, screenPos.Y - centerY
                    local len = math.sqrt(dx*dx + dy*dy)
                    local angle = math.deg(math.atan2(dy, dx))
                    snapline.Size = UDim2.new(0, len, 0, 2)
                    snapline.Position = UDim2.new(0, centerX, 0, centerY)
                    snapline.Rotation = angle
                    snapline.Visible = true
                else snapline.Visible = false end
            else snapline.Visible = false end

            -- Wykonanie
            if Settings.AimbotMode == "Camera" then
                stopAimbot()
                local camPos = Camera.CFrame.Position
                local targetCF = CFrame.new(camPos, targetPos)
                -- Próba bezpośredniego ustawienia kamery
                local oldLook = Camera.CFrame.LookVector
                Camera.CFrame = Camera.CFrame:Lerp(targetCF, math.clamp(Settings.AimbotSmooth * 2, 0.01, 1))
                local newLook = Camera.CFrame.LookVector
                -- Jeśli kamera się nie poruszyła (kropka ~1), używamy myszy
                if oldLook:Dot(newLook) > 0.9999 then
                    local screenPos, onScreen = Camera:WorldToViewportPoint(targetPos)
                    if onScreen then
                        local dx = (screenPos.X - Camera.ViewportSize.X/2) / (Settings.AimbotSmooth * 10 + 1)
                        local dy = (screenPos.Y - Camera.ViewportSize.Y/2) / (Settings.AimbotSmooth * 10 + 1)
                        pcall(function() mousemoverel(dx, dy) end)
                    end
                end
            elseif Settings.AimbotMode == "BodyGyro" then
                if not bodyGyro then startBodyGyro() end
                if bodyGyro then
                    bodyGyro.CFrame = CFrame.new(LocalPlayer.Character.HumanoidRootPart.Position, targetPos)
                end
            elseif Settings.AimbotMode == "MouseMoveRel" then
                stopAimbot()
                local screenPos, onScreen = Camera:WorldToViewportPoint(targetPos)
                if onScreen then
                    local dx = (screenPos.X - Camera.ViewportSize.X/2) / (Settings.AimbotSmooth * 10 + 1)
                    local dy = (screenPos.Y - Camera.ViewportSize.Y/2) / (Settings.AimbotSmooth * 10 + 1)
                    pcall(function() mousemoverel(dx, dy) end)
                end
            end
        else
            snapline.Visible = false
            stopAimbot()
        end
    else
        snapline.Visible = false
        stopAimbot()
    end

    -- Triggerbot
    if Settings.Triggerbot and not lockedTarget then
        lockedTarget = findNewTarget()
    end
    triggerbot()

    noRecoil()

    if Settings.PlayerList then
        playerListFrame.Visible = true
        for _, child in ipairs(playerListScroller:GetChildren()) do if child:IsA("TextLabel") then child:Destroy() end end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hum = plr.Character:FindFirstChild("Humanoid")
                if hum and hum.Health > 0 then
                    local label = Instance.new("TextLabel", playerListScroller)
                    label.Size = UDim2.new(1, 0, 0, 22)
                    label.BackgroundTransparency = 1
                    label.TextColor3 = Color3.new(1,1,1)
                    label.Font = Enum.Font.Gotham
                    label.TextSize = 14
                    local root = plr.Character:FindFirstChild("HumanoidRootPart")
                    local dist = root and (Camera.CFrame.Position - root.Position).Magnitude or 999
                    label.Text = plr.DisplayName.." - "..math.floor(hum.Health).."hp ("..math.floor(dist).."m)"
                end
            end
        end
    else
        playerListFrame.Visible = false
    end

    processSoundESP()
end)

RunService.Heartbeat:Connect(function()
    if Settings.SpeedHack then
        local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = Settings.SpeedValue
        end
    end
end)

local flyBodyGyro = nil
local flyBodyVelocity = nil

local function stopFly()
    if flyBodyGyro then flyBodyGyro:Destroy(); flyBodyGyro = nil end
    if flyBodyVelocity then flyBodyVelocity:Destroy(); flyBodyVelocity = nil end
end

local function startFly()
    stopFly()
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local root = char.HumanoidRootPart
    flyBodyGyro = Instance.new("BodyGyro")
    flyBodyGyro.MaxTorque = Vector3.new(400000, 400000, 400000)
    flyBodyGyro.P = 3000
    flyBodyGyro.D = 100
    flyBodyGyro.CFrame = root.CFrame
    flyBodyGyro.Parent = root
    flyBodyVelocity = Instance.new("BodyVelocity")
    flyBodyVelocity.MaxForce = Vector3.new(400000, 400000, 400000)
    flyBodyVelocity.Velocity = Vector3.new(0, 0, 0)
    flyBodyVelocity.Parent = root
end

RunService.Heartbeat:Connect(function()
    if Settings.Fly and isKeyDown(Settings.FlyKey) then
        if not flyBodyGyro then startFly() end
        if flyBodyVelocity then
            local moveDir = Vector3.new(0, 0, 0)
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveDir -= Vector3.new(0, 1, 0) end
            flyBodyVelocity.Velocity = moveDir * Settings.FlySpeed
        end
    else
        stopFly()
    end
end)

RunService.Heartbeat:Connect(function()
    if Settings.BunnyHop and isKeyDown(Settings.BunnyHopKey) then
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
        if hum and hum:GetState() == Enum.HumanoidStateType.Running then
            hum.Jump = true
        end
    end
end)

print("CMT V.1 załadowany! Menu: "..Settings.MenuKey)
