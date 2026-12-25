/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
(function(){
 'use strict';
 const urls=window.KJT395MUSIC||[],thumbs=window.KJT395MUSIC_THUMBS||[];
 function videoId(raw){try{const u=new URL(raw);if(!['youtube.com','www.youtube.com','m.youtube.com','youtu.be'].includes(u.hostname))return '';const id=u.hostname==='youtu.be'?u.pathname.slice(1):u.searchParams.get('v')||u.pathname.match(/^\/embed\/([\w-]+)/)?.[1];return /^[A-Za-z0-9_-]{11}$/.test(id||'')?id:''}catch(_){return ''}}
 function start(){
  const cards=[...document.querySelectorAll('#fear-not article')];if(!cards.length)return;
  cards.forEach((card,index)=>{
   const id=videoId(urls[index]);if(!id)return;
   const button=card.querySelector('button:is([aria-label^="Play "],[data-kjt-en-label^="Play "])');if(!button)return;
   const image=document.createElement('img');image.src=thumbs[index]||(window.KJT_THUMB?window.KJT_THUMB(id):'https://i.ytimg.com/vi/'+id+'/hqdefault.jpg');
   image.alt='';image.loading='lazy';image.decoding='async';image.className='absolute inset-0 h-full w-full object-cover';
   /* 7.42.0: the page may already hold a stand-in picture for this card (added by
      includes/media-pictures.php); the real picture takes its place instead of
      going underneath it. A placeholder stays only if the real picture fails. */
   const old=button.querySelector('img[data-kjt-added-picture]');
   if(old){image.addEventListener('error',()=>{if(!image.dataset.kjtFallback){image.dataset.kjtFallback='1';image.src='https://i.ytimg.com/vi/'+id+'/hqdefault.jpg'}else{image.replaceWith(old)}});old.replaceWith(image)}
   else button.prepend(image);
  });
  let modal=document.getElementById('kjt395-music-player');
  if(!modal){modal=document.createElement('div');modal.id='kjt395-music-player';modal.innerHTML='<div class="shell"><button type="button" class="close" aria-label="Close music video">Close</button><div class="screen"><iframe title="Break Free music video" allow="autoplay; encrypted-media; picture-in-picture; fullscreen" allowfullscreen></iframe></div></div>';document.body.append(modal)}
  const frame=modal.querySelector('iframe');
  function close(){frame.removeAttribute('src');modal.classList.remove('open');document.body.style.overflow=''}
  modal.querySelector('.close').addEventListener('click',close);
  modal.addEventListener('click',e=>{if(e.target===modal)close()});
  document.addEventListener('keydown',e=>{if(e.key==='Escape'&&modal.classList.contains('open'))close()});
  document.addEventListener('click',e=>{
   const btn=e.target.closest('#fear-not article button');if(!btn)return;
   const card=btn.closest('article');const index=cards.indexOf(card);if(index<0)return;
   const id=videoId(urls[index]);if(!id)return;
   e.preventDefault();e.stopImmediatePropagation();
   frame.src='https://www.youtube-nocookie.com/embed/'+id+'?autoplay=1&rel=0';
   modal.classList.add('open');document.body.style.overflow='hidden';
  },true);
 }
 if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',start,{once:true});else start();
})();
