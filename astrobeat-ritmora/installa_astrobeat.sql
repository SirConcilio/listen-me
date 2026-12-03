-- Nuova installazione indipendente, non sovrascrive listen_me.
CREATE DATABASE IF NOT EXISTS astrobeat_ritmora CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE astrobeat_ritmora;
CREATE TABLE IF NOT EXISTS utente (
 id_utente INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, nome VARCHAR(80) NOT NULL, cognome VARCHAR(80) NOT NULL, nome_visualizzato VARCHAR(80) NOT NULL, email VARCHAR(190) NOT NULL UNIQUE, password_hash VARCHAR(255) NOT NULL, bio VARCHAR(500) NOT NULL DEFAULT '', visibilita_predefinita ENUM('privato','classe') NOT NULL DEFAULT 'privato', consenso_ascolti TINYINT(1) NOT NULL DEFAULT 0, consenso_statistiche TINYINT(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS artista (id_artista INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, nome VARCHAR(160) NOT NULL UNIQUE) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS genere (id_genere INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, nome VARCHAR(80) NOT NULL UNIQUE) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS brano (id_brano INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, titolo VARCHAR(200) NOT NULL, durata_sec INT UNSIGNED NOT NULL, fonte ENUM('youtube','autorizzato') NOT NULL, id_esterno VARCHAR(64) NOT NULL, url_audio VARCHAR(1000), url_video VARCHAR(11), licenza VARCHAR(200), UNIQUE(fonte,id_esterno)) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS brano_artista (id_brano INT UNSIGNED NOT NULL, id_artista INT UNSIGNED NOT NULL, PRIMARY KEY(id_brano,id_artista), FOREIGN KEY(id_brano) REFERENCES brano(id_brano) ON DELETE CASCADE, FOREIGN KEY(id_artista) REFERENCES artista(id_artista) ON DELETE CASCADE) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS brano_genere (id_brano INT UNSIGNED NOT NULL, id_genere INT UNSIGNED NOT NULL, PRIMARY KEY(id_brano,id_genere), FOREIGN KEY(id_brano) REFERENCES brano(id_brano) ON DELETE CASCADE, FOREIGN KEY(id_genere) REFERENCES genere(id_genere) ON DELETE CASCADE) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS playlist (id_playlist INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,id_utente INT UNSIGNED NOT NULL,titolo VARCHAR(150) NOT NULL,descrizione VARCHAR(500) NOT NULL DEFAULT '',visibilita ENUM('privato','classe') NOT NULL DEFAULT 'privato', FOREIGN KEY(id_utente) REFERENCES utente(id_utente) ON DELETE CASCADE) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS playlist_brano (id_playlist INT UNSIGNED NOT NULL,id_brano INT UNSIGNED NOT NULL,posizione INT UNSIGNED NOT NULL,PRIMARY KEY(id_playlist,id_brano),FOREIGN KEY(id_playlist) REFERENCES playlist(id_playlist) ON DELETE CASCADE,FOREIGN KEY(id_brano) REFERENCES brano(id_brano) ON DELETE CASCADE) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS gruppo (id_gruppo INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,id_creatore INT UNSIGNED NOT NULL,nome VARCHAR(120) NOT NULL,codice CHAR(16) NOT NULL UNIQUE,FOREIGN KEY(id_creatore) REFERENCES utente(id_utente) ON DELETE CASCADE) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS membro_gruppo (id_gruppo INT UNSIGNED NOT NULL,id_utente INT UNSIGNED NOT NULL,ruolo ENUM('admin','membro') NOT NULL DEFAULT 'membro',PRIMARY KEY(id_gruppo,id_utente),FOREIGN KEY(id_gruppo) REFERENCES gruppo(id_gruppo) ON DELETE CASCADE,FOREIGN KEY(id_utente) REFERENCES utente(id_utente) ON DELETE CASCADE) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS gruppo_playlist (id_gruppo INT UNSIGNED NOT NULL,id_playlist INT UNSIGNED NOT NULL,collaborativa TINYINT(1) NOT NULL DEFAULT 0,PRIMARY KEY(id_gruppo,id_playlist),FOREIGN KEY(id_gruppo) REFERENCES gruppo(id_gruppo) ON DELETE CASCADE,FOREIGN KEY(id_playlist) REFERENCES playlist(id_playlist) ON DELETE CASCADE) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS preferenza (id_utente INT UNSIGNED NOT NULL,id_brano INT UNSIGNED NOT NULL,visibilita ENUM('privato','classe') NOT NULL DEFAULT 'privato',PRIMARY KEY(id_utente,id_brano),FOREIGN KEY(id_utente) REFERENCES utente(id_utente) ON DELETE CASCADE,FOREIGN KEY(id_brano) REFERENCES brano(id_brano) ON DELETE CASCADE) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS valutazione (id_utente INT UNSIGNED NOT NULL,id_brano INT UNSIGNED NOT NULL,stelle TINYINT UNSIGNED NOT NULL,visibilita ENUM('privato','classe') NOT NULL DEFAULT 'privato',PRIMARY KEY(id_utente,id_brano),FOREIGN KEY(id_utente) REFERENCES utente(id_utente) ON DELETE CASCADE,FOREIGN KEY(id_brano) REFERENCES brano(id_brano) ON DELETE CASCADE) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS condivisione (id_condivisione INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,id_utente INT UNSIGNED NOT NULL,id_brano INT UNSIGNED NOT NULL,id_gruppo INT UNSIGNED NULL,messaggio VARCHAR(500) NOT NULL DEFAULT '',visibilita ENUM('privato','classe','gruppo') NOT NULL DEFAULT 'privato',data_ora TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,FOREIGN KEY(id_utente) REFERENCES utente(id_utente) ON DELETE CASCADE,FOREIGN KEY(id_brano) REFERENCES brano(id_brano) ON DELETE CASCADE,FOREIGN KEY(id_gruppo) REFERENCES gruppo(id_gruppo) ON DELETE CASCADE) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS reazione (id_utente INT UNSIGNED NOT NULL,id_condivisione INT UNSIGNED NOT NULL,tipo ENUM('mi_piace','non_mi_piace') NOT NULL,PRIMARY KEY(id_utente,id_condivisione),FOREIGN KEY(id_utente) REFERENCES utente(id_utente) ON DELETE CASCADE,FOREIGN KEY(id_condivisione) REFERENCES condivisione(id_condivisione) ON DELETE CASCADE) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS commento (id_commento INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,id_utente INT UNSIGNED NOT NULL,id_condivisione INT UNSIGNED NOT NULL,testo VARCHAR(500) NOT NULL,FOREIGN KEY(id_utente) REFERENCES utente(id_utente) ON DELETE CASCADE,FOREIGN KEY(id_condivisione) REFERENCES condivisione(id_condivisione) ON DELETE CASCADE) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS ascolto (id_ascolto BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,id_utente INT UNSIGNED NOT NULL,id_brano INT UNSIGNED NOT NULL,token CHAR(32) NOT NULL,durata_ascoltata_sec INT UNSIGNED NOT NULL DEFAULT 0,inizio TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,ultimo_tick TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,UNIQUE(id_utente,token),INDEX(id_brano,id_utente),FOREIGN KEY(id_utente) REFERENCES utente(id_utente) ON DELETE CASCADE,FOREIGN KEY(id_brano) REFERENCES brano(id_brano) ON DELETE CASCADE) ENGINE=InnoDB;

-- MariaDB (XAMPP). Selezionare il database esistente PRIMA di importare.
-- Non contiene DROP, DELETE o USE. Le date storiche sconosciute restano NULL.
ALTER TABLE utente ADD COLUMN IF NOT EXISTS ruolo ENUM('studente','professore') NOT NULL DEFAULT 'studente', ADD COLUMN IF NOT EXISTS data_iscrizione DATETIME NULL DEFAULT NULL;
ALTER TABLE artista ADD COLUMN IF NOT EXISTS tipo ENUM('solista','gruppo') NULL;
CREATE TABLE IF NOT EXISTS album (id_album INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, titolo VARCHAR(200) NOT NULL, anno_uscita SMALLINT UNSIGNED NULL, id_artista INT UNSIGNED NOT NULL, UNIQUE(id_artista,titolo), FOREIGN KEY(id_artista) REFERENCES artista(id_artista) ON DELETE RESTRICT) ENGINE=InnoDB;
ALTER TABLE brano ADD COLUMN IF NOT EXISTS anno SMALLINT UNSIGNED NULL, ADD COLUMN IF NOT EXISTS id_album INT UNSIGNED NULL;
ALTER TABLE brano ADD CONSTRAINT fk_brano_album FOREIGN KEY IF NOT EXISTS fk_brano_album (id_album) REFERENCES album(id_album) ON DELETE SET NULL;
ALTER TABLE brano_artista ADD COLUMN IF NOT EXISTS ruolo ENUM('principale','featuring') NOT NULL DEFAULT 'principale';
ALTER TABLE playlist ADD COLUMN IF NOT EXISTS data_creazione DATETIME NULL DEFAULT NULL, ADD COLUMN IF NOT EXISTS data_aggiornamento DATETIME NULL DEFAULT NULL;
ALTER TABLE playlist_brano ADD COLUMN IF NOT EXISTS data_aggiunta DATETIME NULL DEFAULT NULL;
ALTER TABLE preferenza ADD COLUMN IF NOT EXISTS data DATETIME NULL DEFAULT NULL;
ALTER TABLE valutazione ADD COLUMN IF NOT EXISTS data DATETIME NULL DEFAULT NULL;
ALTER TABLE reazione ADD COLUMN IF NOT EXISTS data_ora DATETIME NULL DEFAULT NULL;
ALTER TABLE commento ADD COLUMN IF NOT EXISTS data_ora DATETIME NULL DEFAULT NULL;
ALTER TABLE ascolto ADD COLUMN IF NOT EXISTS visibilita ENUM('privato','classe') NOT NULL DEFAULT 'privato';
CREATE TABLE IF NOT EXISTS preferenza_artista (id_utente INT UNSIGNED NOT NULL,id_artista INT UNSIGNED NOT NULL,visibilita ENUM('privato','classe') NOT NULL DEFAULT 'privato',data DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,PRIMARY KEY(id_utente,id_artista),FOREIGN KEY(id_utente) REFERENCES utente(id_utente) ON DELETE CASCADE,FOREIGN KEY(id_artista) REFERENCES artista(id_artista) ON DELETE CASCADE) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS preferenza_genere (id_utente INT UNSIGNED NOT NULL,id_genere INT UNSIGNED NOT NULL,visibilita ENUM('privato','classe') NOT NULL DEFAULT 'privato',data DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,PRIMARY KEY(id_utente,id_genere),FOREIGN KEY(id_utente) REFERENCES utente(id_utente) ON DELETE CASCADE,FOREIGN KEY(id_genere) REFERENCES genere(id_genere) ON DELETE CASCADE) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS preferenza_album (id_utente INT UNSIGNED NOT NULL,id_album INT UNSIGNED NOT NULL,visibilita ENUM('privato','classe') NOT NULL DEFAULT 'privato',data DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,PRIMARY KEY(id_utente,id_album),FOREIGN KEY(id_utente) REFERENCES utente(id_utente) ON DELETE CASCADE,FOREIGN KEY(id_album) REFERENCES album(id_album) ON DELETE CASCADE) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS ritmora_schema (versione VARCHAR(20) PRIMARY KEY) ENGINE=InnoDB;
INSERT IGNORE INTO ritmora_schema VALUES ('0.2');

-- Eseguire sul database Ritmora v0.2 esistente. Nessuna cancellazione.
CREATE TABLE IF NOT EXISTS invito_professore (
 codice_hash CHAR(64) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 email VARCHAR(190) NOT NULL,
 creato_il DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 scade_il DATETIME NOT NULL,
 usato_il DATETIME NULL,
 INDEX (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
INSERT IGNORE INTO ritmora_schema (versione) VALUES ('0.2.1');

-- Selezionare il database Ritmora esistente in phpMyAdmin.
ALTER TABLE utente
  ADD COLUMN IF NOT EXISTS classe_astrobeat VARCHAR(4) NULL,
  ADD COLUMN IF NOT EXISTS consenso_generi TINYINT(1) NOT NULL DEFAULT 0;
INSERT IGNORE INTO ritmora_schema (versione) VALUES ('astrobeat-0.3');

START TRANSACTION;
INSERT IGNORE INTO artista(nome) VALUES ('Astrobeat Lab'),('Laboratorio Onde');
INSERT IGNORE INTO genere(nome) VALUES ('Elettronica');
INSERT IGNORE INTO brano(titolo,durata_sec,fonte,id_esterno,url_audio,licenza) VALUES ('Aurora',20,'autorizzato','astrobeat-aurora','assets/astrobeat/audio/aurora.mp3','Brano dimostrativo originale Astrobeat');
INSERT IGNORE INTO brano_genere(id_brano,id_genere) SELECT b.id_brano,g.id_genere FROM brano b JOIN genere g ON g.nome='Elettronica' WHERE b.fonte='autorizzato' AND b.id_esterno='astrobeat-aurora';
INSERT IGNORE INTO brano_artista(id_brano,id_artista,ruolo) SELECT b.id_brano,a.id_artista,'principale' FROM brano b JOIN artista a ON a.nome='Astrobeat Lab' WHERE b.fonte='autorizzato' AND b.id_esterno='astrobeat-aurora';
INSERT IGNORE INTO genere(nome) VALUES ('Pop');
INSERT IGNORE INTO brano(titolo,durata_sec,fonte,id_esterno,url_audio,licenza) VALUES ('Dopo la campanella',18,'autorizzato','astrobeat-dopo-la-campanella','assets/astrobeat/audio/dopo-la-campanella.mp3','Brano dimostrativo originale Astrobeat');
INSERT IGNORE INTO brano_genere(id_brano,id_genere) SELECT b.id_brano,g.id_genere FROM brano b JOIN genere g ON g.nome='Pop' WHERE b.fonte='autorizzato' AND b.id_esterno='astrobeat-dopo-la-campanella';
INSERT IGNORE INTO brano_artista(id_brano,id_artista,ruolo) SELECT b.id_brano,a.id_artista,'principale' FROM brano b JOIN artista a ON a.nome='Astrobeat Lab' WHERE b.fonte='autorizzato' AND b.id_esterno='astrobeat-dopo-la-campanella';
INSERT IGNORE INTO brano_artista(id_brano,id_artista,ruolo) SELECT b.id_brano,a.id_artista,'featuring' FROM brano b JOIN artista a ON a.nome='Laboratorio Onde' WHERE b.fonte='autorizzato' AND b.id_esterno='astrobeat-dopo-la-campanella';
INSERT IGNORE INTO genere(nome) VALUES ('Lo-fi');
INSERT IGNORE INTO brano(titolo,durata_sec,fonte,id_esterno,url_audio,licenza) VALUES ('Orbita lenta',26,'autorizzato','astrobeat-orbita-lenta','assets/astrobeat/audio/orbita-lenta.mp3','Brano dimostrativo originale Astrobeat');
INSERT IGNORE INTO brano_genere(id_brano,id_genere) SELECT b.id_brano,g.id_genere FROM brano b JOIN genere g ON g.nome='Lo-fi' WHERE b.fonte='autorizzato' AND b.id_esterno='astrobeat-orbita-lenta';
INSERT IGNORE INTO brano_artista(id_brano,id_artista,ruolo) SELECT b.id_brano,a.id_artista,'principale' FROM brano b JOIN artista a ON a.nome='Laboratorio Onde' WHERE b.fonte='autorizzato' AND b.id_esterno='astrobeat-orbita-lenta';
INSERT IGNORE INTO genere(nome) VALUES ('Pop');
INSERT IGNORE INTO brano(titolo,durata_sec,fonte,id_esterno,url_audio,licenza) VALUES ('Luce di ritorno',19,'autorizzato','astrobeat-luce-di-ritorno','assets/astrobeat/audio/luce-di-ritorno.mp3','Brano dimostrativo originale Astrobeat');
INSERT IGNORE INTO brano_genere(id_brano,id_genere) SELECT b.id_brano,g.id_genere FROM brano b JOIN genere g ON g.nome='Pop' WHERE b.fonte='autorizzato' AND b.id_esterno='astrobeat-luce-di-ritorno';
INSERT IGNORE INTO brano_artista(id_brano,id_artista,ruolo) SELECT b.id_brano,a.id_artista,'principale' FROM brano b JOIN artista a ON a.nome='Astrobeat Lab' WHERE b.fonte='autorizzato' AND b.id_esterno='astrobeat-luce-di-ritorno';
COMMIT;
