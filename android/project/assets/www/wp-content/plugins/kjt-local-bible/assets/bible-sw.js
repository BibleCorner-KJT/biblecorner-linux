/* 3.7.0: shell cache renewed; DATA keeps its 3.6.0 name so earlier offline downloads are kept. */
const SHELL='kjtb-shell-4.34.0',DATA='kjtb-public-verses-3.6.0',AUDIO='kjtb-audio-1';
const page=new URL('./',self.location.href).href;
self.addEventListener('install',event=>event.waitUntil((async()=>{
 const cache=await caches.open(SHELL);
 const first=await Promise.allSettled((self.KJTB_APP_ASSETS||[]).map(x=>cache.add(x)));
 const response=await cache.match(page);
 if(response){
  const html=await response.text(),urls=new Set();
  for(const m of html.matchAll(/(?:src|href)=["']([^"']+\.(?:css|js)(?:\?[^"']*)?)["']/gi)){
   try{const u=new URL(m[1],page);if(u.origin===self.location.origin)urls.add(u.href)}catch(e){}
  }
  await Promise.allSettled([...urls].slice(0,35).map(url=>cache.add(url)));
 }
 self.skipWaiting();
})()));
self.addEventListener('activate',event=>event.waitUntil((async()=>{
 for(const key of await caches.keys())if(key.startsWith('kjtb-')&&![SHELL,DATA,AUDIO].includes(key))await caches.delete(key);
 await self.clients.claim();
})()));
async function offlineSearch(request,cache){
 const u=new URL(request.url),q=(u.searchParams.get('q')||'').trim().toLocaleLowerCase(),tr=u.searchParams.get('tr');
 if(!q||!tr)return null;
 /* 4.28.0: all the words in any order; accents and vowel marks don't matter */
 const N=x=>String(x||'').toLocaleLowerCase().normalize('NFD').replace(/[\u0300-\u036f\u0591-\u05C7\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]/g,'').replace(/[ٱأإآ]/g,'ا').replace(/ς/g,'σ').replace(/<[^>]*>/g,'');
 const ws=N(q).split(/\s+/).filter(Boolean);
 const rows=[];
 for(const key of await cache.keys()){
  const x=new URL(key.url);
  if(x.searchParams.get('op')!=='offline_book'||x.searchParams.get('tr')!==tr)continue;
  const answer=await cache.match(key),data=(await answer.json()).data||[];
  for(const v of data){const t=N(v.text);if(ws.every(w=>t.includes(w)))rows.push({...v,book_code:x.searchParams.get('book'),all:1});if(rows.length>=100)break}
  if(rows.length>=100)break;
 }
 return new Response(JSON.stringify({success:true,data:{reference:false,rows}}),{headers:{'Content-Type':'application/json'}});
}
/* Answer chapter lists and chapters from a downloaded book pack (one copy per book). */
async function fromBookPack(request,cache){
 const u=new URL(request.url),op=u.searchParams.get('op'),tr=u.searchParams.get('tr'),book=u.searchParams.get('book');
 if(!tr||!book||!['chapter','chapters'].includes(op))return null;
 const key=new URL(u.origin+u.pathname);key.search=new URLSearchParams({action:'kjtb_data',op:'offline_book',tr,book});
 const hit=await cache.match(key.href);if(!hit)return null;
 const rows=(await hit.json()).data||[];let data;
 if(op==='chapters')data=[...new Set(rows.map(v=>+v.chapter))].sort((a,b)=>a-b);
 else{const c=+(u.searchParams.get('chapter')||1);data=rows.filter(v=>+v.chapter===c).map(v=>({verse:v.verse,text:v.text,book:v.book}))}
 return new Response(JSON.stringify({success:true,data}),{headers:{'Content-Type':'application/json'}});
}
/* Network first, but don't hang on a very slow connection when an offline copy exists. */
function withTimeout(promise,ms){return new Promise((resolve,reject)=>{const t=setTimeout(()=>reject(Error('slow')),ms);promise.then(v=>{clearTimeout(t);resolve(v)},e=>{clearTimeout(t);reject(e)})})}
self.addEventListener('fetch',event=>{
 const request=event.request,u=new URL(request.url);
 if(request.method!=='GET'||u.origin!==self.location.origin)return;
 /* 4.34.0: recordings saved for listening without internet ("Listen without internet", by book).
    Only books you chose are kept; anything else still streams. Players ask for parts of the file (Range). */
 if(/\/kjt-audio\/.+\.mp3$/i.test(u.pathname)){
  event.respondWith((async()=>{const cache=await caches.open(AUDIO),hit=await cache.match(request,{ignoreSearch:true});
   if(!hit)return fetch(request);
   const blob=await hit.blob(),total=blob.size,range=request.headers.get('Range'),type=hit.headers.get('Content-Type')||'audio/mpeg';
   const m=range&&/bytes=(\d*)-(\d*)/.exec(range);
   if(!m)return new Response(blob,{status:200,headers:{'Content-Type':type,'Content-Length':String(total),'Accept-Ranges':'bytes'}});
   let a=m[1]===''?Math.max(0,total-(+m[2]||0)):+m[1],b=m[1]!==''&&m[2]!==''?Math.min(+m[2],total-1):total-1;
   if(a>=total)return new Response(null,{status:416,headers:{'Content-Range':'bytes */'+total}});
   return new Response(blob.slice(a,b+1),{status:206,headers:{'Content-Type':type,'Content-Length':String(b-a+1),'Content-Range':`bytes ${a}-${b}/${total}`,'Accept-Ranges':'bytes'}});
  })());return;
 }
 if(u.searchParams.get('action')==='kjtb_audio'&&u.pathname.endsWith('/admin-ajax.php')){
  event.respondWith((async()=>{const cache=await caches.open(AUDIO),saved=await cache.match(request);
   try{const response=saved?await withTimeout(fetch(request),8000):await fetch(request);
    if(response.ok&&saved)await cache.put(request,response.clone());return response}
   catch(e){if(saved)return saved;throw e}
  })());return;
 }
 const bibleData=u.searchParams.get('action')==='kjtb_data' && u.pathname.endsWith('/admin-ajax.php');
 if(bibleData){
  event.respondWith((async()=>{
   const cache=await caches.open(DATA);
   const op=u.searchParams.get('op'),network=fetch(request);
   try{
    const readOp=['chapter','chapters','books','fathers','lib_index','lib_work','words','places'].includes(op);
    const saved=readOp?((await cache.match(request))||(await fromBookPack(request,cache))):null;
    const response=saved?await withTimeout(network,8000):await network;
    if(!response.ok&&saved)return saved;
    if(response.ok&&!['search','offline_manifest'].includes(op))await cache.put(request,response.clone());return response}
   catch(e){const hit=(await cache.match(request))||(await fromBookPack(request,cache));if(hit)return hit;
    if(u.searchParams.get('op')==='search'){const search=await offlineSearch(request,cache);if(search)return search}
    return new Response(JSON.stringify({success:false,data:{message:'Save this Bible on your device while online to read it without internet.'}}),{status:503,headers:{'Content-Type':'application/json'}});
   }
  })());return;
 }
 /* 4.40.0: the app's Good Fun page (the family's Bible games): kept on this device so the games play without internet */
 if(request.mode==='navigate'&&/^\/fun-and-games\/?$/.test(u.pathname)){
  event.respondWith((async()=>{const cache=await caches.open(SHELL),target=u.origin+'/fun-and-games/';
   try{const response=await withTimeout(fetch(request),12000);if(response.ok)await cache.put(target,response.clone());return response}
   catch(e){const hit=await cache.match(target);if(hit)return hit;
    return new Response('<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><p style="font:1rem system-ui,sans-serif;padding:2rem;text-align:center;color:#3e093f">Open Good Fun once while connected to the internet: the games are then kept on this device and play without internet.</p>',{status:503,headers:{'Content-Type':'text/html; charset=utf-8'}})}
  })());return;
 }
 if(request.mode==='navigate' && (self.KJTB_APP_ANYPAGE || [new URL(page).pathname,'/'].includes(u.pathname))){
  event.respondWith((async()=>{const cache=await caches.open(SHELL);
   const target=u.origin+u.pathname;
   /* 4.0.1: the offline copy of the page is only for when the network fails; signed-in pages are not stored */
   /* 4.34.0: signed in, a private copy is kept too (only on this device, only used without internet),
      so the app opens with your study when offline; it is removed as soon as a page arrives signed out. */
   const priv=target+(target.includes('?')?'&':'?')+'kjtb_private=1';
   const keep=[new URL(page).pathname,'/'].includes(u.pathname);
   try{const response=await fetch(request);
    const signed=response.headers.get('X-KJTB-Signed');
    if(response.ok&&signed==='0')for(const k of await cache.keys())if(k.url.includes('kjtb_private=1'))await cache.delete(k);
    if(response.ok&&keep){if(signed==='1')await cache.put(priv,response.clone());
     else if(!/no-store/i.test(response.headers.get('Cache-Control')||''))await cache.put(target,response.clone())}
    return response}
   catch(e){const home=page+'?kjtb_private=1';return (await cache.match(priv))||(await cache.match(target))||(await cache.match(home))||(await cache.match(page))||new Response('Open this page once while online to prepare it for offline use.',{status:503,headers:{'Content-Type':'text/plain'}})}
  })());return;
 }
 /* 4.4.1: files whose address carries a version (?ver=) never change, so the saved copy is used;
    any other file (a picture replaced under the same name, a cache's combined style file) is
    fetched fresh and the saved copy is only used when there is no connection. */
 /* 4.36.0: the Bible Dictionary works without internet: its files are kept (one copy per language, the newest) */
 if(/\/data\/dictionary\/[a-z]{2}(?:-index)?\.json$/.test(u.pathname)){
  event.respondWith((async()=>{const cache=await caches.open(SHELL),hit=await cache.match(request);if(hit)return hit;
   try{const response=await fetch(request);if(response.ok){for(const k of await cache.keys())if(new URL(k.url).pathname===u.pathname)await cache.delete(k);await cache.put(request,response.clone())}return response}
   catch(e){const old=await cache.match(request,{ignoreSearch:true});if(old)return old;throw e}
  })());return;
 }
 if(/\.(?:css|js|png|webp|jpe?g|svg|woff2?)(?:$|\?)/i.test(u.pathname+u.search)||/\/kids-games\/.+\.(?:json|txt)$/i.test(u.pathname)){
  event.respondWith((async()=>{const cache=await caches.open(SHELL);
   if(u.searchParams.has('ver')){const hit=await cache.match(request);if(hit)return hit;
    const response=await fetch(request);if(response.ok)await cache.put(request,response.clone());return response}
   try{const response=await withTimeout(fetch(request),6000);if(response.ok)await cache.put(request,response.clone());return response}
   catch(e){const hit=await cache.match(request);if(hit)return hit;return fetch(request)}
  })());
 }
});
