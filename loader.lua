-- ============================================================
--  ROE Script — Roube Um Ovo Premium
--  Loader Principal
--  Execute este arquivo no Delta
--  Substitua SEU_USUARIO e SEU_REPOSITORIO antes de usar
-- ============================================================

local GITHUB_RAW = "https://raw.githubusercontent.com/SEU_USUARIO/SEU_REPOSITORIO/main/"

-- Estado global compartilhado entre módulos
getgenv().ROE = {
    Versao        = "1.0.0",
    Autenticado   = false,
    ChaveCorreta  = "RYANLINDINHA67",
    GithubRaw     = GITHUB_RAW,
    Conexoes      = {},   -- RunService connections para limpar
    Config        = {
        VelocidadeIda      = 35,
        VelocidadeRetorno  = 25,
        AlturaVoo          = 15,
        DistanciaRoubo     = 5,
        ESPDistanciaMax    = 500,
        ESPTamanhoTexto    = 14,
        Transparencia      = 0,
        SomNotificacao     = true,
    },
    Estado        = {
        BuscaAtiva         = false,
        VooAtivo           = false,
        CicloAtivo         = false,
        EtapaAtual         = "Aguardando",
        OvosPegos          = 0,
        UltimoOvo          = "Nenhum",
        RaridadesSelecionadas = {},
        MutacoesSelecionadas  = {},
        TamanhoMinimo      = 0,
        PesoMinimo         = 0,
        VelocidadeAtual    = 35,
        StatusVoo          = "Desativado",
        StatusRetorno      = "Aguardando",
        ESPAtivo           = false,
    },
    Remotes       = {},   -- RemoteEvents detectados
    Ovos          = {},   -- Ovos no workspace
    Pets          = {},   -- Pets do jogador
    UI            = {},   -- Referências de UI
}

-- Raridades conhecidas do jogo (ordem crescente de valor)
getgenv().ROE.Raridades = {
    "Comum", "Incomum", "Raro", "Épico", "Lendário",
    "Mítico", "Cósmico", "Eterno", "Divino", "Secreto"
}

-- Cores por raridade para ESP
getgenv().ROE.CoresRaridade = {
    ["Comum"]    = Color3.fromRGB(180, 180, 180),
    ["Incomum"]  = Color3.fromRGB(80,  200, 80),
    ["Raro"]     = Color3.fromRGB(50,  100, 255),
    ["Épico"]    = Color3.fromRGB(160, 50,  255),
    ["Lendário"] = Color3.fromRGB(255, 180, 0),
    ["Mítico"]   = Color3.fromRGB(255, 80,  0),
    ["Cósmico"]  = Color3.fromRGB(0,   220, 255),
    ["Eterno"]   = Color3.fromRGB(255, 20,  100),
    ["Divino"]   = Color3.fromRGB(255, 255, 100),
    ["Secreto"]  = Color3.fromRGB(255, 0,   180),
}

local function Log(msg, tipo)
    local prefix = {
        info  = "[ROE INFO]",
        erro  = "[ROE ERRO]",
        ok    = "[ROE OK]  ",
        warn  = "[ROE AVISO]",
    }
    print((prefix[tipo] or "[ROE]") .. " " .. tostring(msg))
end

local function Carregar(arquivo)
    local url = GITHUB_RAW .. arquivo .. ".lua"
    local ok, resultado = pcall(function()
        return loadstring(game:HttpGet(url, true))()
    end)
    if ok then
        Log("Carregado: " .. arquivo, "ok")
    else
        Log("Falha ao carregar " .. arquivo .. " — " .. tostring(resultado), "erro")
    end
end

Log("ROE Script v" .. getgenv().ROE.Versao .. " iniciando...", "info")

-- Detecta RemoteEvents automaticamente
task.spawn(function()
    local RS = game:GetService("ReplicatedStorage")
    local function VerificarRemote(obj)
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
            local nome = obj.Name:lower()
            if nome:find("steal") or nome:find("roubar") or nome:find("egg") or nome:find("ovo") then
                getgenv().ROE.Remotes[obj.Name] = obj
                Log("Remote detectado: " .. obj.Name, "ok")
            end
            if nome:find("hatch") or nome:find("chocar") then
                getgenv().ROE.Remotes[obj.Name] = obj
            end
            if nome:find("sell") or nome:find("vend") then
                getgenv().ROE.Remotes[obj.Name] = obj
            end
            if nome:find("upgrade") or nome:find("melhor") then
                getgenv().ROE.Remotes[obj.Name] = obj
            end
        end
    end
    local function EscanearPasta(pasta)
        for _, obj in ipairs(pasta:GetDescendants()) do
            VerificarRemote(obj)
        end
        pasta.DescendantAdded:Connect(VerificarRemote)
    end
    EscanearPasta(RS)
    if game.Workspace:FindFirstChild("Remotes") then
        EscanearPasta(game.Workspace.Remotes)
    end
end)

-- Carrega interface primeiro, depois login
-- Login carrega o restante após autenticação
Carregar("interface")
Carregar("login")
