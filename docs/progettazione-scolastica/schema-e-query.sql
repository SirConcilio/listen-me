-- Listen Me / Ritmora: esercitazione SQL, 1 dicembre 2026.
-- NON importare nel database operativo. Eseguire una sola volta su schema di prova vuoto.
CREATE DATABASE IF NOT EXISTS ritmora_scuola_lab CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE ritmora_scuola_lab;

CREATE TABLE utenti (
  id_utente INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(80) NOT NULL,
  cognome VARCHAR(80) NOT NULL,
  nickname VARCHAR(60) NOT NULL UNIQUE,
  eta TINYINT UNSIGNED NOT NULL CHECK (eta BETWEEN 0 AND 120),
  biografia TEXT,
  classe VARCHAR(10) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE brani (
  id_brano INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  titolo VARCHAR(200) NOT NULL,
  genere VARCHAR(80) NOT NULL,
  durata_secondi INT UNSIGNED NOT NULL CHECK (durata_secondi > 0),
  album VARCHAR(200),
  data_uscita DATE NOT NULL,
  anno_produzione SMALLINT UNSIGNED,
  INDEX idx_genere (genere)
) ENGINE=InnoDB;

CREATE TABLE artisti (
  id_artista INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(200) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE playlist (
  id_playlist INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(150) NOT NULL,
  data_creazione DATE NOT NULL,
  fk_id_utente INT UNSIGNED NOT NULL UNIQUE,
  fk_brano_preferito INT UNSIGNED NULL,
  FOREIGN KEY (fk_id_utente) REFERENCES utenti(id_utente)
) ENGINE=InnoDB;

CREATE TABLE playlist_brani (
  fk_id_playlist INT UNSIGNED NOT NULL,
  fk_id_brano INT UNSIGNED NOT NULL,
  PRIMARY KEY (fk_id_playlist, fk_id_brano),
  FOREIGN KEY (fk_id_playlist) REFERENCES playlist(id_playlist),
  FOREIGN KEY (fk_id_brano) REFERENCES brani(id_brano)
) ENGINE=InnoDB;

-- Il preferito deve esistere nella coppia playlist-brano.
-- Prima di rimuovere un brano preferito, impostare fk_brano_preferito a NULL.
-- Per eliminare una playlist: azzerare il preferito, eliminare le righe ponte,
-- poi la playlist, in una transazione. Nessuna cancellazione automatica.
ALTER TABLE playlist ADD CONSTRAINT fk_preferito_contenuto
FOREIGN KEY (id_playlist, fk_brano_preferito)
REFERENCES playlist_brani(fk_id_playlist, fk_id_brano);

CREATE TABLE brano_artista (
  fk_id_brano INT UNSIGNED NOT NULL,
  fk_id_artista INT UNSIGNED NOT NULL,
  PRIMARY KEY (fk_id_brano, fk_id_artista),
  FOREIGN KEY (fk_id_brano) REFERENCES brani(id_brano),
  FOREIGN KEY (fk_id_artista) REFERENCES artisti(id_artista)
) ENGINE=InnoDB;

CREATE TABLE recensioni (
  fk_id_utente INT UNSIGNED NOT NULL,
  fk_id_brano INT UNSIGNED NOT NULL,
  voto TINYINT UNSIGNED NOT NULL CHECK (voto BETWEEN 1 AND 5),
  testo TEXT,
  data_recensione DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (fk_id_utente, fk_id_brano),
  FOREIGN KEY (fk_id_utente) REFERENCES utenti(id_utente),
  FOREIGN KEY (fk_id_brano) REFERENCES brani(id_brano)
) ENGINE=InnoDB;

-- Estensione per ascolti effettivi: solo eventi verificati dall'app.
CREATE TABLE ascolti (
  id_ascolto BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  fk_id_utente INT UNSIGNED NOT NULL,
  fk_id_brano INT UNSIGNED NOT NULL,
  data_ascolto DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  secondi_ascoltati INT UNSIGNED NOT NULL CHECK (secondi_ascoltati > 0),
  FOREIGN KEY (fk_id_utente) REFERENCES utenti(id_utente),
  FOREIGN KEY (fk_id_brano) REFERENCES brani(id_brano)
) ENGINE=InnoDB;

-- DATI TOTALMENTE FITTIZI
START TRANSACTION;
INSERT INTO utenti (id_utente,nome,cognome,nickname,eta,classe) VALUES
(1,'Mario','Esempio','mario_demo1',18,'5I'),
(2,'Mario','Prova','mario_demo2',14,'1A'),
(3,'Luca','Esempio','luca_demo',19,'5A'),
(4,'Anna','Prova','anna_demo',16,'3B'),
(5,'Mario','Test','mario_demo3',18,'5B');
INSERT INTO brani (id_brano,titolo,genere,durata_secondi,album,data_uscita,anno_produzione) VALUES
(1,'Brano A','Pop',180,'Album dimostrativo','2025-01-15',2024),
(2,'Brano B','Rock',210,NULL,'2025-02-20',2025),
(3,'Brano C','Rap',160,NULL,'2026-03-10',2026);
INSERT INTO artisti (id_artista,nome) VALUES (1,'Artista A'),(2,'Artista B'),(3,'Artista C');
INSERT INTO brano_artista VALUES (1,1),(1,2),(2,2),(3,3);
INSERT INTO playlist (id_playlist,nome,data_creazione,fk_id_utente) VALUES
(1,'Playlist Mario 1','2026-12-01',1),
(2,'Playlist Mario 2','2026-12-01',2),
(3,'Playlist Luca','2026-12-01',3),
(4,'Playlist Anna','2026-12-01',4);
INSERT INTO playlist_brani VALUES (1,1),(1,2),(2,1),(2,3),(3,2),(4,1),(4,3);
UPDATE playlist SET fk_brano_preferito=1 WHERE id_playlist=1;
INSERT INTO recensioni (fk_id_utente,fk_id_brano,voto) VALUES (1,1,5),(2,1,4),(3,2,5);
INSERT INTO ascolti (fk_id_utente,fk_id_brano,secondi_ascoltati) VALUES (1,1,180),(1,1,120),(2,3,160),(3,2,210);
COMMIT;

-- ESERCIZI SQL GENERALI: filtri di esempio, non requisiti applicativi
SHOW TABLES;
DESCRIBE utenti;

-- Più di 14 anni: 4 utenti nel campione.
SELECT nome,cognome,eta,classe FROM utenti WHERE eta > 14;
CREATE VIEW utenti_over14 AS
SELECT id_utente,nome,cognome,eta,classe FROM utenti WHERE eta > 14;
SELECT * FROM utenti_over14;

SELECT nome,cognome,eta,classe FROM utenti WHERE eta = 14;
-- Zero righe nei dati di prova.
SELECT nome,cognome,eta,classe FROM utenti WHERE eta = 14 AND classe = '5I';

-- Classi dei maggiorenni escluse 5I: 5A e 5B.
SELECT DISTINCT classe FROM utenti WHERE eta >= 18 AND classe <> '5I';
SELECT DISTINCT classe FROM utenti WHERE eta >= 18 AND NOT (classe = '5I');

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

-- Risultati attesi sui dati fittizi: 4 utenti con playlist, 6 righe brano-playlist;
-- il filtro di esempio per nome trova 2 proprietari, l'ID 1 trova 2 brani.

-- Artisti di ciascun brano.
SELECT b.id_brano,b.titolo,a.nome AS artista
FROM brani b JOIN brano_artista ba ON ba.fk_id_brano=b.id_brano
JOIN artisti a ON a.id_artista=ba.fk_id_artista;

-- Brani più presenti nelle playlist (non equivale a più ascoltati).
SELECT b.id_brano,b.titolo,COUNT(pb.fk_id_playlist) AS numero_playlist
FROM brani b LEFT JOIN playlist_brani pb ON pb.fk_id_brano=b.id_brano
GROUP BY b.id_brano,b.titolo ORDER BY numero_playlist DESC,b.id_brano;

-- Generi preferiti: contare utenti distinti, non righe dei brani.
SELECT b.genere,COUNT(DISTINCT p.fk_id_utente) AS studenti
FROM playlist p JOIN playlist_brani pb ON pb.fk_id_playlist=p.id_playlist
JOIN brani b ON b.id_brano=pb.fk_id_brano
GROUP BY b.genere ORDER BY studenti DESC,b.genere;

-- Preferenze per classe: esercizio interno, non report pubblico su piccoli gruppi.
SELECT u.classe,b.genere,COUNT(DISTINCT u.id_utente) AS studenti
FROM utenti u JOIN playlist p ON p.fk_id_utente=u.id_utente
JOIN playlist_brani pb ON pb.fk_id_playlist=p.id_playlist
JOIN brani b ON b.id_brano=pb.fk_id_brano
GROUP BY u.classe,b.genere ORDER BY u.classe,studenti DESC,b.genere;

-- Ascolti effettivi: conteggio e minuti.
SELECT b.id_brano,b.titolo,COUNT(a.id_ascolto) AS numero_ascolti,
ROUND(COALESCE(SUM(a.secondi_ascoltati),0)/60,2) AS minuti
FROM brani b LEFT JOIN ascolti a ON a.fk_id_brano=b.id_brano
GROUP BY b.id_brano,b.titolo ORDER BY numero_ascolti DESC,b.id_brano;

-- Recensioni: media e numerosità.
SELECT b.id_brano,b.titolo,COUNT(r.voto) AS numero_voti,ROUND(AVG(r.voto),2) AS media_stelle
FROM brani b LEFT JOIN recensioni r ON r.fk_id_brano=b.id_brano
GROUP BY b.id_brano,b.titolo ORDER BY media_stelle DESC,b.id_brano;

-- Esempi DML da eseguire separatamente (commentati per non alterare i risultati).
-- INSERT INTO utenti (nome,cognome,nickname,eta,classe) VALUES ('Ada','Demo','ada_demo',15,'2A');
-- UPDATE utenti SET eta=15 WHERE id_utente=2;
-- DELETE FROM utenti WHERE nickname='ada_demo';

-- Test negativi: eseguire uno alla volta; devono essere rifiutati.
-- INSERT INTO playlist (nome,data_creazione,fk_id_utente) VALUES ('Seconda playlist','2026-12-01',1);
-- UPDATE playlist SET fk_brano_preferito=3 WHERE id_playlist=1;
-- INSERT INTO recensioni (fk_id_utente,fk_id_brano,voto) VALUES (4,1,6);
-- INSERT INTO playlist_brani VALUES (1,1);
-- INSERT INTO playlist_brani VALUES (1,999);
-- Controllo degli artisti mancanti (attese zero righe):
SELECT b.id_brano FROM brani b LEFT JOIN brano_artista ba ON ba.fk_id_brano=b.id_brano
WHERE ba.fk_id_artista IS NULL;
