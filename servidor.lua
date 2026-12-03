-- ============================================================
--  ROE Script — servidor.lua
--  Aba de gerenciamento de servidor
-- ============================================================

local ROE          = getgenv().ROE
local Win          = ROE.UI.Win
local Players      = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local RunService   = game:GetService("RunService")
local Stats        = game:GetService("Stats")

local LP = Players.LocalPlayer

local TabServ = Win:AdicionarAba("Servidor", "🌐")

TabServ:Secao("Informações do Servidor")

local InfoJogadores = TabServ:InfoBox("Jogadores no Servidor", tostring(#Players:GetPlayers()))
local InfoPing      = TabServ:InfoBox("Ping (ms)", "—")
local InfoFPS       = TabServ:InfoBox("FPS", "—")

TabServ:Separador()
TabServ:Secao("Trocar de Servidor")

TabServ:Botao("🔀  Trocar de Servidor", function()
    Win:Notificacao("Servidor", "Procurando servidor vazio...", "info")
    task.spawn(function()
        local ok, err = pcall(function()
            local servidores = {}
            -- Busca servidores via GamepassService ou TeleportService
            local sucesso, resultado = pcall(function()
                return game:HttpGet(
                    "https://games.roblox.com/v1/games/" ..
                    game.PlaceId ..
                    "/servers/Public?sortOrder=Asc&limit=100"
                )
            end)

            if sucesso and resultado then
                local data = game:GetService("HttpService"):JSONDecode(resultado)
                if data and data.data then
                    for _, srv in ipairs(data.data) do
                        if srv.playing < srv.maxPlayers - 1 then
                            table.insert(servidores, srv.id)
                        end
                    end
                end
            end

            if #servidores > 0 then
                local srvId = servidores[math.random(#servidores)]
                TeleportService:TeleportToPlaceInstance(game.PlaceId, srvId, LP)
            else
                Win:Notificacao("Servidor", "Nenhum servidor disponível encontrado.", "aviso")
            end
        end)
        if not ok then
            Win:Notificacao("Servidor", "Erro ao trocar: " .. tostring(err), "erro")
        end
    end)
end, Color3.fromRGB(0, 110, 180))

TabServ:Botao("🔍  Trocar para Servidor com Menos Jogadores", function()
    Win:Notificacao("Servidor", "Buscando servidor vazio...", "info")
    task.spawn(function()
        local sucesso, resultado = pcall(function()
            return game:HttpGet(
                "https://games.roblox.com/v1/games/" ..
                game.PlaceId ..
                "/servers/Public?sortOrder=Asc&limit=10"
            )
        end)
        if sucesso and resultado then
            local data = game:GetService("HttpService"):JSONDecode(resultado)
            if data and data.data and #data.data > 0 then
                local melhor = data.data[1]
                TeleportService:TeleportToPlaceInstance(game.PlaceId, melhor.id, LP)
            end
        end
    end)
end)

TabServ:Separador()
TabServ:Secao("Reconexão Automática")

local ToggleReconectar = TabServ:Toggle("🔄  Reconectar após Desconexão", true, function(v)
    ROE.Config.ReconectarAuto = v
end)

-- Monitora desconexão
Players.LocalPlayer.OnTeleport:Connect(function(state)
    if state == Enum.TeleportState.Failed and ROE.Config.ReconectarAuto then
        task.wait(3)
        TeleportService:Teleport(game.PlaceId, LP)
    end
end)

TabServ:Separador()

-- Atualização de stats do servidor
local pingAcc  = 0
local fpsAcc   = 0
local connServ = RunService.Heartbeat:Connect(function(dt)
    pingAcc = pingAcc + dt
    fpsAcc  = fpsAcc  + dt

    if pingAcc >= 2 then
        pingAcc = 0
        InfoJogadores:Atualizar(tostring(#Players:GetPlayers()))
        local ping = Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
        InfoPing:Atualizar(math.floor(ping or 0) .. " ms")
    end

    if fpsAcc >= 0.5 then
        fpsAcc = 0
        local fps = math.floor(1 / dt)
        InfoFPS:Atualizar(tostring(fps) .. " fps")
    end
end)
table.insert(ROE.Conexoes, connServ)

print("[ROE] Aba Servidor carregada.")
