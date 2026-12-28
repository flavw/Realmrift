# Project Instructions

## Workflow
- Work inside the `Realmrift` directory.
- Only push or update GitHub when the user explicitly requests it. Local changes do not authorize automatic pushes or releases.
- Messages starting with "dúvida" ask for explanation only, with no edits.
- Avoid excessive animation test runs. Prefer targeted headless checks.
- Do not add migrations or backwards compatibility for old saves unless explicitly requested by the user.
- **Language:** Codebase, filenames, comments, base UI strings, and card `.tres` source text must be in **English**. User-facing Portuguese translations live in `localization/pt_BR.tres` (communicate with the user in Brazilian Portuguese when they write in Portuguese).

## Building, Expanding, and Exporting
- **Engine & performance:** Godot 4.7 (`project.godot`, base resolution `1920×1080`, `canvas_items`, `gl_compatibility` renderer). All visual effects and UI must run at **stable 60fps on integrated GPUs**: prefer lightweight 2D procedural drawing (`Control._draw()`, `Tween`, and `CanvasItemMaterial` with `BLEND_MODE_ADD` in `scripts/vfx/`), avoiding heavy full-screen fragment shaders or excessive per-frame nodes.
- **Core architecture:**
  - Scenes: `scenes/start_menu.tscn` (menu), `scenes/main.tscn` + `scripts/ui/main.gd` (duel UI, audio, and animations), `scenes/card_model.tscn` (full card), `scenes/field_card.tscn` (board card), `scenes/deck_editor.tscn` (collection & deck editor), `scenes/adventure.tscn` / `scenes/adventure_select.tscn` (Adventure Mode), and `scenes/multiplayer_lobby.tscn` (ENet UDP multiplayer).
  - Logic & data: `scripts/core/card_data.gd` (`CardData` and `ability_entries()`), `scripts/core/match.gd` (`DuelMatch`, `CARD_DATA` catalog, rules, default decks, and AI), `scripts/core/game_locale.gd` (localization), `scripts/adventure/` (adventure state, map, items, saves, and UI), `scripts/network/` (multiplayer sync), `scripts/shaders/` (shaders), and autoloads `GameMusic`, `GameDisplay`, and `DuelNetwork`.
- **Creating new cards and spells:**
  1. Create the `.tres` resource in `cards/` keeping `cost`, `attack`, and `health` at the top of the exported properties (in that order), followed by the remaining properties alphabetically.
  2. Register the key in `CARD_DATA` (`scripts/core/match.gd`), implement rules/targets/AI in `scripts/core/match.gd`, summaries/help text in `scripts/core/card_data.gd`, Portuguese translations in `localization/pt_BR.tres`, and visual/audio feedback in `scripts/ui/main.gd`.
- **CLI import, test, and build:**
  - Import new assets created outside the editor: `godot --headless --path . --import`
  - Run a targeted check: `godot --headless --path . --script res://tests/<test>.gd`
  - Export build (`export_presets.cfg`, preset `"Windows Desktop"` -> `../Realmrift.exe`): `godot --headless --path . --export-release "Windows Desktop"`

## Media Formats and Compact Assets
- **Folder layout:** creature/spell art in `assets/art/`, UI and icons in `assets/ui/`, music and SFX in `assets/audio/`, and generation prompts in `docs/art-prompts/`. Do not keep obsolete or duplicate versions in the repository.
- **Images (`.webp`, quality 80):** save all raster illustrations and artwork as **WebP quality 80** (`-q 80`), keeping files compact (`cwebp -q 80 input.png -o output.webp`, `ffmpeg`, or Pillow equivalent), and remove intermediate PNG/JPG files. **For card artwork, always use at least `1536 px` height** (`1152×1536` for 3:4 portrait cards) whenever the source image allows it. **For wide artwork used outside cards** (menus, boards, adventure events, and merchant banners), target **1440p (`2560×1440` for 16:9, or matching high-resolution aspect ratio without downscaling below 1440 px height when source permits)** so fullscreen previews look sharp on 1440p+ monitors. Vector UI icons use `.svg`.
- **Music and SFX (`.ogg`, compact and clean):** new synthesized sound effects and music tracks in `assets/audio/` must use **Ogg Vorbis (`.ogg`), 48 kHz, stereo, `-q:a 5` to `6` (~160–192 kbps)** via `ffmpeg -c:a libvorbis` (e.g., `tools/audio_encoding.py` and `tools/generate_spell_sounds.py`). Avoid adding new uncompressed `.wav` files; **keep existing older audio rendered at lower sample rates/quality intact** (do not upsample or re-encode without real quality gain).

## Card Rules, Text, and Art Direction
- **Ability text:** omit stats that do not change. For example, a +0 attack/+1 health bonus should be described simply as `+1 health`, including in detailed help text. Call (`Chamado`) summaries and texts must always start with a capital letter (e.g., `Invoca Árion 2/1`, `Summon Arion 2/1`).
- **Terminology:** use "faction" in UI and `Faction`/`faction` in code. Antimagic uses `antimagic`. Displayed name for `swift` is Charge (Portuguese: *Disparada*).
- **Immune targets for entry effects and spells:** allow the player to select immune creatures as possible "wrong" targets; the effect does not apply, the AI must avoid/penalize immune targets when scoring, and floating **`Immune`** (Portuguese: *Imune*) text should rise over the target card.
- **Auto-selecting Arcane / Necrotic Shot:** when the player selects a creature with `magic_damage` or `necrotic_damage`, if its current physical attack (`physical_attack(unit)`) is strictly higher than the shot damage (including `magic_bonus`) and the creature can attack physically (not a Wall and not Rooted), default to physical attack instead of automatically activating magic mode.
- **Slow keyword:** if a creature with `slow` would gain `first_strike` (Initiative) or `first_counter` (Readiness), it does not gain the new keyword and loses `slow` instead. Use `DuelMatch.apply_combat_keyword`.
- **Adventure healers at full health:** across all current and future adventures, when the player enters a `healer` node (outside `preparation`) at full castle life, the heal option is replaced with increasing max castle life by **10% (minimum +1)** for **25% of current gold (minimum 2 gold)**, plus an option to continue without paying.
- **Adventure elite vs. normal combat branches:** when an adventure stage offers a normal combat alongside an elite combat, the elite encounter should generally use **1 combat tier above** the normal duel (stronger deck/life ramp) and start with **+1 extra maximum mana**.
- **Necrotic damage:** restores Undead up to maximum health, ignores Artifacts, and damages all other types. Use the shared `apply_necrotic_damage` helper; this restoration is not ordinary Heal, does not cleanse Poison/Bleeding, and does not trigger Devotion. Amplify increases necrotic energy; Antimagic blocks damage to the living, and spell immunity prevents the effect.
- **`CardData`:** keep `cost`, `attack`, and `health` first in that order; keep remaining exported properties alphabetical. Creatures have a single creature type; Dark Pact has been removed.
- **Balance:** Village (`VILLAGER`) and Wastes (`WASTES`) are complementary support factions. Their cards should generally be slightly less efficient than main-faction cards of comparable cost, providing utility and coverage without replacing main-faction identities. Evaluate stats, cost, abilities, and synergies holistically rather than applying flat global nerfs.
- **Art direction:** painterly high-fantasy card-game illustration (similar to *Hearthstone* / *Magic: The Gathering*) with crisp focal silhouettes, rich surface textures, expressive characters, and atmospheric lighting matched to each faction's identity (warm daylight and golden tones for Village/Luminaries, dramatic shadows and necrotic greens/violets for Necropolis, arid amber dust for Wastes, lush emerald tones for Wilds, etc.). No embedded text, card borders, frames, or watermarks.
- For future illustrations of adult women, use a slightly more sensual design (especially in armor styling) while keeping a fantasy tone and no explicit nudity. Never apply this guidance to minors or childlike characters.
- For new card art, leave roughly the top 7% of the frame relatively open for the card title and mana cost (using *Generous Peasant* as reference); avoid covering the face or key focal details. Keep that top area a smooth, continuous part of the scene with no flat bands, rectangles, or hard horizontal splits.
