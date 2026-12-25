/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
document.addEventListener('DOMContentLoaded',()=>{const root=document.querySelector('.kjtb');if(!root||!window.KJTB)return;const $=s=>root.querySelector(s),lang=$('#kjtb-language'),tr=$('#kjtb-translation'),book=$('#kjtb-book'),chap=$('#kjtb-chapter'),verse=$('#kjtb-verse'),vto=$('#kjtb-verse-to'),reader=$('#kjtb-reader'),status=$('#kjtb-status'),results=$('#kjtb-results'),compareToggle=$('#kjtb-compare-toggle'),compareOptions=$('#kjtb-compare-options');const versions=KJTB.versions;const KJTB_FULL_BOOK_NAMES={"GEN":"Genesis","EXO":"Exodus","LEV":"Leviticus","NUM":"Numbers","DEU":"Deuteronomy","JOS":"Joshua","JDG":"Judges","RUT":"Ruth","1SA":"1 Samuel","2SA":"2 Samuel","1KI":"1 Kings","2KI":"2 Kings","1CH":"1 Chronicles","2CH":"2 Chronicles","EZR":"Ezra","NEH":"Nehemiah","EST":"Esther","JOB":"Job","PSA":"Psalms","PRO":"Proverbs","ECC":"Ecclesiastes","SNG":"Song of Solomon","SOL":"Song of Solomon","ISA":"Isaiah","JER":"Jeremiah","LAM":"Lamentations","EZK":"Ezekiel","EZE":"Ezekiel","DAN":"Daniel","HOS":"Hosea","JOL":"Joel","JOE":"Joel","AMO":"Amos","OBA":"Obadiah","JON":"Jonah","MIC":"Micah","NAM":"Nahum","HAB":"Habakkuk","ZEP":"Zephaniah","HAG":"Haggai","ZEC":"Zechariah","MAL":"Malachi","MAT":"Matthew","MRK":"Mark","MAR":"Mark","LUK":"Luke","JHN":"John","ACT":"Acts","ROM":"Romans","1CO":"1 Corinthians","2CO":"2 Corinthians","GAL":"Galatians","EPH":"Ephesians","PHP":"Philippians","PHI":"Philippians","COL":"Colossians","1TH":"1 Thessalonians","2TH":"2 Thessalonians","1TI":"1 Timothy","2TI":"2 Timothy","TIT":"Titus","PHM":"Philemon","HEB":"Hebrews","JAS":"James","1PE":"1 Peter","2PE":"2 Peter","1JN":"1 John","2JN":"2 John","3JN":"3 John","JUD":"Jude","REV":"Revelation","TOB":"Tobit","JDT":"Judith","ESG":"Esther (Greek)","WIS":"Wisdom of Solomon","SIR":"Sirach","BAR":"Baruch","LJE":"Letter of Jeremiah","S3Y":"Song of the Three Young Men","SUS":"Susanna","BEL":"Bel and the Dragon","1MA":"1 Maccabees","2MA":"2 Maccabees","3MA":"3 Maccabees","4MA":"4 Maccabees","1ES":"1 Esdras","2ES":"2 Esdras","MAN":"Prayer of Manasseh","PRM":"Prayer of Manasseh","PRA":"Prayer of Azariah","PS2":"Psalm 151","ODA":"Odes","PS":"Psalms","PSM":"Psalms","JONAH":"Jonah","NAH":"Nahum","NAM":"Nahum","ZEC":"Zechariah","ZCH":"Zechariah","ESTG":"Esther (Greek)","JAM":"James","JAS":"James","JAMES":"James","JN":"John","JOH":"John","JHN":"John","JOHN":"John","1JN":"1 John","1JO":"1 John","1JOH":"1 John","1JOHN":"1 John","2JN":"2 John","2JO":"2 John","2JOH":"2 John","2JOHN":"2 John","3JN":"3 John","3JO":"3 John","3JOH":"3 John","3JOHN":"3 John","JAS.":"James","JAM.":"James","JN.":"John","JOH.":"John","JHN.":"John","1 JN":"1 John","2 JN":"2 John","3 JN":"3 John","1 JOH":"1 John","2 JOH":"2 John","3 JOH":"3 John"};/* 4.6.2: each language in its own language; Arabic first, then the other non-Latin scripts (by English name), then the Latin ones alphabetically */const KJTB_NATIVE={"Arabic":["\u0627\u0644\u0639\u0631\u0628\u064a\u0629","ar"],"Amharic":["\u12a0\u121b\u122d\u129b","am"],"Bengali":["\u09ac\u09be\u0982\u09b2\u09be","bn"],"Chinese":["\u4e2d\u6587","zh"],"Farsi":["\u0641\u0627\u0631\u0633\u06cc","fa"],"Greek":["\u0395\u03bb\u03bb\u03b7\u03bd\u03b9\u03ba\u03ac","el"],"Hebrew":["\u05e2\u05d1\u05e8\u05d9\u05ea","he"],"Hindi":["\u0939\u093f\u0928\u094d\u0926\u0940","hi"],"Japanese":["\u65e5\u672c\u8a9e","ja"],"Kannada":["\u0c95\u0ca8\u0ccd\u0ca8\u0ca1","kn"],"Korean":["\ud55c\uad6d\uc5b4","ko"],"Nepali":["\u0928\u0947\u092a\u093e\u0932\u0940","ne"],"Russian":["\u0420\u0443\u0441\u0441\u043a\u0438\u0439","ru"],"Tamil":["\u0ba4\u0bae\u0bbf\u0bb4\u0bcd","ta"],"Thai":["\u0e44\u0e17\u0e22","th"],"Ukrainian":["\u0423\u043a\u0440\u0430\u0457\u043d\u0441\u044c\u043a\u0430","uk"],"Urdu":["\u0627\u0631\u062f\u0648","ur"],"Czech":["\u010ce\u0161tina","cs"],"German":["Deutsch","de"],"English":["English","en"],"Spanish":["Espa\u00f1ol","es"],"Filipino":["Filipino","fil"],"French":["Fran\u00e7ais","fr"],"Hausa":["Hausa","ha"],"Croatian":["Hrvatski","hr"],"Indonesian":["Bahasa Indonesia","id"],"Italian":["Italiano","it"],"Swahili":["Kiswahili","sw"],"Dutch":["Nederlands","nl"],"Polish":["Polski","pl"],"Portuguese":["Portugu\u00eas","pt"],"Romanian":["Rom\u00e2n\u0103","ro"],"Serbian":["Srpski","sr"],"Vietnamese":["Ti\u1ebfng Vi\u1ec7t","vi"],"Turkish":["T\u00fcrk\u00e7e","tr"]};const langs=[...new Set(Object.values(versions).map(v=>v[0]))];const natOf=x=>(KJTB_NATIVE[x]||[x])[0],isLatin=x=>/^[\u0000-\u024F\u1E00-\u1EFF\s]+$/.test(natOf(x)),rank=x=>x==='Arabic'?0:(isLatin(x)?2:1);langs.sort((a,b)=>rank(a)-rank(b)||(rank(a)===1?a.localeCompare(b,'en'):natOf(a).localeCompare(natOf(b),'en',{sensitivity:'base'})));langs.forEach(x=>{const o=new Option(natOf(x),x);if(KJTB_NATIVE[x]){o.lang=KJTB_NATIVE[x][1];if(/^(ar|fa|ur|he)$/.test(o.lang))o.dir='rtl'}o.title=x;lang.add(o)});lang.classList.add('kjtb-native-names');function translations(keepB,keepC){tr.innerHTML='';Object.entries(versions).filter(([k,v])=>v[0]===lang.value).forEach(([k,v])=>tr.add(new Option(v[1],k)));if(lang.value==='English'&&[...tr.options].some(o=>o.value==='eng-kjv'))tr.value='eng-kjv';if(window.KJTB_UI&&window.KJTB_UI_LANG!=='en'&&lang.value===KJTB_UI.bibleLang&&[...tr.options].some(o=>o.value===KJTB_UI.bible))tr.value=KJTB_UI.bible;return keepB?loadBooks(keepB,keepC||1):loadBooks()}function kjtbBookDisplay(code,label=''){if(window.KJTB_UI_LANG&&window.KJTB_UI_LANG!=='en'&&window.KJTB_UI_BOOKS){const ak=String(code||'').trim().toUpperCase();if(KJTB_UI_BOOKS[ak])return KJTB_UI_BOOKS[ak]}let raw=String(code||label||'').trim(),key=raw.toUpperCase(),compact=key.replace(/[.\s_-]+/g,'');return KJTB_FULL_BOOK_NAMES[key]||KJTB_FULL_BOOK_NAMES[compact]||label||raw}const kjtbCache=new Map(),kjtbPending=new Map();async function api(op,p={}){let params={action:'kjtb_data',op,tr:tr.value,...p},key=op+'|'+JSON.stringify(params),cacheable=['books','chapters','chapter'].includes(op);if(cacheable&&kjtbCache.has(key))return kjtbCache.get(key);if(cacheable&&kjtbPending.has(key))return kjtbPending.get(key);let u=new URL(KJTB.ajax);u.search=new URLSearchParams(params);let req=fetch(u).then(r=>r.json()).then(j=>{let d=j.data;if(cacheable)kjtbCache.set(key,d);kjtbPending.delete(key);return d}).catch(e=>{kjtbPending.delete(key);throw e});if(cacheable)kjtbPending.set(key,req);return req}async function loadBooks(sel='JHN',keepC=1){let d=await api('books');book.innerHTML='';if(!d?.length){status.textContent='This translation has not been imported yet. Ask the site administrator to import it in Tools → KJT Bible.';reader.innerHTML='';return}status.textContent='';/* 4.19.0: the books under two headers, Old Testament and New Testament. As in the Orthodox Bible, the deuterocanonical books (where a translation has them) belong to the Old Testament, in the translation's own order. */{const T=x=>window.KJTB_T?window.KJTB_T(x):x,NTL='MAT MRK LUK JHN ACT ROM 1CO 2CO GAL EPH PHP COL 1TH 2TH 1TI 2TI TIT PHM HEB JAS 1PE 2PE 1JN 2JN 3JN JUD REV'.split(' '),OTL='GEN EXO LEV NUM DEU JOS JDG RUT 1SA 2SA 1KI 2KI 1CH 2CH EZR NEH EST JOB PSA PRO ECC SNG ISA JER LAM EZK DAN HOS JOL AMO OBA JON MIC NAM HAB ZEP HAG ZEC MAL'.split(' '),NT=new Set(NTL),OT=new Set(OTL),groups={};/* 4.27.1: every spelling of a book's code (the KJV has JOH, JAM, 1JO, NAH...) counts as that book, and each testament keeps the right order of its books: the 66 by their place in the Bible, a deuterocanonical book right after the book it follows in the translation */const KJTB_CANON=window.KJTB_CANON=c=>{c=String(c||'').toUpperCase().replace(/[.\s_-]+/g,'');const A={MAR:'MRK',JOH:'JHN',JN:'JHN',JOHN:'JHN',JAM:'JAS',JAMES:'JAS','1JO':'1JN','1JOH':'1JN','1JOHN':'1JN','2JO':'2JN','2JOH':'2JN','2JOHN':'2JN','3JO':'3JN','3JOH':'3JN','3JOHN':'3JN',PHI:'PHP',PHL:'PHP',EZE:'EZK',JOE:'JOL',SOL:'SNG',SOS:'SNG',NAH:'NAM',ZCH:'ZEC',PS:'PSA',PSM:'PSA',JONAH:'JON',JDE:'JUD',JUDE:'JUD',PHLM:'PHM',ACTS:'ACT',RTH:'RUT',JUDG:'JDG',ESTH:'EST',EZRA:'EZR'};return A[c]||c};const all=[...OTL,...NTL],pos=c=>all.indexOf(KJTB_CANON(c));let last=-1;d.forEach((x,i)=>{const p=pos(x.book_code);if(p>=0)last=p;x._o=p>=0?p:last+0.001*(i+1)});d=[...d].sort((a,b)=>a._o-b._o);d.forEach(x=>{const c=KJTB_CANON(x.book_code),g=NT.has(c)?'nt':'ot';if(!groups[g]){const og=document.createElement('optgroup');og.dataset.part=g;og.label=T(g==='nt'?'New Testament':'Old Testament');groups[g]=og}const o=new Option(kjtbBookDisplay(x.book_code,x.book),x.book_code);if(g==='ot'&&!OT.has(c))o.dataset.dc='1';groups[g].append(o)});['ot','nt'].filter(g=>groups[g]).forEach(g=>book.append(groups[g]))}{/* 4.124.0: the same book in the other translation, whatever its code (JOH or JHN) */const CN=window.KJTB_CANON||(x=>String(x||'').toUpperCase()),bo=[...book.options],hit=bo.find(o=>o.value===sel)||bo.find(o=>CN(o.value)===CN(sel))||bo.find(o=>CN(o.value)==='JHN');if(hit)book.value=hit.value}await loadChapters(keepC)}async function loadChapters(c=1,highlight=0,to=0){if(kjtbSkip>0){kjtbSkip--;return}/* 4.108.0: opening at a place: the default chapter is not loaded first */let d=await api('chapters',{book:book.value});chap.innerHTML='';(d||[]).forEach(x=>chap.add(new Option(x,x)));chap.value=[...chap.options].some(o=>o.value===String(c))?String(c):(chap.options[0]?.value||'');if(!chap.value){reader.innerHTML='<p>No chapters available for this book.</p>';return}await loadChapter(highlight,to)}function kjtbVerseMarkup(source){
 const raw=String(source??'');
 // The import stores verse text verbatim. Only explicit words-of-Jesus markers get red styling.
 const tokens=raw.split(/(\\\+?wj\*?|<\/?(?:wj|span\s+class=["'](?:wj|words-of-jesus|red-letter)["'])>)/gi);
 let inRed=false,out='';
 for(const token of tokens){
  if(/^(?:\\\+?wj|<(?:wj|span\s+class=["'](?:wj|words-of-jesus|red-letter)["'])>)$/i.test(token)){
   if(!inRed){out+='<span class="kjtb-christ-words">';inRed=true}continue;
  }
  if(/^(?:\\\+?wj\*|<\/(?:wj|span)>)$/i.test(token)){
   if(inRed){out+='</span>';inRed=false}continue;
  }
  out+=token.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');
 }
 if(inRed)out+='</span>';
 return out;
}
const kjtbRedBooks=new Set(['Matthew','Mark','Luke','John','Acts','1 Corinthians','2 Corinthians','Revelation']);
const kjtbRedCache=new Map();
async function kjtbRedForBook(translation){
 if(translation!=='eng-kjv')return null;
 const name=book.selectedOptions[0]?.text||'';
 if(!kjtbRedBooks.has(name))return null;
 if(!kjtbRedCache.has(name)){
  const url=KJTB.redUrl+encodeURIComponent(name)+'.json';
  kjtbRedCache.set(name,fetch(url).then(r=>{if(!r.ok)throw Error('Red-letter data unavailable');return r.json()}).catch(()=>null));
 }
 return kjtbRedCache.get(name);
}
function kjtbColorWords(live,datum){
 if(!datum||!Array.isArray(datum[1]))return kjtbVerseMarkup(live);
 const [source,spans]=datum,raw=String(live??'');
 const tokens=s=>[...s.matchAll(/[\p{L}\p{N}]+/gu)].map(m=>({word:m[0].toLocaleLowerCase(),start:m.index,end:m.index+m[0].length}));
 const a=tokens(source),b=tokens(raw),n=a.length,m=b.length;
 if(!n||!m||n>180||m>180)return kjtbVerseMarkup(raw);
 const dp=Array.from({length:n+1},()=>new Uint16Array(m+1));
 for(let i=n-1;i>=0;i--)for(let j=m-1;j>=0;j--)
  dp[i][j]=a[i].word===b[j].word?1+dp[i+1][j+1]:Math.max(dp[i+1][j],dp[i][j+1]);
 if(dp[0][0]/Math.max(n,m)<0.82)return kjtbVerseMarkup(raw);
 const marked=[];let i=0,j=0;
 while(i<n&&j<m){
  if(a[i].word===b[j].word){
   if(spans.some(pair=>a[i].start>=pair[0]&&a[i].end<=pair[1]))marked.push([b[j].start,b[j].end]);
   i++;j++;
  }else if(dp[i+1][j]>=dp[i][j+1])i++;else j++;
 }
 if(!marked.length)return kjtbVerseMarkup(raw);
 let out='',offset=0;
 for(let k=0;k<marked.length;){
  const start=marked[k][0];let end=marked[k][1],last=k;
  while(last+1<marked.length){
   const gap=raw.slice(end,marked[last+1][0]);
   if(/[\p{L}\p{N}]/u.test(gap))break;
   end=marked[++last][1];
  }
  out+=kjtbVerseMarkup(raw.slice(offset,start))+'<span class="kjtb-christ-words">'+kjtbVerseMarkup(raw.slice(start,end))+'</span>';
  offset=end;k=last+1;
 }
 return out+kjtbVerseMarkup(raw.slice(offset));
}
async function loadChapter(highlight=0,to=0){let d=await api('chapter',{book:book.value,chapter:chap.value});let red=await kjtbRedForBook(tr.value);verse.innerHTML='<option value="">All verses</option>';for(const row of d||[])verse.add(new Option('Verse '+row.verse,row.verse));if(vto){vto.innerHTML='<option value="">\u2014</option>';for(const row of d||[])vto.add(new Option('Verse '+row.verse,row.verse))}if(highlight)verse.value=String(highlight);
 /* 3.8.9: a chosen range (From verse + To verse) shows only those verses; with no To verse, the whole chapter as before. */
 highlight=+highlight||0;to=+to||0;const ranged=!!(to&&highlight&&to>highlight&&(d||[]).some(r=>+r.verse===to));if(vto)vto.value=ranged?String(to):'';
 let dir=versions[tr.value]?.[2]==='rtl'?'rtl':'ltr';reader.dir=dir;reader.dataset.tr=tr.value;
 const rows=ranged?(d||[]).filter(r=>+r.verse>=highlight&&+r.verse<=to):(d||[]);
 reader.innerHTML=d?.length?`<h2>${(book.selectedOptions[0]?book.selectedOptions[0].text.trim():'')||kjtbBookDisplay(d[0].book_code,d[0].book)} ${chap.value}${ranged?(window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':'))+highlight+'\u2013'+to:''}</h2>`+(ranged?`<p class="kjtb-range-note">Showing verses ${highlight}\u2013${to} <button type="button" class="kjtb-range-all">Show the whole chapter</button></p>`:'')+rows.map(x=>`<p id="v${x.verse}" data-c="${chap.value}" data-v="${x.verse}" class="${!ranged&&highlight===+x.verse?'hit':''}"><sup>${x.verse}</sup> ${kjtbColorWords(x.text,red?.[chap.value]?.[x.verse])}</p>`).join(''):'<p>No verses loaded.</p>';
 const showAll=reader.querySelector('.kjtb-range-all');if(showAll)showAll.onclick=()=>loadChapter(highlight);
 let ar=$('#kjtb-audio-ref');if(ar&&d?.length)ar.textContent=kjtbBookDisplay(book.value,d[0].book)+' '+chap.value+' · '+(versions[tr.value]?.[1]||tr.value);
 if(ranged){(window.KJTB_KEEP||window.KJTB_STILL||requestAnimationFrame(()=>reader.scrollIntoView({behavior:'smooth',block:'start'})));return}
 if(highlight){let target=$('#v'+highlight);if(target){target.classList.add('hit');requestAnimationFrame(()=>window.KJTB_STILL||target.scrollIntoView({behavior:'smooth',block:'center'}))}else status.textContent='Verse '+highlight+' is not available in this chapter.'}}
/* 3.8.9: a range across chapters (e.g. Genesis 2:22-3:4) */
async function loadCrossRange(c1,v1,c2,v2){c1=+c1;v1=+v1||1;c2=+c2;v2=+v2;if(c2<=c1)return loadChapter(v1,v2);chap.value=String(c1);await loadChapter(v1);if(vto)vto.value='';let red=await kjtbRedForBook(tr.value),html='',name='';
 for(let c=c1;c<=Math.min(c2,c1+20);c++){const d=await api('chapter',{book:book.value,chapter:c});if(!d?.length)continue;if(!name){const so=book.selectedOptions&&book.selectedOptions[0];name=(so&&so.textContent.trim())||kjtbBookDisplay(d[0].book_code,d[0].book)}if(c>c1)html+=`<h3 class="kjtb-range-ch">${(window.KJTB_T||(x=>x))('Chapter')} ${c}</h3>`;
  html+=d.filter(r=>!((c===c1&&+r.verse<v1)||(c===c2&&+r.verse>v2))).map(x=>`<p ${c===c1?`id="v${x.verse}"`:''} data-c="${c}" data-v="${x.verse}"><sup>${x.verse}</sup> ${kjtbColorWords(x.text,red?.[c]?.[x.verse])}</p>`).join('')}
 reader.innerHTML=`<h2>${name} ${c1}${(window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':'))}${v1}\u2013${c2}${(window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':'))}${v2}</h2><p class="kjtb-range-note">Showing ${c1}${(window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':'))}${v1} to ${c2}${(window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':'))}${v2} <button type="button" class="kjtb-range-all">Show chapter ${c1}</button></p>`+html;
 const showAll=reader.querySelector('.kjtb-range-all');if(showAll)showAll.onclick=()=>loadChapter(v1);
 (window.KJTB_KEEP||window.KJTB_STILL||requestAnimationFrame(()=>reader.scrollIntoView({behavior:'smooth',block:'start'})))}
lang.onchange=()=>{kjtbSkip=0;/* 4.124.0: a chapter is always loaded for the language chosen, at the same book and chapter */return translations(book.value,chap.value)};tr.onchange=()=>loadBooks(book.value,(window.KJTB_KEEP&&+window.KJTB_KEEP.c)||1);book.onchange=()=>loadChapters();chap.onchange=()=>loadChapter();verse.onchange=()=>{const from=+verse.value||0,to=+(vto&&vto.value)||0;if(to&&from&&to>from){loadChapter(from,to);return}if(vto&&reader.querySelector('.kjtb-range-note')){loadChapter(from);return}if(vto&&to&&from>=to)vto.value='';reader.querySelectorAll('p.hit').forEach(p=>p.classList.remove('hit'));if(!verse.value)return;const target=$('#v'+verse.value);if(target){target.classList.add('hit');target.scrollIntoView({behavior:'smooth',block:'center'})}};
if(vto)vto.onchange=()=>{const to=+vto.value||0;let from=+verse.value||0;if(!to){loadChapter(from);return}if(!from||from>=to){from=from>=to?to:1;verse.value=String(from)}if(to>from)loadChapter(from,to);else loadChapter(from)};$('#kjtb-search').onsubmit=async e=>{e.preventDefault();let q=$('#kjtb-q').value.trim().replace(/[\u0660-\u0669]/g,d=>d.charCodeAt(0)-0x660).replace(/[\u06F0-\u06F9]/g,d=>d.charCodeAt(0)-0x6F0).replace(/[\u0966-\u096F]/g,d=>d.charCodeAt(0)-0x966);if(!q)return;
const reference=q.match(/^(.+?)\s+(\d+)(?::(\d+)(?:\s*[-\u2013\u2014]\s*(?:(\d+):)?(\d+))?)?$/u);
if(reference){
 const normalized=value=>String(value).toLocaleLowerCase().replace(/[^\p{L}\p{N}]/gu,'');
 const wanted=normalized(reference[1]);
 const match=[...book.options].find(o=>normalized(o.text)===wanted||normalized(o.value)===wanted);
 if(match){
  status.textContent='';results.innerHTML='';book.value=match.value;
  const chapterNumber=Number(reference[2]),verseNumber=Number(reference[3]||0);
  const chapters=await api('chapters',{book:book.value});
  if(!(chapters||[]).some(n=>Number(n)===chapterNumber)){status.textContent='Chapter '+chapterNumber+' is not available in this translation.';return}
  const endChapter=Number(reference[4]||chapterNumber),endVerse=Number(reference[5]||0);
  if(endVerse&&verseNumber&&endChapter>chapterNumber){await loadChapters(chapterNumber,verseNumber);await loadCrossRange(chapterNumber,verseNumber,endChapter,endVerse);return}
  await loadChapters(chapterNumber,verseNumber,endVerse>verseNumber&&endChapter===chapterNumber?endVerse:0);return;
 }
}
status.textContent='Searching…';let d;try{d=await api('search',{q,ui:window.KJTB_UI_LANG||'en'})}catch(err){status.textContent='Search failed. Please try again.';return}status.textContent='';results.innerHTML='';if(d.reference){if([...book.options].some(o=>o.value===d.book)){book.value=d.book;if(d.verse_end&&d.chapter_end>d.chapter){await loadChapters(d.chapter,d.verse);await loadCrossRange(d.chapter,d.verse,d.chapter_end,d.verse_end)}else await loadChapters(d.chapter,d.verse,d.verse_end||0)}else status.textContent='That reference is not available in this translation.'}else{kjtbShowResults(d,q,false)}};
/* 4.28.0: the results: how many, the matched words marked, the verses with all the words first, "Show more" */
function kjtbShowResults(d,q,append){const T=x=>window.KJTB_T?window.KJTB_T(x):x,rows=d.rows||[];let h='';
 if(!append){if(d.fallback&&rows.length)h+='<p class="kjtb-search-note">'+T('Found in the King James Version. Tap a verse to read it in your translation.')+'</p>';
  if(d.fixed&&d.fixed.length){const fx=String(q).split(/\s+/).map(w=>{const n=w.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g,'').replace(/[’]/g,"'").replace(/[^\p{L}\p{N}']+/gu,'');const f=d.fixed.find(x=>x[0]===n);return f?f[1]:w}).join(' ');h+='<p class="kjtb-search-fixed">'+T('Showing results for')+': <strong>'+fx.replace(/[&<>"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]))+'</strong></p>'} /* 4.146.0: a word typed wrongly */
  if(rows.length&&d.total!==undefined){const n=d.full||0;h+='<p class="kjtb-search-count">'+(n?T('{n} verses with all the words').replace('{n}',n.toLocaleString()):T('{n} verses found').replace('{n}',(d.total||rows.length).toLocaleString()))+'</p>'}}
 /* chosen verses on the topic, above the results */
 if(!append&&d.topic&&(d.topic.verses||[]).length){h+='<section class="kjtb-topic"><p class="kjtb-topic__k">'+T('Chosen verses')+'</p><h3 class="kjtb-topic__h">'+d.topic.name+'</h3>'+d.topic.verses.map(x=>`<button type="button" class="kjtb-hit kjtb-topic__v" data-b="${x.book_code}" data-c="${x.chapter}" data-v="${x.verse}"><b>${kjtbBookDisplay(x.book_code,x.book)} ${x.chapter}${(window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':'))}${x.verse}${x.verse_end?'–'+x.verse_end:''}</b> ${x.text}</button>`).join('')+'</section>'}
 let partShown=append&&results.querySelector('.kjtb-search-part');
 rows.forEach(x=>{if(x.all===0&&!partShown&&(d.full||0)>0){h+='<p class="kjtb-search-part">'+T('Verses with some of the words')+'</p>';partShown=true}
  h+=`<div class="kjtb-hitrow"><button type="button" class="kjtb-hit" data-b="${x.book_code}" data-c="${x.chapter}" data-v="${x.verse}"><b>${kjtbBookDisplay(x.book_code,x.book)} ${x.chapter}${(window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':'))}${x.verse}</b> ${x.text}</button><button type="button" class="kjtb-xref" data-b="${x.book_code}" data-c="${x.chapter}" data-v="${x.verse}" aria-expanded="false">↳ ${T('Related verses')}</button></div>`});
 if(!append&&!rows.length&&!d.topic)h='<p>'+T(d.message||'No matches.')+'</p>';
 const old=results.querySelector('.kjtb-search-more');if(old)old.remove();
 if(append)results.insertAdjacentHTML('beforeend',h);else{results.innerHTML=h;/* 4.29.0: in the side window the results come into view */if(results.closest('#kjtb-sj-passage'))setTimeout(()=>results.scrollIntoView({block:'start',behavior:'smooth'}),60)}
 if(d.more){const m=document.createElement('button');m.type='button';m.className='kjtb-search-more';m.textContent=T('Show more');m.onclick=async()=>{m.disabled=true;m.textContent=T('Searching…');try{const n=await api('search',{q,page:(d.page||0)+1,...(d.fallback?{tr:d.fallback}:{})});n.fallback=d.fallback;kjtbShowResults(n,q,true)}catch(e){m.disabled=false;m.textContent=T('Show more')}};results.appendChild(m)}
 results.querySelectorAll('button.kjtb-hit:not([data-on])').forEach(b=>{b.dataset.on=1;b.onclick=async()=>{if(![...book.options].some(o=>o.value===b.dataset.b)){status.textContent=T('Book unavailable in this translation.');return}book.value=b.dataset.b;await loadChapters(b.dataset.c,b.dataset.v)}});
 /* related verses (cross-references from OpenBible.info), opened under the verse */
 results.querySelectorAll('button.kjtb-xref:not([data-on])').forEach(b=>{b.dataset.on=1;b.onclick=async()=>{const row=b.parentNode;let box=row.querySelector('.kjtb-xbox');if(box){box.remove();b.setAttribute('aria-expanded','false');return}
  box=document.createElement('div');box.className='kjtb-xbox';box.textContent=T('Searching…');row.appendChild(box);b.setAttribute('aria-expanded','true');
  try{const x=await api('xref',{book:b.dataset.b,ch:b.dataset.c,v:b.dataset.v});const vs=(x&&x.verses)||[];
   box.innerHTML=vs.length?vs.map(y=>`<button type="button" class="kjtb-hit" data-b="${y.book_code}" data-c="${y.chapter}" data-v="${y.verse}"><b>${kjtbBookDisplay(y.book_code,y.book)} ${y.chapter}${(window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':'))}${y.verse}${y.verse_end?'–'+y.verse_end:''}</b> ${y.text}</button>`).join('')+'<p class="kjtb-xcredit">'+T('Cross-references: OpenBible.info (CC BY)')+'</p>':'<p class="kjtb-xcredit">'+T('No related verses for this verse.')+'</p>';
   box.querySelectorAll('button.kjtb-hit').forEach(z=>z.onclick=async()=>{if(![...book.options].some(o=>o.value===z.dataset.b))return;book.value=z.dataset.b;await loadChapters(z.dataset.c,z.dataset.v)})}catch(e){box.textContent=T('Search failed. Please try again.')}}})}async function routeHash(){let h0=location.hash||window.KJTB_START||'';window.KJTB_START='';let m=h0.match(/^#\/(?:p|read)\/([^/]+)\/([^/]+)\/(\d+)(?:\/([^/]+))?/);if(!m)return;let wanted=decodeURIComponent(m[1]);if(['kjva','eng-kjva','kjv'].includes(wanted.toLowerCase()))wanted=(window.KJTB_UI&&window.KJTB_UI_LANG!=='en'&&versions[KJTB_UI.bible])?KJTB_UI.bible:'eng-kjv';let bname=decodeURIComponent(m[2]),c=+m[3],vpart=decodeURIComponent(m[4]||'0'),vm=vpart.match(/^(\d+)(?:[-\u2013](?:(\d+):)?(\d+))?$/),v=vm?+vm[1]:(parseInt(vpart)||0),c2=vm&&vm[2]?+vm[2]:c,v2=vm&&vm[3]?+vm[3]:0;if(versions[wanted]){let L=versions[wanted][0];lang.value=L;kjtbSkip=2;/* 4.108.0: the books are loaded, no chapter on the way */await translations();if([...tr.options].some(o=>o.value===wanted))tr.value=wanted;await loadBooks();kjtbSkip=0}const bl=bname.toLowerCase().replace(/\s+/g,'');let opt=[...book.options].find(o=>o.text.toLowerCase()===bname.toLowerCase()||o.value.toLowerCase()===bname.toLowerCase()||o.text.toLowerCase().replace(/\s+/g,'')===bl||String(KJTB_FULL_BOOK_NAMES[o.value]||'').toLowerCase().replace(/\s+/g,'')===bl);if(opt){kjtbSkip=0;book.value=opt.value;if(v2&&c2>c){await loadChapters(c,v);await loadCrossRange(c,v,c2,v2)}else await loadChapters(c,v,v2>v?v2:0)}}const UIL=window.KJTB_UI_LANG&&window.KJTB_UI_LANG!=='en'&&window.KJTB_UI?window.KJTB_UI:null;lang.value=(UIL&&langs.includes(UIL.bibleLang))?UIL.bibleLang:(versions['eng-kjv']?'English':(langs[0]||'English'));/* 4.108.0: opening at a place (a link, or where you were reading): straight there, without loading the first
   chapter before it; the chapter you were reading is on screen at once from the snapshot kept on this device */
const kjtbStart=(/^#\/(p|read)\//.test(location.hash)?location.hash:'')||window.KJTB_START||'';var kjtbSkip=/^#\/(p|read)\//.test(kjtbStart)?1:0;
try{const sn=JSON.parse(localStorage.getItem('kjtb_snap')||'null'),k=x=>String(x||'').replace(/^#\/p\//,'#/read/').split('/').slice(0,5).join('/');if(sn&&sn.h&&kjtbSkip&&k(kjtbStart)===k(sn.r)&&!reader.querySelector('p[data-v],p[data-verse]'))reader.innerHTML=sn.h}catch(e){}
/* 4.108.0: openings of a place take turns (a link followed while the reader is still opening at your place) */let kjtbRouting=translations().catch(()=>{});const routeNext=()=>(kjtbRouting=kjtbRouting.then(routeHash).catch(()=>{}));routeNext().then(()=>{const want=(kjtbStart.split('/')[4]||'').replace(/\D.*$/,'');if(kjtbSkip>0||!reader.querySelector('p[data-v],p[data-verse]')||(want&&String(chap.value)!==want)){kjtbSkip=0;return chap.options.length?loadChapter(0,0):loadChapters(1)}}).catch(()=>{kjtbSkip=0;loadChapters(1)});window.addEventListener('hashchange',routeNext);document.addEventListener('click',e=>{const a=e.target.closest&&e.target.closest('a[href^="#/p/"],a[href^="#/read/"]');if(a&&a.getAttribute('href')===location.hash){e.preventDefault();routeNext()}})
function setupCompare(){if(!compareToggle)return;compareOptions.innerHTML='<strong>Compare with:</strong> '+Object.entries(versions).map(([k,v])=>`<label><input type="checkbox" value="${k}"> ${v[1]}</label>`).join('');compareToggle.onclick=()=>{compareOptions.hidden=!compareOptions.hidden;if(compareOptions.hidden){reader.classList.remove('is-comparing');loadChapter()}else{renderCompare()}};compareOptions.onchange=e=>{
 if(e.target.matches('input[type="checkbox"]')&&e.target.checked){
   compareOptions.querySelectorAll('input[type="checkbox"]').forEach(x=>{if(x!==e.target)x.checked=false});
 }
 renderCompare();
}}
async function chapterFor(trans,b,c){let key='compare|'+trans+'|'+b+'|'+c;if(kjtbCache.has(key))return kjtbCache.get(key);if(kjtbPending.has(key))return kjtbPending.get(key);let u=new URL(KJTB.ajax);u.search=new URLSearchParams({action:'kjtb_data',op:'chapter',tr:trans,book:b,chapter:c});let req=fetch(u).then(r=>r.json()).then(q=>{let d=q.data||[];kjtbCache.set(key,d);kjtbPending.delete(key);return d}).catch(e=>{kjtbPending.delete(key);throw e});kjtbPending.set(key,req);return req}
async function renderCompare(){if(!compareOptions||compareOptions.hidden){reader.classList.remove('is-comparing');return}let picks=[...compareOptions.querySelectorAll('input:checked')].map(x=>x.value).filter(x=>x!==tr.value);if(!picks.length){reader.classList.remove('is-comparing');await loadChapter();return}let all=[tr.value,...picks.slice(0,1)];reader.classList.add('is-comparing');reader.innerHTML='<div class="kjtb-compare-loading">Loading comparison…</div>';let cols=[];for(let trans of all){let rows=await chapterFor(trans,book.value,chap.value);let red=await kjtbRedForBook(trans);let dir=versions[trans]?.[2]==='rtl'?'rtl':'ltr';let title=versions[trans]?.[1]||trans;cols.push(`<article class="kjtb-compare-col" dir="${dir}" data-tr="${trans}"><h3>${title}</h3>${rows.length?rows.map(x=>`<p data-verse="${x.verse}" data-c="${chap.value}" data-v="${x.verse}"><sup>${x.verse}</sup> ${kjtbColorWords(x.text,red?.[chap.value]?.[x.verse])}</p>`).join(''):'<p>Translation/chapter not imported or unavailable.</p>'}</article>`)}reader.innerHTML=cols.join('')}

setupCompare();book.addEventListener('change',()=>setTimeout(renderCompare,120));chap.addEventListener('change',()=>setTimeout(renderCompare,120));tr.addEventListener('change',()=>setTimeout(renderCompare,220));
});

;document.addEventListener('DOMContentLoaded',()=>{
 const root=document.querySelector('.kjtb'); if(!root)return;
 const reader=root.querySelector('#kjtb-reader'),down=root.querySelector('#kjtb-font-down'),up=root.querySelector('#kjtb-font-up');
 if(!reader||!down||!up)return;
 const KEY='kjtbReaderFontPx', MIN=14, MAX=28, STEP=2;
 let size=parseInt(localStorage.getItem(KEY)||'18',10);
 if(!Number.isFinite(size))size=18;
 const apply=()=>{size=Math.max(MIN,Math.min(MAX,size));reader.style.setProperty('--kjtb-reader-font',size+'px');localStorage.setItem(KEY,String(size));down.disabled=size<=MIN;up.disabled=size>=MAX;};
 /* 4.87.0: the reading page: paper colours that are easy on the eyes (kept on this device) */
 const PAPERS=[['','Usual book paper','#fcf6e7','#2b2118'],['cream','Cream paper','#FAF3E3','#3A2E24'],['oldbook','Old book','#F0E2C0','#33261A'],['peach','Warm peach','#EDD1B0','#2A2016'],['evening','Evening sepia','#D9C6A2','#241A10'],['candle','Candlelight (dark room)','#1E1914','#D8CBB0']];
 const TT=x=>{try{return (window.KJTB_T&&KJTB_T(x))||x}catch(e){return x}};
 let paper='';try{paper=localStorage.getItem('kjtbPaper')||''}catch(e){}
 const setPaper=k=>{paper=k;try{localStorage.setItem('kjtbPaper',k)}catch(e){}if(k)document.documentElement.setAttribute('data-kjt-paper',k);else document.documentElement.removeAttribute('data-kjt-paper');document.querySelectorAll('.kjtb-paper button').forEach(b=>b.setAttribute('aria-pressed',String(b.dataset.p===k)))};
 const fc=root.querySelector('.kjtb-font-controls');
 if(fc&&!root.querySelector('.kjtb-paper')){const g=document.createElement('div');g.className='kjtb-paper';g.setAttribute('role','group');g.setAttribute('aria-label',TT('Reading page'));
  const lb=document.createElement('span');lb.textContent=TT('Page');g.append(lb);
  PAPERS.forEach(([k,name,bg,fg])=>{const b=document.createElement('button');b.type='button';b.dataset.p=k;b.textContent='Aa';b.style.background=bg;b.style.color=fg;b.title=TT(name);b.setAttribute('aria-label',TT(name));b.addEventListener('click',()=>setPaper(k));g.append(b)});
  fc.after(g)}
 setPaper(PAPERS.some(p=>p[0]===paper)?paper:'');
 window.KJTB_PAPER={list:PAPERS,get:()=>paper,set:setPaper};
 down.addEventListener('click',()=>{size-=STEP;apply()});
 up.addEventListener('click',()=>{size+=STEP;apply()});
 apply();
});

// Chapter navigation uses the existing book/chapter selectors and reader loader.
document.addEventListener('DOMContentLoaded',()=>{
 const root=document.querySelector('.kjtb');if(!root)return;
 const book=root.querySelector('#kjtb-book'),chapter=root.querySelector('#kjtb-chapter'),verse=root.querySelector('#kjtb-verse');
 const label=root.querySelector('#kjtb-current-chapter');
 const buttons=[...root.querySelectorAll('[data-kjtb-step]')];
 function refresh(){let n=chapter.selectedIndex,max=chapter.options.length;
  const vt=root.querySelector('#kjtb-verse-to');label.textContent=max?(book.selectedOptions[0]?.text||'')+' '+chapter.value+(verse?.value?(window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':'))+verse.value+(vt?.value?'\u2013'+vt.value:''):'')+' · Chapter '+chapter.value+' of '+max:'';
  buttons.forEach(b=>b.disabled=!max||n+Number(b.dataset.kjtbStep)<0||n+Number(b.dataset.kjtbStep)>=max);
 }
 buttons.forEach(b=>b.addEventListener('click',()=>{const n=chapter.selectedIndex+Number(b.dataset.kjtbStep);if(n<0||n>=chapter.options.length)return;
  chapter.selectedIndex=n;chapter.dispatchEvent(new Event('change',{bubbles:true}));refresh();
  root.querySelector('.kjtb-reading')?.scrollIntoView({behavior:'smooth',block:'start'});
 }));
 const observer=new MutationObserver(refresh);observer.observe(chapter,{childList:true});if(verse)observer.observe(verse,{childList:true});
 chapter.addEventListener('change',refresh);verse?.addEventListener('change',refresh);book.addEventListener('change',()=>setTimeout(refresh,50));refresh();
});

/* 4.50.0: the Church Fathers in the Bible reader (assets/fathers.js, loaded only when first wanted).
   4.60.0: no longer a "Bible | Church Fathers" switch above the text: a "Church Fathers" button in the reader's banner, beside
   Listen, opens them in the side window, as its "Church Fathers" tab, with the same choices as the other tabs (beside the text,
   full screen, in its own window). KJTB_FATHERS_TAB(pane) is called by panels.js when that tab is shown. */
;(function(){
 const SRC=(document.currentScript&&document.currentScript.src||'').replace(/bible\.js(\?.*)?$/,'fathers.js$1');
 let api=null,loading=null;
 function load(){if(window.KJT_FATHERS&&KJT_FATHERS.reader)return Promise.resolve();if(!loading)loading=new Promise((ok,no)=>{const s=document.createElement('script');s.src=SRC;s.async=true;s.onload=ok;s.onerror=()=>{loading=null;no()};document.head.appendChild(s)});return loading}
 /* 4.62.1: two tabs inside: the chapter being read (first, set apart), and the Fathers' writings */
 const TT=x=>(window.KJTB_T&&KJTB_T(x))||x;let chP=null,libP=null,tb=null,cur='',lastCh=null;
 function pick(which){if(!tb)return;cur=which;[].forEach.call(tb.children,b=>{const on=b.dataset.t===which;b.setAttribute('aria-selected',on?'true':'false');b.tabIndex=on?0:-1});chP.hidden=which!=='ch';libP.hidden=which!=='lib';
  if(which==='ch'&&window.KJTB_FATHERS_CHAPTER)KJTB_FATHERS_CHAPTER.mount(chP,lab);
  if(which==='lib')lib();}
 function lab(n){const b=tb&&tb.querySelector('[data-t="ch"] .kjtb-hft__n');if(b)b.textContent=n||TT('This chapter')}
 function lib(){
  if(api){api.show();return}
  if(!libP.firstChild){const w=document.createElement('p');w.className='kjtb-sj__tip';w.textContent=TT('Loading…');libP.appendChild(w)}
  load().then(()=>{if(!api){libP.innerHTML='';api=KJT_FATHERS.reader(document.getElementById('kjtb-reader-card'),libP)}api.show()},()=>{libP.innerHTML='';const w=document.createElement('p');w.className='kjtb-sj__tip';w.textContent=TT('Open this once with internet: it is then kept on this device.');libP.appendChild(w)});
 }
 window.KJTB_FATHERS_TAB=function(pane){
  if(!pane||!SRC)return;
  if(!tb){
   pane.innerHTML='';tb=document.createElement('div');tb.className='kjtb-hft';tb.setAttribute('role','tablist');
   [['ch','\u2626','This chapter'],['lib','\ud83d\udcda','Writings']].forEach(([k,i,t])=>{const b=document.createElement('button');b.type='button';b.className='kjtb-hft__b kjtb-hft__b--'+k;b.dataset.t=k;b.setAttribute('role','tab');
    const ic=document.createElement('span');ic.setAttribute('aria-hidden','true');ic.textContent=i;const n=document.createElement('span');n.className='kjtb-hft__n';n.textContent=TT(t);b.append(ic,' ',n);b.addEventListener('click',()=>pick(k));tb.appendChild(b)});
   chP=document.createElement('div');chP.className='kjtb-hft__p kjtb-hfc';libP=document.createElement('div');libP.className='kjtb-hft__p';
   pane.append(tb,chP,libP);
  }
  /* opened from the reader: the chapter first (when there is one); shown again for the same chapter: as it was left */
  const now=window.KJTB_FATHERS_CHAPTER?KJTB_FATHERS_CHAPTER.label():'';
  if(now!==lastCh||!cur)cur=now?'ch':'lib';lastCh=now;pick(cur);
 };
 /* the old name: "fathers" opens the tab; "bible" (a passage asked for from a Father's page) leaves the side window as it is */
 window.KJTB_MODE=function(m){if(m==='fathers'&&window.KJTB_PANEL)KJTB_PANEL('fathers')};
})();
