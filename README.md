# Realmrift

A fantasy card-dueling game built in **Godot 4.8**, featuring Solo Play against the AI, a roguelite **Adventure Mode**, a full Deck Editor & Collection, illustrated World Lore, and direct-IP multiplayer.

![Realmrift — Turn 5 Combat](docs/screenshots/combat_turn_5.webp)

## Features

- **Nine Factions & Deckbuilding:**
  - **Main Factions:** Vanguard, Arcane, Underworld, Luminaries, Ruin, Wilds, and Necropolis.
  - **Support Factions:** Village (pairs with Vanguard, Arcane, Underworld, Luminaries, and Wilds) and Wastes (pairs with Ruin and Necropolis).
  - Build **22-card decks** across 10 customizable slots (max 2 copies per card, 1 for Legendaries).
- **Rich Tactical Combat:**
  - Castles start at **20 HP**, mana ramps up to **10** (with temporary golden mana gems spent first), up to **6 creatures per side**.
  - Free opening mulligan, keyword tooltips, combat lethal/damage previews directly on cards, red missing-mana gem previews on hover, and right-click full-screen artwork viewing with flavor text.
  - Keywords include Armor, Antimagic, Block, Charge (*Disparada*), Cultivate, Devotion, Flying, Fury, Harmless, Harvest, Heal / Quick Heal, Initiative, Longshot, Necrotic Shot, Poison, Reach, Readiness, Regeneration, Resonance, Slow, Spores, Stealth, Trade, Trample, and Vigor.
- **Two Playable Adventures:**
  - **Adventure I — From the Village to the Rift:** branch across farmlands, the Bandit Bridge / River Ford crossing, healers, merchants, and face the **Black Dragon** guarding the lesser rift.
  - **Adventure II — Under the Wastes' Sands:** cross dunes, oasis bazaars (Kharim & Lin), raiders, sandstorms, the Chinjorin dice table, two healers (Safira & Nádia), optional **Ruins Guard · Elite** encounter, and confront **Nadir, the Buried King** (2-phase boss with *Tomb Guard* tokens, *Ray of Enfeeblement*, and live combat speech bubbles).
  - **Full-HP Healers:** when arriving at a healer with full castle life, you can spend gold to permanently increase your max castle HP by 10% (min +1).
  - **Powers:** categorized into *Combat*, *Survival*, and *Economy*, with at least one Combat power guaranteed per offer.
- **Illustrated World Lore (Extras):**
  - Full-screen encyclopedia with three tabs (*The World & Rifts*, *Factions & Rebels*, *Adventures*) and right-click full-size art previews with flavor text.
- **Direct-IP Multiplayer:**
  - Host or join a 2-player duel over **24567/UDP** (ENet) on desktop builds.
- **Bilingual Support:**
  - English base codebase and UI with complete Brazilian Portuguese (`pt_BR`) localization.

## Getting Started

1. Clone or download this repository.
2. Open `project.godot` in **Godot 4.8** and wait for resource import to complete.
3. Press **F5** to launch the main menu, or download ready-to-play builds from the [Releases](https://github.com/flavw/Realmrift/releases) page:
   - **Windows:** `Realmrift.exe`
   - **Web (HTML5 / itch.io):** `realmrift-web.zip`

## Controls

- **Left-click:** select cards, creatures, abilities, and targets.
- **Right-click on any card or artwork:** view full-screen artwork with flavor text (`Esc` or click to close).
- **Enter / Numpad Enter / Numpad 0:** end turn.
- **Esc / Gear icon:** options, audio, language, and rules.
- **F11:** toggle fullscreen / windowed mode.

## Project Structure

| Path | Contents |
| --- | --- |
| `assets/art/` | Card and spell artwork (`.webp`, `1536 px` min height) |
| `assets/ui/` | Boards, frames, icons (`.svg`), menu, lore, and adventure art |
| `assets/audio/` | Music and synthesized sound effects (`.ogg`) |
| `assets/fonts/` | Bundled `Source Serif 4` font |
| `cards/` | `CardData` `.tres` resources |
| `localization/` | `pt_BR.tres` translations and English manual |
| `scenes/` | Menu, duel, deck editor, adventure, and multiplayer scenes |
| `scripts/` | Core match rules, AI, adventure logic, UI, shaders, and VFX |
| `docs/screenshots/` | Game screenshots |

## Exporting

```sh
# Windows Desktop
godot --headless --path . --export-release "Windows Desktop" builds/itch/Realmrift.exe

# Web (HTML5 / itch.io)
godot --headless --path . --export-release "Web" builds/itch/web/index.html
```

All `.webp.import` files use `compress/mode=1` (`lossy_quality=0.8`) to keep exported builds compact (~**156 MB** Windows `.exe`, ~**64 MB** Web `.zip`).

## Credits

See [CREDITS.md](CREDITS.md) for music, font, sound, and asset attributions.
