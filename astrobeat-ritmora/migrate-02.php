<?php
// Eseguire esclusivamente da CLI. Nessuna credenziale aggiuntiva.
if(PHP_SAPI!=='cli'){http_response_code(404);exit;}
try {
 $c=require __DIR__.'/config.php';
 $db=new PDO("mysql:host={$c['host']};port={$c['port']};dbname={$c['db']};charset=utf8mb4",$c['user'],$c['password'],[PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION]);
 $sql=preg_replace('/^--.*$/m','',file_get_contents(__DIR__.'/migrazione_02.sql'));
 foreach(explode(';',$sql) as $statement)if(trim($statement)!=='')$db->exec($statement);
 echo "Migrazione 0.2 completata.\n";
} catch(Throwable $e){fwrite(STDERR,"Migrazione non riuscita: ".$e->getMessage()."\n");exit(1);}
