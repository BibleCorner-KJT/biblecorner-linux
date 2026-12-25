/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* 3.7.0: shell cache renewed; DATA keeps its 3.6.0 name so earlier offline downloads are kept. */
const SHELL='kjtb-shell-4.151.0',DATA='kjtb-public-verses-3.6.0',AUDIO='kjtb-audio-1';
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
/* 4.146.0: the smarter search without the internet, the same as on the site and in the apps 4.33 (smartsearch.py, Search.java):
   every form of a word, spelling mistakes forgiven ("Showing results for"), modern English finds the King James words,
   the verses with most of the words when none has them all, best first. Made from the books downloaded on this device. */
const SS={};
SS.norm=x=>String(x||'').toLowerCase().normalize('NFD').replace(/(?![ऀ-෿])\p{Mn}|ـ/gu,'').replace(/[ٱأإآ]/g,'ا').replace(/ى/g,'ي').replace(/ة/g,'ه').replace(/ς/g,'σ').replace(/ё/g,'е').replace(/ſ/g,'s').replace(/’/g,"'").replace(/æ/g,'ae').replace(/œ/g,'oe');
SS.ELIDE=/^(?:qu|[ldjnsctm])'(?=[\p{L}\p{N}]{2})/u;
SS.words=t=>(SS.norm(String(t||'').replace(/<[^>]+>/g,' ')).match(/[\p{L}\p{N}][\p{L}\p{N}ऀ-ॣ०-ॿ']*/gu)||[]).map(w=>w.replace(/'+$/,'').replace(SS.ELIDE,'')).filter(Boolean);
SS.cjk=s=>/[㐀-鿿぀-ヿ가-힯]/.test(s);
SS.AR=/^(?:[وفبلك]{0,2}ال(?=..)|[وفبلك]{1,2}(?=...))/u;
SS.bare=w=>/^[؀-ۿ]/.test(w)?w.replace(SS.AR,''):w;
SS.IRR={saith:'sa',said:'sa',spake:'spak',spoke:'spok',gave:'gav',given:'giv',went:'went',came:'cam',children:'child',men:'men',women:'wom',brethren:'breth',feet:'feet',hath:'ha',doth:'do',dost:'do'};
SS.SUF=['fulness','fulnes','ness','ings','ing','eth','est','edst','ied','ies','ed','es','ly','s','e','y'];
SS.len=w=>[...w].length;
SS.stem=(w,en)=>{if(SS.len(w)<=3)return w;
 if(en&&/^[a-z']+$/.test(w)){if(SS.IRR[w])return SS.IRR[w];w=w.replace(/'s$/,'');let cut='';for(const f of SS.SUF)if(w.length-f.length>=3&&w.endsWith(f)){w=w.slice(0,-f.length);cut=f;break}if(['ings','ing','eth','est','edst','ed'].includes(cut)&&w.length>=4&&/([bdgklmnprt])\1$/.test(w))w=w.slice(0,-1);return w}
 if(/^[؀-ۿ]/.test(w)){w=SS.bare(w);if(SS.len(w)<=3)return w}
 const c=[...w];return c.slice(0,c.length-(c.length>=7?2:1)).join('')};
SS.lev=(a,b,cap)=>{a=[...a];b=[...b];if(Math.abs(a.length-b.length)>cap)return cap+1;let p2=null,p=[...Array(b.length+1).keys()];
 for(let i=1;i<=a.length;i++){const c=[i];let best=i;for(let j=1;j<=b.length;j++){c[j]=Math.min(p[j]+1,c[j-1]+1,p[j-1]+(a[i-1]!==b[j-1]?1:0));if(i>1&&j>1&&a[i-1]===b[j-2]&&a[i-2]===b[j-1])c[j]=Math.min(c[j],p2[j-2]+1);best=Math.min(best,c[j])}if(best>cap)return cap+1;p2=p;p=c}
 return p[b.length]};
SS.known=async()=>{if(SS.K)return SS.K;let j={};
 try{const base=((self.KJTB_APP_ASSETS||[]).find(x=>/assets\/bible\.css/.test(x))||'').replace(/assets\/bible\.css.*$/,'data/search-words.json');if(base){const r=(await caches.match(base))||(await fetch(base));if(r&&r.ok)j=await r.json()}}catch(e){}
 const syn={};for(const g of j.groups||[]){const ws=g.split(' ');for(const w of ws){syn[w]=syn[w]||new Set();for(const x of ws)if(x!==w)syn[w].add(x)}}
 return SS.K={archaic:j.archaic||{},syn,stop:new Set(String(j.stop||'').split(' '))}};
SS.ORDER='GEN EXO LEV NUM DEU JOS JDG RUT 1SA 2SA 1KI 2KI 1CH 2CH EZR NEH EST ESG TOB JDT 1MA 2MA 3MA 4MA 1ES 2ES PRA MAN JOB PSA PS2 PRO ECC SNG SOL WIS SIR ISA JER LAM BAR LJE EZK EZE DAN SUS BEL S3Y DAG HOS JOL JOE AMO OBA JON MIC NAM NAH HAB ZEP HAG ZEC MAL MAT MRK MAR LUK JHN JOH ACT ROM 1CO 2CO GAL EPH PHP PHI COL 1TH 2TH 1TI 2TI TIT PHM HEB JAS JAM 1PE 2PE 1JN 1JO 2JN 2JO 3JN 3JO JUD REV PRM'.split(' ');
SS.memo={};
SS.index=async(tr,cache)=>{
 const keys=(await cache.keys()).filter(k=>{const x=new URL(k.url);return x.searchParams.get('op')==='offline_book'&&x.searchParams.get('tr')===tr});
 const sig=keys.length;if(SS.memo[tr]&&SS.memo[tr].sig===sig)return SS.memo[tr];
 const books=[];
 for(const key of keys){const x=new URL(key.url);try{const d=(await (await cache.match(key)).json()).data||[];books.push([x.searchParams.get('book'),d])}catch(e){}}
 const ord=c=>{const i=SS.ORDER.indexOf(String(c).toUpperCase());return i<0?999:i};books.sort((a,b)=>ord(a[0])-ord(b[0]));
 const en=/^eng/i.test(tr),V=[],toks=[],post=new Map();
 for(const [code,d] of books)for(const v of d){const ws=SS.words(v.text),i=V.length;V.push({...v,book_code:code});toks.push(ws);for(const w of new Set(ws)){let p=post.get(w);if(!p)post.set(w,p=[]);p.push(i)}}
 const vocab=[...post.keys()].sort(),kmap=new Map(),stems=new Map();
 for(const w of vocab){const k=SS.bare(w);if(!kmap.has(k))kmap.set(k,[]);kmap.get(k).push(w);const st=SS.stem(w,en);if(!stems.has(st))stems.set(st,[]);stems.get(st).push(w)}
 return SS.memo[tr]={sig,en,V,toks,post,keys:[...kmap.keys()].sort(),kmap,stems}};
SS.begins=(X,s,near=99)=>{const K=X.keys;let lo=0,hi=K.length;while(lo<hi){const m=(lo+hi)>>1;if(K[m]<s)lo=m+1;else hi=m}const out=[],n=SS.len(s);
 for(let i=lo;i<K.length&&K[i].startsWith(s);i++)if(SS.len(K[i])-n<=near)out.push(...X.kmap.get(K[i]));return out};
SS.forms=(X,w)=>{const st=SS.stem(w,X.en),out=new Set();
 if(X.en){if(st.length>=3)for(const x of SS.begins(X,st))if(x.length-st.length<=4&&(st.length>=4||SS.stem(x,true)===st))out.add(x)}
 else if(SS.len(SS.bare(w))<=4)SS.begins(X,SS.bare(w),1).forEach(x=>out.add(x));
 else SS.begins(X,st,5).forEach(x=>out.add(x));
 if(X.post.has(w))out.add(w);return out};
SS.nearest=(X,w)=>{const st=SS.stem(w,X.en),n=SS.len(st);if(n<3)return null;const cap=n<=4?1:2,c=[...st];let best=null,bk=null;
 for(const [s2,ws] of X.stems){const c2=[...s2];if(Math.abs(c2.length-n)>cap||c2.length<3)continue;if(c2[0]!==c[0]&&(n<=4||c2[1]!==c[1]))continue;
  const d=SS.lev(st,s2,cap);if(d>cap)continue;
  for(const x of ws){const f=X.post.get(x).length;if(!bk||d<bk[0]||d===bk[0]&&(f>bk[1]||f===bk[1]&&x<bk[2])){bk=[d,f,x];best=x}}}
 return best?[best,bk[0]]:null};
SS.modern=(K,w)=>{const n=w.length,cap=n<=4?1:2;let best=null;if(n<4)return null;
 for(const k of new Set([...Object.keys(K.archaic),...Object.keys(K.syn)])){if(!k||k[0]!==w[0]||Math.abs(k.length-n)>cap)continue;const d=SS.lev(w,k,cap);if(d<=cap&&(!best||d<best[1]||d===best[1]&&k<best[0]))best=[k,d]}
 return best};
SS.search=(X,K,q,limit)=>{const out={rows:[],every:[],total:0,full:0,fixed:[],marks:new Set()};q=String(q||'').trim().replace(/\s+/g,' ');if(!q)return out;
 if(SS.cjk(q)){const nq=SS.norm(q).replace(/ /g,'');X.plain=X.plain||X.V.map(v=>SS.norm(String(v.text).replace(/<[^>]+>/g,'')).replace(/ /g,''));
  X.plain.forEach((t,i)=>{if(t.includes(nq)){out.total++;if(out.rows.length<limit){out.rows.push(i);out.every.push(true)}}});out.full=out.total;out.marks.add(nq);return out}
 const typed=SS.words(q);let keep=typed.length>1?typed.filter(w=>!K.stop.has(w)):typed;if(!keep.length)keep=typed;keep=[...new Set(keep)].slice(0,8);
 const arch=w=>X.en?(K.archaic[w]||[]).filter(a=>X.post.has(a)):[];
 const terms=[];
 for(const w of keep){let fs=SS.forms(X,w);arch(w).forEach(a=>fs.add(a));const alts=new Set();if(X.en&&K.syn[w])for(const s2 of K.syn[w])SS.forms(X,s2).forEach(x=>alts.add(x));let used=w;
  if(!fs.size&&!alts.size){const nr=SS.nearest(X,w);let fix=nr?nr[0]:null;if(X.en){const mo=SS.modern(K,w);if(mo&&(!nr||mo[1]<=nr[1]))fix=mo[0]}
   if(fix){out.fixed.push([w,fix]);used=fix;fs=SS.forms(X,fix);arch(fix).forEach(a=>fs.add(a));if(X.en&&K.syn[fix])for(const s2 of K.syn[fix])SS.forms(X,s2).forEach(x=>alts.add(x))}}
  fs.forEach(x=>alts.delete(x));if(!fs.size&&!alts.size)continue;
  terms.push({w,fs,alts,same:new Set([used,...(X.en?K.archaic[w]||[]:[])])})}
 const n=terms.length;if(!n)return out;
 const sets=terms.map(t=>{const s=new Set();for(const f of [...t.fs,...t.alts])for(const i of X.post.get(f)||[])s.add(i);return s});
 const every=[...sets[0]].filter(i=>sets.every(s=>s.has(i)));const cand=new Set(every);
 if(n>1&&every.length<20){const cnt=new Map();for(const s of sets)for(const i of s)cnt.set(i,(cnt.get(i)||0)+1);const need=n>2?Math.max(2,Math.ceil(n/2)):1;for(const [i,c] of cnt)if(c>=need)cand.add(i)}
 const tw=new Map(terms.map(t=>[t.w,t]));
 const phrase=typed.map(w=>{const t=tw.get(w);return t?new Set([...t.fs,w]):new Set([w,...(X.en?K.archaic[w]||[]:[])])});
 const scored=[];
 for(const i of cand){const ws=X.toks[i];let hit=0,exact=0,so=0;const pos=[];
  terms.forEach((t,k)=>{let found=false,alt=false,first=-1;ws.forEach((x,j)=>{if(t.fs.has(x)){found=true;if(x===t.w||t.same.has(x))exact++;if(first<0)first=j}else if(t.alts.has(x))alt=true});if(found){hit++;pos.push(first)}else if(alt){hit++;so++}});
  if(!hit)continue;const all=hit===n;let sc=hit*10+exact*3-so*4+(all?50:0);const L=phrase.length;
  if(L>1){for(let j=0;j+L<=ws.length;j++){let ok=true;for(let k=0;k<L&&ok;k++)ok=phrase[k].has(ws[j+k]);if(ok){sc+=100;break}}}else if(L===1&&ws.includes(typed[0]))sc+=6;
  if(pos.length>1){if(pos.every((p,k)=>!k||p>=pos[k-1]))sc+=5;sc+=Math.max(0,8-(Math.max(...pos)-Math.min(...pos)))}
  sc-=Math.min(5,Math.floor(ws.length/40));scored.push([sc,i,all])}
 scored.sort((a,b)=>b[0]-a[0]||a[1]-b[1]);out.total=scored.length;out.full=scored.filter(s=>s[2]).length;
 for(const s of scored.slice(0,limit)){out.rows.push(s[1]);out.every.push(s[2])}
 for(const t of terms){t.fs.forEach(x=>out.marks.add(x));t.alts.forEach(x=>out.marks.add(x))}
 return out};
SS.mark=(text,marks)=>{const plain=String(text||'').replace(/<[^>]+>/g,''),E=s=>s.replace(/[&<>"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));let h='',at=0;
 if(SS.cjk(plain)){const sp=[];for(const w of marks){if(!w)continue;let i=plain.indexOf(w);while(i>=0){sp.push([i,i+w.length]);i=plain.indexOf(w,i+w.length)}}sp.sort((a,b)=>a[0]-b[0]);for(const [a,b] of sp)if(a>=at){h+=E(plain.slice(at,a))+'<mark>'+E(plain.slice(a,b))+'</mark>';at=b}return h+E(plain.slice(at))}
 for(const m of plain.matchAll(/[\p{L}\p{N}][\p{L}\p{N}\p{M}ـ'’]*/gu)){let raw=m[0].replace(/['’]+$/,''),w=SS.norm(raw),a=m.index;const e=SS.ELIDE.exec(w);if(e){w=w.slice(e[0].length);a+=e[0].length}
  if(marks.has(w)){h+=E(plain.slice(at,a))+'<mark>'+E(plain.slice(a,m.index+raw.length))+'</mark>';at=m.index+raw.length}}
 return h+E(plain.slice(at))};
async function offlineSearch(request,cache){
 const u=new URL(request.url),q=(u.searchParams.get('q')||'').trim(),tr=u.searchParams.get('tr'),page=Math.max(0,parseInt(u.searchParams.get('page')||'0',10)||0),per=u.searchParams.get('live')?8:50;
 if(!q||!tr)return null;
 const X=await SS.index(tr,cache);if(!X.V.length)return null;
 const r=SS.search(X,await SS.known(),q,(page+1)*per);
 const rows=r.rows.slice(page*per).map((i,k)=>{const v=X.V[i];return {book:v.book,book_code:v.book_code,chapter:+v.chapter,verse:+v.verse,text:SS.mark(v.text,r.marks),all:r.every[page*per+k]?1:0}});
 return new Response(JSON.stringify({success:true,data:{reference:false,rows,total:r.total,full:r.full,fixed:r.fixed,page,more:(page+1)*per<r.total}}),{headers:{'Content-Type':'application/json'}});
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
    /* 4.108.0: the Bible's books, chapters and text never change: a copy on this device is used at once (and
       quietly renewed); before, the website was asked first every time, and the reader waited for it */
    if(saved&&['chapter','chapters','books'].includes(op)){event.waitUntil(network.then(r=>{if(r.ok)return cache.put(request,r.clone())}).catch(()=>{}));return saved}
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
 /* 4.76.0: the Library page opens without internet too (the books themselves are kept in the browser's own storage) */
 if(request.mode==='navigate'&&/^\/bible-library\/?$/.test(u.pathname)){
  event.respondWith((async()=>{const cache=await caches.open(SHELL),target=u.origin+'/bible-library/';
   try{const response=await withTimeout(fetch(request),12000);if(response.ok&&response.headers.get('X-KJTB-Signed')!=='1')await cache.put(target,response.clone());return response}
   catch(e){const hit=await cache.match(target);if(hit)return hit;
    return new Response('<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><p style="font:1rem system-ui,sans-serif;padding:2rem;text-align:center;color:#3e093f">Open the Library once while connected to the internet: it then opens without internet, with the books you keep.</p>',{status:503,headers:{'Content-Type':'text/html; charset=utf-8'}})}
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
   /* 4.107.0: in the app, the start page opens at once from the copy on the phone, and a new copy is fetched
      quietly for next time. Used only while its keys are surely valid (WordPress keys last 12 to 24 hours: the copy
      must be under 10 hours old) and from today (the verse of the day). Otherwise the website is asked first,
      as before, but the copy is used after 4 seconds if the website is slow. The website itself stays network-first. */
   /* only when the app is opened (no page before it): after signing in or out, a search or a link, the page comes new */
   const app=keep&&u.searchParams.has('kjt_app')&&!request.referrer;
   const last=target+(target.includes('?')?'&':'?')+'kjtb_last=1';
   const fresh=async()=>{const response=await fetch(request);
    const signed=response.headers.get('X-KJTB-Signed');
    if(response.ok&&signed==='0')for(const k of await cache.keys())if(k.url.includes('kjtb_private=1'))await cache.delete(k);
    if(response.ok&&keep){if(signed==='1')await cache.put(priv,response.clone());
     else if(!/no-store/i.test(response.headers.get('Cache-Control')||''))await cache.put(target,response.clone());
     if(app){const h=new Headers(response.headers);h.set('X-KJTB-Kept',String(Date.now()));await cache.put(last,new Response(await response.clone().blob(),{status:200,headers:h}))}}
    return response};
   if(app){
    const hit=await cache.match(last),t=hit?+(hit.headers.get('X-KJTB-Kept')||0):0;
    if(hit&&Date.now()-t<10*3600e3&&new Date(t).toDateString()===new Date().toDateString()){event.waitUntil(fresh().catch(()=>{}));return hit}
    try{return await withTimeout(fresh(),4000)}
    catch(e){if(hit)return hit;const home=page+'?kjtb_private=1';return (await cache.match(priv))||(await cache.match(target))||(await cache.match(home))||(await cache.match(page))||withTimeout(fresh(),30000).catch(()=>new Response('Open this page once while online to prepare it for offline use.',{status:503,headers:{'Content-Type':'text/plain'}}))}
   }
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
 if(/\/data\/dictionary\/[a-z]{2}(?:-index)?\.json$/.test(u.pathname)||/\/data\/library\/sword_v11n\.json$/.test(u.pathname)){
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
