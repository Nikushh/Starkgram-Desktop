# Starkgram Desktop (Windows + Linux) — checklist

Base pinnata: AyuGram Desktop `dev` `b4ae06c3e4b9831027c863e5dbb0a70fe8b66404`
(2026-12-15), GPL-3.0, fork C++/Qt di Telegram Desktop.
Stato: `[ ]` da implementare, `[~]` presente/integrata nel codice ma non
compilata/provata su Windows e Linux, `[x]` compilata e provata su entrambi.
Nessuna funzione è `[x]` finché non è provata su Windows e Linux reali.

## A. Funzioni AyuGram Desktop già nella base (rinomina visibile Starkgram)
- [~] Ghost Mode granulare (letto, storie, online, typing, upload, lock opzioni)
- [~] Messaggi eliminati/modificati conservati, marchi, vista cronologia
- [~] Filtri regex e shadow ban locale
- [~] StarkForward (ex AyuForward) e rimozione restrizioni copia/salvataggio
- [~] Aspetto: bolle, avatar, font, icone, temi/sfondi, storie/canali simili
- [~] Menu contestuali e composer configurabili
- [~] Premium locale lato client (limiti server invariati)
- [~] Message Shot
- [~] Riduzione attività di rete
- [~] Traduttore, streamer mode, sponsorizzati nascosti
- [~] ID peer, secondi timestamp, conteggio inoltri, Zalgo, reazioni nascoste
- [~] Conferme invio, dettagli/nascondi/ripeti messaggio, sticker recenti
- [~] Webview bot, pulsante canale, scorciatoie admin, GIF loop/seek

## B. Originali Starkgram iOS da portare su desktop
- [~] Categorie salvataggio eliminati/modificati: private/bot/gruppi/
      supergruppi/canali/bloccati/propri; OFF = gate a monte, niente cache
- [~] Persistenza cronologia (SQLite base, nessuna eviction trovata): nessuna eviction/TTL/cap automatica,
      eliminazione solo manuale, sopravvive chiusura/riavvio
- [~] Fix download anti-stall (latch auto-download): gate decide solo avvio, mai interrompe/
      riavvia download approvato
- [~] Cronologia salvata per chat in Dati/cache: sezioni private/bot/
      gruppi/supergruppi/canali (+bloccati/propri/sconosciuti),
      elimina singolo o tutti di quella chat
- [~] Menu Starkgram (sezioni esistenti ricercabili + Starkgram it/en/ru; ricerca in lingua attiva) con ricerca funzione; lingua = lingua
      Telegram, it/en/ru completi (italiano primo), fallback inglese
- [ ] New Year mode desktop (aurora/frosted/neve equivalente)
- [ ] Countdown Capodanno/lunare/Nowruz equivalente desktop
      (tray/notifica, limiti dichiarati)
- [ ] Streaks locali + ripristino entro mezzanotte
- [ ] Login QR visibile, tap bandiera paese, transizioni auth fluide
- [ ] Trascrizione vocali on-device senza Premium, mai server se attiva;
      modello assente dichiarato onestamente
- [ ] Prevenzione azioni accidentali equivalente desktop
- [ ] Fix clipping sfondo canale/profilo, gap riordino gifts,
      regular visual gifts visibili
- [ ] Barra formattazione/font su tutto il messaggio
- [~] Invio multiplo 1–999 (da menu Ripeti, conferma >50, 0,4s; stop/progresso UI da completare): conferma >50, stop/progresso, forward mai
      ripetuti, Ghost/silent per copia, limiti flood rispettati
- [ ] Sticker animati con audio max esattamente 3s, creazione solo
      in-app, marker/probe rigorosi anti-video/GIF/sticker altrui
- [ ] Album sticker audio: sezione dedicata crea/rinomina/elimina/
      sposta, album esistente o nuovo, mai un album per sticker
- [~] Compatibilità marker/filename vecchi AyuGram + nuovi Starkgram
- [~] Badge profilo Starkgram (segnale recente/bio, no telemetria): proprio toggle; altri solo segnale
      recente verificato ≤15 min o marker bio Starkgram🎧
      (vecchio AyuGram🎧 riconosciuto), mai falso "non sta usando"
- [~] Bottone Controlla aggiornamenti: solo al tocco, API pubblica
      GitHub Releases, confronto build, stati localizzati,
      download asset Windows/Linux senza installazione silenziosa

## Icona
- [~] Logo Starkgram fornito da Emanuele in
      `assets/starkgram-logo-source.jpg` (emblema + lettering);
      icone desktop derivate in `assets/icon/` (PNG 16–1024, `.ico`
      Windows), crop centrato sull'emblema perché il lettering è
      illeggibile a piccole dimensioni. Collegata a icon256.ico/png Windows/Linux in patch 0001; e, in una patch iOS successiva, all'icona iOS.

## Regole
- Nome visibile: **Starkgram** ovunque. Identificatori interni/chiavi
  impostazioni possono restare `Ayu*` se rinominarli rischia perdita dati;
  va dichiarato, non nascosto.
- Attribuzioni AyuGram Desktop/Telegram e licenza GPL mantenute.
- Build solo manuali (`workflow_dispatch`), release
  `starkgram-desktop-build-<n>-by-nikush`.
- Credenziali Telegram solo secrets CI, mai in repo/log.
