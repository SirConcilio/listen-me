(() => {
  const byId = id => document.getElementById(id);
  const screens = ['login','register','home'];
  let account = null;
  let busy = false;
  let shownAccount = null;
  function show(focus = false) {
    const current = account ? 'home' : location.hash === '#registrati' ? 'register' : 'login';
    for (const id of screens) byId(id).hidden = id !== current;
    if (account) {
      byId('greeting').textContent = 'Ciao, ' + account.nickname + '!';

      byId('account-email').textContent = account.email;
    }
    document.querySelector('.universe').classList.toggle('signed-in', Boolean(account));
    if (shownAccount !== (account?.email || null)) {
      shownAccount = account?.email || null;
      changeSchoolAccount(shownAccount);
    }
    const heading = byId(current).querySelector('h1');
    document.title = (current === 'home' ? 'Home' : heading.textContent) + ' · Astrobeat';
    if (focus) {
      heading.tabIndex = -1;
      heading.focus({preventScroll:true});
    }
  }
  async function api(action, values) {
    const options = {credentials:'same-origin', cache:'no-store'};
    if (values) Object.assign(options, {method:'POST', headers:{'Content-Type':'application/json'}, body:JSON.stringify(values)});
    let response, data;
    try {
      response = await fetch('./api.php?action=' + action, options);
      data = await response.json();
    } catch {throw Error('Connessione non riuscita. Riprova tra poco.');}
    if (!response.ok) throw Error(data.error || 'Operazione non riuscita. Riprova.');
    return data;
  }
  document.querySelectorAll('.eye').forEach(button => button.addEventListener('click', () => {
    const input = byId(button.getAttribute('aria-controls'));
    const visible = input.type === 'password';
    input.type = visible ? 'text' : 'password';
    button.setAttribute('aria-label', visible ? 'Nascondi password' : 'Mostra password');
    button.setAttribute('aria-pressed',String(visible));
  }));
  function matchPasswords() {
    byId('confirm').setCustomValidity(byId('newpwd').value !== byId('confirm').value ? 'Le password devono coincidere.' : '');
  }
  byId('newpwd').addEventListener('input',matchPasswords);
  byId('confirm').addEventListener('input',matchPasswords);
  async function submit(action, button, values) {
    if (busy) return;
    busy = true;
    const message = button.parentElement.querySelector('.notice');
    message.textContent = '';
    button.disabled = true;
    try {
      const result = await api(action, values);
      account = result.user || null;
      byId('signin').reset();
      byId('signup').reset();
      matchPasswords();
      document.querySelectorAll('.eye[aria-pressed=true]').forEach(item => item.click());
      history.replaceState(null,'',account ? '#home' : '#accedi');
      show(true);
    } catch (error) {message.textContent = error.message;}
    finally {button.disabled = false; busy = false;}
  }
  for (const [id,action] of [['signin','login'],['signup','register']]) {
    const form = byId(id);
    form.addEventListener('submit',async e => {
      e.preventDefault();
      const values = Object.fromEntries(new FormData(form));
      values.remember = Boolean(values.remember);
      await submit(action,form.querySelector('[type=submit]'),values);
    });
  }
  byId('logout').addEventListener('click',e => submit('logout', e.currentTarget, {}));
  window.addEventListener('hashchange',() => {
    document.querySelectorAll('.notice').forEach(n => n.textContent='');
    show(true);
  });
  let viewer = null;
  let generation = 0;
  let schoolBusy = false;
  let school = null;
  let pendingTrack = null;
  const tabs = ['catalogo','playlist','preferenze'];
  function node(tag,text,cls) {
    const n=document.createElement(tag);
    if(text!=null)n.textContent=text;
    if(cls)n.className=cls;
    return n;
  }
  function stopSong() {
    const song=byId('song');
    song.pause();song.removeAttribute('src');song.load();byId('player').hidden=true;
  }
  function changeSchoolAccount(identity) {
    generation++; pendingTrack=null; viewer=identity; school=null; schoolBusy=false;
    stopSong(); selectTab('catalogo');
    for(const id of ['catalog-list','playlist-list','stats-school','stats-class'])byId(id).replaceChildren();
    byId('school-class').reset();byId('new-playlist').reset();byId('school-message').textContent='';
    byId('school-retry').hidden=true;
    if(viewer)loadSchool();
  }
  function selectTab(tab) {
    if(tab!=='playlist')pendingTrack=null;
    for(const key of tabs)byId(key).hidden=key!==tab;
    for(const b of document.querySelectorAll('[data-tab]')){
      if(b.dataset.tab===tab)b.setAttribute('aria-current','page');else b.removeAttribute('aria-current');
    }
  }
  async function loadSchool(payload,success='') {
    if(!viewer || schoolBusy)return;
    schoolBusy=true;
    const ticket=generation;
    const status=byId('school-message');
    status.textContent=payload?'Salvataggio…':'Caricamento…';
    byId('school-retry').hidden=true;
    try {
      const options={cache:'no-store',credentials:'same-origin'};
      if(payload)Object.assign(options,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(payload)});
      const r=await fetch('./school.php',options), result=await r.json();
      if(ticket!==generation)return;
      if(r.status===401){account=null;show();return;}
      if(!r.ok)throw Error(result.error||'Impossibile caricare il catalogo.');
      school=result;renderSchool();status.textContent=success;
      if(payload?.action==='playlist' && pendingTrack){
        const track=pendingTrack;pendingTrack=null;schoolBusy=false;
        await loadSchool({action:'add',track},'Playlist creata. Brano aggiunto.');
      }
    } catch(e) {
      if(ticket===generation){status.textContent=e.message||'Connessione non disponibile.';byId('school-retry').hidden=false;}
    } finally {if(ticket===generation)schoolBusy=false;}
  }
  function trackRow(track) {
    const row=node('div',null,'track-row');
    const play=node('button','▶','play-track');play.type='button';play.setAttribute('aria-label','Ascolta '+track.title);
    play.onclick=async()=>{
      const song=byId('song');song.src='./audio/'+encodeURIComponent(track.file)+'.mp3';
      byId('player').hidden=false;byId('playing').textContent=track.title+' · '+track.artists.join(', ');
      try{await song.play();}catch(e){if(e.name!=='AbortError')byId('school-message').textContent='Riproduzione non riuscita. Riprova dal lettore.';}
    };
    const info=node('div',null,'track-info');
    const mins=Math.floor(track.seconds/60),secs=String(track.seconds%60).padStart(2,'0');
    info.append(node('strong',track.title),node('small',track.artists.join(', ')+' · '+track.genre+' · '+mins+':'+secs));
    const actions=node('div',null,'track-actions');
    const save=node('button',track.saved?'Rimuovi':'+ Playlist','subtle');
    save.type='button';save.setAttribute('aria-label',(track.saved?'Rimuovi dalla playlist: ':'Aggiungi alla playlist: ')+track.title);
    save.onclick=()=>{
      if(!school.playlist){pendingTrack=track.id;selectTab('playlist');byId('new-playlist').elements.value.focus();return;}
      loadSchool({action:track.saved?'remove':'add',track:track.id},track.saved?'Brano rimosso.':'Brano aggiunto alla playlist.');
    };
    const stars=node('select',null,'rating');stars.setAttribute('aria-label','Il tuo voto per '+track.title);
    stars.append(new Option('Vota ★',''));stars.options[0].disabled=true;
    for(let i=1;i<=5;i++)stars.append(new Option(i+' ★',String(i)));
    stars.value=track.stars?String(track.stars):'';
    stars.onchange=()=>{const value=Number(stars.value);stars.value=track.stars?String(track.stars):'';loadSchool({action:'rate',track:track.id,value},'Voto salvato.');};
    actions.append(stars,save);row.append(play,info,actions);return row;
  }
  function report(target,rows,empty) {
    target.replaceChildren();
    if(!rows.length){target.append(node('p',empty));return;}
    for(const r of rows){
      const line=node('div',null,'report-row');line.append(node('span',r.genre),node('strong',r.students+' studenti'));target.append(line);
    }
  }
  function renderSchool(){
    const tracks=new Map();
    for(const r of school.tracks){
      const id=Number(r.id);
      if(!tracks.has(id))tracks.set(id,{...r,id,saved:Number(r.saved)===1,artists:[]});
      tracks.get(id).artists.push(r.artist);
    }
    const items=[...tracks.values()],saved=items.filter(t=>t.saved);
    byId('catalog-list').replaceChildren(...items.map(trackRow));
    byId('playlist-list').replaceChildren(...saved.map(trackRow));
    byId('playlist-title').textContent=school.playlist||'La mia playlist';
    byId('new-playlist').hidden=Boolean(school.playlist);
    byId('playlist-hint').textContent=school.playlist?(saved.length?saved.length+' '+(saved.length===1?'brano':'brani'):'La playlist è vuota. Scegli un brano dal catalogo.'):'Puoi creare una playlist personale e aggiungere i brani dal catalogo.';
    byId('school-class').elements.value.value=school.classe||'';
    byId('class-title').textContent='Classe'+(school.classe?' '+school.classe:'');
    report(byId('stats-school'),school.schoolStats,'Nessun genere ha ancora raggiunto tre studenti.');
    report(byId('stats-class'),school.classStats,school.classe?'Nessun genere ha ancora raggiunto tre studenti.':'Inserisci la tua classe per vedere le preferenze.');
  }
  function installSchool(){
    document.querySelectorAll('[data-tab]').forEach(b=>b.onclick=()=>selectTab(b.dataset.tab));
    byId('close-player').onclick=stopSong;
    byId('school-retry').onclick=()=>loadSchool();
    for(const [id,action] of [['new-playlist','playlist'],['school-class','class']]){
      byId(id).onsubmit=e=>{e.preventDefault();loadSchool({action,value:e.target.elements.value.value.trim()},action==='class'?'Classe salvata.':'Playlist creata.');};
    }
  }

  installSchool();
  show();
  let activeRequest = 0;
  document.addEventListener('submit',() => activeRequest++,true);
  async function restore() {
    const version = activeRequest;
    try {
      const result = await api('me');
      if (version === activeRequest && !busy) {account = result.user; show();}
    } catch (error) {
      const visible = screens.map(byId).find(node => !node.hidden);
      if (version === activeRequest && !busy) visible.querySelector('.notice').textContent = error.message;
    }
  }
  restore();
  window.addEventListener('pageshow', event => {if (event.persisted) restore();});
})();
