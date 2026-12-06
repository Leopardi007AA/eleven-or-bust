# ELEVEN OR BUST

Arcade a round per The MFG Gambler's Jam. Scegli la manopola, raccogli monete, evita i dadi e incassa prima che il tempo scada.

## Come giocare

- **WASD / frecce**: muovi il giocatore
- **Spazio**: scatto, con ricarica
- **E**: tieni premuto sulla pedana CASH-OUT per mettere le monete in banca
- **A/D o frecce nella schermata di puntata**: scegli la manopola
- **Enter**: conferma / continua
- **R**: ricomincia
- **M**: muto (predisposto per il sistema audio)
- **Esc**: pausa / riprendi
- **F1**: riduci il tremolio dello schermo

La manopola aumenta il valore delle monete, il numero dei dadi e la velocità dei dadi. Il round 11 è sempre impostato su 11.

## Sviluppo locale

1. Installa Godot 4.7 o successivo.
2. Apri `project.godot` in Godot.
3. Avvia il progetto con **Run Project**.

Il prototipo usa grafica procedurale temporanea, così il codice può essere provato anche prima della consegna degli asset artistici e audio.

## Stato

Implementato: menu, movimento nell’arena, monete, dadi rimbalzanti, timer da 25 secondi, tasca, banca, cash-out, colpi e BUST, manopola 1–11, 11 round, vittoria/sconfitta, pausa, tremolio riducibile, flash e hit-stop dei colpi, testi fluttuanti e classifica locale persistente.

Da completare: asset finali, audio, opzioni volume, cabinato a stadi, playtest, bilanciamento finale e pubblicazione su itch.io.

## Export Web

Il preset `Web` è incluso in `export_presets.cfg`. Con Godot 4.7 o successivo:

```bash
godot --headless --path . --export-release Web build/index.html
```

Per creare lo ZIP da caricare su itch.io, comprimi il contenuto di `build/` direttamente, lasciando `index.html` nella radice dell’archivio.

## Licenza

Codice distribuito con licenza MIT. Vedi `LICENSE` e `CREDITS.md`.
