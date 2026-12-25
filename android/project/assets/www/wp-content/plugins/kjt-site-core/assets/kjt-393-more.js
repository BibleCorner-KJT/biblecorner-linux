/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT - Reflect with Fr Spyridon: latest videos (7.5.0)
   On the Videos page the reel shows the channel's latest videos, newest
   first, read by this site from YouTube's public feed (refreshed every 15
   minutes). A new upload appears by itself; the newest is marked "Latest"
   and videos from the last two weeks "New". Your own cards from Video &
   Audio Lists follow after them. If the list cannot be read, the reel keeps
   your own cards. "Load more" becomes a link to all the channel's videos. */
(function(){
 'use strict';
 const config=window.KJT393MORE||{};
 const section=document.querySelector('#reflections');
 const rail=section&&section.querySelector('.video-rail');
 if(!rail||!config.endpoint)return;
 const controls=[...section.querySelectorAll('button')].filter(b=>/\bLoad more\b/i.test(b.textContent||''));
 const videoId=raw=>{try{const u=new URL(raw);return u.searchParams.get('v')||u.pathname.split('/').pop()}catch{return ''}};
 const thumb=id=>window.KJT_THUMB?window.KJT_THUMB(id):'https://i.ytimg.com/vi/'+id+'/hqdefault.jpg';
 const saved=(window.KJT381?.videos||[]).filter(v=>v.section==='reflections').map(v=>({id:videoId(v.url),title:v.title,url:v.url})).filter(v=>/^[A-Za-z0-9_-]{11}$/.test(v.id));
 const fmt=d=>{try{return new Date(d+'T12:00:00').toLocaleDateString(/^ar\b/.test(document.documentElement.lang||'')?'ar-LB-u-nu-latn':(document.documentElement.lang||undefined),{day:'numeric',month:'short',year:'numeric'})}catch{return d}};
 const fresh=d=>{const t=Date.parse(d+'T12:00:00');return t&&Date.now()-t<14*864e5};
 function card(item,badge){
  const wrapper=document.createElement('div');wrapper.className='w-[min(82vw,22rem)] shrink-0 snap-start sm:w-[20rem] lg:w-[22rem]';
  const article=document.createElement('article');article.className='group border-line hover:border-teal flex h-full flex-col overflow-hidden rounded-2xl border bg-white shadow-[0_14px_34px_rgba(62,9,63,0.08)]';
  const pic=document.createElement('button');pic.type='button';pic.className='bg-purple-deep relative block aspect-video w-full overflow-hidden text-left';pic.setAttribute('aria-label','Play '+item.title+' on this page');pic.dataset.kjtFeedUrl=item.url;
  const img=document.createElement('img');img.src=item.image||thumb(item.id);img.alt='';img.loading='lazy';img.className='absolute inset-0 h-full w-full object-cover';pic.append(img);
  const play=document.createElement('span');play.className='bg-yellow text-purple-deep absolute bottom-3 left-3 inline-flex size-10 items-center justify-center rounded-full text-2xl';play.textContent='▶';pic.append(play);
  if(badge){const b=document.createElement('span');b.className='kjt-sp-badge';b.textContent=badge;pic.append(b)}
  const body=document.createElement('div');body.className='flex flex-1 flex-col p-4';
  const title=document.createElement('h3');title.className='font-display text-purple-deep text-xl leading-tight';title.textContent=item.title;body.append(title);
  if(item.published){const d=document.createElement('p');d.className='mt-1 text-xs text-[#665f6b]';d.textContent=fmt(item.published);body.append(d)}
  const watch=document.createElement('button');watch.type='button';watch.className='text-teal mt-auto pt-4 text-left text-xs font-bold';watch.textContent='Watch video here';watch.dataset.kjtFeedUrl=item.url;body.append(watch);
  article.append(pic,body);wrapper.append(article);return wrapper;
 }
 if(!document.getElementById('kjt-sp-style')){const st=document.createElement('style');st.id='kjt-sp-style';st.textContent='.kjt-sp-badge{position:absolute;top:.6rem;left:.6rem;padding:.15rem .6rem;border-radius:999px;background:#f4c430;color:#3e093f;font:800 .72rem/1.4 system-ui,sans-serif;letter-spacing:.06em;text-transform:uppercase;box-shadow:0 2px 8px rgba(0,0,0,.25)}';document.head.append(st)}
 /* "Load more" now opens the whole channel */
 controls.forEach(b=>{b.textContent='All videos on YouTube ↗';b.disabled=false;b.addEventListener('click',e=>{e.preventDefault();e.stopImmediatePropagation();if(config.channelUrl)window.open(config.channelUrl,'_blank','noopener')},true)});
 fetch(config.endpoint,{credentials:'same-origin'}).then(r=>r.ok?r.json():[]).then(items=>{
  if(!Array.isArray(items)||!items.length)return;
  const latest=items.filter(i=>i&&/^[A-Za-z0-9_-]{11}$/.test(i.id));if(!latest.length)return;
  const seen=new Set(latest.map(i=>i.id));
  const frag=document.createDocumentFragment();
  latest.forEach((i,k)=>frag.append(card(i,k===0?'Latest':(fresh(i.published)?'New':''))));
  saved.filter(v=>!seen.has(v.id)).forEach(v=>frag.append(card(v,'')));
  rail.replaceChildren(frag);rail.scrollLeft=0;
  rail.dispatchEvent(new Event('scroll'));
 }).catch(()=>{});
 document.addEventListener('click',e=>{
  const button=e.target.closest('[data-kjt-feed-url]');if(!button)return;
  const url=button.dataset.kjtFeedUrl;
  try{const u=new URL(url);if(!['youtube.com','www.youtube.com'].includes(u.hostname))return;const id=u.searchParams.get('v');if(!/^[A-Za-z0-9_-]{11}$/.test(id))return;
   const modal=document.getElementById('kjt331-player');const frame=modal?.querySelector('iframe');if(!frame)return;
   e.preventDefault();e.stopImmediatePropagation();frame.src='https://www.youtube-nocookie.com/embed/'+id+'?autoplay=1&rel=0';modal.classList.add('open');document.body.style.overflow='hidden';
  }catch(_){}
 },true);
})();
