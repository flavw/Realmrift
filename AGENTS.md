# Instruções do projeto

## Fluxo de trabalho
- Trabalhe na pasta `Realmrift`.
- Atualize o GitHub somente quando o usuário pedir explicitamente. Mudanças locais não autorizam push ou publicação automática.
- Mensagens que começam com "dúvida" pedem somente explicação, sem alterações.
- Não faça muitos testes de animação. Prefira verificações direcionadas.
- Não acrescente migrações nem compatibilidade com saves antigos nas próximas mudanças, salvo pedido explícito do usuário.

## Como criar, expandir e exportar o jogo
- **Motor e desempenho:** Godot 4.7 (`project.godot`, base `1920×1080`, `canvas_items`, renderizador `gl_compatibility`). Todo efeito visual e interface deve rodar a **60fps estáveis em PCs com placa de vídeo integrada**: prefira desenho 2D procedural leve (`Control._draw()` e subcamadas `CanvasItemMaterial` com `BLEND_MODE_ADD` em `scripts/vfx/spell_vfx.gd`, `scripts/vfx/status_vfx.gd` e `scripts/vfx/combat_projectile_vfx.gd`), evitando *fragment shaders* pesados em tela cheia ou excesso de nós por quadro.
- **Arquitetura principal:**
  - Cenas: `scenes/start_menu.tscn` (menu), `scenes/main.tscn` + `scripts/ui/main.gd` (interface, áudio e animações do duelo), `scenes/card_model.tscn` (carta completa), `scenes/field_card.tscn` (carta em campo), `scenes/deck_editor.tscn` (decks), `scenes/adventure.tscn` / `scenes/adventure_select.tscn` (Modo Aventura) e `scenes/multiplayer_lobby.tscn` (multiplayer ENet UDP).
  - Lógica e dados: `scripts/core/card_data.gd` (`CardData` e textos em `ability_entries()`), `scripts/core/match.gd` (`DuelMatch`, catálogo `CARD_DATA`, regras e IA), `scripts/network/network_duel.gd` (sincronização multiplayer) e autoloads `GameMusic`, `GameDisplay` e `DuelNetwork`.
- **Criação de novas cartas e magias:**
  1. Crie o recurso `.tres` em `cards/` mantendo `cost`, `attack` e `health` no início dos atributos exportados (nessa ordem) e os demais em ordem alfabética.
  2. Registre a chave em `CARD_DATA` (`scripts/core/match.gd`), implemente regras/alvos/IA em `scripts/core/match.gd`, resumos/ajuda em `scripts/core/card_data.gd` e o feedback visual/sonoro correspondente em `scripts/ui/main.gd`.
- **Importação, testes e build (CLI):**
  - Importar novos assets gerados fora do editor: `godot --headless --path . --import`
  - Executar verificação direcionada: `godot --headless --path . -s res://tests/<teste>.gd`
  - Exportar executável (`export_presets.cfg`, preset `"Windows Desktop"` -> `../Realmrift.exe`): `godot --headless --path . --export-release "Windows Desktop"`

## Formatos de mídia e foco em arquivos compactos
- **Organização de pastas:** artes de criaturas/magias em `assets/art/`, interface e ícones em `assets/ui/`, músicas e sons em `assets/audio/`, e prompts de geração em `docs/art-prompts/`. Não mantenha versões antigas ou duplicadas no repositório.
- **Imagens (`.webp`, qualidade 80):** todas as ilustrações e artes rasterizadas devem ser salvas em **WebP com qualidade 80** (`-q 80`), priorizando arquivos compactos (ex.: `cwebp -q 80 entrada.png -o saida.webp` ou `ffmpeg` equivalente), removendo PNGs/JPGs intermediários. Ícones vetoriais de interface usam `.svg`.
- **Música e efeitos sonoros (`.ogg` compactos e de boa fidelidade):** novos efeitos sonoros sintetizados e novas trilhas em `assets/audio/` devem usar **Ogg Vorbis (`.ogg`) em 48 kHz, estéreo, qualidade `-q:a 5` a `6` (~160–192 kbps)** via `tools/audio_encoding.py` e `tools/generate_spell_sounds.py` (`ffmpeg -c:a libvorbis`), garantindo abertura espacial e agudos limpos com arquivos enxutos. Evite adicionar novos `.wav` descomprimidos; **mantenha intactos os áudios antigos já renderizados em taxa/qualidade menor** (não faça *upsample* ou recodificação sem ganho real de qualidade).

## Regras de cartas, texto e direção de arte
- Textos de habilidades: omita atributos que não mudam. Por exemplo, um bônus de +0 ataque/+1 vida deve ser descrito apenas como +1 de vida, inclusive nas explicações completas.
- Terminologia: use facções na interface e `Faction`/`faction` no código. A habilidade Antimagia usa `antimagic`. O nome exibido da habilidade `swift` é Disparada.
- Alvos imunes em efeitos de entrada/magias: permita que o jogador selecione criaturas imunes ao efeito (como escolha de alvo "errado" possível); o efeito não se aplica, a IA deve evitar/penalizar alvos imunes ao escolher, e um texto flutuante **`Imune`** deve subir sobre o card alvo.
- Curandeiros do Modo Aventura: em todas as aventuras atuais e futuras, quando o jogador estiver com a vida cheia no nó `healer` (fora de `preparation`), a opção de cura é substituída por aumentar a vida máxima do castelo em **10% (mínimo +1)** custando **25% do ouro atual (mínimo 2 ouro)**, com opção de continuar sem pagar.
- Dano necrótico: cura Mortos-vivos até a vida máxima, ignora Artefatos e causa dano aos demais tipos. Use a resolução compartilhada `apply_necrotic_damage`; essa restauração não é Cura comum, não remove Veneno/Sangramento nem ativa Devoção. Amplificar aumenta a energia necrótica; Antimagia bloqueia o dano aos vivos, e imunidade a magia impede o efeito.
- Seleção automática de Disparo Arcano / Necrótico: quando o jogador seleciona uma criatura com `magic_damage` ou `necrotic_damage`, se o ataque físico atual (`physical_attack(unit)`) for maior que o dano do disparo (já somando `magic_bonus`) e a criatura puder atacar fisicamente (não for Muralha nem estiver Enraizada), priorize ataque físico em vez de ativar o modo mágico automaticamente.
- `CardData`: mantenha `cost`, `attack` e `health` no início dos atributos exportados, nessa ordem; os demais ficam em ordem alfabética. Criaturas possuem um único tipo; Pacto Sombrio foi removido.
- Balanceamento: Aldeia e Ermos são facções complementares. Em geral, seus cards devem ser um pouco menos eficientes que os das facções principais de custo semelhante, oferecendo apoio e cobertura sem substituir as especialidades dessas facções. Considere atributos, custo, habilidades e sinergias em conjunto; não aplique uma redução automática global.
- As artes podem ser diurnas ou noturnas. Não force cenários noturnos por causa do nome do jogo.
- Preferência visual para futuras artes de mulheres adultas: adotar um toque mais sensual, especialmente no desenho das armaduras, mantendo o estilo de fantasia e sem nudez explícita. Não aplicar essa orientação a menores de idade ou personagens com aparência infantil.
- Para novas artes de cards, reserve aproximadamente 7% da altura no topo para o nome e o custo de mana, usando a arte da Camponesa Generosa como referência; evite cobrir o rosto ou detalhes importantes. Essa área deve fazer parte natural e contínua do cenário, com transição suave e coerente; evite faixas lisas, retângulos ou divisões horizontais visíveis.
