   
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer

if not Player then
    warn("Jugador local no disponible")
    return
end

local PlayerGui = Player:WaitForChild("PlayerGui")

-- =====================================
-- CONFIGURACION
-- =====================================

local Range = 4
local Angle = 60
local Transparency = 0.65
local Segments = 30
local VisualizerVisible = true

-- =====================================
-- LIMPIAR INSTANCIAS ANTERIORES
-- =====================================

RunService:UnbindFromRenderStep("ConeDebugUpdate")

local OldFolder = workspace:FindFirstChild("ConeDebug")
if OldFolder then
    OldFolder:Destroy()
end

local OldGui = PlayerGui:FindFirstChild("ConeConfig")
if OldGui then
    OldGui:Destroy()
end

-- =====================================
-- VISUALIZADOR VERDE
-- =====================================

local Folder = Instance.new("Folder")
Folder.Name = "ConeDebug"
Folder.Parent = workspace

local Lines = {}

for i = 1, Segments + 2 do
    local Part = Instance.new("Part")
    Part.Anchored = true
    Part.CanCollide = false
    Part.CanTouch = false
    Part.CanQuery = false
    Part.CastShadow = false
    Part.Material = Enum.Material.Neon
    Part.Color = Color3.fromRGB(0, 255, 100)
    Part.Transparency = Transparency
    Part.Parent = Folder
    Lines[i] = Part
end

local function HideLines()
    for _, Part in ipairs(Lines) do
        Part.Transparency = 1
    end
end

local function DrawLine(Part, A, B)
    Part.Size = Vector3.new(
        0.08,
        0.08,
        math.max((B - A).Magnitude, 0.001)
    )

    Part.CFrame = CFrame.lookAt((A + B) / 2, B)

    Part.Transparency = VisualizerVisible
        and Transparency
        or 1
end

RunService:BindToRenderStep(
    "ConeDebugUpdate",
    Enum.RenderPriority.Character.Value + 1,
    function()

        local Character = Player.Character

        local Root = Character and
            Character:FindFirstChild("HumanoidRootPart")

        if not Root then
            HideLines()
            return
        end

        local Origin = Root.CFrame *
            CFrame.new(0, -2.5, 0)

        local HalfAngle = math.rad(Angle / 2)

        local function GetPoint(a)
            return Origin:PointToWorldSpace(
                Vector3.new(
                    math.sin(a) * Range,
                    0,
                    -math.cos(a) * Range
                )
            )
        end

        DrawLine(
            Lines[1],
            Origin.Position,
            GetPoint(-HalfAngle)
        )

        DrawLine(
            Lines[2],
            Origin.Position,
            GetPoint(HalfAngle)
        )

        for i = 1, Segments do
            local A = -HalfAngle +
                2 * HalfAngle * (i - 1) / Segments

            local B = -HalfAngle +
                2 * HalfAngle * i / Segments

            DrawLine(
                Lines[i + 2],
                GetPoint(A),
                GetPoint(B)
            )
        end
    end
)

-- =====================================
-- HUB DE CONFIGURACION
-- =====================================

local Gui = Instance.new("ScreenGui")
Gui.Name = "ConeConfig"
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 100
Gui.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(320, 230)
Main.Position = UDim2.new(0, 25, 0.5, -115)
Main.BackgroundColor3 = Color3.fromRGB(26, 26, 26)
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = Gui

local function Round(Object, Radius)
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, Radius)
    Corner.Parent = Object
end

Round(Main, 12)

local Border = Instance.new("UIStroke")
Border.Color = Color3.fromRGB(65, 65, 65)
Border.Thickness = 1
Border.Parent = Main

-- =====================================
-- TITULO
-- =====================================

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -65, 0, 40)
Title.Position = UDim2.fromOffset(15, 0)
Title.BackgroundTransparency = 1
Title.Text = "Configuracion visual"
Title.TextColor3 = Color3.fromRGB(245, 245, 245)
Title.TextSize = 16
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Active = true
Title.Parent = Main

-- =====================================
-- BOTON MINIMIZAR
-- =====================================

local Minimize = Instance.new("TextButton")
Minimize.Name = "Minimize"
Minimize.Size = UDim2.fromOffset(30, 26)
Minimize.Position = UDim2.new(1, -40, 0, 7)
Minimize.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
Minimize.TextColor3 = Color3.fromRGB(255, 255, 255)
Minimize.Text = "−"
Minimize.TextSize = 22
Minimize.Font = Enum.Font.GothamBold
Minimize.BorderSizePixel = 0
Minimize.Parent = Main

Round(Minimize, 8)

Minimize.MouseButton1Click:Connect(function()
    Gui.Enabled = false
end)

-- =====================================
-- FUNCION SLIDER
-- =====================================

local function CreateSlider(
    Name, Y, Min, Max, Default, Step, Suffix, Callback
)

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.fromOffset(140, 25)
    Label.Position = UDim2.fromOffset(15, Y)
    Label.BackgroundTransparency = 1
    Label.Text = Name
    Label.Font = Enum.Font.GothamMedium
    Label.TextSize = 14
    Label.TextColor3 = Color3.fromRGB(220, 220, 220)
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Main

    local Value = Instance.new("TextLabel")
    Value.Size = UDim2.fromOffset(140, 25)
    Value.Position = UDim2.fromOffset(165, Y)
    Value.BackgroundTransparency = 1
    Value.Text = tostring(Default) .. Suffix
    Value.Font = Enum.Font.GothamBold
    Value.TextSize = 14
    Value.TextColor3 = Color3.new(1, 1, 1)
    Value.TextXAlignment = Enum.TextXAlignment.Right
    Value.Parent = Main

    local Bar = Instance.new("TextButton")
    Bar.Size = UDim2.fromOffset(290, 16)
    Bar.Position = UDim2.fromOffset(15, Y + 30)
    Bar.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    Bar.BorderSizePixel = 0
    Bar.Text = ""
    Bar.AutoButtonColor = false
    Bar.Parent = Main

    Round(Bar, 10)

    local Knob = Instance.new("Frame")
    Knob.Size = UDim2.fromOffset(18, 18)
    Knob.AnchorPoint = Vector2.new(0.5, 0.5)

    Knob.Position = UDim2.fromScale(
        (Default - Min) / (Max - Min),
        0.5
    )

    Knob.BackgroundColor3 = Color3.new(1, 1, 1)
    Knob.BorderSizePixel = 0
    Knob.Parent = Bar

    Round(Knob, 20)

    local Dragging = false

    local function Update(X)

        if not Gui.Parent or not Gui.Enabled then
            return
        end

        local Percent = math.clamp(
            (X - Bar.AbsolutePosition.X) /
            Bar.AbsoluteSize.X,
            0,
            1
        )

        local Number = Min + Percent * (Max - Min)

        Number = math.clamp(
            Min + math.round((Number - Min) / Step) * Step,
            Min,
            Max
        )

        Knob.Position = UDim2.fromScale(
            (Number - Min) / (Max - Min),
            0.5
        )

        Value.Text = tostring(Number) .. Suffix

        Callback(Number)
    end

    Bar.InputBegan:Connect(function(Input)

        if Input.UserInputType ==
            Enum.UserInputType.MouseButton1 then

            Dragging = true
            Update(Input.Position.X)
        end
    end)

    local MoveConnection
    local EndConnection

    MoveConnection = UIS.InputChanged:Connect(function(Input)

        if Dragging and Gui.Enabled and
            Input.UserInputType ==
            Enum.UserInputType.MouseMovement then

            Update(Input.Position.X)
        end
    end)

    EndConnection = UIS.InputEnded:Connect(function(Input)

        if Input.UserInputType ==
            Enum.UserInputType.MouseButton1 then

            Dragging = false
        end
    end)

    Gui.Destroying:Connect(function()
        MoveConnection:Disconnect()
        EndConnection:Disconnect()
    end)
end

-- =====================================
-- RANGE: LONGITUD
-- =====================================

CreateSlider(
    "Range",
    45,
    1,
    15,
    Range,
    0.5,
    " studs",
    function(NewValue)
        Range = NewValue
    end
)

-- =====================================
-- ANGLE: ANCHURA
-- =====================================

CreateSlider(
    "Angle",
    110,
    10,
    180,
    Angle,
    5,
    "°",
    function(NewValue)
        Angle = NewValue
    end
)

-- =====================================
-- VISIBILIDAD DE LAS LINEAS VERDES
-- =====================================

local VisualButton = Instance.new("TextButton")
VisualButton.Size = UDim2.fromOffset(290, 30)
VisualButton.Position = UDim2.fromOffset(15, 175)
VisualButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
VisualButton.TextColor3 = Color3.new(1, 1, 1)
VisualButton.TextSize = 13
VisualButton.Font = Enum.Font.GothamMedium
VisualButton.Text = "Visualizador: VISIBLE"
VisualButton.BorderSizePixel = 0
VisualButton.Parent = Main

Round(VisualButton, 15)

VisualButton.MouseButton1Click:Connect(function()

    VisualizerVisible = not VisualizerVisible

    -- Solo modifica la visibilidad de las lineas verdes.
    -- No cambia Range ni Angle.

    if not VisualizerVisible then
        HideLines()
    end

    VisualButton.Text = VisualizerVisible
        and "Visualizador: VISIBLE"
        or "Visualizador: OCULTO"

end)

-- =====================================
-- MOVER HUB
-- =====================================

local Dragging = false
local StartMouse
local StartPosition

Title.InputBegan:Connect(function(Input)

    if Input.UserInputType ==
        Enum.UserInputType.MouseButton1 then

        Dragging = true
        StartMouse = Input.Position
        StartPosition = Main.Position
    end
end)

local DragConnection = UIS.InputChanged:Connect(function(Input)

    if Dragging and Gui.Enabled and
        Input.UserInputType ==
        Enum.UserInputType.MouseMovement then

        local Delta = Input.Position - StartMouse

        Main.Position = UDim2.new(
            StartPosition.X.Scale,
            StartPosition.X.Offset + Delta.X,
            StartPosition.Y.Scale,
            StartPosition.Y.Offset + Delta.Y
        )
    end
end)

local EndDrag = UIS.InputEnded:Connect(function(Input)

    if Input.UserInputType ==
        Enum.UserInputType.MouseButton1 then

        Dragging = false
    end
end)

-- =====================================
-- OCULTAR Y MOSTRAR HUB CON TECLA K
-- =====================================

local KeyConnection = UIS.InputBegan:Connect(function(Input, Processed)

    if Processed then return end

    if UIS:GetFocusedTextBox() then return end

    if Input.KeyCode == Enum.KeyCode.K then

        Gui.Enabled = not Gui.Enabled
        Dragging = false

    end
end)

-- =====================================
-- LIMPIAR CONEXIONES
-- =====================================

Gui.Destroying:Connect(function()

    DragConnection:Disconnect()
    EndDrag:Disconnect()
    KeyConnection:Disconnect()

    RunService:UnbindFromRenderStep("ConeDebugUpdate")

    if Folder.Parent then
        Folder:Destroy()
    end

end)
