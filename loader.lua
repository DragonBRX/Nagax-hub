-- Nagax Hub | Xeno-friendly World Loader
-- Loads only the current World and exposes visible diagnostics.

local LOADER_URL = "https://raw.githubusercontent.com/DragonBRX/Nagax-hub/main/loader.lua"

local WORLD_URLS = {
    Sea1 = "https://raw.githubusercontent.com/DragonBRX/Nagax-hub/main/worlds/first_world.lua",
    Sea2 = "https://raw.githubusercontent.com/DragonBRX/Nagax-hub/main/worlds/second_world.lua",
    Sea3 = "https://raw.githubusercontent.com/DragonBRX/Nagax-hub/main/worlds/third_world.lua",
}

local WORLD_NAMES = {
    Sea1 = "First World",
    Sea2 = "Second World",
    Sea3 = "Third World",
}

local function createDiagnostic()
    local Players = game:GetService("Players")
    local lp = Players.LocalPlayer
    local gui = Instance.new("ScreenGui")
    gui.Name = "NagaxLoaderDiagnostic"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 999999

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 430, 0, 125)
    frame.Position = UDim2.new(0.5, -215, 0, 18)
    frame.BackgroundColor3 = Color3.fromRGB(18, 18, 28)
    frame.BorderSizePixel = 0
    frame.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = frame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -20, 0, 28)
    title.Position = UDim2.new(0, 10, 0, 6)
    title.BackgroundTransparency = 1
    title.Text = "Nagax Hub - Xeno Loader"
    title.TextColor3 = Color3.fromRGB(235, 235, 255)
    title.TextSize = 14
    title.Font = Enum.Font.GothamBold
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = frame

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -20, 0, 78)
    status.Position = UDim2.new(0, 10, 0, 36)
    status.BackgroundTransparency = 1
    status.Text = "Iniciando..."
    status.TextColor3 = Color3.fromRGB(185, 185, 210)
    status.TextSize = 12
    status.Font = Enum.Font.Code
    status.TextWrapped = true
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.TextYAlignment = Enum.TextYAlignment.Top
    status.Parent = frame

    local parented = pcall(function()
        if gethui then
            gui.Parent = gethui()
        else
            gui.Parent = game:GetService("CoreGui")
        end
    end)
    if not parented or not gui.Parent then
        gui.Parent = lp:WaitForChild("PlayerGui")
    end

    local api = {}
    function api:Set(text)
        status.Text = tostring(text)
        warn("[Nagax Hub] " .. tostring(text))
    end
    function api:Done()
        task.delay(3, function()
            pcall(function() gui:Destroy() end)
        end)
    end
    return api
end

local diag = createDiagnostic()

local function detectWorld()
    diag:Set("1/5 Detectando World...")
    local rs = game:GetService("ReplicatedStorage")

    local ok, sea = pcall(function()
        local util = rs:FindFirstChild("Util")
        local realm = util and util:FindFirstChild("Realm")
        if realm then
            local mod = require(realm)
            if mod and type(mod.getCurrentSeaAsync) == "function" then
                return mod.getCurrentSeaAsync()
            end
        end
    end)

    if ok and WORLD_URLS[sea] then
        return sea
    end

    local placeId = game.PlaceId
    if placeId == 2753915549 or placeId == 85211729168715 then return "Sea1" end
    if placeId == 4442272183 then return "Sea2" end
    if placeId == 7449423635 then return "Sea3" end
end

local sea = detectWorld()
if not sea then
    diag:Set("ERRO: nao foi possivel identificar o World.\nPlaceId: " .. tostring(game.PlaceId))
    return
end

getgenv().__NagaxCurrentWorld = sea
getgenv().__NagaxCurrentWorldName = WORLD_NAMES[sea]
getgenv().__NagaxLoaderVersion = "1.2.0"

local queue = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)
if type(queue) == "function" then
    pcall(queue, ("loadstring(game:HttpGet(%q))()"):format(LOADER_URL))
end

local url = WORLD_URLS[sea]

diag:Set("2/5 " .. WORLD_NAMES[sea] .. "\nBaixando arquivo...")
local okDownload, source = pcall(function()
    return game:HttpGet(url)
end)

if not okDownload then
    diag:Set("ERRO NO DOWNLOAD:\n" .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 100 then
    diag:Set("ERRO: resposta invalida do GitHub.\nBytes: " .. tostring(type(source) == "string" and #source or 0))
    return
end

diag:Set("3/5 Download OK (" .. tostring(#source) .. " bytes)\nCompilando...")
local chunk, compileErr = loadstring(source)
if not chunk then
    diag:Set("ERRO DE COMPILACAO:\n" .. tostring(compileErr))
    return
end

diag:Set("4/5 Compilacao OK\nExecutando " .. WORLD_NAMES[sea] .. "...")
local okRun, runErr = xpcall(chunk, function(err)
    local trace = tostring(err)
    if debug and debug.traceback then
        local okTrace, result = pcall(debug.traceback, tostring(err), 2)
        if okTrace and result then trace = result end
    end
    return trace
end)

if not okRun then
    diag:Set("ERRO DURANTE EXECUCAO:\n" .. tostring(runErr))
    return
end

local bridge = getgenv().__WindyNightBridge
local tabs = bridge and bridge.Tabs
local tabCount = type(tabs) == "table" and #tabs or 0

if tabCount > 0 then
    diag:Set("5/5 OK - " .. tostring(tabCount) .. " abas carregadas.")
    diag:Done()
else
    diag:Set("5/5 World executou, mas 0 abas foram criadas.\nBridge: " .. tostring(bridge ~= nil))
end
