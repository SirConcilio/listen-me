# Astrobeat — ripresa operativa (30 dicembre 2026)

**Punto di partenza unico per Codex/Qwen/Astra.** Leggere questo file, poi soltanto la sezione del requisito autorizzato nel [dossier collaborativo](docs/requisiti-collaborativi-astrobeat.md). Per le tranche DB consultare le cardinalità e lo schema nella [progettazione scolastica](docs/progettazione-scolastica/README.md). Evitare l'archivio storico salvo necessità.

## Stato verificato su GitHub
- Ramo main; ultimo commit precedente al riordino [eac7649](https://github.com/SirConcilio/listen-me/commit/eac7649a7310a98090fc4390f277645c03bcc6dc). Nessuna verifica del checkout locale o di Conci; non assumere che gli ZIP coincidano con i sorgenti.
- [Astrobeat 0.3.1 Lunar](https://github.com/SirConcilio/listen-me/releases/tag/Astrobeat_v0.3.1) pubblicata il 3/12/2026: asset Astrobeat_Lunar.zip e Astrobeat_contesto_IA_Lunar.md, release descritta come test GUI. Non dichiararla stabile o integralmente collaudata.
- [Ritmora v0.2.2](https://github.com/SirConcilio/listen-me/releases/tag/v0.2.2) patch storica per v0.2.1; player/coda e ricerca YouTube confermati dal proprietario nelle fasi precedenti, permessi, smartphone e database ancora da verificare sistematicamente.
- [astrobeat-ritmora](astrobeat-ritmora/README.md) è l'integrazione con le funzioni Ritmora (player persistente e coda, ricerca unificata, radio/HLS, gruppi/community, ruoli e inviti docenti). Concordare con il gruppo se è la base da sviluppare. Lo schema integrato [installa_astrobeat.sql](astrobeat-ritmora/installa_astrobeat.sql) dichiara playlist.id_utente NOT NULL con FK, **senza UNIQUE**; la sua guida conferma playlist multiple. Non soddisfa ancora il vincolo didattico.
- [astrobeat](astrobeat/README.md) rimane la base scolastica distinta: [database.sql](astrobeat/database.sql) definisce playlists.user_id come PK, quindi 0..1 playlist; quattro brani originali, voti 1–5, classi dichiarate, statistiche aggregate. È riportato un collaudo backend con PHP 8.4 / MariaDB 11.8 Linux, non prova integrata della GUI Lunar né su Windows/telefono. Nessun nuovo test eseguito per questo riordino.
- [Issue #2](https://github.com/SirConcilio/listen-me/issues/2) aperta: RF-01–05, modello DB e collaudo scolastico sono ancora requisiti da completare.

## Sequenza: una tranche autorizzata alla volta
| Fase | Obiettivo | Riferimento |
|---|---|---|
| 0 | Confermare base reale e branch con il gruppo; inventario DB su copia, XAMPP e backup | Guide installazione del [README](README.md) |
| 1 | Vincolo una playlist per account, relazioni, recensioni, statistiche e migrazione non distruttiva | [Dossier DB](docs/progettazione-scolastica/README.md#4-modello-logico-relazionale), [SQL sintetico](docs/progettazione-scolastica/schema-e-query.sql) |
| 2 | RF-01: accesso Google scolastico | [Requisiti](docs/requisiti-collaborativi-astrobeat.md#rf-01--trust-account-accesso-google-scolastico-forapps) |
| 3A/B | RF-02: YouTube URL; RF-03: RSS | [Requisiti funzionali](docs/requisiti-collaborativi-astrobeat.md#2-nuovi-requisiti-funzionali) |
| 4A/B | RF-05: proposte catalogo; RF-04: collegamenti musica–materie | [Dossier collaborativo](docs/requisiti-collaborativi-astrobeat.md) |
| 5 | Collaudo integrato PC/telefono e relazione docente | [Checklist](https://github.com/SirConcilio/listen-me/issues/2) |

## Contratto da preservare
- Uno studente: **zero o una playlist** personale, non multiple. UNIQUE/FK applicate lato DB e controllo server. Non eliminare playlist esistenti: rilevare duplicati, concordare con il referente una migrazione non distruttiva; backup/restore su copia. Test: primo inserimento riuscito, secondo rifiutato, altro studente ammesso, tentativi simultanei e isolamento.
- Relazioni N:M playlist–brano e brano–artista, almeno un artista per brano, preferito appartenente alla playlist; voti 1–5 e una recensione/coppia. Statistiche per genere su studenti distinti, separare salvataggi, voti e ascolti effettivi. Preferenze aggregate scuola/classe con soglia minima 3 e consenso; nessuna cronologia individuale ai docenti. Classe autodichiarata oggi, verificata quando progettato. Non inventare metriche da stream esterni non verificabili.
- Login Google: dominio istituzionale completo @forapps e autorizzazioni OAuth da confermare; verifica server dei token e del ruolo, identificativo stabile, niente password Google o escalation automatica. Ruoli e inviti professore da preservare e collaudare, dati condivisi/aggregati in sola lettura.
- URL YouTube ufficiali (standard/youtu.be devono riferirsi al medesimo ID), metadati consentiti, player incorporato e deduplica; verificare video non incorporabili e possibili errori del player. Nessun download/estrazione audio. RSS: fonti autorizzate, anteprima, deduplica GUID/URL, protezioni SSRF e XXE, niente riproduzione non licenziata. Proposte brani e collegamenti didattici con moderazione, fonti e permessi; non ripubblicare testi canzoni protetti.
- Niente credenziali, chiavi API, inviti o dati reali di studenti su GitHub/in prompt. Non cambiare dominio, configurazioni reali, account, ruoli o release senza autorizzazione.

## Metodo di lavoro
Andrea autorizza la singola tranche. Verificare git status/log/diff e base selezionata, conservare modifiche locali, usare un branch dedicato con checkpoint sicuro senza reset o cancellazioni. Qwen locale realizza piccoli diff e test con dati fittizi, non riscrive file interi né elimina test; dopo due tentativi distinti falliti registra il blocco e si ferma o passa solo a obiettivo già autorizzato. Astra in nuova chat rivede checkpoint/diff e prova regressioni, accessibilità mobile, permessi e database su copia. Non promettere collaudi non svolti, nessun cambio modello nella stessa chat, merge/release/uso servizi reali solo con via libera; aggiornare qui lo stato e il dossier pertinente.

**Prompt:** «Leggi RIPRESA.md e solo la sezione del requisito [ID]. Verifica la base effettiva, schema e stato Git; preserva modifiche locali. Sviluppa la sola tranche autorizzata, con piccoli diff e dati fittizi. Mantieni il vincolo 0..1 playlist, proprietà e privacy. Salva un checkpoint con test realmente eseguiti, diff, rischi e prossimo passo. Niente credenziali, commit remoto, release o pubblicazione senza approvazione.»
