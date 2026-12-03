# Astrobeat per la scuola

Applicazione web per PC e telefono in PHP, JavaScript e MariaDB. Gli studenti possono ascoltare quattro brani dimostrativi originali, creare una playlist personale, votare i brani da una a cinque stelle e consultare le preferenze aggregate. Il catalogo iniziale funziona anche senza chiavi API o una connessione a servizi musicali.

## Aggiornamento grafico · Lunar

Logo SVG a luna crescente, marchio più grande, stelle scintillanti e meteore in CSS. Meno meteore su telefono e supporto a movimento ridotto. Nessuna modifica al backend o al database; nessuna release pubblicata. Il restyling è adattato alla base presente in questo repository, distinta dalla versione compatta dello ZIP.

## Installazione su XAMPP

1. Copia la cartella `astrobeat` in `C:\xampp\htdocs` e avvia Apache e MySQL.
2. In [phpMyAdmin](http://localhost/phpmyadmin/) scegli **Importa**, seleziona `database.sql` e avvia l’importazione. Lo script crea il database `astrobeat`, le tabelle e i brani dimostrativi.
3. Per credenziali MariaDB personalizzate copia `config.php` in `config.local.php` e modifica la copia.
4. Apri [Astrobeat in locale](http://localhost/astrobeat/), registrati e accedi. In **Preferenze** puoi indicare la classe usando anno e sezione, per esempio 5A.

Per aggiornare la prima base Astrobeat, conserva eventuali impostazioni personali copiandole in `config.local.php` prima di sostituire i file. Reimporta lo stesso SQL sul database Astrobeat esistente. Le nuove tabelle affiancano utenti e sessioni e i dati dimostrativi si possono importare più volte. Ritmora v0.2.2 usa un’installazione separata.

Sul telefono, con il PC acceso, connettiti allo stesso Wi-Fi e apri `http://IP-DEL-PC/astrobeat/` usando l’IPv4 della scheda di rete attiva del PC. Apache deve essere raggiungibile sulla rete locale.

## Percorso per la demo in classe

- In **Catalogo** scegli il pulsante di riproduzione accanto a un brano. Il lettore permette di mettere in pausa e spostarsi nella traccia.
- In **La mia playlist** crea la tua raccolta, poi aggiungi o rimuovi i brani dal catalogo. Il database ammette al massimo una playlist per account e una sola copia di ogni brano nella raccolta.
- Il voto è personale e aggiornabile. Gli artisti sono collegati ai brani tramite una tabella ponte che permette le collaborazioni.
- In **Preferenze** imposta la classe. Ogni genere conta gli studenti distinti che lo hanno salvato. Una riga appare con almeno tre studenti nel gruppo. Le classifiche mostrano i salvataggi. Questa versione non registra cronologie di ascolto.
- Per una prova scegli la stessa classe su tre account di laboratorio e salva almeno un brano Pop in ciascuna playlist. La riga Pop mostra tre studenti anche se uno di loro salva entrambi i brani Pop.

Il controllo di proprietà usa la sessione sul server. L’app non mostra playlist personali di altri utenti. La classe è autodichiarata in questa versione. Prima dell’uso ufficiale in istituto restano da realizzare l’assegnazione verificata delle classi e gli inviti per i docenti. La documentazione concettuale e gli esercizi SQL completi sono nella [progettazione scolastica](../docs/progettazione-scolastica/README.md).

## Verifiche

Collaudo del backend con PHP 8.4 e MariaDB 11.8 su Linux. Verificati importazione ripetuta, registrazione, accesso, sessioni, isolamento delle playlist, voti, aggiunte e rimozioni, soglie di aggregazione e disponibilità dei quattro file audio. Il collaudo su XAMPP per Windows e su smartphone fisico è ancora da effettuare.
