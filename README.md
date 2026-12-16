# Nagax Hub

Nagax Hub is split by **World** so the executor does not download and initialize the full monolithic script on every run.

## Execute

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/DragonBRX/Nagax-hub/main/loader.lua"))()
```

The loader detects the current World and downloads only one build:

- `worlds/first_world.lua`
- `worlds/second_world.lua`
- `worlds/third_world.lua`

When **Farm Level** unlocks or travels to another World, the loader is queued on teleport and automatically loads the correct build on the next server.

## Shared systems

Movement, combat, quest selection, weapon handling, stats, configuration and **Farm Level** remain available across all Worlds.

## First World

Level 1–699 progression, Second World unlock flow, First World bosses/items and Island Secrets / Secret Levels.

## Second World

Level 700–1499 progression, Raids/Awakening, Race V2/V3, Cyborg/Ghoul, Factory and Third World unlock progression.

## Third World

Level 1500+ progression, Submerged content, Sea Danger/Sea Events, Leviathan, Prehistoric, Race V4, Temple/Mirage and Dojo/Draco.

The original v4.1.9 source is preserved under `fonte/`.
