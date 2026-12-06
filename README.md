# Caça às Estrelas — jogo de Roblox

Jogo de teste com tema espacial: chão lunar com crateras, céu noturno, estrelas para coletar,
placar e uma trilha de plataformas até uma ilha flutuante com gravidade baixa.

## Estrutura

```
src/server/*.server.lua   scripts do servidor (ServerScriptService) — montam o mapa
src/client/*.client.lua   scripts do jogador (StarterPlayerScripts)
tools/build.py            gera dist/CacaAsEstrelas.rbxlx
tools/publicar.sh         publica o .rbxlx na experiência pela API Open Cloud
```

## Publicar

```bash
python3 tools/build.py
UNIVERSE_ID=6773986178 PLACE_ID=111394104461480 ROBLOX_API_KEY=<chave> tools/publicar.sh
```

A chave de API (permissão `universe-places:write`) nunca vai para o repositório.
