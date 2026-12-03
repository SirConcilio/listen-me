<?php
declare(strict_types=1);
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');
header('X-Content-Type-Options: nosniff');

function reply(array $data, int $status = 200): void {
    http_response_code($status);
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_INVALID_UTF8_SUBSTITUTE);
    exit;
}
function fail(string $message, int $status): void { reply(['error' => $message], $status); }
function query(PDO $db, string $sql, array $parameters = []): PDOStatement {
    $stmt = $db->prepare($sql);
    $stmt->execute($parameters);
    return $stmt;
}
function sessionCookie(string $value, int $expiry): void {
    $path = rtrim(str_replace('\\', '/', dirname($_SERVER['SCRIPT_NAME'])), '/') . '/';
    setcookie('astrobeat_session', $value, [
        'expires' => $expiry, 'path' => $path,
        'secure' => isset($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off',
        'httponly' => true, 'samesite' => 'Lax'
    ]);
}

function database(): PDO {
    $local = __DIR__ . '/config.local.php';
    $cfg = require (is_file($local) ? $local : __DIR__ . '/config.php');
    return new PDO("mysql:host={$cfg['host']};dbname={$cfg['database']};charset=utf8mb4",
        $cfg['username'], $cfg['password'], [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ]);
}
