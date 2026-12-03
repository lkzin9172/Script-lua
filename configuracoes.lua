-- ============================================================
--  ROE Script — configuracoes.lua
--  Aba de configurações, Status e salvamento
-- ============================================================

local ROE        = getgenv().ROE
local Win        = ROE.UI.Win
local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer

-- Chave de salvar configurações (via writefile se disponível)
local CFG_PATH = "ROE_Config.json"

local function SalvarConfig()
    local ok = pcall(function()
        local data = {
            VelocidadeIda     = ROE.Config.VelocidadeIda,
            VelocidadeRetorno = ROE.Config.VelocidadeRetorno,
            AlturaVoo         = ROE.Config.AlturaVoo,
            DistanciaRoubo    = ROE.Config.DistanciaRoubo,
            ESPDistanciaMax   = ROE.Config.ESPDistanciaMax,
            ESPTamanhoTexto   = ROE.Config.ESPTamanhoTexto,
            RaridadesSel      = ROE.Estado.RaridadesSelecionadas,
        }
        writefile(CFG_PATH, game:GetService("HttpService"):JSONEncode(data))
    end)
    return ok
end

local function CarregarConfig()
    local ok = pcall(function()
        if isfile(CFG_PATH) then
            local data = game:GetService("HttpService"):JSONDecode(readfile(CFG_PATH))
            if data.VelocidadeIda     then ROE.Config.VelocidadeIda     = data.VelocidadeIda     end
            if data.VelocidadeRetorno then ROE.Config.VelocidadeRetorno = data.VelocidadeRetorno end
            if data.AlturaVoo         then ROE.Config.AlturaVoo         = data.AlturaVoo         end
            if data.RaridadesSel      then ROE.Estado.RaridadesSelecionadas = data.RaridadesSel  end
        end
    end)
    return ok
end

-- ─── Aba Configurações ────────────────────────────────────────
local TabCfg = Win:AdicionarAba("Configurações", "⚙️")

TabCfg:Secao("Aparência")

TabCfg:Toggle("🔔  Notificações Ativadas", true, function(v)
    ROE.Config.SomNotificacao = v
end)

TabCfg:Slider("Transparência do Painel", 0, 80, 0, function(v)
    ROE.Config.Transparencia = v / 100
    local gui = ROE.UI.GUI
    if gui then
        for _, frame in ipairs(gui:GetDescendants()) do
            if frame:IsA("Frame") and frame.Name == "Janela" then
                frame.BackgroundTransparency = v / 100
            end
        end
    end
end)

TabCfg:Slider("Escala do Painel (%)", 70, 130, 100, function(v)
    -- Escala visual (simplificado)
    ROE.Config.EscalaPainel = v / 100
end)

TabCfg:Separador()
TabCfg:Secao("Configurações de Dados")

TabCfg:Botao("💾  Salvar Configurações", function()
    if SalvarConfig() then
        Win:Notificacao("Configurações", "Salvas com sucesso!", "sucesso")
    else
        Win:Notificacao("Configurações", "Erro ao salvar. writefile disponível?", "aviso")
    end
end, Color3.fromRGB(0, 130, 60))

TabCfg:Botao("📂  Carregar Configurações", function()
    if CarregarConfig() then
        Win:Notificacao("Configurações", "Carregadas com sucesso!", "sucesso")
    else
        Win:Notificacao("Configurações", "Nenhuma configuração salva encontrada.", "aviso")
    end
end)

TabCfg:Botao("🔄  Restaurar Padrões", function()
    ROE.Config.VelocidadeIda      = 35
    ROE.Config.VelocidadeRetorno  = 25
    ROE.Config.AlturaVoo          = 15
    ROE.Config.DistanciaRoubo     = 5
    ROE.Config.ESPDistanciaMax    = 500
    ROE.Config.ESPTamanhoTexto    = 14
    Win:Notificacao("Configurações", "Padrões restaurados.", "info")
end)

TabCfg:Separador()
TabCfg:Secao("Desligar")

TabCfg:Botao("⛔  Desativar Todas as Funções", function()
    -- Para tudo
    ROE.Estado.CicloAtivo   = false
    ROE.Estado.BuscaAtiva   = false
    ROE.Estado.VooAtivo     = false
    ROE.Estado.ESPAtivo     = false
    for k in pairs(ROE.Config) do
        if type(ROE.Config[k]) == "boolean" then
            ROE.Config[k] = false
        end
    end
    -- Desconecta todos os loops
    for _, conn in ipairs(ROE.Conexoes) do
        pcall(function() conn:Disconnect() end)
    end
    -- Para personagem
    local char = LP.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid:MoveTo(char.HumanoidRootPart.Position)
        char.Humanoid.WalkSpeed  = 16
        char.Humanoid.JumpPower  = 50
        char.Humanoid.PlatformStand = false
    end
    Win:Notificacao("Sistema", "Todas as funções desativadas.", "aviso")
end, Color3.fromRGB(160, 40, 40))

-- ─── Aba Status ───────────────────────────────────────────────
local TabStatus = Win:AdicionarAba("Status", "📊")

TabStatus:Secao("Status em Tempo Real")

local S_Busca    = TabStatus:InfoBox("Busca Automática",        "Desativada")
local S_Ciclo    = TabStatus:InfoBox("Ciclo Automático",        "Parado")
local S_Voo      = TabStatus:InfoBox("Voo",                    "Desativado")
local S_ESP      = TabStatus:InfoBox("ESP",                    "Desativado")
local S_Etapa    = TabStatus:InfoBox("Etapa Atual",            "—")
local S_Raridade = TabStatus:InfoBox("Raridade Selecionada",   "—")
local S_OvoAlvo  = TabStatus:InfoBox("Ovo Procurado",          "—")
local S_Ultimo   = TabStatus:InfoBox("Último Ovo Obtido",      "—")
local S_Total    = TabStatus:InfoBox("Total de Ovos Obtidos",  "0")
local S_Vel      = TabStatus:InfoBox("Velocidade Atual",       "35")
local S_Retorno  = TabStatus:InfoBox("Status do Retorno",      "—")

TabStatus:Separador()
TabStatus:Secao("Informações do Personagem")

local S_HP    = TabStatus:InfoBox("HP",           "—")
local S_Pos   = TabStatus:InfoBox("Posição",      "—")
local S_Base  = TabStatus:InfoBox("Base Registrada","—")

-- Loop de atualização do status
local connStatus = RunService.Heartbeat:Connect(function()
    local E = ROE.Estado
    local C = ROE.Config

    S_Busca:Atualizar(E.BuscaAtiva  and "🟢 Ativa"   or "🔴 Parada")
    S_Ciclo:Atualizar(E.CicloAtivo  and "🟢 Rodando"  or "🔴 Parado")
    S_Voo:Atualizar(E.VooAtivo      and "🟢 Ativo"   or "🔴 Desativado")
    S_ESP:Atualizar(E.ESPAtivo      and "🟢 Ativo"   or "🔴 Desativado")
    S_Etapa:Atualizar(E.EtapaAtual)
    S_OvoAlvo:Atualizar(E.OvoAlvo or "—")
    S_Ultimo:Atualizar(E.UltimoOvo)
    S_Total:Atualizar(E.OvosPegos)
    S_Vel:Atualizar(C.VelocidadeIda .. " u/s")
    S_Retorno:Atualizar(E.StatusRetorno or "—")

    local sels = E.RaridadesSelecionadas
    S_Raridade:Atualizar(#sels > 0 and table.concat(sels, " / ") or "Nenhuma")

    local char = LP.Character
    if char then
        local Hum = char:FindFirstChild("Humanoid")
        local HRP = char:FindFirstChild("HumanoidRootPart")
        if Hum then
            S_HP:Atualizar(math.floor(Hum.Health) .. " / " .. math.floor(Hum.MaxHealth))
        end
        if HRP then
            local p = HRP.Position
            S_Pos:Atualizar(string.format("%.0f, %.0f, %.0f", p.X, p.Y, p.Z))
        end
    end

    if ROE.PosicaoBase then
        local b = ROE.PosicaoBase
        S_Base:Atualizar(string.format("%.0f, %.0f, %.0f", b.X, b.Y, b.Z))
    else
        S_Base:Atualizar("Não registrada")
    end
end)
table.insert(ROE.Conexoes, connStatus)

-- Carrega configurações salvas na inicialização
task.spawn(function()
    task.wait(1)
    CarregarConfig()
end)

print("[ROE] Abas Configurações e Status carregadas.")
print("[ROE] ✓ Todos os módulos carregados. Bem-vindo, " .. LP.Name .. "!")
Win:Notificacao("ROE Script", "Bem-vindo! Todos os módulos carregados.", "sucesso")
