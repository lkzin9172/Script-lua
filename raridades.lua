-- ============================================================
--  ROE Script — raridades.lua
--  Aba de seleção de raridades + lógica de filtro
-- ============================================================

local ROE = getgenv().ROE
local Win = ROE.UI.Win

local TabRaridades = Win:AdicionarAba("Raridades", "⭐")

TabRaridades:Secao("Selecionar Raridades Alvo")
TabRaridades:Label("Marque as raridades que deseja buscar:", Color3.fromRGB(130,130,155))

local listaRaridades = ROE.Raridades

local MultiRar = TabRaridades:MultiSelect(listaRaridades, function(lista, mapa)
    ROE.Estado.RaridadesSelecionadas = lista
end)

TabRaridades:Separador()

TabRaridades:Botao("✅  Selecionar Todas", function()
    MultiRar:SelecionarTodos()
    ROE.Estado.RaridadesSelecionadas = {table.unpack(listaRaridades)}
    Win:Notificacao("Raridades", "Todas as raridades selecionadas.", "sucesso")
end, Color3.fromRGB(0, 130, 60))

TabRaridades:Botao("❌  Desmarcar Todas", function()
    MultiRar:LimparTodos()
    ROE.Estado.RaridadesSelecionadas = {}
    Win:Notificacao("Raridades", "Seleção limpa.", "aviso")
end, Color3.fromRGB(100, 40, 40))

TabRaridades:Separador()
TabRaridades:Secao("Raridades Selecionadas")

local InfoSel = TabRaridades:Label("Nenhuma raridade selecionada.", Color3.fromRGB(0,180,255))

TabRaridades:Separador()
TabRaridades:Secao("Regras de Prioridade")
TabRaridades:Label("• Se selecionar Secreto: busca APENAS Secreto.", Color3.fromRGB(130,130,155))
TabRaridades:Label("• Ovos fora das raridades escolhidas são ignorados.", Color3.fromRGB(130,130,155))
TabRaridades:Label("• Se não houver ovos disponíveis, o ciclo aguarda.", Color3.fromRGB(130,130,155))
TabRaridades:Label("• Nunca troca automaticamente para raridade inferior.", Color3.fromRGB(130,130,155))

-- Atualização de texto de seleção
local RunService = game:GetService("RunService")
local conn = RunService.Heartbeat:Connect(function()
    local sel = ROE.Estado.RaridadesSelecionadas
    if #sel == 0 then
        InfoSel.Label.Text = "Nenhuma raridade selecionada."
        InfoSel.Label.TextColor3 = Color3.fromRGB(180,60,60)
    else
        InfoSel.Label.Text = "✓  " .. table.concat(sel, " · ")
        InfoSel.Label.TextColor3 = Color3.fromRGB(0,180,255)
    end
end)
table.insert(ROE.Conexoes, conn)

-- Função de verificação de raridade usada pelos outros módulos
function getgenv().ROE.VerificarRaridade(raridade)
    if not raridade then return false end
    local sel = ROE.Estado.RaridadesSelecionadas
    if #sel == 0 then return false end
    for _, r in ipairs(sel) do
        if r:lower() == raridade:lower() then return true end
    end
    return false
end

print("[ROE] Aba Raridades carregada.")
