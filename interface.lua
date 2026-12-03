-- ============================================================
--  ROE Script — interface.lua
--  Biblioteca de UI: tema escuro neon, mobile-friendly
-- ============================================================

local Players        = game:GetService("Players")
local TweenService   = game:GetService("TweenService")
local UIS            = game:GetService("UserInputService")
local RunService     = game:GetService("RunService")

local LP             = Players.LocalPlayer
local PlayerGui      = LP:WaitForChild("PlayerGui")

-- Paleta
local C = {
    BG0      = Color3.fromRGB(10,  10,  18),
    BG1      = Color3.fromRGB(16,  16,  28),
    BG2      = Color3.fromRGB(24,  24,  40),
    BG3      = Color3.fromRGB(32,  32,  52),
    Neon     = Color3.fromRGB(0,   180, 255),
    NeonAlt  = Color3.fromRGB(130, 0,   255),
    TxtPri   = Color3.fromRGB(220, 220, 240),
    TxtSec   = Color3.fromRGB(130, 130, 155),
    Verde    = Color3.fromRGB(0,   210, 110),
    Vermelho = Color3.fromRGB(220, 55,  55),
    Amarelo  = Color3.fromRGB(220, 185, 0),
    Sep      = Color3.fromRGB(38,  38,  58),
    BtnOn    = Color3.fromRGB(0,   160, 230),
    BtnOff   = Color3.fromRGB(38,  38,  62),
}

local function Tw(obj, props, t)
    TweenService:Create(obj, TweenInfo.new(t or 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local function Inst(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props or {}) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end

local function Corner(r, parent)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 6)
    c.Parent = parent
    return c
end

local function Stroke(color, thick, parent)
    local s = Instance.new("UIStroke")
    s.Color = color or C.Neon
    s.Thickness = thick or 1
    s.Parent = parent
    return s
end

local function Pad(t, l, r, b, parent)
    local p = Instance.new("UIPadding")
    p.PaddingTop    = UDim.new(0, t or 0)
    p.PaddingLeft   = UDim.new(0, l or 0)
    p.PaddingRight  = UDim.new(0, r or 0)
    p.PaddingBottom = UDim.new(0, b or 0)
    p.Parent = parent
    return p
end

local function List(spacing, parent)
    local l = Instance.new("UIListLayout")
    l.SortOrder = Enum.SortOrder.LayoutOrder
    l.Padding    = UDim.new(0, spacing or 5)
    l.Parent     = parent
    return l
end

-- ─── Biblioteca pública ────────────────────────────────────
local Lib = {}
getgenv().ROE.UI.Lib = Lib

function Lib.NovaJanela(titulo)
    -- Remove anterior
    local ant = PlayerGui:FindFirstChild("ROE_Main")
    if ant then ant:Destroy() end

    local GUI = Inst("ScreenGui", {
        Name            = "ROE_Main",
        ResetOnSpawn    = false,
        ZIndexBehavior  = Enum.ZIndexBehavior.Sibling,
        DisplayOrder    = 999,
        IgnoreGuiInset  = true,
    }, PlayerGui)

    -- Janela
    local W = Inst("Frame", {
        Name                = "Janela",
        Size                = UDim2.new(0, 420, 0, 590),
        Position            = UDim2.new(0.5, -210, 0.5, -295),
        BackgroundColor3    = C.BG0,
        BorderSizePixel     = 0,
        ClipsDescendants    = true,
    }, GUI)
    Corner(10, W)
    Stroke(C.Neon, 1.5, W)

    -- Sombra
    local Shadow = Inst("ImageLabel", {
        Size                = UDim2.new(1, 30, 1, 30),
        Position            = UDim2.new(0, -15, 0, -15),
        BackgroundTransparency = 1,
        Image               = "rbxassetid://6014261993",
        ImageColor3         = Color3.new(0, 0, 0),
        ImageTransparency   = 0.5,
        ScaleType           = Enum.ScaleType.Slice,
        SliceCenter         = Rect.new(49, 49, 450, 450),
        ZIndex              = 0,
    }, W)

    -- Header
    local Header = Inst("Frame", {
        Name             = "Header",
        Size             = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = C.BG1,
        BorderSizePixel  = 0,
        ZIndex           = 2,
    }, W)
    Corner(10, Header)

    -- Linha gradiente no header
    local GradLine = Inst("Frame", {
        Size             = UDim2.new(1, 0, 0, 2),
        Position         = UDim2.new(0, 0, 1, -2),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel  = 0,
        ZIndex           = 3,
    }, Header)
    local Grad = Instance.new("UIGradient")
    Grad.Color    = ColorSequence.new({
        ColorSequenceKeypoint.new(0,   C.Neon),
        ColorSequenceKeypoint.new(0.5, C.NeonAlt),
        ColorSequenceKeypoint.new(1,   C.Neon),
    })
    Grad.Rotation = 0
    Grad.Parent   = GradLine

    -- Título
    Inst("TextLabel", {
        Size                = UDim2.new(1, -100, 1, 0),
        Position            = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1,
        Text                = "🥚  " .. (titulo or "ROE Script Premium"),
        TextColor3          = C.TxtPri,
        TextSize            = 15,
        Font                = Enum.Font.GothamBold,
        TextXAlignment      = Enum.TextXAlignment.Left,
        ZIndex              = 3,
    }, Header)

    -- Versão badge
    local VBadge = Inst("TextLabel", {
        Size                = UDim2.new(0, 44, 0, 18),
        Position            = UDim2.new(0, 220, 0.5, -9),
        BackgroundColor3    = C.Neon,
        BackgroundTransparency = 0.75,
        Text                = "v1.0",
        TextColor3          = C.Neon,
        TextSize            = 11,
        Font                = Enum.Font.GothamBold,
        BorderSizePixel     = 0,
        ZIndex              = 3,
    }, Header)
    Corner(4, VBadge)

    -- Botão minimizar
    local BMin = Inst("TextButton", {
        Size                = UDim2.new(0, 28, 0, 28),
        Position            = UDim2.new(1, -64, 0.5, -14),
        BackgroundColor3    = C.BG3,
        Text                = "−",
        TextColor3          = C.TxtPri,
        TextSize            = 20,
        Font                = Enum.Font.GothamBold,
        BorderSizePixel     = 0,
        ZIndex              = 4,
    }, Header)
    Corner(6, BMin)

    -- Botão fechar
    local BClose = Inst("TextButton", {
        Size                = UDim2.new(0, 28, 0, 28),
        Position            = UDim2.new(1, -32, 0.5, -14),
        BackgroundColor3    = C.Vermelho,
        BackgroundTransparency = 0.3,
        Text                = "✕",
        TextColor3          = Color3.new(1, 1, 1),
        TextSize            = 14,
        Font                = Enum.Font.GothamBold,
        BorderSizePixel     = 0,
        ZIndex              = 4,
    }, Header)
    Corner(6, BClose)

    -- Área de conteúdo
    local Content = Inst("Frame", {
        Name             = "Content",
        Size             = UDim2.new(1, 0, 1, -44),
        Position         = UDim2.new(0, 0, 0, 44),
        BackgroundTransparency = 1,
        BorderSizePixel  = 0,
    }, W)

    -- Menu lateral
    local SideMenu = Inst("Frame", {
        Name             = "SideMenu",
        Size             = UDim2.new(0, 115, 1, 0),
        BackgroundColor3 = C.BG1,
        BorderSizePixel  = 0,
    }, Content)

    local SideScroll = Inst("ScrollingFrame", {
        Size                 = UDim2.new(1, 0, 1, -8),
        Position             = UDim2.new(0, 0, 0, 4),
        BackgroundTransparency = 1,
        BorderSizePixel      = 0,
        ScrollBarThickness   = 2,
        ScrollBarImageColor3 = C.Neon,
        CanvasSize           = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize  = Enum.AutomaticSize.Y,
    }, SideMenu)
    List(3, SideScroll)
    Pad(4, 4, 4, 4, SideScroll)

    -- Área de tabs
    local TabArea = Inst("Frame", {
        Name             = "TabArea",
        Size             = UDim2.new(1, -115, 1, 0),
        Position         = UDim2.new(0, 115, 0, 0),
        BackgroundColor3 = C.BG0,
        BorderSizePixel  = 0,
        ClipsDescendants = true,
    }, Content)

    -- Separador
    Inst("Frame", {
        Size             = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = C.Sep,
        BorderSizePixel  = 0,
    }, Content)

    -- Arrastar
    local dragging, dragStart, startPos = false, nil, nil
    Header.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch or
           inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging  = true
            dragStart = inp.Position
            startPos  = W.Position
        end
    end)
    UIS.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.Touch or
                         inp.UserInputType == Enum.UserInputType.MouseMovement) then
            local d = inp.Position - dragStart
            W.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
                                   startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch or
           inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    -- Minimizar
    local minimized = false
    BMin.MouseButton1Click:Connect(function()
        minimized = not minimized
        Tw(W, {Size = minimized and UDim2.new(0,420,0,44) or UDim2.new(0,420,0,590)}, 0.3)
        BMin.Text = minimized and "+" or "−"
    end)
    BClose.MouseButton1Click:Connect(function() GUI:Destroy() end)

    -- Tabs
    local tabs        = {}
    local activeTab   = nil
    local tabOrder    = 0

    local Win = {}

    function Win:AdicionarAba(nome, emoji)
        tabOrder = tabOrder + 1
        local idx = tabOrder

        -- Botão lateral
        local SideBtn = Inst("TextButton", {
            Name             = "SideBtn_" .. idx,
            Size             = UDim2.new(1, 0, 0, 38),
            BackgroundColor3 = C.BG3,
            BackgroundTransparency = 0.6,
            Text             = (emoji and emoji .. " " or "") .. nome,
            TextColor3       = C.TxtSec,
            TextSize         = 11,
            Font             = Enum.Font.Gotham,
            TextWrapped      = true,
            LayoutOrder      = idx,
            BorderSizePixel  = 0,
        }, SideScroll)
        Corner(6, SideBtn)

        -- Frame da aba
        local TabFrame = Inst("ScrollingFrame", {
            Name                 = "Tab_" .. idx,
            Size                 = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel      = 0,
            ScrollBarThickness   = 2,
            ScrollBarImageColor3 = C.Neon,
            CanvasSize           = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize  = Enum.AutomaticSize.Y,
            Visible              = false,
        }, TabArea)
        List(6, TabFrame)
        Pad(10, 10, 10, 10, TabFrame)

        local Tab = {Frame = TabFrame, SideBtn = SideBtn}

        -- Ativar aba
        local function Ativar()
            if activeTab then
                activeTab.Frame.Visible = false
                Tw(activeTab.SideBtn, {BackgroundColor3 = C.BG3, TextColor3 = C.TxtSec})
                activeTab.SideBtn.BackgroundTransparency = 0.6
                activeTab.SideBtn.Font = Enum.Font.Gotham
            end
            activeTab = Tab
            TabFrame.Visible = true
            Tw(SideBtn, {BackgroundColor3 = C.Neon, TextColor3 = Color3.new(1,1,1)})
            SideBtn.BackgroundTransparency = 0.1
            SideBtn.Font = Enum.Font.GothamBold
        end

        SideBtn.MouseButton1Click:Connect(Ativar)
        if tabOrder == 1 then task.defer(Ativar) end

        -- ── Elementos da aba ──────────────────────────────

        function Tab:Secao(nome)
            local F = Inst("Frame", {
                Size             = UDim2.new(1, 0, 0, 24),
                BackgroundTransparency = 1,
                LayoutOrder      = #TabFrame:GetChildren(),
            }, TabFrame)
            Inst("TextLabel", {
                Size             = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                Text             = nome:upper(),
                TextColor3       = C.Neon,
                TextSize         = 11,
                Font             = Enum.Font.GothamBold,
                TextXAlignment   = Enum.TextXAlignment.Left,
            }, F)
            local Line = Inst("Frame", {
                Size             = UDim2.new(1, 0, 0, 1),
                Position         = UDim2.new(0, 0, 1, -1),
                BackgroundColor3 = C.Sep,
                BorderSizePixel  = 0,
            }, F)
        end

        function Tab:Toggle(nome, padrao, callback)
            padrao = padrao or false
            local estado = padrao
            local F = Inst("Frame", {
                Size             = UDim2.new(1, 0, 0, 38),
                BackgroundColor3 = C.BG2,
                BorderSizePixel  = 0,
                LayoutOrder      = #TabFrame:GetChildren(),
            }, TabFrame)
            Corner(7, F)

            Inst("TextLabel", {
                Size             = UDim2.new(1, -58, 1, 0),
                Position         = UDim2.new(0, 10, 0, 0),
                BackgroundTransparency = 1,
                Text             = nome,
                TextColor3       = C.TxtPri,
                TextSize         = 13,
                Font             = Enum.Font.Gotham,
                TextXAlignment   = Enum.TextXAlignment.Left,
            }, F)

            -- Switch visual
            local Switch = Inst("Frame", {
                Size             = UDim2.new(0, 44, 0, 24),
                Position         = UDim2.new(1, -52, 0.5, -12),
                BackgroundColor3 = estado and C.BtnOn or C.BtnOff,
                BorderSizePixel  = 0,
            }, F)
            Corner(12, Switch)

            local Knob = Inst("Frame", {
                Size             = UDim2.new(0, 18, 0, 18),
                Position         = estado and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel  = 0,
            }, Switch)
            Corner(9, Knob)

            local function Atualizar()
                Tw(Switch, {BackgroundColor3 = estado and C.BtnOn or C.BtnOff})
                Tw(Knob, {Position = estado and UDim2.new(1,-21,0.5,-9) or UDim2.new(0,3,0.5,-9)})
            end

            local Btn = Inst("TextButton", {
                Size             = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                Text             = "",
            }, F)
            Btn.MouseButton1Click:Connect(function()
                estado = not estado
                Atualizar()
                pcall(callback, estado)
            end)

            local T = {Valor = estado}
            function T:Setar(v)
                estado = v
                T.Valor = v
                Atualizar()
                pcall(callback, v)
            end
            return T
        end

        function Tab:Botao(nome, callback, cor)
            local F = Inst("TextButton", {
                Size             = UDim2.new(1, 0, 0, 36),
                BackgroundColor3 = cor or C.BG3,
                Text             = nome,
                TextColor3       = C.TxtPri,
                TextSize         = 13,
                Font             = Enum.Font.GothamBold,
                BorderSizePixel  = 0,
                LayoutOrder      = #TabFrame:GetChildren(),
            }, TabFrame)
            Corner(7, F)
            Stroke(cor and cor or C.Sep, 1, F)

            F.MouseButton1Click:Connect(function()
                Tw(F, {BackgroundColor3 = C.Neon}, 0.1)
                task.delay(0.15, function() Tw(F, {BackgroundColor3 = cor or C.BG3}, 0.15) end)
                pcall(callback)
            end)
            return F
        end

        function Tab:Slider(nome, min, max, padrao, callback)
            padrao = padrao or min
            local valor = padrao
            local F = Inst("Frame", {
                Size             = UDim2.new(1, 0, 0, 56),
                BackgroundColor3 = C.BG2,
                BorderSizePixel  = 0,
                LayoutOrder      = #TabFrame:GetChildren(),
            }, TabFrame)
            Corner(7, F)

            local NomeLabel = Inst("TextLabel", {
                Size             = UDim2.new(1, -50, 0, 22),
                Position         = UDim2.new(0, 10, 0, 4),
                BackgroundTransparency = 1,
                Text             = nome,
                TextColor3       = C.TxtPri,
                TextSize         = 13,
                Font             = Enum.Font.Gotham,
                TextXAlignment   = Enum.TextXAlignment.Left,
            }, F)

            local ValorLabel = Inst("TextLabel", {
                Size             = UDim2.new(0, 44, 0, 22),
                Position         = UDim2.new(1, -50, 0, 4),
                BackgroundTransparency = 1,
                Text             = tostring(valor),
                TextColor3       = C.Neon,
                TextSize         = 13,
                Font             = Enum.Font.GothamBold,
                TextXAlignment   = Enum.TextXAlignment.Right,
            }, F)

            local Track = Inst("Frame", {
                Size             = UDim2.new(1, -20, 0, 6),
                Position         = UDim2.new(0, 10, 0, 36),
                BackgroundColor3 = C.BG3,
                BorderSizePixel  = 0,
            }, F)
            Corner(3, Track)

            local Fill = Inst("Frame", {
                Size             = UDim2.new((valor - min) / (max - min), 0, 1, 0),
                BackgroundColor3 = C.Neon,
                BorderSizePixel  = 0,
            }, Track)
            Corner(3, Fill)

            local Handle = Inst("Frame", {
                Size             = UDim2.new(0, 14, 0, 14),
                Position         = UDim2.new((valor - min) / (max - min), -7, 0.5, -7),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel  = 0,
                ZIndex           = 2,
            }, Track)
            Corner(7, Handle)

            local sliding = false
            local SlideBtn = Inst("TextButton", {
                Size             = UDim2.new(1, 0, 0, 56),
                Position         = UDim2.new(0, 0, 0, -20),
                BackgroundTransparency = 1,
                Text             = "",
                ZIndex           = 3,
            }, Track)

            local function AtualizarSlider(inputPos)
                local rel = math.clamp((inputPos.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
                valor = math.floor(min + rel * (max - min))
                ValorLabel.Text = tostring(valor)
                Tw(Fill,   {Size     = UDim2.new(rel, 0, 1, 0)}, 0.05)
                Tw(Handle, {Position = UDim2.new(rel, -7, 0.5, -7)}, 0.05)
                pcall(callback, valor)
            end

            SlideBtn.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.Touch or
                   inp.UserInputType == Enum.UserInputType.MouseButton1 then
                    sliding = true
                    AtualizarSlider(inp.Position)
                end
            end)
            UIS.InputChanged:Connect(function(inp)
                if sliding and (inp.UserInputType == Enum.UserInputType.Touch or
                                inp.UserInputType == Enum.UserInputType.MouseMovement) then
                    AtualizarSlider(inp.Position)
                end
            end)
            UIS.InputEnded:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.Touch or
                   inp.UserInputType == Enum.UserInputType.MouseButton1 then
                    sliding = false
                end
            end)

            local S = {Valor = valor}
            function S:Setar(v)
                valor = math.clamp(v, min, max)
                local rel = (valor - min) / (max - min)
                ValorLabel.Text = tostring(valor)
                Tw(Fill,   {Size     = UDim2.new(rel, 0, 1, 0)})
                Tw(Handle, {Position = UDim2.new(rel, -7, 0.5, -7)})
                pcall(callback, valor)
            end
            return S
        end

        function Tab:Label(texto, cor)
            local F = Inst("TextLabel", {
                Size             = UDim2.new(1, 0, 0, 28),
                BackgroundTransparency = 1,
                Text             = texto,
                TextColor3       = cor or C.TxtSec,
                TextSize         = 12,
                Font             = Enum.Font.Gotham,
                TextXAlignment   = Enum.TextXAlignment.Left,
                TextWrapped      = true,
                LayoutOrder      = #TabFrame:GetChildren(),
            }, TabFrame)
            local function Atualizar(t)
                F.Text = t
            end
            return {Atualizar = Atualizar, Label = F}
        end

        function Tab:InfoBox(nome, valor_inicial)
            local F = Inst("Frame", {
                Size             = UDim2.new(1, 0, 0, 36),
                BackgroundColor3 = C.BG2,
                BorderSizePixel  = 0,
                LayoutOrder      = #TabFrame:GetChildren(),
            }, TabFrame)
            Corner(7, F)
            Inst("TextLabel", {
                Size             = UDim2.new(0.5, 0, 1, 0),
                Position         = UDim2.new(0, 10, 0, 0),
                BackgroundTransparency = 1,
                Text             = nome,
                TextColor3       = C.TxtSec,
                TextSize         = 12,
                Font             = Enum.Font.Gotham,
                TextXAlignment   = Enum.TextXAlignment.Left,
            }, F)
            local Val = Inst("TextLabel", {
                Size             = UDim2.new(0.5, -10, 1, 0),
                Position         = UDim2.new(0.5, 0, 0, 0),
                BackgroundTransparency = 1,
                Text             = tostring(valor_inicial or "—"),
                TextColor3       = C.Neon,
                TextSize         = 12,
                Font             = Enum.Font.GothamBold,
                TextXAlignment   = Enum.TextXAlignment.Right,
            }, F)
            return {
                Atualizar = function(_, v) Val.Text = tostring(v) end,
            }
        end

        function Tab:Separador()
            local F = Inst("Frame", {
                Size             = UDim2.new(1, 0, 0, 1),
                BackgroundColor3 = C.Sep,
                BorderSizePixel  = 0,
                LayoutOrder      = #TabFrame:GetChildren(),
            }, TabFrame)
        end

        function Tab:MultiSelect(opcoes, callback)
            local selecionados = {}
            local F = Inst("Frame", {
                Size             = UDim2.new(1, 0, 0, math.ceil(#opcoes / 2) * 34 + 8),
                BackgroundColor3 = C.BG2,
                BorderSizePixel  = 0,
                LayoutOrder      = #TabFrame:GetChildren(),
            }, TabFrame)
            Corner(7, F)

            local Grid = Instance.new("UIGridLayout")
            Grid.CellSize    = UDim2.new(0.5, -6, 0, 28)
            Grid.CellPadding = UDim2.new(0, 4, 0, 4)
            Grid.Parent      = F
            Pad(4, 4, 4, 4, F)

            for _, op in ipairs(opcoes) do
                local Btn = Inst("TextButton", {
                    BackgroundColor3 = C.BG3,
                    Text             = op,
                    TextColor3       = C.TxtSec,
                    TextSize         = 12,
                    Font             = Enum.Font.Gotham,
                    BorderSizePixel  = 0,
                }, F)
                Corner(6, Btn)

                Btn.MouseButton1Click:Connect(function()
                    if selecionados[op] then
                        selecionados[op] = false
                        Tw(Btn, {BackgroundColor3 = C.BG3, TextColor3 = C.TxtSec})
                    else
                        selecionados[op] = true
                        Tw(Btn, {BackgroundColor3 = C.BtnOn, TextColor3 = Color3.new(1,1,1)})
                    end
                    local lista = {}
                    for k, v in pairs(selecionados) do if v then table.insert(lista, k) end end
                    pcall(callback, lista, selecionados)
                end)
            end

            return {
                GetSelecionados = function()
                    local l = {}
                    for k, v in pairs(selecionados) do if v then table.insert(l, k) end end
                    return l
                end,
                SelecionarTodos = function()
                    for _, btn in ipairs(F:GetChildren()) do
                        if btn:IsA("TextButton") then
                            selecionados[btn.Text] = true
                            Tw(btn, {BackgroundColor3 = C.BtnOn, TextColor3 = Color3.new(1,1,1)})
                        end
                    end
                end,
                LimparTodos = function()
                    for _, btn in ipairs(F:GetChildren()) do
                        if btn:IsA("TextButton") then
                            selecionados[btn.Text] = false
                            Tw(btn, {BackgroundColor3 = C.BG3, TextColor3 = C.TxtSec})
                        end
                    end
                end,
            }
        end

        return Tab
    end

    -- Notificação toast
    function Win:Notificacao(titulo, msg, tipo, duracao)
        duracao = duracao or 3
        tipo = tipo or "info"
        local corMap = {info = C.Neon, sucesso = C.Verde, erro = C.Vermelho, aviso = C.Amarelo}
        local cor = corMap[tipo] or C.Neon

        local Toast = Inst("Frame", {
            Size             = UDim2.new(0, 280, 0, 60),
            Position         = UDim2.new(0.5, -140, 0, -70),
            BackgroundColor3 = C.BG1,
            BorderSizePixel  = 0,
            ZIndex           = 100,
        }, GUI)
        Corner(8, Toast)
        Stroke(cor, 1.5, Toast)

        Inst("Frame", {
            Size             = UDim2.new(0, 4, 1, 0),
            BackgroundColor3 = cor,
            BorderSizePixel  = 0,
            ZIndex           = 101,
        }, Toast)
        Corner(2, Toast:FindFirstChild("Frame"))

        Inst("TextLabel", {
            Size             = UDim2.new(1, -14, 0, 22),
            Position         = UDim2.new(0, 10, 0, 4),
            BackgroundTransparency = 1,
            Text             = titulo,
            TextColor3       = cor,
            TextSize         = 13,
            Font             = Enum.Font.GothamBold,
            TextXAlignment   = Enum.TextXAlignment.Left,
            ZIndex           = 101,
        }, Toast)
        Inst("TextLabel", {
            Size             = UDim2.new(1, -14, 0, 20),
            Position         = UDim2.new(0, 10, 0, 26),
            BackgroundTransparency = 1,
            Text             = msg,
            TextColor3       = C.TxtSec,
            TextSize         = 11,
            Font             = Enum.Font.Gotham,
            TextXAlignment   = Enum.TextXAlignment.Left,
            TextWrapped      = true,
            ZIndex           = 101,
        }, Toast)

        Tw(Toast, {Position = UDim2.new(0.5,-140,0,10)}, 0.3)
        task.delay(duracao, function()
            Tw(Toast, {Position = UDim2.new(0.5,-140,0,-70)}, 0.3)
            task.delay(0.4, function() Toast:Destroy() end)
        end)
    end

    return Win, GUI
end

getgenv().ROE.UI.CriarJanela = Lib.NovaJanela
print("[ROE] Interface carregada.")
