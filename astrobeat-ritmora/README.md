# Astrobeat 0.3

Astrobeat 0.3 applica la grafica della base Astrobeat al codice Ritmora v0.2.2. Mantiene ricerca, radio, lettore compatto con coda, gruppi, community, playlist e accesso docenti tramite invito.

## Installazione con XAMPP

Per iniziare da zero, copia la cartella in `C:\xampp\htdocs\astrobeat-ritmora`, avvia Apache e MySQL e importa `installa_astrobeat.sql` da phpMyAdmin. Si crea il database `astrobeat_ritmora` con quattro brani originali. Apri http://localhost/astrobeat-ritmora/. Se scarichi i sorgenti da GitHub, copia `config.example.php` in `config.php`.

Per aggiornare Ritmora v0.2.2, fai un backup della cartella e del database, poi conserva i file `config.php` e `music-config.local.php` della tua installazione. Copia i file aggiornati e, in phpMyAdmin, seleziona il database Ritmora esistente e importa `migrazione_astrobeat.sql`. Per aggiungere i quattro brani originali importa anche `demo_astrobeat.sql` nello stesso database. Le migrazioni mantengono gli account e le raccolte dell’installazione Ritmora e la configurazione delle integrazioni. I dati della precedente demo Astrobeat appartengono a uno schema diverso.

La ricerca YouTube usa la configurazione già prevista da Ritmora. Per provarlo da telefono, con il PC acceso sullo stesso Wi-Fi, apri `http://IP-DEL-PC/astrobeat-ritmora/` con l’IPv4 del PC.

## Statistiche della scuola

Lo studente può indicare la classe e scegliere di contribuire alle preferenze scolastiche dal **Profilo**. In **Statistiche** i generi aggregano gli studenti distinti, a partire da tre studenti per risultato. Le classifiche di genere usano i brani salvati in playlist e rimangono indipendenti dalle statistiche degli ascolti. Si possono mantenere più playlist come in Ritmora. La classe è autodichiarata.
