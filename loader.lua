-- Nagax Hub | Minimal Xeno Loader

local placeId = game.PlaceId

if placeId == 2753915549 or placeId == 85211729168715 then
    loadstring(game:HttpGet("https://raw.githubusercontent.com/DragonBRX/Nagax-hub/main/worlds/first_world.lua"))()
elseif placeId == 4442272183 then
    loadstring(game:HttpGet("https://raw.githubusercontent.com/DragonBRX/Nagax-hub/main/worlds/second_world.lua"))()
elseif placeId == 7449423635 then
    loadstring(game:HttpGet("https://raw.githubusercontent.com/DragonBRX/Nagax-hub/main/worlds/third_world.lua"))()
else
    warn("[Nagax Hub] World nao identificado. PlaceId: " .. tostring(placeId))
end
