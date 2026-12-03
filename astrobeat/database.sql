CREATE DATABASE IF NOT EXISTS astrobeat CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE astrobeat;
CREATE TABLE IF NOT EXISTS users (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nickname VARCHAR(30) NOT NULL UNIQUE,
  email VARCHAR(254) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS sessions (
  digest CHAR(64) CHARACTER SET ascii PRIMARY KEY,
  user_id BIGINT UNSIGNED NOT NULL,
  expires BIGINT UNSIGNED NOT NULL,
  INDEX(expires),
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Estensione scuola. Si può reimportare anche sulla prima versione di Astrobeat.
CREATE TABLE IF NOT EXISTS student_profiles (
  user_id BIGINT UNSIGNED PRIMARY KEY,
  classe VARCHAR(8) NOT NULL,
  INDEX(classe), FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS tracks (
  id INT UNSIGNED PRIMARY KEY, title VARCHAR(160) NOT NULL, genre VARCHAR(50) NOT NULL,
  seconds SMALLINT UNSIGNED NOT NULL CHECK(seconds > 0),
  file VARCHAR(80) NOT NULL UNIQUE,
  album VARCHAR(160), released_on DATE, production_year SMALLINT UNSIGNED
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS artists (id INT UNSIGNED PRIMARY KEY,name VARCHAR(160) NOT NULL) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS track_artists (
  track_id INT UNSIGNED NOT NULL, artist_id INT UNSIGNED NOT NULL,
  PRIMARY KEY(track_id,artist_id),
  FOREIGN KEY(track_id) REFERENCES tracks(id), FOREIGN KEY(artist_id) REFERENCES artists(id)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS playlists (
  user_id BIGINT UNSIGNED PRIMARY KEY, name VARCHAR(60) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS playlist_tracks (
  user_id BIGINT UNSIGNED NOT NULL, track_id INT UNSIGNED NOT NULL,
  PRIMARY KEY(user_id,track_id),
  FOREIGN KEY(user_id) REFERENCES playlists(user_id) ON DELETE CASCADE, FOREIGN KEY(track_id) REFERENCES tracks(id)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS reviews (
  user_id BIGINT UNSIGNED NOT NULL, track_id INT UNSIGNED NOT NULL, stars TINYINT UNSIGNED NOT NULL CHECK(stars BETWEEN 1 AND 5),
  PRIMARY KEY(user_id,track_id), FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE, FOREIGN KEY(track_id) REFERENCES tracks(id)
) ENGINE=InnoDB;
START TRANSACTION;
INSERT INTO artists (id,name) VALUES(1,'Astrobeat Lab'),(2,'Laboratorio Onde') ON DUPLICATE KEY UPDATE id=VALUES(id);
INSERT INTO tracks (id,title,genre,seconds,file,album,released_on,production_year) VALUES
(1,'Aurora','Elettronica',20,'aurora','Sessioni di laboratorio','2026-12-03',2026),
(2,'Dopo la campanella','Pop',18,'dopo-la-campanella','Sessioni di laboratorio','2026-12-03',2026),
(3,'Orbita lenta','Lo-fi',26,'orbita-lenta','Sessioni di laboratorio','2026-12-03',2026),
(4,'Luce di ritorno','Pop',19,'luce-di-ritorno','Sessioni di laboratorio','2026-12-03',2026)
ON DUPLICATE KEY UPDATE id=VALUES(id);
INSERT INTO track_artists (track_id,artist_id) VALUES(1,1),(2,1),(2,2),(3,2),(4,1) ON DUPLICATE KEY UPDATE artist_id=VALUES(artist_id);
COMMIT;
