# Testes do Realmrift

Os 182 testes legados foram removidos em 2026-12-23 para recomeçar com uma estrutura organizada.

## Estrutura de pastas
- `tests/core/` — regras de cartas, combate, IA e catálogo (`match.gd`, `card_data.gd`)
- `tests/ui/` — layout, animações, feedback visual e atalhos (`main.gd`, `field_card.gd`)
- `tests/adventure/` — mapa, encontros, chefes, progressão e economia da aventura
- `tests/network/` — multiplayer ENet e sincronização

## Como executar
```powershell
powershell -File tests\run_all.ps1 -Godot "C:\caminho\Godot_console.exe"
```
Use `-Filter "*dragon*"` para rodar apenas um subconjunto.
