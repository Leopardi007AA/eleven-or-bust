# ELEVEN OR BUST

Arcade a round per The MFG Gambler's Jam. Scegli la manopola, raccogli monete, evita i dadi e incassa prima che il tempo scada.

## Come giocare

- **WASD / frecce**: muovi il giocatore
- **Spazio**: scatto, con ricarica
- **E**: tieni premuto sulla pedana CASH-OUT per mettere le monete in banca
- **A/D o frecce nella schermata di puntata**: scegli la manopola
- **Enter**: conferma / continua
- **R**: ricomincia
- **M**: muto
- **Esc**: pausa / riprendi
- **F1**: riduci il tremolio dello schermo
- **O**: apri le opzioni audio dal menu
- **Rotella/trascinamento**: controlla la manopola nella schermata di puntata

La manopola aumenta il valore delle monete, il numero dei dadi e la velocità dei dadi. Il round 11 è sempre impostato su 11.

## Sviluppo locale

1. Installa Godot 4.7 o successivo.
2. Apri `project.godot` in Godot.
3. Avvia il progetto con **Run Project**.

Il progetto include asset artistici e audio nella cartella `assets/`, con sorgenti, manifest e bilanciamento nella cartella `source/`. Le opzioni salvano separatamente volume musica, volume effetti e muto.

## Stato

Implementato: menu con logo, movimento nell’arena, monete, dadi rimbalzanti, timer da 25 secondi, tasca, banca, cash-out con loop audio, colpi e BUST, manopola 1–11 da tastiera o mouse, 11 round, vittoria/sconfitta, pausa, tremolio riducibile, flash e hit-stop dei colpi, particelle, animazione del giocatore, opzioni audio persistenti, testi dell’House e classifica locale persistente.

Da completare: cinque partite di playtest reale, test browser, pubblicazione su itch.io e invio alla jam. I materiali promozionali preparabili sono in `marketing/`.

## Export Web

Il preset `Web` è incluso in `export_presets.cfg`. Con Godot 4.7 o successivo:

```bash
godot --headless --path . --export-release Web build/index.html
```

Per creare lo ZIP da caricare su itch.io, comprimi il contenuto di `build/` direttamente, lasciando `index.html` nella radice dell’archivio.

## Licenza

Codice distribuito con licenza MIT. Vedi `LICENSE` e `CREDITS.md`.
