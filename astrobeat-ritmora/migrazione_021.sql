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
