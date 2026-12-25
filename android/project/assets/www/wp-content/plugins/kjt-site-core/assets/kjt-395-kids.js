/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
(function(){
 'use strict';
 const cfg=window.KJT395KIDS||{},languages=Object.keys(cfg.playlists||{});
 function videoId(raw){try{const u=new URL(raw);return u.searchParams.get('v')||u.pathname.match(/^\/(?:embed|shorts)\/([^/]+)/)?.[1]||u.pathname.split('/').pop()}catch(_){return ''}}
 function start(){
  const modal=document.getElementById('kjt331-player'),frame=modal?.querySelector('iframe');
  function play(raw){
   try{const u=new URL(raw);if(!['youtube.com','www.youtube.com','youtube-nocookie.com'].includes(u.hostname))return;
    const list=u.searchParams.get('list');const id=videoId(raw);
    if(!/^[A-Za-z0-9_-]{11}$/.test(id||''))return;
    if(!frame){location.href=raw;return}
    frame.src='https://www.youtube-nocookie.com/embed/'+id+'?autoplay=1&rel=0'+(list?'&list='+encodeURIComponent(list):'');
    modal.classList.add('open');document.body.style.overflow='hidden';
   }catch(_){}
  }
  function fullPlaylist(list){if(!/^PL[A-Za-z0-9_-]{10,64}$/.test(list))return;
   if(frame){frame.src='https://www.youtube-nocookie.com/embed/videoseries?list='+encodeURIComponent(list)+'&rel=0';modal.classList.add('open');document.body.style.overflow='hidden'}
   else location.href='https://www.youtube.com/playlist?list='+encodeURIComponent(list);
  }
  function card(item){
   const wrap=document.createElement('div');wrap.className='w-[min(82vw,22rem)] shrink-0 snap-start sm:w-[20rem] lg:w-[22rem]';
   const article=document.createElement('article');article.className='group border-line hover:border-teal flex h-full flex-col overflow-hidden rounded-2xl border bg-white shadow-[0_14px_34px_rgba(62,9,63,0.08)]';
   const button=document.createElement('button');button.type='button';button.className='bg-purple-deep relative block aspect-video w-full overflow-hidden text-left';button.setAttribute('aria-label','Play '+item.title+' on this page');button.dataset.kjtKidsPlaylistUrl=item.url;
   const img=document.createElement('img');img.src=item.image;img.alt='';img.loading='lazy';img.className='absolute inset-0 h-full w-full object-cover';
   const playIcon=document.createElement('span');playIcon.className='bg-yellow text-purple-deep absolute bottom-3 left-3 inline-flex size-10 items-center justify-center rounded-full text-xl';playIcon.textContent='▶';button.append(img,playIcon);
   const body=document.createElement('div');body.className='flex flex-1 flex-col p-4';const title=document.createElement('h3');title.className='font-display text-purple-deep text-xl leading-tight';title.textContent=item.title;
   const watch=document.createElement('button');watch.type='button';watch.textContent='Watch video here';watch.className='text-teal mt-auto pt-4 text-left text-xs font-bold';watch.dataset.kjtKidsPlaylistUrl=item.url;
   body.append(title,watch);article.append(button,body);wrap.append(article);return wrap;
  }
  document.addEventListener('click',e=>{const button=e.target.closest('[data-kjt-kids-playlist-url]');if(!button)return;e.preventDefault();e.stopImmediatePropagation();play(button.dataset.kjtKidsPlaylistUrl)},true);
  for(const lang of languages){
   const section=document.getElementById(lang),rail=section?.querySelector('.video-rail');if(!section||!rail)continue;
   /* 7.8.10: no playlist for this language yet (Spanish): no "Load more" */
   if(!/^PL[A-Za-z0-9_-]{10,64}$/.test(cfg.playlists[lang]||''))continue;
   const controls=[...section.querySelectorAll('button')].filter(b=>/load more/i.test(b.textContent||'') || b.dataset.kjtKidsMore==='1');
   if(!controls.length){
    const control=document.createElement('button');control.type='button';control.dataset.kjtKidsMore='1';control.textContent='Load more';
    control.className='border-purple-deep text-purple-deep hover:bg-purple-deep hover:text-white inline-flex items-center gap-1.5 rounded-full border-2 bg-white px-3 py-2 text-xs font-bold transition';
    const row=section.querySelector('div:is([aria-label^="Scroll Superbook"],[data-kjt-en-label^="Scroll Superbook"])'),right=row?.querySelector('button:is([aria-label$=" right"],[data-kjt-en-label$=" right"])');
    if(row&&right){row.insertBefore(control,right);row.classList.remove('hidden');row.classList.add('flex');}
    else {const wrapper=document.createElement('div');wrapper.className='mt-5 flex justify-center';wrapper.append(control);rail.parentNode.append(wrapper)}
    controls.push(control)}
   const playlist=cfg.playlists[lang];let queue=null,position=0,busy=false,complete=false;
   const known=new Set((window.KJT381?.kids||[]).filter(v=>v.section===lang).map(v=>videoId(v.url)));
   function labels(text,disabled){controls.forEach(b=>{b.textContent=text;b.disabled=disabled})}
   async function more(){
    if(complete){fullPlaylist(playlist);return}
    if(busy)return;busy=true;labels('Loading…',true);
    try{
     if(!queue){const built=cfg.bundled?.[lang];
      if(built?.length)queue=built.filter(v=>Array.isArray(v)&&v.length===2&&/^[A-Za-z0-9_-]{11}$/.test(v[0])&&!known.has(v[0])).map(([id,title])=>({id,title,url:'https://www.youtube.com/watch?v='+id+'&list='+playlist,image:(window.KJT_THUMB?window.KJT_THUMB(id):'https://i.ytimg.com/vi/'+id+'/hqdefault.jpg')}));
      else {const response=await fetch(cfg.endpoint+'?language='+encodeURIComponent(lang),{credentials:'same-origin'});if(!response.ok)throw Error('Feed unavailable');const data=await response.json();queue=(data.videos||[]).filter(v=>v.id&&v.url&&!known.has(v.id));}}

     const next=queue.slice(position,position+4);position+=next.length;
     for(const item of next)rail.append(card(item));
     if(next.length)rail.scrollTo({left:rail.scrollWidth,behavior:'smooth'});
     if(position>=queue.length){complete=true;labels('Open full playlist',false)}else labels('Load more',false);
    }catch(_){complete=true;labels('Open full playlist',false);fullPlaylist(playlist)}
    finally{busy=false}
   }
   controls.forEach(b=>b.addEventListener('click',e=>{e.preventDefault();e.stopImmediatePropagation();more()},true));
  }
 }
 if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',start,{once:true});else start();
})();
