-- ============================================================
--  ROE Script — ciclo_automatico.lua
--  Ciclo automático completo de busca, roubo e retorno
-- ============================================================

local ROE        = getgenv().ROE
local Win        = ROE.UI.Win
local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer

local TabCiclo = Win:AdicionarAba("Ciclo Auto", "🔄")

TabCiclo:Secao("Ciclo Automático de Busca")
TabCiclo:Label("O ciclo busca, rouba e retorna automaticamente.", Color3.fromRGB(130,130,155))

TabCiclo:Separador()

local InfoEtapa   = TabCiclo:InfoBox("Etapa Atual",    "Aguardando")
local InfoOvoCiclo= TabCiclo:InfoBox("Ovo Alvo",       "—")
local InfoRarCiclo= TabCiclo:InfoBox("Raridade",       "—")
local InfoQtdCiclo= TabCiclo:InfoBox("Total Pegos",    "0")
local InfoStatus  = TabCiclo:InfoBox("Status",         "Parado")
local InfoMotivo  = TabCiclo:InfoBox("Último Evento",  "—")

TabCiclo:Separador()
TabCiclo:Secao("Controles")

local ToggleCiclo = TabCiclo:Toggle("▶  Ativar Ciclo Automático", false, function(v)
    ROE.Estado.CicloAtivo = v
    ROE.Estado.BuscaAtiva = v
    ROE.Estado.VooAtivo   = v
    if v then
        ROE.Estado.EtapaAtual = "Iniciando..."
        ROE.Estado.StatusVoo  = "Ativo"
    else
        ROE.Estado.EtapaAtual = "Pausado"
        ROE.Estado.StatusVoo  = "Desativado"
    end
end)

TabCiclo:Botao("⏸  Pausar", function()
    ROE.Estado.CicloAtivo = false
    ROE.Estado.BuscaAtiva = false
    ROE.Estado.VooAtivo   = false
    ToggleCiclo:Setar(false)
    Win:Notificacao("Ciclo", "Pausado. Pressione ativar para retomar.", "aviso")
end, Color3.fromRGB(160, 120, 0))

TabCiclo:Botao("⏹  Parar Completamente", function()
    ROE.Estado.CicloAtivo = false
    ROE.Estado.BuscaAtiva = false
    ROE.Estado.VooAtivo   = false
    ToggleCiclo:Setar(false)
    -- Para o personagem
    local char = LP.Character
    if char then
        local Hum = char:FindFirstChild("Humanoid")
        local HRP = char:FindFirstChild("HumanoidRootPart")
        if Hum and HRP then
            Hum:MoveTo(HRP.Position)
            Hum.PlatformStand = false
        end
    end
    Win:Notificacao("Ciclo", "Ciclo encerrado.", "erro")
end, Color3.fromRGB(160, 40, 40))

TabCiclo:Separador()
TabCiclo:Secao("Histórico")
local InfoHistorico = TabCiclo:Label("Aguardando primeiro ciclo...", Color3.fromRGB(100,100,120))

-- ─── Lógica do ciclo ─────────────────────────────────────────

local historico = {}
local emCiclo   = false

local function RegistrarHistorico(msg)
    table.insert(historico, 1, msg)
    if #historico > 5 then table.remove(historico) end
    InfoHistorico.Label.Text = table.concat(historico, "\n")
end

local function SetEtapa(etapa)
    ROE.Estado.EtapaAtual = etapa
    InfoEtapa:Atualizar(etapa)
end

local function AtualizarStatus()
    InfoOvoCiclo:Atualizar(ROE.Estado.OvoAlvo or "—")
    InfoRarCiclo:Atualizar(ROE.Estado.UltimaRaridade or "—")
    InfoQtdCiclo:Atualizar(ROE.Estado.OvosPegos)
    InfoStatus:Atualizar(ROE.Estado.CicloAtivo and "🟢 Ativo" or "🔴 Parado")
end

-- Verifica se personagem está vivo e funcional
local function VerificarPersonagem()
    local char = LP.Character
    if not char then return false end
    local Hum = char:FindFirstChild("Humanoid")
    local HRP = char:FindFirstChild("HumanoidRootPart")
    if not Hum or not HRP then return false end
    if Hum.Health <= 0 then
        SetEtapa("Personagem morreu — aguardando respawn")
        InfoMotivo:Atualizar("Personagem morreu")
        RegistrarHistorico("[!] Morreu — aguardando respawn")
        ROE.Estado.CicloAtivo = false
        ToggleCiclo:Setar(false)
        -- Aguarda respawn e reativa
        task.delay(5, function()
            LP.CharacterAdded:Wait()
            task.wait(2)
            if ROE.Autenticado then
                ROE.Estado.CicloAtivo = true
                ToggleCiclo:Setar(true)
                emCiclo = false
            end
        end)
        return false
    end
    return true
end

-- Loop principal do ciclo
local conn = RunService.Heartbeat:Connect(function()
    AtualizarStatus()
end)
table.insert(ROE.Conexoes, conn)

-- Ciclo assíncrono
task.spawn(function()
    while true do
        task.wait(0.5)

        if not ROE.Estado.CicloAtivo or emCiclo then
            continue
        end

        if not VerificarPersonagem() then
            task.wait(3)
            continue
        end

        if #ROE.Estado.RaridadesSelecionadas == 0 then
            SetEtapa("⚠ Selecione uma raridade na aba Raridades")
            InfoMotivo:Atualizar("Nenhuma raridade selecionada")
            task.wait(2)
            continue
        end

        emCiclo = true

        -- ETAPA 1: Identificar ovos disponíveis
        SetEtapa("Etapa 1 — Identificando ovos...")
        task.wait(0.3)

        -- ETAPA 2: Filtrar por raridade
        SetEtapa("Etapa 2 — Filtrando por raridade...")
        local alvo = getgenv().ROE.BuscarOvoAlvo()

        if not alvo then
            SetEtapa("Aguardando ovo da raridade escolhida...")
            InfoMotivo:Atualizar("Nenhum ovo disponível — aguardando")
            RegistrarHistorico("[~] Aguardando ovo " .. table.concat(ROE.Estado.RaridadesSelecionadas, "/"))
            emCiclo = false
            task.wait(3)
            continue
        end

        -- ETAPA 3: Selecionar ovo
        SetEtapa("Etapa 3 — Ovo selecionado: " .. alvo.Raridade)
        ROE.Estado.OvoAlvo       = alvo.Objeto.Name
        ROE.Estado.UltimaRaridade = alvo.Raridade
        InfoOvoCiclo:Atualizar(alvo.Objeto.Name)
        InfoRarCiclo:Atualizar(alvo.Raridade)
        RegistrarHistorico("[+] Alvo: " .. alvo.Raridade .. " — " .. alvo.Objeto.Name)
        task.wait(0.2)

        -- ETAPA 4: Deslocar até o ovo
        SetEtapa("Etapa 4 — Voando até o ovo...")
        ROE.Estado.VooAtivo = true

        local chegouAoOvo = false
        getgenv().ROE.VoarPara(alvo.Posicao, ROE.Config.VelocidadeIda, function()
            chegouAoOvo = true
        end)

        -- Aguarda chegada (timeout 30s)
        local timeout = 30
        while not chegouAoOvo and timeout > 0 do
            if not ROE.Estado.CicloAtivo then break end
            task.wait(0.5)
            timeout = timeout - 0.5
        end

        if not ROE.Estado.CicloAtivo then emCiclo = false continue end

        if timeout <= 0 then
            SetEtapa("Timeout — ovo não alcançado, tentando novamente")
            InfoMotivo:Atualizar("Timeout ao voar para o ovo")
            RegistrarHistorico("[!] Timeout — ovo não alcançado")
            emCiclo = false
            continue
        end

        -- Verifica se ovo ainda existe
        if not alvo.Objeto or not alvo.Objeto.Parent then
            SetEtapa("Ovo desapareceu — recomeçando busca")
            InfoMotivo:Atualizar("Ovo foi pego por outro jogador")
            RegistrarHistorico("[~] Ovo sumiu — recomeçando")
            emCiclo = false
            continue
        end

        -- ETAPA 5: Realizar roubo
        SetEtapa("Etapa 5 — Realizando roubo...")
        local roubou = getgenv().ROE.RealizarRoubo(alvo)
        task.wait(1)  -- Aguarda animação/confirmação

        -- Verifica se roubo foi confirmado (ovo sumiu do workspace)
        local rouboConcluido = roubou and (not alvo.Objeto.Parent)
        if rouboConcluido then
            ROE.Estado.OvosPegos  = ROE.Estado.OvosPegos + 1
            ROE.Estado.UltimoOvo  = alvo.Raridade .. " — " .. alvo.Objeto.Name
            InfoQtdCiclo:Atualizar(ROE.Estado.OvosPegos)
            RegistrarHistorico("[✓] Roubou: " .. alvo.Raridade)
            Win:Notificacao("Ovo Roubado!", alvo.Raridade .. " obtido!", "sucesso")
        else
            RegistrarHistorico("[~] Interação realizada — verificando...")
            InfoMotivo:Atualizar("Interação executada")
        end

        -- ETAPA 6: Retornar à base
        SetEtapa("Etapa 6 — Retornando à base...")
        local chegouBase = false
        getgenv().ROE.RetornarBase(function()
            chegouBase = true
        end)

        -- Aguarda retorno (timeout 30s)
        local timeoutBase = 30
        while not chegouBase and timeoutBase > 0 do
            if not ROE.Estado.CicloAtivo then break end
            task.wait(0.5)
            timeoutBase = timeoutBase - 0.5
        end

        -- ETAPA 7: Verificar retorno
        SetEtapa("Etapa 7 — Verificando retorno...")
        task.wait(0.5)

        -- ETAPA 8: Iniciar nova busca
        ROE.Estado.VooAtivo = false
        SetEtapa("Etapa 8 — Iniciando nova busca...")
        emCiclo = false
        task.wait(0.5)
    end
end)

print("[ROE] Aba Ciclo Automático carregada.")
