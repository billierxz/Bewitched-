-- V1.9 ABILITY SPAMMER - by billierxz (FIX - DescendantRemoved -> DescendantRemoving)
-- FUNCIONES: Spammer Central, Range Check, Respect Cooldown, Skip Invisible, Exclude Targets, Crosshair Toggle, Speed Slider 0-100

getgenv().SpammerVersion = "V1.9"
getgenv().SpammerPos = getgenv().SpammerPos or UDim2.new(0.4,0,0.15,0)
getgenv().SpammerEnabled = getgenv().SpammerEnabled == nil and false or getgenv().SpammerEnabled
getgenv().SpammerRangeCheck = getgenv().SpammerRangeCheck == nil and true or getgenv().SpammerRangeCheck
getgenv().SpammerRespectCD = getgenv().SpammerRespectCD == nil and true or getgenv().SpammerRespectCD
getgenv().SpammerSkipInvis = getgenv().SpammerSkipInvis == nil and true or getgenv().SpammerSkipInvis
getgenv().SpammerExcludeFriends = getgenv().SpammerExcludeFriends == nil and true or getgenv().SpammerExcludeFriends
getgenv().SpammerExcludeList = getgenv().SpammerExcludeList or {}
getgenv().SpammerClosed = false
getgenv().SpammerMinimized = false
getgenv().SpammerTab = getgenv().SpammerTab or "SPAMMER"
getgenv().SpammerShowCrosshair = getgenv().SpammerShowCrosshair == nil and true or getgenv().SpammerShowCrosshair
getgenv().SpammerSpeed = getgenv().SpammerSpeed or 85 -- 0 a 100, 100 = MAS RAPIDO
getgenv().SpammerSpeedDelay = getgenv().SpammerSpeedDelay or 0.15

-- Variables de estado
local cachedAbilityName = "Ninguna Equipada"
local currentAbilityName = "Detectando..."
local currentAbilityReady = false
local currentTargetName = "Ninguno"

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

if getgenv().SpammerRenderConn then getgenv().SpammerRenderConn:Disconnect() end
if getgenv().SpammerInputConn then getgenv().SpammerInputConn:Disconnect() end
if getgenv().SpammerLoopThread then task.cancel(getgenv().SpammerLoopThread) end
if getgenv().SpammerDotConn then getgenv().SpammerDotConn:Disconnect() end
if getgenv().SpammerWheelCacheConn then getgenv().SpammerWheelCacheConn:Disconnect() end
if getgenv().SpammerWheelCacheConn2 then getgenv().SpammerWheelCacheConn2:Disconnect() end
if getgenv().SpammerWheelCacheConn3 then getgenv().SpammerWheelCacheConn3:Disconnect() end
if getgenv().SpammerWheelCacheConn4 then getgenv().SpammerWheelCacheConn4:Disconnect() end

local function getParent() local s,h = pcall(function() return gethui() end) if s and h then return h end return LocalPlayer:WaitForChild("PlayerGui") end
local function tweenObj(o,i,p) local t=TweenService:Create(o,i,p) t:Play() return t end
local rotatingGradients={} local shimmerGradients={} local pulseBoost=0

local function attachOrbitLine(parentObj,colorSeq,thickness,baseSpeed) 
    local stroke=Instance.new("UIStroke") 
    stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border 
    stroke.LineJoinMode=Enum.LineJoinMode.Round 
    stroke.Color=Color3.fromRGB(255,255,255) 
    stroke.Thickness=thickness or 1.6 
    stroke.Parent=parentObj 
    local grad=Instance.new("UIGradient") 
    grad.Color=colorSeq 
    grad.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.22,0.15),NumberSequenceKeypoint.new(0.45,0.88),NumberSequenceKeypoint.new(0.55,0.88),NumberSequenceKeypoint.new(0.78,0.15),NumberSequenceKeypoint.new(1,0)}) 
    grad.Rotation=math.random(0,360) 
    grad.Parent=stroke 
    local e={stroke=stroke,grad=grad,speed=baseSpeed or 140} 
    table.insert(rotatingGradients,e) 
    return e 
end

local function attachTextGradient(textObj,colorSeq,speed) 
    textObj.TextColor3=Color3.fromRGB(255,255,255) 
    local grad=Instance.new("UIGradient") 
    grad.Color=colorSeq 
    grad.Offset=Vector2.new(-1,0) 
    grad.Parent=textObj 
    local e={grad=grad,speed=speed or 0.75,phase=math.random()*math.pi*2} 
    table.insert(shimmerGradients,e) 
    return e 
end

local THEMES={
    ON={main=Color3.fromRGB(0,235,165),sec=Color3.fromRGB(0,155,255),bg=Color3.fromRGB(16,48,42),seq=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(0,255,180)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(0,170,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(0,255,180))})},
    OFF={main=Color3.fromRGB(255,65,95),sec=Color3.fromRGB(145,45,255),bg=Color3.fromRGB(48,18,28),seq=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,65,95)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(150,50,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,65,95))})},
    TEST_ON={main=Color3.fromRGB(255,195,45),sec=Color3.fromRGB(255,85,170),bg=Color3.fromRGB(52,36,18),seq=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,215,65)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(255,75,175)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,215,65))})},
    HIDE_ON={main=Color3.fromRGB(185,110,255),sec=Color3.fromRGB(95,175,255),bg=Color3.fromRGB(36,22,54),seq=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(195,115,255)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(95,180,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(195,115,255))})},
    SEARCH={main=Color3.fromRGB(120,185,255),sec=Color3.fromRGB(190,110,255),bg=Color3.fromRGB(22,24,34),seq=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(110,190,255)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(205,115,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(110,190,255))})}
}

-- ========== CONVERSION SLIDER 0-100 A DELAY ==========
-- 100 = 0.01s (MAS RAPIDO) | 0 = 1.0s (MAS LENTO)
local function speedToDelay(speedVal)
    speedVal = math.clamp(speedVal, 0, 100)
    return 1.0 - (speedVal / 100) * (1.0 - 0.01)
end
getgenv().SpammerSpeedDelay = speedToDelay(getgenv().SpammerSpeed)

-- ========== LÓGICA DEL SPAMMER ==========
local function isPlayerFriend(player)
    if not getgenv().SpammerExcludeFriends then return false end
    local success, isFriend = pcall(function() return LocalPlayer:IsFriendsWith(player.UserId) end)
    return success and isFriend
end

local function isExcluded(player)
    if isPlayerFriend(player) then return true end
    for _, name in ipairs(getgenv().SpammerExcludeList) do
        if player.Name:lower() == name:lower() or player.DisplayName:lower() == name:lower() then return true end
    end
    return false
end

local function isInvisible(player)
    if not getgenv().SpammerSkipInvis then return false end
    local char = player.Character
    if not char then return true end
    local hasVisiblePart = false
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and part.Transparency < 0.9 then
            hasVisiblePart = true
            break
        end
    end
    return not hasVisiblePart
end

-- DETECCIÓN DE HABILIDAD Y CACHÉ - ULTRA RÁPIDO
local function updateAbilityCache()
    local gui = LocalPlayer.PlayerGui:FindFirstChild("Interface")
    if not gui then return end
    local wheel = gui:FindFirstChild("Wheel")
    if not wheel then return end
    local wheelAbility = wheel:FindFirstChild("Ability")
    if not wheelAbility then return end

    local name = nil
    if (wheelAbility:IsA("TextButton") or wheelAbility:IsA("TextLabel")) and wheelAbility.Text ~= "" and wheelAbility.Text ~= "UNEQUIP" then
        name = wheelAbility.Text
    else
        local textLabel = wheelAbility:FindFirstChildOfClass("TextLabel")
        if textLabel and textLabel.Text ~= "" and textLabel.Text ~= "UNEQUIP" then
            name = textLabel.Text
        else
            for _, desc in ipairs(wheelAbility:GetDescendants()) do
                if (desc:IsA("TextLabel") or desc:IsA("TextButton")) and desc.Text ~= "" and desc.Text ~= "UNEQUIP" then
                    name = desc.Text
                    break
                end
            end
        end
    end

    if name and name ~= cachedAbilityName then
        cachedAbilityName = name
        currentAbilityName = name
    elseif name then
        cachedAbilityName = name
    end
end

-- Conecta TODOS los eventos posibles para que no se pierda ningún cambio
-- FIX: En Roblox NO existe DescendantRemoved, es DescendantRemoving
local function setupWheelCache()
    local gui = LocalPlayer.PlayerGui:FindFirstChild("Interface")
    if not gui then return end
    local wheel = gui:FindFirstChild("Wheel")
    if not wheel then return end
    local wheelAbility = wheel:FindFirstChild("Ability")
    if not wheelAbility then return end

    if getgenv().SpammerWheelCacheConn then getgenv().SpammerWheelCacheConn:Disconnect() end
    if getgenv().SpammerWheelCacheConn2 then getgenv().SpammerWheelCacheConn2:Disconnect() end
    if getgenv().SpammerWheelCacheConn3 then getgenv().SpammerWheelCacheConn3:Disconnect() end
    if getgenv().SpammerWheelCacheConn4 then getgenv().SpammerWheelCacheConn4:Disconnect() end

    -- Sin task.wait, instantáneo - SOLO eventos que sí existen
    getgenv().SpammerWheelCacheConn = wheel.DescendantAdded:Connect(function() updateAbilityCache() end)
    getgenv().SpammerWheelCacheConn2 = wheel.DescendantRemoving:Connect(function() updateAbilityCache() end)
    getgenv().SpammerWheelCacheConn3 = wheel.ChildAdded:Connect(function() updateAbilityCache() end)
    getgenv().SpammerWheelCacheConn4 = wheel.ChildRemoved:Connect(function() updateAbilityCache() end)

    if wheelAbility:IsA("TextButton") or wheelAbility:IsA("TextLabel") then
        wheelAbility:GetPropertyChangedSignal("Text"):Connect(function() updateAbilityCache() end)
    end
    for _, desc in ipairs(wheelAbility:GetDescendants()) do
        if desc:IsA("TextLabel") or desc:IsA("TextButton") then
            pcall(function()
                desc:GetPropertyChangedSignal("Text"):Connect(function() updateAbilityCache() end)
            end)
        end
    end
end

setupWheelCache()
task.spawn(function()
    while not getgenv().SpammerClosed do
        task.wait(0.5)
        local gui = LocalPlayer.PlayerGui:FindFirstChild("Interface")
        local wheel = gui and gui:FindFirstChild("Wheel")
        if wheel and not getgenv().SpammerWheelCacheConn then
            setupWheelCache()
        end
        updateAbilityCache()
    end
end)

local function getAbilityData()
    updateAbilityCache()
    local success, name, ready = pcall(function()
        local nameStr = cachedAbilityName
        local isReady = true
        if nameStr == "Ninguna Equipada" or nameStr == "" or nameStr == "UNEQUIP" then
            local gui = LocalPlayer.PlayerGui:FindFirstChild("Interface")
            if gui then
                local wheel = gui:FindFirstChild("Wheel")
                if wheel then
                    local wheelAbility = wheel:FindFirstChild("Ability")
                    if wheelAbility then
                        local textLabel = wheelAbility:FindFirstChildOfClass("TextLabel")
                        if textLabel and textLabel.Text ~= "" and textLabel.Text ~= "UNEQUIP" then
                            nameStr = textLabel.Text
                            cachedAbilityName = nameStr
                        elseif wheelAbility:IsA("TextButton") and wheelAbility.Text ~= "" and wheelAbility.Text ~= "UNEQUIP" then
                            nameStr = wheelAbility.Text
                            cachedAbilityName = nameStr
                        end
                    end
                end
            end
        end
        local gui = LocalPlayer.PlayerGui:FindFirstChild("Interface")
        if gui then
            local abilityFrame = gui:FindFirstChild("Ability")
            if abilityFrame then
                local imgLabel = abilityFrame:FindFirstChild("ImageLabel")
                if imgLabel then
                    local icon = imgLabel:FindFirstChild("Icon")
                    if icon and icon:IsA("ImageLabel") then
                        if icon.ImageColor3.R < 100 and icon.ImageColor3.G < 100 and icon.ImageColor3.B < 100 then
                            isReady = false
                        end
                        local cdOverlay = imgLabel:FindFirstChild("Cooldown") or imgLabel:FindFirstChild("CD")
                        if cdOverlay and cdOverlay:IsA("Frame") and cdOverlay.BackgroundTransparency < 0.5 then
                            isReady = false
                        end
                    end
                end
            end
        end
        return nameStr, isReady
    end)
    return success and name or "Ninguna Equipada", success and ready or true
end

local function fireAbility(targetCharacter, abilityName)
    if not targetCharacter or not abilityName or abilityName == "Ninguna Equipada" or abilityName == "Detectando..." then return end
    local args = { [1] = abilityName, [2] = targetCharacter }
    local network = ReplicatedStorage:FindFirstChild("Network")
    if network and network:FindFirstChild("AbilityTrigger") then
        network.AbilityTrigger:FireServer(unpack(args))
    end
end

local function getTargetAtCenter()
    local camera = workspace.CurrentCamera
    local viewportSize = camera.ViewportSize
    local centerPos = Vector2.new(viewportSize.X / 2, viewportSize.Y / 2)
    local nearestTarget = nil
    local shortestDistance = math.huge
    local nearestCharacter = nil
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            if not isExcluded(player) and not isInvisible(player) then
                local hrp = player.Character.HumanoidRootPart
                local screenPos, onScreen = camera:WorldToViewportPoint(hrp.Position)
                if onScreen then
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - centerPos).Magnitude
                    if distance < 150 then
                        if distance < shortestDistance then
                            shortestDistance = distance
                            nearestTarget = player
                            nearestCharacter = player.Character
                        end
                    end
                end
            end
        end
    end
    local gameChars = workspace:FindFirstChild("Game") and workspace.Game:FindFirstChild("Characters")
    if gameChars then
        for _, npc in ipairs(gameChars:GetChildren()) do
            if npc ~= LocalPlayer.Character and npc:FindFirstChild("HumanoidRootPart") and npc:FindFirstChildOfClass("Humanoid") then
                local hrp = npc.HumanoidRootPart
                local screenPos, onScreen = camera:WorldToViewportPoint(hrp.Position)
                if onScreen then
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - centerPos).Magnitude
                    if distance < 150 then
                        if distance < shortestDistance then
                            shortestDistance = distance
                            nearestTarget = {Name = npc.Name} 
                            nearestCharacter = npc
                        end
                    end
                end
            end
        end
    end
    return nearestTarget, nearestCharacter
end

local function spamLoop()
    while true do
        task.wait(getgenv().SpammerSpeedDelay)
        if getgenv().SpammerClosed then break end
        currentAbilityName, currentAbilityReady = getAbilityData()
        if getgenv().SpammerEnabled then
            local target, char = getTargetAtCenter()
            if target and char then
                currentTargetName = target.Name
                local isTargetExcluded = false
                for _, name in ipairs(getgenv().SpammerExcludeList) do
                    if target.Name:lower() == name:lower() then isTargetExcluded = true break end
                end
                if not isTargetExcluded and (currentAbilityReady or not getgenv().SpammerRespectCD) then
                    if getgenv().SpammerRangeCheck then
                        local myChar = LocalPlayer.Character
                        if myChar and myChar:FindFirstChild("HumanoidRootPart") then
                            local distance = (myChar.HumanoidRootPart.Position - char.HumanoidRootPart.Position).Magnitude
                            if distance <= 50 then fireAbility(char, currentAbilityName) end
                        end
                    else
                        fireAbility(char, currentAbilityName)
                    end
                end
            else
                currentTargetName = "Ninguno"
            end
        else
            currentTargetName = "Ninguno"
        end
    end
end

-- ========== GUI ==========
local mainFrame, mainOrbit, accentDot, titleGradEntry
local toggleBtn, toggleOrbit, toggleBar, toggleTextGrad
local rangeBtn, rangeOrbit, rangeBar, rangeTextGrad
local cdBtn, cdOrbit, cdBar, cdTextGrad
local invisBtn, invisOrbit, invisBar, invisTextGrad
local friendBtn, friendOrbit, friendBar, friendTextGrad
local excludeBtn, excludeOrbit, excludeBar, excludeTextGrad
local crosshairBtn, crosshairOrbit, crosshairBar, crosshairTextGrad
local speedSlider, speedSliderFill, speedSliderKnob, speedLabel
local tabBtns = {}
local bodySpammer, bodyAjustes, bodyExcluir
local targetLabel, abilityLabel, cdLabel

local function triggerActionPulse(cc) pulseBoost=420 local th=getgenv().SpammerEnabled and THEMES.ON or THEMES.OFF local fc=cc or th.main if mainOrbit and mainOrbit.stroke and mainOrbit.stroke.Parent then mainOrbit.stroke.Thickness=2.6 tweenObj(mainOrbit.stroke,TweenInfo.new(0.35,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Thickness=1.8}) end if accentDot and accentDot.Parent then accentDot.BackgroundColor3=Color3.fromRGB(255,255,255) accentDot.Size=UDim2.new(0,10,0,10) tweenObj(accentDot,TweenInfo.new(0.35,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{BackgroundColor3=fc,Size=UDim2.new(0,8,0,8)}) end end

local function refreshVisualState()
    local isOn = getgenv().SpammerEnabled
    local th = isOn and THEMES.ON or THEMES.OFF
    if mainOrbit then mainOrbit.grad.Color = th.seq end
    if accentDot then tweenObj(accentDot, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {BackgroundColor3 = th.main}) end
    for name, btn in pairs(tabBtns) do
        local active = (getgenv().SpammerTab == name)
        tweenObj(btn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {BackgroundColor3 = active and Color3.fromRGB(32,36,52) or Color3.fromRGB(18,20,30)})
        btn.TextColor3 = active and Color3.fromRGB(255,255,255) or Color3.fromRGB(155,165,190)
    end
    if bodySpammer then bodySpammer.Visible = (getgenv().SpammerTab == "SPAMMER") and not getgenv().SpammerMinimized end
    if bodyAjustes then bodyAjustes.Visible = (getgenv().SpammerTab == "AJUSTES") and not getgenv().SpammerMinimized end
    if bodyExcluir then bodyExcluir.Visible = (getgenv().SpammerTab == "EXCLUIR") and not getgenv().SpammerMinimized end
    if toggleBtn and toggleBar then
        toggleBar.BackgroundColor3 = th.main
        toggleBtn.Text = isOn and "SPAMMER: ON" or "SPAMMER: OFF"
        tweenObj(toggleBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {BackgroundColor3 = th.bg})
    end
    local thRange = getgenv().SpammerRangeCheck and THEMES.TEST_ON or THEMES.SEARCH
    if rangeBtn and rangeBar then
        rangeBtn.Text = getgenv().SpammerRangeCheck and "RANGO: ON" or "RANGO: OFF"
        rangeBar.BackgroundColor3 = thRange.main
        tweenObj(rangeBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {BackgroundColor3 = getgenv().SpammerRangeCheck and THEMES.TEST_ON.bg or Color3.fromRGB(22,24,34)})
    end
    local thCD = getgenv().SpammerRespectCD and THEMES.TEST_ON or THEMES.SEARCH
    if cdBtn and cdBar then
        cdBtn.Text = getgenv().SpammerRespectCD and "CD: ON" or "CD: OFF"
        cdBar.BackgroundColor3 = thCD.main
        tweenObj(cdBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {BackgroundColor3 = getgenv().SpammerRespectCD and THEMES.TEST_ON.bg or Color3.fromRGB(22,24,34)})
    end
    local thInvis = getgenv().SpammerSkipInvis and THEMES.TEST_ON or THEMES.SEARCH
    if invisBtn and invisBar then
        invisBtn.Text = getgenv().SpammerSkipInvis and "INVIS: ON" or "INVIS: OFF"
        invisBar.BackgroundColor3 = thInvis.main
        tweenObj(invisBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {BackgroundColor3 = getgenv().SpammerSkipInvis and THEMES.TEST_ON.bg or Color3.fromRGB(22,24,34)})
    end
    local thFriend = getgenv().SpammerExcludeFriends and THEMES.TEST_ON or THEMES.SEARCH
    if friendBtn and friendBar then
        friendBtn.Text = getgenv().SpammerExcludeFriends and "AMIGOS: EXCLUIDOS" or "AMIGOS: INCLUIDOS"
        friendBar.BackgroundColor3 = thFriend.main
        tweenObj(friendBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {BackgroundColor3 = getgenv().SpammerExcludeFriends and THEMES.TEST_ON.bg or Color3.fromRGB(22,24,34)})
    end
    local thCross = getgenv().SpammerShowCrosshair and THEMES.ON or THEMES.SEARCH
    if crosshairBtn and crosshairBar then
        crosshairBtn.Text = getgenv().SpammerShowCrosshair and "PUNTERO: ON" or "PUNTERO: OFF"
        crosshairBar.BackgroundColor3 = thCross.main
        tweenObj(crosshairBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {BackgroundColor3 = getgenv().SpammerShowCrosshair and THEMES.ON.bg or Color3.fromRGB(22,24,34)})
    end
    if speedLabel then
        speedLabel.Text = "Velocidad: " .. math.floor(getgenv().SpammerSpeed) .. " / 100  (" .. string.format("%.2f", getgenv().SpammerSpeedDelay) .. "s)"
    end
    if excludeBtn and excludeBar then
        excludeBtn.Text = "LISTA DE EXCLUIDOS: " .. #getgenv().SpammerExcludeList
    end
end

local function createGui()
    if getgenv().SpammerClosed then return end
    local parent = getParent()
    if parent:FindFirstChild("BillierxzSpammerGui") then parent:FindFirstChild("BillierxzSpammerGui"):Destroy() end
    rotatingGradients = {} shimmerGradients = {}
    local gui = Instance.new("ScreenGui")
    gui.Name = "BillierxzSpammerGui"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = parent
    local main = Instance.new("Frame")
    main.Name = "MainCard"
    main.Size = UDim2.new(0, 360, 0, 430)
    main.Position = getgenv().SpammerPos
    main.BackgroundTransparency = 1
    main.BorderSizePixel = 0
    main.Active = true
    main.Parent = gui
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)
    local uiScale = Instance.new("UIScale")
    uiScale.Scale = 0.85
    uiScale.Parent = main
    tweenObj(uiScale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1})
    mainOrbit = attachOrbitLine(main, THEMES.ON.seq, 1.8, 130)
    local innerCard = Instance.new("Frame")
    innerCard.Size = UDim2.new(1, 0, 1, 0)
    innerCard.BackgroundColor3 = Color3.fromRGB(12, 13, 19)
    innerCard.BorderSizePixel = 0
    innerCard.ClipsDescendants = true
    innerCard.Parent = main
    Instance.new("UICorner", innerCard).CornerRadius = UDim.new(0, 10)
    local bgGrad = Instance.new("UIGradient")
    bgGrad.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(22,24,36)), ColorSequenceKeypoint.new(1, Color3.fromRGB(10,11,16))})
    bgGrad.Rotation = 135
    bgGrad.Parent = innerCard
    local header = Instance.new("Frame")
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
    local dragging, dragInput, dragStart, startPos
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false; getgenv().SpammerPos = main.Position end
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
    accentDot = Instance.new("Frame")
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
    title.Text = "by billierxz • Ability Spammer " .. getgenv().SpammerVersion
    title.Font = Enum.Font.GothamBold
    title.TextSize = 11
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.ZIndex = 2
    title.Parent = header
    titleGradEntry = attachTextGradient(title, THEMES.ON.seq, 0.85)
    local function createTopBtn(text, posOffset, baseColor, hoverColor, orbitSeq)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 20, 0, 18)
        btn.Position = UDim2.new(1, posOffset, 0.5, -9)
        btn.BackgroundColor3 = baseColor
        btn.Text = text
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 11
        btn.AutoButtonColor = false
        btn.ZIndex = 2
        btn.Parent = header
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
        local orbit = attachOrbitLine(btn, orbitSeq, 1.2, 120)
        attachTextGradient(btn, ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255,255,255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(205,215,235))}), 0.4)
        btn.MouseEnter:Connect(function() orbit.speed = 260; tweenObj(btn, TweenInfo.new(0.16), {BackgroundColor3 = hoverColor}) end)
        btn.MouseLeave:Connect(function() orbit.speed = 120; tweenObj(btn, TweenInfo.new(0.16), {BackgroundColor3 = baseColor}) end)
        return btn
    end
    local btnMin = createTopBtn("-", -53, Color3.fromRGB(28, 42, 68), Color3.fromRGB(45, 75, 125), THEMES.SEARCH.seq)
    local btnX = createTopBtn("X", -27, Color3.fromRGB(68, 24, 34), Color3.fromRGB(165, 38, 58), THEMES.OFF.seq)
    local tabHolder = Instance.new("Frame")
    tabHolder.Position = UDim2.new(0, 12, 0, 36)
    tabHolder.Size = UDim2.new(1, -24, 0, 26)
    tabHolder.BackgroundTransparency = 1
    tabHolder.Parent = innerCard
    local function makeTab(name, x, w)
        local b = Instance.new("TextButton")
        b.Position = UDim2.new(0, x, 0, 0)
        b.Size = UDim2.new(0, w, 1, 0)
        b.BackgroundColor3 = Color3.fromRGB(18, 20, 30)
        b.Text = name
        b.Font = Enum.Font.GothamBold
        b.TextSize = 9
        b.TextColor3 = Color3.fromRGB(155, 165, 190)
        b.AutoButtonColor = false
        b.Parent = tabHolder
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        attachOrbitLine(b, THEMES.SEARCH.seq, 1.2, 110)
        tabBtns[name] = b
        b.MouseButton1Click:Connect(function() getgenv().SpammerTab = name; refreshVisualState(); triggerActionPulse(THEMES.SEARCH.main) end)
        return b
    end
    makeTab("SPAMMER", 0, 100)
    makeTab("AJUSTES", 104, 100)
    makeTab("EXCLUIR", 208, 100)
    bodySpammer = Instance.new("Frame")
    bodySpammer.Position = UDim2.new(0, 0, 0, 66)
    bodySpammer.Size = UDim2.new(1, 0, 1, -66)
    bodySpammer.BackgroundTransparency = 1
    bodySpammer.Visible = (getgenv().SpammerTab == "SPAMMER")
    bodySpammer.Parent = innerCard
    local row1 = Instance.new("Frame")
    row1.Position = UDim2.new(0, 12, 0, 6)
    row1.Size = UDim2.new(1, -24, 0, 28)
    row1.BackgroundTransparency = 1
    row1.Parent = bodySpammer
    toggleBtn = Instance.new("TextButton")
    toggleBtn.Position = UDim2.new(0, 0, 0, 0)
    toggleBtn.Size = UDim2.new(0.5, -3, 1, 0)
    toggleBtn.BackgroundColor3 = THEMES.OFF.bg
    toggleBtn.Text = "SPAMMER: OFF"
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.TextSize = 10
    toggleBtn.AutoButtonColor = false
    toggleBtn.Parent = row1
    Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 6)
    toggleOrbit = attachOrbitLine(toggleBtn, THEMES.OFF.seq, 1.35, 180)
    toggleTextGrad = attachTextGradient(toggleBtn, THEMES.OFF.seq, 0.7)
    toggleBar = Instance.new("Frame")
    toggleBar.AnchorPoint = Vector2.new(0.5, 1)
    toggleBar.Position = UDim2.new(0.5, 0, 1, -2)
    toggleBar.Size = UDim2.new(0.65, 0, 0, 2)
    toggleBar.BackgroundColor3 = THEMES.OFF.main
    toggleBar.BorderSizePixel = 0
    toggleBar.Parent = toggleBtn
    Instance.new("UICorner", toggleBar).CornerRadius = UDim.new(1, 0)
    toggleBtn.MouseButton1Click:Connect(function()
        getgenv().SpammerEnabled = not getgenv().SpammerEnabled
        refreshVisualState()
        triggerActionPulse()
    end)
    rangeBtn = Instance.new("TextButton")
    rangeBtn.Position = UDim2.new(0.5, 3, 0, 0)
    rangeBtn.Size = UDim2.new(0.5, -3, 1, 0)
    rangeBtn.BackgroundColor3 = Color3.fromRGB(22, 24, 34)
    rangeBtn.Text = "RANGO: ON"
    rangeBtn.Font = Enum.Font.GothamBold
    rangeBtn.TextSize = 9
    rangeBtn.AutoButtonColor = false
    rangeBtn.Parent = row1
    Instance.new("UICorner", rangeBtn).CornerRadius = UDim.new(0, 6)
    rangeOrbit = attachOrbitLine(rangeBtn, THEMES.SEARCH.seq, 1.3, 110)
    rangeTextGrad = attachTextGradient(rangeBtn, THEMES.SEARCH.seq, 0.7)
    rangeBar = Instance.new("Frame")
    rangeBar.AnchorPoint = Vector2.new(0.5, 1)
    rangeBar.Position = UDim2.new(0.5, 0, 1, -2)
    rangeBar.Size = UDim2.new(0.65, 0, 0, 2)
    rangeBar.BackgroundColor3 = THEMES.TEST_ON.main
    rangeBar.BorderSizePixel = 0
    rangeBar.Parent = rangeBtn
    Instance.new("UICorner", rangeBar).CornerRadius = UDim.new(1, 0)
    rangeBtn.MouseButton1Click:Connect(function()
        getgenv().SpammerRangeCheck = not getgenv().SpammerRangeCheck
        refreshVisualState()
        triggerActionPulse(getgenv().SpammerRangeCheck and THEMES.TEST_ON.main or THEMES.SEARCH.main)
    end)
    local row2 = Instance.new("Frame")
    row2.Position = UDim2.new(0, 12, 0, 40)
    row2.Size = UDim2.new(1, -24, 0, 28)
    row2.BackgroundTransparency = 1
    row2.Parent = bodySpammer
    cdBtn = Instance.new("TextButton")
    cdBtn.Position = UDim2.new(0, 0, 0, 0)
    cdBtn.Size = UDim2.new(0.5, -3, 1, 0)
    cdBtn.BackgroundColor3 = Color3.fromRGB(22, 24, 34)
    cdBtn.Text = "CD: ON"
    cdBtn.Font = Enum.Font.GothamBold
    cdBtn.TextSize = 9
    cdBtn.AutoButtonColor = false
    cdBtn.Parent = row2
    Instance.new("UICorner", cdBtn).CornerRadius = UDim.new(0, 6)
    cdOrbit = attachOrbitLine(cdBtn, THEMES.SEARCH.seq, 1.3, 110)
    cdTextGrad = attachTextGradient(cdBtn, THEMES.SEARCH.seq, 0.7)
    cdBar = Instance.new("Frame")
    cdBar.AnchorPoint = Vector2.new(0.5, 1)
    cdBar.Position = UDim2.new(0.5, 0, 1, -2)
    cdBar.Size = UDim2.new(0.65, 0, 0, 2)
    cdBar.BackgroundColor3 = THEMES.TEST_ON.main
    cdBar.BorderSizePixel = 0
    cdBar.Parent = cdBtn
    Instance.new("UICorner", cdBar).CornerRadius = UDim.new(1, 0)
    cdBtn.MouseButton1Click:Connect(function()
        getgenv().SpammerRespectCD = not getgenv().SpammerRespectCD
        refreshVisualState()
        triggerActionPulse(getgenv().SpammerRespectCD and THEMES.TEST_ON.main or THEMES.SEARCH.main)
    end)
    invisBtn = Instance.new("TextButton")
    invisBtn.Position = UDim2.new(0.5, 3, 0, 0)
    invisBtn.Size = UDim2.new(0.5, -3, 1, 0)
    invisBtn.BackgroundColor3 = Color3.fromRGB(22, 24, 34)
    invisBtn.Text = "INVIS: ON"
    invisBtn.Font = Enum.Font.GothamBold
    invisBtn.TextSize = 9
    invisBtn.AutoButtonColor = false
    invisBtn.Parent = row2
    Instance.new("UICorner", invisBtn).CornerRadius = UDim.new(0, 6)
    invisOrbit = attachOrbitLine(invisBtn, THEMES.SEARCH.seq, 1.3, 110)
    invisTextGrad = attachTextGradient(invisBtn, THEMES.SEARCH.seq, 0.7)
    invisBar = Instance.new("Frame")
    invisBar.AnchorPoint = Vector2.new(0.5, 1)
    invisBar.Position = UDim2.new(0.5, 0, 1, -2)
    invisBar.Size = UDim2.new(0.65, 0, 0, 2)
    invisBar.BackgroundColor3 = THEMES.TEST_ON.main
    invisBar.BorderSizePixel = 0
    invisBar.Parent = invisBtn
    Instance.new("UICorner", invisBar).CornerRadius = UDim.new(1, 0)
    invisBtn.MouseButton1Click:Connect(function()
        getgenv().SpammerSkipInvis = not getgenv().SpammerSkipInvis
        refreshVisualState()
        triggerActionPulse(getgenv().SpammerSkipInvis and THEMES.TEST_ON.main or THEMES.SEARCH.main)
    end)
    crosshairBtn = Instance.new("TextButton")
    crosshairBtn.Position = UDim2.new(0, 12, 0, 74)
    crosshairBtn.Size = UDim2.new(1, -24, 0, 28)
    crosshairBtn.BackgroundColor3 = THEMES.SEARCH.bg
    crosshairBtn.Text = "PUNTERO: ON"
    crosshairBtn.Font = Enum.Font.GothamBold
    crosshairBtn.TextSize = 10
    crosshairBtn.AutoButtonColor = false
    crosshairBtn.Parent = bodySpammer
    Instance.new("UICorner", crosshairBtn).CornerRadius = UDim.new(0, 6)
    crosshairOrbit = attachOrbitLine(crosshairBtn, THEMES.SEARCH.seq, 1.35, 180)
    crosshairTextGrad = attachTextGradient(crosshairBtn, THEMES.SEARCH.seq, 0.7)
    crosshairBar = Instance.new("Frame")
    crosshairBar.AnchorPoint = Vector2.new(0.5, 1)
    crosshairBar.Position = UDim2.new(0.5, 0, 1, -2)
    crosshairBar.Size = UDim2.new(0.65, 0, 0, 2)
    crosshairBar.BackgroundColor3 = THEMES.ON.main
    crosshairBar.BorderSizePixel = 0
    crosshairBar.Parent = crosshairBtn
    Instance.new("UICorner", crosshairBar).CornerRadius = UDim.new(1, 0)
    crosshairBtn.MouseButton1Click:Connect(function()
        getgenv().SpammerShowCrosshair = not getgenv().SpammerShowCrosshair
        refreshVisualState()
        triggerActionPulse(getgenv().SpammerShowCrosshair and THEMES.ON.main or THEMES.SEARCH.main)
    end)
    local sliderHolder = Instance.new("Frame")
    sliderHolder.Position = UDim2.new(0, 12, 0, 108)
    sliderHolder.Size = UDim2.new(1, -24, 0, 36)
    sliderHolder.BackgroundColor3 = Color3.fromRGB(18, 20, 30)
    sliderHolder.BorderSizePixel = 0
    sliderHolder.Parent = bodySpammer
    Instance.new("UICorner", sliderHolder).CornerRadius = UDim.new(0, 6)
    speedLabel = Instance.new("TextLabel")
    speedLabel.Size = UDim2.new(1, -10, 0, 14)
    speedLabel.Position = UDim2.new(0, 5, 0, 2)
    speedLabel.BackgroundTransparency = 1
    speedLabel.Text = "Velocidad: 85 / 100"
    speedLabel.Font = Enum.Font.GothamBold
    speedLabel.TextSize = 9
    speedLabel.TextColor3 = Color3.fromRGB(200, 200, 220)
    speedLabel.TextXAlignment = Enum.TextXAlignment.Left
    speedLabel.Parent = sliderHolder
    local sliderTrack = Instance.new("Frame")
    sliderTrack.Position = UDim2.new(0, 5, 0, 20)
    sliderTrack.Size = UDim2.new(1, -10, 0, 6)
    sliderTrack.BackgroundColor3 = Color3.fromRGB(40, 45, 60)
    sliderTrack.BorderSizePixel = 0
    sliderTrack.Parent = sliderHolder
    Instance.new("UICorner", sliderTrack).CornerRadius = UDim.new(1, 0)
    speedSliderFill = Instance.new("Frame")
    speedSliderFill.Position = UDim2.new(0, 0, 0, 0)
    speedSliderFill.Size = UDim2.new(getgenv().SpammerSpeed / 100, 0, 1, 0)
    speedSliderFill.BackgroundColor3 = THEMES.ON.main
    speedSliderFill.BorderSizePixel = 0
    speedSliderFill.Parent = sliderTrack
    Instance.new("UICorner", speedSliderFill).CornerRadius = UDim.new(1, 0)
    speedSliderKnob = Instance.new("Frame")
    speedSliderKnob.AnchorPoint = Vector2.new(0.5, 0.5)
    speedSliderKnob.Position = UDim2.new(1, 0, 0.5, 0)
    speedSliderKnob.Size = UDim2.new(0, 12, 0, 12)
    speedSliderKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    speedSliderKnob.BorderSizePixel = 0
    speedSliderKnob.Parent = speedSliderFill
    Instance.new("UICorner", speedSliderKnob).CornerRadius = UDim.new(1, 0)
    local sliding = false
    speedSliderKnob.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
        end
    end)
    sliderTrack.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = false
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local mousePos = UIS:GetMouseLocation()
            local trackAbsPos = sliderTrack.AbsolutePosition
            local trackAbsSize = sliderTrack.AbsoluteSize
            local relativeX = math.clamp(mousePos.X - trackAbsPos.X, 0, trackAbsSize.X)
            local percent = relativeX / trackAbsSize.X
            local speedVal = math.floor(percent * 100 + 0.5)
            getgenv().SpammerSpeed = speedVal
            getgenv().SpammerSpeedDelay = speedToDelay(speedVal)
            speedSliderFill.Size = UDim2.new(percent, 0, 1, 0)
            speedLabel.Text = "Velocidad: " .. speedVal .. " / 100  (" .. string.format("%.2f", getgenv().SpammerSpeedDelay) .. "s)"
        end
    end)
    local infoHolder = Instance.new("Frame")
    infoHolder.Position = UDim2.new(0, 12, 0, 152)
    infoHolder.Size = UDim2.new(1, -24, 0, 60)
    infoHolder.BackgroundColor3 = Color3.fromRGB(18, 20, 30)
    infoHolder.BorderSizePixel = 0
    infoHolder.Parent = bodySpammer
    Instance.new("UICorner", infoHolder).CornerRadius = UDim.new(0, 6)
    abilityLabel = Instance.new("TextLabel")
    abilityLabel.Size = UDim2.new(1, -10, 0, 18)
    abilityLabel.Position = UDim2.new(0, 5, 0, 2)
    abilityLabel.BackgroundTransparency = 1
    abilityLabel.Text = "Habilidad: Detectando..."
    abilityLabel.Font = Enum.Font.GothamBold
    abilityLabel.TextSize = 10
    abilityLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    abilityLabel.TextXAlignment = Enum.TextXAlignment.Left
    abilityLabel.Parent = infoHolder
    cdLabel = Instance.new("TextLabel")
    cdLabel.Size = UDim2.new(1, -10, 0, 18)
    cdLabel.Position = UDim2.new(0, 5, 0, 20)
    cdLabel.BackgroundTransparency = 1
    cdLabel.Text = "Estado: ..."
    cdLabel.Font = Enum.Font.GothamBold
    cdLabel.TextSize = 10
    cdLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    cdLabel.TextXAlignment = Enum.TextXAlignment.Left
    cdLabel.Parent = infoHolder
    targetLabel = Instance.new("TextLabel")
    targetLabel.Size = UDim2.new(1, -10, 0, 18)
    targetLabel.Position = UDim2.new(0, 5, 0, 38)
    targetLabel.BackgroundTransparency = 1
    targetLabel.Text = "Objetivo: Ninguno"
    targetLabel.Font = Enum.Font.GothamBold
    targetLabel.TextSize = 10
    targetLabel.TextColor3 = Color3.fromRGB(0, 235, 165)
    targetLabel.TextXAlignment = Enum.TextXAlignment.Left
    targetLabel.Parent = infoHolder
    bodyAjustes = Instance.new("Frame")
    bodyAjustes.Position = UDim2.new(0, 0, 0, 66)
    bodyAjustes.Size = UDim2.new(1, 0, 1, -66)
    bodyAjustes.BackgroundTransparency = 1
    bodyAjustes.Visible = (getgenv().SpammerTab == "AJUSTES")
    bodyAjustes.Parent = innerCard
    friendBtn = Instance.new("TextButton")
    friendBtn.Position = UDim2.new(0, 12, 0, 6)
    friendBtn.Size = UDim2.new(1, -24, 0, 28)
    friendBtn.BackgroundColor3 = Color3.fromRGB(22, 24, 34)
    friendBtn.Text = "AMIGOS: EXCLUIDOS"
    friendBtn.Font = Enum.Font.GothamBold
    friendBtn.TextSize = 10
    friendBtn.AutoButtonColor = false
    friendBtn.Parent = bodyAjustes
    Instance.new("UICorner", friendBtn).CornerRadius = UDim.new(0, 6)
    friendOrbit = attachOrbitLine(friendBtn, THEMES.SEARCH.seq, 1.35, 180)
    friendTextGrad = attachTextGradient(friendBtn, THEMES.SEARCH.seq, 0.7)
    friendBar = Instance.new("Frame")
    friendBar.AnchorPoint = Vector2.new(0.5, 1)
    friendBar.Position = UDim2.new(0.5, 0, 1, -2)
    friendBar.Size = UDim2.new(0.65, 0, 0, 2)
    friendBar.BackgroundColor3 = THEMES.TEST_ON.main
    friendBar.BorderSizePixel = 0
    friendBar.Parent = friendBtn
    Instance.new("UICorner", friendBar).CornerRadius = UDim.new(1, 0)
    friendBtn.MouseButton1Click:Connect(function()
        getgenv().SpammerExcludeFriends = not getgenv().SpammerExcludeFriends
        refreshVisualState()
        triggerActionPulse(getgenv().SpammerExcludeFriends and THEMES.TEST_ON.main or THEMES.SEARCH.main)
    end)
    bodyExcluir = Instance.new("Frame")
    bodyExcluir.Position = UDim2.new(0, 0, 0, 66)
    bodyExcluir.Size = UDim2.new(1, 0, 1, -66)
    bodyExcluir.BackgroundTransparency = 1
    bodyExcluir.Visible = (getgenv().SpammerTab == "EXCLUIR")
    bodyExcluir.Parent = innerCard
    local exclScroll = Instance.new("ScrollingFrame")
    exclScroll.Position = UDim2.new(0, 12, 0, 6)
    exclScroll.Size = UDim2.new(1, -24, 1, -50)
    exclScroll.BackgroundTransparency = 1
    exclScroll.BorderSizePixel = 0
    exclScroll.ScrollBarThickness = 4
    exclScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    exclScroll.Parent = bodyExcluir
    local exclLayout = Instance.new("UIListLayout")
    exclLayout.SortOrder = Enum.SortOrder.LayoutOrder
    exclLayout.Padding = UDim.new(0, 4)
    exclLayout.Parent = exclScroll
    local function refreshExcludeList()
        for _, c in ipairs(exclScroll:GetChildren()) do if c:IsA("TextButton") or c:IsA("Frame") then c:Destroy() end end
        for i, name in ipairs(getgenv().SpammerExcludeList) do
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, 0, 0, 26)
            row.BackgroundColor3 = Color3.fromRGB(22, 24, 34)
            row.BorderSizePixel = 0
            row.Parent = exclScroll
            Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)
            local lbl = Instance.new("TextLabel")
            lbl.Position = UDim2.new(0, 8, 0, 0)
            lbl.Size = UDim2.new(1, -50, 1, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = name
            lbl.Font = Enum.Font.GothamBold
            lbl.TextSize = 10
            lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.Parent = row
            local delBtn = Instance.new("TextButton")
            delBtn.Position = UDim2.new(1, -38, 0.5, -9)
            delBtn.Size = UDim2.new(0, 30, 0, 18)
            delBtn.BackgroundColor3 = Color3.fromRGB(160, 30, 50)
            delBtn.Text = "X"
            delBtn.Font = Enum.Font.GothamBold
            delBtn.TextSize = 10
            delBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            delBtn.AutoButtonColor = false
            delBtn.Parent = row
            Instance.new("UICorner", delBtn).CornerRadius = UDim.new(0, 5)
            delBtn.MouseButton1Click:Connect(function()
                table.remove(getgenv().SpammerExcludeList, i)
                refreshExcludeList()
                refreshVisualState()
            end)
        end
        exclScroll.CanvasSize = UDim2.new(0, 0, 0, exclLayout.AbsoluteContentSize.Y + 10)
    end
    local excludeInput = Instance.new("TextBox")
    excludeInput.Position = UDim2.new(0, 12, 1, -38)
    excludeInput.Size = UDim2.new(0.65, -6, 0, 26)
    excludeInput.BackgroundColor3 = Color3.fromRGB(18, 20, 30)
    excludeInput.PlaceholderText = "Nombre exacto del jugador..."
    excludeInput.Text = ""
    excludeInput.Font = Enum.Font.Code
    excludeInput.TextSize = 11
    excludeInput.TextColor3 = Color3.fromRGB(255, 255, 255)
    excludeInput.PlaceholderColor3 = Color3.fromRGB(120, 130, 150)
    excludeInput.ClearTextOnFocus = false
    excludeInput.Parent = bodyExcluir
    Instance.new("UICorner", excludeInput).CornerRadius = UDim.new(0, 6)
    local addExcludeBtn = Instance.new("TextButton")
    addExcludeBtn.Position = UDim2.new(0.65, 0, 1, -38)
    addExcludeBtn.Size = UDim2.new(0.35, -12, 0, 26)
    addExcludeBtn.BackgroundColor3 = Color3.fromRGB(0, 155, 100)
    addExcludeBtn.Text = "+ AGREGAR"
    addExcludeBtn.Font = Enum.Font.GothamBold
    addExcludeBtn.TextSize = 9
    addExcludeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    addExcludeBtn.AutoButtonColor = false
    addExcludeBtn.Parent = bodyExcluir
    Instance.new("UICorner", addExcludeBtn).CornerRadius = UDim.new(0, 6)
    addExcludeBtn.MouseButton1Click:Connect(function()
        if excludeInput.Text ~= "" then
            table.insert(getgenv().SpammerExcludeList, excludeInput.Text)
            excludeInput.Text = ""
            refreshExcludeList()
            refreshVisualState()
        end
    end)
    refreshExcludeList()
    btnMin.MouseButton1Click:Connect(function()
        getgenv().SpammerMinimized = not getgenv().SpammerMinimized
        if getgenv().SpammerMinimized then
            btnMin.Text = "+"
            bodySpammer.Visible = false
            bodyAjustes.Visible = false
            bodyExcluir.Visible = false
            tabHolder.Visible = false
            headerBottomFill.Visible = false
            headerDivider.Visible = false
            tweenObj(main, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.new(0, 360, 0, 32)})
        else
            btnMin.Text = "-"
            headerBottomFill.Visible = true
            headerDivider.Visible = true
            tabHolder.Visible = true
            tweenObj(main, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 360, 0, 430)})
            task.delay(0.08, function() if not getgenv().SpammerMinimized then refreshVisualState() end end)
        end
    end)
    btnX.MouseButton1Click:Connect(function()
        getgenv().SpammerClosed = true
        if getgenv().SpammerRenderConn then getgenv().SpammerRenderConn:Disconnect() end
        if getgenv().SpammerInputConn then getgenv().SpammerInputConn:Disconnect() end
        if getgenv().SpammerLoopThread then task.cancel(getgenv().SpammerLoopThread) end
        if getgenv().SpammerDotConn then getgenv().SpammerDotConn:Disconnect() end
        if getgenv().SpammerWheelCacheConn then getgenv().SpammerWheelCacheConn:Disconnect() end
        if getgenv().SpammerWheelCacheConn2 then getgenv().SpammerWheelCacheConn2:Disconnect() end
        if getgenv().SpammerWheelCacheConn3 then getgenv().SpammerWheelCacheConn3:Disconnect() end
        if getgenv().SpammerWheelCacheConn4 then getgenv().SpammerWheelCacheConn4:Disconnect() end
        gui:Destroy()
    end)
    getgenv().SpammerInputConn = UIS.InputBegan:Connect(function(i, gameProcessed)
        if gameProcessed then return end
        if i.KeyCode == Enum.KeyCode.G then
            getgenv().SpammerEnabled = not getgenv().SpammerEnabled
            refreshVisualState()
            triggerActionPulse()
        end
    end)
    refreshVisualState()
    return gui
end

local function createCenterCrosshair()
    local dotGui = Instance.new("ScreenGui")
    dotGui.Name = "BillierxzSpammerCrosshair"
    dotGui.ResetOnSpawn = false
    dotGui.IgnoreGuiInset = true 
    dotGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    dotGui.Parent = getParent()
    local container = Instance.new("Frame")
    container.AnchorPoint = Vector2.new(0.5, 0.5)
    container.Position = UDim2.new(0.5, 0, 0.5, 0)
    container.Size = UDim2.new(0, 20, 0, 20)
    container.BackgroundTransparency = 1
    container.Parent = dotGui
    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 6, 0, 6)
    dot.Position = UDim2.new(0.5, -3, 0.5, -3)
    dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    dot.BorderSizePixel = 0
    dot.Parent = container
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
    local hLine = Instance.new("Frame")
    hLine.Size = UDim2.new(1, 0, 0, 2)
    hLine.Position = UDim2.new(0, 0, 0.5, -1)
    hLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    hLine.BackgroundTransparency = 0.3
    hLine.BorderSizePixel = 0
    hLine.Parent = container
    local vLine = Instance.new("Frame")
    vLine.Size = UDim2.new(0, 2, 1, 0)
    vLine.Position = UDim2.new(0.5, -1, 0, 0)
    vLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    vLine.BackgroundTransparency = 0.3
    vLine.BorderSizePixel = 0
    vLine.Parent = container
    getgenv().SpammerDotConn = RunService.RenderStepped:Connect(function()
        if getgenv().SpammerClosed then
            if dotGui then dotGui:Destroy() end
            return
        end
        if getgenv().SpammerShowCrosshair then
            container.Visible = true
            if getgenv().SpammerEnabled and currentTargetName ~= "Ninguno" then
                dot.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
                hLine.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
                vLine.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
            else
                dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                hLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                vLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            end
        else
            container.Visible = false
        end
    end)
end

createGui()
createCenterCrosshair()

getgenv().SpammerRenderConn = RunService.RenderStepped:Connect(function(dt)
    if getgenv().SpammerClosed then return end
    updateAbilityCache()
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
    if abilityLabel and abilityLabel.Parent then
        abilityLabel.Text = "Habilidad: " .. currentAbilityName
        if currentAbilityReady then
            cdLabel.Text = "Estado: [LISTA]"
            cdLabel.TextColor3 = Color3.fromRGB(0, 255, 170)
        else
            cdLabel.Text = "Estado: [EN COOLDOWN]"
            cdLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
        end
        targetLabel.Text = "Objetivo: " .. currentTargetName
        if currentTargetName ~= "Ninguno" then
            targetLabel.TextColor3 = Color3.fromRGB(0, 255, 170)
        else
            targetLabel.TextColor3 = Color3.fromRGB(150, 150, 170)
        end
    end
end)

getgenv().SpammerLoopThread = task.spawn(spamLoop)
