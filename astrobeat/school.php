<?php
declare(strict_types=1);
require __DIR__ . '/common.php';
try {
    $db = database();
    $token = $_COOKIE['astrobeat_session'] ?? '';
    if (!is_string($token) || !preg_match('/^[a-f0-9]{64}$/D', $token)) fail('Accedi di nuovo per continuare.', 401);
    $uid = query($db, 'SELECT user_id FROM sessions WHERE digest=? AND expires>?', [hash('sha256',$token),time()])->fetchColumn();
    if (!$uid) fail('Accedi di nuovo per continuare.', 401);
    $q = json_decode(file_get_contents(__DIR__ . '/school/queries.json'), true, 512, JSON_THROW_ON_ERROR);
    $method = $_SERVER['REQUEST_METHOD'];
    if ($method === 'POST') {
        if (strpos($_SERVER['CONTENT_TYPE'] ?? '', 'application/json') !== 0 || ($_SERVER['HTTP_SEC_FETCH_SITE'] ?? '') === 'cross-site') fail('Richiesta non valida.',403);
        $d = json_decode(file_get_contents('php://input'),true);
        $action = $d['action'] ?? '';
        if ($action === 'class') {
            $class = strtoupper(trim((string)($d['value'] ?? '')));
            if (!preg_match('/^[1-5][A-Z]{1,3}$/D',$class)) fail('Usa anno e sezione, ad esempio 5A.',400);
            query($db,'INSERT INTO student_profiles(user_id,classe) VALUES(?,?) ON DUPLICATE KEY UPDATE classe=VALUES(classe)',[$uid,$class]);
        } elseif ($action === 'playlist') {
            $name = trim((string)($d['value'] ?? ''));
            if ($name === '' || preg_match_all('/./us',$name)>60) fail('Scegli un nome da 1 a 60 caratteri.',400);
            query($db,$q['createPlaylist'],[$uid,$name]);
        } elseif (in_array($action,['add','remove','rate'],true)) {
            $track = $d['track'] ?? null;
            if (!is_int($track) || !query($db,'SELECT id FROM tracks WHERE id=?',[$track])->fetchColumn()) fail('Brano sconosciuto.',404);
            if ($action === 'rate') {
                $stars = $d['value'] ?? null;
                if (!is_int($stars) || $stars<1 || $stars>5) fail('Scegli da 1 a 5 stelle.',400);
                query($db,'INSERT INTO reviews(user_id,track_id,stars) VALUES(?,?,?) ON DUPLICATE KEY UPDATE stars=VALUES(stars)',[$uid,$track,$stars]);
            } else {
                if (!query($db,$q['playlist'],[$uid])->fetch()) fail('Crea prima la tua playlist.',409);
                if ($action === 'add') query($db,'INSERT INTO playlist_tracks(user_id,track_id) VALUES(?,?) ON DUPLICATE KEY UPDATE track_id=VALUES(track_id)',[$uid,$track]);
                else query($db,$q['remove'],[$uid,$track]);
            }
        } else fail('Azione sconosciuta.',400);
    } elseif ($method !== 'GET') fail('Metodo non consentito.',405);
    $db->beginTransaction();
    $class = query($db,$q['class'],[$uid])->fetchColumn() ?: null;
    $playlistName = query($db,$q['playlist'],[$uid])->fetchColumn();
    $result = ['classe'=>$class,'playlist'=>$playlistName === false ? null : $playlistName,
        'tracks'=>query($db,$q['catalog'],[$uid,$uid])->fetchAll(),
        'schoolStats'=>query($db,$q['schoolStats'])->fetchAll(),
        'classStats'=>$class ? query($db,$q['classStats'],[$class])->fetchAll() : []];
    $db->commit();
    reply($result);
} catch (Throwable $e) {
    if (isset($db) && $db->inTransaction()) $db->rollBack();
    if ($e instanceof PDOException && (int)($e->errorInfo[1] ?? 0) === 1062) fail('Hai già una playlist personale.',409);
    error_log('Astrobeat scuola: ' . $e->getMessage());
    fail('Area scolastica non disponibile. Controlla l’importazione di database.sql.',503);
}
