-- ============================================================
--  ROE Script — melhorias.lua
--  Aba de melhorias, upgrades e recompensas
-- ============================================================

local ROE        = getgenv().ROE
local Win        = ROE.UI.Win
local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer

local TabMel = Win:AdicionarAba("Melhorias", "⚙️")

TabMel:Secao("Upgrades Automáticos")

local ToggleTreinar = TabMel:Toggle("🏋  Treinar Automaticamente", false, function(v)
    ROE.Config.TreinarAuto = v
    if v then
        task.spawn(function()
            while ROE.Config.TreinarAuto do
                for nome, remote in pairs(ROE.Remotes) do
                    if nome:lower():find("train") or nome:lower():find("treinar") then
                        pcall(function() remote:FireServer() end)
                    end
                end
                task.wait(2)
            end
        end)
    end
end)

local ToggleMelhorarEsteira = TabMel:Toggle("🔧  Melhorar Esteira", false, function(v)
    ROE.Config.MelhorarEsteira = v
    if v then
        task.spawn(function()
            while ROE.Config.MelhorarEsteira do
                for nome, remote in pairs(ROE.Remotes) do
                    if nome:lower():find("belt") or nome:lower():find("esteira") or nome:lower():find("conveyor") then
                        pcall(function() remote:FireServer() end)
                    end
                end
                task.wait(3)
            end
        end)
    end
end)

local ToggleMelhorarBase = TabMel:Toggle("🏠  Melhorar Base", false, function(v)
    ROE.Config.MelhorarBase = v
    if v then
        task.spawn(function()
            while ROE.Config.MelhorarBase do
                for nome, remote in pairs(ROE.Remotes) do
                    if nome:lower():find("base") or nome:lower():find("upgrade") or nome:lower():find("melhorar") then
                        pcall(function() remote:FireServer() end)
                    end
                end
                task.wait(5)
            end
        end)
    end
end)

local ToggleComprarMelhorias = TabMel:Toggle("🛒  Comprar Melhorias Disponíveis", false, function(v)
    ROE.Config.ComprarMelhorias = v
    if v then
        task.spawn(function()
            while ROE.Config.ComprarMelhorias do
                for nome, remote in pairs(ROE.Remotes) do
                    if nome:lower():find("buy") or nome:lower():find("comprar") or nome:lower():find("purchase") then
                        pcall(function() remote:FireServer() end)
                    end
                end
                task.wait(5)
            end
        end)
    end
end)

TabMel:Separador()
TabMel:Secao("Equipar e Resgatar")

local ToggleEquiparTrilhas = TabMel:Toggle("🎨  Equipar Trilhas", false, function(v)
    ROE.Config.EquiparTrilhas = v
    if v then
        task.spawn(function()
            while ROE.Config.EquiparTrilhas do
                for nome, remote in pairs(ROE.Remotes) do
                    if nome:lower():find("trail") or nome:lower():find("trilha") then
                        pcall(function() remote:FireServer() end)
                    end
                end
                task.wait(10)
            end
        end)
    end
end)

local ToggleResgatarRec = TabMel:Toggle("🎁  Resgatar Recompensas", false, function(v)
    ROE.Config.ResgatarRec = v
    if v then
        task.spawn(function()
            while ROE.Config.ResgatarRec do
                for nome, remote in pairs(ROE.Remotes) do
                    if nome:lower():find("reward") or nome:lower():find("recompensa") or nome:lower():find("claim") then
                        pcall(function() remote:FireServer() end)
                    end
                end
                task.wait(60)  -- A cada minuto
            end
        end)
    end
end)

local ToggleResgatarOffline = TabMel:Toggle("💤  Resgatar Recompensas Offline", false, function(v)
    ROE.Config.ResgatarOffline = v
    if v then
        task.spawn(function()
            while ROE.Config.ResgatarOffline do
                for nome, remote in pairs(ROE.Remotes) do
                    if nome:lower():find("offline") or nome:lower():find("afk") then
                        pcall(function() remote:FireServer() end)
                    end
                end
                task.wait(120)
            end
        end)
    end
end)

TabMel:Separador()
TabMel:Secao("Progresso")

local InfoProgresso = TabMel:InfoBox("Melhorias Compradas", "0")
local InfoTreino    = TabMel:InfoBox("Treinos Realizados",  "0")

local melhoriasCont = 0
local treinosCont   = 0

local conn = RunService.Heartbeat:Connect(function()
    -- placeholder de atualização
end)
table.insert(ROE.Conexoes, conn)

print("[ROE] Aba Melhorias carregada.")
