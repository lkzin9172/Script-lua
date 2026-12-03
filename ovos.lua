-- ============================================================
--  ROE Script — ovos.lua
--  Aba Ovos e Chocagem + Tamanho e Peso
-- ============================================================

local ROE        = getgenv().ROE
local Win        = ROE.UI.Win
local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer

-- ─── Aba Tamanho e Peso ───────────────────────────────────────
local TabTam = Win:AdicionarAba("Tamanho/Peso", "⚖️")

TabTam:Secao("Filtros de Tamanho e Peso")

TabTam:Slider("Tamanho Mínimo", 0, 100, 0, function(v)
    ROE.Estado.TamanhoMinimo = v
end)

TabTam:Slider("Peso Mínimo", 0, 1000, 0, function(v)
    ROE.Estado.PesoMinimo = v
end)

TabTam:Separador()

local ToggleBuscarGrande = TabTam:Toggle("🔍  Buscar Apenas Ovos Grandes", false, function(v)
    ROE.Config.BuscarGrande = v
    if v then ROE.Estado.TamanhoMinimo = 50 end
end)

local TogglePriorizarGigante = TabTam:Toggle("⬆  Priorizar Ovos Gigantes", false, function(v)
    ROE.Config.PriorizarGigante = v
end)

TabTam:Separador()
TabTam:Secao("Informações do Ovo Atual")

local InfoTamAtual = TabTam:InfoBox("Tamanho Atual",  "—")
local InfoPesAtual = TabTam:InfoBox("Peso Atual",     "—")
local InfoFiltroTam = TabTam:InfoBox("Filtro Ativo",  "Desativado")

local conn1 = RunService.Heartbeat:Connect(function()
    local min = ROE.Estado.TamanhoMinimo or 0
    InfoFiltroTam:Atualizar(min > 0 and ("Min: " .. min) or "Desativado")
end)
table.insert(ROE.Conexoes, conn1)

-- ─── Aba Ovos e Chocagem ───────────────────────────────────────
local TabOvos = Win:AdicionarAba("Ovos/Chocar", "🐣")

TabOvos:Secao("Chocagem Automática")

local ToggleChocarAuto = TabOvos:Toggle("🐣  Chocar Automaticamente", false, function(v)
    ROE.Config.ChocarAuto = v
    if v then
        task.spawn(function()
            while ROE.Config.ChocarAuto do
                -- Busca RemoteEvent de chocagem
                for nome, remote in pairs(ROE.Remotes) do
                    if nome:lower():find("hatch") or nome:lower():find("chocar") then
                        pcall(function()
                            if remote:IsA("RemoteEvent") then
                                remote:FireServer()
                            elseif remote:IsA("RemoteFunction") then
                                remote:InvokeServer()
                            end
                        end)
                    end
                end
                task.wait(2)
            end
        end)
    end
end)

local ToggleColocarAuto = TabOvos:Toggle("📥  Colocar Ovos Automaticamente", false, function(v)
    ROE.Config.ColocarAuto = v
    if v then
        task.spawn(function()
            while ROE.Config.ColocarAuto do
                for nome, remote in pairs(ROE.Remotes) do
                    if nome:lower():find("place") or nome:lower():find("colocar") or nome:lower():find("nest") then
                        pcall(function() remote:FireServer() end)
                    end
                end
                task.wait(3)
            end
        end)
    end
end)

TabOvos:Separador()
TabOvos:Secao("Prioridade de Chocagem")

TabOvos:Slider("Prioridade (1=Mais raro)", 1, 10, 1, function(v)
    ROE.Config.PrioridadeChocagem = v
end)

local ToggleChocarRaros = TabOvos:Toggle("⭐  Priorizar Raros na Chocagem", true, function(v)
    ROE.Config.ChocarRarosPrimeiro = v
end)

TabOvos:Separador()
TabOvos:Secao("Status de Chocagem")

local InfoChoques = TabOvos:InfoBox("Ovos Chocados", "0")
local ovosChocados = 0

-- Monitora chocagem
local conn2 = RunService.Heartbeat:Connect(function()
    -- Placeholder: em jogo real, incrementa ao receber pet do ovo
end)
table.insert(ROE.Conexoes, conn2)

print("[ROE] Abas Tamanho/Peso e Ovos/Chocar carregadas.")
