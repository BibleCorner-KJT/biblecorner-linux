/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
document.addEventListener('DOMContentLoaded',()=>{
 const root=document.querySelector('.kjtb'),panel=document.querySelector('#kjtb-study');
 if(!root||!panel)return;
 /* 4.1.5: sign in, backup & restore, email, study key and delete live in their own area above My Reading Journey and My Bible study. */
 const zone=document.querySelector('#kjtb-account-zone')||panel;
 document.querySelectorAll('a[href="#kjtb-study"]').forEach(link=>link.addEventListener('click',()=>{panel.open=true}));
 const shareMessage=panel.querySelector('#kjtb-share-message');
 const passageLink=x=>{const base=location.origin+location.pathname;return base+'#/read/'+[x.translation,x.book,x.chapter,x.verse||0].map(encodeURIComponent).join('/')};
 async function share(x){
  if(!x.translation||!x.book||!x.chapter){shareMessage.textContent='Choose a passage first.';return}
  const url=passageLink(x);const title='Bible passage';
  try{
   if(navigator.share){await navigator.share({title,url});shareMessage.textContent='Passage shared.'}
   else if(navigator.clipboard){await navigator.clipboard.writeText(url);shareMessage.textContent='Passage link copied.'}
   else{window.prompt('Copy this passage link:',url);shareMessage.textContent='Passage link ready to copy.'}
  }catch(e){if(e.name!=='AbortError'){window.prompt('Copy this passage link:',url);shareMessage.textContent='Passage link ready to copy.'}}
 }
 panel.querySelector('#kjtb-study-share').addEventListener('click',()=>share({translation:root.querySelector('#kjtb-translation')?.value,book:root.querySelector('#kjtb-book')?.value,chapter:root.querySelector('#kjtb-chapter')?.value,verse:root.querySelector('#kjtb-verse')?.value||0}));
 /* 3.9.9 · study key box: copy / save / print (a new key, or the current key shown again) */
 const TT=x=>window.KJTB_T?window.KJTB_T(x):x;
 const logoUrl=(()=>{const sc=document.querySelector('script[src*="assets/study.js"]');return sc?sc.src.replace(/assets\/study\.js.*$/,'assets/img/breakfree-key.jpg'):''})();
 /* 4.0.1: print / save as PDF: page 1 is the key card (Break Free picture, key, email); the following
    pages are the study itself (Study Pads, then saved passages). Built as its own document in a hidden
    frame, so the site's theme cannot change it. */
 function printKey(studyKey){
  const root=panel.closest('.kjtb'),dir=root?.getAttribute('dir')||'ltr',lang=root?.getAttribute('lang')||'en';
  const img=(window.KJTB_STUDY&&KJTB_STUDY.keyImage)||logoUrl,email=(window.KJTB_STUDY&&KJTB_STUDY.email)||'';
  const esc=v=>String(v??'').replace(/[&<>"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));
  const css='@page{size:A4;margin:14mm}*{box-sizing:border-box}body{margin:0;font:11pt/1.5 Georgia,"Times New Roman",serif;color:#1d1a22}'
   +'.card{width:150mm;margin:10mm auto 0;border:2px solid #3e093f;border-radius:6mm;overflow:hidden;text-align:center;page-break-after:always;break-after:page}'
   +'.bandwrap{position:relative;direction:ltr;border-bottom:2px solid #3e093f}.band{display:block;width:100%;height:52mm;object-fit:cover;object-position:68% 38%}'+'.brand{position:absolute;left:6mm;top:5mm;text-align:left;color:#fff}.brand img{display:block;height:24mm;width:auto;margin:0 0 2mm;padding:1.5mm 2mm;border-radius:3mm;background:rgba(255,255,255,.92);box-shadow:0 1px 4px rgba(0,0,0,.35)}'+'.brand .kt{margin:0;font:700 14pt Georgia,serif;letter-spacing:.02em;color:#fff;text-shadow:0 1px 3px rgba(0,0,0,.6)}.brand .ks{margin:.5mm 0 0;font:700 9pt system-ui,sans-serif;letter-spacing:.22em;text-transform:uppercase;color:#f3c94e;text-shadow:0 1px 3px rgba(0,0,0,.6)}'
   +'.body{padding:8mm 12mm 9mm}.site{font:700 9.5pt system-ui,sans-serif;letter-spacing:.18em;text-transform:uppercase;color:#6b4423;margin:0 0 3mm}'
   +'.title{font-size:16pt;font-weight:700;color:#3e093f;margin:0}.key{font:700 20pt ui-monospace,"Courier New",monospace;letter-spacing:.06em;margin:6mm 0;direction:ltr;unicode-bidi:isolate}'
   +'.email{margin:0 0 4mm;font-size:11pt}.email b{direction:ltr;unicode-bidi:isolate}.how{font-size:10.5pt;margin:0 0 3mm}.warn{font-size:10pt;color:#8b3a3a;margin:0}'
   +'h1{font-size:18pt;color:#3e093f;margin:0 0 2mm}h2{font-size:14pt;color:#0f5d66;margin:7mm 0 2mm;border-bottom:1px solid #cfdede;padding-bottom:1mm}'
   +'.pad{margin:0 0 6mm;page-break-inside:avoid}.pad h3{font-size:12.5pt;margin:4mm 0 2mm;display:flex;align-items:center;gap:2mm}.dot{display:inline-block;width:4mm;height:4mm;border-radius:50%;border:1px solid #999}'
   +'.item{margin:0 0 2mm;padding:1.5mm 3mm;border-left:2px solid #e3d5a8}.ref{font-weight:700}.note{font-style:italic;color:#5b4a3a}.text{border-left-color:#9cc6c6}'
   +'table{width:100%;border-collapse:collapse;font-size:10pt}th,td{border-bottom:1px solid #e2e2e2;padding:1.5mm 2mm;text-align:start;vertical-align:top}th{color:#0f5d66}.small{color:#6f6a73;font-size:9.5pt}';
  /* page 1: the card */
  let h='<!doctype html><html lang="'+esc(lang)+'" dir="'+esc(dir)+'"><head><meta charset="utf-8"><title>'+esc(TT('My private Bible study key'))+'</title><style>'+css+'</style></head><body>';
  const logo=(window.KJTB_STUDY&&KJTB_STUDY.keyLogo)||'';
  h+='<div class="card"><div class="bandwrap">'+(img?'<img class="band" alt="" src="'+esc(img)+'">':'')+'<div class="brand">'+(logo?'<img alt="Knowing Jesus Today" src="'+esc(logo)+'">':'')+'<p class="kt">KJT Access Key</p><p class="ks">Break Free</p></div></div><div class="body"><p class="title">'+esc(TT('My private Bible study key'))+'</p><p class="key">'+esc(studyKey)+'</p>'
   +(email?'<p class="email">'+esc(TT('Email'))+': <b>'+esc(email)+'</b></p>':'')
   +'<p class="how">'+esc(TT('Enter this key on the Holy Bible page under “My Bible study” → “Already have a key?”.'))+'</p><p class="warn">'+esc(TT('Keep it private: anyone with this key can open your study. A lost key cannot be recovered.'))+'</p></div></div>';
  /* the following pages: the study */
  h+='<h1>'+esc(TT('My Bible study'))+'</h1><p class="small">'+esc(new Date().toLocaleDateString(window.KJTB_UI&&window.KJTB_UI_LANG!=='en'?window.KJTB_UI.locale:undefined,{year:'numeric',month:'long',day:'numeric'}))+'</p>';
  const pads=P()?P().all():[];
  if(pads.length){
   h+='<h2>'+esc(TT('Study Pads'))+'</h2>';
   pads.slice().sort((a,b)=>(P().nameOf(a.tag)).localeCompare(P().nameOf(b.tag))).forEach(pd=>{
    h+='<div class="pad"><h3><span class="dot" style="background:'+esc(pd.color||'#ddd')+'"></span>'+esc(P().nameOf(pd.tag))+'</h3>';
    const placed=new Set();
    (pd.items||[]).forEach(it=>{
     const ind='margin-inline-start:'+(Math.min(4,+it.indent||0)*6)+'mm';
     if(it.t==='text'){h+='<div class="item text" style="'+ind+'">'+(it.html||'')+'</div>';return}
     const r=records.find(x=>key(x)===it.ref.split('|').slice(0,4).join('|'))||records.find(x=>[x.translation,x.book,x.chapter,x.verse].join('|')===it.ref);
     if(r){placed.add(r.id);h+='<div class="item" style="'+ind+'"><span class="ref">'+esc(label(r))+'</span>'+(r.note?'<div class="note">'+esc(r.note)+'</div>':'')+'</div>'}
    });
    records.filter(r=>(r.tags||[]).includes(pd.tag)&&!placed.has(r.id)).forEach(r=>{h+='<div class="item"><span class="ref">'+esc(label(r))+'</span>'+(r.note?'<div class="note">'+esc(r.note)+'</div>':'')+'</div>'});
    h+='</div>';
   });
  }
  h+='<h2>'+esc(TT('Saved passages'))+'</h2>';
  if(!records.length)h+='<p class="small">'+esc(TT('No bookmarks yet. Tap “Bookmark this passage” to save one.'))+'</p>';
  else{h+='<table><thead><tr><th>'+esc(TT('Passage'))+'</th><th>'+esc(TT('Study Pads'))+'</th><th>'+esc(TT('Note'))+'</th></tr></thead><tbody>';
   records.slice().sort((a,b)=>bookIndex(a.book)-bookIndex(b.book)||(+a.chapter)-(+b.chapter)||(+a.verse)-(+b.verse)).forEach(r=>{h+='<tr><td class="ref">'+esc(label(r))+'</td><td>'+esc(((r.tags||[]).map(t=>window.KJTB_PADS&&KJTB_PADS.isPad&&KJTB_PADS.isPad(t)?KJTB_PADS.nameOf(t):String(t).replace(/[-_]+/g,' ').replace(/^./,c=>c.toUpperCase()))).join(', '))+'</td><td>'+esc(r.note||'')+'</td></tr>'});
   h+='</tbody></table>'}
  h+='</body></html>';
  const fr=document.createElement('iframe');fr.setAttribute('aria-hidden','true');fr.style.cssText='position:fixed;right:0;bottom:0;width:0;height:0;border:0;visibility:hidden';
  document.body.append(fr);const doc=fr.contentWindow.document;doc.open();doc.write(h);doc.close();
  const imgs=[...doc.images];
  Promise.all(imgs.map(i=>i.complete?1:new Promise(r=>{i.onload=i.onerror=r;setTimeout(r,6000)}))).then(()=>{
   try{fr.contentWindow.focus();fr.contentWindow.print()}catch(e){window.print()}
   setTimeout(()=>fr.remove(),60000);
  });
 }
 function bindKeyBox(scope,key){
  const msg=m=>{shareMessage.textContent=m};
  scope.querySelector('[data-kjtb-key-copy]')?.addEventListener('click',async()=>{try{await navigator.clipboard.writeText(key);msg('Study key copied.')}catch(e){window.prompt('Copy your study key:',key)}});
  scope.querySelector('[data-kjtb-key-save]')?.addEventListener('click',()=>{const text='Knowing Jesus Today · '+TT('My private Bible study key')+'\n\n'+key+'\n\n'+TT('Enter this key on the Holy Bible page under “My Bible study” → “Already have a key?”.')+'\n'+TT('Keep it private: anyone with this key can open your study. A lost key cannot be recovered.')+'\n';const url=URL.createObjectURL(new Blob([text],{type:'text/plain'}));const a=document.createElement('a');a.href=url;a.download='my-bible-study-key.txt';a.click();setTimeout(()=>URL.revokeObjectURL(url),5000);msg('Key saved as a file.')});
  scope.querySelector('[data-kjtb-key-print]')?.addEventListener('click',()=>printKey(key));
 }
 const keyValue=zone.querySelector('#kjtb-key-value');
 if(keyValue)bindKeyBox(keyValue.closest('.kjtb-key-box')||panel,keyValue.textContent.trim());
 /* 4.0.0: change (or add) the email of this study: confirmed by a link and a 6-digit code sent to the new address */
 (function(){const box=zone.querySelector('#kjtb-email-panel');if(!box)return;
  const msg=box.querySelector('.kjtb-echg-msg'),send=box.querySelector('[data-kjtb-echg-send]'),confirm=box.querySelector('[data-kjtb-echg-confirm]'),codeRow=box.querySelector('.kjtb-echg-code');
  const post=async(action,data)=>{const body=new URLSearchParams(Object.assign({action,nonce:KJTB_STUDY.nonce},data));const r=await fetch(KJTB_STUDY.ajax,{method:'POST',credentials:'same-origin',body});return r.json()};
  send?.addEventListener('click',async()=>{const email=box.querySelector('#kjtb-echg-email').value.trim();if(!email){msg.textContent='Please enter a valid email address.';return}
   send.disabled=true;try{const j=await post('kjtb_email_change_request',{email,return:send.dataset.return||location.href});msg.textContent=j.data?.message||'';if(j.success){codeRow.hidden=false;box.querySelector('#kjtb-echg-code').focus({preventScroll:true})}}catch(e){msg.textContent='Something went wrong. Please try again.'}finally{send.disabled=false}});
  confirm?.addEventListener('click',async()=>{const code=box.querySelector('#kjtb-echg-code').value.trim();confirm.disabled=true;
   try{const j=await post('kjtb_email_change_code',{code});msg.textContent=j.data?.message||'';if(j.success){codeRow.hidden=true;const now=box.querySelector('.kjtb-echg-now');if(now){now.textContent='';now.append('Current email: ');const b=document.createElement('strong');b.textContent=j.data.email;now.append(b)}box.querySelector('#kjtb-echg-email').value=''}}catch(e){msg.textContent='Something went wrong. Please try again.'}finally{confirm.disabled=false}});
 })();
 /* 4.0.2: delete the account and everything in it (on the site, then on this device) */
 (function(){const box=zone.querySelector('#kjtb-delete-panel');if(!box)return;
  const ok=box.querySelector('#kjtb-delete-ok'),go=box.querySelector('[data-kjtb-delete]'),msg=box.querySelector('.kjtb-delete-msg');
  ok?.addEventListener('change',()=>{go.disabled=!ok.checked});
  box.querySelector('[data-kjtb-open-backup]')?.addEventListener('click',()=>{const t=zone.querySelector('[data-kjtb-toggle="kjtb-backup-panel"]');if(t)t.click()});
  go?.addEventListener('click',async()=>{
   if(!ok.checked)return;
   if(!confirm(TT('Delete your account and everything in it? This cannot be undone.')))return;
   go.disabled=true;msg.textContent=TT('Deleting…');
   try{const body=new URLSearchParams({action:'kjtb_account_delete',nonce:KJTB_STUDY.nonce,confirm:'DELETE'});
    const j=await (await fetch(KJTB_STUDY.ajax,{method:'POST',credentials:'same-origin',body})).json();
    if(!j.success){msg.textContent=j.data?.message||'The account could not be deleted. Please try again.';go.disabled=false;return}
    /* this device: the offline study copy and the study's preferences (downloaded Bibles are kept) */
    const uid=j.data.uid||(window.KJTB_OFFLINE_CONFIG&&KJTB_OFFLINE_CONFIG.userId);
    try{if(uid&&window.indexedDB)indexedDB.deleteDatabase('kjtb-private-study-'+uid)}catch(e){}
    try{Object.keys(localStorage).forEach(k=>{if((k.startsWith('kjtb_')||k.startsWith('kjtb-'))&&k!=='kjtb_ui_lang')localStorage.removeItem(k)})}catch(e){}
    const u=new URL(location.href);u.searchParams.set('kjtb_deleted','1');location.replace(u.href);
   }catch(e){msg.textContent='The account could not be deleted. Please try again.';go.disabled=false}
  });
 })();
 /* show the current key again (signed-in readers) */
 zone.querySelector('[data-kjtb-key-show]')?.addEventListener('click',async e=>{
  const btn=e.currentTarget,out=zone.querySelector('#kjtb-key-shown');if(!out)return;
  if(out.firstChild){out.replaceChildren();btn.setAttribute('aria-expanded','false');return}
  btn.disabled=true;
  try{const body=new URLSearchParams({action:'kjtb_key_show',nonce:KJTB_STUDY.nonce});const r=await (await fetch(KJTB_STUDY.ajax,{method:'POST',credentials:'same-origin',body})).json();
   if(!r.success)throw new Error();const d=r.data;
   if(d.state==='ok'){const box=document.createElement('div');box.className='kjtb-key-box';box.innerHTML='<p class="kjtb-key-title"></p><p class="kjtb-key-value"></p><div class="kjtb-study-actions"><button type="button" data-kjtb-key-copy>Copy key</button><button type="button" data-kjtb-key-save>Save as a file</button><button type="button" data-kjtb-key-print>Print</button></div>';box.querySelector('.kjtb-key-title').textContent='Your study key';box.querySelector('.kjtb-key-value').textContent=d.key;out.replaceChildren(box);bindKeyBox(box,d.key);btn.setAttribute('aria-expanded','true')}
   else{const p=document.createElement('p');p.className='kjtb-study-private';p.textContent=d.state==='old'?'This key was created before keys could be shown again. Create a new study key to be able to view it any time (your old key will stop working).':'No study key yet.';out.replaceChildren(p)}
  }catch(err){const p=document.createElement('p');p.textContent='Could not show the key. Please try again.';out.replaceChildren(p)}finally{btn.disabled=false}
 });
 const guest=!window.KJTB_STUDY?.signedIn;
 if(!panel.querySelector('#kjtb-study-list'))return;
 const importForm=zone.querySelector('.kjtb-import form');
 if(importForm){
  const file=importForm.querySelector('input[type="file"]'),preview=importForm.querySelector('.kjtb-andbible-preview-button'),submit=importForm.querySelector('.kjtb-andbible-import-button'),status=importForm.querySelector('.kjtb-andbible-preview');
  file.addEventListener('change',()=>{submit.disabled=true;status.replaceChildren()});
  preview.addEventListener('click',async()=>{
    if(!file.files.length){status.textContent='Choose an AndBible backup first.';return}
    preview.disabled=true;submit.disabled=true;status.textContent='Checking backup…';
    try{try{await KJTB_OFFLINE.fresh()}catch(e){}
    const body=new FormData();body.append('action','kjtb_andbible_preview');body.append('nonce',KJTB_STUDY.importNonce);body.append('kjtb_andbible_backup',file.files[0]);
    const response=await fetch(KJTB_STUDY.ajax,{method:'POST',credentials:'same-origin',body});const result=await response.json();
    if(!result.success)throw Error(result.data?.message||'Could not preview this backup.');
    const x=result.data,labels=Object.entries(x.labels||{});status.replaceChildren();
    const summary=document.createElement('strong');summary.textContent=TT('%1 new passages, %2 already here gain Study Pads or notes, %3 unchanged.').replace('%1',x.added).replace('%2',x.updated).replace('%3',x.skipped);status.append(summary);if(x.studypads){const pads=document.createElement('p');pads.className='kjtb-pads-found';pads.textContent=(x.pad_entries?TT('%1 Study Pads with %2 text entries:').replace('%2',x.pad_entries):TT('%1 Study Pads:')).replace('%1',x.studypads);status.append(pads)}
    if(Array.isArray(x.pad_list)&&x.pad_list.length){const box=document.createElement('div');box.className='kjtb-pads-found__list';x.pad_list.forEach(p=>{const c=document.createElement('span');c.className='kjtb-padchip';c.style.setProperty('--pc',p.color||'#ccc');const i=document.createElement('i');c.append(i,document.createTextNode((p.name||p.tag)+' \u00b7 '+p.count));box.append(c)});status.append(box)}
    if(x.unsupported){const miss=document.createElement('p');miss.className='kjtb-import-missing';miss.textContent=TT('Not on this site yet, so not imported:')+' '+((x.missing||[]).join(', ')||x.unsupported);status.append(miss)}
    const note=document.createElement('p');note.textContent=TT('Check the Study Pads above, then import within 15 minutes. Nothing you already have is removed.');status.append(note);submit.disabled=false;
   }catch(error){status.textContent=error.message}finally{preview.disabled=false}
  });
 }
  /* 4.19.0: both import forms get a fresh security key just before they are sent */
  [importForm,zone.querySelector('.kjtb-json-import:not(.kjtb-guest-import) form')].forEach(f=>{if(!f)return;let ok=false;f.addEventListener('submit',e=>{if(ok)return;e.preventDefault();const b=f.querySelector('button[type="submit"]');if(b)b.disabled=true;Promise.resolve(window.KJTB_OFFLINE&&KJTB_OFFLINE.fresh&&KJTB_OFFLINE.fresh()).catch(()=>{}).then(()=>{ok=true;f.submit()})})});
  const jsonForm=zone.querySelector('.kjtb-json-import:not(.kjtb-guest-import) form');
 if(jsonForm){
  const file=jsonForm.querySelector('input[type="file"]'),preview=jsonForm.querySelector('.kjtb-json-preview-button'),submit=jsonForm.querySelector('.kjtb-json-import-button'),status=jsonForm.querySelector('.kjtb-json-preview');
  file.addEventListener('change',()=>{submit.disabled=true;status.textContent=''});
  preview.addEventListener('click',async()=>{
    if(!file.files.length){status.textContent='Choose a KJT study JSON file first.';return}
    preview.disabled=true;submit.disabled=true;status.textContent='Checking study file…';
    try{try{await KJTB_OFFLINE.fresh()}catch(e){}
    const body=new FormData();body.append('action','kjtb_json_study_preview');body.append('nonce',KJTB_STUDY.jsonImportNonce);body.append('kjtb_study_json',file.files[0]);
    const response=await fetch(KJTB_STUDY.ajax,{method:'POST',credentials:'same-origin',body});const result=await response.json();
    if(!result.success)throw Error(result.data?.message||'Could not preview this file.');
    const x=result.data;status.textContent=`${x.added} new bookmarks, ${x.updated} gain notes or tags, ${x.unchanged} unchanged, ${x.unsupported} unsupported. Review these counts, then import within 15 minutes.`;if(x.reading){const t=document.createElement('span');t.textContent='Your reading journey is in this file too and will be added.';status.append(' ',t)}submit.disabled=false;
   }catch(error){status.textContent=error.message}finally{preview.disabled=false}
  });
 }
 const $=s=>root.querySelector(s),book=$('#kjtb-book'),chapter=$('#kjtb-chapter'),verse=$('#kjtb-verse'),translation=$('#kjtb-translation'),note=$('#kjtb-study-note'),message=$('#kjtb-study-message'),list=$('#kjtb-study-list'),resume=$('#kjtb-study-resume');
 let records=[],last={},savingTimer=0,selectedId='',visibleCount=60,renderGeneration=0,selected=new Set();const filter=panel.querySelector('#kjtb-study-filter'),tagFilter=panel.querySelector('#kjtb-tag-filter'),existingTag=panel.querySelector('#kjtb-existing-tag'),bulkTag=panel.querySelector('#kjtb-bulk-tag');
 const current=()=>{const vt=document.getElementById('kjtb-verse-to'),o={translation:translation.value,book:book.value,chapter:chapter.value,verse:verse.value||'0'};if(vt&&+vt.value>+o.verse&&+o.verse>0)o.verse_end=vt.value;return o};
 const key=x=>[x.translation,x.book,x.chapter,x.verse||'0'].join('|');
 function say(s){message.textContent=s}
  /* 4.19.0: other windows (the study in its own window) stay in step; a passage opened from the study window opens in the Bible window */
  const BC=(()=>{try{return 'BroadcastChannel' in window?new BroadcastChannel('kjtb-study-'+String((window.KJTB_OFFLINE_CONFIG&&KJTB_OFFLINE_CONFIG.userId)||0)):null}catch(e){return null}})();
  let bcTimer=0;
  if(BC)BC.addEventListener('message',e=>{const m=e.data||{};
   if(m.t==='changed'){clearTimeout(bcTimer);bcTimer=setTimeout(()=>{sendRaw('list').then(r=>{records=r.records||[];render();syncNote()}).catch(()=>{});if(P()&&P().reload)P().reload()},250)}
   else if(m.t==='go'&&!window.KJTB_SOLO&&m.hash){location.hash=m.hash;window.dispatchEvent(new Event('hashchange'));try{window.focus()}catch(x){}BC.postMessage({t:'went'})}
  });
  /* 4.34.0: back in the app or the tab: bring in bookmarks and notes changed on your other devices */
  let lastPull=Date.now();
  document.addEventListener('visibilitychange',()=>{if(document.hidden||!navigator.onLine||Date.now()-lastPull<20000||!(window.KJTB_OFFLINE_CONFIG&&+KJTB_OFFLINE_CONFIG.userId))return;lastPull=Date.now();sendRaw('list').then(r=>{records=r.records||[];render();syncNote()}).catch(()=>{})});
  const tell=op=>{if(BC&&!['list','texts','position'].includes(op))try{BC.postMessage({t:'changed'})}catch(e){}};
  async function send(op,data={}){const out=await sendRaw(op,data);tell(op);return out}
  async function sendRaw(op,data={}){
   const onlineSend=async()=>{
   const body=new URLSearchParams({action:'kjtb_study',nonce:KJTB_STUDY.nonce,clientUser:String(KJTB_OFFLINE_CONFIG.userId),op,...data});
   const response=await fetch(KJTB_STUDY.ajax,{method:'POST',credentials:'same-origin',headers:{'Content-Type':'application/x-www-form-urlencoded'},body});
   const result=await response.json();if(!result.success){const e=Error(result.data?.message||'Could not save your study.');e.status=response.status;throw e}return result.data;
  };
  return window.KJTB_OFFLINE ? KJTB_OFFLINE.send(op,data,onlineSend) : onlineSend();
 }
 /* 3.8.8: the end of a bookmarked range (e.g. Genesis 2:22-24), or null for one verse. */
 function rangeEnd(x){let c2=0,v2=0;const c1=+x.chapter,v1=Math.max(1,+x.verse||0),al={EZE:'EZK',JOE:'JOL',MAR:'MRK',PHI:'PHP',SOL:'SNG'};
  if(x.range_end){const m=/^([0-9A-Z]{2,4})\s+(\d+):(\d+)$/.exec(String(x.range_end));if(!m||(al[m[1]]||m[1])!==(al[x.book]||x.book))return null;c2=+m[2];v2=+m[3]}
  else if(x.verse_end){c2=+(x.chapter_end||c1);v2=+x.verse_end}
  if(!c2||!v2||c2<c1||(c2===c1&&v2<=v1)||c2-c1>20)return null;return [c2,v2]}
 function label(x){const tr=KJTB.versions[x.translation]?.[1]||x.translation,name=[...book.options].find(o=>o.value===x.book)?.text||x.book,e=rangeEnd(x);
  const ref=`${x.chapter}${+x.verse?(window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':'))+x.verse:''}`+(e?(e[0]===+x.chapter?'\u2013'+e[1]:'\u2013'+e[0]+(window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':'))+e[1]):'');return `${name} ${ref} · ${tr}`}
 function matching(x){const q=filter.value.trim().toLocaleLowerCase(),tag=tagFilter.value;return (!tag||(x.tags||[]).includes(tag))&&(!q||(label(x)+' '+(x.note||'')+' '+padsOf(x).map(t=>P()&&P().nameOf?P().nameOf(t):t).join(' ')).toLocaleLowerCase().includes(q))}
 function refreshTags(){
  /* 4.32.0: hashtags are gone; Study Pads are the way to gather passages, so the filter lists the Study Pads */
  const tags=P()?P().names():[];
  for(const select of [tagFilter,existingTag]){const current=select.value;select.replaceChildren();const first=document.createElement('option');first.value='';first.textContent=select===tagFilter?TT('All Study Pads'):'';select.append(first);tags.forEach(tag=>{const option=document.createElement('option');option.value=tag;option.textContent='\u25CF '+(P().nameOf?P().nameOf(tag):tag);select.append(option)});select.value=tags.includes(current)?current:''}
  tagFilter.closest('.kjtb-find-row')?.classList.toggle('kjtb-nopads',!tags.length)
 }
 /* 3.8.2: sort saved passages (date added, Bible order, tag, recently changed). */
 const sortSel=panel.querySelector('#kjtb-study-sort');
 try{const v=localStorage.getItem('kjtb_study_sort');if(sortSel&&v&&[...sortSel.options].some(o=>o.value===v))sortSel.value=v}catch(e){}
 /* 4.76.0: the Bible of each bookmark (its own column, as in the Linux app) */
 function trName(x){return String(KJTB.versions[x.translation]?.[1]||x.translation||'')}
 function bookIndex(code){const o=[...(book?book.options:[])].map(x=>x.value);const i=o.indexOf(code);return i<0?999:i}
 function sorter(){
  const v=sortSel?sortSel.value:'added-new',added=x=>+(x.created||x.updated||0),rev=/-rev$/.test(v),base=v.replace(/-rev$/,'');
  let f;
  if(base==='added-old')f=(a,b)=>added(a)-added(b);
  else if(base==='bible')f=(a,b)=>bookIndex(a.book)-bookIndex(b.book)||(+a.chapter)-(+b.chapter)||(+a.verse)-(+b.verse);
  else if(base==='tag')f=(a,b)=>{const ta=(a.tags||[]).slice().sort()[0],tb=(b.tags||[]).slice().sort()[0];if(!ta&&tb)return 1;if(ta&&!tb)return -1;return (ta||'').localeCompare(tb||'')||bookIndex(a.book)-bookIndex(b.book)||(+a.chapter)-(+b.chapter)};
  else if(base==='note')f=(a,b)=>{const na=(a.note||'').trim(),nb=(b.note||'').trim();if(!na&&nb)return 1;if(na&&!nb)return -1;return na.localeCompare(nb)};
  else if(base==='pad')f=(a,b)=>{const pa=padsOf(a).slice().sort()[0],pb=padsOf(b).slice().sort()[0];if(!pa&&pb)return 1;if(pa&&!pb)return -1;return (pa||'').localeCompare(pb||'')||bookIndex(a.book)-bookIndex(b.book)||(+a.chapter)-(+b.chapter)};
  else if(base==='tr')f=(a,b)=>trName(a).localeCompare(trName(b))||bookIndex(a.book)-bookIndex(b.book)||(+a.chapter)-(+b.chapter)||(+a.verse)-(+b.verse);
  else if(base==='color'){const C=['yellow','green','blue','pink','purple','orange','red'];const ci=x=>{const i=C.indexOf(x.color);return i<0?(x.color?50:99):i};f=(a,b)=>ci(a)-ci(b)||bookIndex(a.book)-bookIndex(b.book)||(+a.chapter)-(+b.chapter)||(+a.verse)-(+b.verse)}
  else if(base==='changed')f=(a,b)=>(+b.updated||0)-(+a.updated||0);
  else if(base==='changed-old')f=(a,b)=>(+a.updated||0)-(+b.updated||0);
  else f=(a,b)=>added(b)-added(a);
  if(!rev)return f;
  /* reversed, but empty tags/notes still go last */
  return (a,b)=>{if(base==='pad'){const ea=!padsOf(a).length,eb=!padsOf(b).length;if(ea!==eb)return ea?1:-1}if(base==='tag'||base==='note'){const ea=base==='tag'?!(a.tags||[]).length:!(a.note||'').trim(),eb=base==='tag'?!(b.tags||[]).length:!(b.note||'').trim();if(ea!==eb)return ea?1:-1}return f(b,a)};
 }
 if(sortSel)sortSel.addEventListener('change',()=>{try{localStorage.setItem('kjtb_study_sort',sortSel.value)}catch(e){}visibleCount=60;render()});
 /* 3.8.3: saved passages as a compact table in a scrollable box. Click a heading to sort. */
 const COLS=[['passage','Passage','bible','bible-rev'],['bible','Bible','tr','tr-rev'],['pads','Study Pads','pad','pad-rev'],['added','Added','added-new','added-old'],['edited','Edited','changed','changed-old']];
 /* 3.8.4: resizable columns (widths in px, remembered on this device; double-click an edge to reset) */
 const WKEY='kjtb_saved_widths',MINW={sel:30,passage:140,bible:70,pads:70,tags:70,added:70,edited:70,act:60};
 function getWidths(){try{return JSON.parse(localStorage.getItem(WKEY))||null}catch(e){return null}}
 function setWidths(w){try{if(w)localStorage.setItem(WKEY,JSON.stringify(w));else localStorage.removeItem(WKEY)}catch(e){}}
 function fmtDate(t){t=+t;if(!t)return '\u2014';const d=new Date(t*1000);return d.toLocaleDateString(window.KJTB_UI&&window.KJTB_UI_LANG!=='en'?window.KJTB_UI.locale:undefined,{day:'numeric',month:'short',year:d.getFullYear()===new Date().getFullYear()?undefined:'numeric'})}
 function el(tag,cls,text){const n=document.createElement(tag);if(cls)n.className=cls;if(text!=null)n.textContent=text;return n}
 function iconBtn(icon,title,fn,cls){const b=el('button','kjtb-ic'+(cls?' '+cls:''),icon);b.type='button';b.title=title;b.setAttribute('aria-label',title);b.addEventListener('click',e=>{e.stopPropagation();fn()});return b}
 const savedBox=panel.querySelector('#kjtb-saved');
 if(savedBox){try{if(localStorage.getItem('kjtb_saved_open')==='0')savedBox.open=false}catch(e){}savedBox.addEventListener('toggle',()=>{try{localStorage.setItem('kjtb_saved_open',savedBox.open?'1':'0')}catch(e){}})}
 const openRows=new Set();
 function buildDetail(item){
    const dr=el('tr','kjtb-detail');dr.dataset.detail=item.id;const td=el('td');td.colSpan=7;
    const verse=el('p','kjtb-study-verse','Loading verse text\u2026');
    const note=el('p','kjtb-study-note',item.note||'No note yet.');if(!item.note)note.classList.add('is-empty');
    const area=document.createElement('textarea');area.value=item.note||'';area.maxLength=5000;area.rows=3;area.hidden=true;area.setAttribute('aria-label','Note for '+label(item));
    const bar=el('div','kjtb-note-edit');bar.hidden=true;
    const save=el('button','kjtb-btn-primary','Save note');save.type='button';const cancel=el('button','','Cancel');cancel.type='button';const st=el('span','');st.setAttribute('role','status');
    save.addEventListener('click',async()=>{save.disabled=true;try{const r=await send('update_note',{id:item.id,note:area.value});records=r.records;anchorId=item.id;render();say('Note saved privately.')}catch(e){st.textContent=e.message;save.disabled=false}});
    cancel.addEventListener('click',()=>{area.hidden=true;bar.hidden=true;note.hidden=false});
    const editLink=el('button','kjtb-link',item.note?'Edit note':'Add a note');editLink.type='button';editLink.addEventListener('click',()=>{note.hidden=true;area.hidden=false;bar.hidden=false;area.focus({preventScroll:true})});
    const tagLink=el('button','kjtb-link','Edit bookmark');tagLink.type='button';tagLink.addEventListener('click',()=>{askDetails(item)});
    const shareLink=el('button','kjtb-link','Share');shareLink.type='button';shareLink.addEventListener('click',()=>share(item));
    const links=el('div','kjtb-detail-links');links.append(editLink,tagLink,shareLink);
    const dates=el('p','kjtb-detail-dates','Added '+fmtDate(item.created||item.updated)+' \u00b7 Edited '+fmtDate(item.updated));
    bar.append(save,cancel,st);td.append(verse,note,links,dates,area,bar);dr.append(td);return dr}
 /* 3.9.0: keep your place in the list. Opening a bookmark happens in place, and when
    the list is redrawn the same bookmark stays at the same spot. */
 let anchorId=null;
 function captureAnchor(){const top=list.getBoundingClientRect().top;let row=anchorId?list.querySelector('tr.kjtb-row[data-id="'+CSS.escape(anchorId)+'"]'):null;
  if(!row)row=[...list.querySelectorAll('tr.kjtb-row')].find(r=>r.getBoundingClientRect().bottom>top+4)||null;
  const a={scroll:list.scrollTop,id:row?row.dataset.id:null,offset:row?row.getBoundingClientRect().top-top:0};anchorId=null;return a}
 function restoreAnchor(a){if(!a)return;list.scrollTop=a.scroll;if(!a.id)return;const row=list.querySelector('tr.kjtb-row[data-id="'+CSS.escape(a.id)+'"]');if(!row)return;
  list.scrollTop+=row.getBoundingClientRect().top-list.getBoundingClientRect().top-a.offset}
 function captureAnchorFixed(a){return a&&a.id?{scroll:list.scrollTop,id:a.id,offset:a.offset}:null}
 function keepVisible(tr,dr){const box=list.getBoundingClientRect(),r=tr.getBoundingClientRect(),end=(dr||tr).getBoundingClientRect();
  if(r.top<box.top+36)list.scrollTop-=box.top+36-r.top;else if(end.bottom>box.bottom){list.scrollTop+=Math.min(end.bottom-box.bottom,r.top-box.top-36)}}
 function toggleRow(item,tr,btn){
  const next=tr.nextElementSibling,open=next&&next.classList.contains('kjtb-detail');
  if(open){next.remove();openRows.delete(item.id);if(btn){btn.textContent='\u2304';btn.title='Show verse and full note';btn.setAttribute('aria-label',btn.title)}return}
  openRows.add(item.id);const dr=buildDetail(item);tr.after(dr);if(btn){btn.textContent='\u2303';btn.title='Hide details';btn.setAttribute('aria-label',btn.title)}
  const v=dr.querySelector('.kjtb-study-verse');send('texts',{ids:JSON.stringify([item.id])}).then(r=>{if(v)v.textContent=(r.texts&&r.texts[item.id])||'Verse text is not installed for this passage.';keepVisible(tr,dr)}).catch(()=>{if(v)v.textContent='Could not load verse text.'});
  keepVisible(tr,dr)}
 function render(){
  try{window.dispatchEvent(new CustomEvent('kjtb-study-records',{detail:{records:records.slice()}}))}catch(e){}
  (function bulkPads(){const bar=panel.querySelector('.kjtb-study-bulk');if(!bar)return;let sel=bar.querySelector('#kjtb-bulk-pad');
   if(!sel){sel=document.createElement('select');sel.id='kjtb-bulk-pad';sel.setAttribute('aria-label','Add the selected bookmarks to a Study Pad');const go=bar.querySelector('#kjtb-tag-selected');bar.insertBefore(sel,go?go.nextSibling:null);
    sel.addEventListener('change',()=>{const t=sel.value;sel.value='';if(!t)return;const inp=bar.querySelector('#kjtb-bulk-tag');if(inp){inp.value=t;bar.querySelector('#kjtb-tag-selected')?.click()}})}
   const names=P()?P().names():[];sel.hidden=!names.length;sel.replaceChildren(new Option('Add to a Study Pad\u2026',''),...names.map(n=>new Option('\u25CF '+(P().nameOf?P().nameOf(n):n),n)))})();
  const generation=++renderGeneration;const anchor=captureAnchor();list.replaceChildren();refreshTags();tagSuggest();
  const countEl=panel.querySelector('#kjtb-saved-count');
  if(!records.length){if(countEl)countEl.textContent='(0)';list.append(el('p','kjtb-study-empty','No bookmarks yet. Tap \u201cBookmark this passage\u201d to save one.'));return}
  const matches=records.slice().sort(sorter()).filter(matching);
  if(countEl)countEl.textContent=matches.length===records.length?'('+records.length+')':'('+matches.length+' of '+records.length+')';
  panel.querySelector('#kjtb-selection-count').textContent=selected.size+' selected';panel.classList.toggle('kjtb-has-selection',selected.size>0);
  if(!matches.length){list.append(el('p','kjtb-study-empty','No matching passages.'));return}
  const shown=matches.slice(0,visibleCount),texts=[];
  const table=el('table','kjtb-saved-table'),thead=el('thead'),hr=el('tr'),tbody=el('tbody'),colgroup=el('colgroup'),cols={};
  ['sel','passage','bible','pads','added','edited','act'].forEach(k=>{const c=el('col','col-'+k);cols[k]=c;colgroup.append(c)});
  const saved=getWidths();
  if(saved&&window.innerWidth>720){let sum=0;Object.keys(cols).forEach(k=>{const w=Math.max(MINW[k],+saved[k]||0);if(w){cols[k].style.width=w+'px';sum+=w}});table.style.width=sum+'px';table.classList.add('is-sized')}
  function startResize(key,th,e){
   e.preventDefault();e.stopPropagation();
   const ths=[...hr.children],widths={};ths.forEach(t=>{const k=(t.className.match(/c-(\w+)/)||[])[1];if(k)widths[k]=Math.round(t.getBoundingClientRect().width)});
   const x0=e.clientX,w0=widths[key];table.classList.add('is-sized','is-resizing');
   const apply=()=>{let sum=0;Object.keys(widths).forEach(k=>{cols[k].style.width=widths[k]+'px';sum+=widths[k]});table.style.width=sum+'px'};apply();
   const rtl=getComputedStyle(table).direction==='rtl'?-1:1;const move=ev=>{widths[key]=Math.max(MINW[key]||60,Math.round(w0+(ev.clientX-x0)*rtl));apply()};
   const up=()=>{window.removeEventListener('pointermove',move);window.removeEventListener('pointerup',up);table.classList.remove('is-resizing');setWidths(widths)};
   window.addEventListener('pointermove',move);window.addEventListener('pointerup',up);
  }
  const all=document.createElement('input');all.type='checkbox';all.setAttribute('aria-label','Select all shown');all.checked=shown.length>0&&shown.every(x=>selected.has(x.id));
  all.addEventListener('change',()=>{shown.forEach(x=>{if(all.checked)selected.add(x.id);else selected.delete(x.id)});render()});
  const thSel=el('th','c-sel');thSel.append(all);hr.append(thSel);
  const cur=sortSel?sortSel.value:'added-new';
  COLS.forEach(([key,name,asc,desc])=>{
   const th=el('th','c-'+key),b=el('button','kjtb-sort',name),on=cur===asc||cur===desc;b.type='button';
   th.setAttribute('aria-sort',on?(cur===asc?(key==='added'||key==='edited'?'descending':'ascending'):(key==='added'||key==='edited'?'ascending':'descending')):'none');
   if(on){const arrow=el('span','kjtb-sort__arrow',cur===asc?(key==='added'||key==='edited'?'\u25BC':'\u25B2'):(key==='added'||key==='edited'?'\u25B2':'\u25BC'));b.append(arrow);th.classList.add('is-sorted')}
   b.title='Sort by '+name.toLowerCase();
   b.addEventListener('click',()=>{if(sortSel){sortSel.value=cur===asc?desc:asc;try{localStorage.setItem('kjtb_study_sort',sortSel.value)}catch(e){}}visibleCount=60;render()});
   const grip=el('span','kjtb-col-resize');grip.title='Drag to resize. Double-click to reset all columns.';grip.setAttribute('aria-hidden','true');
   grip.addEventListener('pointerdown',e=>startResize(key,th,e));grip.addEventListener('click',e=>e.stopPropagation());
   grip.addEventListener('dblclick',e=>{e.stopPropagation();setWidths(null);render()});
   th.append(b,grip);hr.append(th)});
  hr.append(el('th','c-act',''));thead.append(hr);table.append(colgroup,thead,tbody);
  shown.forEach(item=>{
   const tr=el('tr','kjtb-row');tr.dataset.id=item.id;if(selected.has(item.id))tr.classList.add('is-selected');
   const cb=document.createElement('input');cb.type='checkbox';cb.className='kjtb-study-select';cb.checked=selected.has(item.id);cb.setAttribute('aria-label','Select '+label(item));
   cb.addEventListener('change',()=>{if(cb.checked)selected.add(item.id);else selected.delete(item.id);tr.classList.toggle('is-selected',cb.checked);panel.querySelector('#kjtb-selection-count').textContent=selected.size+' selected';panel.classList.toggle('kjtb-has-selection',selected.size>0);all.checked=shown.every(x=>selected.has(x.id))});
   const tdSel=el('td','c-sel');tdSel.append(cb);
   const tdP=el('td','c-passage'),openBtn=el('button','kjtb-study-open',label(item));openBtn.prepend(ribbon(padHex(item)));openBtn.type='button';openBtn.title='Open '+label(item);openBtn.addEventListener('click',()=>open(item));
   const preview=el('span','kjtb-verse-preview','');texts.push([item.id,preview]);tdP.append(openBtn,preview);
   if((item.note||'').trim()){const nl=el('span','kjtb-note-line','\u270E '+item.note.trim().replace(/\s+/g,' '));nl.title=item.note;tdP.append(nl)}
   const tdPad=el('td','c-pads');padsOf(item).forEach(t=>{const b=padChip(t,false,()=>P()&&P().open(t));b.title=TT('Open the Study Pad')+': '+(P()&&P().nameOf?P().nameOf(t):t);tdPad.append(b)});tdPad.title=padsOf(item).map(t=>P()&&P().nameOf?P().nameOf(t):t).join(', ');if(!padsOf(item).length){const ad=el('button','kjtb-padadd','\uFF0B');ad.type='button';ad.title=TT('Put it in a Study Pad');ad.setAttribute('aria-label',ad.title);ad.addEventListener('click',()=>askDetails(item,{focus:'pads'}));tdPad.append(ad)}
   const tdB=el('td','c-bible',trName(item));tdB.title=tdB.textContent;
   /* on a phone the columns are folded: the date and the Bible stay seen under the passage */
   tdP.append(el('span','kjtb-row-meta',fmtDate(item.created||item.updated)+(item.updated&&fmtDate(item.updated)!==fmtDate(item.created)?' \u00b7 '+TT('edited')+' '+fmtDate(item.updated):'')+' \u00b7 '+trName(item)));
   const tdA=el('td','c-added',fmtDate(item.created||item.updated)),tdE=el('td','c-edited',fmtDate(item.updated));
   const tdX=el('td','c-act'),more=iconBtn(openRows.has(item.id)?'\u2303':'\u2304',openRows.has(item.id)?'Hide details':'Show verse and full note',()=>toggleRow(item,tr,more),'kjtb-ic--more');
   tdX.append(more,iconBtn('\u270E','Edit bookmark',()=>askDetails(item),'kjtb-ic--edit'),iconSvgBtn(NOTEBOOK,'Put it in a Study Pad',()=>askDetails(item,{focus:'pads'}),'kjtb-ic--pad'),iconBtn('\u2197','Share '+label(item),()=>share(item),'kjtb-ic--share'),iconBtn('\u2715','Remove '+label(item),async()=>{if(!confirm('Remove the bookmark for '+label(item)+'?'))return;try{const r=await send('delete',{id:item.id});records=r.records;selected.delete(item.id);openRows.delete(item.id);render();say(guest?'Bookmark removed.':'Bookmark removed. You can bring it back from Recently deleted for 30 days.')}catch(e){say(e.message)}},'kjtb-ic--del'));
   tr.append(tdSel,tdP,tdB,tdPad,tdA,tdE,tdX);tbody.append(tr);
   tr.addEventListener('dblclick',e=>{if(e.target.closest('button,input'))return;toggleRow(item,tr,more)});
   if(openRows.has(item.id)){const dr=buildDetail(item);tbody.append(dr);texts.push([item.id,dr.querySelector('.kjtb-study-verse')])}
  });
  list.append(table);restoreAnchor(anchor);
  if(matches.length>shown.length){const moreAll=el('button','kjtb-study-more','Show more ('+(matches.length-shown.length)+' remaining)');moreAll.type='button';moreAll.addEventListener('click',()=>{visibleCount+=60;render()});list.append(moreAll)}
  const ids=[...new Set(texts.map(x=>x[0]))];
  for(let i=0;i<ids.length;i+=25){const chunk=ids.slice(i,i+25);
   send('texts',{ids:JSON.stringify(chunk)}).then(r=>{if(renderGeneration!==generation)return;const keep=captureAnchorFixed(anchor);texts.forEach(([id,n])=>{if(chunk.includes(id))n.textContent=(r.texts&&r.texts[id])||'Verse text is not installed for this passage.'});restoreAnchor(keep)}).catch(()=>{if(renderGeneration!==generation)return;texts.forEach(([id,n])=>{if(chunk.includes(id))n.textContent='Could not load verse text.'})});
  }
 }
 function syncNote(){const found=records.find(x=>key(x)===key(current()));selectedId=found?.id||'';note.value=found?.note||''}
  function open(x){/* 4.91.0: a bookmark of several verses opens as the whole passage (as Today's readings do) */const re=+x.verse>0?rangeEnd(x):null,vv=re?(+x.verse)+'-'+(re[0]!==+x.chapter?re[0]+':':'')+re[1]:(x.verse||0);const h='#/read/'+[x.translation,x.book,x.chapter].map(encodeURIComponent).join('/')+'/'+vv;
   if(window.KJTB_SOLO){let went=false;if(BC){const f=e=>{if(e.data&&e.data.t==='went'){went=true;BC.removeEventListener('message',f)}};BC.addEventListener('message',f);BC.postMessage({t:'go',hash:h})}
    setTimeout(()=>{if(went)return;try{if(window.opener&&!window.opener.closed){window.opener.location.hash=h;window.opener.focus();return}}catch(e){}window.open(location.pathname+h,'kjtb-bible')},450);say('Opened '+label(x)+'.');return}
   location.hash=h;window.dispatchEvent(new Event('hashchange'));last={translation:x.translation,book:x.book,chapter:x.chapter,verse:x.verse};note.value=x.note||'';selectedId=x.id||'';say('Opened '+label(x)+'.')}
 async function save(withNote){const x=current();if(!x.translation||!x.book||!x.chapter){say('Choose a passage first.');return}
  try{const r=await send('save',{...x,note:withNote?note.value:(records.find(item=>key(item)===key(x))?.note||'')});records=r.records;last=r.position;render();syncNote();say(withNote?'Note saved privately.':'Passage bookmarked.');if(!withNote&&shouldAsk()){const it=records.find(item=>key(item)===key(x));if(it)askDetails(it,{fresh:true})}}catch(e){say(e.message)}
 }

 /* 3.9.3: bookmarks from the reader (highlights), and the tags & note window */
 /* 3.9.5: Study Pads (from studypads.js): which of a bookmark's tags are pads, and their colours */
 const P=()=>window.KJTB_PADS||null;
 /* 4.0.0: children signed in with a Pilgrim Key use picture stickers instead of tags */
 const CHILD=()=>!!(window.KJTB_PILGRIM_LINK&&window.KJTB_PILGRIM_LINK.child);
 const STICKERS={heart:['\u2764\uFE0F','Heart'],star:['\u2B50','Star'],pray:['\uD83D\uDE4F','Prayer'],cross:['\u271D\uFE0F','Cross'],dove:['\uD83D\uDD4A\uFE0F','Dove'],sun:['\u2600\uFE0F','Sun'],lion:['\uD83E\uDD81','Lion'],sheep:['\uD83D\uDC11','Sheep'],light:['\uD83D\uDCA1','Light'],wow:['\uD83D\uDE2E','Wow'],question:['\u2753','Question'],smile:['\uD83D\uDE0A','Smile']};
 window.addEventListener('kjtb-child-mode',()=>{if(!document.querySelector('.kjtb-dlg-overlay'))render()});
 const isPad=t=>!!(P()&&P().isPad(t));
 const padsOf=x=>(x.tags||[]).filter(isPad);
 const plainTagsOf=x=>(x.tags||[]).filter(t=>!isPad(t));
 function padChip(t,on,onClick){const b=document.createElement('button');b.type='button';b.className='kjtb-padchip'+(on?' on':'');b.style.setProperty('--pc',P()?.colorOf(t)||'#ccc');const i=svgIcon(NOTEBOOK,'kjtb-nb');b.append(i,document.createTextNode(P()?.nameOf?P().nameOf(t):t));if(onClick)b.addEventListener('click',onClick);return b}
 window.addEventListener('kjtb-pads-changed',()=>{if(!document.querySelector('.kjtb-dlg-overlay'))render()});
 function shouldAsk(){try{return localStorage.getItem('kjtb_ask_details')!=='0'}catch(e){return true}}
 async function bookmarkRange(pos,opts={}){
  const k=key({translation:pos.translation,book:pos.book,chapter:String(pos.chapter),verse:String(pos.verse||0)}),old=records.find(item=>key(item)===k);
  const data={translation:pos.translation,book:pos.book,chapter:String(pos.chapter),verse:String(pos.verse||0),note:opts.note!==undefined?opts.note:(old?.note||'')};
  if(pos.verse_end!==undefined)data.verse_end=String(pos.verse_end||0);
  if(pos.color!==undefined)data.color=pos.color||'';
  const r=await send('save',data);records=r.records;render();return records.find(item=>key(item)===k);
 }
 /* 4.9.10: every tag you already have: tags on bookmarks and highlights, Study Pads
    (AndBible labels come in as Study Pads), and #words written in your notes */
 function noteTags(){const out=new Set();records.forEach(r=>{const n=String(r.note||'').replace(/<[^>]*>/g,' ');for(const m of n.matchAll(/(?:^|[\s(\[,;])#([\p{L}\p{N}][\p{L}\p{N}_-]{1,39})/gu))out.add(m[1].toLowerCase())});return out}
 function knownTags(){const all=new Set();records.forEach(r=>(r.tags||[]).forEach(t=>all.add(t)));(P()?P().names():[]).forEach(t=>all.add(t));noteTags().forEach(t=>all.add(t));
  const nm=t=>(P()&&P().nameOf?P().nameOf(t):t).toLowerCase();return [...all].filter(Boolean).sort((a,b)=>nm(a).localeCompare(nm(b)))}
 /* 4.9.9: your tags, suggested as you type in any tag box */
 function tagSuggest(){let dl=document.getElementById('kjtb-tag-suggest');if(!dl){dl=document.createElement('datalist');dl.id='kjtb-tag-suggest';document.body.append(dl)}dl.replaceChildren(...knownTags().map(t=>{const o=document.createElement('option');o.value=t;return o}));const bulk=panel.querySelector('#kjtb-bulk-tag');if(bulk)bulk.setAttribute('list','kjtb-tag-suggest')}
 /* 4.19.0: a ribbon for bookmarks (in the bookmark's colour), a notebook for Study Pads */
 const RIBBON='<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M6.5 2h11A1.5 1.5 0 0 1 19 3.5V22l-7-4.6L5 22V3.5A1.5 1.5 0 0 1 6.5 2z" fill="currentColor"/></svg>';
 const NOTEBOOK='<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><rect x="5.5" y="2" width="14.5" height="20" rx="2.2" fill="currentColor"/><path d="M3.5 6h4M3.5 10h4M3.5 14h4M3.5 18h4" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/><path d="M10.5 7.5h6.5M10.5 11h6.5" stroke="#fff" stroke-width="1.5" stroke-linecap="round" opacity=".85"/></svg>';
 const HL={yellow:'#e0b400',green:'#43a047',blue:'#1e88e5',pink:'#d81b60',purple:'#8e24aa'};
 function svgIcon(svg,cls){const s=document.createElement('span');s.className='kjtb-svgic '+(cls||'');s.setAttribute('aria-hidden','true');s.innerHTML=svg;return s}
 function ribbon(color){const r=svgIcon(RIBBON,'kjtb-ribbon');r.style.color=(color&&color[0]==='#')?color:(HL[color]||'#8e2438');return r}
 function padHex(item){try{const P=window.KJTB_PADS;if(!P||localStorage.getItem('kjtb_padcol')==='0')return '';for(const t of (item.tags||[])){const c=P.colorOf(t);if(c)return c}}catch(e){}return ''}
 function iconSvgBtn(svg,title,fn,cls){const b=el('button','kjtb-ic'+(cls?' '+cls:''));b.append(svgIcon(svg));b.type='button';b.title=title;b.setAttribute('aria-label',title);b.addEventListener('click',e=>{e.stopPropagation();fn()});return b}
 const padRef=x=>[x.translation,String(x.book||'').toUpperCase(),+x.chapter,+(x.verse||0)].join('|');
 /* 4.19.0: one window to add or change a bookmark: the passage (from chapter:verse to chapter:verse), its colour,
    hashtags (yours to tap, or new ones), the Study Pads it is in (or a new one), and the note */
 function askDetails(item,opts={}){
  if(!item)return;if(CHILD())return askStickers(item,opts);
  const host=panel.closest('.kjtb')||document.body;host.querySelector('.kjtb-dlg-overlay')?.remove();
  const mk=(t,c,x)=>{const n=document.createElement(t);if(c)n.className=c;if(x!=null)n.textContent=x;return n};
  const fresh=!!opts.fresh,ov=mk('div','kjtb-dlg-overlay'),dlg=mk('div','kjtb-dlg kjtb-bmed');dlg.setAttribute('role','dialog');dlg.setAttribute('aria-modal','true');
  const title=mk('h3','kjtb-dlg__title');const rib=ribbon(padHex(item));title.append(rib,mk('span','',fresh?'Bookmark saved':'Edit bookmark'));dlg.setAttribute('aria-label',TT(fresh?'Bookmark saved':'Edit bookmark'));
  dlg.append(title,mk('p','kjtb-dlg__ref',label(item)));
  /* --- this bookmark --- */
  const secB=mk('section','kjtb-bmed__sec kjtb-bmed__sec--bm');const hB=mk('h4','kjtb-bmed__h');hB.append(svgIcon(RIBBON,'kjtb-ribbon'),mk('span','','This bookmark'));secB.append(hB);
  const e0=rangeEnd(item);
  const num=(v,lab)=>{const i=document.createElement('input');i.type='number';i.inputMode='numeric';i.min='1';i.value=v?String(v):'';i.className='kjtb-bmed__num';i.setAttribute('aria-label',lab);return i};
  const fc=num(item.chapter,'From chapter'),fv=num(+item.verse||'','From verse'),tc=num(e0?e0[0]:'','To chapter'),tv=num(e0?e0[1]:'','To verse');
  const bookName=[...book.options].find(o=>o.value===item.book)?.text||item.book;
  const rg=mk('div','kjtb-bmed__range');
  const part=(lab,c,v)=>{const w=mk('span','kjtb-bmed__part');w.append(mk('span','kjtb-bmed__lab',lab),c,mk('span','kjtb-bmed__colon',':'),v);return w};
  rg.append(mk('span','kjtb-bmed__book',bookName),part('From',fc,fv),part('to',tc,tv));
  secB.append(mk('p','kjtb-dlg__label','Passage'),rg,mk('p','kjtb-dlg__hint','Leave “to” empty for one verse. Leave the verse empty for the whole chapter.'));
  /* the highest chapter and verse numbers of this book, from the reader's data */
  const getJ=async(op,extra)=>{try{const u=new URL(KJTB.ajax);u.search=new URLSearchParams({action:'kjtb_data',op,tr:item.translation,book:item.book,...(extra||{})});const j=await (await fetch(u,{credentials:'same-origin'})).json();return j.data}catch(e){return null}};
  getJ('chapters').then(d=>{if(Array.isArray(d)&&d.length){const m=String(Math.max(...d.map(Number)));fc.max=m;tc.max=m}});
  const verseMax=async(inp,c)=>{c=+c;if(!c)return;const d=await getJ('chapter',{chapter:String(c)});if(Array.isArray(d)&&d.length)inp.max=String(Math.max(...d.map(r=>+r.verse)))};
  verseMax(fv,fc.value);verseMax(tv,tc.value||fc.value);fc.addEventListener('change',()=>verseMax(fv,fc.value));tc.addEventListener('change',()=>verseMax(tv,tc.value||fc.value));
  tv.addEventListener('input',()=>{if(tv.value&&!tc.value){tc.value=fc.value;verseMax(tv,tc.value)}});
  /* colour */
  /* 4.84.0: no colour of its own: a bookmark takes the colours of its Study Pads (an old colour is cleared when saved) */
  let color='';const sw=mk('div','kjtb-bmed__colors');sw.setAttribute('role','group');sw.setAttribute('aria-label','Colour');
  const CN={yellow:'Yellow',green:'Green',blue:'Blue',pink:'Pink',purple:'Purple'};
  const drawSw=()=>{sw.replaceChildren();['',...Object.keys(HL)].forEach(c=>{const b=mk('button','kjtb-bmed__sw'+(c===color?' on':''));b.type='button';b.style.setProperty('--sw',HL[c]||'#fff');b.setAttribute('aria-pressed',c===color?'true':'false');const nm=c?CN[c]:'No colour';b.title=nm;b.setAttribute('aria-label',nm);if(!c)b.textContent='∅';b.addEventListener('click',()=>{color=c;rib.style.color=HL[c]||'#8e2438';drawSw()});sw.append(b)})};drawSw();
  void sw;
  /* 4.32.0: no more hashtags. Study Pads are chosen here: tap one to put this passage in it, tap again to take it out.
     (Tags that are not Study Pads, such as a child's stickers, are kept as they are.) */
  const chosenP=new Set(padsOf(item)),keepT=plainTagsOf(item);
  const nl=mk('label','kjtb-dlg__label','Note');const area=document.createElement('textarea');area.rows=3;area.maxLength=5000;area.value=item.note||'';area.placeholder='Write a private study note…';area.id='kjtb-dlg-note';nl.htmlFor='kjtb-dlg-note';
  secB.append(nl,area);
  /* --- the Study Pads --- */
  const secP=mk('section','kjtb-bmed__sec kjtb-bmed__sec--pads');const hP=mk('h4','kjtb-bmed__h');hP.append(svgIcon(NOTEBOOK,'kjtb-nb'),mk('span','','Study Pads'));
  const padHint=mk('p','kjtb-dlg__hint','');
  secP.append(hP,padHint);
  const padList=mk('div','kjtb-bmed__pads kjtb-bmed__pads--chips'),newSlot=mk('div','');
  const drawP=()=>{padList.replaceChildren();const names=P()?P().names():[];
   padHint.textContent=TT(names.length?'Tap a Study Pad to put this passage in it. Tap again to take it out.':'A Study Pad is a notebook on one subject: it gathers passages and your own notes, in your order. Make your first one:');
   names.forEach(t=>{const on=chosenP.has(t);const b=padChip(t,on,()=>{if(chosenP.has(t))chosenP.delete(t);else chosenP.add(t);drawP()});b.setAttribute('aria-pressed',on?'true':'false');b.append(mk('span','kjtb-padchip__tick',on?'✓':''));padList.append(b)});
   if(P()){const nb=mk('button','kjtb-dlg__chip kjtb-dlg__newpad','＋ New Study Pad');nb.type='button';nb.addEventListener('click',()=>{nb.hidden=true;P().newPadForm(tag=>{nb.hidden=false;if(tag)chosenP.add(tag);drawP()},newSlot)});padList.append(nb)}};
  drawP();secP.append(padList,newSlot);
  dlg.append(secB,secP);
  /* --- ask every time, buttons --- */
  const ask=document.createElement('input');ask.type='checkbox';ask.checked=shouldAsk();ask.id='kjtb-dlg-ask';const askl=mk('label','kjtb-dlg__ask');askl.htmlFor='kjtb-dlg-ask';askl.append(ask,' ',mk('span','','Open this window every time I bookmark'));
  if(fresh)dlg.append(askl);
  const msg=mk('p','kjtb-dlg__msg','');msg.setAttribute('role','status');
  const btns=mk('div','kjtb-dlg__btns'),saveB=mk('button','kjtb-btn-primary','Save'),skipB=mk('button','kjtb-dlg__skip',fresh?'Skip':'Cancel');saveB.type='button';skipB.type='button';
  const delB=mk('button','kjtb-dlg__del','Remove bookmark');delB.type='button';
  const esc=e=>{if(e.key==='Escape'){e.stopPropagation();close()}};
  const close=()=>{if(fresh){try{localStorage.setItem('kjtb_ask_details',ask.checked?'1':'0')}catch(e){}}ov.remove();document.removeEventListener('keydown',esc,true)};
  skipB.addEventListener('click',close);ov.addEventListener('click',e=>{if(e.target===ov)close()});document.addEventListener('keydown',esc,true);
  delB.addEventListener('click',async()=>{if(!confirm(TT('Remove the bookmark for %s?').replace('%s',label(item))))return;delB.disabled=true;try{const r=await send('delete',{id:item.id});records=r.records;selected.delete(item.id);openRows.delete(item.id);render();say(guest?'Bookmark removed.':'Bookmark removed. You can bring it back from Recently deleted for 30 days.');close()}catch(e){msg.textContent=e.message;delB.disabled=false}});
  saveB.addEventListener('click',async()=>{
   const c1=+fc.value||0;let v1=+fv.value||0,c2=+tc.value||0;const v2=+tv.value||0;
   if(c1<1||(fc.max&&c1>+fc.max)){msg.textContent=TT('Choose a valid passage.');fc.focus();return}
   if(fv.max&&v1>+fv.max){msg.textContent=TT('Choose a valid passage.');fv.focus();return}
   if(v2){if(!c2)c2=c1;if(!v1)v1=1;if(c2<c1||(c2===c1&&v2<=v1)||c2-c1>20||(tv.max&&v2>+tv.max)){msg.textContent=TT('The end of the passage must come after its start (at most 20 chapters).');tv.focus();return}}
   const tags=[...[...chosenP].filter(isPad),...keepT.filter(t=>!chosenP.has(t))];
   if(tags.length>12){msg.textContent=TT('Use at most 12 Study Pads.');return}
   const before=rangeEnd(item),same=c1===+item.chapter&&v1===+(item.verse||0)&&(v2?!!(before&&before[0]===c2&&before[1]===v2):!before)&&color===(item.color||'')&&area.value===(item.note||'')&&tags.join(',')===(item.tags||[]).join(',');
   if(same){close();return}
   saveB.disabled=true;
   try{
    const oldRef=padRef(item);
    const r=await send('edit',{id:item.id,chapter:String(c1),verse:String(v1),chapter_end:String(v2?c2:0),verse_end:String(v2||0),color,note:area.value,tags:tags.join(',')});
    records=r.records;const k=key({translation:item.translation,book:item.book,chapter:String(c1),verse:String(v1)}),now=records.find(x=>key(x)===k);
    if(now&&now.id!==item.id&&P()){if(guest&&P().renameRef)P().renameRef(oldRef,padRef(now));else if(P().reload)P().reload()}
    anchorId=now?now.id:null;render();syncNote();say('Bookmark saved.');close();
   }catch(e){msg.textContent=e.message;saveB.disabled=false}
  });
  btns.append(saveB,skipB);if(!fresh)btns.append(delB);dlg.append(msg,btns);ov.append(dlg);host.append(ov);
  setTimeout(()=>{if(opts.focus==='pads'){secP.scrollIntoView({block:'start'});const c=secP.querySelector('input,button');if(c)c.focus({preventScroll:true})}else area.focus({preventScroll:true})},30);
 }
 function askStickers(item,opts={}){
  if(!item)return;const root=panel.closest('.kjtb')||document.body;root.querySelector('.kjtb-dlg-overlay')?.remove();
  const mk=(t,c,x)=>{const n=document.createElement(t);if(c)n.className=c;if(x!=null)n.textContent=x;return n};
  const ov=mk('div','kjtb-dlg-overlay'),dlg=mk('div','kjtb-dlg');dlg.setAttribute('role','dialog');dlg.setAttribute('aria-modal','true');dlg.setAttribute('aria-label','Bookmark saved');
  dlg.append(mk('h3','kjtb-dlg__title',opts.title||'\u2606 Bookmark saved'),mk('p','kjtb-dlg__ref',label(item)));
  const nl=mk('label','kjtb-dlg__label','Note');const area=document.createElement('textarea');area.rows=3;area.maxLength=5000;area.value=item.note||'';area.placeholder='Write a private study note\u2026';area.id='kjtb-dlg-note';nl.htmlFor='kjtb-dlg-note';
  const tl=mk('p','kjtb-dlg__label',CHILD()?'Stickers':'Your tags (tap to choose)');const chips=mk('div','kjtb-dlg__chips'+(CHILD()?' kjtb-dlg__stickers':'')),chosen=new Set(CHILD()?plainTagsOf(item):(item.tags||[]));
  /* 4.9.10: all your tags, Study Pads included (with their colour) */
  const all=CHILD()?Object.keys(STICKERS):knownTags();
  function drawChips(){chips.replaceChildren();if(!all.length)chips.append(mk('span','kjtb-dlg__hint','No tags yet. Type some below.'));all.forEach(t=>{if(!CHILD()&&isPad(t)){const pb=padChip(t,chosen.has(t),()=>{if(chosen.has(t))chosen.delete(t);else chosen.add(t);drawChips()});pb.setAttribute('aria-pressed',chosen.has(t)?'true':'false');pb.title='Study Pad';chips.append(pb);return}const b=mk('button','kjtb-dlg__chip'+(chosen.has(t)?' on':''),CHILD()&&STICKERS[t]?STICKERS[t][0]:String(t).replace(/[-_]+/g,' ').replace(/^./,c=>c.toUpperCase()));if(CHILD()&&STICKERS[t]){b.title=STICKERS[t][1];b.setAttribute('aria-label',STICKERS[t][1])}b.type='button';b.setAttribute('aria-pressed',chosen.has(t)?'true':'false');b.addEventListener('click',()=>{if(chosen.has(t))chosen.delete(t);else chosen.add(t);drawChips()});chips.append(b)})}
  drawChips();
  /* the Study Pad(s) for this bookmark */
  /* 4.9.10: Study Pads are in "Your tags" (with their colour); here only a new one */
  const pchips=mk('div','kjtb-dlg__chips kjtb-dlg__pads'),newPadSlot=mk('div','');
  function drawPads(){pchips.replaceChildren();
   if(P()){const nb=mk('button','kjtb-dlg__chip kjtb-dlg__newpad','\uFF0B New Study Pad');nb.type='button';nb.addEventListener('click',()=>{nb.hidden=true;P().newPadForm(tag=>{nb.hidden=false;if(tag){chosen.add(tag);if(!all.includes(tag))all.push(tag)}drawChips();drawPads()},newPadSlot)});pchips.append(nb)}}
  drawPads();
  const newTags=document.createElement('input');newTags.type='text';newTags.placeholder='New tags, separated by commas';newTags.setAttribute('aria-label','New tags, separated by commas');newTags.className='kjtb-dlg__input';newTags.setAttribute('list','kjtb-tag-suggest');tagSuggest();
  const ask=document.createElement('input');ask.type='checkbox';ask.checked=shouldAsk();ask.id='kjtb-dlg-ask';const askl=mk('label','kjtb-dlg__ask');askl.htmlFor='kjtb-dlg-ask';askl.append(ask,' ',mk('span','','Ask for a note and tags every time I bookmark'));
  const msg=mk('p','kjtb-dlg__msg','');msg.setAttribute('role','status');
  const btns=mk('div','kjtb-dlg__btns'),saveB=mk('button','kjtb-btn-primary','Save'),skipB=mk('button','kjtb-dlg__skip','Skip');saveB.type='button';skipB.type='button';
  const close=()=>{try{localStorage.setItem('kjtb_ask_details',ask.checked?'1':'0')}catch(e){}ov.remove();document.removeEventListener('keydown',esc)};
  const esc=e=>{if(e.key==='Escape')close()};
  skipB.addEventListener('click',close);ov.addEventListener('click',e=>{if(e.target===ov)close()});document.addEventListener('keydown',esc);
  saveB.addEventListener('click',async()=>{saveB.disabled=true;try{
   const typed=newTags.value.split(/[,\s]+/).map(t=>t.replace(/^#/,'').trim()).filter(Boolean);typed.forEach(t=>chosen.add(t));
   if(area.value!==(item.note||'')){const r=await send('update_note',{id:item.id,note:area.value});records=r.records}
   const tags=CHILD()?[...padsOf(item),...chosen]:[...[...chosen].filter(isPad),...[...chosen].filter(t=>!isPad(t))].slice(0,12);if(tags.join(',')!==(item.tags||[]).join(',')){const r=await send('update_tags',{id:item.id,tags:tags.join(',')});records=r.records}
   anchorId=item.id;render();say('Bookmark saved with your note and tags.');close();
  }catch(e){msg.textContent=e.message;saveB.disabled=false}});
  btns.append(saveB,skipB);if(CHILD())dlg.append(nl,area,tl,chips,askl,msg,btns);else dlg.append(tl,chips,newTags,pchips,newPadSlot,nl,area,askl,msg,btns); /* 4.9.9: your tags first */ov.append(dlg);root.append(ov);
  setTimeout(()=>area.focus({preventScroll:true}),30);
 }
  window.KJTB_STUDY_API={records:()=>records.slice(),reload:()=>sendRaw('list').then(r=>{records=r.records||[];render();syncNote();return records.slice()}),tell:()=>tell('pads'),setRecords:x=>{records=x||[];render();syncNote();tell('restore')},stickers:STICKERS,child:CHILD,bookmark:bookmarkRange,askDetails,shouldAsk,label,key,guest,open,
  tags:(id,tags)=>send('update_tags',{id,tags:tags.join(',')}).then(r=>{records=r.records;render();return records.slice()}),
  /* 4.33.0: a bookmark's verses and Study Pads in one step (the verse bar) */
  edit:data=>send('edit',data).then(r=>{records=r.records;render();return records.slice()}),
  texts:ids=>send('texts',{ids:JSON.stringify(ids)}).then(r=>r.texts||{}),
  panel};
 filter.addEventListener('input',()=>{visibleCount=60;render()});
 tagFilter.addEventListener('change',()=>{visibleCount=60;render()});
 existingTag.addEventListener('change',()=>{if(existingTag.value)bulkTag.value=existingTag.value});
 panel.querySelector('#kjtb-select-all').addEventListener('click',()=>{records.filter(matching).forEach(x=>selected.add(x.id));render()});
 panel.querySelector('#kjtb-clear-selection').addEventListener('click',()=>{selected.clear();render()});
 panel.querySelector('#kjtb-delete-selected').addEventListener('click',async()=>{const ids=[...selected];if(!ids.length){say('Select bookmarks first.');return}if(!confirm(guest?`Delete ${ids.length} selected bookmark${ids.length===1?'':'s'} and their notes? This cannot be undone. Export your study first if needed.`:`Delete ${ids.length} selected bookmark${ids.length===1?'':'s'} and their notes? You can bring them back from Recently deleted for 30 days.`))return;try{const r=await send('bulk_delete',{ids:JSON.stringify(ids)});records=r.records;selected.clear();render();say(ids.length+' bookmarks deleted.')}catch(e){say(e.message)}});
 panel.querySelector('#kjtb-tag-selected').addEventListener('click',async()=>{const ids=[...selected],tag=panel.querySelector('#kjtb-bulk-tag').value.trim();if(!ids.length){say('Select bookmarks first.');return}if(!tag){say('Enter a tag first.');return}try{const r=await send('bulk_tag',{ids:JSON.stringify(ids),tag});records=r.records;render();say(TT('Added to the Study Pad')+' ('+ids.length+')')}catch(e){say(e.message)}});
 const exportButton=$('#kjtb-study-export'),format=document.createElement('select');
 format.setAttribute('aria-label','Study export format');
 [['json','KJT JSON (restore backup)'],['markdown','Markdown (readable notes)'],['csv','CSV (spreadsheet)'],...(guest?[]:[['andbible','AndBible backup (.abdb.zip)']])].forEach(([value,label])=>format.add(new Option(label,value)));
 exportButton.before(format);
 function downloadFile(content,type,name){const url=URL.createObjectURL(new Blob([content],{type}));const a=document.createElement('a');a.href=url;a.download=name;a.click();setTimeout(()=>URL.revokeObjectURL(url),5000)}
 /* 4.1.5: messages about downloads show next to the Download button (in Sign in & backup). */
 const sayB=s=>{const m=zone.querySelector('#kjtb-backup-message');if(m)m.textContent=s;else say(s)};
 exportButton.addEventListener('click',async()=>{
  if(format.value==='andbible'){
   if(!navigator.onLine){sayB('Connect to export an AndBible backup. Your local study remains available.');return}
   try{await KJTB_OFFLINE.flush()}catch(e){sayB('Sync your offline changes first: '+e.message);return}
    /* 4.19.0: asked for from this page with a fresh security key; the file comes back here and is saved. The page
       never changes (it used to open a WordPress admin page when the page's key was old). Only reads your study. */
    exportButton.disabled=true;sayB('Preparing AndBible backup…');
    try{
     try{await KJTB_OFFLINE.fresh()}catch(e){}
     const body=new URLSearchParams({action:'kjtb_export_andbible',nonce:KJTB_STUDY.nonce,clientUser:String(KJTB_OFFLINE_CONFIG.userId)});
     const r=await fetch(KJTB_STUDY.ajax,{method:'POST',credentials:'same-origin',body,cache:'no-store'});const ct=r.headers.get('content-type')||'';
     if(!r.ok||!/zip/i.test(ct)){let m='Could not export the AndBible backup. Your study was not changed.';try{const j=await r.json();if(j&&j.data&&j.data.message)m=j.data.message}catch(e){}throw Error(m)}
     /* 4.86.0: how many bookmarks went in, and how to bring them into AndBible */
     const nb=+(r.headers.get('X-KJT-Export')||0),np=+(r.headers.get('X-KJT-Export-Pads')||0);
     if(r.headers.get('X-KJT-Export')!==null&&!nb){throw Error(TT('There are no bookmarks in your study to export yet.'))}
     const blob=await r.blob();const url=URL.createObjectURL(blob);const a=document.createElement('a');a.href=url;a.download='my-study-andbible.abdb.zip';document.body.append(a);a.click();a.remove();setTimeout(()=>URL.revokeObjectURL(url),10000);
     sayB(TT('Your AndBible file is ready')+': '+nb+' '+TT('bookmarks')+(np?', '+np+' '+TT('Study Pads'):'')+'. '+TT('To bring them into AndBible, open the file with AndBible (from your Downloads, or share it to AndBible). They are added to what AndBible already has; nothing there is replaced.'));
     /* 4.87.0: in the phone app, the file goes straight into AndBible */
     if(window.KJTNative&&KJTNative.andbible){const m=zone.querySelector('#kjtb-backup-message')||exportButton.parentNode;const ob=document.createElement('button');ob.type='button';ob.className='kjtb-button kjtb-andbible-open';ob.textContent=TT('Open in AndBible');ob.style.marginTop='.5em';ob.style.display='block';
      zone.querySelectorAll('.kjtb-andbible-open').forEach(x=>x.remove());
      ob.addEventListener('click',()=>{const fr=new FileReader();fr.onload=()=>{const t=String(fr.result);KJTNative.andbible(t.slice(t.indexOf(',')+1),'my-study-andbible.abdb.zip')};fr.readAsDataURL(blob)});
      (m.after?m.after(ob):m.append(ob))}
    }catch(e){sayB(TT(e.message))}finally{exportButton.disabled=false}
    return;
  }
  if(format.value==='json'){
   const data={format:'KJT Bible Study',version:1,exported:new Date().toISOString(),records,position:last,studypads:window.KJTB_PADS?window.KJTB_PADS.all():[]};
   /* 4.1.5: the backup also keeps My Reading Journey */
   if(window.KJTB_JOURNEY){const rj=window.KJTB_JOURNEY.get();if(rj)data.reading=rj}
   downloadFile(JSON.stringify(data,null,2),'application/json','my-kjt-bible-study.json');sayB(data.reading?'Your backup (bookmarks, notes and reading journey) was downloaded.':'Your restorable JSON backup was downloaded.');return;
  }
  exportButton.disabled=true;sayB('Preparing verse text and notes…');
  const texts={};for(let i=0;i<records.length;i+=25){try{Object.assign(texts,(await send('texts',{ids:JSON.stringify(records.slice(i,i+25).map(x=>x.id))})).texts||{})}catch(e){}}
  const sorted=records.slice().sort((a,b)=>(a.book||'').localeCompare(b.book||'')||(+a.chapter)-(+b.chapter)||(+a.verse)-(+b.verse));
  const ref=x=>{const e=rangeEnd(x);return `${x.book} ${x.chapter}${+x.verse?(window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':'))+x.verse:''}`+(e?(e[0]===+x.chapter?'-'+e[1]:'-'+e[0]+(window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':'))+e[1]):'')};
  if(format.value==='csv'){
   const esc=x=>'"'+String(x??'').replace(/"/g,'""')+'"';
   const rows=[['Reference','Translation','Verse text','Private note','Study Pads','Source'],...sorted.map(x=>[ref(x),x.translation,texts[x.id]||'',x.note||'',(x.tags||[]).map(t=>window.KJTB_PADS&&KJTB_PADS.isPad&&KJTB_PADS.isPad(t)?KJTB_PADS.nameOf(t):t).join('; '),x.source||'KJT'])];
   downloadFile('\uFEFF'+rows.map(row=>row.map(esc).join(',')).join('\r\n'),'text/csv;charset=utf-8','my-kjt-bible-study.csv');
  }else{
   const lines=['# My Bible study','','Exported '+new Date().toLocaleString(),''];
   sorted.forEach(x=>{lines.push('## '+ref(x)+' · '+(KJTB.versions[x.translation]?.[1]||x.translation),'');if(texts[x.id])lines.push('> '+texts[x.id].replace(/\n/g,'\n> '),'');if(x.note)lines.push(x.note,'');if((x.tags||[]).length)lines.push(TT('Study Pads')+': '+x.tags.map(t=>window.KJTB_PADS&&KJTB_PADS.isPad&&KJTB_PADS.isPad(t)?KJTB_PADS.nameOf(t):String(t).replace(/[-_]+/g,' ').replace(/^./,c=>c.toUpperCase())).join(', '),'');lines.push('---','')});
   downloadFile(lines.join('\n'),'text/markdown;charset=utf-8','my-kjt-bible-study.md');
  }
  exportButton.disabled=false;sayB('Your study file was downloaded.');
 });
 $('#kjtb-study-save').addEventListener('click',()=>save(false));$('#kjtb-study-save-note').addEventListener('click',()=>save(true));
 resume.addEventListener('click',()=>open(last));
 function changed(){syncNote();clearTimeout(savingTimer);savingTimer=setTimeout(async()=>{const x=current();if(!x.translation||!x.book||!x.chapter)return;try{const r=await send('position',x);last=r.position;resume.hidden=false}catch(e){say(e.message)}},850)}
 [book,chapter,verse,translation].forEach(el=>el.addEventListener('change',changed));
 let scrolled=false,scrollTimer=0,lastScrollKey='';
 const reader=$('#kjtb-reader');
 function rememberVisibleVerse(){
  if(!scrolled||!reader||!chapter.value)return;
  const rows=[...reader.querySelectorAll('p[id^="v"]')];if(!rows.length)return;
  const rect=reader.getBoundingClientRect();if(rect.bottom<0||rect.top>innerHeight)return;
  const top=Math.max(120,rect.top+20);
  let found=rows[0];for(const row of rows){if(row.getBoundingClientRect().top<=top)found=row;else break}
  const x={translation:translation.value,book:book.value,chapter:chapter.value,verse:found.id.slice(1)};
  if(key(x)===lastScrollKey)return;lastScrollKey=key(x);
  send('position',x).then(r=>{last=r.position;resume.hidden=false}).catch(()=>{});
 }
 function onScroll(){scrolled=true;clearTimeout(scrollTimer);scrollTimer=setTimeout(rememberVisibleVerse,1800)}
 window.addEventListener('scroll',onScroll,{passive:true});reader?.addEventListener('scroll',onScroll,{passive:true});
 /* 3.7.0 · guests: import a KJT JSON file into this device's study. */
 const guestImport=zone.querySelector('.kjtb-guest-import form');
 if(guestImport){
  const file=guestImport.querySelector('input[type="file"]'),status=guestImport.querySelector('.kjtb-json-preview');
  guestImport.addEventListener('submit',async e=>{e.preventDefault();if(!file.files.length)return;
   try{
    const data=JSON.parse(await file.files[0].text()),items=Array.isArray(data.records)?data.records:[];
    if(data.format!=='KJT Bible Study'||(!items.length&&!data.reading))throw Error('This is not a KJT study file, or it is empty.');
    let added=0,skipped=0;
    for(const x of items){
     if(!x||!KJTB.versions[x.translation]||!x.book||!(+x.chapter)){skipped++;continue}
     const existing=records.find(r=>key(r)===key(x));
     const r=await send('save',{translation:x.translation,book:x.book,chapter:String(x.chapter),verse:String(x.verse||0),note:(x.note||existing?.note||''),...(x.verse_end?{verse_end:String(x.verse_end)}:{}),...(x.color?{color:x.color}:{})});
     records=r.records;const saved=records.find(y=>key(y)===key(x));
     const tags=[...new Set([...(saved?.tags||[]),...(Array.isArray(x.tags)?x.tags:[])])];
     if(saved&&tags.length){records=(await send('update_tags',{id:saved.id,tags:tags.join(',')})).records}
     added++;status.textContent=`Importing… ${added} of ${items.length}`;
    }
    render();if(Array.isArray(data.studypads)&&data.studypads.length&&window.KJTB_PADS)window.KJTB_PADS.importPads(data.studypads);status.textContent=`${added} passages imported to this device${skipped?`, ${skipped} skipped`:''}.`;
    /* 4.1.5: a backup with My Reading Journey merges it in (nothing read is lost) */
    if(data.reading&&window.KJTB_JOURNEY&&window.KJTB_JOURNEY.add(data.reading)){const r=document.createElement('span');r.textContent=' ';const t=document.createElement('span');t.textContent='Reading journey restored.';status.append(r,t)}
   }catch(err){status.textContent=err.message}
  });
 }
 /* 3.7.0 · after signing in: offer to move notes that were saved on this device. */
 if(!guest&&window.KJTB_OFFLINE?.guestRecords){
  KJTB_OFFLINE.guestRecords().then(items=>{
   if(!items.length)return;
   const box=document.createElement('div');box.className='kjtb-guest-move';
   const text=document.createElement('p');text.textContent=`You have ${items.length} bookmark${items.length===1?'':'s'} saved on this device from before you signed in.`;
   const move=document.createElement('button');move.type='button';move.textContent='Move them into my account';
   const keep=document.createElement('button');keep.type='button';keep.textContent='Not now';
   const note=document.createElement('span');note.setAttribute('role','status');
   keep.addEventListener('click',()=>box.remove());
   move.addEventListener('click',async()=>{move.disabled=true;keep.disabled=true;
    try{const n=await KJTB_OFFLINE.moveGuestStudy((d,t)=>{note.textContent=` Moving ${d} of ${t}…`});const r=await send('list');records=r.records||[];render();box.replaceChildren(Object.assign(document.createElement('p'),{textContent:`\u2713 ${n} bookmark${n===1?'':'s'} moved into your account.`}))}
    catch(e){note.textContent=' '+e.message+' Nothing was lost; you can try again.';move.disabled=false;keep.disabled=false}});
   box.append(text,move,keep,note);panel.querySelector('#kjtb-study-save')?.closest('.kjtb-study-actions')?.before(box);panel.open=true;
  });
 }
 send('list').then(r=>{records=r.records||[];last=r.position||{};resume.hidden=!last.book;render();syncNote()}).catch(e=>say(e.message));
});
