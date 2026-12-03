<?php
// Catalogo editoriale locale; i link diretti sono soggetti alla disponibilità delle emittenti.
return json_decode(<<<'JSON'
[
  {
    "name": "Radio DEEJAY",
    "region": "Italia",
    "meta": "Italia · Pop e hit",
    "url": "https://4c4b867c89244861ac216426883d1ad0.msvdn.net/radiodeejay/radiodeejay/master_ma.m3u8",
    "hls": true,
    "homepage": "https://www.deejay.it/on-air/"
  },
  {
    "name": "Radio 105",
    "region": "Italia",
    "meta": "Italia · Pop / hip hop",
    "url": "https://icecast.unitedradio.it/Radio105.mp3",
    "homepage": "https://www.105.net/"
  },
  {
    "name": "RTL 102.5",
    "region": "Italia",
    "meta": "Italia · Hit internazionali",
    "homepage": "https://www.rtl.it/radio/",
    "lookup": "RTL 102.5",
    "country": "IT"
  },
  {
    "name": "RDS",
    "region": "Italia",
    "meta": "Italia · Grandi successi",
    "homepage": "https://www.rds.it/",
    "lookup": "RDS",
    "country": "IT"
  },
  {
    "name": "Radio Italia",
    "region": "Italia",
    "meta": "Italia · Musica italiana",
    "homepage": "https://www.radioitalia.it/",
    "lookup": "Radio Italia",
    "country": "IT"
  },
  {
    "name": "Virgin Radio",
    "region": "Italia",
    "meta": "Italia · Rock",
    "url": "https://icecast.unitedradio.it/Virgin.mp3",
    "homepage": "https://www.virginradio.it/"
  },
  {
    "name": "Radio Kiss Kiss",
    "region": "Italia",
    "meta": "Italia · Pop e hit",
    "homepage": "https://kisskiss.it/",
    "lookup": "Radio Kiss Kiss",
    "country": "IT"
  },
  {
    "name": "Z100 New York",
    "region": "America",
    "meta": "USA · Top 40",
    "homepage": "https://z100.iheart.com/",
    "lookup": "Z100",
    "country": "US"
  },
  {
    "name": "102.7 KIIS FM",
    "region": "America",
    "meta": "USA · Pop / Top 40",
    "homepage": "https://kiisfm.iheart.com/",
    "lookup": "KIIS",
    "country": "US"
  },
  {
    "name": "Capital UK",
    "region": "Europa",
    "meta": "Regno Unito · Top 40",
    "homepage": "https://www.capitalfm.com/radio/",
    "lookup": "Capital",
    "country": "GB"
  },
  {
    "name": "Only Hits",
    "region": "Global",
    "meta": "Internazionale · Dance / house",
    "url": "https://cdn.onlyhitsradio.net/onlyhits",
    "homepage": "https://onlyhit.us/en/"
  },
  {
    "name": "Top Hits",
    "region": "Global",
    "meta": "Internazionale · Hit contemporanee",
    "url": "https://cdn.onlyhitsradio.net/tophits",
    "homepage": "https://onlyhit.us/en/"
  },
  {
    "name": "Only Hits K-Pop",
    "region": "Asia",
    "meta": "Corea · K-Pop",
    "url": "https://cdn.onlyhitsradio.net/kpop",
    "homepage": "https://onlyhit.us/en/radio/kpop"
  },
  {
    "name": "Only Hits Japan",
    "region": "Asia",
    "meta": "Giappone · J-Pop / anime",
    "url": "https://cdn.onlyhitsradio.net/japan",
    "homepage": "https://onlyhit.us/en/radio/japan"
  }
]
JSON
, true, 512, JSON_THROW_ON_ERROR);
