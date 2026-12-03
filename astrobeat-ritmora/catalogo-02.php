<?php
function isTeacher($u){return ($u['ruolo']??'')==='professore';}
function prefTypes(){return ['artista'=>['artista','id_artista','nome'],'genere'=>['genere','id_genere','nome'],'album'=>['album','id_album','titolo']];}
function renderTaste($u){
 foreach(prefTypes() as $type=>[$table,$id,$name]){
  $rows=all("SELECT t.$id id,t.$name nome,p.visibilita FROM $table t LEFT JOIN preferenza_$type p ON p.$id=t.$id AND p.id_utente=? ORDER BY t.$name",[uid()]);
  echo '<section class="panel"><h2>'.h(ucfirst($type)).'</h2>';
  if(!$rows)echo '<p class="muted">Aggiungi brani e metadati al catalogo per iniziare.</p>';
  foreach($rows as $r){echo '<div class="taste-row"><strong>'.h($r['nome']).'</strong>';formstart('taste');hidden('kind',$type);hidden('id',$r['id']);selectVis($r['visibilita']??'privato');echo '<button name="operation" value="save">'.($r['visibilita']?'Salva visibilità':'♡ Preferito').'</button>';if($r['visibilita'])echo '<button class="secondary" name="operation" value="remove">Rimuovi</button>';echo '</form></div>';}
  echo '</section>';
 }
}
function renderTasteRanks(){foreach(prefTypes() as $type=>[$table,$id,$name]){echo '<section class="panel"><h3>'.h(ucfirst($type)).' preferiti</h3>';$rows=all("SELECT t.$name nome,COUNT(*) n FROM preferenza_$type p JOIN $table t USING($id) WHERE p.visibilita='classe' GROUP BY t.$id,t.$name ORDER BY n DESC,t.$name LIMIT 20");foreach($rows as $r)echo '<div class="song">'.h($r['nome']).' <span>'.h($r['n']).' preferenze</span></div>';if(!$rows)echo '<p class="muted">Nessuna preferenza condivisa.</p>';echo '</section>';}}
function queueData($tracks){return h(json_encode(array_values(array_map(function($t){return ['id'=>(int)$t['id_brano'],'title'=>$t['titolo'],'video'=>$t['url_video'],'url'=>$t['fonte']==='autorizzato'?$t['url_audio']:null];},$tracks)),JSON_INVALID_UTF8_SUBSTITUTE|JSON_UNESCAPED_UNICODE));}
