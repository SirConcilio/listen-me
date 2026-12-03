# Astrobeat — requisiti condivisi e piano di sviluppo

**Aggiornamento:** 3 dicembre 2026  
**Destinatari:** studenti sviluppatori, collaboratori e docente.  
**Stato:** requisiti richiesti, non ancora dichiarati implementati. Le scelte tecniche e organizzative indicate come proposte vanno concordate dal gruppo.

## 1. Obiettivo del progetto
Astrobeat (già Listen Me) è una web app musicale scolastica: permette di scoprire e organizzare brani, studiare i collegamenti tra musica e materie scolastiche e analizzare in forma aggregata le preferenze musicali degli studenti. Il progetto serve anche a imparare progettazione E/R, modello logico, DBMS e SQL.

Stack di riferimento: HTML, CSS, JavaScript, PHP, MySQL/MariaDB; XAMPP per lo sviluppo locale, phpMyAdmin per amministrare il database. La cartella di integrazione indicata nel README principale è `astrobeat-ritmora/`; concordare con il gruppo la base di lavoro prima di modificare il codice.

## 2. Nuovi requisiti funzionali

### RF-01 — Trust account: accesso Google scolastico (@forapps)
- L'utente deve potersi autenticare con il proprio account Google istituzionale appartenente al dominio scolastico autorizzato (@forapps).
- Proposta tecnica: Google Identity / OpenID Connect; verificare lato server firma, issuer, audience, scadenza, email verificata e dominio Workspace autorizzato (claim hd ove applicabile). Non fidarsi di un suffisso email controllato soltanto nel browser.
- Il dominio completo effettivo, i permessi Workspace e la configurazione OAuth devono essere confermati dal docente/amministratore. Non presumere che @forapps sia il dominio completo.
- Collegare l'identificativo stabile Google (sub) al profilo locale; evitare duplicati e non memorizzare password Google.
- Distinguere studenti e docenti: il ruolo docente non va assegnato automaticamente in base al solo dominio; mantenere i controlli lato server.
- Verifica: accesso istituzionale valido, rifiuto di account esterni, logout, nessuna duplicazione del profilo.

### RF-02 — Collegare brani tramite URL YouTube
- L'utente incolla il link di un brano; la web app riconosce l'ID del video, lo associa al catalogo e lo rende selezionabile.
- Recuperare titolo, artista se disponibile, durata e altri metadati consentiti tramite API ufficiale; permettere correzioni dei dati mancanti con moderazione.
- Riproduzione con player ufficiale incorporato, senza scaricare o estrarre l'audio. Gestire video privati, eliminati, non incorporabili o URL errati; evitare doppioni per ID video.
- Verifica: URL valido (anche youtu.be), link errato, video indisponibile, duplicato, riproduzione quando consentita.

### RF-03 — Importazione da feed RSS musicali
- Prevedere l'inserimento di URL di feed RSS di siti musicali che offrono contenuti utilizzabili secondo le loro condizioni.
- Leggere gli elementi del feed, importare metadati e link; utilizzare eventuali allegati audio soltanto se autorizzati. Un feed RSS non garantisce di per sé audio riproducibile né diritti di riutilizzo.
- Proposta: fonti approvate, anteprima prima dell'importazione, deduplicazione tramite GUID/URL, aggiornamento manuale iniziale e registro degli errori. Validare URL, bloccare accessi a reti interne e disabilitare entità XML esterne.
- Verifica: feed valido, feed senza audio, feed non raggiungibile, duplicati e importazione di dati incompleti.

### RF-04 — Collegamento fra testi delle canzoni e scuola
- Associare uno stesso brano a più materie e argomenti; un argomento può essere collegato a più brani.
- Ogni collegamento comprende materia, argomento, spiegazione del nesso, eventuale fonte e autore del contributo.
- Esempi: Italiano — figure retoriche; Storia — guerra e pace; Inglese — lessico e comprensione; Educazione civica — diritti e inclusione.
- Usare analisi originali, riferimenti ai testi e fonti autorizzate; non ripubblicare testi integrali protetti senza licenza.
- Proposta: il docente o un moderatore autorizzato verifica i collegamenti prima della pubblicazione; filtri per materia e argomento.
- Verifica: associare più argomenti a un brano, cercare per materia, leggere la motivazione e gestire la revisione.

### RF-05 — Gli utenti possono aggiungere nuovi brani
- Uno studente autenticato può proporre un nuovo brano inserendo URL e/o dati musicali: titolo, artista/i, genere, durata, album e data di uscita quando disponibili.
- Proposta: anteprima, controllo duplicati e moderazione (in attesa, approvato, rifiutato). I contributi approvati entrano nel catalogo condiviso e possono essere aggiunti alla playlist personale.
- Conservare l'autore della proposta; consentire correzioni secondo i permessi. L'aggiunta non implica il caricamento di file audio non autorizzati.
- Verifica: proposta valida, dati mancanti, duplicato, pubblicazione e rifiuto; controllo accessi.

## 3. Integrazione con il database scolastico
Restano validi i vincoli della [progettazione esistente](progettazione-scolastica/README.md): ogni utente ha zero o una playlist; relazione N:M tra playlist e brani e tra brani e artisti; recensioni da 1 a 5 stelle, profili e classi; statistiche per genere su dati aggregati, senza esporre preferenze individuali.

Proposta di estensione del modello E/R (nomi indicativi, da allineare allo schema reale):
| Entità | Dati e relazioni principali |
| --- | --- |
| IdentitaEsterna | utente, provider, identificativo Google univoco |
| FonteBrano | brano, tipo (YouTube/RSS), ID esterno, URL |
| FeedRSS | URL, nome fonte, stato, ultimo aggiornamento |
| Materia | nome |
| Argomento | materia, titolo, descrizione |
| CollegamentoDidattico | brano, argomento, spiegazione, fonte, autore, stato |
| PropostaBrano | utente, metadati, URL, stato, eventuale brano approvato |

Relazioni: Materia 1:N Argomento; Brano N:M Argomento tramite CollegamentoDidattico; Utente 1:N PropostaBrano; Brano 1:N FonteBrano. Definire chiavi primarie, esterne, vincoli UNIQUE, controlli dei voti e migrazioni prima di cambiare il DB operativo. Non contare una proposta in attesa come preferenza musicale.

## 4. Organizzazione dei collaboratori (proposta)
| Area | Attività | Risultato atteso |
| --- | --- | --- |
| Autenticazione | RF-01 | login Google e verifica permessi |
| Integrazioni musicali | RF-02, RF-03 | inserimento URL e importazione feed |
| Database e catalogo | RF-05, schema E/R e SQL | proposte, migrazioni, deduplicazione |
| Didattica e interfaccia | RF-04 | schede brano, materie, filtri |
| Collaudo e documentazione | tutte | test, guida XAMPP, relazione per il docente |

Non sono ancora assegnati nominativi. Ogni collaboratore può scegliere un'attività su GitHub, lavorare in un branch dedicato, aprire una pull request con descrizione e test e richiedere revisione prima di integrare in main. Non pubblicare credenziali, token, dati personali reali o configurazioni locali. Per test e screenshot usare dati fittizi.

## 5. Checklist di sviluppo
- [ ] Concordare base di codice, dominio Google istituzionale e permessi OAuth.
- [ ] Aggiornare modello E/R, schema logico e migrazioni SQL.
- [ ] Implementare e collaudare accesso Google scolastico.
- [ ] Implementare inserimento URL YouTube e gestione duplicati.
- [ ] Identificare fonti RSS utilizzabili e sviluppare importatore sicuro.
- [ ] Implementare proposte di nuovi brani e definire moderazione.
- [ ] Implementare materie, argomenti e collegamenti didattici.
- [ ] Verificare su PC e smartphone, permessi, privacy, licenze e condizioni dei servizi.
- [ ] Preparare dimostrazione per il docente e aggiornare guida di installazione.

## 6. Decisioni ancora aperte
Dominio @forapps completo e autorizzazioni del Workspace scolastico; eventuale mantenimento del login locale per test; elenco dei feed RSS; modalità di approvazione dei brani e dei collegamenti didattici; assegnazione dei compiti; versione di rilascio. Nessuna credenziale o dato reale va inserito nella documentazione pubblica.
