<?php
declare(strict_types=1);
require_once __DIR__.'/security.php';
securityHeaders();
ini_set('session.use_strict_mode', '1');
session_set_cookie_params(['httponly'=>true,'samesite'=>'Lax','secure'=>!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS']!=='off']);
session_name('RITMORA_TEST');
session_start();
if (!is_file(__DIR__.'/config.php')) { http_response_code(503); exit('Configurazione mancante. Questo ZIP aggiorna una copia esistente: recupera config.php e il database originale dal backup.'); }
$c=require __DIR__.'/config.php';
try {$db=new PDO("mysql:host={$c['host']};port={$c['port']};dbname={$c['db']};charset=utf8mb4",$c['user'],$c['password'],[PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION,PDO::ATTR_EMULATE_PREPARES=>false]);} catch(PDOException $e){http_response_code(503); exit('Database non disponibile. Importa il file installa_astrobeat.sql in phpMyAdmin e controlla config.php.');}
function q($sql,$p=[]){global $db;$s=$db->prepare($sql);$s->execute($p);return $s;}
function all($s,$p=[]){return q($s,$p)->fetchAll(PDO::FETCH_ASSOC);}
function one($s,$p=[]){return q($s,$p)->fetch(PDO::FETCH_ASSOC);}
function h($s){return htmlspecialchars((string)$s,ENT_QUOTES,'UTF-8');}
function uid(){return (int)($_SESSION['uid']??0);}
function me(){return one('SELECT * FROM utente WHERE id_utente=?',[uid()]);}
function csrf(){
    if (!isset($_SESSION['csrf'])) {
        $_SESSION['csrf'] = bin2hex(random_bytes(24));
    }
    return $_SESSION['csrf'];
}
function checkcsrf(){if(!hash_equals(csrf(),(string)($_POST['csrf']??'')))throw new RuntimeException('Sessione scaduta. Ricarica la pagina.');}
function field($k,$max=500){$v=trim((string)($_POST[$k]??''));if(strlen($v)>$max)throw new RuntimeException('Testo troppo lungo.');return $v;}
function need($b,$msg='Operazione non consentita.'){if(!$b)throw new RuntimeException($msg);}
function member($g){return one('SELECT 1 FROM membro_gruppo WHERE id_gruppo=? AND id_utente=?',[$g,uid()]);}
function visiblePost($id){return one("SELECT * FROM condivisione c WHERE id_condivisione=? AND (id_utente=? OR visibilita='classe' OR (visibilita='gruppo' AND EXISTS(SELECT 1 FROM membro_gruppo m WHERE m.id_gruppo=c.id_gruppo AND m.id_utente=?)))",[$id,uid(),uid()]);}
function vis(){return ($_POST['vis']??'')==='classe'?'classe':'privato';}
function redirect($s=''){header('Location: index.php'.$s);exit;}
function formstart($a){echo '<form method="post" data-action="'.h($a).'"><input type="hidden" name="csrf" value="'.h(csrf()).'"><input type="hidden" name="action" value="'.h($a).'">';}
function hidden($k,$v){echo '<input type="hidden" name="'.h($k).'" value="'.h($v).'">';}
function validHttps($u){return is_string($u)&&filter_var($u,FILTER_VALIDATE_URL)&&parse_url($u,PHP_URL_SCHEME)==='https'&&parse_url($u,PHP_URL_USER)===null&&parse_url($u,PHP_URL_PASS)===null;}
