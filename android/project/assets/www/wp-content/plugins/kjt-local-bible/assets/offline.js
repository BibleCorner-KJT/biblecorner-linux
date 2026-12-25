/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
(()=>{
 const config=window.KJTB_OFFLINE_CONFIG;if(!config)return;
 const uid=Number(config.userId||0),dbName='kjtb-private-study-'+uid;
 const disabledKey='kjtb-offline-disabled-'+uid;
 const online=()=>navigator.onLine!==false;
 let syncing=null,statusElement=null,lastNonceRefresh=Date.now(),tail=Promise.resolve(),installPrompt=null;
 window.addEventListener('beforeinstallprompt',event=>{event.preventDefault();installPrompt=event});
 function locked(fn){const run=tail.then(fn,fn);tail=run.catch(()=>{});return run}
 function status(message){if(statusElement)statusElement.textContent=message}
 function openDB(name=dbName){return new Promise((resolve,reject)=>{
  const req=indexedDB.open(name,1);
  req.onupgradeneeded=()=>req.result.createObjectStore('state');
  req.onsuccess=()=>resolve(req.result);req.onerror=()=>reject(req.error);
 })}
 async function read(name){const db=await openDB(name);return new Promise((resolve,reject)=>{
  const tx=db.transaction('state','readonly'),req=tx.objectStore('state').get('study');
  req.onsuccess=()=>resolve(req.result||{records:[],position:{},queue:[],prepared:false});req.onerror=()=>reject(req.error);tx.oncomplete=()=>db.close();
 })}
 async function write(value,name){const db=await openDB(name);return new Promise((resolve,reject)=>{
  const tx=db.transaction('state','readwrite');tx.objectStore('state').put(value,'study');tx.oncomplete=()=>{db.close();resolve()};tx.onerror=()=>reject(tx.error);
 })}
 const clone=x=>x?JSON.parse(JSON.stringify(x)):null;
 const parseIds=value=>{try{return JSON.parse(value||'[]')}catch(e){return []}};
 const studyKey=x=>[x.translation,x.book,x.chapter,x.verse||0].join('|');
 /* 4.19.0: fresh security keys right before a backup, an import or an export (force=true): a page that stayed
    open for a day, or came from the offline copy, has old ones, and WordPress then showed its "link expired" page */
 async function refreshNonce(force){
  if(!force&&Date.now()-lastNonceRefresh<60*60*1000)return;
  const u=new URL(config.ajax);u.search=new URLSearchParams({action:'kjtb_sync_nonce',clientUser:String(uid)});
  const response=await fetch(u,{credentials:'same-origin',cache:'no-store'}),result=await response.json();
  if(!result.success)throw Error(result.data?.message||'Sign in again to sync.');
  config.nonce=result.data.nonce;if(window.KJTB_STUDY)KJTB_STUDY.nonce=result.data.nonce;lastNonceRefresh=Date.now();
  const k=result.data.keys||{};if(window.KJTB_STUDY){if(k.export)KJTB_STUDY.exportNonce=k.export;if(k.andbible_preview)KJTB_STUDY.importNonce=k.andbible_preview;if(k.json_preview)KJTB_STUDY.jsonImportNonce=k.json_preview}
  [['kjtb_andbible_import',k.andbible_import],['kjtb_json_study_import',k.json_import]].forEach(([action,key])=>{if(!key)return;document.querySelectorAll('form input[name="action"][value="'+action+'"]').forEach(a=>{const n=a.form&&a.form.querySelector('input[name="_wpnonce"]');if(n)n.value=key})});
 }
 async function passageId(data){const bytes=new TextEncoder().encode(studyKey(data));const hash=await crypto.subtle.digest('SHA-256',bytes);return [...new Uint8Array(hash)].map(x=>x.toString(16).padStart(2,'0')).join('')}
 async function apply(state,mutation){
  const {op,data}=mutation,items=state.records;let record=items.find(x=>x.id===data.id);
  mutation.base=clone(record);
  if(op==='save'){
   const id=await passageId(data);record=items.find(x=>x.id===id);mutation.base=clone(record);
   if(!record){record={id,translation:data.translation,book:data.book,chapter:+data.chapter,verse:+(data.verse||0),tags:[],created:Math.floor(Date.now()/1000)};items.push(record)}
   record.note=data.note||'';record.updated=Math.floor(Date.now()/1000);
   if(data.verse_end!==undefined){const ve=+data.verse_end||0;if(ve>+(data.verse||0)&&ve<=300)record.verse_end=ve;else delete record.verse_end}
   if(data.color!==undefined){if(['yellow','green','blue','pink','purple'].includes(data.color))record.color=data.color;else delete record.color}
   state.position={translation:data.translation,book:data.book,chapter:+data.chapter,verse:+(data.verse||0)};
  }else if(op==='edit'&&record){ /* 4.19.0: the passage range, colour, hashtags and note in one step (as study-safety.php) */
   const c1=+data.chapter||+record.chapter;let v1=+data.verse||0,c2=+data.chapter_end||0;const v2=+data.verse_end||0;
   if(c1<1||c1>200||v1>300)throw Error('Choose a valid passage.');
   if(v2){if(!c2)c2=c1;if(!v1)v1=1;if(c2<c1||(c2===c1&&v2<=v1)||c2-c1>20||v2>300)throw Error('The end of the passage must come after its start (at most 20 chapters).')}
   const nid=await passageId({translation:record.translation,book:record.book,chapter:c1,verse:v1});
   if(nid!==record.id&&items.some(x=>x.id===nid))throw Error('There is already a bookmark that starts at this verse. Change that one instead, or choose another start.');
   const y=Object.assign({},record,{id:nid,chapter:c1,verse:v1,note:String(data.note??record.note??''),updated:Math.floor(Date.now()/1000)});
   if(data.tags!==undefined)y.tags=[...new Set(String(data.tags||'').split(/[\s,]+/).map(x=>x.replace(/^#/,'').toLocaleLowerCase()).filter(Boolean))].slice(0,12);
   delete y.range_end;delete y.verse_end;delete y.chapter_end;if(v2){y.verse_end=v2;if(c2!==c1)y.chapter_end=c2}
   if(data.color!==undefined){if(['yellow','green','blue','pink','purple'].includes(data.color))y.color=data.color;else delete y.color}
   state.records=items.filter(x=>x.id!==record.id);state.records.push(y);
  }else if(op==='update_note'&&record){record.note=data.note||'';record.updated=Math.floor(Date.now()/1000)}
  else if(op==='update_tags'&&record){record.tags=[...new Set(String(data.tags||'').split(/[\s,]+/).map(x=>x.replace(/^#/,'').toLocaleLowerCase()).filter(Boolean))].slice(0,12);record.updated=Math.floor(Date.now()/1000)}
  else if(op==='delete'){state.records=items.filter(x=>x.id!==data.id)}
  else if(op==='bulk_delete'||op==='bulk_tag'){
   const ids=parseIds(data.ids);mutation.bases={};ids.forEach(id=>{const found=items.find(x=>x.id===id);if(found)mutation.bases[id]=clone(found)});
   data.ids=ids;
   if(op==='bulk_delete')state.records=items.filter(x=>!ids.includes(x.id));
   else items.filter(x=>ids.includes(x.id)).forEach(x=>{x.tags=[...new Set([...(x.tags||[]),String(data.tag||'').replace(/^#/,'').toLocaleLowerCase()])].slice(0,12);x.updated=Math.floor(Date.now()/1000)});
  }else if(op==='position')state.position={translation:data.translation,book:data.book,chapter:+data.chapter,verse:+(data.verse||0)};
  if(op==='position')state.queue=state.queue.filter(x=>x.op!=='position');
  state.queue.push(mutation);return state;
 }
 async function flushUnsafe(){if(syncing)return syncing;if(!uid||!online())return;
  syncing=(async()=>{let state=await read();if(!state.queue.length)return;await refreshNonce();
   status(`Syncing ${state.queue.length} offline change(s)…`);let conflicts=[];
   while(state.queue.length){const mutation=state.queue[0];
    const body=new URLSearchParams({action:'kjtb_sync_apply',nonce:config.nonce,clientUser:String(uid),mutation:JSON.stringify(mutation)});
    const response=await fetch(config.ajax,{method:'POST',credentials:'same-origin',headers:{'Content-Type':'application/x-www-form-urlencoded'},body});
    const result=await response.json();if(!result.success)throw Error(result.data?.message||'Sync paused. Changes remain on this device.');
    if(result.data.conflict)conflicts.push(result.data.conflict);
    state.queue.shift();if(!state.queue.length){state.records=result.data.records||[];state.position=result.data.position||{}}
    await write(state);
   }
   status(conflicts.length?`Synced. ${conflicts.join(' ')}`:'All offline changes synced.');
  })().finally(()=>{syncing=null});return syncing;
 }
 /* 3.8.8: bookmarked ranges (e.g. Genesis 2:22-24): every verse in the range, numbered. */
 function rangeEnd(x){let c2=0,v2=0;const c1=+x.chapter,v1=Math.max(1,+x.verse||0),al={EZE:'EZK',JOE:'JOL',MAR:'MRK',PHI:'PHP',SOL:'SNG'};
  if(x.range_end){const m=/^([0-9A-Z]{2,4})\s+(\d+):(\d+)$/.exec(String(x.range_end));if(!m||(al[m[1]]||m[1])!==(al[x.book]||x.book))return null;c2=+m[2];v2=+m[3]}
  else if(x.verse_end){c2=+(x.chapter_end||c1);v2=+x.verse_end}
  if(!c2||!v2||c2<c1||(c2===c1&&v2<=v1)||c2-c1>20)return null;return [c2,v2]}
 const SUP='\u2070\u00B9\u00B2\u00B3\u2074\u2075\u2076\u2077\u2078\u2079';function sup(n){return String(n).split('').map(d=>SUP[+d]).join('')}
 async function rangeText(x,getChapter){const e=rangeEnd(x),c1=+x.chapter,v1=Math.max(1,+x.verse||0);
  if(!e){const rows=await getChapter(c1);const row=(rows||[]).find(v=>+v.verse===+(x.verse||0))||(!(+x.verse)&&rows?rows[0]:null);return row?row.text:null}
  const parts=[];for(let c=c1;c<=e[0];c++){const rows=await getChapter(c);(rows||[]).forEach(r=>{const v=+r.verse;if((c===c1&&v<v1)||(c===e[0]&&v>e[1]))return;parts.push((c!==c1&&v===1?sup(c)+':':'')+sup(v)+' '+String(r.text).trim())})}
  return parts.length?parts.join(' '):null}
 async function offlineTexts(state,ids){const cache=await caches.open('kjtb-public-verses-3.6.0'),texts={};
  for(const id of ids){const x=state.records.find(r=>r.id===id);if(!x)continue;
   const getChapter=async ch=>{const u=new URL(config.ajax);u.search=new URLSearchParams({action:'kjtb_data',op:'chapter',tr:x.translation,book:x.book,chapter:ch});
    const hit=await cache.match(u.href);if(hit)return (await hit.json()).data;
    const p=new URL(config.ajax);p.search=new URLSearchParams({action:'kjtb_data',op:'offline_book',tr:x.translation,book:x.book});const pack=await cache.match(p.href);
    return pack?((await pack.json()).data||[]).filter(v=>+v.chapter===+ch):null};
   const t=await rangeText(x,getChapter);if(t)texts[id]=t;
  }return {texts};
 }
 const flush=()=>locked(flushUnsafe);
 /* 3.7.0 · No account: the study lives only in this browser (IndexedDB
    "kjtb-private-study-0"). Same record format and ids as the server. */
 async function guestSend(op,data){
  let state;
  try{state=await read()}catch(e){throw Error('This browser cannot store private study notes (private browsing may be on). Try another browser, or use a study key.')}
  state.records=state.records||[];state.position=state.position||{};state.queue=[];
  if(op==='list')return {records:state.records,position:state.position,userId:0};
  if(op==='texts')return guestTexts(state,parseIds(data.ids));
  const mutation={mutationId:'guest-'+Date.now()+'-'+Math.random().toString(36).slice(2),op,data:clone(data)};
  state=await apply(state,mutation);state.queue=[];state.prepared=true;await write(state);
  return {records:state.records,position:state.position,texts:{}};
 }
 async function guestTexts(state,ids){
  const texts={},memo=new Map();
  for(const id of ids){const x=state.records.find(r=>r.id===id);if(!x)continue;
   const getChapter=async ch=>{const k=[x.translation,x.book,ch].join('|');if(!memo.has(k)){memo.set(k,(async()=>{try{const u=new URL(config.ajax);u.search=new URLSearchParams({action:'kjtb_data',op:'chapter',tr:x.translation,book:x.book,chapter:ch});return (await (await fetch(u,{credentials:'same-origin'})).json()).data||[]}catch(e){return []}})())}return memo.get(k)};
   try{const t=await rangeText(x,getChapter);if(t)texts[id]=t}catch(e){}
  }
  return {texts};
 }
 /* After signing in: offer to move notes made on this device before. */
 async function guestRecords(){try{if(!uid)return [];const g=await read('kjtb-private-study-0');return g.records||[]}catch(e){return []}}
 async function moveGuestStudy(onProgress){
  const records=await guestRecords();let moved=0;
  for(const x of records){
   const body=(op,data)=>new URLSearchParams({action:'kjtb_study',nonce:config.nonce,clientUser:String(uid),op,...data});
   const post=async(op,data)=>{const r=await fetch(config.ajax,{method:'POST',credentials:'same-origin',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:body(op,data)});const j=await r.json();if(!j.success)throw Error(j.data?.message||'Could not move a note.');return j.data};
   await post('save',{translation:x.translation,book:x.book,chapter:String(x.chapter),verse:String(x.verse||0),note:x.note||''});
   if((x.tags||[]).length)await post('update_tags',{id:await passageId(x),tags:x.tags.join(',')});
   moved++;if(onProgress)onProgress(moved,records.length);
  }
  await write({records:[],position:{},queue:[],prepared:false},'kjtb-private-study-0');
  return moved;
 }
 async function sendUnsafe(op,data,onlineSend){
  if(!uid)return guestSend(op,data);let state;
  try{state=await read()}catch(e){if(online())return onlineSend();throw Error('Private offline storage is unavailable in this browser.')}
  if(localStorage.getItem(disabledKey)==='1'){
   if(!online())throw Error('Offline study is disabled on this device. Connect to use your online account.');
   return onlineSend();
  }
  if(op==='list'){
   if(online())try{await refreshNonce();await flushUnsafe();const fresh=await onlineSend();
    if(fresh.userId!==uid)throw Error('Account changed. Sign in to the correct account.');
    state={records:fresh.records||[],position:fresh.position||{},queue:[],prepared:true};await write(state);status('Study is synced.');return fresh;
   }catch(e){if(!state.prepared||/Account changed/.test(e.message))throw e;status('Offline study available. Pending changes are kept on this device.');}
   if(!state.prepared)throw Error('Open My Bible study once while online to prepare offline study.');
   return {records:state.records,position:state.position,userId:uid};
  }
  if(op==='texts'){
   if(online())try{return await onlineSend()}catch(e){}
   return offlineTexts(state,parseIds(data.ids));
  }
  if(online())try{await refreshNonce();await flushUnsafe();state=await read();const result=await onlineSend();
   if(result.records)state.records=result.records;if(result.position)state.position=result.position;
   state.prepared=true;await write(state);return result;
  }catch(e){if(e.status&&e.status<500)throw e;status('Connection lost. Change saved on this device and queued for sync.');}
  if(!state.prepared)throw Error('Open My Bible study online once before editing offline.');
  const mutation={mutationId:crypto.randomUUID(),op,data:clone(data)};
  state=await apply(state,mutation);await write(state);
  status(`${state.queue.length} change(s) saved offline. They will sync when you reconnect.`);
  return {records:state.records,position:state.position,texts:{}};
 }
 const send=(op,data,onlineSend)=>locked(()=>sendUnsafe(op,data,onlineSend));
 window.KJTB_OFFLINE={send,flush,status,guestRecords,moveGuestStudy,fresh:()=>uid?locked(()=>refreshNonce(true)):Promise.resolve()};
 window.addEventListener('online',()=>{flush().catch(e=>status(e.message))});
 if('serviceWorker' in navigator){navigator.serviceWorker.register(config.worker,{scope:'/',updateViaCache:'none'}).catch(e=>status('Offline app setup failed: '+e.message))}
 document.addEventListener('DOMContentLoaded',()=>{
  const root=document.querySelector('.kjtb');if(!root)return;
  /* 4.3.2: plain names, each with a one-line explanation, grouped under one title */
  const L={dl:'Save this Bible on my device',dlUp:'Update the copy on my device',sync:'Send my study to my account now',clr:'Remove my study from this device',clrOn:'Keep my study on this device again'};
  const controls=root.querySelector('#kjtb-controls');const box=document.createElement('div');box.className='kjtb-offline-tools';
  /* 4.4.0: a small card in My Study Space that opens full screen (like My Bible study) */
  const which=document.createElement('p');which.className='kjtb-offline-which';box.append(which);
  const row=(button,text)=>{const r=document.createElement('div');r.className='kjtb-offline-row';const t=document.createElement('small');t.textContent=text;r.append(button,t);r.hidden=button.hidden;box.append(r);return r};
  const download=document.createElement('button');download.type='button';download.textContent=L.dl;
  const sync=document.createElement('button');sync.type='button';sync.textContent=L.sync;sync.hidden=!uid;
  const clear=document.createElement('button');clear.type='button';clear.textContent=localStorage.getItem(disabledKey)==='1'?L.clrOn:L.clr;clear.hidden=!uid;
  row(download,'Keeps the translation you chose on this phone or computer, so you can read it without internet.');
  row(sync,'Notes and bookmarks made without internet are sent to your account by themselves once you are back online. This sends them right away.');
  row(clear,'For a shared computer: deletes the copy of your notes and bookmarks kept on this device. Your account keeps everything.');
  /* 4.34.0: the Bible Corner app for Android, downloaded from this site (shown on Android phones, not inside the app) */
  const TT=x=>{try{return (window.KJTB_T&&KJTB_T(x))||x}catch(e){return x}};
  const inApp=(()=>{try{return document.documentElement.classList.contains('kjt-app')||matchMedia('(display-mode: standalone)').matches||document.referrer.startsWith('android-app://')}catch(e){return false}})();
  /* 4.36.0: download progress, kept in view at the top of the Offline window, with a Stop button */
  const prog=document.createElement('div');prog.className='kjtb-offline-prog';prog.hidden=true;prog.setAttribute('role','status');
  prog.innerHTML='<div class="kjtb-offline-prog__top"><span class="kjtb-offline-prog__t"></span><span class="kjtb-offline-prog__p"></span></div><progress max="1" value="0"></progress><div class="kjtb-offline-prog__bot"><small class="kjtb-offline-prog__s"></small><button type="button" class="kjtb-offline-prog__stop"></button></div>';
  box.prepend(prog);
  let stopAsked=false;const progStop=prog.querySelector('.kjtb-offline-prog__stop');progStop.textContent=TT('Stop');
  progStop.addEventListener('click',()=>{stopAsked=true;progStop.disabled=true;progStop.textContent=TT('Stopping…')});
  const Q=c=>prog.querySelector(c);
  /* 4.97.0: every download tells the Library (its progress on every page) and the phone (a notification that
     stays while it downloads, so it goes on when you switch to another app or the screen turns off) */
  const dlTell=(state,title,f,sub)=>{const d={state,title:title||'',f:f||0,sub:sub||''};window.KJTB_DLNOW=state==='end'?null:d;
   try{window.dispatchEvent(new CustomEvent('kjtb-dl',{detail:d}))}catch(e){}
   if(!window.KJTB_LIBQ_ON)try{const N=window.KJTNative;if(N&&N.dl)N.dl(state==='end'?'end':'run',d.title,Math.round(d.f*100),d.sub)}catch(e){}};
  let progTitle='',progLast=0;
  const progress={
   start(title){stopAsked=false;progStop.disabled=false;progStop.textContent=TT('Stop');prog.hidden=false;progTitle=title;Q('.kjtb-offline-prog__t').textContent=title;this.set(0,'')},
   set(f,sub){f=Math.max(0,Math.min(1,f||0));Q('progress').value=f;Q('.kjtb-offline-prog__p').textContent=Math.floor(f*100)+'%';Q('.kjtb-offline-prog__s').textContent=sub||'';
    const now=Date.now();if(now-progLast>400||f>=1||!f){progLast=now;dlTell('run',progTitle,f,sub)}},
   end(){prog.hidden=true;dlTell('end')},
   check(){if(stopAsked)throw Error('stopped')}
  };
  window.addEventListener('kjtb-dl-stop',()=>{stopAsked=true;progStop.disabled=true;progStop.textContent=TT('Stopping…')});
  if(config.apk&&/Android/i.test(navigator.userAgent)&&!inApp){
   const a=document.createElement('a');a.className='kjtb-offline-app';a.href=config.apk;a.setAttribute('download',decodeURIComponent(new URL(config.apk,location.href).pathname.split('/').pop()));a.textContent=TT('Get the Bible Corner app for Android');
   row(a,TT('The Bible, its recordings and your study in one app, also without internet. Your phone may ask you to allow installing apps from this site.'));
  }
  /* 4.40.0: "Get the app" in the reader's bar, always in view (not inside the app): on Android it downloads the
     app at once; elsewhere it opens the app's page (what it is, and the link to send to a phone) */
  if(config.apk&&!inApp){
   const bar0=root.querySelector('.kjtb-comparebar');
   if(bar0){const g=document.createElement('a');g.className='kjtb-getapp';g.textContent='📱 '+TT('Get the app');g.title=(config.appw&&config.appw.apps_t)||'The Bible Corner apps for Android and Linux';
    /* 4.77.0: on a Linux computer it opens the Linux app's page (Software), on Android it downloads the app, elsewhere the page of both apps */
    const ua=navigator.userAgent,lx=/Linux|X11/.test(ua)&&!/Android/i.test(ua);
    /* 4.92.0: the app section on this page (both apps: the Android download and the Linux app), if there is one */
    const sec=document.querySelector('.kjt-appcard,.kjt-apphero'),toSec=x=>{x.href='#'+sec.id;x.removeAttribute('download');x.removeAttribute('target');x.addEventListener('click',e=>{e.preventDefault();sec.scrollIntoView({behavior:'smooth',block:'start'})})};
    if(/Android/i.test(ua)){g.href=config.apk;g.setAttribute('download',decodeURIComponent(new URL(config.apk,location.href).pathname.split('/').pop()))}else if(sec)toSec(g);else{g.href=config.apppage||config.apk}
    if(lx)g.textContent='💻📱 '+TT('Get the app');
    bar0.prepend(g);
    /* and in the page's banner: it goes down to the app section below (where you choose Android or Linux);
       without an app section on the page, the banner has no button */
    const h1=document.querySelector('main h1');if(sec&&h1&&!root.contains(h1)){const at=h1.nextElementSibling||h1;const g2=document.createElement('a');g2.className='kjtb-getapp kjtb-getapp--hero';g2.textContent='📱💻 '+TT('Get the app');g2.title=g.title;toSec(g2);const w=document.createElement('p');w.className='kjtb-getapp-row';w.append(g2);at.after(w)}}
  }
  /* 4.45.0: on Android phones (not in the app): the app bar at the bottom of the reader, and a reminder in
     Offline and Listen. Closing the bar hides it for two weeks. */
  if(config.apk&&!inApp&&window.top===window){
   const W=config.appw||{},isAndroid=/Android/i.test(navigator.userAgent),file=decodeURIComponent(new URL(config.apk,location.href).pathname.split('/').pop());
   const getLink=a=>{if(isAndroid){a.href=config.apk;a.setAttribute('download',file)}else if(/Linux|X11/.test(navigator.userAgent)&&config.linux){a.href=config.linux;a.target='_blank'}else a.href=config.apppage||config.apk};
   let inApp2=false;try{inApp2=sessionStorage.getItem('kjtb_app')==='1'||document.documentElement.classList.contains('kjt-app')}catch(e){}
   const ls=(k,v)=>{try{if(v===undefined)return localStorage.getItem(k);localStorage.setItem(k,v)}catch(e){return null}};
   if(isAndroid&&!inApp2&&!(+ls('kjt_appbar_hide')>Date.now())){
    setTimeout(()=>{
     if(document.querySelector('.kjt-appbar')||document.documentElement.classList.contains('kjt-app'))return;
     const b=document.createElement('div');b.className='kjt-appbar';b.setAttribute('role','complementary');b.setAttribute('aria-label',W.bar_t||'Bible Corner app');
     b.innerHTML='<img alt="" width="44" height="44"><span class="kjt-appbar__t"><strong></strong><small></small></span><a class="kjt-appbar__go"></a><button type="button" class="kjt-appbar__x">✕</button>';
     b.querySelector('img').src=config.icon||'';b.querySelector('strong').textContent=W.bar_t||'Bible Corner app';b.querySelector('small').textContent=W.bar_s||'';
     const go=b.querySelector('.kjt-appbar__go');go.textContent=W.install||'Install';getLink(go);
     const x=b.querySelector('.kjt-appbar__x');x.setAttribute('aria-label',W.close||'Close');
     x.addEventListener('click',()=>{ls('kjt_appbar_hide',String(Date.now()+14*864e5));b.remove();document.documentElement.classList.remove('kjt-appbar-on')});
     document.body.appendChild(b);document.documentElement.classList.add('kjt-appbar-on');
    },2500);
   }
   /* the reminder, once per visit in each place */
   const remind=(where,key)=>{
    if(!where||where.querySelector('.kjt-appnote'))return;try{if(sessionStorage.getItem('kjt_appnote_'+key))return}catch(e){}
    const n=document.createElement('div');n.className='kjt-appnote';
    n.innerHTML='<img alt="" width="36" height="36"><span></span><a></a><button type="button">✕</button>';
    n.querySelector('img').src=config.icon||'';n.querySelector('span').textContent=W.remind||'';
    const a=n.querySelector('a');a.textContent=isAndroid?(W.install||'Install'):(W.short||'Get the app');getLink(a);
    const c=n.querySelector('button');c.setAttribute('aria-label',W.close||'Close');c.addEventListener('click',()=>{try{sessionStorage.setItem('kjt_appnote_'+key,'1')}catch(e){}n.remove()});
    where.prepend(n);
   };
   const watch=()=>{const o=document.getElementById('kjtb-offline');if(o&&o.open)remind(o.querySelector('.kjtb-offline-tools'),'offline');
    const sj=document.getElementById('kjtb-sj');if(sj&&sj.getAttribute('data-tab')==='listen'&&!sj.hidden)remind(sj.querySelector('.kjtb-sj-listen'),'listen')};
   new MutationObserver(()=>{if(!watch.t)watch.t=requestAnimationFrame(()=>{watch.t=0;watch()})}).observe(document.body,{subtree:true,attributes:true,attributeFilter:['open','data-tab','hidden','class']});
  }
  /* 4.34.0: Listen without internet - the recordings of the books you choose are kept on this device */
  const AUDIO_CACHE='kjtb-audio-1',SKEY='kjtb_audio_saved',NKEY='kjtb_audio_names';
  const aud=document.createElement('div');aud.className='kjtb-offline-audio';aud.hidden=true;
  const audH=document.createElement('strong');audH.className='kjtb-offline-audio__title';audH.textContent=TT('Listen without internet');
  const audP=document.createElement('small');audP.textContent=TT('Save the recordings of the books you want on this device. Saved books play without internet.');
  const audRec=document.createElement('p');audRec.className='kjtb-offline-audio__rec';
  const audAll=document.createElement('button');audAll.type='button';
  const audUse=document.createElement('p');audUse.className='kjtb-offline-audio__use';
  const audList=document.createElement('ul');audList.className='kjtb-offline-audio__list';
  aud.append(audH,audP,audRec,audAll,audUse,audList);box.append(aud);
  const audioUrl=p=>{const u=new URL(config.ajax);u.search=new URLSearchParams(Object.assign({action:'kjtb_audio'},p));return u.href};
  const size=b=>!b?'':b>=1073741824?(b/1073741824).toFixed(1)+' GB':Math.max(1,Math.round(b/1048576))+' MB';
  const savedMap=()=>{try{return JSON.parse(localStorage.getItem(SKEY))||{}}catch(e){return {}}};
  const setSaved=m=>{try{localStorage.setItem(SKEY,JSON.stringify(m))}catch(e){}};
  let audInfo=null,audTr='',audBusy=false,audFilter=null,audShow='all';
  function audTrack(){const ts=(audInfo&&audInfo.tracks)||[];let want=null;try{want=localStorage.getItem('kjtb_audio_track')}catch(e){}return ts.find(t=>t.id===want)||ts[0]||null}
  function audBooks(t){const sel=root.querySelector('#kjtb-book');return sel?[...sel.options].filter(o=>((t.chapters||{})[o.value]||[]).length).map(o=>({code:o.value,name:o.text})):[]}
  async function audLoad(force){
   const tr=select&&select.value;if(!tr)return;if(tr===audTr&&!force){audDraw();return}
   audTr=tr;audInfo=null;aud.hidden=true;
   try{const r=await fetch(audioUrl({tr}),{credentials:'same-origin'}),j=await r.json();if(select.value!==tr)return;audInfo=j&&j.success?j.data:null}catch(e){audInfo=null}
   audDraw();setTimeout(audDraw,1200);
  }
  function audDraw(){
   const t=audInfo&&audTrack();if(!t){aud.hidden=true;return}
   const books=audBooks(t);if(!books.length){aud.hidden=true;return}
   aud.hidden=false;const key=audTr+'|'+t.id,saved=savedMap()[key]||{};audAll.disabled=!online();
   audRec.textContent=((select.selectedOptions[0]&&select.selectedOptions[0].text)||audTr)+((audInfo.tracks||[]).length>1?' · '+TT(t.label):'');
   let total=0,used=0,left=0;books.forEach(b=>{const n=(t.bytes||{})[b.code]||0;total+=n;if(saved[b.code])used+=saved[b.code];else left++});
   audAll.hidden=!left||audBusy;audAll.textContent=TT('Save all the books')+(total?' ('+size(total)+')':'');
   /* 4.39.0: a clear list - a filter (all, saved, not saved), the count, then one book per line with its status,
      grouped Old / New Testament; no small scrolling box */
   const nSaved=books.length-left;
   audUse.textContent=TT('Saved')+': '+nSaved+' / '+books.length+(used?' · '+size(used):'');
   if(!audFilter){audFilter=document.createElement('div');audFilter.className='kjtb-offline-audio__filter';audFilter.setAttribute('role','group');audList.before(audFilter)}
   audFilter.replaceChildren();
   [['all',TT('All')],['saved','✓ '+TT('Saved')],['todo','⬇ '+TT('Not saved')]].forEach(f=>{const b=document.createElement('button');b.type='button';b.textContent=f[1]+(f[0]==='saved'?' ('+nSaved+')':f[0]==='todo'?' ('+left+')':'');b.className='kjtb-offline-audio__f'+(audShow===f[0]?' on':'');b.setAttribute('aria-pressed',audShow===f[0]?'true':'false');b.addEventListener('click',()=>{audShow=f[0];audDraw()});audFilter.append(b)});
   audList.replaceChildren();
   const NT=['MAT','MRK','MAR','LUK','JHN','JOH','ACT','ROM','1CO','2CO','GAL','EPH','PHP','PHI','COL','1TH','2TH','1TI','2TI','TIT','PHM','HEB','JAS','JAM','1PE','2PE','1JN','1JO','2JN','2JO','3JN','3JO','JUD','REV'];
   let lastHead='';
   books.filter(b=>audShow==='all'||(audShow==='saved'?!!saved[b.code]:!saved[b.code])).forEach(b=>{
    const head=NT.includes(b.code)?TT('New Testament'):TT('Old Testament');
    if(head!==lastHead){lastHead=head;const h=document.createElement('li');h.className='kjtb-offline-audio__head';h.textContent=head;audList.append(h)}
    const li=document.createElement('li'),nm=document.createElement('span'),sz=document.createElement('small');li.className=saved[b.code]?'is-saved':'';
    nm.className='kjtb-offline-audio__name';nm.textContent=b.name;sz.textContent=size(saved[b.code]||(t.bytes||{})[b.code]);li.append(nm,sz);
    if(saved[b.code]){const ok=document.createElement('span');ok.className='kjtb-offline-audio__ok';ok.textContent='✓ '+TT('Saved');const del=document.createElement('button');del.type='button';del.className='kjtb-offline-audio__del';del.textContent='🗑';del.title=del.ariaLabel=TT('Remove from this device')+': '+b.name;del.disabled=audBusy;del.addEventListener('click',()=>audRemove(t,b));li.append(ok,del)}
    else{const dl=document.createElement('button');dl.type='button';dl.className='kjtb-offline-audio__dl';dl.textContent='⬇ '+TT('Save');dl.title=dl.ariaLabel=TT('Save on this device')+': '+b.name;dl.disabled=audBusy||!online();dl.addEventListener('click',()=>audRun([b]));li.append(dl)}
    audList.append(li)});
   if(!audList.children.length){const e=document.createElement('li');e.className='kjtb-offline-audio__none';e.textContent=TT('None yet');audList.append(e)}
  }
  async function audSaveBook(cache,t,b,onBytes,tr){tr=tr||audTr;
   const chs=[...new Set((t.chapters[b.code]||[]).map(Number))].sort((x,y)=>x-y);let bytes=0,i=0;
   for(const ch of chs){
    progress.check();if(!online())throw Error('offline');
    const ju=audioUrl({tr,book:b.code,ch:String(ch),track:t.id}),jr=await fetch(ju,{credentials:'same-origin',cache:'no-cache'});
    if(!jr.ok)throw Error('HTTP '+jr.status);const j=await jr.json();if(!j||!j.success||!j.data||!j.data.url)throw Error('unreadable reply');
    const mu=j.data.url,mr=await fetch(mu,{cache:'no-cache'});if(!mr.ok)throw Error('HTTP '+mr.status);
    const blob=await mr.blob();bytes+=blob.size;if(onBytes)onBytes(blob.size,b,i+1,chs.length);
    await cache.put(mu,new Response(blob,{headers:{'Content-Type':mr.headers.get('Content-Type')||'audio/mpeg','Content-Length':String(blob.size)}}));
    await cache.put(ju,new Response(JSON.stringify(j),{headers:{'Content-Type':'application/json'}}));
    status(b.name+': '+(++i)+' / '+chs.length);
   }
   return bytes;
  }
  /* 4.97.0: o = {tr, t (the recording), name} for the Library's Audio Bibles (any Bible, not only the one open);
     the answer says how it went: ok, stopped, offline, space, error */
  async function audRun(list,o){
   if(audBusy)return 'busy';if(!online()){status(TT('Connect to the internet to save recordings.'));return 'offline'}
   o=o||{};const trX=o.tr||audTr;
   const t=o.t||audTrack();if(!t)return 'error';audBusy=true;audDraw();let res='ok';
   let lock=null;try{if(navigator.wakeLock)lock=await navigator.wakeLock.request('screen')}catch(e){}
   try{
    try{if(navigator.storage&&navigator.storage.estimate){const need=list.reduce((n,b)=>n+((t.bytes||{})[b.code]||0),0),e=await navigator.storage.estimate();if(e.quota&&need&&e.quota-e.usage<need+20*1048576){status(TT('There is not enough storage space on this device.')+' ('+size(need)+')');return 'space'}}}catch(e){}
    const cache=await caches.open(AUDIO_CACHE);
    const lr=await fetch(audioUrl({tr:trX}),{credentials:'same-origin'});if(lr.ok)await cache.put(audioUrl({tr:trX}),lr);
    const key=trX+'|'+t.id,todo=list.filter(b=>!((savedMap()[key]||{})[b.code])),need=todo.reduce((n,b)=>n+((t.bytes||{})[b.code]||0),0)||1;let got=0;
    const recName=o.name||(((select.selectedOptions[0]&&select.selectedOptions[0].text)||audTr)+((audInfo.tracks||[]).length>1?' · '+TT(t.label):''));
    progress.start(TT('Saving')+': '+recName);
    /* names kept with what is saved, for "On this device" */
    try{const nm=JSON.parse(localStorage.getItem(NKEY)||'{}');nm[key]={label:recName,books:Object.assign((nm[key]||{}).books||{},Object.fromEntries(list.map(b=>[b.code,b.name])))};localStorage.setItem(NKEY,JSON.stringify(nm))}catch(e){}
    for(const b of todo){
     const bytes=await audSaveBook(cache,t,b,(n,bk,i,of)=>{got+=n;progress.set(got/need,bk.name+' '+i+' / '+of+' · '+size(got)+' / '+size(need))},trX);
     const m2=savedMap();(m2[key]=m2[key]||{})[b.code]=bytes;setSaved(m2);audDraw()}
    try{if(navigator.storage&&navigator.storage.persist)await navigator.storage.persist()}catch(e){}
    status('✓ '+TT('Saved. These recordings now play without internet.'));
   }catch(e){
    if(e.name==='QuotaExceededError'){res='space';status(TT('There is not enough storage space on this device.'))}
    else if(e.message==='offline'){res='offline';status(TT('The connection was lost. Books already saved are kept; press the button again to continue.'))}
    else if(e.message==='stopped'){res='stopped';status(TT('Stopped. What was saved is kept; press the button again to continue.'))}
    else{res='error';status(TT('The download was interrupted. Books already saved are kept; press the button again to continue.')+' ('+e.message+')')}
   }finally{audBusy=false;try{if(lock)lock.release()}catch(e){}progress.end();audDraw();devDraw()}
   return res;
  }
  /* 4.36.0: removes the saved recordings of one book (or, without a book, of the whole recording); needs no connection */
  async function removeAudio(tr,track,code){
   const cache=await caches.open(AUDIO_CACHE);
   for(const k of await cache.keys()){let u;try{u=new URL(k.url)}catch(e){continue}
    const q=u.searchParams;if(q.get('action')!=='kjtb_audio'||q.get('tr')!==tr||!q.has('book')||(q.get('track')||'')!==track||(code&&q.get('book')!==code))continue;
    try{const j=await (await cache.match(k)).json();if(j&&j.data&&j.data.url)await cache.delete(j.data.url,{ignoreSearch:true})}catch(e){}
    await cache.delete(k)}
   const m=savedMap(),key=tr+'|'+track;if(m[key]){if(code)delete m[key][code];else delete m[key];if(m[key]&&!Object.keys(m[key]).length)delete m[key]}setSaved(m);
  }
  async function audRemove(t,b){
   if(audBusy)return;audBusy=true;
   try{await removeAudio(audTr,t.id,b.code);status(TT('Removed from this device')+': '+b.name)}
   finally{audBusy=false;audDraw();devDraw()}
  }
  audAll.addEventListener('click',()=>{const t=audTrack();if(!t)return;const m=savedMap()[audTr+'|'+t.id]||{};audRun(audBooks(t).filter(b=>!m[b.code]))});
  /* ---------- 4.36.0: On this device - the Bibles and recordings saved here, their size, and Delete ---------- */
  const TEXT_CACHE='kjtb-public-verses-3.6.0',ZKEY='kjtb_offline_sizes';
  const dev=document.createElement('div');dev.className='kjtb-ondevice';
  dev.innerHTML='<p class="kjtb-ondevice__net" hidden></p><strong class="kjtb-ondevice__title"></strong><p class="kjtb-ondevice__use"></p><p class="kjtb-ondevice__h kjtb-ondevice__hb"></p><ul class="kjtb-ondevice__bibles"></ul><p class="kjtb-ondevice__h kjtb-ondevice__ha"></p><ul class="kjtb-ondevice__recs"></ul>';
  dev.querySelector('.kjtb-ondevice__title').textContent='✓ '+TT('Saved on this device');
  dev.querySelector('.kjtb-ondevice__hb').textContent=TT('Bibles');dev.querySelector('.kjtb-ondevice__ha').textContent=TT('Recordings');
  /* 4.40.0: what is saved comes first (it is what you need without internet), then "Save more" */
  prog.after(dev);const more=document.createElement('strong');more.className='kjtb-offline-more';more.textContent='⬇ '+TT('Save more');dev.after(more);
  const trName=tr=>{const o=select&&[...select.options].find(x=>x.value===tr);return o?o.text:tr};
  const zGet=()=>{try{return JSON.parse(localStorage.getItem(ZKEY))||{}}catch(e){return {}}};
  async function sizes(tr,force){const z=zGet();if(z[tr]&&!force)return z[tr];let n=0;
   try{const c=await caches.open(TEXT_CACHE);for(const k of await c.keys()){if(new URL(k.url).searchParams.get('tr')!==tr)continue;const r=await c.match(k);if(r)n+=(await r.blob()).size}}catch(e){}
   const z2=zGet();z2[tr]=n;try{localStorage.setItem(ZKEY,JSON.stringify(z2))}catch(e){}return n}
  async function savedBibles(){const out=[];try{const c=await caches.open(TEXT_CACHE);for(const k of await c.keys()){const q=new URL(k.url).searchParams;if(q.get('op')==='books'&&q.get('tr'))out.push(q.get('tr'))}}catch(e){}return [...new Set(out)]}
  async function removeBible(tr){const c=await caches.open(TEXT_CACHE);for(const k of await c.keys()){if(new URL(k.url).searchParams.get('tr')===tr)await c.delete(k)}
   const z=zGet();delete z[tr];try{localStorage.setItem(ZKEY,JSON.stringify(z))}catch(e){}}
  /* Delete asks once more on the same button (no pop-up) */
  const sure=(btn,label,fn)=>{btn.type='button';btn.className='kjtb-ondevice__del';btn.textContent='🗑';btn.title=btn.ariaLabel=TT('Delete')+': '+label;
   btn.addEventListener('click',async()=>{if(btn.dataset.sure){btn.disabled=true;await fn();devDraw();return}btn.dataset.sure='1';btn.textContent=TT('Delete?');btn.classList.add('is-sure');setTimeout(()=>{if(!btn.isConnected)return;delete btn.dataset.sure;btn.textContent='🗑';btn.classList.remove('is-sure')},4000)})};
  /* 4.40.0: the recordings list is read from the saved files themselves, so it is right even when the
     app's own notes about them were lost (an app update, cleared data) */
  async function audScan(){
   try{const c=await caches.open(AUDIO_CACHE),found={};
    for(const k of await c.keys()){let q;try{q=new URL(k.url).searchParams}catch(e){continue}
     if(q.get('action')!=='kjtb_audio'||!q.get('tr')||!q.get('book'))continue;
     const key=q.get('tr')+'|'+(q.get('track')||''),b=q.get('book');let n=0;
     try{const j=await (await c.match(k)).json(),r=j&&j.data&&j.data.url?await c.match(j.data.url,{ignoreSearch:true}):null;if(!r)continue;n=+(r.headers.get('Content-Length')||0)}catch(e){continue}
     (found[key]=found[key]||{})[b]=((found[key]||{})[b]||0)+n}
    const m=savedMap();let changed=false;
    for(const key of Object.keys(found)){if(m[key]&&Object.keys(m[key]).length)continue;m[key]=found[key];changed=true}
    for(const key of Object.keys(m)){for(const b of Object.keys(m[key]))if(!found[key]||!found[key][b]){delete m[key][b];changed=true}if(!Object.keys(m[key]).length)delete m[key]}
    if(changed)setSaved(m)}catch(e){}
  }
  const useTr=tr=>{if(!select||select.value===tr||![...select.options].some(o=>o.value===tr))return;select.value=tr;select.dispatchEvent(new Event('change',{bubbles:true}))};
  const goBtn=(label,fn)=>{const b=document.createElement('button');b.type='button';b.className='kjtb-ondevice__go';b.textContent=label;b.addEventListener('click',fn);return b};
  const closeWin=()=>{const s=card.querySelector('summary');if(card.open&&s)s.click()};
  /* 4.95.0: the phone app's Library shows this list too ("On this phone") */
  window.KJTB_ONDEVICE={el:dev,draw:()=>devDraw()};
  let devBusy=false;
  async function devDraw(){
   if(devBusy)return;devBusy=true;
   try{
    const net=dev.querySelector('.kjtb-ondevice__net');net.hidden=online();net.textContent='📴 '+TT('No internet now. Everything below is ready to use.');
    box.classList.toggle('is-offline',!online());
    await audScan();audDraw();
    const use=dev.querySelector('.kjtb-ondevice__use');
    try{const e=await navigator.storage.estimate();use.textContent=TT('Used')+': '+(size(e.usage)||'0 MB')+(e.quota?' · '+TT('Free')+': '+size(Math.max(0,e.quota-e.usage)):'')}catch(e){use.textContent=''}
    const ub=dev.querySelector('.kjtb-ondevice__bibles'),trs=await savedBibles();ub.replaceChildren();
    for(const tr of trs){const li=document.createElement('li'),nm=document.createElement('span'),sz=document.createElement('small'),del=document.createElement('button');
     nm.textContent=trName(tr);sz.textContent=size(await sizes(tr))||'';
     sure(del,trName(tr),async()=>{await removeBible(tr);status(TT('Removed from this device')+': '+trName(tr));lastChecked='';refreshReady()});
     li.append(nm,sz,goBtn('📖 '+TT('Read'),()=>{useTr(tr);closeWin()}),del);ub.append(li)}
    /* the Bible Dictionary kept on this device (per language) */
    try{const dl={};for(const n of await caches.keys()){if(!n.startsWith('kjtb-shell'))continue;const c=await caches.open(n);
      for(const k of await c.keys()){const m=/\/data\/dictionary\/([a-z]{2})(-index)?\.json$/.exec(new URL(k.url).pathname);if(!m)continue;const r=await c.match(k);(dl[m[1]]=dl[m[1]]||{n:0,c:n,full:false}).n+=r?(await r.blob()).size:0;if(!m[2])dl[m[1]].full=true}}
     for(const l of Object.keys(dl).filter(l=>dl[l].full)){const li=document.createElement('li'),nm=document.createElement('span'),sz=document.createElement('small'),del=document.createElement('button'),label=TT('Bible Dictionary')+' \u00B7 '+l.toUpperCase();
      nm.textContent=label;sz.textContent=size(dl[l].n);sure(del,label,async()=>{for(const n of await caches.keys()){if(!n.startsWith('kjtb-shell'))continue;const c=await caches.open(n);for(const k of await c.keys())if(new RegExp('/data/dictionary/'+l+'(-index)?\\.json$').test(new URL(k.url).pathname))await c.delete(k)}status(TT('Removed from this device')+': '+label)});
      li.append(nm,sz,del);ub.append(li);trs.push('dict-'+l)}}catch(e){}
    if(!trs.length){const li=document.createElement('li');li.className='kjtb-ondevice__none';li.textContent=TT('None yet');ub.append(li)}
    const ua=dev.querySelector('.kjtb-ondevice__recs'),m=savedMap();let names={};try{names=JSON.parse(localStorage.getItem(NKEY))||{}}catch(e){}ua.replaceChildren();
    const keys=Object.keys(m).filter(k=>Object.keys(m[k]).length);
    for(const key of keys){const [tr,...rest]=key.split('|'),track=rest.join('|'),books=m[key],nmInfo=names[key]||{},label=nmInfo.label||trName(tr);
     const total=Object.values(books).reduce((a,b)=>a+(+b||0),0);
     const li=document.createElement('li');li.className='kjtb-ondevice__rec';
     const det=document.createElement('details'),sm=document.createElement('summary'),nm=document.createElement('span'),sz=document.createElement('small'),del=document.createElement('button');
     nm.textContent=label;sz.textContent=TT(Object.keys(books).length===1?'Book':'Books')+': '+Object.keys(books).length+' · '+size(total);
     sure(del,label,async()=>{await removeAudio(tr,track,null);status(TT('Removed from this device')+': '+label);audDraw()});
     sm.append(nm,sz);det.append(sm);
     const ul=document.createElement('ul');
     for(const code of Object.keys(books)){const bl=document.createElement('li'),bn=document.createElement('span'),bs=document.createElement('small'),bd=document.createElement('button'),bname=(nmInfo.books||{})[code]||code;
      bn.textContent=bname;bs.textContent=size(books[code]);sure(bd,bname,async()=>{await removeAudio(tr,track,code);status(TT('Removed from this device')+': '+bname);audDraw()});bl.append(bn,bs,bd);ul.append(bl)}
     det.append(ul);li.append(det,goBtn('🎧 '+TT('Listen'),()=>{useTr(tr);try{localStorage.setItem('kjtb_audio_track',track)}catch(e){}closeWin();setTimeout(()=>{const b=document.querySelector('.kjt-tabs__b[data-tab=listen]')||document.querySelector('.kjtb-listen-btn');if(b)b.click()},300)}),del);ua.append(li)}
    if(!keys.length){const li=document.createElement('li');li.className='kjtb-ondevice__none';li.textContent=TT('None yet');ua.append(li)}
   }finally{devBusy=false}
  }
  /* 4.34.0: what is waiting to be sent */
  window.addEventListener('kjtb-sync-state',e=>{const d=e.detail||{};if(d.pads)status(TT('Study Pad changes are saved on this device and will sync when you are back online.'))});
  statusElement=document.createElement('span');statusElement.setAttribute('role','status');statusElement.setAttribute('aria-live','polite');
  box.append(statusElement);
  const card=document.createElement('details');card.className='kjtb-offline-card';card.id='kjtb-offline';
  const sum=document.createElement('summary');sum.innerHTML='<span class="kjtb-offline-card__icon" aria-hidden="true">\uD83D\uDCF6</span><span class="kjtb-offline-card__text"><strong>Read without internet</strong><small>Save the Bible and its recordings on this device</small></span>';
  card.append(sum,box);
  /* 4.15.0: a small button in the bar under the search (Compare translations, Text size): the row of cards above the Bible has the Bible Dictionary */const bar=root.querySelector('.kjtb-comparebar'),tools=root.querySelector('#kjtb-tools');if(bar){card.classList.add('kjtb-offline-card--bar');bar.insertBefore(card,bar.querySelector('.kjtb-font-controls'))}else if(tools)tools.append(card);else controls.after(card);
  sync.addEventListener('click',()=>{flush().catch(e=>status(e.message));try{if(window.KJTB_PADS&&KJTB_PADS.flush)KJTB_PADS.flush();if(window.KJTB_JOURNEY&&KJTB_JOURNEY.sync)KJTB_JOURNEY.sync()}catch(e){}});
  clear.addEventListener('click',()=>locked(async()=>{
   if(localStorage.getItem(disabledKey)==='1'){localStorage.removeItem(disabledKey);clear.textContent=L.clr;status('Offline study enabled. Open My Bible study online to prepare it.');return}
   const state=await read();if(!confirm(state.queue.length?'This will erase unsynced notes and changes on this device. Continue?':'Remove the local copy of private notes and bookmarks from this device?'))return;
   localStorage.setItem(disabledKey,'1');await write({records:[],position:{},queue:[],prepared:false});
   /* 4.34.0: the Study Pads and the private copy of the signed-in page go too */
   try{localStorage.removeItem('kjtb_studypads_u'+uid);for(const n of await caches.keys())if(n.startsWith('kjtb-shell')){const c=await caches.open(n);for(const k of await c.keys())if(k.url.includes('kjtb_private=1'))await c.delete(k)}}catch(e){}clear.textContent=L.clrOn;status('Local private study removed. Your online account was not changed.');
  }));
  /* 3.7.0 · Reliable offline download.
     Books come from small static files prepared by the server
     (offline-packs.php), with automatic retries, timeouts, resume, and a
     fallback to the original request. Only one copy per book is stored;
     chapters are read from it (see bible-sw.js). */
  let running=false;
  const DATA_CACHE='kjtb-public-verses-3.6.0'; /* same name as 3.6.0 so earlier downloads are kept */
  const dataUrl=(tr,op,extra={})=>{const u=new URL(config.ajax);u.search=new URLSearchParams({action:'kjtb_data',op,tr,...extra});return u.href};
  const jsonResponse=x=>new Response(JSON.stringify(x),{headers:{'Content-Type':'application/json'}});
  const wait=ms=>new Promise(r=>setTimeout(r,ms));
  async function fetchJSON(u,tries=4){
   let last=null;
   for(let i=0;i<tries;i++){
    if(i)await wait([0,1500,4000,9000][i]||9000);
    if(!online())throw Error('offline');
    const ctl=new AbortController(),timer=setTimeout(()=>ctl.abort(),45000);
    try{
     const r=await fetch(u,{credentials:'same-origin',cache:'no-cache',signal:ctl.signal});
     if(!r.ok){last=Error('HTTP '+r.status);if(r.status===400||r.status===404)break;continue}
     let j;try{j=JSON.parse(await r.text())}catch(e){last=Error('unreadable reply');continue}
     if(!j||!j.success){last=Error(j&&j.data&&j.data.message||'refused');break}
     return j;
    }catch(e){last=e.name==='AbortError'?Error('timed out'):e}
    finally{clearTimeout(timer)}
   }
   throw last||Error('failed');
  }
  async function isReady(tr){
   try{const cache=await caches.open(DATA_CACHE),b=await cache.match(dataUrl(tr,'books'));if(!b)return false;
    const books=(await b.json()).data||[];if(!books.length)return false;
    for(const x of books)if(!(await cache.match(dataUrl(tr,'offline_book',{book:x.book_code}))))return false;
    return true}catch(e){return false}
  }
  async function downloadTranslation(tr,label,fresh){
   const cache=await caches.open(DATA_CACHE);
   let lock=null;try{if(navigator.wakeLock)lock=await navigator.wakeLock.request('screen')}catch(e){}
   try{
    try{if(navigator.storage&&navigator.storage.estimate){const e=await navigator.storage.estimate();if(e.quota&&e.quota-e.usage<25*1048576)status('This device is low on storage space; the download may not fit.')}}catch(e){}
    let books;
    try{books=(await fetchJSON(dataUrl(tr,'offline_manifest'))).data.books}
    catch(e){if(e.message==='offline')throw e;books=((await fetchJSON(dataUrl(tr,'books'))).data||[]).map(x=>Object.assign({},x,{url:null}))}
    if(!books||!books.length)throw Error('This translation is not installed on the site.');
    await cache.put(dataUrl(tr,'books'),jsonResponse({success:true,data:books.map(b=>({book_code:b.book_code,book:b.book,ord:b.ord}))}));
    let done=0;const failed=[];
    for(const b of books){
     const key=dataUrl(tr,'offline_book',{book:b.book_code});
     if(fresh||!(await cache.match(key))){
      try{
       let j=null;
       if(b.url){try{j=await fetchJSON(b.url,3)}catch(e){if(e.message==='offline')throw e}}
       if(!j)j=await fetchJSON(key);
       if(!Array.isArray(j.data))throw Error('unreadable reply');
       await cache.put(key,jsonResponse(j));
       const chapters=[...new Set(j.data.map(v=>+v.chapter))].sort((a,b)=>a-b);
       await cache.put(dataUrl(tr,'chapters',{book:b.book_code}),jsonResponse({success:true,data:chapters}));
      }catch(e){if(e.name==='QuotaExceededError'||e.message==='offline')throw e;failed.push(b.book||b.book_code)}
     }
     done++;status(`Saving for offline reading: ${done} of ${books.length} books…`);progress.set(done/books.length,(b.book||b.book_code)+' · '+done+' / '+books.length);progress.check();
    }
    if(failed.length)throw Object.assign(Error('partial'),{failed,total:books.length});
    try{if(navigator.storage&&navigator.storage.persist)await navigator.storage.persist()}catch(e){}
    status(`\u2713 ${label} is saved for offline reading.`);
   }finally{try{if(lock)lock.release()}catch(e){}}
  }
  const ready=document.createElement('span');ready.className='kjtb-offline-ready';download.after(ready);
  const select=root.querySelector('#kjtb-translation');
  let lastChecked='';
  async function refreshReady(){const tr=select&&select.value;if(!tr||tr===lastChecked)return;lastChecked=tr;const opt=select.selectedOptions&&select.selectedOptions[0];which.textContent=opt?opt.text:'';const ok=await isReady(tr);if(select.value===tr){ready.textContent=ok?'\u2713 Saved offline':'';download.textContent=ok?L.dlUp:L.dl}}
  if(select){select.addEventListener('change',()=>{lastChecked='';refreshReady();audLoad()});card.addEventListener('toggle',()=>{if(card.open){audLoad();devDraw()}});['online','offline'].forEach(ev=>window.addEventListener(ev,()=>{if(card.open){devDraw();audDraw()}}));setTimeout(()=>audLoad(),1500);setInterval(refreshReady,2000);setTimeout(refreshReady,800)}
  /* 4.97.0: one Bible saved for reading without internet (the Offline window's button and the Library);
     the answer: ok, stopped, offline, space, partial, error */
  async function saveBible(tr,label,fresh){ /* 4.98.0: fresh = fetch every book again (Update everything here) */
   if(running)return 'busy';
   if(!online()){status('Connect to the internet to download a translation.');return 'offline'}
   running=true;download.disabled=true;let res='ok';
   label=label||trName(tr);
   progress.start(TT('Saving')+': '+label);
   try{await downloadTranslation(tr,label,!!fresh);sizes(tr,true);try{window.dispatchEvent(new Event('kjtb-offline-saved'))}catch(e){}}
   catch(e){
    if(e.name==='QuotaExceededError'){res='space';status('There is not enough storage space on this device. Free some space, then press the button again.')}
    else if(e.message==='offline'){res='offline';status('The connection was lost. Everything saved so far is kept; press the button again to continue.')}
    else if(e.message==='stopped'){res='stopped';status(TT('Stopped. What was saved is kept; press the button again to continue.'))}
    else if(e.message==='partial'){res='partial';status(`${e.total-e.failed.length} of ${e.total} books saved. A few could not be downloaded (${e.failed.slice(0,3).join(', ')}${e.failed.length>3?'…':''}). Press the button again to finish; saved books are kept.`)}
    else{res='error';status('The download was interrupted ('+e.message+'). Everything saved so far is kept; press the button again to continue.')}
   }
   finally{running=false;download.disabled=false;lastChecked='';refreshReady();progress.end();devDraw()}
   return res;
  }
  download.addEventListener('click',()=>{const tr=select.value;saveBible(tr,(select.selectedOptions[0]&&select.selectedOptions[0].text)||tr)});
  /* 4.97.0: what the Library (panels.js) uses: the Bibles and recordings on this device, saving and deleting them */
  window.KJTB_OFF={
   ajax:config.ajax,
   bibles:()=>select?[...select.options].map(o=>({tr:o.value,name:o.text})):[],
   name:tr=>trName(tr),
   savedBibles,isReady,size:sizes,
   saveBible,
   removeBible:async tr=>{await removeBible(tr);lastChecked='';refreshReady();devDraw()},
   busy:()=>running||audBusy,
   stop:()=>{try{window.dispatchEvent(new Event('kjtb-dl-stop'))}catch(e){}},
   audioSaved:()=>{audScan();return savedMap()},
   audioNames:()=>{try{return JSON.parse(localStorage.getItem(NKEY))||{}}catch(e){return {}}},
   saveAudio:(tr,t,books,name)=>audRun(books,{tr,t,name}),
   removeAudio:async(tr,track,code)=>{await removeAudio(tr,track,code);audDraw();devDraw()},
   audScan,
   read:tr=>{useTr(tr);closeWin()}
  };
  try{window.dispatchEvent(new Event('kjtb-off-ready'))}catch(e){}
 });
})();
