-- ============================================================
--  ROE Script — principal.lua
--  Inicializa o painel e a aba Principal
-- ============================================================

local ROE    = getgenv().ROE
local CriarJanela = ROE.UI.CriarJanela

-- Cria janela principal
local Win, GUI = CriarJanela("ROE Script Premium — Roube Um Ovo")
getgenv().ROE.UI.Win = Win
getgenv().ROE.UI.GUI = GUI

-- ─── Aba: Principal ──────────────────────────────────────────
local TabPrincipal = Win:AdicionarAba("Principal", "🏠")

TabPrincipal:Secao("Automação Principal")

local ToggleRoubar = TabPrincipal:Toggle("🥚  Roubar Ovos Automaticamente", false, function(v)
    ROE.Estado.BuscaAtiva = v
    ROE.Estado.EtapaAtual = v and "Iniciando busca..." or "Aguardando"
    if not v then
        -- Para o personagem
        local char = game:GetService("Players").LocalPlayer.Character
        if char and char:FindFirstChild("Humanoid") then
            char.Humanoid:MoveTo(char.HumanoidRootPart.Position)
        end
    end
end)

local ToggleDetectar = TabPrincipal:Toggle("🔍  Detectar Ovos Disponíveis", true, function(v)
    ROE.Config.DetectarOvos = v
end)

local ToggleIdentRaros = TabPrincipal:Toggle("⭐  Identificar Ovos Raros", true, function(v)
    ROE.Config.IdentificarRaros = v
end)

local TogglePriorizar = TabPrincipal:Toggle("🎯  Priorizar Ovos Selecionados", true, function(v)
    ROE.Config.PriorizarSelecionados = v
end)

local ToggleIgnorarInferiores = TabPrincipal:Toggle("🚫  Ignorar Ovos Inferiores", true, function(v)
    ROE.Config.IgnorarInferiores = v
end)

TabPrincipal:Separador()
TabPrincipal:Secao("Personagem")

local ToggleRetornar = TabPrincipal:Toggle("🏃  Retornar à Base Automaticamente", true, function(v)
    ROE.Config.RetornarBase = v
end)

local ToggleRecuperar = TabPrincipal:Toggle("🔄  Recuperar se Ficar Preso", true, function(v)
    ROE.Config.RecuperarPreso = v
end)

TabPrincipal:Separador()
TabPrincipal:Secao("Status da Automação")

local InfoEtapa    = TabPrincipal:InfoBox("Etapa Atual",  "Aguardando")
local InfoOvo      = TabPrincipal:InfoBox("Ovo Alvo",     "—")
local InfoUltimo   = TabPrincipal:InfoBox("Último Ovo",   "—")
local InfoQtd      = TabPrincipal:InfoBox("Ovos Obtidos", "0")
local InfoRaridade = TabPrincipal:InfoBox("Raridade Alvo","—")

TabPrincipal:Separador()

TabPrincipal:Botao("⏸  Pausar Ciclo", function()
    ROE.Estado.CicloAtivo = false
    ROE.Estado.BuscaAtiva = false
    ToggleRoubar:Setar(false)
    Win:Notificacao("Ciclo Pausado", "A automação foi pausada.", "aviso")
end, Color3.fromRGB(180, 130, 0))

TabPrincipal:Botao("⏹  Parar Tudo", function()
    ROE.Estado.CicloAtivo   = false
    ROE.Estado.BuscaAtiva   = false
    ROE.Estado.VooAtivo     = false
    ToggleRoubar:Setar(false)
    -- Para o personagem imediatamente
    local char = game:GetService("Players").LocalPlayer.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid:MoveTo(char.HumanoidRootPart.Position)
        char.Humanoid.PlatformStand = false
    end
    Win:Notificacao("Parado", "Todas as automações foram desativadas.", "erro")
end, Color3.fromRGB(160, 40, 40))

-- Atualiza painel de status em loop
local RunService = game:GetService("RunService")
local conn = RunService.Heartbeat:Connect(function()
    local E = ROE.Estado
    InfoEtapa:Atualizar(E.EtapaAtual)
    InfoOvo:Atualizar(E.OvoAlvo or "—")
    InfoUltimo:Atualizar(E.UltimoOvo)
    InfoQtd:Atualizar(E.OvosPegos)
    local rar = #E.RaridadesSelecionadas > 0 and table.concat(E.RaridadesSelecionadas, ", ") or "—"
    InfoRaridade:Atualizar(rar)
end)
table.insert(ROE.Conexoes, conn)

-- Referências globais de UI
ROE.UI.ToggleRoubar = ToggleRoubar

print("[ROE] Aba Principal carregada.")
