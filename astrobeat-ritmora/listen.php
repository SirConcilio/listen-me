<?php
require __DIR__.'/bootstrap.php';
header('Content-Type: application/json; charset=utf-8');
try {
    need($_SERVER['REQUEST_METHOD']==='POST'); checkcsrf();
    need(uid());$db->beginTransaction();$u=one('SELECT consenso_ascolti,ruolo FROM utente WHERE id_utente=? FOR UPDATE',[uid()]);need($u && $u['consenso_ascolti'] && $u['ruolo']!=='professore');
    $id=(int)($_POST['id']??0); $token=field('token',32);
    need(preg_match('/^[a-f0-9]{32}$/D',$token));
    need(rateLimit('listen-user',(string)uid(),150,60));
    $track=one("SELECT durata_sec FROM brano WHERE id_brano=? AND fonte='autorizzato' AND url_audio IS NOT NULL",[$id]); need($track);
    $action=$_POST['action']??'';
    if($action==='start'){
        q('INSERT IGNORE INTO ascolto(id_utente,id_brano,token) VALUES(?,?,?)',[uid(),$id,$token]);
    } elseif($action==='tick') {
        $seconds=filter_var($_POST['seconds']??null,FILTER_VALIDATE_INT); need($seconds!==false && $seconds>=1 && $seconds<=30);
        $row=one('SELECT id_ascolto,durata_ascoltata_sec,TIMESTAMPDIFF(SECOND,inizio,NOW()) elapsed FROM ascolto WHERE id_utente=? AND id_brano=? AND token=? FOR UPDATE',[uid(),$id,$token]); need($row);
        $total=min((int)$track['durata_sec'],(int)$row['elapsed']+2,(int)$row['durata_ascoltata_sec']+$seconds);
        q('UPDATE ascolto SET durata_ascoltata_sec=GREATEST(durata_ascoltata_sec,?),ultimo_tick=NOW() WHERE id_ascolto=?',[$total,$row['id_ascolto']]);
    } else {need(false);}
    $db->commit();echo json_encode(['ok'=>true]);
} catch(Throwable $e) {if($db->inTransaction())$db->rollBack();http_response_code(400);echo json_encode(['ok'=>false,'error'=>'Richiesta non valida.']);}
