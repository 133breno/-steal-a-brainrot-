--[[
    🪐 Steal A Brainrot - GUI de Teleporte
    Features:
    - GUI arrastável estilo Wind UI
    - Botão MarkPosition que salva a posição atual
    - Botão TpPosition que teleporta com TweenFly
    - Elementos arredondados
    - Proteção básica contra anti-cheat
]]

local Player = game:GetService("Players").LocalPlayer
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

-- Variáveis
local savedPosition = nil
local distanceDisplay = nil
local guiEnabled = true
local dragging = false
local dragInput, dragStart, startPos

-- Criação da GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BrainrotGUI"
ScreenGui.Parent = Player:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 250, 0, 150)
MainFrame.Position = UDim2.new(0.5, -125, 0.5, -75)
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
MainFrame.BackgroundTransparency = 0.2
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true

-- Efeito de arredondamento
local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 12)
UICorner.Parent = MainFrame

local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 30)
TopBar.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local UICornerTop = Instance.new("UICorner")
UICornerTop.CornerRadius = UDim.new(0, 12)
UICornerTop.Parent = TopBar

local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Size = UDim2.new(0, 200, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "🪐 Steal A Brainrot"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Font = Enum.Font.GothamSemibold
Title.TextSize = 14
Title.Parent = TopBar

local CloseButton = Instance.new("TextButton")
CloseButton.Name = "CloseButton"
CloseButton.Size = UDim2.new(0, 30, 1, 0)
CloseButton.Position = UDim2.new(1, -30, 0, 0)
CloseButton.BackgroundTransparency = 1
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.Font = Enum.Font.GothamBold
CloseButton.TextSize = 14
CloseButton.Parent = TopBar

-- Função para arrastar a GUI
local function UpdateInput(input)
    local delta = input.Position - dragStart
    MainFrame.Position = UDim2.new(
        startPos.X.Scale, 
        startPos.X.Offset + delta.X, 
        startPos.Y.Scale, 
        startPos.Y.Offset + delta.Y
    )
end

TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

TopBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        UpdateInput(input)
    end
end)

-- Botões
local ButtonContainer = Instance.new("Frame")
ButtonContainer.Name = "ButtonContainer"
ButtonContainer.Size = UDim2.new(1, -20, 1, -50)
ButtonContainer.Position = UDim2.new(0, 10, 0, 40)
ButtonContainer.BackgroundTransparency = 1
ButtonContainer.Parent = MainFrame

local MarkButton = Instance.new("TextButton")
MarkButton.Name = "MarkButton"
MarkButton.Size = UDim2.new(1, 0, 0, 40)
MarkButton.Position = UDim2.new(0, 0, 0, 0)
MarkButton.BackgroundColor3 = Color3.fromRGB(70, 70, 90)
MarkButton.Text = "Mark Position"
MarkButton.TextColor3 = Color3.fromRGB(255, 255, 255)
MarkButton.Font = Enum.Font.GothamSemibold
MarkButton.TextSize = 14
MarkButton.Parent = ButtonContainer

local UICornerMark = Instance.new("UICorner")
UICornerMark.CornerRadius = UDim.new(0, 8)
UICornerMark.Parent = MarkButton

local TpButton = Instance.new("TextButton")
TpButton.Name = "TpButton"
TpButton.Size = UDim2.new(1, 0, 0, 40)
TpButton.Position = UDim2.new(0, 0, 0, 50)
TpButton.BackgroundColor3 = Color3.fromRGB(90, 70, 90)
TpButton.Text = "TP to Position"
TpButton.TextColor3 = Color3.fromRGB(255, 255, 255)
TpButton.Font = Enum.Font.GothamSemibold
TpButton.TextSize = 14
TpButton.Parent = ButtonContainer

local UICornerTp = Instance.new("UICorner")
UICornerTp.CornerRadius = UDim.new(0, 8)
UICornerTp.Parent = TpButton

-- Display de distância
distanceDisplay = Instance.new("TextLabel")
distanceDisplay.Name = "DistanceDisplay"
distanceDisplay.Size = UDim2.new(1, -20, 0, 20)
distanceDisplay.Position = UDim2.new(0, 10, 1, -25)
distanceDisplay.BackgroundTransparency = 1
distanceDisplay.Text = "No position marked"
distanceDisplay.TextColor3 = Color3.fromRGB(200, 200, 200)
distanceDisplay.Font = Enum.Font.Gotham
distanceDisplay.TextSize = 12
distanceDisplay.Parent = MainFrame

-- Função para marcar posição
local function MarkPosition()
    local character = Player.Character or Player.CharacterAdded:Wait()
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    
    if rootPart then
        savedPosition = rootPart.Position
        distanceDisplay.Text = "Position marked!"
        
        -- Atualiza a distância continuamente
        if character:FindFirstChild("Humanoid") then
            local function updateDistance()
                while savedPosition and task.wait(0.1) do
                    local currentPos = character:FindFirstChild("HumanoidRootPart").Position
                    local distance = (currentPos - savedPosition).Magnitude
                    distanceDisplay.Text = string.format("Distance: %.1f meters", distance)
                end
            end
            
            coroutine.wrap(updateDistance)()
        end
    end
end

-- Função de teleporte com TweenFly
local function TpToPosition()
    if not savedPosition then
        distanceDisplay.Text = "No position marked!"
        return
    end
    
    local character = Player.Character
    if not character then return end
    
    local humanoid = character:FindFirstChild("Humanoid")
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not rootPart then return end
    
    -- Desativa temporariamente a detecção de voo
    humanoid:ChangeState(Enum.HumanoidStateType.Physics)
    task.wait(0.1)
    
    -- Configuração do TweenFly
    local startPos = rootPart.Position
    local endPos = savedPosition
    local duration = math.min(5, (startPos - endPos).Magnitude / 100)
    
    -- Cria um corpo flutuante temporário
    local bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.Velocity = Vector3.new(0, 0, 0)
    bodyVelocity.MaxForce = Vector3.new(0, 0, 0)
    bodyVelocity.P = 10000
    bodyVelocity.Parent = rootPart
    
    -- Animação de pulo inicial
    humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    task.wait(0.2)
    
    -- Tween para voar até a posição
    local tweenInfo = TweenInfo.new(
        duration,
        Enum.EasingStyle.Linear,
        Enum.EasingDirection.InOut,
        0,
        false,
        0
    )
    
    local tween = TweenService:Create(rootPart, tweenInfo, {Position = endPos})
    tween:Play()
    
    -- Atualiza a velocidade durante o voo
    local connection
    connection = RunService.Heartbeat:Connect(function(dt)
        if not tween or not bodyVelocity then
            connection:Disconnect()
            return
        end
        
        local direction = (endPos - rootPart.Position).Unit
        local distance = (endPos - rootPart.Position).Magnitude
        local speed = math.min(100, distance * 2)
        
        bodyVelocity.Velocity = direction * speed
        bodyVelocity.MaxForce = Vector3.new(40000, 40000, 40000)
    end)
    
    tween.Completed:Connect(function()
        if bodyVelocity then bodyVelocity:Destroy() end
        connection:Disconnect()
        humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    end)
end

-- Conecta os botões às funções
MarkButton.MouseButton1Click:Connect(MarkPosition)
TpButton.MouseButton1Click:Connect(TpToPosition)

-- Botão de fechar
CloseButton.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
    guiEnabled = false
end)

-- Efeito de hover nos botões
local function setupButtonHover(button)
    button.MouseEnter:Connect(function()
        game:GetService("TweenService"):Create(
            button,
            TweenInfo.new(0.2),
            {BackgroundTransparency = 0.1}
        ):Play()
    end)
    
    button.MouseLeave:Connect(function()
        game:GetService("TweenService"):Create(
            button,
            TweenInfo.new(0.2),
            {BackgroundTransparency = 0}
        ):Play()
    end)
end

setupButtonHover(MarkButton)
setupButtonHover(TpButton)
setupButtonHover(CloseButton)

-- Adiciona sombra à GUI
local DropShadow = Instance.new("ImageLabel")
DropShadow.Name = "DropShadow"
DropShadow.Size = UDim2.new(1, 12, 1, 12)
DropShadow.Position = UDim2.new(0, -6, 0, -6)
DropShadow.BackgroundTransparency = 1
DropShadow.Image = "rbxassetid://1316045217"
DropShadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
DropShadow.ImageTransparency = 0.8
DropShadow.ScaleType = Enum.ScaleType.Slice
DropShadow.SliceCenter = Rect.new(10, 10, 118, 118)
DropShadow.Parent = MainFrame
