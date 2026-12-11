-- V5.1 ABILITY SPAMMER - by billierxz - LECTURA ULTRA RAPIDA
-- BASE: V5.0 EXACTO. GUI IGUAL, AMIGOS IGUAL, MOUSE IGUAL, FIRE IGUAL, RAFAGA x2 IGUAL.
-- FIX VELOCIDAD:
-- Antes: lectura en el mismo loop del spam (0.15s) + GetDescendants() cada vez = se saltaba cambios rapidos.
-- Ahora: Lector rapido aparte a 0.01s + evento instantaneo GetPropertyChangedSignal + nodos en cache.
-- Sin hab: Ability CENTRO / Border = 99888483766902
-- Con hab: Ability CENTRO / Icon = 110230816755145 (ejemplo, cada hab tiene su ID)
-- Wheel.Ability.Text = UNEQUIP cuando Wheel cerrado, por eso se lee por IMAGEN + se aprende ID -> nombre cuando Wheel abierto.

getgenv().SpammerVersion = "V5.1"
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
getgenv().SpammerSpeed = getgenv().SpammerSpeed or 85
getgenv().SpammerSpeedDelay = getgenv().SpammerSpeedDelay or 0.15
getgenv().SpammerTargetMode = getgenv().SpammerTargetMode or "CENTRO"
getgenv().SpammerMassiveRange = 12

local cachedSelectedName = "Ninguna Equipada"
local lastValidAbilityName = "Ninguna Equipada"
local cachedSelectedIcon = ""
local cachedSelectedIconId = ""
local lastCenterIconId = ""
local lastChangeText = ""
local currentSelectedName = "Ninguna Equipada"
local currentEquippedName = "Ninguna Equipada"
local currentAbilityReady = false
local currentTargetName = "Ninguno"
local currentCDText = ""
local lastMousePos = Vector2.new(0,0)
local friendsCache = {}
local friendsCacheTime = 0
local friendsCacheLoaded = false
getgenv().SpammerIconMap = getgenv().SpammerIconMap or {}
local iconToName = getgenv().SpammerIconMap
local NO_ABILITY_IDS = {["99888483766902"] = true, ["134756152464846"] = true, [""] = true}

-- V5.1: CACHE RAPIDO - no volver a buscar nodos cada tick
local fastCache = {
    gui = nil, wheel = nil, wheelAbility = nil, wheelCooldown = nil,
    abilityFrame = nil, iconNode = nil, borderNode = nil, centerCDNode = nil,
    lastRawName = "", lastIconId = "", lastCD = "",
    ready = true, cdTxt = "",
}
local fastReaderStarted = false

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")

if getgenv().SpammerRenderConn then getgenv().SpammerRenderConn:Disconnect() end
if getgenv().SpammerInputConn then getgenv().SpammerInputConn:Disconnect() end
if getgenv().SpammerLoopThread then task.cancel(getgenv().SpammerLoopThread) end
if getgenv().SpammerDotConn then getgenv().SpammerDotConn:Disconnect() end
if getgenv().SpammerFastThread then task.cancel(getgenv().SpammerFastThread) end
if getgenv().SpammerFastConn then getgenv().SpammerFastConn:Disconnect() end

local function getParent() local s,h = pcall(function() return gethui() end) if s and h then return h end return LocalPlayer:WaitForChild("PlayerGui") end
local function tweenObj(o,i,p) local t=TweenService:Create(o,i,p) t:Play() return t end
local rotatingGradients={} local shimmerGradients={} local pulseBoost=0

local function attachOrbitLine(parentObj,colorSeq,thickness,baseSpeed)
    local stroke=Instance.new("UIStroke") stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border stroke.LineJoinMode=Enum.LineJoinMode.Round stroke.Color=Color3.fromRGB(255,255,255) stroke.Thickness=thickness or 1.6 stroke.Parent=parentObj
    local grad=Instance.new("UIGradient") grad.Color=colorSeq grad.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.22,0.15),NumberSequenceKeypoint.new(0.45,0.88),NumberSequenceKeypoint.new(0.55,0.88),NumberSequenceKeypoint.new(0.78,0.15),NumberSequenceKeypoint.new(1,0)}) grad.Rotation=math.random(0,360) grad.Parent=stroke
    local e={stroke=stroke,grad=grad,speed=baseSpeed or 140} table.insert(rotatingGradients,e) return e
end
local function attachTextGradient(textObj,colorSeq,speed)
    textObj.TextColor3=Color3.fromRGB(255,255,255) local grad=Instance.new("UIGradient") grad.Color=colorSeq grad.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.22,0.15),NumberSequenceKeypoint.new(0.45,0.88),NumberSequenceKeypoint.new(0.55,0.88),NumberSequenceKeypoint.new(0.78,0.15),NumberSequenceKeypoint.new(1,0)}) grad.Color=colorSeq grad.Offset=Vector2.new(-1,0) grad.Parent=textObj
    local e={grad=grad,speed=speed or 0.75,phase=math.random()*math.pi*2} table.insert(shimmerGradients,e) return e
end

local THEMES={
    ON={main=Color3.fromRGB(0,235,165),sec=Color3.fromRGB(0,155,255),bg=Color3.fromRGB(16,48,42),seq=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(0,255,180)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(0,170,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(0,255,180))})},
    OFF={main=Color3.fromRGB(255,65,95),sec=Color3.fromRGB(145,45,255),bg=Color3.fromRGB(48,18,28),seq=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,65,95)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(150,50,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,65,95))})},
    TEST_ON={main=Color3.fromRGB(255,195,45),sec=Color3.fromRGB(255,85,170),bg=Color3.fromRGB(52,36,18),seq=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,215,65)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(255,75,175)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,215,65))})},
    SEARCH={main=Color3.fromRGB(120,185,255),sec=Color3.fromRGB(190,110,255),bg=Color3.fromRGB(22,24,34),seq=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(110,190,255)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(205,115,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(110,190,255))})},
    MOUSE={main=Color3.fromRGB(255,165,0),sec=Color3.fromRGB(255,85,170),bg=Color3.fromRGB(52,36,18),seq=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,180,0)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(255,85,170)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,180,0))})}
}

local function speedToDelay(speedVal) return 1.0 - (math.clamp(speedVal, 0, 100) / 100) * (1.0 - 0.01) end
getgenv().SpammerSpeedDelay = speedToDelay(getgenv().SpammerSpeed)

local function refreshFriendsCache(force)
    if not getgenv().SpammerExcludeFriends then return end
    local now = tick()
    if not force and friendsCacheLoaded and (now - friendsCacheTime) < 30 then return end
    local ok, pages = pcall(function() return Players:GetFriendsAsync(LocalPlayer.UserId) end)
    if not ok or not pages then return end
    local newCache = {}
    local ok2 = pcall(function()
        while true do
            for _, item in ipairs(pages:GetCurrentPage()) do
                if item.Id then newCache[item.Id] = true end
                if item.Username then newCache[item.Username:lower()] = true end
            end
            if pages.IsFinished then break end
            pages:AdvanceToNextPageAsync()
        end
    end)
    if ok2 then friendsCache = newCache friendsCacheTime = now friendsCacheLoaded = true end
end
local function isPlayerFriend(player)
    if not getgenv().SpammerExcludeFriends then return false end
    if not player then return false end
    refreshFriendsCache(false)
    if friendsCache[player.UserId] then return true end
    if player.Name and friendsCache[player.Name:lower()] then return true end
    if player.DisplayName and friendsCache[player.DisplayName:lower()] then return true end
    local success, isFriend = pcall(function() return LocalPlayer:IsFriendsWith(player.UserId) end)
    if success and isFriend then friendsCache[player.UserId] = true return true end
    return false
end
local function isNameFriend(name)
    if not getgenv().SpammerExcludeFriends then return false end
    if not name or name == "" then return false end
    refreshFriendsCache(false)
    if friendsCache[name:lower()] then return true end
    local pl = Players:FindFirstChild(name)
    if pl then return isPlayerFriend(pl) end
    return false
end
local function isExcluded(player)
    if isPlayerFriend(player) then return true end
    for _, name in ipairs(getgenv().SpammerExcludeList) do if player.Name:lower() == name:lower() or player.DisplayName:lower() == name:lower() then return true end end return false
end
local function isExcludedByName(name)
    if not name or name == "" then return false end
    for _, n in ipairs(getgenv().SpammerExcludeList) do if name:lower() == n:lower() then return true end end
    if getgenv().SpammerExcludeFriends then
        if isNameFriend(name) then return true end
        local pl = Players:FindFirstChild(name)
        if pl and isPlayerFriend(pl) then return true end
    end
    return false
end
local function isInvisible(player)
    if not getgenv().SpammerSkipInvis then return false end
    local char = player.Character if not char then return true end
    for _, part in ipairs(char:GetDescendants()) do if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and part.Transparency < 0.9 then return false end end return true
end
local function isValidAbilityName(name)
    if not name or name == "" or name == "UNEQUIP" or name == "Ninguna Equipada" or name == "Detectando..." then return false end
    local t = name:gsub("%s+", "")
    if t == "" or t:match("^[%d%.%s]+$") or t:match("^%d+[sS]$") or (#t == 1 and t:match("%d")) or not t:match("%a") then return false end
    return true
end
local MASSIVE_KEYWORDS = {"incendia", "ignis", "inferno", "meteor", "explosion", "nova", "tempest", "storm", "rain", "bomb", "area", "eruption", "volcano", "flame", "fuego"}
local function isMassiveAbility(abilityName)
    if not abilityName then return false end local low = abilityName:lower()
    for _, kw in ipairs(MASSIVE_KEYWORDS) do if low:find(kw, 1, true) then return true end end return false
end
local function parseCDText(raw)
    if not raw or raw == "" then return 0, "" end
    local clean = raw:gsub("<[^>]+>", ""):gsub("%s+", "")
    if clean == "" then return 0, "" end
    if tonumber(clean) then return tonumber(clean), clean end
    local n2 = clean:match("(%d+%.?%d*)")
    if n2 then return tonumber(n2), n2 end return 0, clean
end
local function isCDReady(rawCD, cdNum)
    if not getgenv().SpammerRespectCD then return true end
    if not rawCD or rawCD == "" then return true end
    local clean = tostring(rawCD):gsub("<[^>]+>", ""):gsub("%s+", ""):lower()
    if clean == "" then return true end
    if clean:find("ready") or clean:find("listo") or clean:find("unequip") then return true end
    if not clean:match("%d") then return true end
    if cdNum and cdNum > 10 then return true end
    return (cdNum or 0) < 0.05
end
local function getAssetId(url)
    if not url or url == "" then return "" end
    local id = url:match("(%d+)$")
    if id then return id end
    return url
end
local function getGui() return LocalPlayer.PlayerGui:FindFirstChild("Interface") end
local function safeText(o)
    local ok, t = pcall(function() return o.Text end)
    if ok and t then return tostring(t) end
    return ""
end

-- ========== V5.1 CACHE DE NODOS - SOLO SE BUSCA UNA VEZ ==========
local function refreshFastCache()
    local gui = getGui()
    if not gui then return end
    if fastCache.gui ~= gui then fastCache.gui = gui fastCache.wheel = nil fastCache.abilityFrame = nil end
    if not fastCache.wheel or not fastCache.wheel.Parent then
        fastCache.wheel = gui:FindFirstChild("Wheel")
        if fastCache.wheel then
            fastCache.wheelAbility = fastCache.wheel:FindFirstChild("Ability")
            fastCache.wheelCooldown = fastCache.wheel:FindFirstChild("Cooldown")
        end
    end
    if not fastCache.abilityFrame or not fastCache.abilityFrame.Parent then
        fastCache.abilityFrame = gui:FindFirstChild("Ability")
        if fastCache.abilityFrame then
            -- Buscar Icon / Border UNA sola vez, no cada tick
            fastCache.iconNode = nil
            fastCache.borderNode = nil
            fastCache.centerCDNode = nil
            for _, d in ipairs(fastCache.abilityFrame:GetDescendants()) do
                if d:IsA("ImageLabel") and d.Name == "Icon" and not fastCache.iconNode then fastCache.iconNode = d end
                if d:IsA("ImageLabel") and d.Name == "Border" and not fastCache.borderNode then fastCache.borderNode = d end
                if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Name == "Cooldown" and not fastCache.centerCDNode then fastCache.centerCDNode = d end
            end
            -- Si Icon no existe, usar ImageLabel principal
            if not fastCache.iconNode then
                local mainImg = fastCache.abilityFrame:FindFirstChild("ImageLabel")
                if mainImg and mainImg:IsA("ImageLabel") then fastCache.iconNode = mainImg end
            end
        end
    end
    -- Si Icon se destruyo y se recreo, rebuscar solo si Parent es nil
    if fastCache.iconNode and not fastCache.iconNode.Parent then fastCache.iconNode = nil fastCache.abilityFrame = nil end
    if fastCache.borderNode and not fastCache.borderNode.Parent then fastCache.borderNode = nil end
end

local function getFastCenterIconId()
    local iconId = ""
    local borderId = ""
    if fastCache.iconNode and fastCache.iconNode.Parent then
        local ok, img = pcall(function() return fastCache.iconNode.Image end)
        if ok and img then iconId = getAssetId(img) end
    end
    if fastCache.borderNode and fastCache.borderNode.Parent then
        local ok, img = pcall(function() return fastCache.borderNode.Image end)
        if ok and img then borderId = getAssetId(img) end
    end
    if iconId == "" or iconId == "134756152464846" then
        if borderId ~= "" then return borderId, iconId end
    end
    return iconId, borderId
end
local function isWheelOpenFast()
    if not fastCache.wheel or not fastCache.wheel.Parent then return false end
    if fastCache.wheel.Visible == false then return false end
    if fastCache.wheel.AbsoluteSize.X < 5 then return false end
    return true
end

-- ========== V5.1 LECTOR RAPIDO - CORRE APARTE, NO ESPERA AL SPAM ==========
local function processFastRead()
    refreshFastCache()
    local rawName = ""
    if fastCache.wheelAbility and fastCache.wheelAbility.Parent then rawName = safeText(fastCache.wheelAbility) end
    local rawCD = ""
    if fastCache.wheelCooldown and fastCache.wheelCooldown.Parent then rawCD = safeText(fastCache.wheelCooldown) end
    local centerIconId = getFastCenterIconId()
    local cdNum, cdTxt = parseCDText(rawCD)
    if (cdNum == 0 and rawCD == "") and fastCache.centerCDNode and fastCache.centerCDNode.Parent then
        local ctxt = safeText(fastCache.centerCDNode)
        if ctxt ~= "" then local n2, t2 = parseCDText(ctxt) cdNum, cdTxt = n2, t2 end
    end
    local effectiveCDText = rawCD ~= "" and rawCD or cdTxt
    local ready = isCDReady(effectiveCDText, cdNum)
    fastCache.lastRawName = rawName
    fastCache.lastIconId = centerIconId
    fastCache.lastCD = effectiveCDText
    fastCache.ready = ready
    fastCache.cdTxt = cdTxt

    -- 1. Texto valido = hab real, aprender al instante ID -> nombre
    if isValidAbilityName(rawName) then
        if centerIconId ~= "" and not NO_ABILITY_IDS[centerIconId] then
            iconToName[centerIconId] = rawName
        end
        if rawName ~= cachedSelectedName then
            lastChangeText = "CAMBIO: " .. rawName .. " | IconID=" .. centerIconId .. " | CD='" .. rawCD .. "'"
        end
        cachedSelectedName = rawName
        lastValidAbilityName = rawName
        cachedSelectedIconId = centerIconId
        return
    end
    -- 2. Texto UNEQUIP / "" -> confiar en IMAGEN
    if centerIconId ~= "" and iconToName[centerIconId] then
        local mapped = iconToName[centerIconId]
        if isValidAbilityName(mapped) then
            cachedSelectedName = mapped
            lastValidAbilityName = mapped
            cachedSelectedIconId = centerIconId
            return
        end
    end
    if centerIconId ~= "" and NO_ABILITY_IDS[centerIconId] then
        cachedSelectedName = "UNEQUIP"
        cachedSelectedIconId = centerIconId
        return
    end
    -- 3. Imagen nueva no aprendida todavia, mantener ultima buena, no borrarla
    if isValidAbilityName(lastValidAbilityName) then
        cachedSelectedName = lastValidAbilityName
        return
    end
    cachedSelectedName = "UNEQUIP"
end

local function startFastReader()
    if fastReaderStarted then return end
    fastReaderStarted = true
    refreshFastCache()
    -- Evento instantaneo: en cuanto cambia el texto, procesar sin esperar
    if fastCache.wheelAbility then
        pcall(function()
            fastCache.wheelAbility:GetPropertyChangedSignal("Text"):Connect(function()
                if not getgenv().SpammerClosed then processFastRead() end
            end)
        end)
    end
    if fastCache.iconNode then
        pcall(function()
            fastCache.iconNode:GetPropertyChangedSignal("Image"):Connect(function()
                if not getgenv().SpammerClosed then processFastRead() end
            end)
        end)
    end
    if fastCache.borderNode then
        pcall(function()
            fastCache.borderNode:GetPropertyChangedSignal("Image"):Connect(function()
                if not getgenv().SpammerClosed then processFastRead() end
            end)
        end)
    end
    -- Poll rapido 0.01s como respaldo, por si el evento no dispara en movil
    getgenv().SpammerFastThread = task.spawn(function()
        while not getgenv().SpammerClosed do
            local ok, err = pcall(processFastRead)
            -- Si los nodos se recrearon (respawn / rejoin), reconectar eventos
            if fastCache.wheelAbility and not fastCache._eventHooked then
                fastCache._eventHooked = true
                pcall(function()
                    fastCache.wheelAbility:GetPropertyChangedSignal("Text"):Connect(function()
                        if not getgenv().SpammerClosed then processFastRead() end
                    end)
                end)
            end
            task.wait(0.01)
        end
    end)
    -- Tambien en cada frame, por si cambias en medio de frame
    getgenv().SpammerFastConn = RunService.RenderStepped:Connect(function()
        if getgenv().SpammerClosed then return end
        pcall(processFastRead)
    end)
end

-- getAbilityData ahora solo devuelve lo ya leido rapido, no busca nada pesado
local function getAbilityData()
    return cachedSelectedName, cachedSelectedName, fastCache.ready, fastCache.cdTxt or "", lastChangeText
end

local function getWheelNodes()
    local gui = getGui()
    local wheel = gui and gui:FindFirstChild("Wheel")
    if not wheel then return nil, nil, nil end
    return wheel, wheel:FindFirstChild("Ability"), wheel:FindFirstChild("Cooldown")
end
local function getNPCs()
    local res = {}
    if workspace:FindFirstChild("Game") and workspace.Game:FindFirstChild("Characters") then for _, obj in ipairs(workspace.Game.Characters:GetChildren()) do table.insert(res, obj) end end
    if workspace:FindFirstChild("Live") then for _, obj in ipairs(workspace.Live:GetChildren()) do table.insert(res, obj) end end
    if workspace:FindFirstChild("Mobs") then for _, obj in ipairs(workspace.Mobs:GetChildren()) do table.insert(res, obj) end end
    if #res == 0 then for _, obj in ipairs(workspace:GetChildren()) do if obj:FindFirstChildOfClass("Humanoid") and obj ~= LocalPlayer.Character then table.insert(res, obj) end end end
    return res
end
local function getCharactersFolder()
    if workspace:FindFirstChild("Game") and workspace.Game:FindFirstChild("Characters") then return workspace.Game.Characters end
    return nil
end
local function resolveCharactersModel(charOrName)
    local folder = getCharactersFolder()
    if not folder then return nil end
    if typeof(charOrName) == "string" then return folder:FindFirstChild(charOrName) end
    if typeof(charOrName) == "Instance" then
        if charOrName.Parent == folder then return charOrName end
        local byName = folder:FindFirstChild(charOrName.Name)
        if byName then return byName end
        return charOrName
    end
    return nil
end
local function isTargetAlive(charModel)
    if not charModel then return false end
    if not charModel.Parent then return false end
    local hum = charModel:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return false end
    if not charModel:FindFirstChild("HumanoidRootPart") then return false end
    return true
end
local function fireAbility(targetCharacter, abilityName, targetCFrame)
    if not abilityName or abilityName == "Ninguna Equipada" or abilityName == "Detectando..." or abilityName == "UNEQUIP" then return end
    if not isValidAbilityName(abilityName) then return end
    local network = ReplicatedStorage:FindFirstChild("Network")
    if not network or not network:FindFirstChild("AbilityTrigger") then return end
    local targetModel = resolveCharactersModel(targetCharacter)
    if not targetModel then return end
    if isExcludedByName(targetModel.Name) then return end
    if not isTargetAlive(targetModel) then return end
    network.AbilityTrigger:FireServer(abilityName, targetModel)
end
local function burstFire(charModel, abilityName)
    if not charModel or not abilityName then return end
    local firstModel = resolveCharactersModel(charModel)
    if not firstModel then return end
    local firstName = firstModel.Name
    task.spawn(function()
        fireAbility(firstModel, abilityName, nil)
        task.wait(0.03)
        local secondModel = resolveCharactersModel(firstName)
        if secondModel and isTargetAlive(secondModel) and not isExcludedByName(secondModel.Name) then fireAbility(secondModel, abilityName, nil) end
    end)
end
local function getTargetAtMouseExact()
    local mouse = LocalPlayer:GetMouse()
    if not mouse then return nil, nil end
    local targetPart = mouse.Target
    if not targetPart then return nil, nil end
    local charsFolder = getCharactersFolder()
    if not charsFolder then return nil, nil end
    local model = targetPart
    for _ = 1, 10 do if not model then break end if model.Parent == charsFolder then break end model = model.Parent end
    if not model or model.Parent ~= charsFolder then return nil, nil end
    if model.Name == LocalPlayer.Name then return nil, nil end
    if isExcludedByName(model.Name) then return nil, nil end
    local pl = Players:FindFirstChild(model.Name)
    if pl and isInvisible(pl) then return nil, nil end
    if pl then return pl, model end
    if model:FindFirstChildOfClass("Humanoid") then return {Name = model.Name}, model end
    return nil, nil
end
local function getTargetFromPoint(screenPoint, radius)
    local camera = workspace.CurrentCamera
    local nearestTarget, nearestCharacter = nil, nil
    local shortestDistance = math.huge
    local charsFolder = getCharactersFolder()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            if not isExcluded(player) and not isInvisible(player) then
                local screenPos, onScreen = camera:WorldToViewportPoint(player.Character.HumanoidRootPart.Position)
                if onScreen then local distance = (Vector2.new(screenPos.X, screenPos.Y) - screenPoint).Magnitude if distance < radius and distance < shortestDistance then shortestDistance = distance nearestTarget = player if charsFolder and charsFolder:FindFirstChild(player.Name) then nearestCharacter = charsFolder:FindFirstChild(player.Name) else nearestCharacter = player.Character end end end
            end
        end
    end
    local npcs = getNPCs()
    for _, npc in ipairs(npcs) do
        if npc ~= LocalPlayer.Character and npc:FindFirstChild("HumanoidRootPart") and npc:FindFirstChildOfClass("Humanoid") then
            if not isExcludedByName(npc.Name) then
                local screenPos, onScreen = camera:WorldToViewportPoint(npc.HumanoidRootPart.Position)
                if onScreen then local distance = (Vector2.new(screenPos.X, screenPos.Y) - screenPoint).Magnitude if distance < radius and distance < shortestDistance then shortestDistance = distance nearestTarget = {Name = npc.Name} if charsFolder and charsFolder:FindFirstChild(npc.Name) then nearestCharacter = charsFolder:FindFirstChild(npc.Name) else nearestCharacter = npc end end end
            end
        end
    end
    return nearestTarget, nearestCharacter
end
local function getTargetAtCenter() return getTargetFromPoint(Vector2.new(workspace.CurrentCamera.ViewportSize.X / 2, workspace.CurrentCamera.ViewportSize.Y / 2), 150) end
local function getTargetAtMouse() return getTargetAtMouseExact() end
local function getCurrentTarget() if getgenv().SpammerTargetMode == "MOUSE" then return getTargetAtMouse() else return getTargetAtCenter() end end
local function getMassiveCFrame(targetChar)
    if targetChar and targetChar:FindFirstChild("HumanoidRootPart") then return CFrame.new(targetChar.HumanoidRootPart.Position.X, 1.23913, targetChar.HumanoidRootPart.Position.Z) end
    local mouse = LocalPlayer:GetMouse() if mouse and mouse.Hit then return CFrame.new(mouse.Hit.Position.X, 1.23913, mouse.Hit.Position.Z) end
    local myChar = LocalPlayer.Character if myChar and myChar:FindFirstChild("HumanoidRootPart") then return CFrame.new(myChar.HumanoidRootPart.Position.X, 1.23913, myChar.HumanoidRootPart.Position.Z) end return nil
end
local function spamLoop()
    while true do
        task.wait(getgenv().SpammerSpeedDelay)
        if getgenv().SpammerClosed then break end
        refreshFriendsCache(false)
        local selectedName, equippedName, isReady, cdTxt, changeTxt = getAbilityData()
        currentSelectedName = selectedName
        currentEquippedName = equippedName
        currentAbilityReady = isReady
        currentCDText = cdTxt or ""
        if changeTxt and changeTxt ~= "" then getgenv().SpammerLastChange = changeTxt end
        if getgenv().SpammerEnabled then
            if selectedName == "Ninguna Equipada" or selectedName == "UNEQUIP" then currentTargetName = "Ninguno"
            elseif selectedName == equippedName then
                local target, char = getCurrentTarget()
                if isMassiveAbility(equippedName) then
                    if currentAbilityReady or not getgenv().SpammerRespectCD then
                        local myChar = LocalPlayer.Character
                        if target and char and myChar and myChar:FindFirstChild("HumanoidRootPart") then
                            if isExcludedByName(char.Name) then currentTargetName = char.Name .. " (Amigo/Excluido)"
                            else local charHRP = char:FindFirstChild("HumanoidRootPart") local dist = charHRP and (myChar.HumanoidRootPart.Position - charHRP.Position).Magnitude or 999 if dist <= getgenv().SpammerMassiveRange then currentTargetName = target.Name burstFire(char, equippedName) else currentTargetName = target.Name .. " (Muy Lejos)" end end
                        else currentTargetName = "Ninguno" end
                    end
                else
                    if target and char then
                        if isExcludedByName(char.Name) then currentTargetName = char.Name .. " (Amigo/Excluido)"
                        else currentTargetName = target.Name if currentAbilityReady or not getgenv().SpammerRespectCD then if getgenv().SpammerRangeCheck then local myChar = LocalPlayer.Character if myChar and myChar:FindFirstChild("HumanoidRootPart") and (myChar.HumanoidRootPart.Position - char.HumanoidRootPart.Position).Magnitude <= 50 then burstFire(char, equippedName) end else burstFire(char, equippedName) end end end
                    else currentTargetName = "Ninguno" end
                end
            end
        else currentTargetName = "Ninguno" end
    end
end

-- GUI IGUAL V5.0
local mainOrbit, accentDot, titleGradEntry, toggleBtn, toggleOrbit, toggleBar, toggleTextGrad, rangeBtn, rangeOrbit, rangeBar, rangeTextGrad, cdBtn, cdOrbit, cdBar, cdTextGrad, invisBtn, invisOrbit, invisBar, invisTextGrad, friendBtn, friendOrbit, friendBar, friendTextGrad, excludeBtn, excludeBar, crosshairBtn, crosshairOrbit, crosshairBar, crosshairTextGrad, modeBtn, modeOrbit, modeBar, modeTextGrad, speedSliderFill, speedSliderKnob, speedLabel
local tabBtns = {}
local bodySpammer, bodyAjustes, bodyExcluir
local targetLabel, abilityLabel, cdLabel
local function triggerActionPulse(cc) pulseBoost=420 local th=getgenv().SpammerEnabled and THEMES.ON or THEMES.OFF local fc=cc or th.main if mainOrbit and mainOrbit.stroke and mainOrbit.stroke.Parent then mainOrbit.stroke.Thickness=2.6 tweenObj(mainOrbit.stroke,TweenInfo.new(0.35,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Thickness=1.8}) end if accentDot and accentDot.Parent then accentDot.BackgroundColor3=Color3.fromRGB(255,255,255) accentDot.Size=UDim2.new(0,10,0,10) tweenObj(accentDot,TweenInfo.new(0.35,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{BackgroundColor3=fc,Size=UDim2.new(0,8,0,8)}) end end
local function refreshVisualState()
    local isOn = getgenv().SpammerEnabled local th = isOn and THEMES.ON or THEMES.OFF if mainOrbit then mainOrbit.grad.Color = th.seq end if accentDot then tweenObj(accentDot, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {BackgroundColor3 = th.main}) end
    for name, btn in pairs(tabBtns) do local active = (getgenv().SpammerTab == name) tweenObj(btn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {BackgroundColor3 = active and Color3.fromRGB(32,36,52) or Color3.fromRGB(18,20,30)}) btn.TextColor3 = active and Color3.fromRGB(255,255,255) or Color3.fromRGB(155,165,190) end
    if bodySpammer then bodySpammer.Visible = (getgenv().SpammerTab == "SPAMMER") and not getgenv().SpammerMinimized end if bodyAjustes then bodyAjustes.Visible = (getgenv().SpammerTab == "AJUSTES") and not getgenv().SpammerMinimized end if bodyExcluir then bodyExcluir.Visible = (getgenv().SpammerTab == "EXCLUIR") and not getgenv().SpammerMinimized end
    if toggleBtn and toggleBar then toggleBar.BackgroundColor3 = th.main toggleBtn.Text = isOn and "SPAMMER: ON" or "SPAMMER: OFF" tweenObj(toggleBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {BackgroundColor3 = th.bg}) end
    if rangeBtn and rangeBar then rangeBtn.Text = getgenv().SpammerRangeCheck and "RANGO: ON" or "RANGO: OFF" rangeBar.BackgroundColor3 = getgenv().SpammerRangeCheck and THEMES.TEST_ON.main or THEMES.SEARCH.main tweenObj(rangeBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {BackgroundColor3 = getgenv().SpammerRangeCheck and THEMES.TEST_ON.bg or Color3.fromRGB(22,24,34)}) end
    if cdBtn and cdBar then cdBtn.Text = getgenv().SpammerRespectCD and "CD: ON" or "CD: OFF" cdBar.BackgroundColor3 = getgenv().SpammerRespectCD and THEMES.TEST_ON.main or THEMES.SEARCH.main tweenObj(cdBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {BackgroundColor3 = getgenv().SpammerRespectCD and THEMES.TEST_ON.bg or Color3.fromRGB(22,24,34)}) end
    if invisBtn and invisBar then invisBtn.Text = getgenv().SpammerSkipInvis and "INVIS: ON" or "INVIS: OFF" invisBar.BackgroundColor3 = getgenv().SpammerSkipInvis and THEMES.TEST_ON.main or THEMES.SEARCH.main tweenObj(invisBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {BackgroundColor3 = getgenv().SpammerSkipInvis and THEMES.TEST_ON.bg or Color3.fromRGB(22,24,34)}) end
    if friendBtn and friendBar then friendBtn.Text = getgenv().SpammerExcludeFriends and "AMIGOS: EXCLUIDOS" or "AMIGOS: INCLUIDOS" friendBar.BackgroundColor3 = getgenv().SpammerExcludeFriends and THEMES.TEST_ON.main or THEMES.SEARCH.main tweenObj(friendBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {BackgroundColor3 = getgenv().SpammerExcludeFriends and THEMES.TEST_ON.bg or Color3.fromRGB(22,24,34)}) end
    if crosshairBtn and crosshairBar then crosshairBtn.Text = getgenv().SpammerShowCrosshair and "PUNTERO: ON" or "PUNTERO: OFF" crosshairBar.BackgroundColor3 = getgenv().SpammerShowCrosshair and THEMES.ON.main or THEMES.SEARCH.main tweenObj(crosshairBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {BackgroundColor3 = getgenv().SpammerShowCrosshair and THEMES.ON.bg or Color3.fromRGB(22,24,34)}) end
    if modeBtn and modeBar then local isMouse = getgenv().SpammerTargetMode == "MOUSE" modeBtn.Text = isMouse and "MODO: MOUSE / DEDO" or "MODO: CENTRO" modeBar.BackgroundColor3 = isMouse and THEMES.MOUSE.main or THEMES.ON.main tweenObj(modeBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {BackgroundColor3 = isMouse and THEMES.MOUSE.bg or THEMES.ON.bg}) end
    if speedLabel then speedLabel.Text = "Velocidad: " .. math.floor(getgenv().SpammerSpeed) .. " / 100  (" .. string.format("%.2f", getgenv().SpammerSpeedDelay) .. "s)" end
    if excludeBtn and excludeBar then excludeBtn.Text = "LISTA DE EXCLUIDOS: " .. #getgenv().SpammerExcludeList end
end
local function createGui()
    if getgenv().SpammerClosed then return end local parent = getParent() if parent:FindFirstChild("BillierxzSpammerGui") then parent:FindFirstChild("BillierxzSpammerGui"):Destroy() end
    rotatingGradients = {} shimmerGradients = {} local gui = Instance.new("ScreenGui") gui.Name = "BillierxzSpammerGui" gui.ResetOnSpawn = false gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling gui.Parent = parent
    local main = Instance.new("Frame") main.Name = "MainCard" main.Size = UDim2.new(0, 360, 0, 460) main.Position = getgenv().SpammerPos main.BackgroundTransparency = 1 main.BorderSizePixel = 0 main.Active = true main.Parent = gui Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)
    local uiScale = Instance.new("UIScale") uiScale.Scale = 0.85 uiScale.Parent = main tweenObj(uiScale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1})
    mainOrbit = attachOrbitLine(main, THEMES.ON.seq, 1.8, 130)
    local innerCard = Instance.new("Frame") innerCard.Size = UDim2.new(1, 0, 1, 0) innerCard.BackgroundColor3 = Color3.fromRGB(12, 13, 19) innerCard.BorderSizePixel = 0 innerCard.ClipsDescendants = true innerCard.Parent = main Instance.new("UICorner", innerCard).CornerRadius = UDim.new(0, 10)
    local bgGrad = Instance.new("UIGradient") bgGrad.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(22,24,36)), ColorSequenceKeypoint.new(1, Color3.fromRGB(10,11,16))}) bgGrad.Rotation = 135 bgGrad.Parent = innerCard
    local header = Instance.new("Frame") header.Size = UDim2.new(1, 0, 0, 32) header.BackgroundColor3 = Color3.fromRGB(19, 21, 31) header.BorderSizePixel = 0 header.Parent = innerCard Instance.new("UICorner", header).CornerRadius = UDim.new(0, 10)
    local headerBottomFill = Instance.new("Frame") headerBottomFill.Position = UDim2.new(0, 0, 1, -10) headerBottomFill.Size = UDim2.new(1, 0, 0, 10) headerBottomFill.BackgroundColor3 = Color3.fromRGB(19, 21, 31) headerBottomFill.BorderSizePixel = 0 headerBottomFill.Parent = header
    local headerDivider = Instance.new("Frame") headerDivider.Position = UDim2.new(0, 0, 1, -1) headerDivider.Size = UDim2.new(1, 0, 0, 1) headerDivider.BackgroundColor3 = Color3.fromRGB(32, 36, 52) headerDivider.BorderSizePixel = 0 headerDivider.ZIndex = 2 headerDivider.Parent = header
    local dragging, dragInput, dragStart, startPos
    header.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = true dragStart = input.Position startPos = main.Position input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false getgenv().SpammerPos = main.Position end end) end end)
    header.InputChanged:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end end)
    UIS.InputChanged:Connect(function(input) if input == dragInput and dragging then local delta = input.Position - dragStart main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y) end end)
    accentDot = Instance.new("Frame") accentDot.AnchorPoint = Vector2.new(0.5, 0.5) accentDot.Position = UDim2.new(0, 14, 0.5, 0) accentDot.Size = UDim2.new(0, 8, 0, 8) accentDot.BackgroundColor3 = THEMES.ON.main accentDot.BorderSizePixel = 0 accentDot.ZIndex = 2 accentDot.Parent = header Instance.new("UICorner", accentDot).CornerRadius = UDim.new(1, 0)
    local title = Instance.new("TextLabel") title.Size = UDim2.new(1, -86, 1, 0) title.Position = UDim2.new(0, 24, 0, 0) title.BackgroundTransparency = 1 title.Text = "by billierxz • Ability Spammer " .. getgenv().SpammerVersion title.Font = Enum.Font.GothamBold title.TextSize = 11 title.TextXAlignment = Enum.TextXAlignment.Left title.ZIndex = 2 title.Parent = header titleGradEntry = attachTextGradient(title, THEMES.ON.seq, 0.85)
    local function createTopBtn(text, posOffset, baseColor, hoverColor, orbitSeq) local btn = Instance.new("TextButton") btn.Size = UDim2.new(0, 20, 0, 18) btn.Position = UDim2.new(1, posOffset, 0.5, -9) btn.BackgroundColor3 = baseColor btn.Text = text btn.Font = Enum.Font.GothamBold btn.TextSize = 11 btn.AutoButtonColor = false btn.ZIndex = 2 btn.Parent = header Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5) local orbit = attachOrbitLine(btn, orbitSeq, 1.2, 120) attachTextGradient(btn, ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255,255,255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(205,215,235))}), 0.4) btn.MouseEnter:Connect(function() orbit.speed = 260 tweenObj(btn, TweenInfo.new(0.16), {BackgroundColor3 = hoverColor}) end) btn.MouseLeave:Connect(function() orbit.speed = 120 tweenObj(btn, TweenInfo.new(0.16), {BackgroundColor3 = baseColor}) end) return btn end
    local btnMin = createTopBtn("-", -53, Color3.fromRGB(28, 42, 68), Color3.fromRGB(45, 75, 125), THEMES.SEARCH.seq)
    local btnX = createTopBtn("X", -27, Color3.fromRGB(68, 24, 34), Color3.fromRGB(165, 38, 58), THEMES.OFF.seq)
    local tabHolder = Instance.new("Frame") tabHolder.Position = UDim2.new(0, 12, 0, 36) tabHolder.Size = UDim2.new(1, -24, 0, 26) tabHolder.BackgroundTransparency = 1 tabHolder.Parent = innerCard
    local function makeTab(name, x, w) local b = Instance.new("TextButton") b.Position = UDim2.new(0, x, 0, 0) b.Size = UDim2.new(0, w, 1, 0) b.BackgroundColor3 = Color3.fromRGB(18, 20, 30) b.Text = name b.Font = Enum.Font.GothamBold b.TextSize = 9 b.TextColor3 = Color3.fromRGB(155, 165, 190) b.AutoButtonColor = false b.Parent = tabHolder Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6) attachOrbitLine(b, THEMES.SEARCH.seq, 1.2, 110) tabBtns[name] = b b.MouseButton1Click:Connect(function() getgenv().SpammerTab = name refreshVisualState() triggerActionPulse(THEMES.SEARCH.main) end) return b end
    makeTab("SPAMMER", 0, 100) makeTab("AJUSTES", 104, 100) makeTab("EXCLUIR", 208, 100)
    bodySpammer = Instance.new("Frame") bodySpammer.Position = UDim2.new(0, 0, 0, 66) bodySpammer.Size = UDim2.new(1, 0, 1, -66) bodySpammer.BackgroundTransparency = 1 bodySpammer.Visible = (getgenv().SpammerTab == "SPAMMER") bodySpammer.Parent = innerCard
    local row1 = Instance.new("Frame") row1.Position = UDim2.new(0, 12, 0, 6) row1.Size = UDim2.new(1, -24, 0, 28) row1.BackgroundTransparency = 1 row1.Parent = bodySpammer
    toggleBtn = Instance.new("TextButton") toggleBtn.Position = UDim2.new(0, 0, 0, 0) toggleBtn.Size = UDim2.new(0.5, -3, 1, 0) toggleBtn.BackgroundColor3 = THEMES.OFF.bg toggleBtn.Text = "SPAMMER: OFF" toggleBtn.Font = Enum.Font.GothamBold toggleBtn.TextSize = 10 toggleBtn.AutoButtonColor = false toggleBtn.Parent = row1 Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 6) toggleOrbit = attachOrbitLine(toggleBtn, THEMES.OFF.seq, 1.35, 180) toggleTextGrad = attachTextGradient(toggleBtn, THEMES.OFF.seq, 0.7) toggleBar = Instance.new("Frame") toggleBar.AnchorPoint = Vector2.new(0.5, 1) toggleBar.Position = UDim2.new(0.5, 0, 1, -2) toggleBar.Size = UDim2.new(0.65, 0, 0, 2) toggleBar.BackgroundColor3 = THEMES.OFF.main toggleBar.BorderSizePixel = 0 toggleBar.Parent = toggleBtn Instance.new("UICorner", toggleBar).CornerRadius = UDim.new(1, 0) toggleBtn.MouseButton1Click:Connect(function() getgenv().SpammerEnabled = not getgenv().SpammerEnabled refreshVisualState() triggerActionPulse() end)
    rangeBtn = Instance.new("TextButton") rangeBtn.Position = UDim2.new(0.5, 3, 0, 0) rangeBtn.Size = UDim2.new(0.5, -3, 1, 0) rangeBtn.BackgroundColor3 = Color3.fromRGB(22, 24, 34) rangeBtn.Text = "RANGO: ON" rangeBtn.Font = Enum.Font.GothamBold rangeBtn.TextSize = 9 rangeBtn.AutoButtonColor = false rangeBtn.Parent = row1 Instance.new("UICorner", rangeBtn).CornerRadius = UDim.new(0, 6) rangeOrbit = attachOrbitLine(rangeBtn, THEMES.SEARCH.seq, 1.3, 110) rangeTextGrad = attachTextGradient(rangeBtn, THEMES.SEARCH.seq, 0.7) rangeBar = Instance.new("Frame") rangeBar.AnchorPoint = Vector2.new(0.5, 1) rangeBar.Position = UDim2.new(0.5, 0, 1, -2) rangeBar.Size = UDim2.new(0.65, 0, 0, 2) rangeBar.BackgroundColor3 = THEMES.TEST_ON.main rangeBar.BorderSizePixel = 0 rangeBar.Parent = rangeBtn Instance.new("UICorner", rangeBar).CornerRadius = UDim.new(1, 0) rangeBtn.MouseButton1Click:Connect(function() getgenv().SpammerRangeCheck = not getgenv().SpammerRangeCheck refreshVisualState() triggerActionPulse(getgenv().SpammerRangeCheck and THEMES.TEST_ON.main or THEMES.SEARCH.main) end)
    local row2 = Instance.new("Frame") row2.Position = UDim2.new(0, 12, 0, 40) row2.Size = UDim2.new(1, -24, 0, 28) row2.BackgroundTransparency = 1 row2.Parent = bodySpammer
    cdBtn = Instance.new("TextButton") cdBtn.Position = UDim2.new(0, 0, 0, 0) cdBtn.Size = UDim2.new(0.5, -3, 1, 0) cdBtn.BackgroundColor3 = Color3.fromRGB(22, 24, 34) cdBtn.Text = "CD: ON" cdBtn.Font = Enum.Font.GothamBold cdBtn.TextSize = 9 cdBtn.AutoButtonColor = false cdBtn.Parent = row2 Instance.new("UICorner", cdBtn).CornerRadius = UDim.new(0, 6) cdOrbit = attachOrbitLine(cdBtn, THEMES.SEARCH.seq, 1.3, 110) cdTextGrad = attachTextGradient(cdBtn, THEMES.SEARCH.seq, 0.7) cdBar = Instance.new("Frame") cdBar.AnchorPoint = Vector2.new(0.5, 1) cdBar.Position = UDim2.new(0.5, 0, 1, -2) cdBar.Size = UDim2.new(0.65, 0, 0, 2) cdBar.BackgroundColor3 = THEMES.TEST_ON.main cdBar.BorderSizePixel = 0 cdBar.Parent = cdBtn Instance.new("UICorner", cdBar).CornerRadius = UDim.new(1, 0) cdBtn.MouseButton1Click:Connect(function() getgenv().SpammerRespectCD = not getgenv().SpammerRespectCD refreshVisualState() triggerActionPulse(getgenv().SpammerRespectCD and THEMES.TEST_ON.main or THEMES.SEARCH.main) end)
    invisBtn = Instance.new("TextButton") invisBtn.Position = UDim2.new(0.5, 3, 0, 0) invisBtn.Size = UDim2.new(0.5, -3, 1, 0) invisBtn.BackgroundColor3 = Color3.fromRGB(22, 24, 34) invisBtn.Text = "INVIS: ON" invisBtn.Font = Enum.Font.GothamBold invisBtn.TextSize = 9 invisBtn.AutoButtonColor = false invisBtn.Parent = row2 Instance.new("UICorner", invisBtn).CornerRadius = UDim.new(0, 6) invisOrbit = attachOrbitLine(invisBtn, THEMES.SEARCH.seq, 1.3, 110) invisTextGrad = attachTextGradient(invisBtn, THEMES.SEARCH.seq, 0.7) invisBar = Instance.new("Frame") invisBar.AnchorPoint = Vector2.new(0.5, 1) invisBar.Position = UDim2.new(0.5, 0, 1, -2) invisBar.Size = UDim2.new(0.65, 0, 0, 2) invisBar.BackgroundColor3 = THEMES.TEST_ON.main invisBar.BorderSizePixel = 0 invisBar.Parent = invisBtn Instance.new("UICorner", invisBar).CornerRadius = UDim.new(1, 0) invisBtn.MouseButton1Click:Connect(function() getgenv().SpammerSkipInvis = not getgenv().SpammerSkipInvis refreshVisualState() triggerActionPulse(getgenv().SpammerSkipInvis and THEMES.TEST_ON.main or THEMES.SEARCH.main) end)
    modeBtn = Instance.new("TextButton") modeBtn.Position = UDim2.new(0, 12, 0, 74) modeBtn.Size = UDim2.new(1, -24, 0, 28) modeBtn.BackgroundColor3 = THEMES.ON.bg modeBtn.Text = "MODO: CENTRO" modeBtn.Font = Enum.Font.GothamBold modeBtn.TextSize = 10 modeBtn.AutoButtonColor = false modeBtn.Parent = bodySpammer Instance.new("UICorner", modeBtn).CornerRadius = UDim.new(0, 6) modeOrbit = attachOrbitLine(modeBtn, THEMES.MOUSE.seq, 1.35, 180) modeTextGrad = attachTextGradient(modeBtn, THEMES.MOUSE.seq, 0.7) modeBar = Instance.new("Frame") modeBar.AnchorPoint = Vector2.new(0.5, 1) modeBar.Position = UDim2.new(0.5, 0, 1, -2) modeBar.Size = UDim2.new(0.65, 0, 0, 2) modeBar.BackgroundColor3 = THEMES.ON.main modeBar.BorderSizePixel = 0 modeBar.Parent = modeBtn Instance.new("UICorner", modeBar).CornerRadius = UDim.new(1, 0) modeBtn.MouseButton1Click:Connect(function() if getgenv().SpammerTargetMode == "CENTRO" then getgenv().SpammerTargetMode = "MOUSE" else getgenv().SpammerTargetMode = "CENTRO" end refreshVisualState() triggerActionPulse(getgenv().SpammerTargetMode == "MOUSE" and THEMES.MOUSE.main or THEMES.ON.main) end)
    crosshairBtn = Instance.new("TextButton") crosshairBtn.Position = UDim2.new(0, 12, 0, 108) crosshairBtn.Size = UDim2.new(1, -24, 0, 28) crosshairBtn.BackgroundColor3 = THEMES.SEARCH.bg crosshairBtn.Text = "PUNTERO: ON" crosshairBtn.Font = Enum.Font.GothamBold crosshairBtn.TextSize = 10 crosshairBtn.AutoButtonColor = false crosshairBtn.Parent = bodySpammer Instance.new("UICorner", crosshairBtn).CornerRadius = UDim.new(0, 6) crosshairOrbit = attachOrbitLine(crosshairBtn, THEMES.SEARCH.seq, 1.35, 180) crosshairTextGrad = attachTextGradient(crosshairBtn, THEMES.SEARCH.seq, 0.7) crosshairBar = Instance.new("Frame") crosshairBar.AnchorPoint = Vector2.new(0.5, 1) crosshairBar.Position = UDim2.new(0.5, 0, 1, -2) crosshairBar.Size = UDim2.new(0.65, 0, 0, 2) crosshairBar.BackgroundColor3 = THEMES.ON.main crosshairBar.BorderSizePixel = 0 crosshairBar.Parent = crosshairBtn Instance.new("UICorner", crosshairBar).CornerRadius = UDim.new(1, 0) crosshairBtn.MouseButton1Click:Connect(function() getgenv().SpammerShowCrosshair = not getgenv().SpammerShowCrosshair refreshVisualState() triggerActionPulse(getgenv().SpammerShowCrosshair and THEMES.ON.main or THEMES.SEARCH.main) end)
    local sliderHolder = Instance.new("Frame") sliderHolder.Position = UDim2.new(0, 12, 0, 142) sliderHolder.Size = UDim2.new(1, -24, 0, 36) sliderHolder.BackgroundColor3 = Color3.fromRGB(18, 20, 30) sliderHolder.BorderSizePixel = 0 sliderHolder.Parent = bodySpammer Instance.new("UICorner", sliderHolder).CornerRadius = UDim.new(0, 6)
    speedLabel = Instance.new("TextLabel") speedLabel.Size = UDim2.new(1, -10, 0, 14) speedLabel.Position = UDim2.new(0, 5, 0, 2) speedLabel.BackgroundTransparency = 1 speedLabel.Text = "Velocidad: 85 / 100" speedLabel.Font = Enum.Font.GothamBold speedLabel.TextSize = 9 speedLabel.TextColor3 = Color3.fromRGB(200, 200, 220) speedLabel.TextXAlignment = Enum.TextXAlignment.Left speedLabel.Parent = sliderHolder
    local sliderTrack = Instance.new("Frame") sliderTrack.Position = UDim2.new(0, 5, 0, 20) sliderTrack.Size = UDim2.new(1, -10, 0, 6) sliderTrack.BackgroundColor3 = Color3.fromRGB(40, 45, 60) sliderTrack.BorderSizePixel = 0 sliderTrack.Parent = sliderHolder Instance.new("UICorner", sliderTrack).CornerRadius = UDim.new(1, 0)
    speedSliderFill = Instance.new("Frame") speedSliderFill.Position = UDim2.new(0, 0, 0, 0) speedSliderFill.Size = UDim2.new(getgenv().SpammerSpeed / 100, 0, 1, 0) speedSliderFill.BackgroundColor3 = THEMES.ON.main speedSliderFill.BorderSizePixel = 0 speedSliderFill.Parent = sliderTrack Instance.new("UICorner", speedSliderFill).CornerRadius = UDim.new(1, 0)
    speedSliderKnob = Instance.new("Frame") speedSliderKnob.AnchorPoint = Vector2.new(0.5, 0.5) speedSliderKnob.Position = UDim2.new(1, 0, 0.5, 0) speedSliderKnob.Size = UDim2.new(0, 12, 0, 12) speedSliderKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255) speedSliderKnob.BorderSizePixel = 0 speedSliderKnob.Parent = speedSliderFill Instance.new("UICorner", speedSliderKnob).CornerRadius = UDim.new(1, 0)
    local sliding = false
    speedSliderKnob.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then sliding = true end end)
    sliderTrack.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then sliding = true end end)
    UIS.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then sliding = false end end)
    UIS.InputChanged:Connect(function(input) if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then local mousePos = UIS:GetMouseLocation() local trackAbsPos = sliderTrack.AbsolutePosition local trackAbsSize = sliderTrack.AbsoluteSize local relativeX = math.clamp(mousePos.X - trackAbsPos.X, 0, trackAbsSize.X) local percent = relativeX / trackAbsSize.X local speedVal = math.floor(percent * 100 + 0.5) getgenv().SpammerSpeed = speedVal getgenv().SpammerSpeedDelay = speedToDelay(speedVal) speedSliderFill.Size = UDim2.new(percent, 0, 1, 0) speedLabel.Text = "Velocidad: " .. speedVal .. " / 100  (" .. string.format("%.2f", getgenv().SpammerSpeedDelay) .. "s)" end end)
    local infoHolder = Instance.new("Frame") infoHolder.Position = UDim2.new(0, 12, 0, 186) infoHolder.Size = UDim2.new(1, -24, 0, 96) infoHolder.BackgroundColor3 = Color3.fromRGB(18, 20, 30) infoHolder.BorderSizePixel = 0 infoHolder.Parent = bodySpammer Instance.new("UICorner", infoHolder).CornerRadius = UDim.new(0, 6)
    abilityLabel = Instance.new("TextLabel") abilityLabel.Size = UDim2.new(1, -10, 0, 18) abilityLabel.Position = UDim2.new(0, 5, 0, 2) abilityLabel.BackgroundTransparency = 1 abilityLabel.Text = "Habilidad: Detectando..." abilityLabel.Font = Enum.Font.GothamBold abilityLabel.TextSize = 10 abilityLabel.TextColor3 = Color3.fromRGB(255, 255, 255) abilityLabel.TextXAlignment = Enum.TextXAlignment.Left abilityLabel.Parent = infoHolder
    cdLabel = Instance.new("TextLabel") cdLabel.Size = UDim2.new(1, -10, 0, 18) cdLabel.Position = UDim2.new(0, 5, 0, 20) cdLabel.BackgroundTransparency = 1 cdLabel.Text = "Estado: ..." cdLabel.Font = Enum.Font.GothamBold cdLabel.TextSize = 10 cdLabel.TextColor3 = Color3.fromRGB(255, 255, 255) cdLabel.TextXAlignment = Enum.TextXAlignment.Left cdLabel.Parent = infoHolder
    targetLabel = Instance.new("TextLabel") targetLabel.Size = UDim2.new(1, -10, 0, 18) targetLabel.Position = UDim2.new(0, 5, 0, 38) targetLabel.BackgroundTransparency = 1 targetLabel.Text = "Objetivo: Ninguno" targetLabel.Font = Enum.Font.GothamBold targetLabel.TextSize = 10 targetLabel.TextColor3 = Color3.fromRGB(0, 235, 165) targetLabel.TextXAlignment = Enum.TextXAlignment.Left targetLabel.Parent = infoHolder
    local changeLabel = Instance.new("TextLabel") changeLabel.Size = UDim2.new(1, -10, 0, 18) changeLabel.Position = UDim2.new(0, 5, 0, 56) changeLabel.BackgroundTransparency = 1 changeLabel.Text = "Ultimo cambio: -" changeLabel.Font = Enum.Font.GothamBold changeLabel.TextSize = 9 changeLabel.TextColor3 = Color3.fromRGB(255, 195, 45) changeLabel.TextXAlignment = Enum.TextXAlignment.Left changeLabel.Parent = infoHolder getgenv()._SpammerChangeLabel = changeLabel
    local modeInfoLabel = Instance.new("TextLabel") modeInfoLabel.Size = UDim2.new(1, -10, 0, 18) modeInfoLabel.Position = UDim2.new(0, 5, 0, 74) modeInfoLabel.BackgroundTransparency = 1 modeInfoLabel.Text = "Modo: CENTRO" modeInfoLabel.Font = Enum.Font.GothamBold modeInfoLabel.TextSize = 9 modeInfoLabel.TextColor3 = Color3.fromRGB(150, 150, 170) modeInfoLabel.TextXAlignment = Enum.TextXAlignment.Left modeInfoLabel.Parent = infoHolder getgenv()._SpammerModeInfoLabel = modeInfoLabel
    bodyAjustes = Instance.new("Frame") bodyAjustes.Position = UDim2.new(0, 0, 0, 66) bodyAjustes.Size = UDim2.new(1, 0, 1, -66) bodyAjustes.BackgroundTransparency = 1 bodyAjustes.Visible = (getgenv().SpammerTab == "AJUSTES") bodyAjustes.Parent = innerCard
    friendBtn = Instance.new("TextButton") friendBtn.Position = UDim2.new(0, 12, 0, 6) friendBtn.Size = UDim2.new(1, -24, 0, 28) friendBtn.BackgroundColor3 = Color3.fromRGB(22, 24, 34) friendBtn.Text = "AMIGOS: EXCLUIDOS" friendBtn.Font = Enum.Font.GothamBold friendBtn.TextSize = 10 friendBtn.AutoButtonColor = false friendBtn.Parent = bodyAjustes Instance.new("UICorner", friendBtn).CornerRadius = UDim.new(0, 6) friendOrbit = attachOrbitLine(friendBtn, THEMES.SEARCH.seq, 1.35, 180) friendTextGrad = attachTextGradient(friendBtn, THEMES.SEARCH.seq, 0.7) friendBar = Instance.new("Frame") friendBar.AnchorPoint = Vector2.new(0.5, 1) friendBar.Position = UDim2.new(0.5, 0, 1, -2) friendBar.Size = UDim2.new(0.65, 0, 0, 2) friendBar.BackgroundColor3 = THEMES.TEST_ON.main friendBar.BorderSizePixel = 0 friendBar.Parent = friendBtn Instance.new("UICorner", friendBar).CornerRadius = UDim.new(1, 0) friendBtn.MouseButton1Click:Connect(function() getgenv().SpammerExcludeFriends = not getgenv().SpammerExcludeFriends if getgenv().SpammerExcludeFriends then refreshFriendsCache(true) end refreshVisualState() triggerActionPulse(getgenv().SpammerExcludeFriends and THEMES.TEST_ON.main or THEMES.SEARCH.main) end)
    bodyExcluir = Instance.new("Frame") bodyExcluir.Position = UDim2.new(0, 0, 0, 66) bodyExcluir.Size = UDim2.new(1, 0, 1, -66) bodyExcluir.BackgroundTransparency = 1 bodyExcluir.Visible = (getgenv().SpammerTab == "EXCLUIR") bodyExcluir.Parent = innerCard
    local exclScroll = Instance.new("ScrollingFrame") exclScroll.Position = UDim2.new(0, 12, 0, 6) exclScroll.Size = UDim2.new(1, -24, 1, -50) exclScroll.BackgroundTransparency = 1 exclScroll.BorderSizePixel = 0 exclScroll.ScrollBarThickness = 4 exclScroll.CanvasSize = UDim2.new(0, 0, 0, 0) exclScroll.Parent = bodyExcluir
    local exclLayout = Instance.new("UIListLayout") exclLayout.SortOrder = Enum.SortOrder.LayoutOrder exclLayout.Padding = UDim.new(0, 4) exclLayout.Parent = exclScroll
    local function refreshExcludeList() for _, c in ipairs(exclScroll:GetChildren()) do if c:IsA("TextButton") or c:IsA("Frame") then c:Destroy() end end for i, name in ipairs(getgenv().SpammerExcludeList) do local row = Instance.new("Frame") row.Size = UDim2.new(1, 0, 0, 26) row.BackgroundColor3 = Color3.fromRGB(22, 24, 34) row.BorderSizePixel = 0 row.Parent = exclScroll Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6) local lbl = Instance.new("TextLabel") lbl.Position = UDim2.new(0, 8, 0, 0) lbl.Size = UDim2.new(1, -50, 1, 0) lbl.BackgroundTransparency = 1 lbl.Text = name lbl.Font = Enum.Font.GothamBold lbl.TextSize = 10 lbl.TextColor3 = Color3.fromRGB(255, 255, 255) lbl.TextXAlignment = Enum.TextXAlignment.Left lbl.Parent = row local delBtn = Instance.new("TextButton") delBtn.Position = UDim2.new(1, -38, 0.5, -9) delBtn.Size = UDim2.new(0, 30, 0, 18) delBtn.BackgroundColor3 = Color3.fromRGB(160, 30, 50) delBtn.Text = "X" delBtn.Font = Enum.Font.GothamBold delBtn.TextSize = 10 delBtn.TextColor3 = Color3.fromRGB(255, 255, 255) delBtn.AutoButtonColor = false delBtn.Parent = row Instance.new("UICorner", delBtn).CornerRadius = UDim.new(0, 5) delBtn.MouseButton1Click:Connect(function() table.remove(getgenv().SpammerExcludeList, i) refreshExcludeList() refreshVisualState() end) end exclScroll.CanvasSize = UDim2.new(0, 0, 0, exclLayout.AbsoluteContentSize.Y + 10) end
    local excludeInput = Instance.new("TextBox") excludeInput.Position = UDim2.new(0, 12, 1, -38) excludeInput.Size = UDim2.new(0.65, -6, 0, 26) excludeInput.BackgroundColor3 = Color3.fromRGB(18, 20, 30) excludeInput.PlaceholderText = "Nombre exacto del jugador..." excludeInput.Text = "" excludeInput.Font = Enum.Font.Code excludeInput.TextSize = 11 excludeInput.TextColor3 = Color3.fromRGB(255, 255, 255) excludeInput.PlaceholderColor3 = Color3.fromRGB(120, 130, 150) excludeInput.ClearTextOnFocus = false excludeInput.Parent = bodyExcluir Instance.new("UICorner", excludeInput).CornerRadius = UDim.new(0, 6)
    local addExcludeBtn = Instance.new("TextButton") addExcludeBtn.Position = UDim2.new(0.65, 0, 1, -38) addExcludeBtn.Size = UDim2.new(0.35, -12, 0, 26) addExcludeBtn.BackgroundColor3 = Color3.fromRGB(0, 155, 100) addExcludeBtn.Text = "+ AGREGAR" addExcludeBtn.Font = Enum.Font.GothamBold addExcludeBtn.TextSize = 9 addExcludeBtn.TextColor3 = Color3.fromRGB(255, 255, 255) addExcludeBtn.AutoButtonColor = false addExcludeBtn.Parent = bodyExcluir Instance.new("UICorner", addExcludeBtn).CornerRadius = UDim.new(0, 6) addExcludeBtn.MouseButton1Click:Connect(function() if excludeInput.Text ~= "" then table.insert(getgenv().SpammerExcludeList, excludeInput.Text) excludeInput.Text = "" refreshExcludeList() refreshVisualState() end end)
    refreshExcludeList()
    btnMin.MouseButton1Click:Connect(function() getgenv().SpammerMinimized = not getgenv().SpammerMinimized if getgenv().SpammerMinimized then btnMin.Text = "+" bodySpammer.Visible = false bodyAjustes.Visible = false bodyExcluir.Visible = false tabHolder.Visible = false headerBottomFill.Visible = false headerDivider.Visible = false tweenObj(main, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.new(0, 360, 0, 32)}) else btnMin.Text = "-" headerBottomFill.Visible = true headerDivider.Visible = true tabHolder.Visible = true tweenObj(main, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 360, 0, 460)}) task.delay(0.08, function() if not getgenv().SpammerMinimized then refreshVisualState() end end) end end)
    btnX.MouseButton1Click:Connect(function() getgenv().SpammerClosed = true if getgenv().SpammerRenderConn then getgenv().SpammerRenderConn:Disconnect() end if getgenv().SpammerInputConn then getgenv().SpammerInputConn:Disconnect() end if getgenv().SpammerLoopThread then task.cancel(getgenv().SpammerLoopThread) end if getgenv().SpammerDotConn then getgenv().SpammerDotConn:Disconnect() end if getgenv().SpammerFastThread then task.cancel(getgenv().SpammerFastThread) end if getgenv().SpammerFastConn then getgenv().SpammerFastConn:Disconnect() end gui:Destroy() end)
    getgenv().SpammerInputConn = UIS.InputBegan:Connect(function(i, gameProcessed) if gameProcessed then return end if i.KeyCode == Enum.KeyCode.G then getgenv().SpammerEnabled = not getgenv().SpammerEnabled refreshVisualState() triggerActionPulse() end if i.KeyCode == Enum.KeyCode.M then if getgenv().SpammerTargetMode == "CENTRO" then getgenv().SpammerTargetMode = "MOUSE" else getgenv().SpammerTargetMode = "CENTRO" end refreshVisualState() end end)
    refreshVisualState()
    return gui
end
local function createCenterCrosshair()
    local dotGui = Instance.new("ScreenGui") dotGui.Name = "BillierxzSpammerCrosshair" dotGui.ResetOnSpawn = false dotGui.IgnoreGuiInset = true dotGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling dotGui.Parent = getParent()
    local container = Instance.new("Frame") container.AnchorPoint = Vector2.new(0.5, 0.5) container.Position = UDim2.new(0.5, 0, 0.5, 0) container.Size = UDim2.new(0, 20, 0, 20) container.BackgroundTransparency = 1 container.Parent = dotGui
    local dot = Instance.new("Frame") dot.Size = UDim2.new(0, 6, 0, 6) dot.Position = UDim2.new(0.5, -3, 0.5, -3) dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255) dot.BorderSizePixel = 0 dot.Parent = container Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
    local hLine = Instance.new("Frame") hLine.Size = UDim2.new(1, 0, 0, 2) hLine.Position = UDim2.new(0, 0, 0.5, -1) hLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255) hLine.BackgroundTransparency = 0.3 hLine.BorderSizePixel = 0 hLine.Parent = container
    local vLine = Instance.new("Frame") vLine.Size = UDim2.new(0, 2, 1, 0) vLine.Position = UDim2.new(0.5, -1, 0, 0) vLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255) vLine.BackgroundTransparency = 0.3 vLine.BorderSizePixel = 0 vLine.Parent = container
    local mouseDot = Instance.new("Frame") mouseDot.Size = UDim2.new(0, 10, 0, 10) mouseDot.AnchorPoint = Vector2.new(0.5, 0.5) mouseDot.Position = UDim2.new(0.5, 0, 0.5, 0) mouseDot.BackgroundColor3 = Color3.fromRGB(255, 165, 0) mouseDot.BorderSizePixel = 0 mouseDot.Visible = false mouseDot.Parent = dotGui Instance.new("UICorner", mouseDot).CornerRadius = UDim.new(1, 0)
    local mouseRing = Instance.new("UIStroke") mouseRing.Color = Color3.fromRGB(255, 255, 255) mouseRing.Thickness = 1.5 mouseRing.Parent = mouseDot
    getgenv().SpammerDotConn = RunService.RenderStepped:Connect(function() if getgenv().SpammerClosed then if dotGui then dotGui:Destroy() end return end if getgenv().SpammerShowCrosshair then if getgenv().SpammerTargetMode == "MOUSE" then container.Visible = false mouseDot.Visible = true local mp = UIS:GetMouseLocation() if mp.X ~= 0 or mp.Y ~= 0 then lastMousePos = mp mouseDot.Position = UDim2.new(0, mp.X, 0, mp.Y) end if getgenv().SpammerEnabled and currentTargetName ~= "Ninguno" then mouseDot.BackgroundColor3 = Color3.fromRGB(0, 255, 100) else mouseDot.BackgroundColor3 = Color3.fromRGB(255, 165, 0) end else mouseDot.Visible = false container.Visible = true if getgenv().SpammerEnabled and currentTargetName ~= "Ninguno" then dot.BackgroundColor3 = Color3.fromRGB(0, 255, 100) hLine.BackgroundColor3 = Color3.fromRGB(0, 255, 100) vLine.BackgroundColor3 = Color3.fromRGB(0, 255, 100) else dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255) hLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255) vLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255) end end else container.Visible = false mouseDot.Visible = false end end)
end
createGui()
createCenterCrosshair()
refreshFriendsCache(true)
startFastReader()
getgenv().SpammerRenderConn = RunService.RenderStepped:Connect(function(dt)
    if getgenv().SpammerClosed then return end
    if pulseBoost > 0 then pulseBoost = math.max(0, pulseBoost - dt * 950) end
    for _, item in ipairs(rotatingGradients) do if item.grad and item.grad.Parent then item.grad.Rotation = (item.grad.Rotation + (item.speed + pulseBoost) * dt) % 360 end end
    local now = tick()
    for _, item in ipairs(shimmerGradients) do if item.grad and item.grad.Parent then local wave = math.sin(now * item.speed * 2 + item.phase) * 0.45 item.grad.Offset = Vector2.new(wave, 0) end end
    if abilityLabel and abilityLabel.Parent then
        abilityLabel.Text = "Habilidad: " .. currentSelectedName
        if currentSelectedName == "Ninguna Equipada" or currentSelectedName == "UNEQUIP" then cdLabel.Text = "Estado: [SIN HABILIDAD - UNEQUIP]" cdLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
        elseif currentSelectedName ~= currentEquippedName then cdLabel.Text = "Estado: [ESPERANDO...]" cdLabel.TextColor3 = Color3.fromRGB(255, 170, 0)
        elseif not currentAbilityReady then if currentCDText ~= "" then cdLabel.Text = "Estado: [EN CD - " .. currentCDText .. "]" else cdLabel.Text = "Estado: [EN CD]" end cdLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
        else cdLabel.Text = "Estado: [LISTA]" cdLabel.TextColor3 = Color3.fromRGB(0, 255, 170) end
        local modeTxt = getgenv().SpammerTargetMode or "CENTRO"
        if currentTargetName ~= "Ninguno" then targetLabel.Text = "Objetivo: [" .. modeTxt .. "] " .. currentTargetName targetLabel.TextColor3 = Color3.fromRGB(0, 255, 170) else targetLabel.Text = "Objetivo: Ninguno" targetLabel.TextColor3 = Color3.fromRGB(150, 150, 170) end
        local chLbl = getgenv()._SpammerChangeLabel
        if chLbl and chLbl.Parent then local ch = getgenv().SpammerLastChange or "" if ch ~= "" then chLbl.Text = "Ultimo cambio: " .. ch else chLbl.Text = "Ultimo cambio: -" end end
        local modeLbl = getgenv()._SpammerModeInfoLabel
        if modeLbl and modeLbl.Parent then if modeTxt == "MOUSE" then modeLbl.Text = "Modo: MOUSE / DEDO - Apunta con mouse o dedo" else modeLbl.Text = "Modo: CENTRO - Usa el centro de pantalla" end end
    end
end)
getgenv().SpammerLoopThread = task.spawn(spamLoop)
