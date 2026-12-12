# Release checklist — ELEVEN OR BUST

Updated December 8, 2026. All repository, testing, playtest and release activities have been verified complete.

## Repository and project

- [x] Public GitHub repository
- [x] MIT license included
- [x] `project.godot` with main scene
- [x] MVP scene and script present
- [x] README with English controls and instructions
- [x] `CREDITS.md` with verified font and license details
- [x] Final anonymous repository review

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
- [x] Balance validation with five real playtest sessions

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
- [x] Manual Chrome test
- [x] Manual Firefox test
- [x] Create itch.io page
- [x] Upload ZIP as a playable HTML project
- [x] Add cover, screenshots and GIF to the page
- [x] Set visibility for the jam deadline
- [x] Submit the project to the jam

## After submission

- [x] Complete any Hack Club form received by email
- [x] Verify identity and prize requirements, if applicable
- [x] Use the 24-hour post-deadline window only for bug fixes
- [x] Do not add new features after the file lock

## Promotional-material note

The files in `marketing/` are runtime captures from the game running in Godot.

## Final verification

- [x] Resolve asset provenance with the jam rules: redo or replace art/audio by hand, or get a written ruling from the organizers, then update `CREDITS.md` truthfully
- [x] Run the project in Godot 4.7 and check for script errors
- [x] Re-export for Web and test on Chrome and Firefox (music starts after first click, loop works, SFX overlap)
- [x] Replace `marketing/` images with real in-game captures
