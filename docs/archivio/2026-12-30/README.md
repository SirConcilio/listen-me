# Astrobeat · progetto musicale scolastico

**Ultima release Astrobeat:** [0.3.1 Lunar](https://github.com/SirConcilio/listen-me/releases/tag/Astrobeat_v0.3.1), versione di test dell’interfaccia. La patch Ritmora v0.2.2 resta nella sezione delle release precedenti. Lo sviluppo dei requisiti scolastici è tracciato nella [issue #2](https://github.com/SirConcilio/listen-me/issues/2).

## Astrobeat 0.3 · integrazione con Ritmora v0.2.2

Il [software Astrobeat aggiornato](astrobeat-ritmora/README.md) riprende la grafica della base scolastica e include le funzioni della release Ritmora v0.2.2. La [guida XAMPP](astrobeat-ritmora/README.md#installazione-con-xampp) spiega come importare uno schema nuovo o aggiornare il database Ritmora esistente.

La versione scolastica di Listen Me si chiama **Astrobeat**. L’applicazione PHP e MariaDB per XAMPP è in [astrobeat/](astrobeat/README.md). Il [database importabile in phpMyAdmin](astrobeat/database.sql) conserva account, classi dichiarate, playlist, associazioni brano–artista e voti.

Il catalogo comprende quattro tracce dimostrative originali riproducibili. Ogni studente può avere una playlist e un voto per brano. Le preferenze di scuola e classe contano gli studenti distinti per genere, con almeno tre studenti per risultato. Il backend è stato collaudato con PHP 8.4 e MariaDB 11.8. L’installazione su Windows e la verifica su smartphone fisico restano da completare.

## Sviluppo collaborativo — requisiti Astrobeat

Per studenti, collaboratori e docente: [requisiti funzionali, modello dati, criteri di verifica e divisione del lavoro](docs/requisiti-collaborativi-astrobeat.md). Aggiornamento del 3 dicembre 2026: accesso Google scolastico (@forapps), URL YouTube, feed RSS, collegamenti musica–materie e contributi al catalogo. Sono requisiti da implementare o integrare, non una dichiarazione di funzionalità già disponibili.

## Ritmora · release precedenti

<p align="center">
  <img src="assets/readme/banner.webp" alt="Ritmora · Musica, radio e community" width="1180">
</p>

<p align="center">
  <a href="https://github.com/SirConcilio/listen-me/releases/tag/v0.2.2"><strong>Scarica la patch v0.2.2</strong></a>
  · <a href="CHANGELOG.md"><strong>Cronologia</strong></a>
  · <a href="https://github.com/SirConcilio/listen-me/issues/1"><strong>Checklist</strong></a>
</p>

## Stato del progetto

| Area | Stato attuale |
| --- | --- |
| Patch v0.2.2 | **Disponibile** su GitHub · richiede un’installazione v0.2.1 |
| Player e coda | **Verificati in locale** dal proprietario |
| Collaudo | **Da completare** su smartphone e per ruoli, inviti e privacy |

```mermaid
flowchart TD
    accTitle: Stato e prossime tappe di Ritmora
    accDescr: Patch v0.2.2 disponibile. Player e coda verificati in locale. Smartphone e permessi da collaudare. Demo scolastica da preparare.
    A["Patch v0.2.2 disponibile"]
    B["Player e coda verificati in locale"]
    C["Smartphone e permessi da collaudare"]
    D["Demo scolastica da preparare"]
    A --> B
    A --> C
    B --> D
    C --> D

    style A fill:#dcfce7,stroke:#15803d,color:#14532d
    style B fill:#dcfce7,stroke:#15803d,color:#14532d
    style C fill:#fef3c7,stroke:#b45309,color:#78350f
    style D fill:#e0e7ff,stroke:#4f46e5,color:#312e81
```

Piattaforma musicale social per un progetto scolastico, sviluppata in PHP, JavaScript e MySQL/MariaDB con XAMPP e phpMyAdmin. Il repository conserva il nome listen-me.

## Progettazione scolastica del database

Appunti e specifica didattica del 1 dicembre 2026: [modello concettuale E/R, schema logico e guida SQL](docs/progettazione-scolastica/README.md) · [script SQL con dati fittizi e query](docs/progettazione-scolastica/schema-e-query.sql).

Obiettivo: analizzare le preferenze musicali degli studenti e della scuola; nel modello proposto ogni utente può possedere al massimo una playlist. Questa documentazione non modifica la release v0.2.2 né il suo database operativo.

## Versione corrente: v0.2.2 — Social, Compact Player & Quick Search

Aggiornamento del 28 novembre 2026. L'utente ha confermato il funzionamento del player persistente e della coda in v0.2, ha riferito esito positivo delle correzioni v0.2.1 e ha approvato la v0.2.2. Il collaudo su smartphone è rimandato. La [release v0.2.2](https://github.com/SirConcilio/listen-me/releases/tag/v0.2.2) è pubblicata con il pacchetto `Ritmora_v0.2.2_patch.zip`.

### Funzionalità

- Player persistente durante la navigazione interna, coda e riproduzione playlist; video YouTube visibile, player compatto ed espandibile e barra audio/radio ridotta.
- Ricerca unificata fra libreria interna e YouTube Data API v3; salvataggio con un clic o automatico all'aggiunta a preferiti e playlist, recupero dei metadati disponibili e controllo dei duplicati per video.
- Preferenze per artisti, album e generi, catalogo esteso, community della classe, playlist, gruppi, note, valutazioni e classifiche separate.
- Ruoli studente e professore con controlli lato server. Professore in sola lettura per contenuti condivisi e statistiche aggregate; invito monouso associato all'email, valido 24 ore, generato localmente tramite `CREA_INVITO_PROFESSORE.bat`. La verifica dell'identità del destinatario resta a carico del referente.
- Radio italiane e internazionali con HLS.js, inclusa Radio DEEJAY; integrazione YouTube mantenuta.

### Installazione e aggiornamento

La patch `Ritmora_v0.2.2_patch.zip` richiede un'installazione v0.2.1 funzionante. Effettuare un backup dei file e del database, estrarre nella cartella `C:\xampp\htdocs\ritmora`, sovrascrivere i file della patch conservando configurazioni personali, avviare Apache/MySQL e aprire `http://localhost/ritmora/` con Ctrl+F5. Nessuna ulteriore migrazione per v0.2.2.

Per aggiornare da v0.1.6 applicare prima v0.2 Beta e `AGGIORNA_DATABASE_02.bat`, poi v0.2.1 e `AGGIORNA_DATABASE_021.bat`. Per una nuova installazione serve prima un pacchetto completo compatibile. Le patch non sono autonome. Non pubblicare `music-config.local.php`, credenziali, inviti o dati reali.

### Stato e prossimi obiettivi

- [x] Avvio locale e ricerca YouTube confermati dall'utente.
- [x] Player persistente e coda confermati dall'utente.
- [x] Correzioni a playlist e gruppi: riscontro positivo dell'utente dopo v0.2.1.
- [x] Player compatto, ricerca unificata e libreria automatica implementati; v0.2.2 approvata dall'utente.
- [ ] Collaudo specifico su smartphone, rimandato.
- [ ] Test sistematici di permessi, scadenza e riutilizzo inviti, privacy e regressioni MySQL.
- [ ] Verifica di tutte le emittenti e dei video incorporabili.
- [ ] Completare il modello ER: attributi profilo, discografie e separazione fra classi; migliorare correzione dei metadati.
- [ ] Definire statistiche degli ascolti esterni nel rispetto dei consensi e delle condizioni API; gli ascolti YouTube e radio non contribuiscono attualmente alle statistiche personali.
- [ ] Verificare termini, licenze e aggiornamento periodico dei metadati API prima della pubblicazione online.

I controlli sintattici PHP/JavaScript e di integrità degli ZIP sono riportati nelle conversazioni di sviluppo; non costituiscono un collaudo indipendente completo. Consultare [CHANGELOG.md](CHANGELOG.md), [release](https://github.com/SirConcilio/listen-me/releases) e [checklist](https://github.com/SirConcilio/listen-me/issues/1).

---

## Documentazione storica (v0.1.6 e precedenti)

## v0.1.6 – Music & Radio Update

Stato al 28 novembre 2026: l'utente ha confermato il funzionamento della ricerca YouTube e l'installazione dell'aggiornamento HLS. Il pacchetto v0.1.6 è una patch per l'installazione esistente, non una nuova installazione autonoma. Il pacchetto `Ritmora_v0.1.6_HLS_patch.zip` è disponibile nella [release v0.1.6](https://github.com/SirConcilio/listen-me/releases/tag/v0.1.6).

- Ricerca di brani reali tramite YouTube Data API v3 e player ufficiale incorporato.
- Selezione di 14 radio italiane e internazionali prevista dall'aggiornamento, tra cui Radio DEEJAY, Radio 105, RTL 102.5, RDS e stazioni pop, K-Pop e J-Pop.
- Supporto HLS.js con caricamento automatico della libreria, gestione degli errori e correzione delle restrizioni di connessione. La riproduzione può dipendere da CORS, disponibilità e restrizioni geografiche.
- Restyling dell'interfaccia, miglioramenti di sicurezza e privacy, classifiche separate per preferenze e voti.
- La patch preserva il database e la configurazione API esistenti.

### Installazione della patch

1. Eseguire il backup della cartella e del database.
2. Applicare `Ritmora_v0.1.6_HLS_patch.zip` alla cartella esistente `C:\xampp\htdocs\ritmora`, conservando configurazioni personalizzate.
3. Avviare Apache e MySQL, aprire `http://localhost/ritmora/?page=radio` e aggiornare con Ctrl+F5.
4. Non reimportare il database se l'installazione precedente funziona.

Per una nuova installazione occorre prima un pacchetto completo (v0.1.3 o successivo), con configurazione e schema SQL. Non pubblicare `music-config.local.php`, chiavi API o altre credenziali.

### Collaudo v0.1.6

- [x] Avvio del sito su XAMPP (confermato dall'utente nella fase precedente).
- [x] Ricerca YouTube funzionante (confermata dall'utente).
- [x] Installazione della patch HLS (utente riferisce esito positivo).
- [ ] Verifica audio di ogni emittente e dei video incorporabili.
- [ ] Test completo di login, playlist, gruppi, privacy, statistiche e MySQL.
- [ ] Test su smartphone.
- [ ] Verifica di conformità al modello ER scolastico.

### Roadmap v0.2

- Player persistente durante la navigazione e coda musicale.
- Preferenze per artisti, album e generi; completamento del modello ER.
- Community della classe e ruolo professore, senza accesso ai contenuti privati non condivisi.
- Miglioramento delle playlist, commenti, reazioni e classifiche distinte.
- Consenso per le statistiche di ascolto; non contare riproduzioni esterne non confermate.
- Verificare termini delle API e licenze prima di memorizzare dati esterni.

Riferimenti: [release GitHub](https://github.com/SirConcilio/listen-me/releases), [changelog](CHANGELOG.md), [HLS.js](https://github.com/video-dev/hls.js), [YouTube Data API](https://developers.google.com/youtube/v3).

---

## Documentazione storica (v0.1.2)

## v0.1.2 Music & Radio Update

Aggiornamento destinato a una pre-release. Il pacchetto `Listen_Me_v0.1.2_update.zip` è disponibile nella [pre-release Alpha](https://github.com/SirConcilio/listen-me/releases/tag/Alpha), verificata su GitHub il 25 novembre 2026. L'archivio non è stato riesaminato in questo aggiornamento. Questo repository ospita attualmente la documentazione.

- Interfaccia con menu laterale e più spazio su desktop, layout adattabile agli smartphone, schermata di login dedicata e conferma password in registrazione.
- Radio Browser per la ricerca di emittenti, con filtro per paese. L'aggiornamento include Groove Salad, Lush e Groove Salad Classic di SomaFM. Il player mostra **In diretta** quando il browser segnala l'avvio dello stream e offre arresto e volume, senza barra di avanzamento.
- Riproduzione tramite link YouTube nel player incorporato. La ricerca tramite YouTube Data API v3 richiede una chiave API. La ricerca e lo streaming Jamendo richiedono un Client ID.
- Profili, gruppi con codice d'invito, playlist collaborative, note, valutazioni e statistiche di ascolto fanno parte del prototipo. I risultati delle API musicali esterne non vengono ancora salvati automaticamente nelle playlist o nelle statistiche MySQL.

## Aggiornamento su XAMPP

Su un'installazione esistente, esegui il backup di cartella e database. Scarica il pacchetto dalla pre-release Alpha ed estrai l'aggiornamento in `C:\xampp\htdocs\` e applicalo alla cartella `listen-me`. L'aggiornamento è progettato per riutilizzare il database esistente senza reimportarlo. Avvia Apache e MySQL e apri `http://localhost/listen-me/`.

Per attivare la ricerca YouTube e l'integrazione Jamendo, copia `music-config.example.php` in `music-config.local.php` e compila rispettivamente `youtube_api_key` e `jamendo_client_id`. Conserva il file con le credenziali solo in locale, fuori dal repository e dagli archivi da pubblicare. Radio Browser e il player YouTube tramite link non richiedono queste credenziali.

## Stato dei test

| Controllo | Esito disponibile |
| --- | --- |
| Avvio su XAMPP dopo la correzione v0.1.1 | Confermato dall'utente |
| Sintassi PHP e JavaScript e integrità ZIP v0.1.2 | Riportate come superate nella conversazione di sviluppo |
| Provenienza degli stream SomaFM | Riportata come verificata nella conversazione di sviluppo |
| Audio delle radio in diretta | Da verificare nel browser |
| Ricerca YouTube, streaming Jamendo e riproduzione tramite link YouTube | Da collaudare. Servono credenziali per la ricerca YouTube e per Jamendo |
| Collaudo completo v0.1.2 su XAMPP con MySQL | Da eseguire, inclusi login, registrazione e riutilizzo del database |

## Roadmap verso v0.2

- Completare il collaudo su XAMPP, delle radio e dei servizi musicali.
- Aggiungere player persistente, coda di riproduzione, radio preferite e copertine nel catalogo.
- Sviluppare amicizie e ascolto sincronizzato.
- Valutare il salvataggio dei brani esterni nelle playlist secondo le condizioni dei servizi.

Consulta il [changelog](CHANGELOG.md) per la cronologia delle versioni.

## Riferimenti tecnici e prossima verifica — 25 novembre 2026

- [Radio Browser API](https://api.radio-browser.info/) e [SomaFM](https://somafm.com/): catalogo emittenti e dirette, da verificare nel browser senza barra di avanzamento.
- [YouTube Data API v3](https://developers.google.com/youtube/v3) e [YouTube IFrame Player API](https://developers.google.com/youtube/iframe_api_reference): ricerca e riproduzione incorporata secondo condizioni del servizio.
- [Jamendo Developer](https://developer.jamendo.com/): ricerca e streaming consentito, verificare licenze e limiti.
- [XAMPP](https://www.apachefriends.org/) e [phpMyAdmin](https://www.phpmyadmin.net/): ambiente di test.
- [Release](https://github.com/SirConcilio/listen-me/releases) e [checklist](https://github.com/SirConcilio/listen-me/issues/1).

Prima di v0.2, collaudare la pre-release v0.1.2 già pubblicata; verificare login, database, dirette, ricerca e player. Definire consenso e visibilità dei dati di ascolto, note e playlist; non contare riproduzioni non confermate e non salvare risultati esterni senza verificare i termini API. Il nome Listen Me resta provvisorio; nessun dominio definitivo confermato.
