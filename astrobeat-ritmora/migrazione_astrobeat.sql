-- Selezionare il database Ritmora esistente in phpMyAdmin.
ALTER TABLE utente
  ADD COLUMN IF NOT EXISTS classe_astrobeat VARCHAR(4) NULL,
  ADD COLUMN IF NOT EXISTS consenso_generi TINYINT(1) NOT NULL DEFAULT 0;
INSERT IGNORE INTO ritmora_schema (versione) VALUES ('astrobeat-0.3');
