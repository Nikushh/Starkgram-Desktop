# Starkgram Desktop (Windows) — checklist

Linux split into Nikushh/Starkgram-Linux on 2026-12-29; this repo is Windows-only.

Base GPL pinnata: commit `b4ae06c3e4b9831027c863e5dbb0a70fe8b66404`
(2026-12-15), GPL-3.0, fork C++/Qt di Telegram Desktop.
Stato: `[ ]` da implementare, `[~]` presente/integrata nel codice ma non
compilata/provata su Windows e Linux, `[x]` compilata e provata su entrambi.
Nessuna funzione è `[x]` finché non è provata su Windows e Linux reali.

## A. Funzioni desktop già nella base (nome visibile: Starkgram)
- [~] Ghost Mode granulare (letto, storie, online, typing, upload, lock opzioni)
- [~] Messaggi eliminati/modificati conservati, marchi, vista cronologia
- [~] Filtri regex e shadow ban locale
- [~] StarkForward e rimozione restrizioni copia/salvataggio
- [~] Aspetto: bolle, avatar, font, icone, temi/sfondi, storie/canali simili
- [~] Menu contestuali e composer configurabili
- [~] Premium locale/Flex omessi (patch 0007: toggle rimosso, getter sempre OFF; limiti server invariati)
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
- [~] New Year mode desktop (dialogo neve/aurora + toggle; overlay in-chat da provare) (aurora/frosted/neve equivalente)
- [~] Countdown Capodanno/lunare/Nowruz equivalente desktop
      (tray/notifica, limiti dichiarati)
- [~] Streaks locali (dialogo aggiungi/ripristina entro mezzanotte) + ripristino entro mezzanotte
- [~] Login QR visibile (nativo desktop, toggle Starkgram agganciato intro, default ON), tap bandiera paese, transizioni auth fluide
- [~] Trascrizione vocali (toggle agganciato motore speech desktop, mai server se attiva) on-device senza Premium, mai server se attiva;
      modello assente dichiarato onestamente
- [~] Prevenzione azioni (conferme distruttive cronologia/album/sticker + conferma repeat >50) accidentali equivalente desktop
- [ ] Fix clipping (verifica desktop pendente: nessun hook sicuro trovato nella base, da provare su device) sfondo canale/profilo, gap riordino gifts,
      regular visual gifts visibili
- [~] Barra formattazione (toolbar flottante composer B/I/U/S/spoiler/mono/citazione/codice su tutto il testo)/font su tutto il messaggio
- [~] Invio multiplo 1–999 (da menu Ripeti, conferma >50, 0,4s; stop/progresso UI QProgressDialog): conferma >50, stop/progresso, forward mai
      ripetuti, Ghost/silent per copia, limiti flood rispettati
- [~] Sticker animati con audio (import/creazione da .webm marker in album, riproduzione; export editor nativo da provare) max esattamente 3s, creazione solo
      in-app, marker/probe rigorosi anti-video/GIF/sticker altrui
- [~] Album sticker audio (crea/rinomina/elimina/sposta/importa/riproduci/elimina sticker): sezione dedicata crea/rinomina/elimina/
      sposta, album esistente o nuovo, mai un album per sticker
- [~] Compatibilità silenziosa marker/filename vecchi + nuovi Starkgram (nome vecchio mai mostrato)
- [~] Badge profilo Starkgram (segnale recente/bio, no telemetria): proprio toggle; altri solo segnale
      recente verificato ≤15 min o marker bio Starkgram🎧
      (vecchio marker bio riconosciuto in silenzio, mai mostrato), mai falso "non sta usando"
- [~] Patch 0007: sezioni Starkgram in ordine Chat, Privacy, Sblocchi,
      Aspetto, Media, Altro con descrizioni it/en/ru e accenti red/gold;
      entry Starkgram prominente in Impostazioni e menu laterale;
      News drawer e link supporto/donazioni rimossi; eliminati barrati
      inline, testo precedente modificati barrato (solo se salvato),
      slider opacità e contorno eliminati; intro login animata
      red/gold (plane/reactor disegnati in codice, reduced motion);
      custom emoji: preview immediata da thumbnail inline + repaint;
      audit Ghost: fix online ripetuto, gate delivery report ed emoji
      Seen, offline per tutti gli account, diagnostica lock/azioni
      esplicite. Non compilata/provata su Windows/Linux.
- [~] Patch 0008: personalizzazione equivalente desktop (UI originale
      red/gold, nessun asset copiato): Chat in ordine salva/configura
      eliminati, salva/configura modifiche, traduttore/servizio/lingua,
      leggi tutto (ovunque/solo locale), Invio per inviare, secondi,
      personalizza menu, streaks, autodistruzione miei messaggi
      (15s-1g, solo ad app aperta); dialoghi configurazione con
      anteprima, icone preset+emoji custom, opacità, tinta+bordo
      toggle/colore hex/spessore, esclusioni private/canali/bot
      (segrete mai salvate: su Desktop non esistono), sbiadimento
      testo precedente; menu Starkgram/Telegram/profilo con toggle
      collegati ai menu reali + reset; Aspetto: font preset+import
      .ttf/.otf (riavvio), bolle Standard/Liquid/Trasparente/
      Smerigliato con trasparenza/colore, sfondo nelle chat
      scegli/aggiungi, badge non letti varianti con testo Starkgram
      red/gold (niente notch). Fix refusi opacità patch 0007.
      Non compilata/provata su Windows/Linux.
- [~] Patch 0009: foto profilo animate senza Premium in lista chat e
      chat (gate peer Premium rimosso nei 3 validateVideoUserpic;
      toggle Aspetto it/en/ru red/gold default ON; PowerSaving
      animazioni o toggle OFF = foto statica, nessun download video);
      cartelle illimitate senza Premium (limite client rimosso;
      entro limite server sincronizzate, oltre = locali Starkgram
      id negativi per account, persistenti, mai inviate, niente
      link condivisione, ordine locale in coda; chat per cartella
      resta limite esistente); toolbar formattazione rifatta
      B/I/U/S/spoiler/mono/citazione/codice red/gold con tooltip
      it/en/ru, stato attivo, pulsante ✕ con stato dismissed,
      toggle live senza riavvio, niente duplicati; pannello album
      sticker audio chiudibile Back/Close/Esc, parent finestra,
      stile red/gold. Non compilata/provata su Windows/Linux.
- [~] Patch 0010: sticker audio creazione completa desktop —
      pulsante Crea in Impostazioni e negli album, import
      audio/video o registrazione microfono (auto-stop 3s),
      ritaglio inizio con durata max esattamente 3s, anteprima,
      salvataggio in album scelto; encoding in-app FFmpeg
      VP9 512x512 disco red/gold + Opus, marker
      STARKGRAM_AUDIO=1; picker ♪ in chat (toggle sticker
      audio) con invio tramite anteprima invia-file normale,
      doppio click o Invia; toggle Starkgram rossi red/gold
      (mai verde tema); label dialoghi mai troncate (griglia
      2 colonne, larghezza minima testo intero, lista wrap).
      Limiti: invio come documento .webm starkgram-audio-sticker.webm
      (anteprima interna dalla patch 0017).
      Non compilata/provata su Windows/Linux.
- [~] Patch 0011: audit impostazioni — funzioni complesse e righe
      valore cycle-on-tap sostituite da pagine dedicate ordinate
      (anteprima, righe/slider/opzioni, reset): reazioni, menu
      contestuale, campo messaggio, menu laterale, categorie
      salvataggio, canali simili, conferme, webview, dimensione
      messaggi, pulsante canale, servizio traduzione, autodistruzione,
      ID peer, invio senza suono, icona app, angoli avatar; slider
      opacità/contorno solo nella pagina eliminati (con reset, come
      modifiche/vetro/badge); toggle semplici restano inline;
      etichette intere con wrap, nessun valore a destra troncato;
      switch rossi red/gold anche su toggle diretti/filtri/ghost/
      collapsible; sezioni ordinate; pagina Font con import per
      primo, anteprima e reset, preset dopo; 77 nuove chiavi it/en/ru.
      Non compilata/provata su Windows/Linux.
- [~] Patch 0012: foto/video in arrivo a tempo o visualizzazione
      singola riutilizzabili — riapribili più volte dopo la visione
      e salvabili in file/galleria (bypass solo per questi media di
      restrizioni salvataggio/download/screenshot nel viewer);
      dopo la visione, **Burn — elimina definitivamente** nel menu
      del viewer e nel menu contestuale, con conferma: rimuove solo
      cache locale, cronologia salvata Starkgram (eliminati/modifiche)
      e messaggio locale, con tombstone locale (max 2000) così non
      ricompare dopo riavvio; nessuna cancellazione server/altra
      persona, copie già salvate restano. Toggle impostazioni
      red/gold it/en/ru (default on). Esclusi: media a pagamento
      (mai sbloccati), vocali/video rotondi, in uscita; chat segrete
      su Desktop non esistono (nulla da sbloccare). Apertura segna
      comunque letto lato server (salvo Ghost Mode); cancellazione
      server/auto-delete chat può comunque rimuovere il messaggio.
      Non compilata/provata su Windows/Linux.
- [~] Patch 0015: foto/video timer/1-visual — azione esplicita
      «Distruggi e segna come vista» in viewer e menu contestuale
      (segna vista al mittente bypassando Ghost solo per quell'item,
      tombstone + purge cache/cronologia salvata, segnaposto
      distrutta in bolla anche dopo riavvio e con salvataggio
      eliminati attivo; riapertura segnaposto mai overlay nero).
      Niente emoji Burn.
- [~] Patch 0016: barra formattazione + bottone sticker audio ♪
      in un unico contenitore con scroll orizzontale dentro la
      scheda chat (finestre strette scorrono, non sbordano);
      colori = area compose del tema (historyComposeAreaBg/Fg,
      aggiornati a cambio tema), oro solo bordo; posizionamento
      a eventi resize/move/show/focus/palette, via polling 250ms.
      Spoiler toolbar simbolo ◐, niente emoji.
- [~] Patch 0017: sticker audio in chat — click su documento
      starkgram-audio-sticker.webm (solo match filename + marker
      su file/byte già scaricati, nessun probe sugli altri webm)
      riproduce l'audio col player interno; anteprima album e
      creazione col player interno, mai player di sistema; invio
      resta documento .webm (attributo sticker rischioso, non
      falsificato). Dialog album responsivo: niente minimumWidth
      640, 1 colonna sotto 560px, scroll area di sicurezza,
      bottoni tutti raggiungibili; righe album ▸/♪.
- [~] Patch 0018: pagine ShowOrderedConfig con anteprima live
      (check/combo/slider/opzioni, opzioni non chiudono più il
      dialog); variante badge ridipinge subito la lista chat;
      save() degli slider debounced ~300ms con flush a chiusura
      dialog/app (le altre scritture restano immediate, tombstone
      inclusa); impostazioni applicate live e persistite.
- [~] Patch 0019: consumo — avatar animati solo visibili con
      tetto 32 reader per lista (PowerSaving già rispettato),
      brush/penna vetro in cache ricostruiti solo a cambio
      impostazioni vetro.
- [~] Patch 0020: profilo — riga Starkgram dopo ID (badge solo
      con segnale recente verificato ≤15min o marker bio, mai
      falso positivo da segnale vecchio; bio reale letta, marker
      riconosciuto ma non mostrato in bio) e riga Serie locale
      collegata al peer id (click apre Streaks e crea il legame;
      voci nome esistenti non migrate); stessa riga badge per
      gruppi/canali/bot. Restyle cover/azioni/tab profilo NON
      fatto: troppo invasivo senza compilazione, dichiarato.
      Emoji UI 🎧/📁/👁/🔥 rimosse (♪/▸/◐/testo); marker bio e
      sticker riconosciuti ma non mostrati; preset marchio
      eliminati scelti dall'utente invariati.
- [~] Patch 0022: menu header chat (pulsante … vicino a
      foto/nome, canale/gruppo/privata/bot) in stile Leadgram:
      righe icona outline + testo a sinistra in ordine Leadgram
      (archivia/ripristina con stato reale, copia ID chat, cerca,
      silenzia/riattiva con stato reale, apri profilo, invia un
      regalo, traduzione, segna come letto), poi sottomenu
      Starkgram e TUTTE le azioni già presenti (topic, vai
      all'inizio, canale collegato, gestione, storie, boost,
      sondaggio, todo, sfondo, discussione, esporta, segnala,
      cancella, elimina miei messaggi, elimina/esci) senza
      perderne nessuna; separatore + Personalizza menu in fondo
      (anche nel menu profilo), dialog esistente funzionante con
      nuova riga Cerca on/off; etichette it/en/ru, icone
      st::menuIcon* esistenti, niente emoji. Voci con funzione
      non attiva (regalo, traduzione) restano nascoste dai loro
      guard reali; Ghost è globale per account (drawer/
      impostazioni), nessuna riga per-chat finta; traccia online
      non esiste su desktop, non aggiunta. Non compilata/provata
      su Windows/Linux.
- [~] Patch 0023: traduci intere chat gratuita (niente gate
      Premium locale, niente attesa riconoscimento lingua): voce
      sempre presente in menu header chat e menu profilo
      (privata/gruppo/canale/bot), attiva/disattiva per-chat,
      accende anche il toggle globale Lingua se spento, lingua
      target dalle impostazioni traduzione, provider scelto
      (Telegram di default, nessun relay terzo aggiunto),
      originale/tradotto dalla barra; barra deterministica
      quando attiva per-chat (anche senza offerta lingua e con
      globale spento, click riaccende), nascosta se disattivata
      o flag sconosciuto senza offerta (0024); errore chiaro
      una volta per chat se il server rifiuta (senza Premium
      può succedere, originale mostrato). Fix crash
      ChooseTranslateTo con lista skip vuota. Profilo proprio
      come iOS adattato desktop: azioni foto/storia/Modifica
      sempre sul proprio profilo (non solo da Storie),
      cover/avatar e tab Post/storie/album/media upstream,
      dettagli in ordine pill Starkgram #ID (click copia ID),
      cellulare, username con QR, bio, poi badge/serie.
      Niente branding Leadgram, niente funzioni finte.
      Non compilata/provata su Windows/Linux.
- [~] Patch 0024: menu vetro header chat/gruppo/canale/bot e
      menu profilo seguono le impostazioni vetro bolle
      (velo opacità 0.82–0.97 da trasparenza; blur vero del
      backdrop richiede compositor/lib_ui, limite dichiarato);
      nota vetro it/en/ru aggiornata. Audit parità iOS
      0053–0056 vs Desktop 0015–0024 nel report: login
      animato 0021, menu header 0022+0024, timer/distruggi
      0015, scroll/colori barra composer 0016, sticker
      audio click/album 0017, anteprime live 0018, calore
      0019, profilo/badge/serie 0020+0023, citazione
      eliminato 0014, badge non letti red/gold 0008
      (equivalente desktop del notch), emoji generiche
      rimosse (marker bio silenzioso a parte).
- [~] Patch 0025: menu messaggio (tasto destro, entrambi i
      builder) senza voci Starkgram sparse: sotto «Seleziona»
      una sola voce «Starkgram» (icona ghost) con sottomenu
      vetro/tema (velo come 0024) righe icona+testo con tutte
      le funzioni Starkgram attivate e applicabili a quel
      messaggio, ognuna col suo toggle/gate e azione invariata:
      dettagli, nascondi, ripeti + invio multiplo, Message
      Shot sul singolo messaggio (stessa box della selezione,
      gate showMessageShot), cronologia modifiche, messaggi
      utente, leggi fino a qui, distruggi media timer,
      crea filtro dal testo selezionato. Rispetta la
      personalizzazione «Sottomenu Starkgram»; nessuna
      funzione applicabile = voce disabilitata con motivo
      it/en/ru nel sottomenu. Traduci messaggio resta voce
      nativa Telegram dov'era. Non compilata/provata.
- [~] Bottone Controlla aggiornamenti: solo al tocco, API pubblica
      GitHub Releases, confronto build, stati localizzati,
      download asset Windows/Linux senza installazione silenziosa

## Icona
- [~] Logo Starkgram fornito da Emanuele in
      `assets/starkgram-logo.jpg` (emblema + lettering);
      icone desktop derivate in `assets/icon/` (PNG 16–1024, `.ico`
      Windows), crop centrato sull'emblema perché il lettering è
      illeggibile a piccole dimensioni. Collegata a icon256.ico/png Windows/Linux in patch 0001; e, in una patch iOS successiva, all'icona iOS.

## Regole
- Nome visibile: **Starkgram** ovunque. Patch 0004 rinomina anche
  file/cartelle/classi/chiavi interni in Starkgram*;
  i vecchi nomi restano solo in righe licenza/attribuzione, URL di
  provenienza e compatibilità silenziosa (marker sticker/bio,
  deep-link e migrazione settings/database/lingue: legge i vecchi
  file, scrive i nuovi).
- Attribuzione legale GPL mantenuta in `UPSTREAM.md` e nel footer README.
- Build solo manuali (`workflow_dispatch`), release
  `starkgram-desktop-build-<n>-by-nikush`.
- Credenziali Telegram solo secrets CI, mai in repo/log.
