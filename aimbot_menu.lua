-- Script Aimbot com Menu Moderno
-- GTA RP Mobile - Rio Rise
-- By: vitordanielniel41-svg

local aimbot = {
    enabled = false,
    fov = 100,
    smoothness = 0.5,
    target = nil,
    menuOpen = false,
    espEnabled = {
        box = false,
        line = false,
        names = false
    }
}

-- Configurações de cores
local colors = {
    primary = {255, 100, 150},      -- Rosa
    secondary = {50, 150, 255},     -- Azul
    success = {100, 255, 100},      -- Verde
    danger = {255, 100, 100},       -- Vermelho
    warning = {255, 200, 100},      -- Laranja
    text = {255, 255, 255},         -- Branco
    dark = {20, 20, 20}             -- Escuro
}

-- Função para desenhar texto com sombra
local function drawText(text, x, y, size, color, shadow)
    if shadow then
        drawText(text, x + 2, y + 2, size, {0, 0, 0}, false)
    end
    imgui.SetCursorPos(x, y)
    imgui.TextColored(color[1]/255, color[2]/255, color[3]/255, 1.0, text)
end

-- Função para obter distância entre dois pontos
local function getDistance(p1, p2)
    local dx = p1.x - p2.x
    local dy = p1.y - p2.y
    local dz = p1.z - p2.z
    return math.sqrt(dx*dx + dy*dy + dz*dz)
end

-- Função para verificar se player está dentro do FOV
local function isInFOV(targetPos, localPos, fov)
    local direction = {
        x = targetPos.x - localPos.x,
        y = targetPos.y - localPos.y,
        z = targetPos.z - localPos.z
    }
    
    local distance = math.sqrt(direction.x^2 + direction.y^2 + direction.z^2)
    
    if distance == 0 then return false end
    
    direction.x = direction.x / distance
    direction.y = direction.y / distance
    direction.z = direction.z / distance
    
    -- Calcula ângulo
    local angle = math.acos(direction.x) * (180 / math.pi)
    
    return angle <= (fov / 2)
end

-- Função para encontrar alvo mais próximo
local function findNearestTarget()
    local closestPlayer = nil
    local closestDistance = aimbot.fov
    
    for i = 1, 128 do
        local player = getCharFromIndex(i)
        
        if player and player ~= getPlayerPed() and isCharAlive(player) then
            local playerPos = getCharCoordinates(player)
            local localPos = getCharCoordinates(getPlayerPed())
            
            local distance = getDistance(playerPos, localPos)
            
            if distance < closestDistance and isInFOV(playerPos, localPos, aimbot.fov) then
                closestDistance = distance
                closestPlayer = player
            end
        end
    end
    
    return closestPlayer
end

-- Função para desenhar ESP BOX
local function drawESPBox(player)
    if not player or not isCharAlive(player) then return end
    
    local x, y, z = getCharCoordinates(player)
    local screenX, screenY = getScreenCoordFromWorldCoord(x, y, z)
    
    if screenX and screenY and screenX > 0 and screenY > 0 and screenX < 1920 and screenY < 1080 then
        local color = colors.danger
        
        -- Desenha caixa
        local boxWidth = 40
        local boxHeight = 80
        
        -- Caixa vermelha
        renderDrawLine(screenX - boxWidth/2, screenY - boxHeight/2, 
                      screenX + boxWidth/2, screenY - boxHeight/2, 2, 
                      color[1], color[2], color[3], 255)
        renderDrawLine(screenX + boxWidth/2, screenY - boxHeight/2, 
                      screenX + boxWidth/2, screenY + boxHeight/2, 2, 
                      color[1], color[2], color[3], 255)
        renderDrawLine(screenX + boxWidth/2, screenY + boxHeight/2, 
                      screenX - boxWidth/2, screenY + boxHeight/2, 2, 
                      color[1], color[2], color[3], 255)
        renderDrawLine(screenX - boxWidth/2, screenY + boxHeight/2, 
                      screenX - boxWidth/2, screenY - boxHeight/2, 2, 
                      color[1], color[2], color[3], 255)
    end
end

-- Função para desenhar ESP LINE
local function drawESPLine(player)
    if not player or not isCharAlive(player) then return end
    
    local x, y, z = getCharCoordinates(player)
    local screenX, screenY = getScreenCoordFromWorldCoord(x, y, z)
    
    if screenX and screenY and screenX > 0 and screenY > 0 and screenX < 1920 and screenY < 1080 then
        local color = colors.secondary
        
        -- Linha do centro da tela até o player
        renderDrawLine(960, 1080, screenX, screenY, 2, 
                      color[1], color[2], color[3], 255)
    end
end

-- Função para desenhar FOV circle
local function drawFOVCircle()
    if not aimbot.menuOpen then return end
    
    local radius = aimbot.fov * 5
    local segments = 60
    local color = colors.primary
    
    for i = 0, segments do
        local angle1 = (i / segments) * 2 * math.pi
        local angle2 = ((i + 1) / segments) * 2 * math.pi
        
        local x1 = 960 + radius * math.cos(angle1)
        local y1 = 540 + radius * math.sin(angle1)
        local x2 = 960 + radius * math.cos(angle2)
        local y2 = 540 + radius * math.sin(angle2)
        
        renderDrawLine(x1, y1, x2, y2, 1, color[1], color[2], color[3], 100)
    end
end

-- Função para apontar no alvo
local function aimAtTarget(target)
    if not target or not isCharAlive(target) then return end
    
    local targetPos = getCharCoordinates(target)
    local localPos = getCharCoordinates(getPlayerPed())
    local localRot = getCharHeading(getPlayerPed())
    
    local direction = {
        x = targetPos.x - localPos.x,
        y = targetPos.y - localPos.y,
        z = targetPos.z - localPos.z
    }
    
    local distance = math.sqrt(direction.x^2 + direction.y^2)
    local angle = math.atan2(direction.y, direction.x) * (180 / math.pi)
    
    local targetHeading = (angle + 90) % 360
    local diff = targetHeading - localRot
    
    if diff > 180 then diff = diff - 360 end
    if diff < -180 then diff = diff + 360 end
    
    local newHeading = localRot + (diff * aimbot.smoothness)
    setCharHeading(getPlayerPed(), newHeading)
end

-- Menu ImGui
local function showMenu()
    imgui.SetNextWindowSize(400, 500, imgui.ImGuiSetCond_FirstUseEver)
    
    local visible, open = imgui.Begin("Aimbot Menu", true)
    
    if visible then
        -- Header
        imgui.TextColored(colors.primary[1]/255, colors.primary[2]/255, colors.primary[3]/255, 1.0, 
                         "═══════════════════════════")
        imgui.TextColored(colors.primary[1]/255, colors.primary[2]/255, colors.primary[3]/255, 1.0, 
                         "  AIMBOT MENU - RIO RISE")
        imgui.TextColored(colors.primary[1]/255, colors.primary[2]/255, colors.primary[3]/255, 1.0, 
                         "═══════════════════════════")
        imgui.Separator()
        
        -- Seção AIMBOT
        if imgui.CollapsingHeader("AIMBOT", imgui.ImGuiTreeNodeFlags_DefaultOpen) then
            imgui.Spacing()
            
            -- Aimbot Enable/Disable
            local aimbotStatus, aimbotChanged = imgui.Checkbox("Ativar Aimbot", aimbot.enabled)
            if aimbotChanged then
                aimbot.enabled = aimbotStatus
            end
            
            if aimbot.enabled then
                imgui.TextColored(0, 1, 0, 1, "✓ Aimbot Ativo")
            else
                imgui.TextColored(1, 0, 0, 1, "✗ Aimbot Inativo")
            end
            
            imgui.Spacing()
            
            -- FOV Slider
            imgui.Text("FOV: " .. tostring(math.floor(aimbot.fov)))
            local fovValue, fovChanged = imgui.SliderInt("##FOV", aimbot.fov, 10, 360)
            if fovChanged then
                aimbot.fov = fovValue
            end
            
            -- Smoothness Slider
            imgui.Text("Suavidade: " .. string.format("%.2f", aimbot.smoothness))
            local smoothValue, smoothChanged = imgui.SliderFloat("##Smooth", aimbot.smoothness, 0.1, 1.0)
            if smoothChanged then
                aimbot.smoothness = smoothValue
            end
            
            imgui.Spacing()
        end
        
        -- Seção ESP
        if imgui.CollapsingHeader("ESP", imgui.ImGuiTreeNodeFlags_DefaultOpen) then
            imgui.Spacing()
            
            -- ESP Box
            local espBox, espBoxChanged = imgui.Checkbox("ESP Box", aimbot.espEnabled.box)
            if espBoxChanged then
                aimbot.espEnabled.box = espBox
            end
            
            -- ESP Line
            local espLine, espLineChanged = imgui.Checkbox("ESP Line", aimbot.espEnabled.line)
            if espLineChanged then
                aimbot.espEnabled.line = espLine
            end
            
            -- ESP Names
            local espNames, espNamesChanged = imgui.Checkbox("Nomes", aimbot.espEnabled.names)
            if espNamesChanged then
                aimbot.espEnabled.names = espNames
            end
            
            imgui.Spacing()
        end
        
        -- Seção Configurações
        if imgui.CollapsingHeader("CONFIGURAÇÕES") then
            imgui.Spacing()
            
            if imgui.Button("Reset Padrões", 150, 30) then
                aimbot.enabled = false
                aimbot.fov = 100
                aimbot.smoothness = 0.5
                aimbot.espEnabled = {box = false, line = false, names = false}
            end
            
            imgui.Spacing()
        end
        
        -- Informações
        imgui.Separator()
        imgui.TextColored(colors.secondary[1]/255, colors.secondary[2]/255, colors.secondary[3]/255, 1.0, 
                         "Teclas:")
        imgui.Text("M - Abrir/Fechar Menu")
        imgui.Text("Clique - Executar Aimbot")
        
        imgui.End()
    end
    
    aimbot.menuOpen = open
    
    return open
end

-- Loop principal
function main()
    repeat
        wait(0)
        
        if wasKeyPressed(VK_M) then
            aimbot.menuOpen = not aimbot.menuOpen
        end
        
        if aimbot.menuOpen then
            showMenu()
            drawFOVCircle()
        end
        
        if aimbot.enabled and wasKeyPressed(VK_LBUTTON) then
            aimbot.target = findNearestTarget()
        end
        
        if aimbot.enabled and aimbot.target and isCharAlive(aimbot.target) then
            aimAtTarget(aimbot.target)
        else
            aimbot.target = nil
        end
        
        -- Desenhar ESP
        for i = 1, 128 do
            local player = getCharFromIndex(i)
            if player and player ~= getPlayerPed() and isCharAlive(player) then
                if aimbot.espEnabled.box then
                    drawESPBox(player)
                end
                if aimbot.espEnabled.line then
                    drawESPLine(player)
                end
            end
        end
        
    until not mainLoop
end

mainLoop = true
main()
