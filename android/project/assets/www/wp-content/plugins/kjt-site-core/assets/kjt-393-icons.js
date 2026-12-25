/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Site Core - Break Free software icons chosen in KJT > Media & Icons.
 * 7.8.1: every software card gets its icon, whether or not the card is a link
 * (cards such as "Video Downloader" have no link and used to be skipped);
 * names are also compared without spaces and punctuation; an icon whose file
 * cannot be loaded, or a card with no icon at all, shows the app's initial in
 * the tile instead of an empty box. */
(function(){
 'use strict';
 /* Icon tiles are marked data-kjt-icon-slot by includes/breakfree-icons.php (7.8.0); the class is for older saved pages. */
 const SLOT='[data-kjt-icon-slot], div.bg-teal-soft';
 const LIST=':is([aria-label="Scrollable tool list"],[data-kjt-en-label="Scrollable tool list"])';
 const normalize=s=>(s||'').replace(/\s+/g,' ').trim().toLocaleLowerCase();
 const compact=s=>normalize(s).normalize('NFKD').replace(/[̀-ͯ]/g,'').replace(/[^a-z0-9]+/g,'');

 function letterTile(slot,title){
  if(slot.querySelector('.kjt-icon-letter'))return;
  const img=slot.querySelector('img');if(img)img.remove();
  const span=document.createElement('span');
  span.className='kjt-icon-letter';span.setAttribute('aria-hidden','true');
  span.textContent=(String(title||'?').trim().match(/[A-Za-z0-9]/)||['?'])[0].toUpperCase();
  slot.appendChild(span);
 }
 function watch(img,slot,title){
  if(img.dataset.kjtIconWatch)return;img.dataset.kjtIconWatch='1';
  img.addEventListener('error',()=>letterTile(slot,title));
  if(img.complete&&!img.naturalWidth&&img.getAttribute('src'))letterTile(slot,title);
 }

 function start(){
  const map=window.KJT393ICONS||{};
  const byCompact={};Object.keys(map).forEach(k=>{const c=compact(k);if(c&&!byCompact[c])byCompact[c]=map[k];});
  const seen=new Set();
  const headings=[...document.querySelectorAll('a[href] h3'),...document.querySelectorAll(LIST+' > div h3')];
  headings.forEach(heading=>{
   if(seen.has(heading))return;seen.add(heading);
   const wrap=heading.closest(LIST+' > div');
   const card=heading.closest('a[href]')||wrap;
   if(!card)return;
   const slot=card.querySelector(SLOT);
   if(!slot)return;
   const title=window.KJT_LANG&&KJT_LANG.en?KJT_LANG.en(heading):heading.textContent; /* 7.9.19: English name, so icons show in every language */
   const entry=map[normalize(title)]||byCompact[compact(title)];
   let img=slot.querySelector('img');
   if(entry&&entry.url){
    slot.classList.add('kjt-software-icon-slot');
    if(!img){img=document.createElement('img');slot.appendChild(img)}
    if(img.src!==entry.url)img.src=entry.url;
    img.alt=entry.title;
    // Load the cards initially visible in each rail right away. The others
    // stay lazy so the page does not request every icon at once.
    const item=wrap||card.parentElement, rail=item?.parentElement;
    img.loading=rail && [...rail.children].indexOf(item)<3?'eager':'lazy';
    img.style.transform='scale('+Math.max(1,Math.min(2.5,Number(entry.scale)||1))+')';
    card.dataset.kjtIconAttachmentId=entry.id;
   }
   if(!wrap)return; /* the fallbacks are for the software lists only */
   slot.classList.add('kjt-software-icon-slot');
   img=slot.querySelector('img');
   if(img)watch(img,slot,title);else letterTile(slot,title);
  });
 }
 if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',start,{once:true});else start();
})();
