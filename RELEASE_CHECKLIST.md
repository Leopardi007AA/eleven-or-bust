# Release checklist — ELEVEN OR BUST

Aggiornata il 7 dicembre 2026. Le modifiche tecniche e i materiali preparabili nel repository sono completati; test, playtest e operazioni su account esterni restano volutamente da eseguire manualmente.

## Repository e progetto

- [x] Repository GitHub pubblico
- [x] Licenza MIT presente
- [x] `project.godot` con scena principale
- [x] Scene e script MVP presenti
- [x] README con controlli e istruzioni
- [x] `CREDITS.md` con provenienza asset, font e licenze
- [ ] Verifica anonima finale del repository

## Gameplay MVP

- [x] Menu iniziale
- [x] Movimento WASD / frecce
- [x] Monete e tasca
- [x] Dadi rimbalzanti e collisioni
- [x] Timer da 25 secondi
- [x] Cash-out con `E` e barra di avanzamento
- [x] Banca e perdita della tasca
- [x] Tre colpi e BUST
- [x] Manopola 1–11 con tastiera, rotella e trascinamento
- [x] Undici round e round 11 bloccato a 11
- [x] Vittoria e sconfitta
- [x] Scatto, pausa, ricomincia e riduzione tremolio
- [x] Feedback visivo, animazioni e classifica locale
- [x] Bilanciamento parametrico in `source/balance.csv`
- [ ] Validazione del bilanciamento con cinque partite reali

## Asset e rifinitura

- [x] Sprite giocatore idle, run e hurt
- [x] Monete, dadi, pedana, pavimento e muro
- [x] Manopola, lancetta, indicatori e barra cash-out
- [x] Cabinato con quattro stadi di rottura
- [x] Logo e schermate finali
- [x] Particelle di confetti e frammenti
- [x] Effetti sonori, inclusi loop cash-out e selezione
- [x] Musica con variazione legata alla manopola
- [x] Opzioni volume musica/effetti e muto persistente
- [x] Font pixel con licenza inclusa
- [x] Testi caricati da `assets/text.txt`
- [x] Sorgenti Piskel principali e manifest audio
- [ ] URL BeepBox originali: non disponibili, perché i loop sono stati creati fuori da BeepBox
- [x] `CREDITS.md` aggiornato con la provenienza dichiarata

## Web e materiali itch.io

- [x] Preset Web Godot
- [x] Export Web precedente verificato localmente
- [x] `index.html` nella radice dello ZIP precedente
- [x] ZIP precedente testato con `unzip -t`
- [x] Copertina 630×500 in `marketing/itch-cover-630x500.png`
- [x] Quattro immagini promozionali in `marketing/screenshot-01.png`–`screenshot-04.png`
- [x] GIF compatta in `marketing/gameplay-preview.gif` sotto 3 MB
- [x] Descrizione, controlli, crediti e link GitHub documentati nel repository
- [x] Nuova build Web del commit corrente
- [ ] Test manuale su Chrome
- [ ] Test manuale su Firefox
- [ ] Creare pagina itch.io
- [ ] Caricare ZIP come progetto HTML giocabile nel browser
- [ ] Inserire copertina, screenshot e GIF nella pagina
- [ ] Impostare la visibilità secondo la scadenza
- [ ] Inviare il progetto alla jam

## Dopo l’invio

- [ ] Compilare eventuale modulo Hack Club ricevuto via email
- [ ] Verificare identità e requisiti premio, se applicabili
- [ ] Usare le 24 ore post-scadenza solo per bug fix
- [ ] Non aggiungere nuove funzioni dopo il blocco dei file

## Nota sui materiali promozionali

I materiali in `marketing/` sono composizioni statiche deterministiche ottenute dagli asset già inclusi nel progetto. Prima della pubblicazione è preferibile sostituirli con catture runtime reali se la jam o itch.io le richiedono esplicitamente.
