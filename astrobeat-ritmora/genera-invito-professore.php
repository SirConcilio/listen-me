<?php
// Solo da console sul server, non via HTTP. Non condividere accesso al PC server.
if(PHP_SAPI!=='cli'){http_response_code(404);exit;}
try {
 $email=strtolower(trim($argv[1]??''));
 if($email===''){echo 'Email del professore: ';$email=strtolower(trim((string)fgets(STDIN)));}
 if(!filter_var($email,FILTER_VALIDATE_EMAIL)||strlen($email)>190)throw new RuntimeException('Email non valida.');
 $c=require __DIR__.'/config.php';
 $db=new PDO("mysql:host={$c['host']};port={$c['port']};dbname={$c['db']};charset=utf8mb4",$c['user'],$c['password'],[PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION,PDO::ATTR_EMULATE_PREPARES=>false]);
 $s=$db->prepare('SELECT 1 FROM utente WHERE email=?');$s->execute([$email]);
 if($s->fetchColumn())throw new RuntimeException('Email già registrata: usa una email non ancora registrata oppure chiedi al referente di gestire il ruolo direttamente nel database dopo verifica.');
 $code=bin2hex(random_bytes(24));
 $db->beginTransaction();
 $s=$db->prepare('UPDATE invito_professore SET scade_il=NOW() WHERE email=? AND usato_il IS NULL');$s->execute([$email]);
 $s=$db->prepare('INSERT INTO invito_professore(codice_hash,email,scade_il) VALUES(?,?,DATE_ADD(NOW(),INTERVAL 24 HOUR))');$s->execute([hash('sha256',$code),$email]);$db->commit();
 echo "\nInvito professore per $email (valido 24 ore, monouso):\n$code\n\nConsegna il codice in privato al docente. Non pubblicarlo su GitHub.\n";
} catch(Throwable $e){if(isset($db)&&$db->inTransaction())$db->rollBack();fwrite(STDERR,'Impossibile creare invito: '.$e->getMessage()."\n");exit(1);}
