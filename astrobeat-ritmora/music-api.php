<?php
require __DIR__.'/bootstrap.php';
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');
function respond($data,$code=200){http_response_code($code);echo json_encode($data,JSON_INVALID_UTF8_SUBSTITUTE);exit;}
function musicCut($s,$start,$length,$encoding){if(function_exists('mb_strcut'))return mb_strcut($s,$start,$length,$encoding);$out=substr($s,$start,$length);while($out!==''&&!preg_match('//u',$out))$out=substr($out,0,-1);return $out;}
function getJson($url){
    if(function_exists('curl_init')){
        $ch=curl_init($url);curl_setopt_array($ch,[CURLOPT_RETURNTRANSFER=>true,CURLOPT_CONNECTTIMEOUT=>5,CURLOPT_TIMEOUT=>12,CURLOPT_FOLLOWLOCATION=>false,CURLOPT_USERAGENT=>'Ritmora/0.2',CURLOPT_SSL_VERIFYPEER=>true]);
        $raw=curl_exec($ch);$code=curl_getinfo($ch,CURLINFO_HTTP_CODE);curl_close($ch);
        if($raw===false||$code!==200)throw new RuntimeException('Servizio non disponibile o chiave API/quota non valida.');
    }else{
        $raw=@file_get_contents($url,false,stream_context_create(['http'=>['timeout'=>12,'follow_location'=>0,'user_agent'=>'Ritmora/0.2']]));
        if($raw===false)throw new RuntimeException('Connessione API non riuscita. Controlla HTTPS, chiave e quota oppure abilita cURL in PHP.');
    }
    $data=json_decode($raw,true);if(!is_array($data))throw new RuntimeException('Risposta del servizio non valida.');return $data;
}
if(!uid()||!me())respond(['error'=>'Accedi prima di cercare musica.'],401);
if($_SERVER['REQUEST_METHOD']!=='POST')respond(['error'=>'Metodo non valido.'],405);
try{
 checkcsrf();
 $keys=require __DIR__.'/music-config.php';
 $op=field('op',20);
 if($op==='save'){
  require_once __DIR__.'/catalogo-02.php';
  $u=me();need(!isTeacher($u),'Il professore ha accesso in sola lettura.');
  need(rateLimit('music-save',(string)uid(),40,60),'Troppe richieste. Riprova tra un minuto.');
  $dest=field('dest',20);need(in_array($dest,['catalogo','favorite','playlist'],true));
  $p=(int)($_POST['playlist']??0);if($dest==='playlist')need(one('SELECT 1 FROM playlist WHERE id_playlist=? AND id_utente=?',[$p,uid()]),'Playlist non disponibile.');
  $id=(int)($_POST['local_id']??0);$video=field('video',11);$data=null;
  if($id){need(one('SELECT 1 FROM brano WHERE id_brano=?',[$id]),'Brano non trovato.');}
  else{
   need(preg_match('/^[A-Za-z0-9_-]{11}$/D',$video),'Video non valido.');
   $old=one("SELECT id_brano FROM brano WHERE fonte='youtube' AND id_esterno=?",[$video]);
   if($old)$id=(int)$old['id_brano'];
   else{
    need(!empty($keys['youtube_api_key']),'Configura la chiave YouTube per salvare questo brano.');
    $response=getJson('https://www.googleapis.com/youtube/v3/videos?'.http_build_query(['part'=>'snippet,contentDetails,status','id'=>$video,'key'=>$keys['youtube_api_key']]));
    $data=$response['items'][0]??null;need($data&&($data['status']['embeddable']??false)&&($data['status']['privacyStatus']??'')==='public','Video non disponibile o non incorporabile.');
   }
  }
  $db->beginTransaction();
  if(!$id){
   $sn=$data['snippet'];$title=musicCut(html_entity_decode($sn['title']??'',ENT_QUOTES,'UTF-8'),0,200,'UTF-8');$channel=musicCut(html_entity_decode($sn['channelTitle']??'',ENT_QUOTES,'UTF-8'),0,160,'UTF-8');
   $d=new DateInterval($data['contentDetails']['duration']);$duration=$d->d*86400+$d->h*3600+$d->i*60+$d->s;need($title&&$channel&&$duration>0&&$duration<=86400,'Metadati insufficienti o video troppo lungo.');
   // Il nome del canale è un riferimento provvisorio, non un artista verificato.
   $artist=musicCut($channel,0,145,'UTF-8').' [canale]';$genre='Da classificare';
   q("INSERT INTO brano(titolo,durata_sec,fonte,id_esterno,url_video) VALUES(?,?,'youtube',?,?) ON DUPLICATE KEY UPDATE id_brano=LAST_INSERT_ID(id_brano)",[$title,$duration,$video,$video]);$id=(int)$db->lastInsertId();
   if(!one('SELECT 1 FROM brano_artista WHERE id_brano=?',[$id])){q('INSERT INTO artista(nome) VALUES(?) ON DUPLICATE KEY UPDATE nome=VALUES(nome)',[$artist]);$ar=one('SELECT id_artista FROM artista WHERE nome=?',[$artist]);q('INSERT IGNORE INTO brano_artista(id_brano,id_artista) VALUES(?,?)',[$id,$ar['id_artista']]);}
   if(!one('SELECT 1 FROM brano_genere WHERE id_brano=?',[$id])){q('INSERT INTO genere(nome) VALUES(?) ON DUPLICATE KEY UPDATE nome=VALUES(nome)',[$genre]);$ge=one('SELECT id_genere FROM genere WHERE nome=?',[$genre]);q('INSERT IGNORE INTO brano_genere(id_brano,id_genere) VALUES(?,?)',[$id,$ge['id_genere']]);}
  }
  if($dest==='favorite')q("INSERT INTO preferenza(id_utente,id_brano,visibilita,data) VALUES(?,?, 'privato',NOW()) ON DUPLICATE KEY UPDATE id_brano=VALUES(id_brano)",[uid(),$id]);
  if($dest==='playlist'){need(one('SELECT id_playlist FROM playlist WHERE id_playlist=? AND id_utente=? FOR UPDATE',[$p,uid()]));$pos=one('SELECT COALESCE(MAX(posizione),0)+1 n FROM playlist_brano WHERE id_playlist=?',[$p]);q('INSERT IGNORE INTO playlist_brano(id_playlist,id_brano,posizione,data_aggiunta) VALUES(?,?,?,NOW())',[$p,$id,$pos['n']]);q('UPDATE playlist SET data_aggiornamento=NOW() WHERE id_playlist=?',[$p]);}
  $db->commit();respond(['id'=>$id,'message'=>$dest==='favorite'?'Aggiunto ai preferiti':($dest==='playlist'?'Aggiunto alla playlist':'Salvato nella libreria')]);
 }
 if(!rateLimit('music-user',(string)uid(),20,60)||!rateLimit('music-ip',clientIp(),100,60))respond(['error'=>'Troppe ricerche. Riprova tra un minuto.'],429);
 $provider=field('provider',20);$query=field('q',100);need(strlen($query)>=2,'Inserisci almeno due caratteri.');
 $like='%'.$query.'%';$local=all("SELECT b.id_brano local_id,b.titolo title,b.durata_sec duration,b.url_video video,b.url_audio audio,(SELECT GROUP_CONCAT(a.nome SEPARATOR ', ') FROM brano_artista ba JOIN artista a USING(id_artista) WHERE ba.id_brano=b.id_brano) artist FROM brano b WHERE b.titolo LIKE ? OR EXISTS(SELECT 1 FROM brano_artista ba JOIN artista a USING(id_artista) WHERE ba.id_brano=b.id_brano AND a.nome LIKE ?) ORDER BY b.id_brano DESC LIMIT 20",[$like,$like]);
 if($provider==='catalogo')respond(['local'=>$local,'results'=>[]]);
 if($provider==='youtube'&&empty($keys['youtube_api_key']))respond(['local'=>$local,'results'=>[],'notice'=>'YouTube non configurato. Puoi usare la libreria o aprire la ricerca sul sito YouTube.']);
 $last=(float)($_SESSION['last_music_search']??0);if(microtime(true)-$last<2)respond(['error'=>'Attendi qualche secondo tra le ricerche.'],429);
 $_SESSION['last_music_search']=microtime(true);session_write_close();
 $results=[];
 if($provider==='youtube'){
  need(!empty($keys['youtube_api_key']),'Configura la chiave YouTube in music-config.local.php.');
  $data=getJson('https://www.googleapis.com/youtube/v3/search?'.http_build_query(['part'=>'snippet','type'=>'video','videoCategoryId'=>'10','videoEmbeddable'=>'true','videoSyndicated'=>'true','safeSearch'=>'moderate','regionCode'=>'IT','maxResults'=>12,'q'=>$query,'key'=>$keys['youtube_api_key']]));
  foreach(($data['items']??[]) as $item){$id=$item['id']['videoId']??'';if(!preg_match('/^[a-zA-Z0-9_-]{11}$/D',$id))continue;$s=$item['snippet'];$results[]=['id'=>$id,'title'=>html_entity_decode($s['title']??'',ENT_QUOTES,'UTF-8'),'artist'=>html_entity_decode($s['channelTitle']??'',ENT_QUOTES,'UTF-8'),'image'=>$s['thumbnails']['medium']['url']??'','link'=>'https://www.youtube.com/watch?v='.$id];}
  if($results){try{$details=getJson('https://www.googleapis.com/youtube/v3/videos?'.http_build_query(['part'=>'contentDetails','id'=>implode(',',array_column($results,'id')),'key'=>$keys['youtube_api_key']]));$durations=[];foreach($details['items']??[] as $item){try{$d=new DateInterval($item['contentDetails']['duration']);$durations[$item['id']]=$d->d*86400+$d->h*3600+$d->i*60+$d->s;}catch(Throwable $e){}}foreach($results as &$result)$result['duration']=$durations[$result['id']]??null;unset($result);}catch(Throwable $e){/* Search remains usable if detail request fails. */}}
 }elseif($provider==='jamendo'){
  need(!empty($keys['jamendo_client_id']),'Configura il Client ID Jamendo in music-config.local.php.');
  $data=getJson('https://api.jamendo.com/v3.0/tracks/?'.http_build_query(['client_id'=>$keys['jamendo_client_id'],'format'=>'json','limit'=>16,'search'=>$query,'audioformat'=>'mp32','imagesize'=>300]));
  need(($data['headers']['status']??'')==='success','Jamendo ha rifiutato la richiesta: controlla il Client ID.');
  foreach(($data['results']??[]) as $t){if(!validHttps($t['audio']??'')||!preg_match('/^\d+$/D',(string)($t['id']??''))||empty($t['license_ccurl']))continue;$results[]=['id'=>$t['id'],'title'=>$t['name']??'','artist'=>$t['artist_name']??'','audio'=>$t['audio'],'image'=>$t['image']??'','duration'=>(int)($t['duration']??0),'license'=>$t['license_ccurl'],'link'=>'https://www.jamendo.com/track/'.$t['id']];}
 }else throw new RuntimeException('Sorgente non valida.');
 respond(['results'=>$results,'local'=>$local]);
}catch(Throwable $e){if($db->inTransaction())$db->rollBack();if(isset($local))respond(['local'=>$local,'results'=>[],'notice'=>'Ricerca online non disponibile. Controlla chiave, quota e connessione.']);respond(['error'=>$e instanceof PDOException?'Operazione sul database non riuscita.':($e instanceof RuntimeException?$e->getMessage():'Operazione non riuscita.')],400);}
