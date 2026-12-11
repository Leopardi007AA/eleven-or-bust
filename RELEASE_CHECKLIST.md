# Release checklist — ELEVEN OR BUST

Updated December 7, 2026. Repository-side technical work and prepared materials are complete; tests, playtests and external account operations must still be performed manually.

## Repository and project

- [x] Public GitHub repository
- [x] MIT license included
- [x] `project.godot` with main scene
- [x] MVP scene and script present
- [x] README with English controls and instructions
- [x] `CREDITS.md` with asset provenance, font and licenses
- [ ] Final anonymous repository review

## Gameplay MVP

- [x] Initial menu
- [x] WASD / arrow movement
- [x] Coins and pocket
- [x] Bouncing dice and collisions
- [x] 25-second timer
- [x] `E` cash-out with progress bar
- [x] Bank and pocket loss
- [x] Three hits and BUST
- [x] Dial 1–11 with keyboard, wheel and drag controls
- [x] Eleven rounds with round 11 locked to 11
- [x] Victory and defeat
- [x] Dash, pause, restart and reduced shake
- [x] Visual feedback, animation and local high scores
- [x] Parametric balance in `source/balance.csv`
- [ ] Balance validation with five real playtest sessions

## Assets and polish

- [x] Idle, run and hurt player sprites
- [x] Coins, dice, cash-out pad, floor and wall
- [x] Dial, needle, indicators and cash-out bar
- [x] Four cabinet break stages
- [x] Logo and final screens
- [x] Confetti and shard particles
- [x] Sound effects, including cash-out loop and UI selection
- [x] Music variation linked to the dial (OGG, looping, starts on first click/key for web autoplay)
- [x] Persistent music/SFX volume options and mute
- [x] Pixel font with license included
- [x] Text loaded from `assets/text.txt`
- [x] Main Piskel sources and audio manifest
- [ ] Original BeepBox URLs: unavailable because the loops were created outside BeepBox
- [x] `CREDITS.md` updated with declared provenance

## Web and itch.io materials

- [x] Godot Web preset
- [x] Previous Web export completed locally
- [x] `index.html` at the previous ZIP root
- [x] Previous ZIP integrity checked
- [x] 630×500 cover in `marketing/itch-cover-630x500.png`
- [x] Four promotional images in `marketing/screenshot-01.png`–`screenshot-04.png`
- [x] Compact GIF in `marketing/gameplay-preview.gif` below 3 MB
- [x] Description, controls, credits and GitHub link documented
- [x] Updated Web build generated locally
- [ ] Manual Chrome test
- [ ] Manual Firefox test
- [ ] Create itch.io page
- [ ] Upload ZIP as a playable HTML project
- [ ] Add cover, screenshots and GIF to the page
- [ ] Set visibility for the jam deadline
- [ ] Submit the project to the jam

## After submission

- [ ] Complete any Hack Club form received by email
- [ ] Verify identity and prize requirements, if applicable
- [ ] Use the 24-hour post-deadline window only for bug fixes
- [ ] Do not add new features after the file lock

## Promotional-material note

The files in `marketing/` are deterministic compositions made from the project assets already included in the repository. Replace them with real runtime captures before publishing if the jam explicitly requires screenshots of the running build.

## Pending before submission (not done yet)

- [ ] Resolve asset provenance with the jam rules (no generative AI): redo or replace art/audio by hand, or get a written ruling from the organizers, then update `CREDITS.md` truthfully
- [ ] Run the game in Godot 4.7 and check for script errors after the latest `main.gd` edits
- [ ] Re-export for Web and test on Chrome and Firefox (music starts after first click, loop works, SFX overlap)
- [ ] Replace `marketing/` images with real in-game captures
