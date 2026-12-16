# Nagax Hub

Nagax Hub dividido por Mundo para evitar baixar e inicializar o script monolítico inteiro em toda execução.

## Executar

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/DragonBRX/Nagax-hub/main/loader.lua"))()
```

O `loader.lua` detecta o Mundo atual e baixa somente:
- `mundos/primeiro_mundo.lua`
- `mundos/segundo_mundo.lua`
- `mundos/terceiro_mundo.lua`

Quando **Farm Level** desbloqueia ou troca de Mundo, o loader é enfileirado no teleport e escolhe automaticamente o build correto no servidor seguinte.

## Divisão

**Compartilhado:** movimento, combate, quest, weapon, stats, configuração e Farm Level.

**Primeiro Mundo:** nível 1–699, unlock do Segundo Mundo, bosses/itens locais e Island Secrets/Secret Levels 2800–3000.

**Segundo Mundo:** nível 700–1499, Raids/Awakening, Race V2/V3, Cyborg/Ghoul, Factory e cadeia de unlock do Terceiro Mundo.

**Terceiro Mundo:** nível 1500–2800 no grind comum, Submerged 2600–2800, Sea Danger/Sea Events, Leviathan, Prehistoric, Race V4, Temple/Mirage e Dojo/Draco.

A base original usada para gerar os builds é a `v4.1.9_PROGRESSIVE_SEA_FARM`.
