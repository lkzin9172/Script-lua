-- ============================================================
--  ROE Script — voo.lua
--  Sistema de voo controlado para deslocamento até ovos
-- ============================================================

local ROE        = getgenv().ROE
local Win        = ROE.UI.Win
local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer

local TabVoo = Win:AdicionarAba("Movimentação", "🚀")

TabVoo:Secao("Voo Automático Controlado")

local ToggleVoo = TabVoo:Toggle("✈️  Ativar Voo Controlado", false, function(v)
    ROE.Estado.VooAtivo = v
    ROE.Estado.StatusVoo = v and "Ativo" or "Desativado"
    local char = LP.Character
    if char then
        local HRP = char:FindFirstChild("HumanoidRootPart")
        local Hum = char:FindFirstChild("Humanoid")
        if HRP and Hum then
            if v then
                Hum.PlatformStand = false
            end
        end
    end
end)

TabVoo:Separador()
TabVoo:Secao("Configurações de Velocidade")

local SliderVelIda = TabVoo:Slider("Velocidade de Ida", 10, 100, ROE.Config.VelocidadeIda, function(v)
    ROE.Config.VelocidadeIda = v
    ROE.Estado.VelocidadeAtual = v
end)

local SliderVelRetorno = TabVoo:Slider("Velocidade de Retorno", 10, 80, ROE.Config.VelocidadeRetorno, function(v)
    ROE.Config.VelocidadeRetorno = v
end)

local SliderAltVoo = TabVoo:Slider("Altura do Voo (studs)", 5, 50, ROE.Config.AlturaVoo, function(v)
    ROE.Config.AlturaVoo = v
end)

local SliderDistApro = TabVoo:Slider("Distância de Aproximação", 2, 15, ROE.Config.DistanciaRoubo, function(v)
    ROE.Config.DistanciaRoubo = v
end)

TabVoo:Separador()
TabVoo:Secao("Configurações de Movimento")

local SliderVelMax = TabVoo:Slider("Velocidade Máxima", 20, 200, 100, function(v)
    ROE.Config.VelocidadeMaxima = v
end)

TabVoo:Botao("↩  Restaurar Velocidade Padrão", function()
    SliderVelIda:Setar(35)
    SliderVelRetorno:Setar(25)
    SliderAltVoo:Setar(15)
    SliderDistApro:Setar(5)
    Win:Notificacao("Velocidade", "Configurações restauradas para o padrão.", "info")
end)

TabVoo:Separador()
TabVoo:Secao("Movimentação Manual")

TabVoo:Slider("Velocidade do Personagem", 16, 150, 16, function(v)
    local char = LP.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.WalkSpeed = v
    end
end)

TabVoo:Slider("Altura do Pulo", 50, 500, 50, function(v)
    local char = LP.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.JumpPower = v
    end
end)

TabVoo:Separador()
TabVoo:Secao("Ações")

TabVoo:Botao("🏠  Retornar à Base Agora", function()
    if ROE.PosicaoBase then
        getgenv().ROE.VoarPara(ROE.PosicaoBase)
    else
        Win:Notificacao("Base", "Base ainda não registrada. Aguarde o primeiro retorno.", "aviso")
    end
end)

TabVoo:Botao("🔄  Recuperar Personagem Preso", function()
    local char = LP.Character
    if char then
        local HRP = char:FindFirstChild("HumanoidRootPart")
        local Hum = char:FindFirstChild("Humanoid")
        if HRP and Hum then
            Hum.PlatformStand = false
            HRP.Velocity = Vector3.new(0, 30, 0)
            task.delay(0.3, function()
                HRP.Velocity = Vector3.new(0, 0, 0)
            end)
        end
    end
    Win:Notificacao("Recuperação", "Personagem liberado.", "sucesso")
end)

TabVoo:Botao("📍  Registrar Posição da Base Agora", function()
    local char = LP.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        ROE.PosicaoBase = char.HumanoidRootPart.Position
        Win:Notificacao("Base Registrada", "Posição salva: " ..
            math.floor(ROE.PosicaoBase.X) .. ", " ..
            math.floor(ROE.PosicaoBase.Y) .. ", " ..
            math.floor(ROE.PosicaoBase.Z), "sucesso")
    end
end)

-- ─── Lógica de voo ───────────────────────────────────────────

-- Registra posição da base na primeira execução
task.spawn(function()
    task.wait(2)
    local char = LP.Character or LP.CharacterAdded:Wait()
    local HRP  = char:WaitForChild("HumanoidRootPart")
    if not ROE.PosicaoBase then
        ROE.PosicaoBase = HRP.Position
        print("[ROE] Posição base registrada automaticamente.")
    end
end)

-- Função de voo até destino (usada pelo ciclo_automatico)
function getgenv().ROE.VoarPara(destino, velocidade, onChegada)
    velocidade = velocidade or ROE.Config.VelocidadeIda
    local char = LP.Character
    if not char then return end

    local HRP = char:FindFirstChild("HumanoidRootPart")
    local Hum = char:FindFirstChild("Humanoid")
    if not HRP or not Hum then return end

    -- Alvo com altura ajustada
    local alvo = Vector3.new(destino.X, destino.Y + ROE.Config.AlturaVoo, destino.Z)

    -- Desativa gravidade durante voo
    HRP.Anchored = false
    Hum.PlatformStand = false

    local distAnterior = nil
    local tempoSemProgresso = 0
    local conn

    conn = RunService.Heartbeat:Connect(function(dt)
        if not ROE.Estado.VooAtivo and not ROE.Estado.CicloAtivo then
            if conn then conn:Disconnect() end
            return
        end

        char = LP.Character
        if not char then
            if conn then conn:Disconnect() end
            return
        end

        HRP = char:FindFirstChild("HumanoidRootPart")
        Hum = char:FindFirstChild("Humanoid")
        if not HRP or not Hum then
            if conn then conn:Disconnect() end
            return
        end

        local posAtual   = HRP.Position
        local alvoBaixo  = Vector3.new(destino.X, destino.Y + 2, destino.Z)
        local dist       = (posAtual - alvoBaixo).Magnitude

        -- Chegou?
        if dist <= ROE.Config.DistanciaRoubo + 1 then
            if conn then conn:Disconnect() end
            Hum.PlatformStand = false
            if onChegada then task.spawn(onChegada) end
            return
        end

        -- Detectar preso
        if distAnterior then
            if math.abs(distAnterior - dist) < 0.2 then
                tempoSemProgresso = tempoSemProgresso + dt
                if tempoSemProgresso > 3 then
                    -- Tenta escapar
                    HRP.CFrame = HRP.CFrame + Vector3.new(0, 5, 0)
                    tempoSemProgresso = 0
                end
            else
                tempoSemProgresso = 0
            end
        end
        distAnterior = dist

        -- Movimento suave em direção ao alvo
        local dir = (alvo - posAtual)
        if dir.Magnitude > 0.1 then
            dir = dir.Unit
        end
        local vel = math.min(velocidade, ROE.Config.VelocidadeMaxima or 100)
        HRP.CFrame = HRP.CFrame:Lerp(
            CFrame.new(posAtual + dir * vel * dt),
            math.min(1, vel * dt * 0.8)
        )

        -- Mantém altura
        local alturaAlvo = destino.Y + ROE.Config.AlturaVoo
        if posAtual.Y < alturaAlvo - 2 then
            HRP.CFrame = HRP.CFrame * CFrame.new(0, vel * dt * 0.5, 0)
        end
    end)

    table.insert(ROE.Conexoes, conn)
end

-- Função de retorno à base
function getgenv().ROE.RetornarBase(onChegada)
    if ROE.PosicaoBase then
        ROE.Estado.StatusRetorno = "Retornando..."
        ROE.Estado.EtapaAtual    = "Retornando à base"
        getgenv().ROE.VoarPara(ROE.PosicaoBase, ROE.Config.VelocidadeRetorno, function()
            ROE.Estado.StatusRetorno = "Concluído"
            ROE.Estado.EtapaAtual    = "Base alcançada"
            if onChegada then task.spawn(onChegada) end
        end)
    else
        if onChegada then task.spawn(onChegada) end
    end
end

print("[ROE] Aba Movimentação e sistema de voo carregados.")
