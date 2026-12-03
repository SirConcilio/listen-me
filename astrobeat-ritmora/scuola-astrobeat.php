<?php
function generiAstrobeat(?string $classe = null): array
{
    $filter = $classe === null ? '' : ' AND u.classe_astrobeat = ?';
    return all(
        "SELECT g.nome, COUNT(DISTINCT u.id_utente) AS studenti
         FROM utente u
         JOIN playlist p ON p.id_utente = u.id_utente
         JOIN playlist_brano pb ON pb.id_playlist = p.id_playlist
         JOIN brano_genere bg ON bg.id_brano = pb.id_brano
         JOIN genere g ON g.id_genere = bg.id_genere
         WHERE u.ruolo = 'studente' AND u.consenso_generi = 1
           AND g.nome <> 'Da classificare' $filter
         GROUP BY g.id_genere, g.nome
         HAVING COUNT(DISTINCT u.id_utente) >= 3
         ORDER BY studenti DESC, g.nome",
        $classe === null ? [] : [$classe]
    );
}
