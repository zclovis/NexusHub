-- CUSTOM HITBOX V3 | HUB EDITION
-- 10/12/2026
-- Visual Hitbox Debugger - Roblox Studio

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- CONFIGURACION

local Config = {
    Enabled = true,
    Size = 10,
    MinSize = 2,
    MaxSize = 30,
    Transparency = 0.65,
    TeamCheck = false,
    Color = Color3.fromRGB(255, 60, 60)
}

local Hitboxes = {}

-- INTERFAZ

local Previous = PlayerGui:FindFirstChild("HitboxV3")

if Previous then
    Previous:Destroy()
end

local GUI = Instance.new("ScreenGui")
GUI.Name = "HitboxV3"
GUI.ResetOnSpawn = false
GUI.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(300, 320)
Main.Position = UDim2.new(0.5, -150, 0.5, -160)
Main.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = GUI

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = Main

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(100, 85, 255)
Stroke.Thickness = 1.5
Stroke.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -70, 0, 45)
Title.Position = UDim2.fromOffset(15, 0)
Title.BackgroundTransparency = 1
Title.Text = "CUSTOM HITBOX V3"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 17
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Main

local function CreateButton(parent, text, x, y, w, h)
    local Button = Instance.new("TextButton")

    Button.Size = UDim2.fromOffset(w, h)
    Button.Position = UDim2.fromOffset(x, y)
    Button.BackgroundColor3 = Color3.fromRGB(40, 43, 56)
    Button.TextColor3 = Color3.fromRGB(255, 255, 255)
    Button.Text = text
    Button.Font = Enum.Font.GothamBold
    Button.TextSize = 14
    Button.Parent = parent

    local Round = Instance.new("UICorner")
    Round.CornerRadius = UDim.new(0, 7)
    Round.Parent = Button

    return Button
end

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, 0, 1, -45)
Content.Position = UDim2.fromOffset(0, 45)
Content.BackgroundTransparency = 1
Content.Parent = Main

local Toggle = CreateButton(
    Content, "HITBOX: ON", 15, 5, 270, 38
)

local Minus = CreateButton(
    Content, "-", 15, 55, 45, 38
)

local SizeLabel = CreateButton(
    Content, "SIZE: 10", 70, 55, 160, 38
)

local Plus = CreateButton(
    Content, "+", 240, 55, 45, 38
)

SizeLabel.Active = false

local TransMinus = CreateButton(
    Content, "-", 15, 105, 45, 38
)

local TransLabel = CreateButton(
    Content, "TRANSPARENCY: 65%", 70, 105, 160, 38
)

local TransPlus = CreateButton(
    Content, "+", 240, 105, 45, 38
)

TransLabel.TextSize = 11
TransLabel.Active = false

local Team = CreateButton(
    Content, "TEAM CHECK: OFF", 15, 155, 270, 38
)

local Reset = CreateButton(
    Content, "RESET SETTINGS", 15, 205, 270, 38
)

local Minimize = CreateButton(
    Main, "-", 220, 10, 30, 25
)

local Close = CreateButton(
    Main, "X", 257, 10, 30, 25
)

Close.BackgroundColor3 = Color3.fromRGB(150, 45, 55)

local Footer = Instance.new("TextLabel")
Footer.Size = UDim2.fromOffset(270, 20)
Footer.Position = UDim2.fromOffset(15, 250)
Footer.BackgroundTransparency = 1
Footer.Text = "V3.0 | VISUAL DEBUG MODE"
Footer.TextColor3 = Color3.fromRGB(140, 140, 160)
Footer.Font = Enum.Font.Gotham
Footer.TextSize = 11
Footer.Parent = Content

-- SISTEMA VISUAL

local function RemoveHitbox(Target)
    if Hitboxes[Target] then
        Hitboxes[Target]:Destroy()
        Hitboxes[Target] = nil
    end
end

local function UpdateHitbox(Target)

    if Target == Player or not Config.Enabled then
        RemoveHitbox(Target)
        return
    end

    if Config.TeamCheck
        and Player.Team
        and Target.Team == Player.Team then

        RemoveHitbox(Target)
        return
    end

    local Character = Target.Character

    local Root = Character
        and Character:FindFirstChild("HumanoidRootPart")

    if not Root then
        RemoveHitbox(Target)
        return
    end

    local Box = Hitboxes[Target]

    if Box and Box.Adornee ~= Root then
        RemoveHitbox(Target)
        Box = nil
    end

    if not Box or not Box.Parent then

        Box = Instance.new("BoxHandleAdornment")
        Box.Name = "CustomHitboxV3"
        Box.Adornee = Root
        Box.AlwaysOnTop = false
        Box.Parent = Root

        Hitboxes[Target] = Box
    end

    Box.Size = Vector3.new(
        Config.Size,
        Config.Size,
        Config.Size
    )

    Box.Transparency = Config.Transparency
    Box.Color3 = Config.Color
end

local function Refresh()

    for _, Target in ipairs(Players:GetPlayers()) do
        UpdateHitbox(Target)
    end

    Toggle.Text = Config.Enabled
        and "HITBOX: ON"
        or "HITBOX: OFF"

    Toggle.BackgroundColor3 = Config.Enabled
        and Color3.fromRGB(35, 130, 85)
        or Color3.fromRGB(150, 45, 55)

    SizeLabel.Text = "SIZE: " .. Config.Size

    TransLabel.Text = "TRANSPARENCY: "
        .. math.round(Config.Transparency * 100)
        .. "%"

    Team.Text = Config.TeamCheck
        and "TEAM CHECK: ON"
        or "TEAM CHECK: OFF"

    Team.BackgroundColor3 = Config.TeamCheck
        and Color3.fromRGB(35, 130, 85)
        or Color3.fromRGB(40, 43, 56)
end

-- CONTROLES DEL HUB

Toggle.MouseButton1Click:Connect(function()
    Config.Enabled = not Config.Enabled
    Refresh()
end)

Plus.MouseButton1Click:Connect(function()
    Config.Size = math.clamp(
        Config.Size + 1,
        Config.MinSize,
        Config.MaxSize
    )
    Refresh()
end)

Minus.MouseButton1Click:Connect(function()
    Config.Size = math.clamp(
        Config.Size - 1,
        Config.MinSize,
        Config.MaxSize
    )
    Refresh()
end)

TransPlus.MouseButton1Click:Connect(function()
    Config.Transparency = math.clamp(
        Config.Transparency + 0.05, 0, 1
    )
    Refresh()
end)

TransMinus.MouseButton1Click:Connect(function()
    Config.Transparency = math.clamp(
        Config.Transparency - 0.05, 0, 1
    )
    Refresh()
end)

Team.MouseButton1Click:Connect(function()
    Config.TeamCheck = not Config.TeamCheck
    Refresh()
end)

Reset.MouseButton1Click:Connect(function()
    Config.Enabled = true
    Config.Size = 10
    Config.Transparency = 0.65
    Config.TeamCheck = false
    Refresh()
end)

local Minimized = false

Minimize.MouseButton1Click:Connect(function()
    Minimized = not Minimized
    Content.Visible = not Minimized

    Main.Size = Minimized
        and UDim2.fromOffset(300, 45)
        or UDim2.fromOffset(300, 320)

    Minimize.Text = Minimized and "+" or "-"
end)

-- ACTUALIZACION AUTOMATICA

local Elapsed = 0

local UpdateConnection

UpdateConnection = RunService.Heartbeat:Connect(function(dt)

    Elapsed = Elapsed + dt

    if Elapsed >= 1 then
        Elapsed = 0
        Refresh()
    end
end)

local RemovingConnection =
    Players.PlayerRemoving:Connect(RemoveHitbox)

Close.MouseButton1Click:Connect(function()

    Config.Enabled = false

    UpdateConnection:Disconnect()
    RemovingConnection:Disconnect()

    for _, Box in pairs(Hitboxes) do
        Box:Destroy()
    end

    table.clear(Hitboxes)

    GUI:Destroy()
end)

Refresh()

print("[Custom Hitbox V3] Hub Loaded")
