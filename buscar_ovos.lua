-- ============================================================
--  ROE Script — buscar_ovos.lua
--  Aba "Buscar Ovos" — detecção e targeting de ovos no workspace
-- ============================================================

local ROE        = getgenv().ROE
local Win        = ROE.UI.Win
local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace  = game:GetService("Workspace")

local LP = Players.LocalPlayer

-- ─── Nomes/atributos comuns de ovos no jogo ──────────────────
-- O jogo pode usar variações; a detecção é dinâmica
local TERMOS_OVO = {
    "egg", "ovo", "steal", "roubo", "secretegg",
    "divineegg", "eternalegg", "mythicegg", "legendaryegg",
    "spawnedegg", "basegg", "nestegg"
}

local function ÉOvo(obj)
    if not obj or not obj:IsA("BasePart") and not obj:IsA("Model") then
        return false
    end
    local nome = obj.Name:lower()
    for _, termo in ipairs(TERMOS_OVO) do
        if nome:find(termo) then return true end
    end
    -- Verifica atributos comuns de ovos
    if obj:GetAttribute("Rarity") or obj:GetAttribute("Raridade") or
       obj:GetAttribute("EggType") or obj:GetAttribute("OvoTipo") then
        return true
    end
    return false
end

local function ObterRaridade(obj)
    -- Tenta obter raridade via atributo
    local rar = obj:GetAttribute("Rarity") or
                obj:GetAttribute("Raridade") or
                obj:GetAttribute("rarity") or
                obj:GetAttribute("EggRarity")
    if rar then return tostring(rar) end

    -- Tenta pelo nome do objeto
    local nome = obj.Name:lower()
    local raridadesMap = {
        ["secret"]    = "Secreto",
        ["secreto"]   = "Secreto",
        ["divine"]    = "Divino",
        ["divino"]    = "Divino",
        ["eternal"]   = "Eterno",
        ["eterno"]    = "Eterno",
        ["cosmic"]    = "Cósmico",
        ["cosmico"]   = "Cósmico",
        ["mythic"]    = "Mítico",
        ["mitico"]    = "Mítico",
        ["legendary"] = "Lendário",
        ["lendario"]  = "Lendário",
        ["epic"]      = "Épico",
        ["epico"]     = "Épico",
        ["rare"]      = "Raro",
        ["raro"]      = "Raro",
        ["uncommon"]  = "Incomum",
        ["incomum"]   = "Incomum",
        ["common"]    = "Comum",
        ["comum"]     = "Comum",
    }
    for chave, valor in pairs(raridadesMap) do
        if nome:find(chave) then return valor end
    end
    return "Desconhecido"
end

local function ObterPosicao(obj)
    if obj:IsA("Model") then
        return obj:GetModelCF() and obj:GetModelCF().Position
               or (obj.PrimaryPart and obj.PrimaryPart.Position)
               or obj:GetBoundingBox() and select(1, obj:GetBoundingBox()).Position
    elseif obj:IsA("BasePart") then
        return obj.Position
    end
    return nil
end

local function ObterMutacao(obj)
    return obj:GetAttribute("Mutation") or
           obj:GetAttribute("Mutacao") or
           obj:GetAttribute("mutation") or "Nenhuma"
end

local function ObterTamanho(obj)
    if obj:IsA("BasePart") then
        return obj.Size.Magnitude
    elseif obj:IsA("Model") and obj.PrimaryPart then
        return obj.PrimaryPart.Size.Magnitude
    end
    return 1
end

-- ─── Scanner de ovos no workspace ───────────────────────────

local function EscanearOvos()
    local ovos = {}
    local char = LP.Character
    local HRP  = char and char:FindFirstChild("HumanoidRootPart")
    if not HRP then return ovos end

    local posJog = HRP.Position

    local function ProcessarObj(obj)
        if ÉOvo(obj) then
            local pos = ObterPosicao(obj)
            if pos then
                local dist     = (posJog - pos).Magnitude
                local raridade = ObterRaridade(obj)
                local mutacao  = ObterMutacao(obj)
                local tamanho  = ObterTamanho(obj)
                table.insert(ovos, {
                    Objeto    = obj,
                    Posicao   = pos,
                    Distancia = dist,
                    Raridade  = raridade,
                    Mutacao   = mutacao,
                    Tamanho   = tamanho,
                })
            end
        end
    end

    -- Escaneia workspace e pastas conhecidas
    for _, obj in ipairs(Workspace:GetDescendants()) do
        ProcessarObj(obj)
    end

    -- Ordena por raridade (mais rara primeiro) depois distância
    local ordemRar = {}
    for i, r in ipairs(ROE.Raridades) do ordemRar[r] = i end

    table.sort(ovos, function(a, b)
        local ra = ordemRar[a.Raridade] or 0
        local rb = ordemRar[b.Raridade] or 0
        if ra ~= rb then return ra > rb end
        return a.Distancia < b.Distancia
    end)

    return ovos
end

-- Função global de busca usada pelo ciclo_automatico
function getgenv().ROE.BuscarOvoAlvo()
    local todos = EscanearOvos()
    local selecionadas = ROE.Estado.RaridadesSelecionadas

    -- Sem filtro → pega o mais raro mais próximo
    if #selecionadas == 0 then
        return todos[1]
    end

    -- Com filtro de raridade
    for _, ovo in ipairs(todos) do
        if ROE.VerificarRaridade(ovo.Raridade) then
            -- Filtro de mutação se houver
            if #ROE.Estado.MutacoesSelecionadas > 0 then
                local temMut = false
                for _, m in ipairs(ROE.Estado.MutacoesSelecionadas) do
                    if ovo.Mutacao:lower():find(m:lower()) then
                        temMut = true
                        break
                    end
                end
                if not temMut then continue end
            end
            -- Filtro de tamanho
            if ovo.Tamanho >= (ROE.Estado.TamanhoMinimo or 0) then
                return ovo
            end
        end
    end
    return nil  -- Nenhum ovo da raridade selecionada disponível
end

-- Função global de interação de roubo
function getgenv().ROE.RealizarRoubo(ovo)
    if not ovo or not ovo.Objeto then return false end

    local char = LP.Character
    local HRP  = char and char:FindFirstChild("HumanoidRootPart")
    if not HRP then return false end

    -- Tenta via RemoteEvent detectado
    for nome, remote in pairs(ROE.Remotes) do
        if nome:lower():find("steal") or nome:lower():find("roubar") or nome:lower():find("egg") then
            local ok = pcall(function()
                if remote:IsA("RemoteEvent") then
                    remote:FireServer(ovo.Objeto)
                elseif remote:IsA("RemoteFunction") then
                    remote:InvokeServer(ovo.Objeto)
                end
            end)
            if ok then return true end
        end
    end

    -- Fallback: tenta interact via ProximityPrompt no objeto
    local obj = ovo.Objeto
    local function ProcurarPrompt(parent)
        for _, v in ipairs(parent:GetDescendants()) do
            if v:IsA("ProximityPrompt") then
                local ok = pcall(function()
                    fireclickdetector(v)
                end)
                if not ok then
                    -- Tenta trigger manual
                    v.Triggered:Fire(LP)
                end
                return true
            end
            if v:IsA("ClickDetector") then
                pcall(function() fireclickdetector(v) end)
                return true
            end
        end
        return false
    end

    if not ProcurarPrompt(obj) then
        -- Último recurso: procura no workspace próximo
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("ProximityPrompt") then
                local vpos = v.Parent and v.Parent:IsA("BasePart") and v.Parent.Position
                if vpos and (vpos - ovo.Posicao).Magnitude < 8 then
                    pcall(function() fireclickdetector(v) end)
                    return true
                end
            end
        end
    end

    return false
end

-- ─── Aba Buscar Ovos ─────────────────────────────────────────

local TabBuscar = Win:AdicionarAba("Buscar Ovos", "🔍")

TabBuscar:Secao("Painel de Busca")
TabBuscar:Label("Selecione uma raridade na aba Raridades, depois ative a busca.", Color3.fromRGB(130,130,155))

TabBuscar:Separador()

local InfoAlvo    = TabBuscar:InfoBox("Ovo Alvo",         "—")
local InfoRar     = TabBuscar:InfoBox("Raridade",         "—")
local InfoMut     = TabBuscar:InfoBox("Mutação",          "—")
local InfoTam     = TabBuscar:InfoBox("Tamanho",          "—")
local InfoDistAba = TabBuscar:InfoBox("Distância",        "—")
local InfoOvosAba = TabBuscar:InfoBox("Ovos Detectados",  "0")

TabBuscar:Separador()
TabBuscar:Secao("Busca Manual")

TabBuscar:Botao("🔎  Escanear Ovos Agora", function()
    local ovos = EscanearOvos()
    InfoOvosAba:Atualizar(#ovos)
    local alvo = getgenv().ROE.BuscarOvoAlvo()
    if alvo then
        InfoAlvo:Atualizar(alvo.Objeto.Name)
        InfoRar:Atualizar(alvo.Raridade)
        InfoMut:Atualizar(alvo.Mutacao)
        InfoTam:Atualizar(string.format("%.1f", alvo.Tamanho))
        InfoDistAba:Atualizar(string.format("%.0f studs", alvo.Distancia))
        Win:Notificacao("Ovo Encontrado!", alvo.Raridade .. " — " .. alvo.Objeto.Name, "sucesso")
    else
        Win:Notificacao("Busca", "Nenhum ovo da raridade selecionada encontrado.", "aviso")
    end
end)

TabBuscar:Botao("🏃  Ir Até o Ovo Mais Próximo", function()
    local alvo = getgenv().ROE.BuscarOvoAlvo()
    if alvo then
        ROE.Estado.OvoAlvo  = alvo.Objeto.Name
        ROE.Estado.VooAtivo = true
        getgenv().ROE.VoarPara(alvo.Posicao, ROE.Config.VelocidadeIda, function()
            getgenv().ROE.RealizarRoubo(alvo)
            ROE.Estado.VooAtivo = false
        end)
        Win:Notificacao("Indo!", "Voando até " .. alvo.Raridade .. "...", "info")
    else
        Win:Notificacao("Busca", "Selecione uma raridade primeiro.", "aviso")
    end
end)

-- Atualização periódica da aba
local ultimo_scan = 0
local conn = RunService.Heartbeat:Connect(function()
    ultimo_scan = ultimo_scan + 1
    if ultimo_scan >= 180 then  -- ~3 segundos
        ultimo_scan = 0
        local ovos = EscanearOvos()
        InfoOvosAba:Atualizar(#ovos)
        local E = ROE.Estado
        if E.OvoAlvo then InfoAlvo:Atualizar(E.OvoAlvo) end
    end
end)
table.insert(ROE.Conexoes, conn)

print("[ROE] Aba Buscar Ovos carregada.")
