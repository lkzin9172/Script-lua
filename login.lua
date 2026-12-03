-- ============================================================
--  ROE Script — login.lua
--  Tela de login com verificação de chave
-- ============================================================

local Players      = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local LP           = Players.LocalPlayer
local PlayerGui    = LP:WaitForChild("PlayerGui")

local ROE = getgenv().ROE
local GITHUB_RAW = ROE.GithubRaw

local function Tw(obj, props, t)
    TweenService:Create(obj, TweenInfo.new(t or 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local function Inst(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props or {}) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end

local function Corner(r, p)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = p
end

-- Remover login anterior
local ant = PlayerGui:FindFirstChild("ROE_Login")
if ant then ant:Destroy() end

local GUI = Inst("ScreenGui", {
    Name           = "ROE_Login",
    ResetOnSpawn   = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder   = 1000,
    IgnoreGuiInset = true,
}, PlayerGui)

-- Fundo escuro
local Fundo = Inst("Frame", {
    Size             = UDim2.new(1, 0, 1, 0),
    BackgroundColor3 = Color3.fromRGB(5, 5, 12),
    BorderSizePixel  = 0,
    ZIndex           = 1,
}, GUI)

-- Partículas de fundo (efeito visual simples)
for i = 1, 20 do
    local dot = Inst("Frame", {
        Size             = UDim2.new(0, math.random(2,5), 0, math.random(2,5)),
        Position         = UDim2.new(math.random()/1, 0, math.random()/1, 0),
        BackgroundColor3 = Color3.fromRGB(0, math.random(100,200), 255),
        BackgroundTransparency = math.random(50,85)/100,
        BorderSizePixel  = 0,
        ZIndex           = 2,
    }, Fundo)
    Corner(10, dot)
end

-- Painel central
local Painel = Inst("Frame", {
    Size             = UDim2.new(0, 340, 0, 400),
    Position         = UDim2.new(0.5, -170, 0.5, -200),
    BackgroundColor3 = Color3.fromRGB(14, 14, 24),
    BorderSizePixel  = 0,
    ZIndex           = 3,
}, GUI)
Corner(14, Painel)

local UIStroke = Instance.new("UIStroke")
UIStroke.Color     = Color3.fromRGB(0, 180, 255)
UIStroke.Thickness = 1.5
UIStroke.Parent    = Painel

-- Efeito glow no painel
Inst("ImageLabel", {
    Size                = UDim2.new(1, 40, 1, 40),
    Position            = UDim2.new(0, -20, 0, -20),
    BackgroundTransparency = 1,
    Image               = "rbxassetid://6014261993",
    ImageColor3         = Color3.fromRGB(0, 100, 255),
    ImageTransparency   = 0.85,
    ScaleType           = Enum.ScaleType.Slice,
    SliceCenter         = Rect.new(49, 49, 450, 450),
    ZIndex              = 2,
}, Painel)

-- Logo / emoji
Inst("TextLabel", {
    Size                = UDim2.new(1, 0, 0, 80),
    Position            = UDim2.new(0, 0, 0, 20),
    BackgroundTransparency = 1,
    Text                = "🥚",
    TextSize            = 55,
    Font                = Enum.Font.GothamBold,
    ZIndex              = 4,
}, Painel)

-- Título
Inst("TextLabel", {
    Size                = UDim2.new(1, 0, 0, 30),
    Position            = UDim2.new(0, 0, 0, 100),
    BackgroundTransparency = 1,
    Text                = "ROE Script Premium",
    TextColor3          = Color3.fromRGB(220, 220, 240),
    TextSize            = 20,
    Font                = Enum.Font.GothamBold,
    ZIndex              = 4,
}, Painel)

-- Subtítulo
Inst("TextLabel", {
    Size                = UDim2.new(1, 0, 0, 22),
    Position            = UDim2.new(0, 0, 0, 132),
    BackgroundTransparency = 1,
    Text                = "Roube Um Ovo · Delta Android",
    TextColor3          = Color3.fromRGB(100, 100, 130),
    TextSize            = 13,
    Font                = Enum.Font.Gotham,
    ZIndex              = 4,
}, Painel)

-- Linha
Inst("Frame", {
    Size             = UDim2.new(0.6, 0, 0, 1),
    Position         = UDim2.new(0.2, 0, 0, 165),
    BackgroundColor3 = Color3.fromRGB(40, 40, 60),
    BorderSizePixel  = 0,
    ZIndex           = 4,
}, Painel)

-- Label campo
Inst("TextLabel", {
    Size                = UDim2.new(1, -40, 0, 18),
    Position            = UDim2.new(0, 20, 0, 180),
    BackgroundTransparency = 1,
    Text                = "🔑  Insira sua chave de acesso",
    TextColor3          = Color3.fromRGB(0, 180, 255),
    TextSize            = 12,
    Font                = Enum.Font.GothamBold,
    TextXAlignment      = Enum.TextXAlignment.Left,
    ZIndex              = 4,
}, Painel)

-- Campo de texto
local Campo = Inst("Frame", {
    Size             = UDim2.new(1, -40, 0, 42),
    Position         = UDim2.new(0, 20, 0, 200),
    BackgroundColor3 = Color3.fromRGB(22, 22, 36),
    BorderSizePixel  = 0,
    ZIndex           = 4,
}, Painel)
Corner(8, Campo)
local CampoStroke = Instance.new("UIStroke")
CampoStroke.Color     = Color3.fromRGB(50, 50, 75)
CampoStroke.Thickness = 1
CampoStroke.Parent    = Campo

local TextBox = Inst("TextBox", {
    Size                = UDim2.new(1, -16, 1, 0),
    Position            = UDim2.new(0, 8, 0, 0),
    BackgroundTransparency = 1,
    Text                = "",
    PlaceholderText     = "Digite a chave...",
    TextColor3          = Color3.fromRGB(220, 220, 240),
    PlaceholderColor3   = Color3.fromRGB(80, 80, 110),
    TextSize            = 14,
    Font                = Enum.Font.GothamBold,
    TextXAlignment      = Enum.TextXAlignment.Center,
    ClearTextOnFocus    = false,
    ZIndex              = 5,
}, Campo)

TextBox.Focused:Connect(function()
    Tw(CampoStroke, {Color = Color3.fromRGB(0, 180, 255)})
end)
TextBox.FocusLost:Connect(function()
    Tw(CampoStroke, {Color = Color3.fromRGB(50, 50, 75)})
end)

-- Label de erro/sucesso
local MsgLabel = Inst("TextLabel", {
    Size                = UDim2.new(1, -40, 0, 20),
    Position            = UDim2.new(0, 20, 0, 248),
    BackgroundTransparency = 1,
    Text                = "",
    TextColor3          = Color3.fromRGB(220, 55, 55),
    TextSize            = 12,
    Font                = Enum.Font.Gotham,
    TextXAlignment      = Enum.TextXAlignment.Center,
    ZIndex              = 4,
}, Painel)

-- Botão entrar
local BtnEntrar = Inst("TextButton", {
    Size             = UDim2.new(1, -40, 0, 44),
    Position         = UDim2.new(0, 20, 0, 278),
    BackgroundColor3 = Color3.fromRGB(0, 150, 220),
    Text             = "ENTRAR",
    TextColor3       = Color3.new(1, 1, 1),
    TextSize         = 15,
    Font             = Enum.Font.GothamBold,
    BorderSizePixel  = 0,
    ZIndex           = 4,
}, Painel)
Corner(8, BtnEntrar)

-- Rodapé
Inst("TextLabel", {
    Size                = UDim2.new(1, 0, 0, 20),
    Position            = UDim2.new(0, 0, 0, 368),
    BackgroundTransparency = 1,
    Text                = "ROE Script · Apenas para fins educacionais",
    TextColor3          = Color3.fromRGB(55, 55, 75),
    TextSize            = 10,
    Font                = Enum.Font.Gotham,
    ZIndex              = 4,
}, Painel)

-- Animação de entrada
Painel.Position = UDim2.new(0.5, -170, 0.5, -150)
Painel.BackgroundTransparency = 1
Tw(Painel, {
    Position             = UDim2.new(0.5, -170, 0.5, -200),
    BackgroundTransparency = 0,
}, 0.5)

-- Lógica de login
local function CarregarModulos()
    local function Carregar(arquivo)
        local ok, res = pcall(function()
            return loadstring(game:HttpGet(GITHUB_RAW .. arquivo .. ".lua", true))()
        end)
        if not ok then
            warn("[ROE] Falha: " .. arquivo .. " — " .. tostring(res))
        end
    end
    -- Carrega todos os módulos em sequência
    Carregar("principal")
    Carregar("buscar_ovos")
    Carregar("raridades")
    Carregar("voo")
    Carregar("ciclo_automatico")
    Carregar("mutacoes")
    Carregar("ovos")
    Carregar("pets")
    Carregar("vendas")
    Carregar("esp")
    Carregar("melhorias")
    Carregar("servidor")
    Carregar("configuracoes")
end

local function VerificarChave()
    local chave = TextBox.Text:gsub("%s", ""):upper()
    if chave == ROE.ChaveCorreta then
        ROE.Autenticado = true
        MsgLabel.TextColor3 = Color3.fromRGB(0, 210, 110)
        MsgLabel.Text = "✓  Acesso liberado!"
        Tw(BtnEntrar, {BackgroundColor3 = Color3.fromRGB(0, 180, 100)})
        task.delay(0.8, function()
            Tw(Painel, {BackgroundTransparency = 1, Position = UDim2.new(0.5,-170,0.5,-220)}, 0.4)
            task.delay(0.5, function()
                GUI:Destroy()
                CarregarModulos()
            end)
        end)
    else
        MsgLabel.TextColor3 = Color3.fromRGB(220, 55, 55)
        MsgLabel.Text = "✕  Chave inválida. Tente novamente."
        Tw(BtnEntrar, {BackgroundColor3 = Color3.fromRGB(180, 40, 40)})
        task.delay(0.3, function() Tw(BtnEntrar, {BackgroundColor3 = Color3.fromRGB(0, 150, 220)}) end)
        -- Shake no campo
        for i = 1, 4 do
            task.delay(i * 0.07, function()
                Tw(Campo, {Position = UDim2.new(0, 20 + (i%2 == 0 and 6 or -6), 0, 200)}, 0.06)
            end)
        end
        task.delay(0.35, function()
            Tw(Campo, {Position = UDim2.new(0, 20, 0, 200)}, 0.1)
        end)
    end
end

BtnEntrar.MouseButton1Click:Connect(VerificarChave)
TextBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then VerificarChave() end
end)

print("[ROE] Tela de login ativa.")
