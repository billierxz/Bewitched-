-- V66 ESP ALL STUFFS - by billierxz
-- GUI IGUAL, SOLO MAS GRANDE + PESTAÑAS, VERSION = V66
-- Pestañas: [ ESP ] [ ESP Only ] [ ESP Stuff ]
-- ESP: ESP ALL | Show esp in char (=TEST antes) | Tags | Dot
-- ESP Only: buscador arriba, lista "Dahlia (@fr4yarxzzy)", X quitar, editar, flechas mover
-- ESP Stuff: ALL arriba, abajo cada cosa su boton. Grimoire gris, nombre + metros, a traves de paredes
-- GRIMOIRE V66: se ve desde MUY lejos (MaxDistance infinito), sigue en casa / mano / backpack
-- ORDEN REAL: 1 Connective = tienes Med, 2 Haces Med, 3 Med termino = inmortal con quien lo hiciste
-- G ESP | T Show esp | H Tags | K GUI | J Punto | X cerrar

getgenv().ESPVersion = "V66"
getgenv().ESPPos = getgenv().ESPPos or UDim2.new(0.4,0,0.15,0)
getgenv().ESPEnabled = getgenv().ESPEnabled == nil and true or getgenv().ESPEnabled
getgenv().ESPTest = getgenv().ESPTest or false
getgenv().ESPHideGame = getgenv().ESPHideGame or false
getgenv().ESPMin = getgenv().ESPMin or false
getgenv().ESPDot = getgenv().ESPDot == nil and true or getgenv().ESPDot
getgenv().ESPClosed = false
getgenv().ESPFilter = ""
getgenv().ESPOnlyMode = getgenv().ESPOnlyMode or false
getgenv().ESPOnlyList = getgenv().ESPOnlyList or {} -- {user="fr4yarxzzy"}
getgenv().ESPOnlyEditing = nil
getgenv().ESPStuffAll = getgenv().ESPStuffAll or false
getgenv().ESPStuffGrimoire = getgenv().ESPStuffGrimoire or false
getgenv().ESPTab = getgenv().ESPTab or "ESP"
if getgenv().ESPRenderConn then getgenv().ESPRenderConn:Disconnect() end
if getgenv().ESPInputConn then getgenv().ESPInputConn:Disconnect() end
if getgenv().ESPAddConn then getgenv().ESPAddConn:Disconnect() end
if getgenv().ESPRemConn then getgenv().ESPRemConn:Disconnect() end
if getgenv().ESPWatch then task.cancel(getgenv().ESPWatch) end
if getgenv().ESPMetaThread then task.cancel(getgenv().ESPMetaThread) end
if getgenv().ESPEffectsConn then getgenv().ESPEffectsConn:Disconnect() end
local Players = game:GetService("Players") local UIS = game:GetService("UserInputService") local RunService = game:GetService("RunService") local TweenService = game:GetService("TweenService") local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local STUD_TO_METERS = 0.28
local function getParent() local s,h = pcall(function() return gethui() end) if s and h then return h end return LocalPlayer:WaitForChild("PlayerGui") end
local hiddenGameUIs = setmetatable({},{__mode="k"})
local function restoreAllGameUIs() for inst,prev in pairs(hiddenGameUIs) do if inst and inst.Parent then if inst:IsA("BillboardGui") or inst:IsA("SurfaceGui") then inst.Enabled=prev elseif inst:IsA("GuiObject") then inst.Visible=prev end end end table.clear(hiddenGameUIs) end
restoreAllGameUIs()
local function clearAllESPVisuals() local p=getParent() local o=p:FindFirstChild("BillierxzESP_Holders") if o then o:Destroy() end local o2=p:FindFirstChild("BillierxzStuff_Holders") if o2 then o2:Destroy() end restoreAllGameUIs() end
clearAllESPVisuals()
local function tweenObj(o,i,p) local t=TweenService:Create(o,i,p) t:Play() return t end
local rotatingGradients={} local shimmerGradients={} local pulseBoost=0
local function attachOrbitLine(parentObj,colorSeq,thickness,baseSpeed) local stroke=Instance.new("UIStroke") stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border stroke.LineJoinMode=Enum.LineJoinMode.Round stroke.Color=Color3.fromRGB(255,255,255) stroke.Thickness=thickness or 1.6 stroke.Parent=parentObj local grad=Instance.new("UIGradient") grad.Color=colorSeq grad.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.22,0.15),NumberSequenceKeypoint.new(0.45,0.88),NumberSequenceKeypoint.new(0.55,0.88),NumberSequenceKeypoint.new(0.78,0.15),NumberSequenceKeypoint.new(1,0)}) grad.Rotation=math.random(0,360) grad.Parent=stroke local e={stroke=stroke,grad=grad,speed=baseSpeed or 140} table.insert(rotatingGradients,e) return e end
local function attachTextGradient(textObj,colorSeq,speed) textObj.TextColor3=Color3.fromRGB(255,255,255) local grad=Instance.new("UIGradient") grad.Color=colorSeq grad.Offset=Vector2.new(-1,0) grad.Parent=textObj local e={grad=grad,speed=speed or 0.75,phase=math.random()*math.pi*2} table.insert(shimmerGradients,e) return e end
local THEMES={ON={main=Color3.fromRGB(0,235,165),sec=Color3.fromRGB(0,155,255),bg=Color3.fromRGB(16,48,42),seq=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(0,255,180)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(0,170,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(0,255,180))})},OFF={main=Color3.fromRGB(255,65,95),sec=Color3.fromRGB(145,45,255),bg=Color3.fromRGB(48,18,28),seq=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,65,95)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(150,50,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,65,95))})},TEST_ON={main=Color3.fromRGB(255,195,45),sec=Color3.fromRGB(255,85,170),bg=Color3.fromRGB(52,36,18),seq=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,215,65)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(255,75,175)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,215,65))})},HIDE_ON={main=Color3.fromRGB(185,110,255),sec=Color3.fromRGB(95,175,255),bg=Color3.fromRGB(36,22,54),seq=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(195,115,255)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(95,180,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(195,115,255))})},SEARCH={main=Color3.fromRGB(120,185,255),sec=Color3.fromRGB(190,110,255),bg=Color3.fromRGB(22,24,34),seq=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(110,190,255)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(205,115,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(110,190,255))})},DOT_ON={main=Color3.fromRGB(255,255,255),sec=Color3.fromRGB(0,235,165),bg=Color3.fromRGB(28,32,44),seq=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(0,235,165)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))})}}
local function getHPColor(pct) pct=math.clamp(pct,0,1) if pct>0.65 then local a=(pct-0.65)/0.35 return Color3.fromRGB(185,225,65):Lerp(Color3.fromRGB(55,225,100),a) elseif pct>0.30 then local a=(pct-0.30)/0.35 return Color3.fromRGB(255,150,40):Lerp(Color3.fromRGB(185,225,65),a) else local a=pct/0.30 return Color3.fromRGB(245,45,65):Lerp(Color3.fromRGB(255,150,40),a) end end
local function cleanText(raw) if type(raw)~="string" then return nil end local c=raw:gsub("<[^>]+>",""):gsub("^%s+",""):gsub("%s+$","") c=c:gsub("^[Ss]pecies?%s*:%s*",""):gsub("^[Rr]ace%s*:%s*",""):gsub("^[Ee]specie%s*:%s*","") c=c:gsub("^%s+",""):gsub("%s+$","") if c=="" or c=="?" or c:lower()=="none" then return nil end return c end
local function readRawText(inst) if not inst then return nil end if inst:IsA("TextLabel") or inst:IsA("TextBox") or inst:IsA("TextButton") then local t=inst.Text:gsub("<[^>]+>",""):gsub("^%s+",""):gsub("%s+$","") return t~="" and t or nil elseif inst:IsA("StringValue") then local v=inst.Value:gsub("^%s+",""):gsub("%s+$","") return v~="" and v or nil end return nil end

-- ============ V66 - LOGICA LINK / INMORTAL (ORDEN REAL) ============
local medCastingByPlayer = {}
local medCastingById = {}
local immortalPairs = {}
local function pairKey(a,b) if a < b then return a.."|"..b else return b.."|"..a end end
local function getCharNameFromValue(v) if typeof(v) == "Instance" then return v.Name end if type(v) == "string" then return v end return nil end
local function markMedDoneForCurrentPairs()
    for _, p1 in ipairs(Players:GetPlayers()) do
        for _, p2 in ipairs(Players:GetPlayers()) do
            if p1 ~= p2 then
                pcall(function()
                    local g = workspace:FindFirstChild("Game")
                    local chars = g and g:FindFirstChild("Characters")
                    local d1 = chars and chars:FindFirstChild(p1.Name)
                    local d2 = chars and chars:FindFirstChild(p2.Name)
                    if not d1 or not d2 then return end
                    local cv1 = d1:FindFirstChild("CharacterValues")
                    local cv2 = d2:FindFirstChild("CharacterValues")
                    if not cv1 or not cv2 then return end
                    local c1 = cv1:FindFirstChild("ConnectiveMagic")
                    local c2 = cv2:FindFirstChild("ConnectiveMagic")
                    if c1 and c2 and c1:IsA("ObjectValue") and c2:IsA("ObjectValue") and c1.Value == d2 and c2.Value == d1 then
                        immortalPairs[pairKey(p1.Name, p2.Name)] = {a = p1.Name, b = p2.Name}
                    end
                end)
            end
        end
    end
end
local function onEffects(...)
    local args = {...}
    local name = args[1]
    if name == "Connective Magic" then return end
    if name ~= "Med Arveno Som et Svar" then return end
    local id = args[2]
    local a3 = args[3]
    local a4 = args[4]
    if a3 == "End" then
        if type(id) == "string" and medCastingById[id] then
            local info = medCastingById[id]
            if info.casterName then medCastingByPlayer[info.casterName] = nil end
            if info.targetName then medCastingByPlayer[info.targetName] = nil end
            if info.casterName and info.targetName then immortalPairs[pairKey(info.casterName, info.targetName)] = {a = info.casterName, b = info.targetName} end
            medCastingById[id] = nil
        else
            markMedDoneForCurrentPairs()
        end
        for k,_ in pairs(medCastingByPlayer) do medCastingByPlayer[k] = nil end
        return
    end
    local casterName = getCharNameFromValue(a3)
    local targetName = getCharNameFromValue(a4)
    if not casterName or not targetName then return end
    if type(id) == "string" then medCastingById[id] = {casterName = casterName, targetName = targetName} end
    medCastingByPlayer[casterName] = true
    medCastingByPlayer[targetName] = true
end
pcall(function()
    local net = ReplicatedStorage:FindFirstChild("Network")
    local eff = net and net:FindFirstChild("Effects")
    if eff then getgenv().ESPEffectsConn = eff.OnClientEvent:Connect(onEffects) end
end)
local function getDexChar(plr)
    local gameFolder = workspace:FindFirstChild("Game")
    if not gameFolder then return nil end
    local chars = gameFolder:FindFirstChild("Characters")
    if not chars then return nil end
    local c = chars:FindFirstChild(plr.Name)
    if c then return c end
    return chars:FindFirstChild(plr.DisplayName)
end
local function getRealChar(plr) return plr.Character end
local function isInLobby(plr, char)
    local dex = getDexChar(plr)
    if not dex then return true end
    if not char then return true end
    local f = char:GetFullName():lower()
    if f:find("characterselection") or f:find("lobby") or f:find("selection") then return true end
    return false
end
local function getConnectiveTarget(plr)
    local dex = getDexChar(plr)
    if not dex then return nil end
    local cv = dex:FindFirstChild("CharacterValues")
    if not cv then return nil end
    local conn = cv:FindFirstChild("ConnectiveMagic")
    if conn and conn:IsA("ObjectValue") then return conn.Value end
    return nil
end
local function isConnectiveMutual(plr)
    local myDex = getDexChar(plr)
    if not myDex then return false end
    local target = getConnectiveTarget(plr)
    if target == nil then return false end
    local targetCV = target:FindFirstChild("CharacterValues")
    if not targetCV then return false end
    local back = targetCV:FindFirstChild("ConnectiveMagic")
    if not back or not back:IsA("ObjectValue") then return false end
    return back.Value == myDex
end
local function getImmortalPartner(plr)
    for _, pair in pairs(immortalPairs) do
        if pair.a == plr.Name then for _, other in ipairs(Players:GetPlayers()) do if other.Name == pair.b then return other end end
        elseif pair.b == plr.Name then for _, other in ipairs(Players:GetPlayers()) do if other.Name == pair.a then return other end end end
    end
    return nil
end
local function isLinkedBool(plr, gameChar) return getImmortalPartner(plr) ~= nil end
local function findLinkedPartner(plr) return getImmortalPartner(plr) end
local function isChannelOnly(plr)
    if isLinkedBool(plr) then return false end
    return isConnectiveMutual(plr)
end
local function isCastingMedArveno(plr, gameChar)
    if isLinkedBool(plr, gameChar) then return false end
    if medCastingByPlayer[plr.Name] then return true end
    if not gameChar then return false end
    local hum = gameChar:FindFirstChildOfClass("Humanoid") local anim = hum and hum:FindFirstChildOfClass("Animator")
    if anim then for _, track in ipairs(anim:GetPlayingAnimationTracks()) do local an = track.Animation and track.Animation.Name or "" local low = an:lower() if low:find("linking") or low:find("med arveno") or low:find("arveno") or low:find("som et svar") then return true end end end
    return false
end
local function isTrulyImmortal(plr, gameChar, isLinked, isCasting)
    if isCasting then return false end
    if not isLinked then return false end
    return true
end
local function resolveSpecies(plr, gameChar)
    local dex = getDexChar(plr)
    if dex and not isInLobby(plr, gameChar) then
        local cv = dex:FindFirstChild("CharacterValues")
        if cv then
            local sp = cv:FindFirstChild("Specie") or cv:FindFirstChild("Species") or cv:FindFirstChild("Race")
            if sp then local v = nil if sp:IsA("StringValue") then v = sp.Value elseif sp:IsA("ObjectValue") and sp.Value then v = tostring(sp.Value) end local c = cleanText(v) if c then return c end end
            for _, ch in ipairs(cv:GetDescendants()) do if ch.Name:lower()=="specie" or ch.Name:lower()=="species" then local v = readRawText(ch) or (ch:IsA("StringValue") and ch.Value or nil) local c = cleanText(v) if c then return c end end end
        end
        for k,v in pairs(dex:GetAttributes()) do local kl=k:lower() if kl=="specie" or kl=="species" or kl=="race" then local c=cleanText(tostring(v)) if c then return c end end end
    end
    if not gameChar or isInLobby(plr, gameChar) then return "?" end local cv=gameChar:FindFirstChild("CharacterValues") if cv then local sp=cv:FindFirstChild("Specie") or cv:FindFirstChild("Species") or cv:FindFirstChild("Race") if sp then local v=nil if sp:IsA("StringValue") then v=sp.Value elseif sp:IsA("ObjectValue") and sp.Value then v=tostring(sp.Value) end local c=cleanText(v) if c then return c end end for _, ch in ipairs(cv:GetDescendants()) do if ch.Name:lower()=="specie" or ch.Name:lower()=="species" then local v=readRawText(ch) or (ch:IsA("StringValue") and ch.Value or nil) local c=cleanText(v) if c then return c end end end end for k,v in pairs(gameChar:GetAttributes()) do local kl=k:lower() if kl=="specie" or kl=="species" or kl=="race" then local c=cleanText(tostring(v)) if c then return c end end end if plr.Team and plr.Team.Name then local c=cleanText(plr.Team.Name) if c and c~="?" then return c end end return "?"
end
local function resolveCharacterName(plr, gameChar)
    local dex = getDexChar(plr)
    if dex then
        if isInLobby(plr, gameChar) then return "?" end
        local a = dex:GetAttribute("CharacterName") if type(a)=="string" then local c=cleanText(a) if c then return c end end
        local cv = dex:FindFirstChild("CharacterValues") if cv then local cn=cv:FindFirstChild("CharacterName") or cv:FindFirstChild("Name") local t=readRawText(cn) if t then local c=cleanText(t) if c then return c end end end
    end
    if not gameChar then return "?" end
    if isInLobby(plr, gameChar) then return "?" end
    local a=gameChar:GetAttribute("CharacterName") if type(a)=="string" then local c=cleanText(a) if c then return c end end
    local cv=gameChar:FindFirstChild("CharacterValues") if cv then local cn=cv:FindFirstChild("CharacterName") or cv:FindFirstChild("Name") local t=readRawText(cn) if t then local c=cleanText(t) if c then return c end end end
    local head=gameChar:FindFirstChild("Head") if head then for _, fn in ipairs({"Info","UIs"}) do local uf=head:FindFirstChild(fn) if uf then local o=uf:FindFirstChild("CharacterName") local t=readRawText(o) if t then local c=cleanText(t) if c then return c end end end end end
    return "?"
end
local function setGameOverheadHidden(hide) if not hide then restoreAllGameUIs() return end local function hideOnModel(m) if not m then return end local head=m:FindFirstChild("Head") if head then for _, fn in ipairs({"Info","UIs"}) do local uo=head:FindFirstChild(fn) if uo then if uo:IsA("BillboardGui") or uo:IsA("SurfaceGui") then if hiddenGameUIs[uo]==nil then hiddenGameUIs[uo]=uo.Enabled end uo.Enabled=false else for _, ch in ipairs(uo:GetDescendants()) do if ch:IsA("BillboardGui") or ch:IsA("SurfaceGui") then if hiddenGameUIs[ch]==nil then hiddenGameUIs[ch]=ch.Enabled end ch.Enabled=false elseif ch:IsA("GuiObject") and ch.Visible then if hiddenGameUIs[ch]==nil then hiddenGameUIs[ch]=true end ch.Visible=false end end end end end for _, ch in ipairs(head:GetChildren()) do if ch:IsA("BillboardGui") and ch.Enabled then if hiddenGameUIs[ch]==nil then hiddenGameUIs[ch]=true end ch.Enabled=false end end end end for _, plr in ipairs(Players:GetPlayers()) do hideOnModel(getRealChar(plr)) end end

-- ============ ESP ONLY - LISTA ============
local function isInOnlyList(plr)
    for _, e in ipairs(getgenv().ESPOnlyList) do if e.user == plr.Name then return true end end
    return false
end
local function isPlayerTargeted(plr)
    if getgenv().ESPOnlyMode then return isInOnlyList(plr) end
    if getgenv().ESPEnabled then return true end
    return false
end
local function findPlayerForAdd(query)
    if not query or query:gsub("%s+","") == "" then return nil end
    local q = query:lower():gsub("^%s+",""):gsub("%s+$","")
    for _, plr in ipairs(Players:GetPlayers()) do
        local cn = resolveCharacterName(plr, getRealChar(plr))
        if cn and cn ~= "?" and cn:lower():find(q,1,true) then return plr end
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Name:lower():find(q,1,true) or plr.DisplayName:lower():find(q,1,true) then return plr end
    end
    return nil
end
local function shouldShowSelf(plr) if plr == LocalPlayer then return getgenv().ESPTest == true end return true end

-- ============ ESP STUFF - GRIMOIRE V66 ============
local stuffFolder = Instance.new("Folder") stuffFolder.Name="BillierxzStuff_Holders" stuffFolder.Parent=getParent()
local grimoireGui = nil
local GRIMOIRE_NAME = "Esther's Grimoire"
local function getFirstPart(inst)
    if not inst then return nil end
    if inst:IsA("BasePart") then return inst end
    if inst:IsA("Tool") then return inst:FindFirstChild("Handle") or inst:FindFirstChildWhichIsA("BasePart", true) end
    if inst:IsA("Model") then return inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true) end
    return inst:FindFirstChildWhichIsA("BasePart", true)
end
local function getInstancePos(inst)
    if not inst then return nil end
    local p = getFirstPart(inst)
    if p then return p.Position end
    return nil
end
-- Devuelve: pos, adornee, dondeEsta ("casa" / "mano" / "backpack"), ownerPlayer
local function getGrimoireTarget()
    -- 1. PRIORIDAD: EN LA MANO de alguien (Character) - tu ejemplo: character:FindFirstChild("Esther's Grimoire") + EquipTool
    for _, plr in ipairs(Players:GetPlayers()) do
        local char = plr.Character
        if char then
            local tool = char:FindFirstChild(GRIMOIRE_NAME)
            if tool then
                local pos = getInstancePos(tool)
                if pos then return pos, getFirstPart(tool), "mano", plr end
                -- Si el tool esta en mano pero aun no tiene Handle visible, usar el torso
                local root = char:FindFirstChild("HumanoidRootPart")
                if root then return root.Position, root, "mano", plr end
            end
        end
    end
    -- 2. EN EL BACKPACK de alguien - no esta en el mundo, asi que el ESP sigue al jugador
    for _, plr in ipairs(Players:GetPlayers()) do
        local bp = plr:FindFirstChild("Backpack")
        if bp and bp:FindFirstChild(GRIMOIRE_NAME) then
            local char = plr.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if root then return root.Position, root, "backpack", plr end
        end
    end
    -- 3. EN LA CASA - Workspace.Game.Map.Others.Buildings.Witch House.Esther's Grimoire
    local houseInst = nil
    pcall(function()
        local g = workspace:FindFirstChild("Game")
        local m = g and g:FindFirstChild("Map")
        local o = m and m:FindFirstChild("Others")
        local b = o and o:FindFirstChild("Buildings")
        local wh = b and (b:FindFirstChild("Witch House") or b:FindFirstChild("WitchHouse"))
        if wh then houseInst = wh:FindFirstChild(GRIMOIRE_NAME) end
        if not houseInst then
            for _, d in ipairs(workspace:GetDescendants()) do
                if d.Name == GRIMOIRE_NAME then
                    -- Que no sea un Tool dentro de un Character (ya lo revisamos arriba)
                    local isInChar = false
                    local anc = d.Parent
                    while anc do if anc:IsA("Model") and Players:GetPlayerFromCharacter(anc) then isInChar = true break end anc = anc.Parent end
                    if not isInChar then houseInst = d break end
                end
            end
        end
    end)
    if houseInst then
        local pos = getInstancePos(houseInst)
        if pos then return pos, getFirstPart(houseInst), "casa", nil end
    end
    return nil, nil, nil, nil
end

local espFolder=Instance.new("Folder") espFolder.Name="BillierxzESP_Holders" espFolder.Parent=getParent() local espObjects={}
local function addTextStroke(lbl,t) local st=Instance.new("UIStroke") st.Color=Color3.fromRGB(10,12,16) st.Thickness=t or 1.4 st.Transparency=0.15 st.Parent=lbl return st end
local function destroyPlayerESP(plr) local d=espObjects[plr] if d then if d.charConn then d.charConn:Disconnect() end if d.infoGui then d.infoGui:Destroy() end if d.dotGui then d.dotGui:Destroy() end espObjects[plr]=nil end end
local function setupPlayerESP(plr)
    destroyPlayerESP(plr)
    local infoGui=Instance.new("BillboardGui") infoGui.Name="ESP_Info_"..plr.Name infoGui.Size=UDim2.new(0,320,0,110) infoGui.SizeOffset=Vector2.new(0,0.5) infoGui.StudsOffsetWorldSpace=Vector3.new(0,3.35,0) infoGui.AlwaysOnTop=true infoGui.ResetOnSpawn=false infoGui.Enabled=false infoGui.Parent=espFolder
    local container=Instance.new("Frame") container.Size=UDim2.new(1,0,1,0) container.BackgroundTransparency=1 container.Parent=infoGui
    local layout=Instance.new("UIListLayout") layout.SortOrder=Enum.SortOrder.LayoutOrder layout.HorizontalAlignment=Enum.HorizontalAlignment.Center layout.VerticalAlignment=Enum.VerticalAlignment.Bottom layout.Padding=UDim.new(0,1) layout.Parent=container
    local topTag=Instance.new("TextLabel") topTag.LayoutOrder=1 topTag.Size=UDim2.new(1,0,0,14) topTag.BackgroundTransparency=1 topTag.Text="?" topTag.Font=Enum.Font.GothamBold topTag.TextSize=12 topTag.TextColor3=Color3.fromRGB(245,200,120) topTag.Parent=container addTextStroke(topTag,1.3)
    local nameLbl=Instance.new("TextLabel") nameLbl.LayoutOrder=2 nameLbl.Size=UDim2.new(1,0,0,16) nameLbl.BackgroundTransparency=1 nameLbl.RichText=true nameLbl.Text=string.format("%s (@%s)",plr.DisplayName,plr.Name) nameLbl.Font=Enum.Font.GothamBold nameLbl.TextSize=13 nameLbl.TextColor3=Color3.fromRGB(255,255,255) nameLbl.Parent=container addTextStroke(nameLbl,1.5)
    local roleLbl=Instance.new("TextLabel") roleLbl.LayoutOrder=3 roleLbl.Size=UDim2.new(1,0,0,14) roleLbl.BackgroundTransparency=1 roleLbl.Text="?" roleLbl.Font=Enum.Font.GothamBold roleLbl.TextSize=12 roleLbl.TextColor3=Color3.fromRGB(205,155,255) roleLbl.Parent=container addTextStroke(roleLbl,1.3)
    local conLbl=Instance.new("TextLabel") conLbl.LayoutOrder=4 conLbl.Size=UDim2.new(1,0,0,13) conLbl.BackgroundTransparency=1 conLbl.RichText=true conLbl.Text="" conLbl.Font=Enum.Font.GothamBold conLbl.TextSize=11 conLbl.TextColor3=Color3.fromRGB(255,255,255) conLbl.Parent=container addTextStroke(conLbl,1.2)
    local distLbl=Instance.new("TextLabel") distLbl.LayoutOrder=5 distLbl.Size=UDim2.new(1,0,0,14) distLbl.BackgroundTransparency=1 distLbl.Text="[0 m]" distLbl.Font=Enum.Font.GothamMedium distLbl.TextSize=12 distLbl.TextColor3=Color3.fromRGB(225,230,240) distLbl.Parent=container addTextStroke(distLbl,1.3)
    local hpLbl=Instance.new("TextLabel") hpLbl.LayoutOrder=6 hpLbl.Size=UDim2.new(1,0,0,15) hpLbl.BackgroundTransparency=1 hpLbl.Text="100 / 100 HP" hpLbl.Font=Enum.Font.GothamBold hpLbl.TextSize=12 hpLbl.TextColor3=Color3.fromRGB(55,225,100) hpLbl.Parent=container addTextStroke(hpLbl,1.4)
    local spacer=Instance.new("Frame") spacer.LayoutOrder=7 spacer.Size=UDim2.new(1,0,0,2) spacer.BackgroundTransparency=1 spacer.Parent=container
    local barBg=Instance.new("Frame") barBg.LayoutOrder=8 barBg.Size=UDim2.new(0,108,0,9) barBg.BackgroundColor3=Color3.fromRGB(16,20,26) barBg.BackgroundTransparency=0.15 barBg.BorderSizePixel=0 barBg.ClipsDescendants=true barBg.Parent=container Instance.new("UICorner",barBg).CornerRadius=UDim.new(1,0)
    local barStroke=Instance.new("UIStroke") barStroke.Color=Color3.fromRGB(8,10,14) barStroke.Thickness=1.5 barStroke.Parent=barBg
    local barFill=Instance.new("Frame") barFill.Size=UDim2.new(1,0,1,0) barFill.BackgroundColor3=Color3.fromRGB(55,225,100) barFill.BorderSizePixel=0 barFill.Parent=barBg Instance.new("UICorner",barFill).CornerRadius=UDim.new(1,0)
    local barGloss=Instance.new("UIGradient") barGloss.Rotation=90 barGloss.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(235,235,235)),ColorSequenceKeypoint.new(1,Color3.fromRGB(185,185,185))}) barGloss.Parent=barFill
    local dotGui=Instance.new("BillboardGui") dotGui.Name="ESP_Dot_"..plr.Name dotGui.Size=UDim2.new(0,22,0,22) dotGui.SizeOffset=Vector2.new(0,0) dotGui.StudsOffsetWorldSpace=Vector3.new(0,0,0) dotGui.AlwaysOnTop=true dotGui.ResetOnSpawn=false dotGui.Enabled=false dotGui.Parent=espFolder
    local dotFrame=Instance.new("Frame") dotFrame.AnchorPoint=Vector2.new(0.5,0.5) dotFrame.Position=UDim2.new(0.5,0,0.5,0) dotFrame.Size=UDim2.new(0,8,0,8) dotFrame.BackgroundColor3=Color3.fromRGB(255,255,255) dotFrame.BorderSizePixel=0 dotFrame.Parent=dotGui Instance.new("UICorner",dotFrame).CornerRadius=UDim.new(1,0)
    local dotStroke=Instance.new("UIStroke") dotStroke.Color=Color3.fromRGB(12,14,18) dotStroke.Thickness=1.5 dotStroke.Parent=dotFrame
    local data={infoGui=infoGui,dotGui=dotGui,dotFrame=dotFrame,dotStroke=dotStroke,topTag=topTag,nameLbl=nameLbl,roleLbl=roleLbl,conLbl=conLbl,distLbl=distLbl,hpLbl=hpLbl,barBg=barBg,barFill=barFill,barStroke=barStroke,lastHp=nil,lastPct=1,wasDead=false,cachedChar="?",cachedSpec="?",isImmortal=false,isLinked=false,isCasting=false,isChannel=false,linkPartner=nil,linkPartnerChar="?",linkPartnerUser="?",lastCharInstance=nil,lastTopText="",lastRoleText="",lastNameText="",lastDistText="",lastHpText="",lastConText="",charConn=nil}
    espObjects[plr]=data
    data.charConn=plr.CharacterAdded:Connect(function(nc)
        data.cachedChar="?" data.cachedSpec="?" data.lastCharInstance=nc data.lastTopText="" data.lastRoleText="" data.isLinked=false data.isCasting=false data.isChannel=false data.linkPartner=nil data.linkPartnerChar="?" data.linkPartnerUser="?" data.isImmortal=false
        for k,pair in pairs(immortalPairs) do if pair.a == plr.Name or pair.b == plr.Name then immortalPairs[k] = nil end end
    end)
    return data
end
for _, plr in ipairs(Players:GetPlayers()) do setupPlayerESP(plr) end
getgenv().ESPAddConn=Players.PlayerAdded:Connect(setupPlayerESP) getgenv().ESPRemConn=Players.PlayerRemoving:Connect(function(plr) destroyPlayerESP(plr) for k,pair in pairs(immortalPairs) do if pair.a == plr.Name or pair.b == plr.Name then immortalPairs[k] = nil end end end)

-- ============ GUI CON PESTAÑAS ============
local statusLbl1,statusLbl2 local mainFrame,mainOrbit,accentDot,statusBox,statusOrbit,titleGradEntry
local toggleBtn,toggleOrbit,toggleBar,toggleTextGrad
local testBtn,testOrbit,testBar,testTextGrad
local hideBtn,hideOrbit,hideBar,hideTextGrad
local dotBtn,dotOrbit,dotBar,dotTextGrad
local onlyToggleBtn,onlyToggleOrbit,onlyToggleBar,onlyToggleTextGrad
local stuffAllBtn,stuffAllOrbit,stuffAllBar,stuffAllTextGrad
local grimoireBtn,grimoireOrbit,grimoireBar,grimoireTextGrad
local searchOnlyBox,onlyListFrame,onlyListLayout
local tabBtns = {}
local bodyESP, bodyOnly, bodyStuff
local lastStatus1=""
local function triggerActionPulse(cc) pulseBoost=420 local th=getgenv().ESPEnabled and THEMES.ON or THEMES.OFF local fc=cc or th.main if mainOrbit and mainOrbit.stroke and mainOrbit.stroke.Parent then mainOrbit.stroke.Thickness=2.6 tweenObj(mainOrbit.stroke,TweenInfo.new(0.35,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Thickness=1.8}) end if accentDot and accentDot.Parent then accentDot.BackgroundColor3=Color3.fromRGB(255,255,255) accentDot.Size=UDim2.new(0,10,0,10) tweenObj(accentDot,TweenInfo.new(0.35,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{BackgroundColor3=fc,Size=UDim2.new(0,8,0,8)}) end if statusBox and statusBox.Parent then statusBox.BackgroundColor3=th.bg tweenObj(statusBox,TweenInfo.new(0.4,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundColor3=Color3.fromRGB(17,19,27)}) end end

local function refreshOnlyList()
    if not onlyListFrame then return end
    for _, ch in ipairs(onlyListFrame:GetChildren()) do if ch:IsA("Frame") then ch:Destroy() end end
    local y = 0
    for idx, entry in ipairs(getgenv().ESPOnlyList) do
        local plr = Players:FindFirstChild(entry.user)
        local charName = "?"
        if plr then charName = resolveCharacterName(plr, getRealChar(plr)) end
        if charName == "?" or charName == "" then charName = entry.user end
        local row = Instance.new("Frame") row.Size=UDim2.new(1,0,0,28) row.BackgroundColor3=Color3.fromRGB(18,20,30) row.BorderSizePixel=0 row.Parent=onlyListFrame Instance.new("UICorner",row).CornerRadius=UDim.new(0,6)
        local lbl = Instance.new("TextLabel") lbl.Position=UDim2.new(0,8,0,0) lbl.Size=UDim2.new(1,-110,1,0) lbl.BackgroundTransparency=1 lbl.Text=charName.." (@"..entry.user..")" lbl.Font=Enum.Font.GothamBold lbl.TextSize=11 lbl.TextColor3=Color3.fromRGB(240,245,255) lbl.TextXAlignment=Enum.TextXAlignment.Left lbl.TextTruncate=Enum.TextTruncate.AtEnd lbl.Parent=row
        local function mkBtn(txt, x, color)
            local b = Instance.new("TextButton") b.Position=UDim2.new(1,x,0.5,-10) b.Size=UDim2.new(0,20,0,20) b.BackgroundColor3=color b.Text=txt b.Font=Enum.Font.GothamBold b.TextSize=11 b.TextColor3=Color3.fromRGB(255,255,255) b.AutoButtonColor=false b.Parent=row Instance.new("UICorner",b).CornerRadius=UDim.new(0,5) return b
        end
        local upBtn = mkBtn("↑", -108, Color3.fromRGB(35,39,56))
        local downBtn = mkBtn("↓", -84, Color3.fromRGB(35,39,56))
        local editBtn = mkBtn("E", -60, Color3.fromRGB(45,75,125))
        local xBtn = mkBtn("X", -36, Color3.fromRGB(165,38,58))
        upBtn.MouseButton1Click:Connect(function() if idx > 1 then getgenv().ESPOnlyList[idx], getgenv().ESPOnlyList[idx-1] = getgenv().ESPOnlyList[idx-1], getgenv().ESPOnlyList[idx] refreshOnlyList() triggerActionPulse(THEMES.SEARCH.main) end end)
        downBtn.MouseButton1Click:Connect(function() if idx < #getgenv().ESPOnlyList then getgenv().ESPOnlyList[idx], getgenv().ESPOnlyList[idx+1] = getgenv().ESPOnlyList[idx+1], getgenv().ESPOnlyList[idx] refreshOnlyList() triggerActionPulse(THEMES.SEARCH.main) end end)
        editBtn.MouseButton1Click:Connect(function() getgenv().ESPOnlyEditing = idx if searchOnlyBox then searchOnlyBox.Text = entry.user searchOnlyBox:CaptureFocus() end end)
        xBtn.MouseButton1Click:Connect(function() table.remove(getgenv().ESPOnlyList, idx) refreshOnlyList() triggerActionPulse(THEMES.OFF.main) end)
        y = y + 32
    end
    onlyListFrame.CanvasSize = UDim2.new(0,0,0,math.max(0,y))
end

local function refreshVisualState()
    local isOn=getgenv().ESPEnabled local isTest=getgenv().ESPTest local isHide=getgenv().ESPHideGame local isDot=getgenv().ESPDot
    local isOnly=getgenv().ESPOnlyMode local isStuffAll=getgenv().ESPStuffAll local isGrim=getgenv().ESPStuffGrimoire
    local th=isOn and THEMES.ON or THEMES.OFF local tt=isTest and THEMES.TEST_ON or THEMES.SEARCH local ht=isHide and THEMES.HIDE_ON or THEMES.SEARCH local dt=isDot and THEMES.DOT_ON or THEMES.SEARCH
    if mainOrbit then mainOrbit.grad.Color=th.seq end if statusOrbit then statusOrbit.grad.Color=th.seq end
    if accentDot then tweenObj(accentDot,TweenInfo.new(0.25,Enum.EasingStyle.Quad),{BackgroundColor3=th.main}) end
    if titleGradEntry then titleGradEntry.grad.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(0.4,th.main),ColorSequenceKeypoint.new(0.75,th.sec),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))}) end
    for name, btn in pairs(tabBtns) do
        local active = (getgenv().ESPTab == name)
        tweenObj(btn,TweenInfo.new(0.2,Enum.EasingStyle.Quad),{BackgroundColor3=active and Color3.fromRGB(32,36,52) or Color3.fromRGB(18,20,30)})
        btn.TextColor3 = active and Color3.fromRGB(255,255,255) or Color3.fromRGB(155,165,190)
    end
    if bodyESP then bodyESP.Visible = (getgenv().ESPTab == "ESP") end
    if bodyOnly then bodyOnly.Visible = (getgenv().ESPTab == "ESP Only") end
    if bodyStuff then bodyStuff.Visible = (getgenv().ESPTab == "ESP Stuff") end
    if toggleBtn and toggleOrbit and toggleBar and toggleTextGrad then toggleOrbit.grad.Color=th.seq toggleOrbit.speed=isOn and 210 or 120 toggleBtn.Text=isOn and "ESP ALL: ON" or "ESP ALL: OFF" tweenObj(toggleBtn,TweenInfo.new(0.2,Enum.EasingStyle.Quad),{BackgroundColor3=th.bg}) tweenObj(toggleBar,TweenInfo.new(0.25,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{BackgroundColor3=th.main,Size=isOn and UDim2.new(0.65,0,0,2) or UDim2.new(0.25,0,0,2)}) toggleTextGrad.grad.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(0.5,th.main),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))}) end
    if testBtn and testOrbit and testBar and testTextGrad then testOrbit.grad.Color=tt.seq testOrbit.speed=isTest and 220 or 100 testBtn.Text=isTest and "Show esp in char: ON" or "Show esp in char: OFF" tweenObj(testBtn,TweenInfo.new(0.2,Enum.EasingStyle.Quad),{BackgroundColor3=isTest and THEMES.TEST_ON.bg or Color3.fromRGB(22,24,34)}) tweenObj(testBar,TweenInfo.new(0.25,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{BackgroundColor3=tt.main,Size=isTest and UDim2.new(0.65,0,0,2) or UDim2.new(0,0,0,2)}) testTextGrad.grad.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(0.5,tt.main),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))}) end
    if hideBtn and hideOrbit and hideBar and hideTextGrad then hideOrbit.grad.Color=ht.seq hideOrbit.speed=isHide and 220 or 100 hideBtn.Text=isHide and "TAGS: HIDE" or "TAGS: SHOW" tweenObj(hideBtn,TweenInfo.new(0.2,Enum.EasingStyle.Quad),{BackgroundColor3=isHide and THEMES.HIDE_ON.bg or Color3.fromRGB(22,24,34)}) tweenObj(hideBar,TweenInfo.new(0.25,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{BackgroundColor3=ht.main,Size=isHide and UDim2.new(0.65,0,0,2) or UDim2.new(0,0,0,2)}) hideTextGrad.grad.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(0.5,ht.main),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))}) end
    if dotBtn and dotOrbit and dotBar and dotTextGrad then dotOrbit.grad.Color=dt.seq dotOrbit.speed=isDot and 220 or 100 dotBtn.Text=isDot and "DOT: ON" or "DOT: OFF" tweenObj(dotBtn,TweenInfo.new(0.2,Enum.EasingStyle.Quad),{BackgroundColor3=isDot and THEMES.DOT_ON.bg or Color3.fromRGB(22,24,34)}) tweenObj(dotBar,TweenInfo.new(0.25,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{BackgroundColor3=dt.main,Size=isDot and UDim2.new(0.65,0,0,2) or UDim2.new(0,0,0,2)}) dotTextGrad.grad.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(0.5,dt.main),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))}) end
    if onlyToggleBtn and onlyToggleOrbit and onlyToggleBar and onlyToggleTextGrad then onlyToggleOrbit.grad.Color=isOnly and THEMES.ON.seq or THEMES.SEARCH.seq onlyToggleBtn.Text=isOnly and "ESP ONLY: ON" or "ESP ONLY: OFF" tweenObj(onlyToggleBtn,TweenInfo.new(0.2,Enum.EasingStyle.Quad),{BackgroundColor3=isOnly and THEMES.ON.bg or Color3.fromRGB(22,24,34)}) tweenObj(onlyToggleBar,TweenInfo.new(0.25,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{BackgroundColor3=isOnly and THEMES.ON.main or THEMES.SEARCH.main,Size=isOnly and UDim2.new(0.65,0,0,2) or UDim2.new(0,0,0,2)}) end
    if stuffAllBtn and stuffAllOrbit and stuffAllBar and stuffAllTextGrad then stuffAllOrbit.grad.Color=isStuffAll and THEMES.ON.seq or THEMES.SEARCH.seq stuffAllBtn.Text=isStuffAll and "STUFF ALL: ON" or "STUFF ALL: OFF" tweenObj(stuffAllBtn,TweenInfo.new(0.2,Enum.EasingStyle.Quad),{BackgroundColor3=isStuffAll and THEMES.ON.bg or Color3.fromRGB(22,24,34)}) tweenObj(stuffAllBar,TweenInfo.new(0.25,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{BackgroundColor3=isStuffAll and THEMES.ON.main or THEMES.SEARCH.main,Size=isStuffAll and UDim2.new(0.65,0,0,2) or UDim2.new(0,0,0,2)}) end
    if grimoireBtn and grimoireOrbit and grimoireBar and grimoireTextGrad then grimoireOrbit.grad.Color=isGrim and THEMES.SEARCH.seq or THEMES.SEARCH.seq grimoireBtn.Text=isGrim and "Esther's grimoire: ON" or "Esther's grimoire: OFF" tweenObj(grimoireBtn,TweenInfo.new(0.2,Enum.EasingStyle.Quad),{BackgroundColor3=isGrim and Color3.fromRGB(38,38,44) or Color3.fromRGB(22,24,34)}) tweenObj(grimoireBar,TweenInfo.new(0.25,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{BackgroundColor3=Color3.fromRGB(170,170,180),Size=isGrim and UDim2.new(0.65,0,0,2) or UDim2.new(0,0,0,2)}) end
    refreshOnlyList()
end

local function createGui()
    if getgenv().ESPClosed then return end local parent=getParent() if parent:FindFirstChild("BillierxzESPGui") then parent:FindFirstChild("BillierxzESPGui"):Destroy() end rotatingGradients={} shimmerGradients={} lastStatus1=""
    local gui=Instance.new("ScreenGui") gui.Name="BillierxzESPGui" gui.ResetOnSpawn=false gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling gui.Parent=parent
    local main=Instance.new("Frame") main.Name="MainCard" main.Size=UDim2.new(0,340,0,getgenv().ESPMin and 32 or 230) main.Position=getgenv().ESPPos main.BackgroundTransparency=1 main.BorderSizePixel=0 main.Active=true main.Parent=gui mainFrame=main Instance.new("UICorner",main).CornerRadius=UDim.new(0,10)
    local uiScale=Instance.new("UIScale") uiScale.Scale=0.85 uiScale.Parent=main tweenObj(uiScale,TweenInfo.new(0.32,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}) mainOrbit=attachOrbitLine(main,THEMES.ON.seq,1.8,130)
    local innerCard=Instance.new("Frame") innerCard.Name="InnerCard" innerCard.Size=UDim2.new(1,0,1,0) innerCard.BackgroundColor3=Color3.fromRGB(12,13,19) innerCard.BorderSizePixel=0 innerCard.ClipsDescendants=true innerCard.Parent=main Instance.new("UICorner",innerCard).CornerRadius=UDim.new(0,10)
    local mainBgGrad=Instance.new("UIGradient") mainBgGrad.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(22,24,36)),ColorSequenceKeypoint.new(1,Color3.fromRGB(10,11,16))}) mainBgGrad.Rotation=135 mainBgGrad.Parent=innerCard
    local header=Instance.new("Frame") header.Name="Header" header.Size=UDim2.new(1,0,0,32) header.BackgroundColor3=Color3.fromRGB(19,21,31) header.BorderSizePixel=0 header.Parent=innerCard Instance.new("UICorner",header).CornerRadius=UDim.new(0,10)
    local headerBottomFill=Instance.new("Frame") headerBottomFill.Position=UDim2.new(0,0,1,-10) headerBottomFill.Size=UDim2.new(1,0,0,10) headerBottomFill.BackgroundColor3=Color3.fromRGB(19,21,31) headerBottomFill.BorderSizePixel=0 headerBottomFill.Visible=not getgenv().ESPMin headerBottomFill.Parent=header
    local headerDivider=Instance.new("Frame") headerDivider.Position=UDim2.new(0,0,1,-1) headerDivider.Size=UDim2.new(1,0,0,1) headerDivider.BackgroundColor3=Color3.fromRGB(32,36,52) headerDivider.BorderSizePixel=0 headerDivider.Visible=not getgenv().ESPMin headerDivider.ZIndex=2 headerDivider.Parent=header
    local dragging,dragInput,dragStart,startPos
    header.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=true dragStart=input.Position startPos=main.Position input.Changed:Connect(function() if input.UserInputState==Enum.UserInputState.End then dragging=false getgenv().ESPPos=main.Position end end) end end)
    header.InputChanged:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch then dragInput=input end end)
    UIS.InputChanged:Connect(function(input) if input==dragInput and dragging then local delta=input.Position-dragStart main.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,startPos.Y.Scale,startPos.Y.Offset+delta.Y) end end)
    accentDot=Instance.new("Frame") accentDot.AnchorPoint=Vector2.new(0.5,0.5) accentDot.Position=UDim2.new(0,14,0.5,0) accentDot.Size=UDim2.new(0,8,0,8) accentDot.BackgroundColor3=THEMES.ON.main accentDot.BorderSizePixel=0 accentDot.ZIndex=2 accentDot.Parent=header Instance.new("UICorner",accentDot).CornerRadius=UDim.new(1,0)
    local title=Instance.new("TextLabel") title.Size=UDim2.new(1,-86,1,0) title.Position=UDim2.new(0,24,0,0) title.BackgroundTransparency=1 title.Text="by billierxz • Esp all stuffs "..getgenv().ESPVersion title.Font=Enum.Font.GothamBold title.TextSize=11 title.TextXAlignment=Enum.TextXAlignment.Left title.ZIndex=2 title.Parent=header titleGradEntry=attachTextGradient(title,THEMES.ON.seq,0.85)
    local function createTopBtn(text,posOffset,baseColor,hoverColor,orbitSeq) local btn=Instance.new("TextButton") btn.Size=UDim2.new(0,20,0,18) btn.Position=UDim2.new(1,posOffset,0.5,-9) btn.BackgroundColor3=baseColor btn.Text=text btn.Font=Enum.Font.GothamBold btn.TextSize=11 btn.AutoButtonColor=false btn.ZIndex=2 btn.Parent=header Instance.new("UICorner",btn).CornerRadius=UDim.new(0,5) local orbit=attachOrbitLine(btn,orbitSeq,1.2,120) attachTextGradient(btn,ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(205,215,235))}),0.4) btn.MouseEnter:Connect(function() orbit.speed=260 tweenObj(btn,TweenInfo.new(0.16),{BackgroundColor3=hoverColor}) end) btn.MouseLeave:Connect(function() orbit.speed=120 tweenObj(btn,TweenInfo.new(0.16),{BackgroundColor3=baseColor}) end) return btn end
    local btnMin=createTopBtn(getgenv().ESPMin and "+" or "-",-53,Color3.fromRGB(28,42,68),Color3.fromRGB(45,75,125),THEMES.SEARCH.seq) local btnX=createTopBtn("X",-27,Color3.fromRGB(68,24,34),Color3.fromRGB(165,38,58),THEMES.OFF.seq)
    local tabHolder=Instance.new("Frame") tabHolder.Position=UDim2.new(0,12,0,36) tabHolder.Size=UDim2.new(1,-24,0,26) tabHolder.BackgroundTransparency=1 tabHolder.Visible=not getgenv().ESPMin tabHolder.Parent=innerCard
    local function makeTab(name, x, w)
        local b=Instance.new("TextButton") b.Position=UDim2.new(0,x,0,0) b.Size=UDim2.new(0,w,1,0) b.BackgroundColor3=Color3.fromRGB(18,20,30) b.Text=name b.Font=Enum.Font.GothamBold b.TextSize=10 b.TextColor3=Color3.fromRGB(155,165,190) b.AutoButtonColor=false b.Parent=tabHolder Instance.new("UICorner",b).CornerRadius=UDim.new(0,6) attachOrbitLine(b,THEMES.SEARCH.seq,1.2,110) tabBtns[name]=b
        b.MouseButton1Click:Connect(function() getgenv().ESPTab=name refreshVisualState() triggerActionPulse(THEMES.SEARCH.main) end)
        return b
    end
    makeTab("ESP",0,92) makeTab("ESP Only",98,92) makeTab("ESP Stuff",196,120)
    bodyESP=Instance.new("Frame") bodyESP.Name="BodyESP" bodyESP.Position=UDim2.new(0,0,0,66) bodyESP.Size=UDim2.new(1,0,1,-66) bodyESP.BackgroundTransparency=1 bodyESP.Visible=(getgenv().ESPTab=="ESP") and not getgenv().ESPMin bodyESP.Parent=innerCard
    local row1=Instance.new("Frame") row1.Position=UDim2.new(0,12,0,6) row1.Size=UDim2.new(1,-24,0,28) row1.BackgroundTransparency=1 row1.Parent=bodyESP
    toggleBtn=Instance.new("TextButton") toggleBtn.Position=UDim2.new(0,0,0,0) toggleBtn.Size=UDim2.new(0.5,-3,1,0) toggleBtn.BackgroundColor3=THEMES.ON.bg toggleBtn.Text="ESP ALL: ON" toggleBtn.Font=Enum.Font.GothamBold toggleBtn.TextSize=10 toggleBtn.AutoButtonColor=false toggleBtn.Parent=row1 Instance.new("UICorner",toggleBtn).CornerRadius=UDim.new(0,6) toggleOrbit=attachOrbitLine(toggleBtn,THEMES.ON.seq,1.35,180) toggleTextGrad=attachTextGradient(toggleBtn,THEMES.ON.seq,0.7) toggleBar=Instance.new("Frame") toggleBar.AnchorPoint=Vector2.new(0.5,1) toggleBar.Position=UDim2.new(0.5,0,1,-2) toggleBar.Size=UDim2.new(0.65,0,0,2) toggleBar.BackgroundColor3=THEMES.ON.main toggleBar.BorderSizePixel=0 toggleBar.Parent=toggleBtn Instance.new("UICorner",toggleBar).CornerRadius=UDim.new(1,0)
    toggleBtn.MouseButton1Click:Connect(function()
        getgenv().ESPEnabled=not getgenv().ESPEnabled
        if getgenv().ESPEnabled then getgenv().ESPOnlyMode=false end
        refreshVisualState() triggerActionPulse()
    end)
    testBtn=Instance.new("TextButton") testBtn.Position=UDim2.new(0.5,3,0,0) testBtn.Size=UDim2.new(0.5,-3,1,0) testBtn.BackgroundColor3=Color3.fromRGB(22,24,34) testBtn.Text="Show esp in char: OFF" testBtn.Font=Enum.Font.GothamBold testBtn.TextSize=9 toggleTextGrad=attachTextGradient(testBtn,THEMES.SEARCH.seq,0.7) testBtn.AutoButtonColor=false testBtn.Parent=row1 Instance.new("UICorner",testBtn).CornerRadius=UDim.new(0,6) testOrbit=attachOrbitLine(testBtn,THEMES.SEARCH.seq,1.3,110) testBar=Instance.new("Frame") testBar.AnchorPoint=Vector2.new(0.5,1) testBar.Position=UDim2.new(0.5,0,1,-2) testBar.Size=UDim2.new(0,0,0,2) testBar.BackgroundColor3=THEMES.TEST_ON.main testBar.BorderSizePixel=0 testBar.Parent=testBtn Instance.new("UICorner",testBar).CornerRadius=UDim.new(1,0)
    testBtn.MouseButton1Click:Connect(function() getgenv().ESPTest=not getgenv().ESPTest refreshVisualState() triggerActionPulse(getgenv().ESPTest and THEMES.TEST_ON.main or THEMES.SEARCH.main) end)
    local row2=Instance.new("Frame") row2.Position=UDim2.new(0,12,0,40) row2.Size=UDim2.new(1,-24,0,28) row2.BackgroundTransparency=1 row2.Parent=bodyESP
    hideBtn=Instance.new("TextButton") hideBtn.Position=UDim2.new(0,0,0,0) hideBtn.Size=UDim2.new(0.5,-3,1,0) hideBtn.BackgroundColor3=Color3.fromRGB(22,24,34) hideBtn.Text="TAGS: SHOW" hideBtn.Font=Enum.Font.GothamBold hideBtn.TextSize=10 hideBtn.AutoButtonColor=false hideBtn.Parent=row2 Instance.new("UICorner",hideBtn).CornerRadius=UDim.new(0,6) hideOrbit=attachOrbitLine(hideBtn,THEMES.SEARCH.seq,1.3,110) hideTextGrad=attachTextGradient(hideBtn,THEMES.SEARCH.seq,0.7) hideBar=Instance.new("Frame") hideBar.AnchorPoint=Vector2.new(0.5,1) hideBar.Position=UDim2.new(0.5,0,1,-2) hideBar.Size=UDim2.new(0,0,0,2) hideBar.BackgroundColor3=THEMES.HIDE_ON.main hideBar.BorderSizePixel=0 hideBar.Parent=hideBtn Instance.new("UICorner",hideBar).CornerRadius=UDim.new(1,0) hideBtn.MouseButton1Click:Connect(function() getgenv().ESPHideGame=not getgenv().ESPHideGame setGameOverheadHidden(getgenv().ESPHideGame) refreshVisualState() triggerActionPulse(getgenv().ESPHideGame and THEMES.HIDE_ON.main or THEMES.SEARCH.main) end)
    dotBtn=Instance.new("TextButton") dotBtn.Position=UDim2.new(0.5,3,0,0) dotBtn.Size=UDim2.new(0.5,-3,1,0) dotBtn.BackgroundColor3=Color3.fromRGB(22,24,34) dotBtn.Text="DOT: ON" dotBtn.Font=Enum.Font.GothamBold dotBtn.TextSize=10 dotBtn.AutoButtonColor=false dotBtn.Parent=row2 Instance.new("UICorner",dotBtn).CornerRadius=UDim.new(0,6) dotOrbit=attachOrbitLine(dotBtn,THEMES.SEARCH.seq,1.3,110) dotTextGrad=attachTextGradient(dotBtn,THEMES.SEARCH.seq,0.7) dotBar=Instance.new("Frame") dotBar.AnchorPoint=Vector2.new(0.5,1) dotBar.Position=UDim2.new(0.5,0,1,-2) dotBar.Size=UDim2.new(0,0,0,2) dotBar.BackgroundColor3=THEMES.DOT_ON.main dotBar.BorderSizePixel=0 dotBar.Parent=dotBtn Instance.new("UICorner",dotBar).CornerRadius=UDim.new(1,0) dotBtn.MouseButton1Click:Connect(function() getgenv().ESPDot=not getgenv().ESPDot refreshVisualState() triggerActionPulse(THEMES.DOT_ON.main) end)
    statusBox=Instance.new("Frame") statusBox.Position=UDim2.new(0,12,0,76) statusBox.Size=UDim2.new(1,-24,0,30) statusBox.BackgroundColor3=Color3.fromRGB(17,19,27) statusBox.BorderSizePixel=0 statusBox.Parent=bodyESP Instance.new("UICorner",statusBox).CornerRadius=UDim.new(0,6) statusOrbit=attachOrbitLine(statusBox,THEMES.ON.seq,1.25,100)
    statusLbl1=Instance.new("TextLabel") statusLbl1.Position=UDim2.new(0,8,0,2) statusLbl1.Size=UDim2.new(1,-16,0,13) statusLbl1.BackgroundTransparency=1 statusLbl1.Text="ESP ACTIVO • Mostrando todos" statusLbl1.Font=Enum.Font.Code statusLbl1.TextSize=10 statusLbl1.TextXAlignment=Enum.TextXAlignment.Left statusLbl1.TextTruncate=Enum.TextTruncate.AtEnd statusLbl1.Parent=statusBox
    statusLbl2=Instance.new("TextLabel") statusLbl2.Position=UDim2.new(0,8,0,15) statusLbl2.Size=UDim2.new(1,-16,0,12) statusLbl2.BackgroundTransparency=1 statusLbl2.Text="[G] ESP | [T] Show | [H] Tags | [J] Punto | [K] GUI" statusLbl2.Font=Enum.Font.Code statusLbl2.TextSize=9 statusLbl2.TextColor3=Color3.fromRGB(155,165,190) statusLbl2.TextXAlignment=Enum.TextXAlignment.Left statusLbl2.Parent=statusBox
    bodyOnly=Instance.new("Frame") bodyOnly.Name="BodyOnly" bodyOnly.Position=UDim2.new(0,0,0,66) bodyOnly.Size=UDim2.new(1,0,1,-66) bodyOnly.BackgroundTransparency=1 bodyOnly.Visible=(getgenv().ESPTab=="ESP Only") and not getgenv().ESPMin bodyOnly.Parent=innerCard
    onlyToggleBtn=Instance.new("TextButton") onlyToggleBtn.Position=UDim2.new(0,12,0,6) onlyToggleBtn.Size=UDim2.new(1,-24,0,28) onlyToggleBtn.BackgroundColor3=Color3.fromRGB(22,24,34) onlyToggleBtn.Text="ESP ONLY: OFF" onlyToggleBtn.Font=Enum.Font.GothamBold onlyToggleBtn.TextSize=10 onlyToggleBtn.AutoButtonColor=false onlyToggleBtn.Parent=bodyOnly Instance.new("UICorner",onlyToggleBtn).CornerRadius=UDim.new(0,6) onlyToggleOrbit=attachOrbitLine(onlyToggleBtn,THEMES.SEARCH.seq,1.35,180) onlyToggleTextGrad=attachTextGradient(onlyToggleBtn,THEMES.SEARCH.seq,0.7) onlyToggleBar=Instance.new("Frame") onlyToggleBar.AnchorPoint=Vector2.new(0.5,1) onlyToggleBar.Position=UDim2.new(0.5,0,1,-2) onlyToggleBar.Size=UDim2.new(0,0,0,2) onlyToggleBar.BackgroundColor3=THEMES.ON.main onlyToggleBar.BorderSizePixel=0 onlyToggleBar.Parent=onlyToggleBtn Instance.new("UICorner",onlyToggleBar).CornerRadius=UDim.new(1,0)
    onlyToggleBtn.MouseButton1Click:Connect(function()
        getgenv().ESPOnlyMode=not getgenv().ESPOnlyMode
        if getgenv().ESPOnlyMode then getgenv().ESPEnabled=false end
        refreshVisualState() triggerActionPulse(getgenv().ESPOnlyMode and THEMES.ON.main or THEMES.SEARCH.main)
    end)
    local searchHolder=Instance.new("Frame") searchHolder.Position=UDim2.new(0,12,0,40) searchHolder.Size=UDim2.new(1,-24,0,28) searchHolder.BackgroundColor3=Color3.fromRGB(18,20,30) searchHolder.BorderSizePixel=0 searchHolder.Parent=bodyOnly Instance.new("UICorner",searchHolder).CornerRadius=UDim.new(0,6) attachOrbitLine(searchHolder,THEMES.SEARCH.seq,1.25,110)
    searchOnlyBox=Instance.new("TextBox") searchOnlyBox.Position=UDim2.new(0,9,0,0) searchOnlyBox.Size=UDim2.new(1,-70,1,0) searchOnlyBox.BackgroundTransparency=1 searchOnlyBox.Text="" searchOnlyBox.PlaceholderText="Buscar: nora, user..." searchOnlyBox.PlaceholderColor3=Color3.fromRGB(105,115,140) searchOnlyBox.TextColor3=Color3.fromRGB(240,245,255) searchOnlyBox.Font=Enum.Font.Code searchOnlyBox.TextSize=11 searchOnlyBox.TextXAlignment=Enum.TextXAlignment.Left searchOnlyBox.ClearTextOnFocus=false searchOnlyBox.Parent=searchHolder
    local addBtn=Instance.new("TextButton") addBtn.Position=UDim2.new(1,-56,0.5,-11) addBtn.Size=UDim2.new(0,48,0,22) addBtn.BackgroundColor3=Color3.fromRGB(0,155,100) addBtn.Text="Añadir" addBtn.Font=Enum.Font.GothamBold addBtn.TextSize=10 addBtn.TextColor3=Color3.fromRGB(255,255,255) addBtn.AutoButtonColor=false addBtn.Parent=searchHolder Instance.new("UICorner",addBtn).CornerRadius=UDim.new(0,5)
    local function doAdd()
        local q = searchOnlyBox.Text
        local plr = findPlayerForAdd(q)
        if not plr then searchOnlyBox.Text="" return end
        if getgenv().ESPOnlyEditing then
            local idx = getgenv().ESPOnlyEditing
            if getgenv().ESPOnlyList[idx] then getgenv().ESPOnlyList[idx] = {user = plr.Name} end
            getgenv().ESPOnlyEditing = nil
        else
            local exists = false for _, e in ipairs(getgenv().ESPOnlyList) do if e.user == plr.Name then exists=true break end end
            if not exists then table.insert(getgenv().ESPOnlyList, {user = plr.Name}) end
        end
        searchOnlyBox.Text=""
        refreshVisualState() triggerActionPulse(THEMES.ON.main)
    end
    addBtn.MouseButton1Click:Connect(doAdd)
    searchOnlyBox.FocusLost:Connect(function(enter) if enter then doAdd() end end)
    onlyListFrame=Instance.new("ScrollingFrame") onlyListFrame.Position=UDim2.new(0,12,0,74) onlyListFrame.Size=UDim2.new(1,-24,0,78) onlyListFrame.BackgroundTransparency=1 onlyListFrame.BorderSizePixel=0 onlyListFrame.ScrollBarThickness=4 onlyListFrame.CanvasSize=UDim2.new(0,0,0,0) onlyListFrame.Parent=bodyOnly
    onlyListLayout=Instance.new("UIListLayout") onlyListLayout.SortOrder=Enum.SortOrder.LayoutOrder onlyListLayout.Padding=UDim.new(0,4) onlyListLayout.Parent=onlyListFrame
    bodyStuff=Instance.new("Frame") bodyStuff.Name="BodyStuff" bodyStuff.Position=UDim2.new(0,0,0,66) bodyStuff.Size=UDim2.new(1,0,1,-66) bodyStuff.BackgroundTransparency=1 bodyStuff.Visible=(getgenv().ESPTab=="ESP Stuff") and not getgenv().ESPMin bodyStuff.Parent=innerCard
    stuffAllBtn=Instance.new("TextButton") stuffAllBtn.Position=UDim2.new(0,12,0,6) stuffAllBtn.Size=UDim2.new(1,-24,0,28) stuffAllBtn.BackgroundColor3=Color3.fromRGB(22,24,34) stuffAllBtn.Text="STUFF ALL: OFF" stuffAllBtn.Font=Enum.Font.GothamBold stuffAllBtn.TextSize=10 stuffAllBtn.AutoButtonColor=false stuffAllBtn.Parent=bodyStuff Instance.new("UICorner",stuffAllBtn).CornerRadius=UDim.new(0,6) stuffAllOrbit=attachOrbitLine(stuffAllBtn,THEMES.ON.seq,1.35,180) stuffAllTextGrad=attachTextGradient(stuffAllBtn,THEMES.ON.seq,0.7) stuffAllBar=Instance.new("Frame") stuffAllBar.AnchorPoint=Vector2.new(0.5,1) stuffAllBar.Position=UDim2.new(0.5,0,1,-2) stuffAllBar.Size=UDim2.new(0.65,0,0,2) stuffAllBar.BackgroundColor3=THEMES.ON.main stuffAllBar.BorderSizePixel=0 stuffAllBar.Parent=stuffAllBtn Instance.new("UICorner",stuffAllBar).CornerRadius=UDim.new(1,0)
    stuffAllBtn.MouseButton1Click:Connect(function()
        getgenv().ESPStuffAll=not getgenv().ESPStuffAll
        getgenv().ESPStuffGrimoire=getgenv().ESPStuffAll
        refreshVisualState() triggerActionPulse(THEMES.ON.main)
    end)
    grimoireBtn=Instance.new("TextButton") grimoireBtn.Position=UDim2.new(0,12,0,40) grimoireBtn.Size=UDim2.new(1,-24,0,28) grimoireBtn.BackgroundColor3=Color3.fromRGB(22,24,34) grimoireBtn.Text="Esther's grimoire: OFF" grimoireBtn.Font=Enum.Font.GothamBold grimoireBtn.TextSize=10 grimoireBtn.AutoButtonColor=false grimoireBtn.Parent=bodyStuff Instance.new("UICorner",grimoireBtn).CornerRadius=UDim.new(0,6) grimoireOrbit=attachOrbitLine(grimoireBtn,THEMES.SEARCH.seq,1.3,110) grimoireTextGrad=attachTextGradient(grimoireBtn,THEMES.SEARCH.seq,0.7) grimoireBar=Instance.new("Frame") grimoireBar.AnchorPoint=Vector2.new(0.5,1) grimoireBar.Position=UDim2.new(0.5,0,1,-2) grimoireBar.Size=UDim2.new(0,0,0,2) grimoireBar.BackgroundColor3=Color3.fromRGB(170,170,180) grimoireBar.BorderSizePixel=0 grimoireBar.Parent=grimoireBtn Instance.new("UICorner",grimoireBar).CornerRadius=UDim.new(1,0)
    grimoireBtn.MouseButton1Click:Connect(function()
        getgenv().ESPStuffGrimoire=not getgenv().ESPStuffGrimoire
        refreshVisualState() triggerActionPulse(Color3.fromRGB(170,170,180))
    end)
    local stuffInfo=Instance.new("TextLabel") stuffInfo.Position=UDim2.new(0,12,0,74) stuffInfo.Size=UDim2.new(1,-24,0,28) stuffInfo.BackgroundTransparency=1 stuffInfo.Text="Grimoire: nombre + metros" stuffInfo.Font=Enum.Font.Code stuffInfo.TextSize=9 stuffInfo.TextColor3=Color3.fromRGB(155,165,190) stuffInfo.TextXAlignment=Enum.TextXAlignment.Left stuffInfo.Parent=bodyStuff
    btnMin.MouseButton1Click:Connect(function() getgenv().ESPMin=not getgenv().ESPMin if getgenv().ESPMin then btnMin.Text="+" bodyESP.Visible=false bodyOnly.Visible=false bodyStuff.Visible=false tabHolder.Visible=false headerBottomFill.Visible=false headerDivider.Visible=false tweenObj(main,TweenInfo.new(0.25,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Size=UDim2.new(0,340,0,32)}) else btnMin.Text="-" headerBottomFill.Visible=true headerDivider.Visible=true tabHolder.Visible=true tweenObj(main,TweenInfo.new(0.28,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Size=UDim2.new(0,340,0,230)}) task.delay(0.08,function() if not getgenv().ESPMin then refreshVisualState() end end) end end)
    btnX.MouseButton1Click:Connect(function() getgenv().ESPClosed=true if getgenv().ESPRenderConn then getgenv().ESPRenderConn:Disconnect() end if getgenv().ESPInputConn then getgenv().ESPInputConn:Disconnect() end if getgenv().ESPAddConn then getgenv().ESPAddConn:Disconnect() end if getgenv().ESPRemConn then getgenv().ESPRemConn:Disconnect() end if getgenv().ESPEffectsConn then getgenv().ESPEffectsConn:Disconnect() end if getgenv().ESPWatch then task.cancel(getgenv().ESPWatch) end if getgenv().ESPMetaThread then task.cancel(getgenv().ESPMetaThread) end clearAllESPVisuals() gui:Destroy() end)
    getgenv().ESPInputConn=UIS.InputBegan:Connect(function(i,gameProcessed)
        if searchOnlyBox and searchOnlyBox:IsFocused() then return end
        if gameProcessed then return end
        if i.KeyCode==Enum.KeyCode.G then getgenv().ESPEnabled=not getgenv().ESPEnabled if getgenv().ESPEnabled then getgenv().ESPOnlyMode=false end refreshVisualState() triggerActionPulse()
        elseif i.KeyCode==Enum.KeyCode.T then getgenv().ESPTest=not getgenv().ESPTest refreshVisualState() triggerActionPulse(getgenv().ESPTest and THEMES.TEST_ON.main or THEMES.SEARCH.main)
            if not getgenv().ESPTest then local myData = espObjects[LocalPlayer] if myData then myData.infoGui.Enabled=false myData.dotGui.Enabled=false end end
        elseif i.KeyCode==Enum.KeyCode.H then getgenv().ESPHideGame=not getgenv().ESPHideGame setGameOverheadHidden(getgenv().ESPHideGame) refreshVisualState() triggerActionPulse(getgenv().ESPHideGame and THEMES.HIDE_ON.main or THEMES.SEARCH.main)
        elseif i.KeyCode==Enum.KeyCode.J then getgenv().ESPDot=not getgenv().ESPDot refreshVisualState() triggerActionPulse(THEMES.DOT_ON.main)
        elseif i.KeyCode==Enum.KeyCode.K then if main.Visible then local hideT=tweenObj(uiScale,TweenInfo.new(0.16,Enum.EasingStyle.Quad),{Scale=0.85}) hideT.Completed:Connect(function() if uiScale.Scale<=0.86 then main.Visible=false end end) else main.Visible=true uiScale.Scale=0.85 tweenObj(uiScale,TweenInfo.new(0.22,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}) end end
    end)
    refreshVisualState() return gui
end
createGui()
getgenv().ESPMetaThread=task.spawn(function()
    while true do task.wait(0.12) if getgenv().ESPClosed then break end if getgenv().ESPHideGame then pcall(setGameOverheadHidden,true) end
        for plr, data in pairs(espObjects) do
            if getgenv().ESPClosed then break end if not isPlayerTargeted(plr) then continue end
            local gameChar=getRealChar(plr) if not gameChar then data.cachedChar="?" continue end
            if isInLobby(plr, gameChar) then data.cachedChar="?" data.isLinked=false data.isImmortal=false data.isCasting=false data.isChannel=false continue end
            if data.lastCharInstance~=gameChar then data.lastCharInstance=gameChar data.cachedChar="?" data.cachedSpec="?" data.lastTopText="" data.lastRoleText="" end
            local cn=resolveCharacterName(plr, gameChar)
            if cn and cn~="?" then data.cachedChar=cn else data.cachedChar="?" continue end
            local sp=resolveSpecies(plr, gameChar) if sp and sp~="?" and sp~="" then data.cachedSpec=sp end
            local linkedNow = isLinkedBool(plr, gameChar)
            data.isLinked = linkedNow
            data.isChannel = (not linkedNow) and isChannelOnly(plr)
            data.isCasting = isCastingMedArveno(plr, gameChar)
            if linkedNow then local partner=findLinkedPartner(plr) if partner then data.linkPartner=partner local pc=getRealChar(partner) data.linkPartnerChar=resolveCharacterName(partner, pc) data.linkPartnerUser=partner.Name else data.linkPartner=nil data.linkPartnerChar="?" data.linkPartnerUser="?" end else data.linkPartner=nil data.linkPartnerChar="?" data.linkPartnerUser="?" end
            data.isImmortal = isTrulyImmortal(plr, gameChar, data.isLinked, data.isCasting)
        end
    end
end)
getgenv().ESPRenderConn=RunService.RenderStepped:Connect(function(dt)
    if getgenv().ESPClosed then return end if pulseBoost>0 then pulseBoost=math.max(0,pulseBoost-dt*950) end
    for _, item in ipairs(rotatingGradients) do if item.grad and item.grad.Parent then item.grad.Rotation=(item.grad.Rotation+(item.speed+pulseBoost)*dt)%360 end end
    local now=tick() for _, item in ipairs(shimmerGradients) do if item.grad and item.grad.Parent then local wave=math.sin(now*item.speed*2+item.phase)*0.45 item.grad.Offset=Vector2.new(wave,0) end end
    local myGameChar=getRealChar(LocalPlayer) local myRoot=myGameChar and (myGameChar:FindFirstChild("HumanoidRootPart") or myGameChar.PrimaryPart) local visibleCount=0
    for plr, data in pairs(espObjects) do
        local gameChar=getRealChar(plr) local root=gameChar and (gameChar:FindFirstChild("HumanoidRootPart") or gameChar.PrimaryPart) local torso=gameChar and (gameChar:FindFirstChild("UpperTorso") or gameChar:FindFirstChild("Torso") or gameChar:FindFirstChild("HumanoidRootPart")) local hum=gameChar and gameChar:FindFirstChildOfClass("Humanoid")
        local showESP = (getgenv().ESPEnabled or getgenv().ESPOnlyMode) and gameChar and root and torso and hum and isPlayerTargeted(plr) and shouldShowSelf(plr) and not isInLobby(plr, gameChar) and data.cachedChar~="?" and data.cachedChar~=""
        if showESP then
            visibleCount=visibleCount+1 if data.infoGui.Adornee~=root then data.infoGui.Adornee=root end data.infoGui.SizeOffset=Vector2.new(0,0.5) data.infoGui.StudsOffsetWorldSpace=Vector3.new(0,3.35,0) data.infoGui.Enabled=true
            if getgenv().ESPDot then if data.dotGui.Adornee~=torso then data.dotGui.Adornee=torso end data.dotGui.SizeOffset=Vector2.new(0,0) data.dotGui.StudsOffsetWorldSpace=Vector3.new(0,0,0) data.dotGui.Enabled=true else data.dotGui.Enabled=false end
            if data.lastTopText~=data.cachedChar then data.topTag.Text=data.cachedChar data.lastTopText=data.cachedChar end
            if data.lastRoleText~=data.cachedSpec then data.roleLbl.Text=data.cachedSpec data.lastRoleText=data.cachedSpec end
            local newCon=""
            if data.isLinked and data.linkPartner then local pc=data.linkPartnerChar or "?" if pc=="?" or pc=="" then pc=data.linkPartner.DisplayName end newCon=string.format('<font color="#64D8FF">linked with %s (@%s)</font>',pc,data.linkPartnerUser) if data.isImmortal then newCon=newCon..' • <font color="#FFD54F">inmortal</font>' end
            elseif data.isLinked then newCon='<font color="#64D8FF">linked</font>' if data.isImmortal then newCon=newCon..' • <font color="#FFD54F">inmortal</font>' end
            elseif data.isCasting then newCon='<font color="#FFB84D">haciendo Med Arveno...</font>'
            elseif data.isChannel then newCon='<font color="#AAAAAA">With channel</font>'
            elseif data.isImmortal then newCon='<font color="#FFD54F">inmortal</font>' end
            if data.lastConText~=newCon then data.conLbl.Text=newCon data.lastConText=newCon end
            local isDead=(hum.Health<=0) or (hum:GetState()==Enum.HumanoidStateType.Dead) local newNameText if isDead then newNameText=string.format('<font color="#FF5A6E">RIP</font> (@%s)',plr.Name) else newNameText=string.format("%s (@%s)",plr.DisplayName,plr.Name) end if data.lastNameText~=newNameText then data.nameLbl.Text=newNameText data.lastNameText=newNameText end
            if isDead then if not data.wasDead then data.wasDead=true tweenObj(data.dotFrame,TweenInfo.new(0.25,Enum.EasingStyle.Quad),{BackgroundColor3=Color3.fromRGB(255,45,65)}) tweenObj(data.dotStroke,TweenInfo.new(0.25,Enum.EasingStyle.Quad),{Color=Color3.fromRGB(255,130,145)}) end local pw=(math.sin(now*7.5)+1)*0.5 local px=8+pw*5 data.dotFrame.Size=UDim2.new(0,px,0,px) data.dotFrame.BackgroundColor3=Color3.fromRGB(255,40,60):Lerp(Color3.fromRGB(255,110,125),pw*0.45) data.dotStroke.Thickness=1.4+pw*0.9 else if data.wasDead then data.wasDead=false tweenObj(data.dotFrame,TweenInfo.new(0.25,Enum.EasingStyle.Quad),{BackgroundColor3=Color3.fromRGB(255,255,255),Size=UDim2.new(0,8,0,8)}) tweenObj(data.dotStroke,TweenInfo.new(0.25,Enum.EasingStyle.Quad),{Color=Color3.fromRGB(12,14,18),Thickness=1.5}) end end
            local studs=myRoot and (myRoot.Position-root.Position).Magnitude or 0 local meters=math.floor(studs*STUD_TO_METERS+0.5) local newDist=string.format("[%d m]",meters) if data.lastDistText~=newDist then data.distLbl.Text=newDist data.lastDistText=newDist end
            local hp=math.max(0,hum.Health) local maxHp=math.max(1,hum.MaxHealth) local pct=math.clamp(hp/maxHp,0,1) local hpCol=getHPColor(pct) local newHpText=string.format("%d / %d HP",math.floor(hp+0.5),math.floor(maxHp+0.5)) if data.lastHpText~=newHpText then data.hpLbl.Text=newHpText data.lastHpText=newHpText end data.hpLbl.TextColor3=hpCol
            if math.abs(pct-data.lastPct)>0.01 then if data.lastHp and hp<data.lastHp then data.barStroke.Color=Color3.fromRGB(255,70,90) tweenObj(data.barStroke,TweenInfo.new(0.35,Enum.EasingStyle.Quad),{Color=Color3.fromRGB(8,10,14)}) end data.lastPct=pct data.barFill.Size=UDim2.new(pct,0,1,0) data.barFill.BackgroundColor3=hpCol else data.barFill.BackgroundColor3=hpCol end data.lastHp=hp
        else data.infoGui.Enabled=false data.dotGui.Enabled=false end
    end
    -- ESP STUFF - Grimoire V66: SIN LIMITE + SIGUE MANO / BACKPACK / CASA
    if getgenv().ESPStuffGrimoire then
        local pos, adornee, donde, owner = getGrimoireTarget()
        if pos and adornee and myRoot then
            if not grimoireGui then
                grimoireGui=Instance.new("BillboardGui") grimoireGui.Name="ESP_Grimoire" grimoireGui.Size=UDim2.new(0,220,0,30) grimoireGui.StudsOffsetWorldSpace=Vector3.new(0,2,0) grimoireGui.AlwaysOnTop=true grimoireGui.LightInfluence=0 grimoireGui.MaxDistance=math.huge grimoireGui.ResetOnSpawn=false grimoireGui.Parent=stuffFolder
                local l1=Instance.new("TextLabel") l1.Name="Name" l1.Size=UDim2.new(1,0,0,15) l1.BackgroundTransparency=1 l1.Text="Esther's grimoire" l1.Font=Enum.Font.GothamBold l1.TextSize=12 l1.TextColor3=Color3.fromRGB(170,170,180) l1.Parent=grimoireGui local st=Instance.new("UIStroke") st.Color=Color3.fromRGB(10,12,16) st.Thickness=1.4 st.Parent=l1
                local l2=Instance.new("TextLabel") l2.Name="Dist" l2.Position=UDim2.new(0,0,0,15) l2.Size=UDim2.new(1,0,0,14) l2.BackgroundTransparency=1 l2.Text="[0 m]" l2.Font=Enum.Font.GothamMedium l2.TextSize=12 l2.TextColor3=Color3.fromRGB(225,230,240) l2.Parent=grimoireGui local st2=Instance.new("UIStroke") st2.Color=Color3.fromRGB(10,12,16) st2.Thickness=1.3 st2.Parent=l2
            end
            -- Esto es lo que hace que se quite de la casa y se vaya a la mano / backpack:
            -- cada frame cambia el Adornee al lugar donde esta AHORA
            if grimoireGui.Adornee ~= adornee then grimoireGui.Adornee = adornee end
            grimoireGui.MaxDistance = math.huge
            grimoireGui.Enabled = true
            local meters = math.floor((myRoot.Position - pos).Magnitude * STUD_TO_METERS + 0.5)
            local dl = grimoireGui:FindFirstChild("Dist") if dl then dl.Text = string.format("[%d m]", meters) end
            local nl = grimoireGui:FindFirstChild("Name") if nl then if donde == "mano" and owner then nl.Text = "Esther's grimoire (@"..owner.Name..")" elseif donde == "backpack" and owner then nl.Text = "Esther's grimoire (backpack @"..owner.Name..")" else nl.Text = "Esther's grimoire" end end
        else
            if grimoireGui then grimoireGui.Enabled = false end
        end
    else
        if grimoireGui then grimoireGui.Enabled = false end
    end
    if statusLbl1 and statusLbl1.Parent then
        local mode = getgenv().ESPOnlyMode and "SOLO LISTA ("..#getgenv().ESPOnlyList..")" or (getgenv().ESPEnabled and "Todos" or "Apagado")
        local tt=getgenv().ESPTest and " [SHOW CHAR]" or "" local dt=getgenv().ESPDot and "" or " [SIN PUNTO]"
        local ss = (getgenv().ESPEnabled or getgenv().ESPOnlyMode) and string.format("ACTIVO (%d)%s%s • %s",visibleCount,tt,dt,mode) or "DESACTIVADO • Prende ESP ALL o ESP ONLY"
        if lastStatus1~=ss then statusLbl1.Text=ss statusLbl1.TextColor3=(getgenv().ESPEnabled or getgenv().ESPOnlyMode) and THEMES.ON.main or THEMES.OFF.main lastStatus1=ss end
    end
end)
getgenv().ESPWatch=task.spawn(function() while true do task.wait(3) if getgenv().ESPClosed then break end if not getParent():FindFirstChild("BillierxzESPGui") then pcall(createGui) end end end)
