# Astrobeat · progetto musicale scolastico

Web app PHP/JavaScript + MariaDB/MySQL per XAMPP, nata come Listen Me / Ritmora. Il repository mantiene il nome listen-me.

**Ultima release pubblicata:** [Astrobeat 0.3.1 Lunar](https://github.com/SirConcilio/listen-me/releases/tag/Astrobeat_v0.3.1), versione di test dell'interfaccia, non prova del collaudo scolastico. [Ritmora v0.2.2](https://github.com/SirConcilio/listen-me/releases/tag/v0.2.2) è una patch storica per la v0.2.1, non l'ultima release Astrobeat.

## Inizia qui
- **[RIPRESA.md](RIPRESA.md)**: stato, base da scegliere, verifica del vincolo una playlist per studente, sequenza di sviluppo e metodo Qwen/Astra.
- [Requisiti collaborativi](docs/requisiti-collaborativi-astrobeat.md) e [issue #2](https://github.com/SirConcilio/listen-me/issues/2): attività scolastiche da implementare e verifica con il gruppo.
- [Modello E/R e SQL didattico](docs/progettazione-scolastica/README.md): consultare solo per database, relazione o esercizi; non è una migrazione operativa.

## Sorgenti e installazione
| Cartella | Destinazione |
|---|---|
| [astrobeat-ritmora](astrobeat-ritmora/README.md) | Integrazione Astrobeat 0.3 con le funzioni Ritmora v0.2.2, base candidata per il lavoro condiviso. |
| [astrobeat](astrobeat/README.md) | Base scolastica separata, quattro tracce originali, playlist unica e statistiche aggregate. |
 
Non mischiare i database delle due cartelle. L'installazione e i test su XAMPP/Windows e telefono fisico restano da verificare. Usare una copia di test e dati sintetici.

## Storico
[CHANGELOG](CHANGELOG.md) · [Release](https://github.com/SirConcilio/listen-me/releases) · [Checklist Ritmora storica](https://github.com/SirConcilio/listen-me/issues/1). Il [README integrale precedente](docs/archivio/2026-12-30/README.md) è preservato nello stesso blob Git; i collegamenti originali funzionano nella [snapshot precedente](https://github.com/SirConcilio/listen-me/tree/eac7649a7310a98090fc4390f277645c03bcc6dc). Non leggere l'archivio a ogni sessione.
