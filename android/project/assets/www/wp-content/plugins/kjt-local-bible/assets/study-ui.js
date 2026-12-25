/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Local Bible - Sign in & backup controls (3.8.2, moved in 4.1.5)
   Opens and closes the panels under the Sign in & backup bar (Sign in, Backup &
   restore, Kids Corner reading, Email, Study key, Delete), one at a time.
   4.1.5: the bar sits above My Reading Journey and My Bible study. A link with
   ?kjtb_open=kids-reading (from Kids Corner) opens the Kids Corner reading panel;
   "Sign in first" remembers that wish and opens it again after signing in. */
(function () {
  'use strict';
  var zone = document.getElementById('kjtb-account-zone') || document.getElementById('kjtb-study'); if (!zone) return;
  var buttons = [].slice.call(zone.querySelectorAll('[data-kjtb-toggle]'));
  function set(btn, open) {
    var box = document.getElementById(btn.getAttribute('data-kjtb-toggle')); if (!box) return;
    box.hidden = !open; btn.setAttribute('aria-expanded', open ? 'true' : 'false'); btn.classList.toggle('is-open', open);
  }
  buttons.forEach(function (btn) {
    btn.setAttribute('aria-controls', btn.getAttribute('data-kjtb-toggle'));
    btn.addEventListener('click', function () {
      var opening = btn.getAttribute('aria-expanded') !== 'true';
      buttons.forEach(function (b) { set(b, b === btn ? opening : false); });
      if (opening) { var box = document.getElementById(btn.getAttribute('data-kjtb-toggle')); var f = box && box.querySelector('input,button,summary'); if (f) setTimeout(function () { f.focus({ preventScroll: true }); }, 30); }
    });
    if (btn.getAttribute('aria-expanded') === 'true') set(btn, true);
  });
  function openPanel(id) {
    var btn = zone.querySelector('[data-kjtb-toggle="' + id + '"]'); if (!btn) return false;
    if (btn.getAttribute('aria-expanded') !== 'true') btn.click();
    setTimeout(function () { zone.scrollIntoView({ behavior: 'smooth', block: 'start' }); }, 60);
    return true;
  }
  var THEN = 'kjtb_then';
  function wish() { try { var w = JSON.parse(localStorage.getItem(THEN)); return w && w.v && Date.now() - w.t < 3600000 ? w.v : ''; } catch (e) { return ''; } }
  zone.addEventListener('click', function (e) {
    var b = e.target.closest && e.target.closest('[data-kjtb-pilgrim-signin]'); if (!b) return;
    try { localStorage.setItem(THEN, JSON.stringify({ v: 'kids-reading', t: Date.now() })); } catch (x) {}
    /* 4.9.14: signing in happens on My KJT, which brings the reader back here */
    var go = zone.querySelector('a.kjtb-top-btn--main'); if (go) location.href = go.href; else openPanel('kjtb-account-panel');
  });
  var signedIn = !!((window.KJTB_STUDY && window.KJTB_STUDY.signedIn) || zone.querySelector('.kjtb-who'));
  var asked = '';
  /* 4.9.12: links from My KJT: ?kjtb_open=study|journey|<panel id>, with &kjtb_tag= or &kjtb_pad= */
  try { var u = new URL(location.href); asked = u.searchParams.get('kjtb_open') || ''; window.KJTB_ASKED = asked; window.KJTB_ASK_TAG = u.searchParams.get('kjtb_tag') || ''; window.KJTB_ASK_PAD = u.searchParams.get('kjtb_pad') || '';
    /* 4.17.1: also left as a note for panels.js, so the order in which a cache plugin runs the scripts does not matter */
    if (asked === 'study' || asked === 'journey' || asked === 'dict') { try { sessionStorage.setItem('kjtb_ask', JSON.stringify({ w: asked, t: Date.now() })); } catch (x) {} }
    if (asked || window.KJTB_ASK_TAG || window.KJTB_ASK_PAD) { ['kjtb_open', 'kjtb_tag', 'kjtb_pad'].forEach(function (k) { u.searchParams.delete(k); }); history.replaceState(null, '', u.pathname + u.search + u.hash); } } catch (e) {}
  if (!asked && location.hash === '#kjtb-kids-reading') asked = 'kids-reading';
  /* 4.9.13: from My KJT: open the panel, and bring it into view once the Bible has loaded (the
     page can still move while it loads), unless the reader starts scrolling first */
  function bringIn(id) {
    var stop = false; ['wheel', 'touchstart', 'keydown', 'mousedown'].forEach(function (ev) { window.addEventListener(ev, function () { stop = true; }, { passive: true, once: true }); });
    [80, 400, 900, 1600, 2600, 4000].forEach(function (t) { setTimeout(function () { if (stop) return; var b = document.getElementById(id); if (!b || b.hidden) return; var top = b.getBoundingClientRect().top + window.pageYOffset - 90; if (Math.abs(window.pageYOffset - top) > 40) window.scrollTo({ top: Math.max(0, top), behavior: t < 500 ? 'auto' : 'smooth' }); }, t); });
  }
  if (/^kjtb-[a-z]+-panel$/.test(asked) && zone.querySelector('[data-kjtb-toggle="' + asked + '"]')) { setTimeout(function () { openPanel(asked); bringIn(asked); }, 0); }
  else if (asked === 'kids-reading') { setTimeout(function () { openPanel('kjtb-pilgrim-panel'); }, 0); }
  else if (signedIn && wish() === 'kids-reading') { try { localStorage.removeItem(THEN); } catch (e) {} setTimeout(function () { openPanel('kjtb-pilgrim-panel'); }, 0); }
})();

/* KJT Local Bible - the passage in focus (3.9.9)
   Shows the passage that "Bookmark this passage" and "Share this passage" will
   use (e.g. "Genesis 2:22–24") next to the My Bible study title and beside those
   buttons, and outlines those verses in the reader while the buttons are
   pointed at or focused. */
(function () {
  'use strict';
  var panel = document.getElementById('kjtb-study'), reader = document.getElementById('kjtb-reader'); if (!panel || !reader) return;
  var $ = function (id) { return document.getElementById(id); };
  var refEl = $('kjtb-st-ref'), chip = $('kjtb-target-chip');
  function range() {
    var c = +($('kjtb-chapter') || {}).value || 0, v = +($('kjtb-verse') || {}).value || 0, to = +(($('kjtb-verse-to') || {}).value) || 0;
    return { c: c, v: v, to: to > v && v > 0 ? to : 0 };
  }
  function text() {
    var b = $('kjtb-book'), r = range(); if (!b || !r.c) return '';
    var name = b.selectedOptions[0] ? b.selectedOptions[0].text : b.value;
    return name + ' ' + r.c + (r.v ? ':' + r.v + (r.to ? '\u2013' + r.to : '') : '');
  }
  function update() {
    var t = text();
    if (refEl) { refEl.textContent = t; refEl.hidden = !t; }
    if (chip) { chip.textContent = t ? '\uD83D\uDCD6 ' + t : ''; chip.hidden = !t; }
  }
  function verses() {
    var r = range(); return [].slice.call(reader.querySelectorAll('p[data-v]')).filter(function (p) {
      if (+p.dataset.c !== r.c) return false; var v = +p.dataset.v;
      if (!r.v) return true; return r.to ? v >= r.v && v <= r.to : v === r.v;
    });
  }
  function mark(on) { [].slice.call(reader.querySelectorAll('p.kjtb-target')).forEach(function (p) { p.classList.remove('kjtb-target'); }); if (on) verses().forEach(function (p) { p.classList.add('kjtb-target'); }); }
  ['kjtb-study-save', 'kjtb-study-share', 'kjtb-target-chip'].forEach(function (id) {
    var b = $(id); if (!b) return;
    ['mouseenter', 'focus'].forEach(function (ev) { b.addEventListener(ev, function () { mark(true); }); });
    ['mouseleave', 'blur'].forEach(function (ev) { b.addEventListener(ev, function () { mark(false); }); });
  });
  ['kjtb-book', 'kjtb-chapter', 'kjtb-verse', 'kjtb-verse-to', 'kjtb-translation'].forEach(function (id) { var x = $(id); if (x) x.addEventListener('change', function () { setTimeout(update, 0); }); });
  window.addEventListener('hashchange', function () { setTimeout(update, 300); });
  new MutationObserver(function () { update(); }).observe(reader, { childList: true });
  update();
})();

/* KJT Local Bible - chapter buttons snap back up to the new chapter (3.9.9)
   The reader's own scroll starts before the new chapter is drawn and can be
   cancelled by it; this scrolls once the new chapter has appeared. */
(function () {
  'use strict';
  var reader = document.getElementById('kjtb-reader'), reading = document.querySelector('.kjtb .kjtb-reading'); if (!reader || !reading) return;
  var pending = 0;
  document.addEventListener('click', function (e) { var b = e.target.closest && e.target.closest('[data-kjtb-step]'); if (b && !b.disabled) pending = Date.now(); }, true);
  new MutationObserver(function () {
    if (!pending || Date.now() - pending > 8000) return; pending = 0;
    requestAnimationFrame(function () { reading.scrollIntoView({ behavior: 'smooth', block: 'start' }); });
  }).observe(reader, { childList: true });
})();

/* KJT Local Bible - sections open downwards from their title (4.0.2)
   Browsers keep "something on screen" still while content changes (scroll
   anchoring). With a section's title near the top of the screen, the browser
   could anchor to content below the section, so opening it pushed the page
   down to the section's end. While a section opens or closes on the Bible page,
   that anchoring is paused, so the title stays where it was. */
(function () {
  'use strict';
  var root = document.querySelector('.kjtb'); if (!root) return;
  var timer = 0;
  function pause() {
    document.documentElement.style.overflowAnchor = 'none'; document.body.style.overflowAnchor = 'none';
    clearTimeout(timer); timer = setTimeout(function () { document.documentElement.style.overflowAnchor = ''; document.body.style.overflowAnchor = ''; }, 1500);
  }
  /* keep the tapped title where it was (the phone layout moves an opened section up) */
  function hold(el) {
    var before = el.getBoundingClientRect().top;
    /* 4.3.1: not when the section opened full screen (its title is then hidden) */
    var fix = function () { if (!el.getClientRects().length || el.closest('.kjtb-full') || document.documentElement.classList.contains('kjtb-full-on')) return; var now = el.getBoundingClientRect().top, d = now - before; if (Math.abs(d) > 2) window.scrollBy(0, d); };
    requestAnimationFrame(function () { requestAnimationFrame(fix); }); setTimeout(fix, 250);
  }
  root.addEventListener('click', function (e) { var t = e.target.closest && e.target.closest('summary,[data-kjtb-toggle],.kjtb-pilgrim-btn'); if (t) { pause(); hold(t); } }, true);
  root.addEventListener('keydown', function (e) { if ((e.key === 'Enter' || e.key === ' ') && e.target.closest && e.target.closest('summary')) pause(); }, true);
})();
