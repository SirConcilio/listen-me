<?php
// Le credenziali vanno in music-config.local.php (non su GitHub) oppure nelle variabili d'ambiente.
$defaults = ['youtube_api_key'=>getenv('LM_YOUTUBE_KEY') ?: '', 'jamendo_client_id'=>getenv('LM_JAMENDO_ID') ?: ''];
$local = __DIR__.'/music-config.local.php';
return is_file($local) ? array_merge($defaults, require $local) : $defaults;
