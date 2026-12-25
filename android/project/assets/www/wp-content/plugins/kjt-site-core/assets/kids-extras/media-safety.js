/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT media safety \u2014 Site Core 5.1.0
   When a video player opens a YouTube video, check that the device is online
   and YouTube can be reached. If not, show a calm message over the player
   instead of a broken frame. Videos from this site's own Media Library are
   never affected. */
(function () {
  'use strict';
  var MSG = 'This video can\u2019t play right now. Please check the internet connection, or try again a little later. \ud83d\udc9b';
  var CHECK = 'https://www.youtube-nocookie.com/favicon.ico';
  var checking = new WeakMap();

  function isYouTube(src) { return /^https?:\/\/(www\.)?(youtube(-nocookie)?\.com|youtu\.be)\//i.test(src || ''); }

  function reachable() {
    if (navigator.onLine === false) return Promise.resolve(false);
    return new Promise(function (resolve) {
      var done = false, t = setTimeout(function () { if (!done) { done = true; resolve(false); } }, 7000);
      fetch(CHECK + '?_=' + Date.now(), { mode: 'no-cors', cache: 'no-store' })
        .then(function () { if (!done) { done = true; clearTimeout(t); resolve(true); } })
        .catch(function () { if (!done) { done = true; clearTimeout(t); resolve(false); } });
    });
  }

  function clear(frame) {
    var box = frame.parentElement; if (!box) return;
    var old = box.querySelector(':scope > .kjt-video-msg'); if (old) old.remove();
  }

  function show(frame) {
    var box = frame.parentElement; if (!box) return;
    clear(frame);
    if (getComputedStyle(box).position === 'static') box.style.position = 'relative';
    var m = document.createElement('div');
    m.className = 'kjt-video-msg';
    m.setAttribute('role', 'status');
    m.style.cssText = 'position:absolute;inset:0;z-index:5;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:14px;padding:24px;text-align:center;background:#3E093F;color:#fff;font:600 1.05rem/1.6 system-ui,sans-serif';
    var icon = document.createElement('div'); icon.textContent = '\ud83d\udcfa'; icon.style.fontSize = '2.6rem';
    var text = document.createElement('p'); text.textContent = MSG; text.style.cssText = 'margin:0;max-width:30rem';
    var retry = document.createElement('button'); retry.type = 'button'; retry.textContent = 'Try again';
    retry.style.cssText = 'border:0;border-radius:999px;padding:10px 20px;background:#F3C548;color:#3E093F;font:700 1rem system-ui,sans-serif;cursor:pointer';
    retry.addEventListener('click', function () { var s = frame.getAttribute('src'); checking.delete(frame); clear(frame); frame.setAttribute('src', 'about:blank'); setTimeout(function () { frame.setAttribute('src', s); }, 50); });
    m.appendChild(icon); m.appendChild(text); m.appendChild(retry);
    box.appendChild(m);
  }

  function inspect(frame) {
    var src = frame.getAttribute('src') || '';
    if (!isYouTube(src)) { clear(frame); return; }
    if (checking.get(frame) === src) return;
    checking.set(frame, src);
    reachable().then(function (ok) {
      if (frame.getAttribute('src') !== src) return;
      if (ok) clear(frame); else show(frame);
    });
  }

  function scan(root) { (root.querySelectorAll ? root.querySelectorAll('iframe') : []).forEach(inspect); if (root.tagName === 'IFRAME') inspect(root); }

  new MutationObserver(function (list) {
    list.forEach(function (m) {
      if (m.type === 'attributes' && m.target.tagName === 'IFRAME') inspect(m.target);
      m.addedNodes && m.addedNodes.forEach(function (n) { if (n.nodeType === 1 && (n.tagName === 'IFRAME' || (n.getElementsByTagName && n.getElementsByTagName('iframe').length))) scan(n); }); /* 7.16.1: only where there is a player (cheaper while a page is translated) */
    });
  }).observe(document.documentElement, { subtree: true, childList: true, attributes: true, attributeFilter: ['src'] });

  document.addEventListener('DOMContentLoaded', function () { scan(document); });
})();
