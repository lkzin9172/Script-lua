-- ============================================================
--  ROE Script — pets.lua
--  Aba de gerenciamento de pets
-- ============================================================

local ROE        = getgenv().ROE
local Win        = ROE.UI.Win
local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer

local TabPets = Win:AdicionarAba("Pets", "🐾")

TabPets:Secao("Equipar Pets")

local ToggleEquiparMelhores = TabPets:Toggle("⚔️  Equipar Melhores Pets Auto", false, function(v)
    ROE.Config.EquiparMelhoresPets = v
    if v then
        task.spawn(function()
            while ROE.Config.EquiparMelhoresPets do
                -- Tenta equipar via RemoteEvent
                for nome, remote in pairs(ROE.Remotes) do
                    if nome:lower():find("equip") or nome:lower():find("equipar") then
                        pcall(function() remote:FireServer() end)
                    end
                end
                task.wait(5)
            end
        end)
    end
end)

TabPets:Separador()
TabPets:Secao("Combinação de Pets")

local ToggleCombinar = TabPets:Toggle("🔀  Combinar Pets Automaticamente", false, function(v)
    ROE.Config.CombinarPets = v
    if v then
        task.spawn(function()
            while ROE.Config.CombinarPets do
                for nome, remote in pairs(ROE.Remotes) do
                    if nome:lower():find("fuse") or nome:lower():find("combine") or nome:lower():find("combinar") then
                        pcall(function() remote:FireServer() end)
                    end
                end
                task.wait(4)
            end
        end)
    end
end)

TabPets:Label("Raridades para combinar (selecione abaixo):", Color3.fromRGB(130,130,155))

local MultiCombRar = TabPets:MultiSelect(ROE.Raridades, function(lista)
    ROE.Config.RaridadesCombinar = lista
end)

TabPets:Separador()
TabPets:Secao("Proteção de Pets")

local ToggleProtegerFavoritos = TabPets:Toggle("❤️  Proteger Pets Favoritos", true, function(v)
    ROE.Config.ProtegerFavoritos = v
end)

local ToggleProtegerEspeciais = TabPets:Toggle("🌟  Proteger Pets Especiais", true, function(v)
    ROE.Config.ProtegerEspeciais = v
end)

TabPets:Separador()
TabPets:Secao("Venda de Pets")

local MultiVendaRar = TabPets:MultiSelect({"Comum","Incomum","Raro"}, function(lista)
    ROE.Config.RaridadesVenderPets = lista
end)

local ToggleVenderPets = TabPets:Toggle("💰  Vender Pets Automaticamente", false, function(v)
    ROE.Config.VenderPetsAuto = v
    if v then
        task.spawn(function()
            while ROE.Config.VenderPetsAuto do
                for nome, remote in pairs(ROE.Remotes) do
                    if nome:lower():find("sell") or nome:lower():find("vend") then
                        pcall(function() remote:FireServer() end)
                    end
                end
                task.wait(5)
            end
        end)
    end
end)

TabPets:Separador()
TabPets:Secao("Informações")

local InfoTotalPets = TabPets:InfoBox("Total de Pets",     "—")
local InfoMelhorPet = TabPets:InfoBox("Melhor Pet",        "—")

print("[ROE] Aba Pets carregada.")
