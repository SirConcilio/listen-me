<?php
declare(strict_types=1);
function securityHeaders(): void {
    header('X-Content-Type-Options: nosniff');
    header('X-Frame-Options: DENY');
    header('Referrer-Policy: strict-origin-when-cross-origin');
    header('Permissions-Policy: camera=(), microphone=(), geolocation=()');
    header('Cache-Control: no-store, private');
    // HLS.js usa richieste HTTPS per manifest, segmenti e chiavi; nessun proxy lato server.
    $connections="'self' https:";
    header("Content-Security-Policy: default-src 'self'; base-uri 'self'; object-src 'none'; frame-ancestors 'none'; form-action 'self'; script-src 'self' https://cdn.jsdelivr.net/npm/hls.js@1.7.4/dist/hls.min.js https://www.youtube.com https://s.ytimg.com; style-src 'self'; img-src 'self' https: data:; media-src 'self' https: blob:; frame-src https://www.youtube-nocookie.com; connect-src $connections; worker-src 'self'");
}
// Limitatore condiviso tra sessioni sullo stesso server. Non fidarsi di X-Forwarded-For.
function rateLimit(string $bucket, string $identity, int $max, int $window): bool {
    $dir = sys_get_temp_dir().DIRECTORY_SEPARATOR.'ritmora-'.hash('sha256', __DIR__);
    if (!is_dir($dir) && !@mkdir($dir, 0700, true) && !is_dir($dir)) return false;
    $file = $dir.DIRECTORY_SEPARATOR.hash('sha256', $bucket.'|'.$identity).'.json';
    $fp = @fopen($file, 'c+');
    if (!$fp) return false;
    if (!flock($fp, LOCK_EX)) { fclose($fp); return false; }
    $raw = stream_get_contents($fp);
    $state = json_decode($raw ?: 'null', true);
    $now = time();
    if (!is_array($state) || ($state['until'] ?? 0) <= $now) $state = ['until'=>$now+$window,'count'=>0];
    $allowed = $state['count'] < $max;
    if ($allowed) $state['count']++;
    rewind($fp); ftruncate($fp, 0); fwrite($fp, json_encode($state)); fflush($fp);
    flock($fp, LOCK_UN); fclose($fp);
    return $allowed;
}
function clientIp(): string { return (string)($_SERVER['REMOTE_ADDR'] ?? 'local'); }
function audioAllowed(string $url, array $hosts): bool {
    if (!filter_var($url, FILTER_VALIDATE_URL)) return false;
    $parts = parse_url($url);
    if (!$parts || ($parts['scheme'] ?? '') !== 'https' || isset($parts['user'], $parts['pass']) || isset($parts['user']) || isset($parts['pass'])) return false;
    if (isset($parts['port']) && $parts['port'] !== 443) return false;
    $host = strtolower($parts['host'] ?? '');
    return $host !== '' && in_array($host, array_map('strtolower', $hosts), true);
}
