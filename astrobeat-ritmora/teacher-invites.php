<?php
// Called inside the same transaction as account creation. Rollback restores an unused invite.
function consumeTeacherInvite(string $code,string $email): void {
    need(preg_match('/^[a-f0-9]{48}$/D',strtolower($code))===1,'Invito professore non valido.');
    $hash=hash('sha256',strtolower($code));
    $row=q('UPDATE invito_professore SET usato_il=NOW() WHERE codice_hash=? AND email=? AND usato_il IS NULL AND scade_il>NOW()',[$hash,strtolower(trim($email))]);
    need($row->rowCount()===1,'Invito professore non valido, scaduto, già usato o associato a un’altra email.');
}
