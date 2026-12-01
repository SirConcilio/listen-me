# Listen Me / Ritmora — Progettazione scolastica del database
**Appunti del 1 dicembre 2026 · Specifica didattica, non migrazione della v0.2.2**

## 1. Obiettivo e percorso di progettazione

Realizzare un software musicale scolastico per capire quali brani e generi preferiscono gli studenti, anche per classe, e quali brani ascoltano realmente. Ogni studente può creare al massimo una playlist personale. Può recensire i brani con un voto da 1 a 5 stelle. Le classifiche devono distinguere salvataggi, valutazioni e ascolti effettivi.

1. Raccolta e analisi dei requisiti: quali informazioni conservare e quali domande porre.
2. Progettazione concettuale: entità, attributi, associazioni e cardinalità nel modello E/R, indipendente dal DBMS.
3. Progettazione logica: trasformare il modello E/R in relazioni (tabelle), individuare PK, FK e vincoli.
4. Progettazione fisica: scegliere tipi di dati, indici e implementare lo schema con SQL nel DBMS.
5. Inserire dati fittizi, eseguire query e verificare i risultati.
6. Collegare l'app PHP al database tramite PDO e query parametrizzate; collaudare ruoli, permessi, statistiche e interfaccia.

Un database è una raccolta organizzata di dati. Il DBMS (Database Management System) è il software che gestisce memorizzazione, interrogazioni, vincoli, sicurezza e transazioni. Nel nostro progetto MariaDB/MySQL è il DBMS, SQL è il linguaggio, phpMyAdmin è l'interfaccia amministrativa e XAMPP è l'ambiente locale. Una tabella ha colonne (campi/attributi) e righe (record/tuple); una PK identifica univocamente una riga e una FK collega righe di tabelle diverse.

## 2. Analisi dei requisiti

| Entità | Attributi e significato |
| --- | --- |
| UTENTE | id_utente numerico, nome, cognome, nickname univoco, età, biografia facoltativa, classe di appartenenza |
| PLAYLIST | id_playlist numerico, nome, data di creazione, brano preferito facoltativo |
| BRANO | id_brano numerico, titolo, genere, durata in secondi, album di provenienza facoltativo, data di uscita, anno di produzione/uscita, artista/i |
| ARTISTA | id_artista numerico, nome artistico |
| RECENSIONE | utente, brano, voto 1–5 stelle, testo facoltativo, data |
| ASCOLTO (estensione necessaria per statistiche reali) | id_ascolto, utente, brano, data e ora, secondi ascoltati |

Decisioni da confermare: un genere principale per brano, album come semplice attributo (non entità autonoma), una recensione per coppia utente-brano, una playlist inizialmente anche vuota, brano preferito opzionale e appartenente alla playlist. I nomi delle persone, playlist e brani non sono necessariamente univoci. L'anno di uscita è ricavato dalla data; l'anno di produzione è separato e facoltativo perché può essere diverso. L'età è memorizzata per gli esercizi, ma va aggiornata; in produzione valutare una soluzione minimizzata e aggiornata senza raccogliere dati inutili. Il minutaggio si ricava dai secondi.

## 3. Modello concettuale E/R

Nel disegno E/R tradizionale: rettangoli = entità, ovali = attributi, rombi = associazioni, attributo sottolineato = identificativo, doppio ovale = attributo multivalore. Gli artisti costituiscono un attributo multivalore negli appunti iniziali; li rappresentiamo con un'entità ARTISTA collegata a BRANO per evitare ripetizioni e permettere collaborazioni.

| Associazione | Cardinalità minima e massima |
| --- | --- |
| UTENTE genera PLAYLIST | per un utente 0..1 playlist; per una playlist esattamente 1 utente |
| PLAYLIST contiene BRANO | per una playlist 0..N brani; per un brano 0..N playlist |
| BRANO è interpretato da ARTISTA | per un brano 1..N artisti; per un artista 0..N brani |
| PLAYLIST sceglie BRANO preferito | per una playlist 0..1 brano; per un brano 0..N playlist che lo preferiscono |
| UTENTE recensisce BRANO | N:M, con voto, testo e data nell'associazione; una recensione per coppia |
| UTENTE effettua ASCOLTO | per un utente 0..N ascolti; ciascun ascolto è di 1 utente |
| BRANO è oggetto di ASCOLTO | per un brano 0..N ascolti; ciascun ascolto riguarda 1 brano |

```mermaid
erDiagram
    UTENTE ||--o| PLAYLIST : genera
    PLAYLIST }o--o{ BRANO : contiene
    PLAYLIST }o--o| BRANO : preferisce
    BRANO }o--|{ ARTISTA : interpretato_da
    UTENTE ||--o{ RECENSIONE : scrive
    BRANO ||--o{ RECENSIONE : riceve
    UTENTE ||--o{ ASCOLTO : effettua
    BRANO ||--o{ ASCOLTO : riguarda
```

Vincolo aggiuntivo: il brano preferito deve essere tra quelli contenuti nella playlist. Una playlist può non esistere per un utente appena registrato. Il catalogo può contenere brani non ancora inseriti in alcuna playlist.

## 4. Modello logico relazionale

PK = chiave primaria; FK = chiave esterna; UQ = univocità; NULL = valore facoltativo. Le associazioni N:M diventano tabelle ponte. Non salvare gli artisti come stringa separata da virgole.

| Tabella | Schema logico (attributi) |
| --- | --- |
| utenti | **id_utente PK**, nome, cognome, nickname UQ, eta, biografia NULL, classe |
| playlist | **id_playlist PK**, nome, data_creazione, fk_id_utente FK UQ, fk_brano_preferito FK NULL |
| brani | **id_brano PK**, titolo, genere, durata_secondi, album NULL, data_uscita, anno_produzione NULL; anno_uscita derivato |
| artisti | **id_artista PK**, nome |
| playlist_brani | **fk_id_playlist PK/FK, fk_id_brano PK/FK** |
| brano_artista | **fk_id_brano PK/FK, fk_id_artista PK/FK** |
| recensioni | **fk_id_utente PK/FK, fk_id_brano PK/FK**, voto, testo NULL, data_recensione |
| ascolti | **id_ascolto PK**, fk_id_utente FK, fk_id_brano FK, data_ascolto, secondi_ascoltati |

Il vincolo UNIQUE su playlist.fk_id_utente realizza 0..1 playlist per utente, mentre NOT NULL obbliga ogni playlist ad avere un proprietario. La chiave composta della tabella playlist_brani impedisce duplicati. La FK composta (id_playlist, fk_brano_preferito) verso playlist_brani garantisce che il preferito appartenga alla playlist. La presenza di almeno un artista per ogni brano va garantita dall'app con una transazione e controllata nei test. ID numerici auto-incrementali distinguono anche brani omonimi.

Lo [script SQL didattico](schema-e-query.sql) contiene tipi, vincoli e dati fittizi. Importarlo esclusivamente in un database di prova, separato da Ritmora.

## 5. Comandi SQL di base

| Comando | Funzione |
| --- | --- |
| CREATE DATABASE / CREATE TABLE | crea database / tabella |
| USE / SHOW TABLES / DESCRIBE | seleziona database / elenca tabelle / mostra struttura |
| INSERT INTO | inserisce record |
| SELECT ... FROM ... WHERE | legge dati e filtra righe |
| UPDATE ... SET ... WHERE | modifica record |
| DELETE FROM ... WHERE | elimina record |
| ALTER TABLE | modifica struttura |
| JOIN ... ON | collega tabelle |
| DISTINCT / ORDER BY | elimina duplicati dal risultato / ordina |
| COUNT, SUM, AVG, GROUP BY, HAVING | aggregazioni, raggruppamento e filtro dei gruppi |
| AND, OR, NOT, IN, LIKE, IS NULL | condizioni e operatori |

Sintassi: `SELECT attributi FROM tabella WHERE condizione;`. Gli operatori sono =, <>, >, <, >=, <=. In SQL standard <> significa diverso (MySQL/MariaDB accettano anche !=). Le stringhe vanno tra apici singoli. Non omettere WHERE in UPDATE/DELETE salvo intenzione esplicita di modificare tutte le righe. Le query SELECT producono risultati tabellari senza creare automaticamente nuove tabelle.

### Esercizi SQL generali (esempi didattici, non requisiti applicativi)

Le interrogazioni illustrano come recuperare informazioni su qualsiasi utente e playlist. I nomi, le età e le classi usati nei filtri sono valori di esempio sostituibili; nessun nome specifico costituisce una funzione o un requisito del software.

```sql
-- Utenti con più di 14 anni (14 escluso)
SELECT * FROM utenti WHERE eta > 14;

-- Vista: tabella virtuale che riflette i dati correnti
CREATE VIEW utenti_over14 AS
SELECT id_utente, nome, cognome, eta, classe FROM utenti WHERE eta > 14;
SELECT * FROM utenti_over14;

-- Età pari a 14 e classe
SELECT nome, cognome, eta, classe FROM utenti WHERE eta = 14;
SELECT nome, cognome, eta, classe FROM utenti
WHERE eta = 14 AND classe = '5I';
-- Nessun risultato nei dati fittizi previsti; non è una regola universale.

-- Classi di provenienza dei maggiorenni (18 compiuti) tranne 5I
SELECT DISTINCT classe FROM utenti
WHERE eta >= 18 AND classe <> '5I';
-- Equivalente: WHERE eta >= 18 AND NOT (classe = '5I');

-- Conteggio generale degli utenti con una playlist
SELECT COUNT(*) AS totale_utenti_con_playlist
FROM utenti u JOIN playlist p ON u.id_utente = p.fk_id_utente;

-- Elenco degli utenti e delle rispettive playlist
SELECT u.id_utente, u.nome, u.cognome, p.nome AS nome_playlist
FROM utenti u JOIN playlist p ON u.id_utente = p.fk_id_utente;

-- Forma classica con virgola, equivalente al JOIN interno
SELECT utenti.nome, playlist.nome AS nome_playlist
FROM utenti, playlist
WHERE utenti.id_utente = playlist.fk_id_utente;

-- Tutti gli utenti, compresi quelli senza playlist
SELECT u.id_utente, u.nome, u.cognome, p.nome AS nome_playlist
FROM utenti u LEFT JOIN playlist p ON p.fk_id_utente = u.id_utente;

-- Tutti i brani delle playlist, con i rispettivi proprietari
SELECT u.id_utente, u.nome, u.cognome, p.nome AS nome_playlist,
       b.id_brano, b.titolo, b.genere
FROM utenti u
JOIN playlist p ON p.fk_id_utente = u.id_utente
JOIN playlist_brani pb ON pb.fk_id_playlist = p.id_playlist
JOIN brani b ON b.id_brano = pb.fk_id_brano
ORDER BY u.id_utente, b.id_brano;

-- Esempio di filtro modificabile (solo laboratorio phpMyAdmin)
SET @nome_ricercato = 'Mario';
SELECT COUNT(*) AS totale_utenti_con_playlist
FROM utenti u JOIN playlist p ON u.id_utente = p.fk_id_utente
WHERE u.nome = @nome_ricercato;

SELECT u.id_utente, u.nome, u.cognome, p.nome AS nome_playlist
FROM utenti u JOIN playlist p ON u.id_utente = p.fk_id_utente
WHERE u.nome = @nome_ricercato;

-- Per cercare un singolo utente usare il suo ID univoco
SET @id_ricercato = 1;
SELECT p.nome AS nome_playlist, b.id_brano, b.titolo, b.genere
FROM playlist p
JOIN playlist_brani pb ON pb.fk_id_playlist = p.id_playlist
JOIN brani b ON b.id_brano = pb.fk_id_brano
WHERE p.fk_id_utente = @id_ricercato;
```

Per collegare correttamente le tabelle occorre confrontare la PK dell'utente con la FK della playlist. INNER JOIN esclude gli utenti senza playlist; LEFT JOIN li include. Il filtro per nome può restituire più omonimi; l'ID identifica una singola persona. In PHP i valori dei filtri devono essere passati tramite parametri PDO (ad esempio WHERE u.id_utente = :id_utente), non concatenati al testo SQL. Gli esercizi non implicano che il software debba rendere pubbliche playlist o dati personali: valgono i permessi e la visibilità definiti per l'app.

## 6. Statistiche scolastiche

- Popolarità brani: numero di playlist che contengono ciascun brano.
- Generi preferiti: numero di studenti distinti con almeno un brano di quel genere in playlist; uno studente può contribuire a più generi, ma una sola volta a ciascuno.
- Ascolti effettivi: numero di eventi verificati e somma dei secondi ascoltati; non si deducono dai salvataggi.
- Recensioni: media delle stelle e numero delle recensioni; mostrare entrambi.
- Classifiche per scuola e classe: aggregare per classe e genere. I report per i docenti devono essere aggregati, con soglia minima di numerosità e senza esporre profili o cronologie individuali.

Definire prima del rilascio come registrare un evento valido (es. almeno 30 secondi o fine brano se più breve), come evitare duplicati e come gestire riproduzioni esterne non verificabili; rispettare le condizioni delle API e la privacy. Le query di esempio assumono che gli eventi siano già validati.

## 7. Roadmap di implementazione

- [x] Raccolta requisiti e prima bozza concettuale/logica.
- [ ] Validare cardinalità, attributi e regole con il docente.
- [ ] Importare lo schema didattico in MariaDB/MySQL tramite phpMyAdmin e provare le query con dati sintetici.
- [ ] Testare: seconda playlist rifiutata, collaborazione tra artisti, FK invalida, voto fuori 1–5, brano preferito non presente, duplicati.
- [ ] Confrontare lo schema con il database reale v0.2.2, fare backup e definire una migrazione non distruttiva; decidere come trattare le playlist multiple già esistenti senza cancellarle automaticamente.
- [ ] Aggiornare PHP e interfaccia per profili, playlist, recensioni e statistiche.
- [ ] Definire ruoli, autenticazione, accessi e trattamento dei dati degli studenti; mantenere password hash e inviti fuori dagli esempi didattici pubblici.
- [ ] Collaudare e preparare la demo scolastica.

Non è stata modificata la versione applicativa né pubblicata una nuova release. Lo schema è una proposta didattica da verificare, non una migrazione pronta per il database esistente. Non pubblicare dati reali di studenti, credenziali o cronologie.
