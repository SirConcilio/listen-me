<?php
declare(strict_types=1);
require __DIR__ . '/common.php';
$action = $_GET['action'] ?? '';
$method = $_SERVER['REQUEST_METHOD'];
$isRead = $action === 'me' && $method === 'GET';
if (!$isRead && ($method !== 'POST' || !in_array($action, ['register','login','logout'], true))) {
    fail('Richiesta sconosciuta.', 404);
}
if (!$isRead && (strpos($_SERVER['CONTENT_TYPE'] ?? '', 'application/json') !== 0 ||
    ($_SERVER['HTTP_SEC_FETCH_SITE'] ?? '') === 'cross-site')) {
    fail('Richiesta non valida.', 403);
}
$raw = $_COOKIE['astrobeat_session'] ?? '';
$old = is_string($raw) && preg_match('/^[a-f0-9]{64}$/D', $raw) ? hash('sha256', $raw) : null;
if ($isRead && !$old) reply(['user' => null]);

try {
    $db = database();
    if ($isRead) {
        $user = query($db, 'SELECT u.nickname,u.email FROM sessions s JOIN users u ON u.id=s.user_id WHERE s.digest=? AND s.expires>?', [$old,time()])->fetch();
        if (!$user) sessionCookie('', 1);
        reply(['user' => $user ?: null]);
    }
    if ($action === 'logout') {
        if ($old) query($db, 'DELETE FROM sessions WHERE digest=?', [$old]);
        sessionCookie('',1);
        reply(['user' => null]);
    }
    $data = json_decode(file_get_contents('php://input'), true);
    $password = $data['password'] ?? null;
    if (!is_string($password) || $password === '' || strlen($password) > 512) fail('Controlla i dati inseriti.', 400);
    // Pre-hashing preserves the full password even with bcrypt’s 72-byte input limit.
    $passwordKey = base64_encode(hash('sha384', $password, true));
    $db->beginTransaction();
    if ($action === 'register') {
        $nickname = trim((string)($data['nickname'] ?? ''));
        $email = strtolower(trim((string)($data['email'] ?? '')));
        if (!preg_match('/^[a-zA-Z0-9_]{3,30}$/D', $nickname) || !filter_var($email, FILTER_VALIDATE_EMAIL)
            || strlen($email)>254 || preg_match_all('/./us',$password)<8 || $password !== ($data['confirm'] ?? null)) {
            fail('Controlla nome utente, email e conferma password.', 400);
        }
        query($db, 'INSERT INTO users (nickname,email,password_hash) VALUES (?,?,?)',
            [$nickname,$email,password_hash($passwordKey, PASSWORD_DEFAULT)]);
        $uid = $db->lastInsertId();
    } else {
        $identity = trim((string)($data['identity'] ?? ''));
        $row = query($db, 'SELECT id,nickname,email,password_hash FROM users WHERE nickname=? OR email=?',[$identity,$identity])->fetch();
        if (!$row || !password_verify($passwordKey, $row['password_hash'])) fail('Email, nome utente o password errati.', 401);
        $uid = $row['id']; $nickname = $row['nickname']; $email = $row['email'];
    }
    $remember = ($data['remember'] ?? false) === true;
    $expires = time() + ($remember ? 30*86400 : 12*3600);
    $token = bin2hex(random_bytes(32));
    query($db, 'INSERT INTO sessions (digest,user_id,expires) VALUES (?,?,?)', [hash('sha256',$token),$uid,$expires]);
    if ($old) query($db, 'DELETE FROM sessions WHERE digest=?',[$old]);
    query($db, 'DELETE FROM sessions WHERE expires<=?',[time()]);
    $db->commit();
    sessionCookie($token, $remember ? $expires : 0);
    reply(['user'=>['nickname'=>$nickname, 'email'=>$email]]);
} catch (Throwable $e) {
    if (isset($db) && $db->inTransaction()) $db->rollBack();
    if ($e instanceof PDOException && (int)($e->errorInfo[1] ?? 0) === 1062) fail('Email o nome utente già in uso.', 409);
    error_log('Astrobeat: ' . $e->getMessage());
    fail('Database non disponibile. Verifica MySQL, config.php e l’importazione di database.sql.', 503);
}
