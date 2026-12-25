/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
(function () {
  'use strict';

  const data = window.KJT381 || {};
  const normalize = value => {
    const decoder = document.createElement('textarea');
    decoder.innerHTML = String(value || '');
    return decoder.value.normalize('NFKC').replace(/\s+/g, ' ').trim().toLocaleLowerCase();
  };

  function railFor(button) {
    const section = button.closest('section,[id]');
    if (!section) return null;
    return /tools/i.test((button.getAttribute('data-kjt-en-label')||button.getAttribute('aria-label')) || '')
      ? section.querySelector(':is([aria-label="Scrollable tool list"],[data-kjt-en-label="Scrollable tool list"])')
      : section.querySelector('.video-rail,.audio-rail,.bfp-card-row,.overflow-x-auto');
  }

  function wireRails() {
    document.addEventListener('click', event => {
      const button = event.target.closest('button[aria-label]');
      if (!button) return;
      const label = (button.getAttribute('data-kjt-en-label')||button.getAttribute('aria-label')) || '';
      if (!/^(scroll .+ (left|right)|show (previous|next) tools)$/i.test(label)) return;
      const rail = railFor(button);
      if (!rail) return;
      button.dataset.kjt381Wired = '1';
      const direction = /left|previous/i.test(label) ? -1 : 1;
      event.preventDefault();
      event.stopPropagation();
      const step = Math.max(280, Math.round(rail.clientWidth * 0.82));
      const max = rail.scrollWidth - rail.clientWidth;
      /* 7.7.10: right-to-left rows count their scroll position below zero */
      const rtl = getComputedStyle(rail).direction === 'rtl';
      const target = rtl ? Math.min(0, Math.max(-max, rail.scrollLeft + direction * step)) : Math.max(0, Math.min(max, rail.scrollLeft + direction * step));
      rail.scrollTo({left: target, behavior: 'instant'});
      setTimeout(syncArrows, 60);
    }, true);
  }

  /* 7.7.10: each row's left/right arrows are switched on and off from where the row really is.
     (They could stay switched off - dimmed, not working - when a row was first drawn while
     hidden, for example in Kids Corner before an activity was opened, or before "Load more".) */
  const ARROW = /^(scroll .+ (left|right)|show (previous|next) tools)$/i;
  let syncing = false;
  function syncArrows() {
    syncing = true;
    document.querySelectorAll('button[aria-label]').forEach(button => {
      const label = (button.getAttribute('data-kjt-en-label')||button.getAttribute('aria-label')) || '';
      if (!ARROW.test(label)) return;
      const rail = railFor(button);
      if (!rail || !rail.clientWidth) return;
      const max = rail.scrollWidth - rail.clientWidth, pos = Math.abs(rail.scrollLeft);
      const back = /left|previous/i.test(label) !== (getComputedStyle(rail).direction === 'rtl');
      const off = max <= 2 ? true : (back ? pos <= 2 : pos >= max - 2);
      if (button.disabled !== off) button.disabled = off;
      /* a row with nothing to scroll (one card, or all cards fit): no arrows at all */
      const box = button.parentElement; if (box) box.style.visibility = max <= 2 ? 'hidden' : '';
    });
    syncing = false;
  }
  function watchArrows() {
    let t = 0; const soon = () => { clearTimeout(t); t = setTimeout(syncArrows, 120); };
    document.addEventListener('scroll', soon, true);
    window.addEventListener('resize', soon);
    window.addEventListener('load', soon);
    window.addEventListener('hashchange', () => setTimeout(syncArrows, 300));
    document.addEventListener('click', () => setTimeout(syncArrows, 400));
    if (window.ResizeObserver) { const ro = new ResizeObserver(soon); document.querySelectorAll('.video-rail,.audio-rail,.bfp-card-row,:is([aria-label="Scrollable tool list"],[data-kjt-en-label="Scrollable tool list"])').forEach(r => { ro.observe(r); }); }
    if (window.MutationObserver) {
      new MutationObserver(list => { if (!syncing && list.some(m => m.type === 'attributes' || m.addedNodes.length)) soon(); })
        .observe(document.body, { subtree: true, attributes: true, attributeFilter: ['disabled'], childList: true });
    }
    syncArrows(); setTimeout(syncArrows, 800);
  }

  function embed(raw) {
    try {
      const url = new URL(raw, location.href);
      const host = url.hostname.replace(/^www\./, '').toLowerCase();
      if (host === 'player.vimeo.com' && /^\/video\/\d+$/.test(url.pathname)) return url.href;
      /* 7.43.0: also vimeo.com/123/privatehash, and ordinary Odysee page addresses */
      const vm = host === 'vimeo.com' && url.pathname.match(/^\/(\d+)(?:\/([0-9a-f]+))?\/?$/);
      if (vm) return 'https://player.vimeo.com/video/' + vm[1] + (vm[2] ? '?h=' + vm[2] : '');
      if (host === 'odysee.com' && url.pathname.startsWith('/$/embed/')) return url.href;
      if (host === 'odysee.com' && /^\/@[^/]+\/[^/]+/.test(url.pathname)) return 'https://odysee.com/$/embed' + url.pathname;
      if (!['youtube.com', 'm.youtube.com', 'youtube-nocookie.com', 'youtu.be'].includes(host)) return '';
      // A supplied playlist remains a playlist, including Superbook and Fr Spyridon.
      const list = url.searchParams.get('list');
      if (list) return 'https://www.youtube-nocookie.com/embed/videoseries?list=' + encodeURIComponent(list);
      const video = host === 'youtu.be' ? url.pathname.split('/')[1] :
        url.searchParams.get('v') || url.pathname.match(/^\/(?:shorts|embed)\/([^/]+)/)?.[1];
      return video ? 'https://www.youtube-nocookie.com/embed/' + encodeURIComponent(video) : '';
    } catch (_) { return ''; }
  }

  function itemFor(button) {
    const section = button.closest('section[id]');
    const group = section?.id;
    const isKids = button.hasAttribute('data-kjt-kids-video-index');
    const index = Number(button.getAttribute(isKids ? 'data-kjt-kids-video-index' : 'data-kjt-video-index'));
    if (!Number.isInteger(index) || index < 1) return null;
    const list = isKids ? data.kids : data.videos;
    const item = list?.[index - 1];
    if (!item || item.section !== group) return null;
    // For Videos, a heading match protects against changed card order. Kids titles
    // were rewritten in the exported fragment, so section plus position is used.
    if (!isKids && normalize(button.closest('article')?.querySelector('h3')?.textContent) !== normalize(item.title)) return null;
    return item;
  }

  function wirePlayer() {
    /* 7.43.0: started by the page's own video list, not by its address. The Videos page moved
       from /library/videos/ to /explore/videos/, and the player never started there. */
    if (!(data.videos && data.videos.length) && !(data.kids && data.kids.length)) return;
    let modal = document.getElementById('kjt331-player');
    if (!modal) {
      modal = document.createElement('div');
      modal.id = 'kjt331-player';
      modal.innerHTML = '<div class="shell"><button type="button" class="close" aria-label="Close video">Close</button><div class="screen"><iframe title="Video player" allow="autoplay; encrypted-media; picture-in-picture; fullscreen" allowfullscreen></iframe></div></div>';
      document.body.appendChild(modal);
    }
    const shell=modal.querySelector('.shell');
    const dock=document.createElement('button');dock.type='button';dock.className='kjt-dock-button';dock.textContent='Continue browsing ↘';dock.setAttribute('aria-label','Keep video playing while browsing');
    const undock=document.createElement('button');undock.type='button';undock.className='kjt-undock-button';undock.textContent='Expand';undock.hidden=true;
    shell.append(dock,undock);
    const floating=on=>{modal.classList.toggle('kjt-docked',on);undock.hidden=!on;document.body.style.overflow=on?'':'hidden'};
    dock.addEventListener('click',()=>floating(true));undock.addEventListener('click',()=>floating(false));
    const frame = modal.querySelector('iframe');
    const close = () => { modal.classList.remove('open','kjt-docked'); undock.hidden=true; frame.removeAttribute('src'); document.body.style.overflow = ''; };
    modal.querySelector('.close').addEventListener('click', close);
    modal.addEventListener('click', event => { if (event.target === modal) close(); });
    document.addEventListener('click', event => {
      const button = event.target.closest('[data-kjt-video-index],[data-kjt-kids-video-index]');
      if (!button) return;
      const item = itemFor(button), src = item?.url ? embed(item.url) : '';
      if (!src && item?.url && /^https:\/\/www\.jesusfilm\.org\/watch\/jesus\.html\//.test(item.url)) {
        event.preventDefault(); event.stopImmediatePropagation(); window.open(item.url, '_blank', 'noopener,noreferrer'); return;
      }
      if (!src) return;
      event.preventDefault();
      event.stopImmediatePropagation();
      frame.src = src + (src.includes('?') ? '&' : '?') + 'autoplay=1&rel=0';
      modal.classList.add('open');
      floating(false);
    }, true);
    document.addEventListener('keydown', event => { if (event.key === 'Escape' && modal.classList.contains('open')) close(); });
  }

  function start() { wireRails(); watchArrows(); wirePlayer(); }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', start, {once: true});
  else start();
})();
