-- Nagax Hub | World Loader
-- Downloads only the build for the current World.

local LOADER_URL = "https://raw.githubusercontent.com/DragonBRX/Nagax-hub/main/loader.lua"

local function detectWorld()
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
    if ok and (sea == "Sea1" or sea == "Sea2" or sea == "Sea3") then return sea end
    local placeId = game.PlaceId
    if placeId == 2753915549 or placeId == 85211729168715 then return "Sea1" end
    if placeId == 4442272183 then return "Sea2" end
    if placeId == 7449423635 then return "Sea3" end
end

local files = {
    Sea1 = "https://raw.githubusercontent.com/DragonBRX/Nagax-hub/main/worlds/first_world.lua",
    Sea2 = "https://raw.githubusercontent.com/DragonBRX/Nagax-hub/main/worlds/second_world.lua",
    Sea3 = "https://raw.githubusercontent.com/DragonBRX/Nagax-hub/main/worlds/third_world.lua",
}

local labels = {Sea1 = "First World", Sea2 = "Second World", Sea3 = "Third World"}
local sea = detectWorld()
if not sea then
    warn("[Nagax Hub] Nao foi possivel identificar o current World.")
    return
end

getgenv().__NagaxCurrentWorld = sea
getgenv().__NagaxCurrentWorldName = labels[sea]
getgenv().__NagaxLoaderVersion = "1.1.0"

local queue = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)
if type(queue) == "function" then
    pcall(queue, ("loadstring(game:HttpGet(%q))()"):format(LOADER_URL))
end

local url = files[sea]
local ok, source = pcall(function() return game:HttpGet(url, true) end)
if not ok or type(source) ~= "string" or #source < 100 then
    warn("[Nagax Hub] Falha ao baixar " .. labels[sea] .. ": " .. tostring(source))
    return
end

local chunk, err = loadstring(source)
if not chunk then
    warn("[Nagax Hub] Falha ao compilar " .. labels[sea] .. ": " .. tostring(err))
    return
end

local ran, runErr = pcall(chunk)
if not ran then warn("[Nagax Hub] Erro em " .. labels[sea] .. ": " .. tostring(runErr)) end
