# Cheats e atalhos de playtest — Realmrift

Lista atual dos atalhos de teste e depuração existentes no código (todos usam `Ctrl + Shift` sem `Alt`/`Meta` e funcionam apenas fora do modo multiplayer quando aplicável).

| Atalho | Onde funciona | Efeito | Referência no código |
|---|---|---|---|
| `Ctrl + Shift + F7` | Menu inicial ou Modo Aventura | **Ir direto ao chefe Dragão Negro** (com a expedição atual ou uma de teste). Se não houver expedição salva, cria uma com o deck padrão; se houver, atualiza o checkpoint e entra no combate (`encounter = "black_dragon"`). | [adventure_view.gd](scripts/adventure/adventure_view.gd) (`is_dragon_shortcut` / `open_dragon_playtest`), [start_menu.gd](scripts/ui/start_menu.gd) |
| `Ctrl + Shift + F8` | Menu inicial ou mapa do Modo Aventura (`phase == "map"`) | **Abrir prática de Chinjorin** (jogo de dados). Ao sair pelo botão *Sair do teste*, retorna à tela anterior. | [adventure_view.gd](scripts/adventure/adventure_view.gd) (`is_chinjorin_shortcut` / `open_chinjorin_playtest`), [start_menu.gd](scripts/ui/start_menu.gd) |
| `Ctrl + Shift + F9` | Loja do Modo Aventura (`phase == "shop"`) | **+5 de ouro** imediatamente na expedição atual e atualiza a interface do mercado. | [adventure_view.gd](scripts/adventure/adventure_view.gd) (`_unhandled_key_input`) |
| `Ctrl + Shift + F9` | Combate (`main.tscn`, solo/aventura) | **Voltar turno** (`playtest_rewind()`): restaura o snapshot do início do turno anterior. Desativado em multiplayer, durante o mulligan ou com o editor de decks aberto. | [main.gd](scripts/ui/main.gd) (`_input` / `playtest_rewind`) |
| `Ctrl + Shift + F10` | Combate (`main.tscn`, solo/aventura) | **Vitória instantânea** (`playtest_win()`): zera a vida do castelo inimigo (ou do chefe criatura em duelos de chefe) e encerra o duelo com vitória do jogador. | [main.gd](scripts/ui/main.gd) (`_input` / `playtest_win`) |

## Outros atalhos úteis (não são cheats)

| Atalho | Onde funciona | Efeito | Referência |
|---|---|---|---|
| `F11` | Qualquer tela | Alterna entre tela cheia e janela. | [game_display.gd](scripts/core/game_display.gd) |
| `Esc` | Combate | Fecha diálogos abertos ou abre/fecha o menu de pausa. | [main.gd](scripts/ui/main.gd) |
| `Enter` / `NumPad Enter` / `NumPad 0` | Combate (seu turno) | Passa o turno. | [main.gd](scripts/ui/main.gd) |
