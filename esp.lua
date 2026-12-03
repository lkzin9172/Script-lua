-- ============================================================
--  ROE Script — esp.lua
--  ESP de ovos e jogadores via Drawing API
-- ============================================================

local ROE        = getgenv().ROE
local Win        = ROE.UI.Win
local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace  = game:GetService("Workspace")
local Camera     = Workspace.CurrentCamera

local LP = Players.LocalPlayer

-- ─── Utilitários Drawing ──────────────────────────────────────

local function NovaDraw(tipo, props)
    local d = Drawing.new(tipo)
    for k, v in pairs(props) do d[k] = v end
    return d
end

local function WorldToScreen(pos)
    local screenPos, onScreen = Camera:WorldToViewportPoint(pos)
    return Vector2.new(screenPos.X, screenPos.Y), onScreen, screenPos.Z
end

-- ─── Pool de drawings ────────────────────────────────────────

local drawOvos     = {}  -- {texto, caixa, linhaDist}
local drawPlayers  = {}  -- {texto, caixa}

local function LimparDrawings(pool)
    for _, d in ipairs(pool) do
        for _, obj in pairs(d) do
            pcall(function() obj:Remove() end)
        end
    end
    table.wipe and table.wipe(pool) or (function()
        for k in pairs(pool) do pool[k] = nil end
    end)()
end

-- ─── Abas ESP ────────────────────────────────────────────────

local TabESPOvos = Win:AdicionarAba("ESP Ovos", "👁️")
local TabESPJog  = Win:AdicionarAba("ESP Players","👥")

-- ESP Ovos
TabESPOvos:Secao("ESP de Ovos")

local ToggleESPOvos = TabESPOvos:Toggle("👁  Mostrar Ovos no Mapa", false, function(v)
    ROE.Estado.ESPAtivo = v
    if not v then LimparDrawings(drawOvos) end
end)

local ToggleESPNomes = TabESPOvos:Toggle("🏷  Mostrar Nomes", true, function(v)
    ROE.Config.ESPNomes = v
end)

local ToggleESPRar = TabESPOvos:Toggle("⭐  Mostrar Raridades", true, function(v)
    ROE.Config.ESPRaridades = v
end)

local ToggleESPDist = TabESPOvos:Toggle("📏  Mostrar Distância", true, function(v)
    ROE.Config.ESPDistancia = v
end)

local ToggleESPMut = TabESPOvos:Toggle("🧬  Mostrar Mutações", true, function(v)
    ROE.Config.ESPMutacoes = v
end)

local ToggleESPTam = TabESPOvos:Toggle("⚖  Mostrar Tamanho/Peso", false, function(v)
    ROE.Config.ESPTamanho = v
end)

local ToggleESPCaixa = TabESPOvos:Toggle("⬜  Mostrar Caixas", true, function(v)
    ROE.Config.ESPCaixas = v
end)

TabESPOvos:Separador()
TabESPOvos:Secao("Destaques Especiais")

local ToggleESPSecret = TabESPOvos:Toggle("🔴  Destacar Ovos Secretos", true, function(v)
    ROE.Config.ESPSecret = v
end)
local ToggleESPDivino = TabESPOvos:Toggle("🟡  Destacar Ovos Divinos", true, function(v)
    ROE.Config.ESPDivino = v
end)
local ToggleESPEterno = TabESPOvos:Toggle("🔵  Destacar Ovos Eternos", true, function(v)
    ROE.Config.ESPEterno = v
end)

TabESPOvos:Separador()
TabESPOvos:Secao("Configurações")

local SliderESPDist = TabESPOvos:Slider("Distância Máxima (studs)", 50, 2000, ROE.Config.ESPDistanciaMax, function(v)
    ROE.Config.ESPDistanciaMax = v
end)

local SliderESPSize = TabESPOvos:Slider("Tamanho do Texto", 10, 24, ROE.Config.ESPTamanhoTexto, function(v)
    ROE.Config.ESPTamanhoTexto = v
end)

TabESPOvos:Separador()
TabESPOvos:Secao("Filtro de Raridade ESP")

TabESPOvos:Label("Mostra apenas raridades selecionadas no painel Raridades.", Color3.fromRGB(100,100,120))

-- ESP Players
TabESPJog:Secao("ESP de Jogadores")

local ToggleESPJog = TabESPJog:Toggle("👥  Mostrar Jogadores", false, function(v)
    ROE.Config.ESPJogadores = v
    if not v then LimparDrawings(drawPlayers) end
end)

local ToggleESPNomesJog = TabESPJog:Toggle("🏷  Mostrar Nomes", true, function(v)
    ROE.Config.ESPNomesJog = v
end)

local ToggleESPDistJog = TabESPJog:Toggle("📏  Mostrar Distância", true, function(v)
    ROE.Config.ESPDistanciaJog = v
end)

local ToggleESPCaixaJog = TabESPJog:Toggle("⬜  Mostrar Caixas", true, function(v)
    ROE.Config.ESPCaixasJog = v
end)

local ToggleESPDestJog = TabESPJog:Toggle("🔴  Destacar Jogadores", false, function(v)
    ROE.Config.ESPDestJog = v
end)

TabESPJog:Separador()
TabESPJog:Secao("Cores")

TabESPJog:Label("Cor dos jogadores: azul. Cor dos ovos: por raridade.", Color3.fromRGB(130,130,155))

-- ─── Loop de renderização ESP ─────────────────────────────────

local espConn = RunService.RenderStepped:Connect(function()
    local HRP = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not HRP then return end
    local posJog = HRP.Position

    -- ── ESP de Ovos ──
    if ROE.Estado.ESPAtivo then
        local ovosAtivos = {}

        -- Escaneia workspace por ovos
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if not obj.Parent then continue end
            local nomeL = obj.Name:lower()
            local temTermoOvo = nomeL:find("egg") or nomeL:find("ovo")
            local temAtrib    = obj:GetAttribute("Rarity") or obj:GetAttribute("Raridade")

            if (temTermoOvo or temAtrib) and (obj:IsA("BasePart") or obj:IsA("Model")) then
                local pos
                if obj:IsA("BasePart") then
                    pos = obj.Position
                elseif obj:IsA("Model") and obj.PrimaryPart then
                    pos = obj.PrimaryPart.Position
                end

                if not pos then continue end

                local dist = (posJog - pos).Magnitude
                if dist > (ROE.Config.ESPDistanciaMax or 500) then continue end

                local rar = obj:GetAttribute("Rarity") or obj:GetAttribute("Raridade") or "Desconhecido"

                -- Filtro de raridade
                if #ROE.Estado.RaridadesSelecionadas > 0 then
                    local ok = false
                    for _, r in ipairs(ROE.Estado.RaridadesSelecionadas) do
                        if r:lower() == tostring(rar):lower() then ok = true break end
                    end
                    if not ok then continue end
                end

                local screenPos, onScreen = WorldToScreen(pos)
                if not onScreen then continue end

                local cor = ROE.CoresRaridade[rar] or Color3.fromRGB(200,200,200)
                local mut = obj:GetAttribute("Mutation") or obj:GetAttribute("Mutacao") or ""

                local partes = {}
                if ROE.Config.ESPNomes    then table.insert(partes, obj.Name) end
                if ROE.Config.ESPRaridades then table.insert(partes, "[" .. rar .. "]") end
                if ROE.Config.ESPMutacoes and mut ~= "" then table.insert(partes, "✦" .. mut) end
                if ROE.Config.ESPDistancia then table.insert(partes, math.floor(dist) .. "m") end

                table.insert(ovosAtivos, {
                    pos = screenPos,
                    texto = table.concat(partes, " | "),
                    cor = cor,
                    dist = dist,
                })
            end
        end

        -- Atualiza drawings de ovos
        -- Remove extras
        while #drawOvos > #ovosAtivos do
            local d = table.remove(drawOvos)
            if d.texto then d.texto:Remove() end
            if d.caixa then d.caixa:Remove() end
        end

        -- Cria / atualiza
        for i, dado in ipairs(ovosAtivos) do
            if not drawOvos[i] then
                drawOvos[i] = {
                    texto = NovaDraw("Text", {
                        Visible = false, Center = true, Outline = true,
                        OutlineColor = Color3.new(0,0,0), Font = 2,
                    }),
                    caixa = ROE.Config.ESPCaixas and NovaDraw("Square", {
                        Visible = false, Filled = false, Thickness = 1,
                    }) or nil,
                }
            end

            local d = drawOvos[i]
            local sz = ROE.Config.ESPTamanhoTexto or 14

            d.texto.Text     = dado.texto
            d.texto.Size     = sz
            d.texto.Color    = dado.cor
            d.texto.Position = dado.pos + Vector2.new(0, -sz - 4)
            d.texto.Visible  = true

            if d.caixa and ROE.Config.ESPCaixas then
                local w = math.max(60, #dado.texto * sz * 0.35)
                local h = sz + 8
                d.caixa.Position  = dado.pos - Vector2.new(w/2, h/2 + sz)
                d.caixa.Size      = Vector2.new(w, h)
                d.caixa.Color     = dado.cor
                d.caixa.Thickness = dado.dist < 100 and 2 or 1
                d.caixa.Visible   = true
            elseif d.caixa then
                d.caixa.Visible = false
            end
        end
    else
        for _, d in ipairs(drawOvos) do
            if d.texto then d.texto.Visible = false end
            if d.caixa  then d.caixa.Visible  = false end
        end
    end

    -- ── ESP de Jogadores ──
    if ROE.Config.ESPJogadores then
        local jogadores = Players:GetPlayers()
        local jogAtivos = {}

        for _, plr in ipairs(jogadores) do
            if plr == LP then continue end
            local char = plr.Character
            if not char then continue end
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if not hrp then continue end

            local dist = (posJog - hrp.Position).Magnitude
            local screenPos, onScreen = WorldToScreen(hrp.Position)
            if not onScreen then continue end

            local partes = {}
            if ROE.Config.ESPNomesJog then table.insert(partes, plr.Name) end
            if ROE.Config.ESPDistanciaJog then table.insert(partes, math.floor(dist) .. "m") end

            table.insert(jogAtivos, {
                pos   = screenPos,
                texto = table.concat(partes, " | "),
                dist  = dist,
            })
        end

        while #drawPlayers > #jogAtivos do
            local d = table.remove(drawPlayers)
            if d.texto then d.texto:Remove() end
            if d.caixa  then d.caixa:Remove() end
        end

        local corJog = Color3.fromRGB(0, 180, 255)
        for i, dado in ipairs(jogAtivos) do
            if not drawPlayers[i] then
                drawPlayers[i] = {
                    texto = NovaDraw("Text", {
                        Visible = false, Center = true, Outline = true,
                        OutlineColor = Color3.new(0,0,0), Font = 2,
                    }),
                    caixa = NovaDraw("Square", {
                        Visible = false, Filled = false, Thickness = 1,
                    }),
                }
            end

            local d   = drawPlayers[i]
            local sz  = 13

            d.texto.Text     = dado.texto
            d.texto.Size     = sz
            d.texto.Color    = corJog
            d.texto.Position = dado.pos + Vector2.new(0, -sz - 4)
            d.texto.Visible  = ROE.Config.ESPNomesJog

            if ROE.Config.ESPCaixasJog then
                local w = math.max(60, #dado.texto * sz * 0.35)
                local h = sz + 8
                d.caixa.Position  = dado.pos - Vector2.new(w/2, h/2 + sz)
                d.caixa.Size      = Vector2.new(w, h)
                d.caixa.Color     = corJog
                d.caixa.Thickness = dado.dist < 50 and 2 or 1
                d.caixa.Visible   = true
            else
                d.caixa.Visible = false
            end
        end
    else
        for _, d in ipairs(drawPlayers) do
            if d.texto then d.texto.Visible = false end
            if d.caixa  then d.caixa.Visible  = false end
        end
    end
end)

table.insert(ROE.Conexoes, espConn)

print("[ROE] Abas ESP de Ovos e ESP de Jogadores carregadas.")
