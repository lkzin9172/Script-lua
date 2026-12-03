-- ============================================================
--  ROE Script — mutacoes.lua
--  Aba de filtro por mutações
-- ============================================================

local ROE = getgenv().ROE
local Win = ROE.UI.Win

local TabMut = Win:AdicionarAba("Mutações", "🧬")

TabMut:Secao("Filtrar por Mutação")
TabMut:Label("Marque as mutações que deseja. Deixe tudo desmarcado para ignorar o filtro.", Color3.fromRGB(130,130,155))

TabMut:Separador()

-- Mutações conhecidas / comuns em jogos de ovos Roblox
local mutacoesConhecidas = {
    "Gold", "Rainbow", "Neon", "Shiny", "Giant",
    "Tiny", "Pastel", "Shadow", "Cosmic", "Frozen",
    "Lava", "Crystal", "Thunder", "Storm", "Void",
    "Light", "Dark", "Mythic Glow", "Fire", "Ice"
}

local MultiMut = TabMut:MultiSelect(mutacoesConhecidas, function(lista, _)
    ROE.Estado.MutacoesSelecionadas = lista
end)

TabMut:Separador()

TabMut:Botao("✅  Selecionar Todas", function()
    MultiMut:SelecionarTodos()
    local all = {}
    for _, m in ipairs(mutacoesConhecidas) do table.insert(all, m) end
    ROE.Estado.MutacoesSelecionadas = all
end, Color3.fromRGB(0, 110, 60))

TabMut:Botao("❌  Desmarcar Todas (sem filtro)", function()
    MultiMut:LimparTodos()
    ROE.Estado.MutacoesSelecionadas = {}
end, Color3.fromRGB(100, 40, 40))

TabMut:Separador()
TabMut:Secao("Configurações de Mutação")

local TogglePriorizarMut = TabMut:Toggle("⬆  Priorizar Mutações Raras", true, function(v)
    ROE.Config.PriorizarMutacoes = v
end)

local ToggleIgnorarSemMut = TabMut:Toggle("🚫  Ignorar Ovos Sem Mutação", false, function(v)
    ROE.Config.IgnorarSemMutacao = v
end)

TabMut:Separador()
TabMut:Secao("Status")

local InfoMutSel = TabMut:Label("Filtro de mutação: desativado (pega todos)", Color3.fromRGB(130,130,155))

local RunService = game:GetService("RunService")
local conn = RunService.Heartbeat:Connect(function()
    local sel = ROE.Estado.MutacoesSelecionadas
    if #sel == 0 then
        InfoMutSel.Label.Text = "Filtro: desativado — aceita qualquer mutação"
        InfoMutSel.Label.TextColor3 = Color3.fromRGB(130,130,155)
    else
        InfoMutSel.Label.Text = "Filtrando: " .. table.concat(sel, " · ")
        InfoMutSel.Label.TextColor3 = Color3.fromRGB(0,180,255)
    end
end)
table.insert(ROE.Conexoes, conn)

TabMut:Separador()
TabMut:Label("Nota: Mutações detectadas dinamicamente via atributo no jogo.", Color3.fromRGB(80,80,100))
TabMut:Label("Se a mutação não aparecer na lista, ela será pega normalmente.", Color3.fromRGB(80,80,100))

print("[ROE] Aba Mutações carregada.")
