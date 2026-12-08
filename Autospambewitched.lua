-- auto spam by billierxz
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function getParent() 
    local s,h = pcall(function() return gethui() end) 
    if s and h then return h end 
    return LocalPlayer:WaitForChild("PlayerGui") 
end

-- Temas de color
local THEMES = {
    ON = {main=Color3.fromRGB(0,235,165), sec=Color3.fromRGB(0,155,255), bg=Color3.fromRGB(16,48,42), seq=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(0,255,180)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(0,170,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(0,255,180))})},
    OFF = {main=Color3.fromRGB(255,65,95), sec=Color3.fromRGB(145,45,255), bg=Color3.fromRGB(48,18,28), seq=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,65,95)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(150,50,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,65,95))})},
    SEARCH = {main=Color3.fromRGB(120,185,255), sec=Color3.fromRGB(190,110,255), bg=Color3.fromRGB(22,24,34), seq=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(110,190,255)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(205,115,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(110,190,255))})}
}

local rotatingGradients = {} 
local shimmerGradients = {} 
local pulseBoost = 0

local function tweenObj(o,i,p) local t=TweenService:Create(o,i,p) t:Play() return t end
local function attachOrbitLine(parentObj,colorSeq,thickness,baseSpeed) 
    local stroke=Instance.new("UIStroke") stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border stroke.LineJoinMode=Enum.LineJoinMode.Round stroke.Color=Color3.fromRGB(255,255,255) stroke.Thickness=thickness or 1.6 stroke.Parent=parentObj 
    local grad=Instance.new("UIGradient") grad.Color=colorSeq grad.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.22,0.15),NumberSequenceKeypoint.new(0.45,0.88),NumberSequenceKeypoint.new(0.55,0.88),NumberSequenceKeypoint.new(0.78,0.15),NumberSequenceKeypoint.new(1,0)}) grad.Rotation=math.random(0,360) grad.Parent=stroke 
    local e={stroke=stroke,grad=grad,speed=baseSpeed or 140} table.insert(rotatingGradients,e) return e 
end
local function attachTextGradient(textObj,colorSeq,speed) 
    textObj.TextColor3=Color3.fromRGB(255,255,255) 
    local grad=Instance.new("UIGradient") grad.Color=colorSeq grad.Offset=Vector2.new(-1,0) grad.Parent=textObj 
    local e={grad=grad,speed=speed or 0.75,phase=math.random()*math.pi*2} table.insert(shimmerGradients,e) return e 
end
local function triggerActionPulse() pulseBoost = 420 end

-- Variables de Spam y Guardado
local autoSpamActive = false
local delayTime = 0 -- Inicia en 00000
local spamThread = nil

-- Intentar cargar la velocidad guardada
if readfile and isfile and isfile("AutoSpamSpeed.txt") then
    local success, savedSpeed = pcall(function() return tonumber(readfile("AutoSpamSpeed.txt")) end)
    if success and savedSpeed then
        delayTime = savedSpeed
    end
end

-- Función para verificar si la barra está visible
local function isBarraVisible()
    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
    if playerGui then
        local clasher = playerGui:FindFirstChild("Clasher")
        if clasher then
            local frame1 = clasher:FindFirstChild("Frame")
            if frame1 then
                local frame2 = frame1:FindFirstChild("Frame")
                if frame2 then
                    local textLabel = frame2:FindFirstChild("TextLabel")
                    if textLabel and textLabel:IsA("TextLabel") then
                        if string.find(textLabel.Text, "SPAM") and textLabel.Visible then
                            return true
                        end
                    end
                end
            end
        end
    end
    return false
end

local function fireSpam()
    pcall(function()
        ReplicatedStorage.Network.FightBack:FireServer()
    end)
end

local function startSpamWatcher()
    if spamThread then task.cancel(spamThread) end
    spamThread = task.spawn(function()
        while autoSpamActive do
            if isBarraVisible() then
                fireSpam()
                if delayTime > 0 then
                    task.wait(delayTime)
                else
                    task.wait() -- Se ejecuta cada frame si es 00000
                end
            else
                task.wait(0.1) -- Espera si la barra no está
            end
        end
    end)
end

local function createGui()
    local parent = getParent() 
    if parent:FindFirstChild("AutoSpamBillierxz") then parent:FindFirstChild("AutoSpamBillierxz"):Destroy() end 
    rotatingGradients = {} 
    shimmerGradients = {}
    
    local gui = Instance.new("ScreenGui") 
    gui.Name = "AutoSpamBillierxz" 
    gui.ResetOnSpawn = false 
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling 
    gui.Parent = parent
    
    -- Frame principal
    local main = Instance.new("Frame") 
    main.Name = "MainCard" 
    main.Size = UDim2.new(0, 340, 0, 240)
    main.Position = UDim2.new(0.4, 0, 0.15, 0) 
    main.BackgroundTransparency = 1 
    main.BorderSizePixel = 0 
    main.Active = true 
    main.Parent = gui 
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)
    
    local uiScale = Instance.new("UIScale") 
    uiScale.Scale = 0.85 
    uiScale.Parent = main 
    tweenObj(uiScale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale=1})
    
    attachOrbitLine(main, THEMES.ON.seq, 1.8, 130)
    
    -- Fondo interior
    local innerCard = Instance.new("Frame") 
    innerCard.Name = "InnerCard" 
    innerCard.Size = UDim2.new(1, 0, 1, 0) 
    innerCard.BackgroundColor3 = Color3.fromRGB(12, 13, 19) 
    innerCard.BorderSizePixel = 0 
    innerCard.ClipsDescendants = true 
    innerCard.Parent = main 
    Instance.new("UICorner", innerCard).CornerRadius = UDim.new(0, 10)
    
    local mainBgGrad = Instance.new("UIGradient") 
    mainBgGrad.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 24, 36)), ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 11, 16))}) 
    mainBgGrad.Rotation = 135 
    mainBgGrad.Parent = innerCard
    
    -- Header
    local header = Instance.new("Frame") 
    header.Name = "Header" 
    header.Size = UDim2.new(1, 0, 0, 32) 
    header.BackgroundColor3 = Color3.fromRGB(19, 21, 31) 
    header.BorderSizePixel = 0 
    header.Parent = innerCard 
    Instance.new("UICorner", header).CornerRadius = UDim.new(0, 10)
    
    local headerBottomFill = Instance.new("Frame") 
    headerBottomFill.Position = UDim2.new(0, 0, 1, -10) 
    headerBottomFill.Size = UDim2.new(1, 0, 0, 10) 
    headerBottomFill.BackgroundColor3 = Color3.fromRGB(19, 21, 31) 
    headerBottomFill.BorderSizePixel = 0 
    headerBottomFill.Parent = header
    
    local headerDivider = Instance.new("Frame") 
    headerDivider.Position = UDim2.new(0, 0, 1, -1) 
    headerDivider.Size = UDim2.new(1, 0, 0, 1) 
    headerDivider.BackgroundColor3 = Color3.fromRGB(32, 36, 52) 
    headerDivider.BorderSizePixel = 0 
    headerDivider.ZIndex = 2 
    headerDivider.Parent = header

    -- Lógica de arrastrar
    local dragging, dragInput, dragStart, startPos
    header.InputBegan:Connect(function(input) 
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then 
            dragging = true 
            dragStart = input.Position 
            startPos = main.Position 
            input.Changed:Connect(function() 
                if input.UserInputState == Enum.UserInputState.End then dragging = false end 
            end) 
        end 
    end)
    header.InputChanged:Connect(function(input) 
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end 
    end)
    UIS.InputChanged:Connect(function(input) 
        if input == dragInput and dragging then 
            local delta = input.Position - dragStart 
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y) 
        end 
    end)
    
    local accentDot = Instance.new("Frame") 
    accentDot.AnchorPoint = Vector2.new(0.5, 0.5) 
    accentDot.Position = UDim2.new(0, 14, 0.5, 0) 
    accentDot.Size = UDim2.new(0, 8, 0, 8) 
    accentDot.BackgroundColor3 = THEMES.ON.main 
    accentDot.BorderSizePixel = 0 
    accentDot.ZIndex = 2 
    accentDot.Parent = header 
    Instance.new("UICorner", accentDot).CornerRadius = UDim.new(1, 0)
    
    local title = Instance.new("TextLabel") 
    title.Size = UDim2.new(1, -86, 1, 0) 
    title.Position = UDim2.new(0, 24, 0, 0) 
    title.BackgroundTransparency = 1 
    title.Text = "auto spam by billierxz" 
    title.Font = Enum.Font.GothamBold 
    title.TextSize = 12 
    title.TextXAlignment = Enum.TextXAlignment.Left 
    title.ZIndex = 2 
    title.Parent = header 
    attachTextGradient(title, THEMES.ON.seq, 0.85)
    
    -- Botón Minimizar (TEXTO BLANCO)
    local btnMin = Instance.new("TextButton") 
    btnMin.Size = UDim2.new(0, 20, 0, 18) 
    btnMin.Position = UDim2.new(1, -53, 0.5, -9) 
    btnMin.BackgroundColor3 = Color3.fromRGB(28, 42, 68) 
    btnMin.Text = "-" 
    btnMin.TextColor3 = Color3.fromRGB(255, 255, 255) -- Blanco puro
    btnMin.Font = Enum.Font.GothamBold 
    btnMin.TextSize = 11 
    btnMin.AutoButtonColor = false 
    btnMin.ZIndex = 2 
    btnMin.Parent = header 
    Instance.new("UICorner", btnMin).CornerRadius = UDim.new(0, 5) 
    attachOrbitLine(btnMin, THEMES.SEARCH.seq, 1.2, 120)
    
    -- Botón Cerrar (X) Limpia y con texto blanco
    local btnX = Instance.new("TextButton") 
    btnX.Size = UDim2.new(0, 20, 0, 18) 
    btnX.Position = UDim2.new(1, -27, 0.5, -9) 
    btnX.BackgroundColor3 = Color3.fromRGB(68, 24, 34) 
    btnX.Text = "X" 
    btnX.TextColor3 = Color3.fromRGB(255, 255, 255)
    btnX.Font = Enum.Font.GothamBold 
    btnX.TextSize = 11 
    btnX.AutoButtonColor = false 
    btnX.ZIndex = 2 
    btnX.Parent = header 
    Instance.new("UICorner", btnX).CornerRadius = UDim.new(0, 5) 
    btnX.MouseButton1Click:Connect(function() 
        autoSpamActive = false
        if spamThread then task.cancel(spamThread) end
        gui:Destroy() 
    end)

    -- Contenedor principal
    local body = Instance.new("Frame")
    body.Position = UDim2.new(0, 12, 0, 42) 
    body.Size = UDim2.new(1, -24, 1, -54) 
    body.BackgroundTransparency = 1 
    body.Parent = innerCard
    
    local bodyLayout = Instance.new("UIListLayout") 
    bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder 
    bodyLayout.Padding = UDim.new(0, 8) 
    bodyLayout.Parent = body

    -- Botón Toggle Auto Spam
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(1, 0, 0, 35) 
    toggleBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 40) 
    toggleBtn.Text = "Auto Spam: OFF" 
    toggleBtn.Font = Enum.Font.GothamBold 
    toggleBtn.TextSize = 12 
    toggleBtn.AutoButtonColor = false 
    toggleBtn.LayoutOrder = 1 
    toggleBtn.Parent = body 
    Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 6)
    local toggleOrbit = attachOrbitLine(toggleBtn, THEMES.OFF.seq, 1.5, 150)
    local toggleTextGrad = attachTextGradient(toggleBtn, THEMES.OFF.seq, 0.7)
    
    toggleBtn.MouseButton1Click:Connect(function()
        triggerActionPulse()
        autoSpamActive = not autoSpamActive
        if autoSpamActive then
            toggleBtn.Text = "Auto Spam: ON"
            toggleBtn.BackgroundColor3 = Color3.fromRGB(20, 50, 40)
            toggleOrbit.grad.Color = THEMES.ON.seq
            toggleTextGrad.grad.Color = THEMES.ON.seq
            startSpamWatcher()
        else
            toggleBtn.Text = "Auto Spam: OFF"
            toggleBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
            toggleOrbit.grad.Color = THEMES.OFF.seq
            toggleTextGrad.grad.Color = THEMES.OFF.seq
            if spamThread then task.cancel(spamThread) spamThread = nil end
        end
    end)

    -- Contenedor de Velocidad
    local speedFrame = Instance.new("Frame")
    speedFrame.Size = UDim2.new(1, 0, 0, 35) 
    speedFrame.BackgroundColor3 = Color3.fromRGB(22, 24, 34) 
    speedFrame.LayoutOrder = 2
    speedFrame.Parent = body
    Instance.new("UICorner", speedFrame).CornerRadius = UDim.new(0, 6)
    attachOrbitLine(speedFrame, THEMES.SEARCH.seq, 1.3, 100)

    local speedText = Instance.new("TextLabel")
    speedText.Size = UDim2.new(0.5, 0, 1, 0)
    speedText.Position = UDim2.new(0, 10, 0, 0)
    speedText.BackgroundTransparency = 1
    speedText.Text = "Velocidad:"
    speedText.Font = Enum.Font.GothamBold
    speedText.TextSize = 12
    speedText.TextXAlignment = Enum.TextXAlignment.Left
    speedText.Parent = speedFrame
    attachTextGradient(speedText, THEMES.SEARCH.seq, 0.7)

    local speedDisplay = Instance.new("TextLabel")
    speedDisplay.Size = UDim2.new(0.3, 0, 1, 0)
    speedDisplay.Position = UDim2.new(0.4, 0, 0, 0)
    speedDisplay.BackgroundTransparency = 1
    speedDisplay.Text = "00000"
    speedDisplay.TextColor3 = Color3.fromRGB(120, 220, 255)
    speedDisplay.Font = Enum.Font.GothamBold
    speedDisplay.TextSize = 13
    speedDisplay.TextXAlignment = Enum.TextXAlignment.Center
    speedDisplay.Parent = speedFrame

    -- Botón - (TEXTO BLANCO)
    local minusBtn = Instance.new("TextButton")
    minusBtn.Size = UDim2.new(0, 25, 0, 25)
    minusBtn.Position = UDim2.new(0.7, 0, 0.5, -12.5)
    minusBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
    minusBtn.Text = "-"
    minusBtn.TextColor3 = Color3.fromRGB(255, 255, 255) -- Blanco puro
    minusBtn.Font = Enum.Font.GothamBold
    minusBtn.TextSize = 14
    minusBtn.AutoButtonColor = false
    minusBtn.Parent = speedFrame
    Instance.new("UICorner", minusBtn).CornerRadius = UDim.new(0, 4)

    -- Botón + (TEXTO BLANCO)
    local plusBtn = Instance.new("TextButton")
    plusBtn.Size = UDim2.new(0, 25, 0, 25)
    plusBtn.Position = UDim2.new(0.88, 0, 0.5, -12.5)
    plusBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
    plusBtn.Text = "+"
    plusBtn.TextColor3 = Color3.fromRGB(255, 255, 255) -- Blanco puro
    plusBtn.Font = Enum.Font.GothamBold
    plusBtn.TextSize = 14
    plusBtn.AutoButtonColor = false
    plusBtn.Parent = speedFrame
    Instance.new("UICorner", plusBtn).CornerRadius = UDim.new(0, 4)

    -- Actualizar display
    local function updateSpeedDisplay()
        local textSpeed = "00000"
        if delayTime > 0 then
            textSpeed = string.format("%.2fs", delayTime)
        end
        speedDisplay.Text = textSpeed
    end
    
    updateSpeedDisplay()

    -- Lógica de los botones
    local function saveSpeed()
        if writefile then
            pcall(function() writefile("AutoSpamSpeed.txt", tostring(delayTime)) end)
        end
    end

    plusBtn.MouseButton1Click:Connect(function()
        triggerActionPulse()
        delayTime = delayTime + 0.1
        updateSpeedDisplay()
        saveSpeed()
    end)

    minusBtn.MouseButton1Click:Connect(function()
        triggerActionPulse()
        delayTime = delayTime - 0.1
        if delayTime < 0 then delayTime = 0 end
        updateSpeedDisplay()
        saveSpeed()
    end)

    plusBtn.MouseButton2Click:Connect(function()
        triggerActionPulse()
        delayTime = delayTime + 1
        updateSpeedDisplay()
        saveSpeed()
    end)

    minusBtn.MouseButton2Click:Connect(function()
        triggerActionPulse()
        delayTime = delayTime - 1
        if delayTime < 0 then delayTime = 0 end
        updateSpeedDisplay()
        saveSpeed()
    end)
    
    -- Lógica de minimizar
    local isMin = false
    btnMin.MouseButton1Click:Connect(function()
        isMin = not isMin
        if isMin then
            btnMin.Text = "+"
            body.Visible = false
            headerBottomFill.Visible = false
            headerDivider.Visible = false
            tweenObj(main, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.new(0, 340, 0, 32)})
        else
            btnMin.Text = "-"
            body.Visible = true
            headerBottomFill.Visible = true
            headerDivider.Visible = true
            tweenObj(main, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 340, 0, 240)})
        end
    end)

    -- Animaciones
    RunService.RenderStepped:Connect(function(dt)
        if not gui.Parent then return end
        if pulseBoost > 0 then pulseBoost = math.max(0, pulseBoost - dt * 950) end
        for _, item in ipairs(rotatingGradients) do 
            if item.grad and item.grad.Parent then 
                item.grad.Rotation = (item.grad.Rotation + (item.speed + pulseBoost) * dt) % 360 
            end 
        end
        local now = tick() 
        for _, item in ipairs(shimmerGradients) do 
            if item.grad and item.grad.Parent then 
                local wave = math.sin(now * item.speed * 2 + item.phase) * 0.45 
                item.grad.Offset = Vector2.new(wave, 0) 
            end 
        end
    end)
end

createGui()
