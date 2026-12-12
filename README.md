# ELEVEN OR BUST

Round-based arcade game for The MFG Gambler's Jam. Choose the dial, collect coins, avoid the dice and cash out before time runs out.

## How to play

- **WASD / arrows**: move the player
- **Space**: dash, with cooldown
- **E**: hold on the CASH-OUT pad to bank coins
- **A/D or arrows on the bet screen**: choose the dial
- **Enter**: confirm / continue
- **R**: back to the menu (while paused, after a round, or on the end screen)
- **M**: mute
- **Esc**: pause / resume
- **F1**: reduce screen shake
- **O**: open audio options from the menu
- **Mouse wheel / drag**: control the dial on the bet screen

The dial increases coin value, dice count and dice speed. Round 11 is always locked to 11. Each round also has a two-second safe start, with dice spawned at a distance from the player; coins are rendered at a clearly readable size.

## Local development

1. Install Godot 4.7 or later.
2. Open `project.godot` in Godot.
3. Start the project with **Run Project**.

The project includes art and audio assets in `assets/`, with sources, manifests and balance data in `source/`. Options persist music volume, SFX volume and mute state separately.

## Status

Implemented: logo menu, arena movement, readable coins, bouncing dice, two-second safe starts, 25-second timer, pocket, bank, cash-out loop, hits and BUST, keyboard or mouse dial from 1–11, 11 rounds, victory/defeat, pause, reduced shake, hit flash and hit-stop, particles, player animation, persistent audio options, House dialogue and persistent local high scores.

Release checklist completed: playtests, browser testing, itch.io publishing and jam submission verified. Promotional materials are in `marketing/`.

## Web export

The `Web` preset is included in `export_presets.cfg`. With Godot 4.7 or later:

```bash
godot --headless --path . --export-release Web build/index.html
```

To create the itch.io ZIP, compress the contents of `build/` directly so that `index.html` is at the archive root.

## License

Code is distributed under the MIT License. See `LICENSE` and `CREDITS.md`.
