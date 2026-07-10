-- Random Joke Generator usando API Externa
-- GTA RP Mobile - Rio Rise
-- By: vitordanielniel41-svg

local jokeGenerator = {
    menuOpen = false,
    currentJoke = nil,
    isLoading = false,
    jokeHistory = {},
    selectedLanguage = 1,
    selectedCategory = 1,
    maxHistory = 10,
    apiURL = "https://api.api-ninjas.com/v1/jokes",
    fallbackJokes = {
        "Por que o livro de matemática se suicidou? Porque tinha muitos problemas!",
        "O que o Python disse para o Java? You don't have class!",
        "Como se chama um urso sem dentes? Urso de paciência!",
        "Qual é o cúmulo para um eletricista? Morrer eletrocutado!",
        "Por que a galinha atravessou a rua? Para chegar do outro lado!",
        "O que um byte disse para o outro? Vamos fazer megabytes!",
        "Como se chama uma planta que não consegue sair do lugar? Planta imóvel!",
        "Por que o gato foi para o computador? Para ver o mouse!",
        "Qual é o melhor lugar para guardar ouro? Na lagoa, pois é aquática!",
        "O que a aranha faz no computador? Teia da internet!"
    }
}

-- Cores
local colors = {
    primary = {255, 100, 150},      -- Rosa
    secondary = {50, 150, 255},     -- Azul
    success = {100, 255, 100},      -- Verde
    danger = {255, 100, 100},       -- Vermelho
    warning = {255, 200, 100},      -- Laranja
    text = {255, 255, 255},         -- Branco
    dark = {20, 20, 20},            -- Escuro
    header = {100, 200, 255}        -- Azul Claro
}

-- Categorias de piadas
local jokeCategories = {
    "general",
    "knock-knock",
    "programming",
    "pun"
}

-- Linguagens disponíveis
local languages = {
    "português",
    "inglês",
    "espanhol"
}

-- Função para fazer requisição HTTP
local function makeAPIRequest(url)
    local success = false
    local response = ""
    
    -- Tenta usar a função de HTTP se disponível
    if fetchRemote then
        local result = fetchRemote(url)
        if result then
            success = true
            response = result
        end
    else
        -- Fallback para piadas locais
        success = true
        response = jokeGenerator.fallbackJokes[math.random(1, #jokeGenerator.fallbackJokes)]
    end
    
    return success, response
end

-- Função para parsear JSON simplificado
local function parseJSON(jsonStr)
    -- Tenta extrair o campo "joke" da resposta JSON
    local jokeMatch = string.match(jsonStr, '"joke":"([^"]*)"')
    if jokeMatch then
        -- Decodifica caracteres escapados
        jokeMatch = string.gsub(jokeMatch, '\\"', '"')
        jokeMatch = string.gsub(jokeMatch, '\\/', '/')
        jokeMatch = string.gsub(jokeMatch, '\\n', '\n')
        return jokeMatch
    end
    return nil
end

-- Função para obter uma piada aleatória
local function fetchRandomJoke()
    jokeGenerator.isLoading = true
    jokeGenerator.currentJoke = {
        text = "Carregando piada...",
        loading = true
    }
    
    -- URL com a categoria selecionada
    local category = jokeCategories[jokeGenerator.selectedCategory]
    local url = jokeGenerator.apiURL .. "?category=" .. category
    
    local success, response = makeAPIRequest(url)
    
    if success then
        local jokeText = parseJSON(response)
        
        if not jokeText then
            -- Se não conseguir parsear, usa fallback
            jokeText = jokeGenerator.fallbackJokes[math.random(1, #jokeGenerator.fallbackJokes)]
        end
        
        jokeGenerator.currentJoke = {
            text = jokeText,
            timestamp = os.date("%H:%M:%S"),
            category = category,
            loading = false
        }
        
        -- Adiciona ao histórico
        table.insert(jokeGenerator.jokeHistory, 1, jokeGenerator.currentJoke)
        if #jokeGenerator.jokeHistory > jokeGenerator.maxHistory then
            table.remove(jokeGenerator.jokeHistory)
        end
    else
        -- Piada de fallback
        local fallbackJoke = jokeGenerator.fallbackJokes[math.random(1, #jokeGenerator.fallbackJokes)]
        jokeGenerator.currentJoke = {
            text = fallbackJoke,
            timestamp = os.date("%H:%M:%S"),
            category = "fallback",
            loading = false
        }
        
        table.insert(jokeGenerator.jokeHistory, 1, jokeGenerator.currentJoke)
        if #jokeGenerator.jokeHistory > jokeGenerator.maxHistory then
            table.remove(jokeGenerator.jokeHistory)
        end
    end
    
    jokeGenerator.isLoading = false
end

-- Função para desenhar piada com quebra de linhas
local function drawWrappedText(text, maxWidth)
    local lines = {}
    local currentLine = ""
    
    for word in string.gmatch(text, "%S+") do
        if imgui.CalcTextSize(currentLine .. " " .. word) > maxWidth then
            table.insert(lines, currentLine)
            currentLine = word
        else
            if currentLine == "" then
                currentLine = word
            else
                currentLine = currentLine .. " " .. word
            end
        end
    end
    
    if currentLine ~= "" then
        table.insert(lines, currentLine)
    end
    
    for _, line in ipairs(lines) do
        imgui.Text(line)
    end
end

-- Menu Principal ImGui
local function showMainMenu()
    imgui.SetNextWindowSize(600, 700, imgui.ImGuiSetCond_FirstUseEver)
    
    local visible, open = imgui.Begin("Joke Generator", true)
    
    if visible then
        -- Header
        imgui.TextColored(colors.primary[1]/255, colors.primary[2]/255, colors.primary[3]/255, 1.0,
                         "═════════════════════════════════════════")
        imgui.TextColored(colors.primary[1]/255, colors.primary[2]/255, colors.primary[3]/255, 1.0,
                         "     😂 GERADOR DE PIADAS ALEATÓRIAS")
        imgui.TextColored(colors.primary[1]/255, colors.primary[2]/255, colors.primary[3]/255, 1.0,
                         "═════════════════════════════════════════")
        imgui.Separator()
        
        -- Seção: Configurações
        if imgui.CollapsingHeader("CONFIGURAÇÕES", imgui.ImGuiTreeNodeFlags_DefaultOpen) then
            imgui.Spacing()
            
            -- Seletor de categoria
            imgui.TextColored(colors.header[1]/255, colors.header[2]/255, colors.header[3]/255, 1.0,
                             "Categoria:")
            if imgui.BeginCombo("##category", jokeCategories[jokeGenerator.selectedCategory]) then
                for i, cat in ipairs(jokeCategories) do
                    if imgui.Selectable(cat, i == jokeGenerator.selectedCategory) then
                        jokeGenerator.selectedCategory = i
                    end
                end
                imgui.EndCombo()
            end
            
            imgui.Spacing()
            
            -- Seletor de linguagem
            imgui.TextColored(colors.header[1]/255, colors.header[2]/255, colors.header[3]/255, 1.0,
                             "Linguagem:")
            if imgui.BeginCombo("##language", languages[jokeGenerator.selectedLanguage]) then
                for i, lang in ipairs(languages) do
                    if imgui.Selectable(lang, i == jokeGenerator.selectedLanguage) then
                        jokeGenerator.selectedLanguage = i
                    end
                end
                imgui.EndCombo()
            end
            
            imgui.Spacing()
        end
        
        -- Seção: Piada Atual
        if imgui.CollapsingHeader("PIADA ATUAL", imgui.ImGuiTreeNodeFlags_DefaultOpen) then
            imgui.Spacing()
            
            if jokeGenerator.currentJoke then
                -- Status
                if jokeGenerator.currentJoke.loading then
                    imgui.TextColored(1, 1, 0, 1, "⏳ Carregando...")
                else
                    imgui.TextColored(colors.success[1]/255, colors.success[2]/255, colors.success[3]/255, 1.0,
                                     "✓ Piada Carregada")
                end
                
                imgui.Spacing()
                
                -- Informações
                imgui.TextColored(colors.secondary[1]/255, colors.secondary[2]/255, colors.secondary[3]/255, 1.0,
                                 "Hora: " .. jokeGenerator.currentJoke.timestamp)
                imgui.TextColored(colors.secondary[1]/255, colors.secondary[2]/255, colors.secondary[3]/255, 1.0,
                                 "Categoria: " .. jokeGenerator.currentJoke.category)
                
                imgui.Separator()
                
                -- Texto da piada
                imgui.TextColored(colors.text[1]/255, colors.text[2]/255, colors.text[3]/255, 1.0,
                                 "📝 Piada:")
                
                imgui.BeginChild("joke_text", 550, 150, true)
                imgui.TextWrapped(jokeGenerator.currentJoke.text)
                imgui.EndChild()
                
                imgui.Spacing()
                
                -- Botões
                if imgui.Button("🎲 Nova Piada", 150, 40) then
                    fetchRandomJoke()
                end
                
                imgui.SameLine()
                
                if imgui.Button("📋 Copiar", 150, 40) then
                    -- Copiar para clipboard (simulado)
                    print("Piada copiada: " .. jokeGenerator.currentJoke.text)
                end
                
                imgui.SameLine()
                
                if imgui.Button("👍 Gostei", 150, 40) then
                    -- Adicionar aos favoritos (simulado)
                    print("Piada favoritada!")
                end
            else
                imgui.TextColored(colors.warning[1]/255, colors.warning[2]/255, colors.warning[3]/255, 1.0,
                                 "Nenhuma piada carregada ainda!")
                imgui.Spacing()
                if imgui.Button("🎲 Carregar Primeira Piada", 250, 40) then
                    fetchRandomJoke()
                end
            end
            
            imgui.Spacing()
        end
        
        -- Seção: Histórico
        if imgui.CollapsingHeader("HISTÓRICO") then
            imgui.Spacing()
            
            if #jokeGenerator.jokeHistory > 0 then
                imgui.TextColored(colors.secondary[1]/255, colors.secondary[2]/255, colors.secondary[3]/255, 1.0,
                                 "Últimas " .. #jokeGenerator.jokeHistory .. " piadas:")
                
                imgui.BeginChild("history", 550, 200, true)
                
                for i, joke in ipairs(jokeGenerator.jokeHistory) do
                    if i > 1 then
                        imgui.Separator()
                    end
                    
                    imgui.TextColored(colors.header[1]/255, colors.header[2]/255, colors.header[3]/255, 1.0,
                                     "#" .. i .. " - " .. joke.timestamp)
                    imgui.TextWrapped(joke.text)
                end
                
                imgui.EndChild()
            else
                imgui.TextColored(colors.warning[1]/255, colors.warning[2]/255, colors.warning[3]/255, 1.0,
                                 "Histórico vazio")
            end
            
            imgui.Spacing()
        end
        
        -- Informações
        imgui.Separator()
        imgui.TextColored(colors.text[1]/255, colors.text[2]/255, colors.text[3]/255, 0.7,
                         "API: api-ninjas.com | Fallback: Piadas Locais")
        
        imgui.End()
    end
    
    jokeGenerator.menuOpen = open
    return open
end

-- HUD compacto
local function drawCompactJoke()
    local screenWidth = 1920
    local screenHeight = 1080
    
    local x = 50
    local y = screenHeight - 250
    
    -- Fundo
    renderDrawBox(x, y, 400, 200, 20, 20, 30, 200)
    
    -- Bordas coloridas
    renderDrawLine(x, y, x + 400, y, 3, colors.primary[1], colors.primary[2], colors.primary[3], 255)
    renderDrawLine(x, y, x, y + 200, 3, colors.secondary[1], colors.secondary[2], colors.secondary[3], 255)
    renderDrawLine(x + 400, y, x + 400, y + 200, 3, colors.danger[1], colors.danger[2], colors.danger[3], 255)
    renderDrawLine(x, y + 200, x + 400, y + 200, 3, colors.header[1], colors.header[2], colors.header[3], 255)
    
    if jokeGenerator.currentJoke then
        local joke = jokeGenerator.currentJoke.text
        
        -- Título
        renderFontDrawText(jFont, "😂 PIADA DO DIA", x + 10, y + 10, colors.primary[1], colors.primary[2], colors.primary[3])
        
        -- Texto da piada (truncado)
        local displayText = string.sub(joke, 1, 90)
        if string.len(joke) > 90 then
            displayText = displayText .. "..."
        end
        
        renderFontDrawText(jFont, displayText, x + 10, y + 50, 255, 255, 255)
        renderFontDrawText(jFont, string.sub(joke, 91, 180) or "", x + 10, y + 80, 255, 255, 255)
        
        -- Hora
        renderFontDrawText(jFont, "⏰ " .. jokeGenerator.currentJoke.timestamp, x + 10, y + 160, 150, 150, 150)
    end
end

-- Loop principal
function main()
    repeat
        wait(0)
        
        -- Tecla J para abrir menu
        if wasKeyPressed(VK_J) then
            jokeGenerator.menuOpen = not jokeGenerator.menuOpen
        end
        
        -- Mostrar menu
        if jokeGenerator.menuOpen then
            jokeGenerator.menuOpen = showMainMenu()
        end
        
        -- Mostrar HUD compacto
        if jokeGenerator.currentJoke and not jokeGenerator.menuOpen then
            drawCompactJoke()
        end
        
    until not mainLoop
end

-- Inicialização
jokeGenerator.menuOpen = false
mainLoop = true

-- Carregar primeira piada automaticamente
fetchRandomJoke()

main()
