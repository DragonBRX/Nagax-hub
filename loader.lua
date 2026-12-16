-- Nagax Hub | Universal Loader
-- Detecta nivel + mundo atual, mostra progresso e carrega somente o build correto.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local REPO = "https://raw.githubusercontent.com/DragonBRX/Nagax-hub/main/"

local WORLD_URLS = {
    Sea1 = REPO .. "worlds/first_world.lua",
    Sea2 = REPO .. "worlds/second_world.lua",
    Sea3 = REPO .. "worlds/third_world.lua",
}

local WORLD_NAMES = {
    Sea1 = "C1 / First World",
    Sea2 = "C2 / Second World",
    Sea3 = "C3 / Third World",
}

local PLACE_TO_SEA = {
    [2753915549] = "Sea1",
    [85211729168715] = "Sea1",
    [4442272183] = "Sea2",
    [7449423635] = "Sea3",
}

local function seaFromLevel(level)
    level = tonumber(level) or 0
    if level < 700 then
        return "Sea1"
    elseif level < 1500 then
        return "Sea2"
    else
        return "Sea3"
    end
end

local function currentSea()
    return PLACE_TO_SEA[game.PlaceId]
end

local function safeDestroy(obj)
    if obj then
        pcall(function()
            obj:Destroy()
        end)
    end
end

-- Remove loader antigo, se existir.
pcall(function()
    local old = CoreGui:FindFirstChild("NagaxUniversalLoader")
    if old then old:Destroy() end
end)

local player = Players.LocalPlayer or Players.PlayerAdded:Wait()

local gui = Instance.new("ScreenGui")
gui.Name = "NagaxUniversalLoader"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parentOk = pcall(function()
    if type(gethui) == "function" then
        gui.Parent = gethui()
    else
        gui.Parent = CoreGui
    end
end)

if not parentOk or not gui.Parent then
    gui.Parent = player:WaitForChild("PlayerGui")
end

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromOffset(390, 150)
panel.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
panel.BorderSizePixel = 0
panel.Parent = gui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 12)
panelCorner.Parent = panel

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(62, 62, 74)
panelStroke.Thickness = 1
panelStroke.Parent = panel

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(18, 14)
title.Size = UDim2.new(1, -36, 0, 28)
title.Font = Enum.Font.GothamBold
title.Text = "Nagax Hub"
title.TextColor3 = Color3.fromRGB(245, 245, 248)
title.TextSize = 20
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local status = Instance.new("TextLabel")
status.BackgroundTransparency = 1
status.Position = UDim2.fromOffset(18, 48)
status.Size = UDim2.new(1, -36, 0, 42)
status.Font = Enum.Font.Gotham
status.Text = "Iniciando loader..."
status.TextColor3 = Color3.fromRGB(190, 190, 202)
status.TextSize = 13
status.TextWrapped = true
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextYAlignment = Enum.TextYAlignment.Top
status.Parent = panel

local barBg = Instance.new("Frame")
barBg.Position = UDim2.fromOffset(18, 108)
barBg.Size = UDim2.new(1, -36, 0, 8)
barBg.BackgroundColor3 = Color3.fromRGB(34, 34, 42)
barBg.BorderSizePixel = 0
barBg.Parent = panel

local barBgCorner = Instance.new("UICorner")
barBgCorner.CornerRadius = UDim.new(1, 0)
barBgCorner.Parent = barBg

local bar = Instance.new("Frame")
bar.Size = UDim2.fromScale(0, 1)
bar.BackgroundColor3 = Color3.fromRGB(215, 45, 55)
bar.BorderSizePixel = 0
bar.Parent = barBg

local barCorner = Instance.new("UICorner")
barCorner.CornerRadius = UDim.new(1, 0)
barCorner.Parent = bar

local detail = Instance.new("TextLabel")
detail.BackgroundTransparency = 1
detail.Position = UDim2.fromOffset(18, 121)
detail.Size = UDim2.new(1, -36, 0, 20)
detail.Font = Enum.Font.Gotham
detail.Text = "0%"
detail.TextColor3 = Color3.fromRGB(120, 120, 134)
detail.TextSize = 11
detail.TextXAlignment = Enum.TextXAlignment.Right
detail.Parent = panel

local function setStatus(text, pct)
    status.Text = tostring(text or "")
    pct = math.clamp(tonumber(pct) or 0, 0, 100)
    detail.Text = tostring(math.floor(pct + 0.5)) .. "%"
    TweenService:Create(
        bar,
        TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {Size = UDim2.fromScale(pct / 100, 1)}
    ):Play()
    task.wait(0.08)
end

local function fail(message)
    status.Text = "Erro: " .. tostring(message)
    status.TextColor3 = Color3.fromRGB(255, 105, 105)
    detail.Text = "Falha"
    warn("[Nagax Hub Loader] " .. tostring(message))
end

setStatus("Verificando jogador...", 8)

local data = player:FindFirstChild("Data")
if not data then
    setStatus("Aguardando dados da conta...", 14)
    data = player:WaitForChild("Data", 15)
end

setStatus("Verificando nivel...", 24)

local levelObj = data and data:FindFirstChild("Level")
if not levelObj and data then
    levelObj = data:WaitForChild("Level", 15)
end

local level = levelObj and tonumber(levelObj.Value) or nil
if not level then
    fail("Nao foi possivel detectar o nivel da conta.")
    return
end

local expectedSea = seaFromLevel(level)
setStatus(("Nivel detectado: %d | Progressao: %s"):format(level, WORLD_NAMES[expectedSea]), 38)

setStatus("Verificando mundo atual...", 50)

local actualSea = currentSea()
local selectedSea = actualSea or expectedSea

if actualSea then
    if actualSea ~= expectedSea then
        setStatus(
            ("Nivel %d indica %s, mas voce esta no %s. Carregando o mundo atual."):format(
                level,
                WORLD_NAMES[expectedSea],
                WORLD_NAMES[actualSea]
            ),
            58
        )
    else
        setStatus(("Mundo confirmado: %s"):format(WORLD_NAMES[actualSea]), 58)
    end
else
    setStatus(("PlaceId nao mapeado. Usando nivel para selecionar %s."):format(WORLD_NAMES[selectedSea]), 58)
end

setStatus("Verificando itens locais da conta...", 66)

local toolCount = 0
local backpack = player:FindFirstChildOfClass("Backpack")
if backpack then
    for _, obj in ipairs(backpack:GetChildren()) do
        if obj:IsA("Tool") then
            toolCount += 1
        end
    end
end

local character = player.Character
if character then
    for _, obj in ipairs(character:GetChildren()) do
        if obj:IsA("Tool") then
            toolCount += 1
        end
    end
end

setStatus(("Dados prontos | Nivel %d | Itens locais: %d"):format(level, toolCount), 74)

local url = WORLD_URLS[selectedSea]
if not url then
    fail("Nao existe build configurado para " .. tostring(selectedSea))
    return
end

-- Estado compartilhado para os builds.
getgenv().__NagaxLoaderLevel = level
getgenv().__NagaxLoaderSea = selectedSea
getgenv().__NagaxLoaderCurrentSea = actualSea
getgenv().__NagaxLoaderExpectedSea = expectedSea

setStatus(("Baixando menu do %s..."):format(WORLD_NAMES[selectedSea]), 84)

local okHttp, source = pcall(function()
    return game:HttpGet(url, true)
end)

if not okHttp or type(source) ~= "string" or source == "" then
    fail("Falha ao baixar o arquivo do " .. WORLD_NAMES[selectedSea] .. ": " .. tostring(source))
    return
end

setStatus(("Preparando %s..."):format(WORLD_NAMES[selectedSea]), 92)

local chunk, compileError = loadstring(source)
if not chunk then
    fail("Erro ao compilar o menu: " .. tostring(compileError))
    return
end

setStatus(("Carregando %s..."):format(WORLD_NAMES[selectedSea]), 97)

local okRun, runError = pcall(chunk)
if not okRun then
    fail("Erro ao executar o menu: " .. tostring(runError))
    return
end

setStatus(("%s carregado com sucesso."):format(WORLD_NAMES[selectedSea]), 100)
task.wait(0.65)
safeDestroy(gui)
