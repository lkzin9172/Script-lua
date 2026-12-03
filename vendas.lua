-- ============================================================
--  ROE Script — vendas.lua
--  Aba de vendas automáticas
-- ============================================================

local ROE        = getgenv().ROE
local Win        = ROE.UI.Win
local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer

local TabVendas = Win:AdicionarAba("Vendas", "💰")

TabVendas:Secao("Venda Automática")

local ToggleVenderAuto = TabVendas:Toggle("💸  Vender Automaticamente", false, function(v)
    ROE.Config.VenderAuto = v
    if v then
        task.spawn(function()
            while ROE.Config.VenderAuto do
                for nome, remote in pairs(ROE.Remotes) do
                    if nome:lower():find("sell") or nome:lower():find("vend") then
                        pcall(function() remote:FireServer() end)
                    end
                end
                task.wait(ROE.Config.IntervaloVenda or 5)
            end
        end)
    end
end)

TabVendas:Separador()
TabVendas:Secao("Raridades para Vender")

local MultiVendaRar = TabVendas:MultiSelect(ROE.Raridades, function(lista)
    ROE.Config.RaridadesVenda = lista
end)

TabVendas:Separador()
TabVendas:Secao("Configurações")

TabVendas:Slider("Intervalo entre Vendas (s)", 1, 30, 5, function(v)
    ROE.Config.IntervaloVenda = v
end)

TabVendas:Slider("Valor Mínimo para Vender", 0, 10000, 0, function(v)
    ROE.Config.ValorMinimoVenda = v
end)

local ToggleProtFavVenda = TabVendas:Toggle("❤️  Não Vender Favoritos", true, function(v)
    ROE.Config.ProtegerFavoritosVenda = v
end)

TabVendas:Separador()
TabVendas:Secao("Estatísticas")

local InfoDinheiro = TabVendas:InfoBox("Total Recebido", "0 coins")
local InfoVendidos = TabVendas:InfoBox("Pets Vendidos",  "0")

local totalRecebido = 0
local totalVendidos = 0

-- Monitora evento de venda
local function OnVenda(valor)
    totalRecebido = totalRecebido + (valor or 0)
    totalVendidos = totalVendidos + 1
    InfoDinheiro:Atualizar(totalRecebido .. " coins")
    InfoVendidos:Atualizar(totalVendidos)
end
getgenv().ROE.OnVenda = OnVenda

TabVendas:Botao("🔄  Vender Agora (Manual)", function()
    for nome, remote in pairs(ROE.Remotes) do
        if nome:lower():find("sell") or nome:lower():find("vend") then
            pcall(function() remote:FireServer() end)
        end
    end
    Win:Notificacao("Venda", "Tentativa de venda executada.", "info")
end)

print("[ROE] Aba Vendas carregada.")
