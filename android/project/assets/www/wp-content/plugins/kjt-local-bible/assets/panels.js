/* KJT Local Bible - My Reading Journey and My Bible study open full screen (4.3.0, 4.3.1;
   4.14.0: together, as Bible Study Journey, and Today's readings too)
   Like the activities in Kids Corner: tapping one of the two cards shows only
   that section, over the whole screen, with a bar at the top holding its name
   and a Close button. Close, the Esc key or the phone's Back button returns
   to the Bible page exactly where it was. Opening a passage from either
   section (a bookmark, today's reading...) closes it and shows the reader.
   Without JavaScript the sections still open in the page as before. */
(function () {
  'use strict';
  var root = document.querySelector('.kjtb'); if (!root) return;
  /* 4.14.0: Bible Study Journey (#kjtb-sj) holds My Reading Journey and My Bible study, shown one at a
     time with two tabs; it opens full screen, like Today's readings (#kjtb-lect-panel) and Read without internet. */
  var sj = document.getElementById('kjtb-sj');
  /* 4.31.0: the site's carousel script (KJT Site Core) took the side window's sideways-scrolling tab row for a
     carousel and the Bible's Previous/Next chapter buttons for its arrows, so they scrolled the tabs instead of
     changing the chapter. These are not carousels: they are marked as already handled. */
  function notRail() {
    [].forEach.call(root.querySelectorAll('.kjtb-sj__tabs,.kjtb-lis__grid,#kjtb-compare-options'), function (x) { x.dataset.kjtRailBound = '1'; });
    [].forEach.call(document.querySelectorAll('[data-kjtb-step],.kjtb-lis button,.kjtb-mini button'), function (b) { b.dataset.kjtThemeRailWired = '1'; });
  }
  notRail(); document.addEventListener('DOMContentLoaded', notRail); window.KJTB_NOT_RAIL = notRail;
  /* 4.19.0: Bible Study Journey can stay open beside the Bible, so you read and work on your bookmarks at the same time:
     on a computer docked at the side (the default; drag its edge to make it wider), or floating (drag its bar, resize
     from its corner), or full screen; on a phone as a sheet over the lower part of the screen (pull it up or down),
     or full screen. "Own window" opens it in a window of its own (for a second screen); the two windows stay in step.
     The choice is remembered on this device. */
  var SOLO = false; try { SOLO = new URL(location.href).searchParams.get('kjtb_solo') === '1'; } catch (e) {}
  if (SOLO) { window.KJTB_SOLO = true; document.documentElement.classList.add('kjtb-solo'); }
  var WKEY = 'kjtb_sj_win';
  function wide() { return window.matchMedia('(min-width: 900px)').matches; }
  function winGet() { var w = {}; try { w = JSON.parse(localStorage.getItem(WKEY) || '{}') || {}; } catch (e) {} return w; }
  function winSet(patch) { var w = winGet(); for (var k in patch) w[k] = patch[k]; try { localStorage.setItem(WKEY, JSON.stringify(w)); } catch (e) {} return w; }
  function modeFor(p) {
    if (p !== sj || SOLO) return 'full';
    if (document.documentElement.classList.contains('kjt-app')) return 'full'; /* 4.35.0: the app shows its windows full screen, above its tabs */
    var w = winGet();
    if (wide()) return ['dock', 'float', 'full'].indexOf(w.desk) >= 0 ? w.desk : 'dock';
    return w.phone === 'full' ? 'full' : 'sheet';
  }
  var mode = 'full';
  var ids = sj ? ['kjtb-sj', 'kjtb-lect-panel', 'kjtb-offline', 'kjtb-dict'] : ['kjtb-journey', 'kjtb-study', 'kjtb-offline', 'kjtb-dict'], current = null, scrollY = 0, bar = null;

  function makeBar() {
    bar = document.createElement('div');
    bar.className = 'kjtb-full-bar'; bar.hidden = true;
    bar.innerHTML = '<span class="kjtb-full-title"></span><span class="kjtb-win-modes" role="group" aria-label="Show as"></span><button type="button" class="kjtb-full-close"><span aria-hidden="true">✕</span> <span class="kjtb-full-close-label">Close</span></button>';
    bar.querySelector('.kjtb-full-close').addEventListener('click', function () { close(false); });
    var modes = bar.querySelector('.kjtb-win-modes');
    [['dock', '\u21E5', 'Beside the Bible'], ['float', '\u29C9', 'Floating window'], ['sheet', '\u2B13', 'Over the Bible'], ['full', '\u26F6', 'Full screen'], ['solo', '\u2197', 'Own window']].forEach(function (m) {
      var b = document.createElement('button'); b.type = 'button'; b.className = 'kjtb-win-btn kjtb-win-btn--' + m[0]; b.dataset.mode = m[0];
      b.innerHTML = '<span aria-hidden="true">' + m[1] + '</span> <span class="kjtb-win-btn__l">' + m[2] + '</span>'; b.title = m[2]; b.setAttribute('aria-label', m[2]);
      b.addEventListener('click', function () { setMode(m[0]); }); modes.appendChild(b);
    });
    /* a floating window moves with its bar */
    bar.addEventListener('pointerdown', function (e) {
      if (mode !== 'float' || (e.target.closest && e.target.closest('button'))) return;
      e.preventDefault(); var w = winGet(), x0 = e.clientX, y0 = e.clientY, fx = w.fx || 0, fy = w.fy || 0;
      var move = function (ev) { applyWin({ fx: fx + ev.clientX - x0, fy: fy + ev.clientY - y0 }, true); };
      var up = function () { window.removeEventListener('pointermove', move); window.removeEventListener('pointerup', up); winSet(cur); };
      window.addEventListener('pointermove', move); window.addEventListener('pointerup', up);
    });
    root.appendChild(bar); /* inside .kjtb, so it follows the page language and direction */
  }
  function titleOf(p) {
    var s = p.querySelector('summary strong'); return s ? s.textContent.trim() : '';
  }
  function open(p) {
    if (current === p) return;
    if (current) { var prev = current; current = null; prev.open = false; leave(prev); }
    if (!bar) makeBar();
    current = p; scrollY = window.pageYOffset; memory('manual');
    p.classList.add('kjtb-full'); p.setAttribute('role', 'dialog');
    bar.dataset.panel = p.id; bar.querySelector('.kjtb-full-title').textContent = titleOf(p); bar.hidden = false;
    p.setAttribute('aria-label', titleOf(p));
    p.scrollTop = 0;
    if (p === sj) inner(true);
    setMode(modeFor(p), true);
    setTimeout(function () { var b = bar.querySelector('button'); if (b) b.focus({ preventScroll: true }); }, 30);
    bubbles();
  }
  function leave(p) {
    if (p === sj) inner(false);
    p.classList.remove('kjtb-full', 'kjtb-win--dock', 'kjtb-win--float', 'kjtb-win--sheet', 'kjtb-win--tall'); p.removeAttribute('role'); p.removeAttribute('aria-modal'); p.removeAttribute('aria-label');
    var h = document.documentElement; h.classList.remove('kjtb-win-dock', 'kjtb-win-float', 'kjtb-win-sheet', 'kjtb-win-on'); edge(false);
    if (bar) bar.classList.remove('kjtb-win--dock', 'kjtb-win--float', 'kjtb-win--sheet', 'kjtb-win--tall');
    mode = 'full';
  }
  /* ---------- 4.19.0: the window modes ---------- */
  var cur = {}, edgeEl = null, gripEl = null;
  function clamp(v, a, b) { return Math.max(a, Math.min(b, v)); }
  function applyWin(patch, live) {
    var w = winGet(); for (var k in patch) w[k] = patch[k]; cur = w;
    var h = document.documentElement, vw = window.innerWidth, vh = window.innerHeight;
    var dw = clamp(+w.dw || 430, 320, Math.max(320, Math.round(vw * 0.62)));
    h.style.setProperty('--kjtb-dock-w', dw + 'px');
    var fw = clamp(+w.fw || 460, 320, vw - 16), fh = clamp(+w.fh || Math.round(vh * 0.7), 260, vh - 16);
    var fx = clamp(w.fx == null ? vw - fw - 24 : +w.fx, 8 - fw + 120, vw - 120), fy = clamp(w.fy == null ? 90 : +w.fy, 0, vh - 60);
    w.dw = dw; w.fw = fw; w.fh = fh; w.fx = fx; w.fy = fy;
    h.style.setProperty('--kjtb-fx', fx + 'px'); h.style.setProperty('--kjtb-fy', fy + 'px'); h.style.setProperty('--kjtb-fw', fw + 'px'); h.style.setProperty('--kjtb-fh', fh + 'px');
    if (bar) h.style.setProperty('--kjtb-bar-h', (bar.offsetHeight || 58) + 'px');
    if (!live) winSet(w);
  }
  function edge(on) {
    if (!on) { if (edgeEl) edgeEl.hidden = true; if (gripEl) gripEl.hidden = true; return; }
    if (!edgeEl) {
      edgeEl = document.createElement('div'); edgeEl.className = 'kjtb-win-edge'; edgeEl.setAttribute('aria-hidden', 'true'); edgeEl.title = 'Drag to make it wider or narrower';
      gripEl = document.createElement('div'); gripEl.className = 'kjtb-win-grip'; gripEl.setAttribute('aria-hidden', 'true'); gripEl.title = 'Drag to resize';
      root.appendChild(edgeEl); root.appendChild(gripEl);
      edgeEl.addEventListener('pointerdown', function (e) {
        e.preventDefault(); var rtl = getComputedStyle(sj).direction === 'rtl', x0 = e.clientX, w0 = winGet().dw || 430;
        var move = function (ev) { applyWin({ dw: w0 + (rtl ? ev.clientX - x0 : x0 - ev.clientX) }, true); };
        var up = function () { window.removeEventListener('pointermove', move); window.removeEventListener('pointerup', up); winSet(cur); };
        window.addEventListener('pointermove', move); window.addEventListener('pointerup', up);
      });
      gripEl.addEventListener('pointerdown', function (e) {
        e.preventDefault(); var w = winGet(), x0 = e.clientX, y0 = e.clientY, fw = w.fw, fh = w.fh;
        var move = function (ev) { applyWin({ fw: fw + ev.clientX - x0, fh: fh + ev.clientY - y0 }, true); };
        var up = function () { window.removeEventListener('pointermove', move); window.removeEventListener('pointerup', up); winSet(cur); };
        window.addEventListener('pointermove', move); window.addEventListener('pointerup', up);
      });
      /* the sheet on a phone: tap or pull its bar to make it taller or lower */
      root.addEventListener('pointerdown', function (e) {
        if (mode !== 'sheet' || !bar || !bar.contains(e.target) || (e.target.closest && e.target.closest('button'))) return;
        var y0 = e.clientY, done = false;
        var move = function (ev) { if (done) return; if (Math.abs(ev.clientY - y0) > 30) { done = true; tall(ev.clientY < y0); } };
        var up = function (ev) { window.removeEventListener('pointermove', move); window.removeEventListener('pointerup', up); if (!done && Math.abs(ev.clientY - y0) < 6) tall(!sj.classList.contains('kjtb-win--tall')); };
        window.addEventListener('pointermove', move); window.addEventListener('pointerup', up);
      });
    }
    edgeEl.hidden = on !== 'dock'; gripEl.hidden = on !== 'float';
  }
  function tall(on) { sj.classList.toggle('kjtb-win--tall', on); if (bar) bar.classList.toggle('kjtb-win--tall', on); document.documentElement.classList.toggle('kjtb-win-tall', on); }
  function setMode(m, opening) {
    var p = current; if (!p) return;
    if (m === 'solo') {
      var u = new URL(location.href); u.hash = ''; u.searchParams.set('kjtb_solo', '1'); u.searchParams.set('kjtb_open', sj && sj.getAttribute('data-tab') === 'journey' ? 'journey' : 'study');
      var win = null; try { win = window.open(u.href, 'kjtb-study-window', 'popup=yes,width=520,height=' + Math.min(900, screen.availHeight || 900)); } catch (e) {}
      if (win) { close(false); try { win.focus(); } catch (e) {} } return;
    }
    if (p !== sj || SOLO) m = 'full';
    if (!opening) { if (wide()) winSet({ desk: m }); else winSet({ phone: m === 'full' ? 'full' : 'sheet' }); }
    var h = document.documentElement;
    ['dock', 'float', 'sheet'].forEach(function (x) { p.classList.toggle('kjtb-win--' + x, m === x); bar.classList.toggle('kjtb-win--' + x, m === x); h.classList.toggle('kjtb-win-' + x, m === x); });
    var win2 = m !== 'full'; mode = m;
    /* 4.29.0: a right-to-left Bible (Arabic) docks its window on the left: the page makes room on that side */
    h.classList.toggle('kjtb-win-rtl', getComputedStyle(p).direction === 'rtl');
    h.classList.toggle('kjtb-win-on', win2); h.classList.toggle('kjtb-full-on', !win2);
    if (win2) p.removeAttribute('aria-modal'); else p.setAttribute('aria-modal', 'true');
    [].forEach.call(bar.querySelectorAll('.kjtb-win-btn'), function (b) {
      var x = b.dataset.mode, show = p === sj && !SOLO && (wide() ? x !== 'sheet' : (x === 'sheet' || x === 'full'));
      b.hidden = !show || x === m; b.setAttribute('aria-pressed', x === m ? 'true' : 'false');
    });
    if (m !== 'sheet') tall(false);
    applyWin({}, true); edge(m === 'dock' || m === 'float' ? m : false);
    /* full screen keeps its place in the browser history (Back closes it); the side windows do not */
    if (!win2) { try { if (!(history.state && history.state.kjtbFull)) history.pushState({ kjtbFull: p.id }, ''); } catch (e) {} }
    else if (!opening) { try { if (history.state && history.state.kjtbFull) history.replaceState(null, ''); } catch (e) {} }
  }
  window.addEventListener('resize', function () { if (current === sj && mode !== 'full') { var m = modeFor(sj); if ((m === 'sheet') !== (mode === 'sheet')) setMode(m, true); else applyWin({}, true); } });
  /* 4.3.1: put the page back exactly where it was, instantly (the page's smooth
     scrolling, the browser's own scroll memory on Back, and the section closing
     must not move it). Repeated briefly because those can act a moment later. */
  var restoreTo = -1, restoreUntil = 0;
  function restore(y) {
    restoreTo = y; restoreUntil = Date.now() + 700;
    var html = document.documentElement, sb = html.style.scrollBehavior;
    var go = function () { if (restoreTo < 0 || Date.now() > restoreUntil) return; html.style.scrollBehavior = 'auto'; window.scrollTo(0, restoreTo); html.style.scrollBehavior = sb; };
    go(); requestAnimationFrame(go); [50, 150, 350, 650].forEach(function (t) { setTimeout(go, t); });
    setTimeout(function () { restoreTo = -1; memory('auto'); }, 720);
  }
  /* fromHistory: closed by Back (do not step back again). keepScroll: a passage was opened. */
  function close(fromHistory, keepScroll) {
    var p = current; if (!p) return;
    if (SOLO && p === sj) { try { window.close(); } catch (e) {} }
    var side = mode !== 'full';
    current = null; leave(p); if (p.open) p.open = false;
    if (bar) bar.hidden = true; bubbles();
    document.documentElement.classList.remove('kjtb-full-on');
    if (side) { memory('auto'); if (!keepScroll) { var s0 = p.querySelector('summary'); if (s0) s0.focus({ preventScroll: true }); } return; }
    var s = p.querySelector('summary'); if (s && !keepScroll) s.focus({ preventScroll: true });
    if (!keepScroll) restore(scrollY); else memory('auto');
    if (!fromHistory) { try { if (history.state && history.state.kjtbFull) history.back(); } catch (e) {} }
  }
  function memory(how) { try { if ('scrollRestoration' in history) history.scrollRestoration = how; } catch (e) {} }
  /* the user scrolling cancels any pending restore */
  ['wheel', 'touchstart', 'keydown'].forEach(function (ev) { window.addEventListener(ev, function () { if (restoreTo >= 0 && Date.now() > restoreUntil - 500) restoreTo = -1; }, { passive: true }); });
  /* 4.9.3: the browser's own "Find in page" opens closed sections by itself when the
     word is inside them (for example in your notes). Only a tap, a click or a key press
     on the page opens a section; anything else is closed again at once. */
  var lastAct = 0;
  ['pointerdown', 'mousedown', 'touchstart', 'keydown'].forEach(function (ev) { document.addEventListener(ev, function () { lastAct = Date.now(); }, true); });
  function watch(p) {
    if (!p || p.dataset.kjtbFull) return; p.dataset.kjtbFull = '1';
    if (sj && p.id === 'kjtb-lect-panel') { p.addEventListener('toggle', function () { if (p.open) { p.open = false; openSj('today'); } }); return; }
    p.addEventListener('toggle', function () {
      if (p.open && Date.now() - lastAct > 2000 && current !== p) { p.open = false; return; }
      if (p.open) open(p); else if (current === p) close(false);
    });
    if (p.open) open(p);
  }
  function find() { ids.forEach(function (id) { watch(document.getElementById(id)); }); if (sj) ['kjtb-journey', 'kjtb-study'].forEach(function (id) { watchInner(document.getElementById(id)); }); }

  /* ---------- 4.14.0: Bible Study Journey ---------- */
  var syncing = false;
  /* 4.29.0: the same side window also holds the Bible's choices (Passage) and Today's readings, as tabs */
  var TABS = ['passage', 'listen', 'today', 'journey', 'study'];
  function tabTo(name) {
    if (!sj) return;
    if (TABS.indexOf(name) < 0) name = 'journey';
    if (name === 'journey' && sj.classList.contains('kjtb-sj--nojourney')) name = 'study';
    sj.setAttribute('data-tab', name);
    if (name === 'journey' || name === 'study') lastStudy = name;
    if (current === sj) inner(true);
    [].forEach.call(sj.querySelectorAll('[data-kjtb-tab]'), function (b) { b.setAttribute('aria-selected', b.getAttribute('data-kjtb-tab') === sj.getAttribute('data-tab') ? 'true' : 'false'); });
    if (name === 'today') pullToday();
    bubbles();
    if (bar && current === sj) { var t = sj.querySelector('[data-kjtb-tab="' + name + '"]'); bar.querySelector('.kjtb-full-title').textContent = name === 'journey' || name === 'study' ? titleOf(sj) : (t ? t.textContent : ''); }
  }
  var lastStudy = 'journey';
  /* 4.32.0: the bubbles above the reader: the one whose window is open hides (it is in the side window now),
     the others stay. Bible Study Journey's own bubble is the side window itself, so while the window shows
     another tab (Today, Passage, Listen) a copy of that bubble stands in its place. */
  var stand = null;
  function bubbles() {
    if (!sj) return;
    var tab = sj.getAttribute('data-tab'), on = current === sj, mine = tab === 'journey' || tab === 'study';
    var lect = document.getElementById('kjtb-lect-slot') || (document.getElementById('kjtb-lect-panel') || {}).parentNode;
    if (!stand) {
      var sum = sj.querySelector(':scope > summary'); if (!sum) return;
      stand = document.createElement('button'); stand.type = 'button'; stand.className = sum.className + ' kjtb-sj-stand'; stand.hidden = true;
      stand.addEventListener('click', function () { openSj(lastStudy); });
      sj.parentNode.insertBefore(stand, sj);
    }
    if (on && !mine) {
      var sum2 = sj.querySelector(':scope > summary'); stand.innerHTML = sum2 ? sum2.innerHTML : ''; [].forEach.call(stand.querySelectorAll('[id]'), function (x) { x.removeAttribute('id'); });
      stand.hidden = false;
    } else stand.hidden = true;
    if (lect && lect.classList) lect.classList.toggle('kjtb-bubble-off', on && tab === 'today');
  }
  function pullToday() {
    if (document.querySelector('#kjt-today-readings')) return; /* 4.40.0: in the app they live on the Today page */
    var pane = document.getElementById('kjtb-sj-today'), sec = document.querySelector('#kjtb-lect-panel > .kjtb-lect');
    if (pane && sec && sec.parentNode !== pane) pane.appendChild(sec);
  }
  /* both sections are open while Bible Study Journey is open (their own titles are hidden), closed when it closes */
  function inner(on) {
    syncing = true;
    ['kjtb-journey', 'kjtb-study'].forEach(function (id) { var d = document.getElementById(id); if (d && d.open !== on) d.open = on; });
    setTimeout(function () { syncing = false; }, 0);
  }
  function openSj(tab) { if (!sj) return; tabTo(tab); lastAct = Date.now(); if (sj.open) inner(true); else { sj.open = true; if (current !== sj) { watch(sj); open(sj); } } tabTo(tab); }
  window.KJTB_PANEL = function (tab) { openSj(tab); };
  /* something opened one of the two sections (a link, a saved verse, an import): open Bible Study Journey at that tab */
  function watchInner(d) {
    if (!d) return;
    /* 4.14.3: a section drawn after Bible Study Journey was opened (My Reading Journey is drawn by its own
       script, a moment after the page: opened from the My KJT menu it came up empty) opens with it */
    if (current === sj && !d.open) { syncing = true; d.open = true; setTimeout(function () { syncing = false; }, 0); }
    if (d.dataset.kjtbInner) return; d.dataset.kjtbInner = '1';
    d.addEventListener('toggle', function () {
      if (syncing) return;
      if (d.open && current !== sj) openSj(d.id === 'kjtb-study' ? 'study' : 'journey');
      else if (!d.open && current === sj) { syncing = true; d.open = true; setTimeout(function () { syncing = false; }, 0); }
    });
  }
  if (sj) {
    sj.classList.add('kjtb-sj--js'); tabTo(sj.getAttribute('data-tab') || 'journey');
    sj.addEventListener('click', function (e) {
      var b = e.target.closest && e.target.closest('[data-kjtb-tab]'); if (b) tabTo(b.getAttribute('data-kjtb-tab'));
      var su = e.target.closest && e.target.closest('summary'); if (su && su.parentNode === sj && !sj.open) tabTo(lastStudy);
    });
    readerPanel();
    /* the tile shows how far the reading journey has come (its line is drawn by reading.js) */
    var line = document.getElementById('kjtb-sj-line');
    var copyLine = function () { var s = document.querySelector('#kjtb-journey .kr-sumtext > span'); var t = s ? s.textContent.trim() : ''; if (line && t && line.textContent !== t) line.textContent = t; };
    new MutationObserver(copyLine).observe(sj, { childList: true, subtree: true, characterData: true });
    /* links to the two sections, to the whole card, and to Today's readings */
    document.addEventListener('click', function (e) {
      var a = e.target.closest && e.target.closest('a[href^="#"]'); if (!a) return;
      var h = a.getAttribute('href');
      if (h === '#kjtb-study' || h === '#kjtb-journey' || h === '#kjtb-sj') { e.preventDefault(); openSj(h === '#kjtb-study' ? 'study' : (h === '#kjtb-journey' ? 'journey' : sj.getAttribute('data-tab'))); }
      else if (h === '#todays-readings' || h === '#kjtb-lect-panel') { e.preventDefault(); openSj('today'); }
    }, true);
  }
  /* ---------- 4.29.0: a quieter Bible reader ----------
     The choices (language, Bible, book, chapter, verses) and the search move into the side window, as its
     "Passage" tab, with the search results there, beside the text; Today's readings are its "Today" tab.
     Above the text stays one slim line: the passage (tap it to choose another) and search; under it, always in
     view, Compare translations, Read without internet and the text size. (Today's readings and Bible Study
     Journey keep their big tiles above the reader.) */
  /* 4.32.0: the tab row scrolls sideways when it does not fit: its edges fade and a small arrow shows there is more
     (tap it, swipe, or use the mouse wheel); the chosen tab is always brought into view */
  function tabHint(tabs) {
    if (tabs.dataset.kjtbHint) return; tabs.dataset.kjtbHint = '1';
    var rtl = function () { return getComputedStyle(tabs).direction === 'rtl'; };
    var arrow = function (end) {
      var b = document.createElement('button'); b.type = 'button'; b.className = 'kjtb-sj__more kjtb-sj__more--' + (end ? 'end' : 'start'); b.tabIndex = -1; b.setAttribute('aria-hidden', 'true'); b.dataset.kjtThemeRailWired = '1';
      b.innerHTML = '<svg viewBox="0 0 24 24" focusable="false"><path d="' + (end ? 'M9 5l7 7-7 7' : 'M15 5l-7 7 7 7') + '" fill="none" stroke="currentColor" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/></svg>';
      b.addEventListener('click', function (e) { e.preventDefault(); e.stopPropagation(); tabs.scrollBy({ left: (end ? 1 : -1) * (rtl() ? -1 : 1) * Math.max(80, tabs.clientWidth * 0.6), behavior: 'smooth' }); });
      return b;
    };
    var a1 = arrow(false), a2 = arrow(true); tabs.insertBefore(a1, tabs.firstChild); tabs.appendChild(a2);
    var check = function () {
      var max = tabs.scrollWidth - tabs.clientWidth, x = Math.abs(tabs.scrollLeft);
      tabs.classList.toggle('kjtb-more-start', max > 2 && x > 2); tabs.classList.toggle('kjtb-more-end', max > 2 && x < max - 2);
    };
    tabs.addEventListener('scroll', check, { passive: true }); window.addEventListener('resize', check);
    if (window.ResizeObserver) new ResizeObserver(check).observe(tabs);
    /* a mouse wheel scrolls the row sideways */
    tabs.addEventListener('wheel', function (e) { if (tabs.scrollWidth <= tabs.clientWidth || Math.abs(e.deltaX) > Math.abs(e.deltaY)) return; e.preventDefault(); tabs.scrollBy({ left: e.deltaY * (rtl() ? -1 : 1) }); }, { passive: false });
    var show = function () { var t = tabs.querySelector('[aria-selected="true"]'); if (t && tabs.scrollWidth > tabs.clientWidth) { var r = t.getBoundingClientRect(), R = tabs.getBoundingClientRect(); if (r.left < R.left + 24 || r.right > R.right - 24) tabs.scrollBy({ left: (r.left + r.width / 2) - (R.left + R.width / 2), behavior: 'smooth' }); } setTimeout(check, 350); };
    new MutationObserver(show).observe(tabs, { attributes: true, subtree: true, attributeFilter: ['aria-selected'] });
    setTimeout(check, 50); setTimeout(show, 400);
  }
  function readerPanel() {
    var card = document.getElementById('kjtb-reader-card'), tabs = sj.querySelector('.kjtb-sj__tabs'); if (!card || !tabs || document.getElementById('kjtb-passbar')) return;
    var T = function (x) { return window.KJTB_T ? window.KJTB_T(x) : x; };
    var mk = function (id, label) { var b = document.createElement('button'); b.type = 'button'; b.setAttribute('role', 'tab'); b.setAttribute('data-kjtb-tab', id); b.textContent = T(label); return b; };
    tabs.insertBefore(mk('today', 'Today'), tabs.firstChild); tabs.insertBefore(mk('listen', 'Listen'), tabs.firstChild); tabs.insertBefore(mk('passage', 'Passage'), tabs.firstChild);
    /* 4.32.0: short tab names ("Study" as a noun: its own word list entry, since "Study" alone is the verb elsewhere) */
    var stb = tabs.querySelector('[data-kjtb-tab="study"]'); if (stb) { var sn = T('Study (tab)'); stb.textContent = sn === 'Study (tab)' ? 'Study' : sn; }
    tabHint(tabs);
    var pass = document.createElement('div'); pass.id = 'kjtb-sj-passage'; pass.className = 'kjtb-sj__pane';
    var today = document.createElement('div'); today.id = 'kjtb-sj-today'; today.className = 'kjtb-sj__pane';
    tabs.parentNode.insertBefore(today, tabs.nextSibling); tabs.parentNode.insertBefore(pass, tabs.nextSibling);
    /* 4.31.0: the player is the "Listen" tab; the text takes the whole width */
    var aud = document.getElementById('kjtb-audio');
    if (aud) { var lisP = document.createElement('div'); lisP.id = 'kjtb-sj-listen'; lisP.className = 'kjtb-sj__pane'; pass.after(lisP); lisP.appendChild(aud); card.classList.add('kjtb-wide'); }
    ['kjtb-controls', 'kjtb-search', 'kjtb-results'].forEach(function (id) { var x = document.getElementById(id); if (x) pass.appendChild(x); });
    var tipl = document.createElement('p'); tipl.className = 'kjtb-sj__tip'; tipl.textContent = T('Choose a passage, or search the Bible.'); pass.insertBefore(tipl, pass.firstChild);
    pullToday();
    card.classList.add('kjtb-quiet');
    /* 4.30.0: the passage (book and chapter) is the title of the banner, in its centre, large and golden; tap it to
       choose another. Search and Listen sit at the end of the banner, "God's Word" at its start; under it one
       compact line: Compare translations, Read without internet, text size. */
    var pb = document.createElement('div'); pb.id = 'kjtb-passbar'; pb.className = 'kjtb-passbar';
    var ic = function (svg) { return '<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false">' + svg + '</svg>'; };
    pb.innerHTML = '<button type="button" class="kjtb-passbar__ref" data-go="passage"><span class="kjtb-passbar__t"></span><span class="kjtb-passbar__sub"><small class="kjtb-passbar__tr"></small><span class="kjtb-passbar__v" aria-hidden="true">▾</span></span></button>';
    var head = card.querySelector('.kjtb-reader-card__head');
    if (head) {
      head.classList.add('kjtb-head--pass');
      /* "God's Word" (with its icon) stays at the start of the banner */
      var st = document.createElement('span'); st.className = 'kjtb-head__start';
      var hi = head.querySelector('.kjtb-reader-card__icon'), ht = hi ? hi.nextElementSibling : null;
      if (hi) st.appendChild(hi); if (ht && ht.tagName === 'SPAN') st.appendChild(ht);
      head.insertBefore(st, head.firstChild);
      var end = document.createElement('span'); end.className = 'kjtb-head__end';
      end.innerHTML = '<button type="button" class="kjtb-head__search" data-go="search" title="' + T('Search') + '" aria-label="' + T('Search') + '">' + ic('<circle cx="10.5" cy="10.5" r="6" fill="none" stroke="currentColor" stroke-width="2"/><path d="M15 15l5 5" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>') + '</button>' +
        /* 4.42.0: in the app, Compare translations sits here, beside the passage (the search is in the passage chooser) */
        '<button type="button" class="kjtb-head__cmp" data-go="compare" title="' + T('Compare translations') + '" aria-label="' + T('Compare translations') + '">' + ic('<path d="M4 8h13M13 4l4 4-4 4M20 16H7M11 12l-4 4 4 4" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>') + '<span class="kjtb-head__cmpl"></span></button>';
      end.querySelector('.kjtb-head__cmpl').textContent = T('Compare');
      var lis = head.querySelector('.kjtb-listen-btn'); if (lis) end.appendChild(lis);
      head.appendChild(pb); head.appendChild(end);
      end.addEventListener('click', function (e) { var b = e.target.closest && e.target.closest('[data-go]'); if (b) go(b.getAttribute('data-go')); });
    } else card.insertBefore(pb, card.firstChild);
    var cmp = card.querySelector('.kjtb-comparebar'); if (cmp) { cmp.id = cmp.id || 'kjtb-settings'; (head || pb).after(cmp); shortLabels(cmp); }
    function go(g) {
      if (g === 'compare') { var fx = document.querySelector('.kjtb-full-bar:not([hidden]) .kjtb-full-close'); if (fx && document.querySelector('.kjtb-full')) fx.click(); var ct = document.getElementById('kjtb-compare-toggle'); if (ct) ct.click(); return; }
      openSj(g === 'search' ? 'passage' : g);
      /* 4.40.0: the search box gets the cursor at once, during the tap itself, so the phone's keyboard opens
         (phones open it only for a tap; a moment later is too late) */
      if (g === 'search') { var q0 = document.getElementById('kjtb-q'); if (q0) { try { q0.focus({ preventScroll: true }); } catch (e) {} }
        setTimeout(function () { var q = document.getElementById('kjtb-q'); if (q) { if (document.activeElement !== q) q.focus({ preventScroll: true }); q.select && q.select(); } }, 250); }
    }
    /* on phones the two buttons show short names (Compare, Offline), still as words */
    function shortLabels(bar) {
      var put = function () {
        var c = document.getElementById('kjtb-compare-toggle'); if (c && !c.getAttribute('data-short')) c.setAttribute('data-short', T('Compare'));
        var o = bar.querySelector('#kjtb-offline > summary strong'); if (o && !o.getAttribute('data-short')) o.setAttribute('data-short', T('Offline'));
        return c && o;
      };
      if (!put()) new MutationObserver(function (m, ob) { if (put()) ob.disconnect(); }).observe(bar, { childList: true, subtree: true });
    }
    pb.addEventListener('click', function (e) { var b = e.target.closest && e.target.closest('[data-go]'); if (b) go(b.getAttribute('data-go')); });
    /* Compare opened from the settings shows the comparison in the text, as before */
    /* the slim line names the passage and the Bible */
    var tr = document.getElementById('kjtb-translation'), bk = document.getElementById('kjtb-book'), ch = document.getElementById('kjtb-chapter');
    var name = function () {
      var t = pb.querySelector('.kjtb-passbar__t'), s = pb.querySelector('.kjtb-passbar__tr');
      var o = bk && bk.selectedOptions && bk.selectedOptions[0];
      t.textContent = (o ? o.textContent : '') + (ch && ch.value ? '\u00a0' + ch.value : ''); fit();
      var to = tr && tr.selectedOptions && tr.selectedOptions[0]; s.textContent = to ? to.textContent.split('·')[0].trim() : '';
      pb.querySelector('.kjtb-passbar__ref').setAttribute('aria-label', T('Choose a passage') + ': ' + t.textContent + (s.textContent ? ', ' + s.textContent : ''));
    };
    /* a long name (1 Thessalonians 5) gets a little smaller rather than breaking over lines */
    function fit() {
      var t = pb.querySelector('.kjtb-passbar__t'); if (!t) return; t.style.fontSize = '';
      var f = parseFloat(getComputedStyle(t).fontSize), min = 15;
      while (t.scrollWidth > t.clientWidth + 1 && f > min) { f -= 1; t.style.fontSize = f + 'px'; }
    }
    var rz; window.addEventListener('resize', function () { clearTimeout(rz); rz = setTimeout(fit, 150); });
    [tr, bk, ch].forEach(function (x) { if (x) x.addEventListener('change', function () { setTimeout(name, 0); }); });
    var rd = document.getElementById('kjtb-reader'); if (rd) new MutationObserver(function () { name(); }).observe(rd, { childList: true });
    if (ch) new MutationObserver(name).observe(ch, { childList: true });
    name();
    /* on a phone (the window is a sheet over the text), choosing a chapter or a verse from the results shows the text */
    /* 4.32.5: also when the window covers the whole page (full screen): before, a search result opened the chapter behind it and nothing seemed to happen */
    var done = function () { if (current !== sj || sj.getAttribute('data-tab') !== 'passage') return; if (mode === 'sheet') close(false, true); else if (mode === 'full' && !SOLO) { close(true, true); setTimeout(function () { var v = document.querySelector('#kjtb-reader .hit') || document.getElementById('kjtb-reader'); if (v) v.scrollIntoView({ block: v.id === 'kjtb-reader' ? 'start' : 'center' }); }, 60); } };
    if (ch) ch.addEventListener('change', function () { setTimeout(done, 350); });
    var res = document.getElementById('kjtb-results'); if (res) res.addEventListener('click', function (e) { if (e.target.closest && e.target.closest('button.kjtb-hit')) setTimeout(done, 350); });
    var lect = document.getElementById('kjtb-sj-today'); if (lect) lect.addEventListener('click', function (e) { if (e.target.closest && e.target.closest('a[href^="#/"]') && current === sj && mode === 'sheet') setTimeout(function () { close(false, true); }, 350); });
  }
  find();
  /* My Reading Journey is drawn by its own script; it may appear a moment later. */
  new MutationObserver(find).observe(root, { childList: true, subtree: true });

  document.addEventListener('keydown', function (e) { if (e.key === 'Escape' && current) close(false); });
  window.addEventListener('popstate', function () { if (current && mode === 'full') close(true); });
  /* Opening a passage (bookmark, note, today's reading) shows the reader (beside the study, when it is at the side). */
  window.addEventListener('hashchange', function () {
    if (current && mode === 'full' && !SOLO && /^#\/(read|p)\//.test(location.hash)) close(true, true);
  });
  /* 4.9.12: the Search card puts the cursor in the search box */
  root.addEventListener('click', function (e) { var c = e.target.closest && e.target.closest('[data-kjtb-card="search"]'); if (!c) return; setTimeout(function () { var q = document.getElementById('kjtb-q'); if (q) q.focus({ preventScroll: true }); }, 450); });
  /* 4.9.12: opened from My KJT (?kjtb_open=study or journey, maybe a hashtag or a Study Pad) */
  /* 4.14.5: the My KJT menu (my-kjt-header.js) opens Bible Study Journey here at once, and on another page
     leaves a note for the Bible page in this tab (it survives redirects and cached pages, where the
     ?kjtb_open= part of the address could be lost) */
  window.KJTB_OPEN_SJ = function (tab) {
    var p = sj || document.getElementById(tab === 'study' ? 'kjtb-study' : 'kjtb-journey'); if (!p) return false;
    if (sj) tabTo(tab); watch(p); lastAct = Date.now(); p.open = true; open(p); return true;
  };
  (function asked() {
    var note = ''; try { var x = JSON.parse(sessionStorage.getItem('kjtb_ask') || 'null'); sessionStorage.removeItem('kjtb_ask'); if (x && Date.now() - x.t < 120000) note = x.w || ''; } catch (e) {}
    var own = ''; try { own = new URL(location.href).searchParams.get('kjtb_open') || ''; } catch (e) {}
    var a = window.KJTB_ASKED || own || note, id = a === 'study' ? 'kjtb-study' : a === 'journey' ? 'kjtb-journey' : a === 'dict' ? 'kjtb-dict' : '';
    if (!id) return;
    if (a === 'dict') { (function d() { var p = document.getElementById('kjtb-dict'); if (!p) return; watch(p); lastAct = Date.now(); p.open = true; open(p); })(); return; }
    if (sj) { tabTo(a); id = 'kjtb-sj'; }
    var n = 0;
    (function go() {
      var p = document.getElementById(id);
      if (!p) { if (n++ < 60) setTimeout(go, 150); return; }
      watch(p); lastAct = Date.now(); p.open = true;
      /* 4.14.5: opened at once (not when the browser gets round to its "toggle" event: on a page still busy
         loading that came more than 2 seconds later, was taken for the browser's own find-in-page, and the
         section was closed again, so the first click from another page only showed the Bible page) */
      open(p);
      var tag = window.KJTB_ASK_TAG, pad = window.KJTB_ASK_PAD, k = 0;
      if (tag) (function t() { var f = document.getElementById('kjtb-tag-filter'), ok = f && [].some.call(f.options, function (o) { return o.value === tag; }); if (!ok) { if (k++ < 60) setTimeout(t, 200); return; } f.value = tag; f.dispatchEvent(new Event('change')); var sv = document.getElementById('kjtb-saved'); if (sv) sv.open = true; })();
      if (pad) (function q() { var P = window.KJTB_PADS; if (!P || !P.isPad(pad)) { if (k++ < 60) setTimeout(q, 200); return; } P.open(pad); })();
    })();
  })();
})();
/* 4.17.3: the Listen button in the reader's header (4.31.0: opens the Listen tab of the side window and plays) */
document.addEventListener('click', function (e) {
  var b = e.target.closest && e.target.closest('[data-kjtb-listen]'); if (!b) return;
  var box = document.getElementById('kjtb-audio'); if (!box) return;
  e.preventDefault();
  if (window.KJTB_PANEL && document.getElementById('kjtb-sj-listen')) window.KJTB_PANEL('listen'); else box.scrollIntoView({ behavior: 'smooth', block: 'center' });
  if (window.KJTB_LISTEN) window.KJTB_LISTEN.play();
});
/* 4.31.0: the slim player bar at the bottom of the screen is drawn by audio-player.js */

/* ---------- 4.35.0: the Bible Corner app's own look ----------
   Only when the Bible is opened as an app (the Android app, or the Bible added to the home screen):
   html.kjt-app is set in the page head before anything is drawn. The website's header, banner, tiles and
   footer give way to a compact top bar (the passage, the Bible, search) and tabs at the bottom:
   Read, Listen, Study, Search, More. Everything they open is the same as on the website. */
(function () {
  var html = document.documentElement; if (!html.classList.contains('kjt-app')) return;
  var card = document.getElementById('kjtb-reader-card'), root = document.getElementById('kjt-local-bible'); if (!card || !root) return;
  /* 4.38.0: the marker that made the browser fetch this page fresh (signed in) leaves the address */
  try { var cu = new URL(location.href); if (cu.searchParams.has('kjt_si')) { cu.searchParams.delete('kjt_si'); history.replaceState(history.state, '', cu.pathname + cu.search + cu.hash); } } catch (e) {}
  /* 4.36.0: stay signed in. If this phone was signed in before and the app now opens signed out on Bible Corner (its
     sign-in ended, or the app was updated), it asks knowingjesus.today once, quietly, whether you are still signed in
     there, and if so signs you in here again - the same bridge the website uses between its two addresses. Once per
     app window; never for someone who has not signed in on this phone. */
  try {
    var signedIn = document.body.classList.contains('logged-in'), ls = window.localStorage, ss = window.sessionStorage;
    if (signedIn) { ls.setItem('kjtb_was_signed', '1'); ss.removeItem('kjtb_sso_tried'); }
    else if (ss.getItem('kjtb_sso_tried')) { ls.removeItem('kjtb_was_signed'); } /* asked already: signed out there too */
    else if (ls.getItem('kjtb_was_signed') === '1' && navigator.onLine && /(^|\.)biblecorner\.com$|^bc\./.test(location.hostname)) {
      ss.setItem('kjtb_sso_tried', '1'); var su = new URL(location.href); su.searchParams.set('kjt_sso', '1'); su.searchParams.set('kjt_app', '1'); su.searchParams.set('kjt_si', String(Date.now())); location.replace(su.href); return;
    }
  } catch (e) {}
  var T = function (x) { try { return (window.KJTB_T && KJTB_T(x)) || x; } catch (e) { return x; } };
  var $ = function (id) { return document.getElementById(id); };
  var click = function (el) { if (el) el.click(); return !!el; };
  var openSj = function (t) { closeMore(); closePage(); if (window.KJTB_OPEN_SJ) KJTB_OPEN_SJ(t); };
  var closePanel = function () { var x = document.querySelector('.kjtb-full-bar:not([hidden]) .kjtb-full-close'); if (x && document.querySelector('.kjtb-full')) x.click(); };
  var nav = document.createElement('nav'); nav.className = 'kjt-tabs'; nav.setAttribute('aria-label', T('Bible Corner'));
  /* 4.40.0: Today in the centre; Prayer and the rest are in the menu (☰, top left); 🔍 stays in the top bar */
  /* 4.42.0: the menu is the raised centre button (with the app's icon); the Dictionary is in the menu */
  var TABS = [['read', '📖', 'Read'], ['listen', '🎧', 'Listen'], ['menu', '', 'Menu'], ['today', '☀️', 'Today'], ['study', '📝', 'Study (tab)']];
  var lbl = function (x) { var t = T(x); if (t === x && / \(tab\)$/.test(x)) t = x.replace(/ \(tab\)$/, ''); return t; };
  TABS.forEach(function (t) {
    var b = document.createElement('button'); b.type = 'button'; b.className = 'kjt-tabs__b'; b.dataset.tab = t[0];
    b.innerHTML = '<span class="kjt-tabs__i" aria-hidden="true">' + t[1] + '</span><span class="kjt-tabs__l"></span>';
    if (t[0] === 'menu') { b.classList.add('kjt-tabs__b--centre', 'kjt-more-btn'); b.setAttribute('aria-haspopup', 'dialog'); var mi = (window.KJTB_OFFLINE_CONFIG && KJTB_OFFLINE_CONFIG.icon) || ''; b.querySelector('.kjt-tabs__i').innerHTML = mi ? '<img alt="" width="44" height="44" src="' + mi + '">' : '✝'; }
    b.querySelector('.kjt-tabs__l').textContent = lbl(t[2]); nav.appendChild(b);
  });
  root.appendChild(nav); /* inside the Bible, so it follows the page's language and direction */
  /* More: the rest, one tap away */
  var more = document.createElement('div'); more.className = 'kjt-more'; more.hidden = true; more.setAttribute('role', 'dialog'); more.setAttribute('aria-label', T('Menu'));
  var scrim = document.createElement('div'); scrim.className = 'kjt-scrim'; scrim.hidden = true; root.appendChild(scrim);
  scrim.addEventListener('click', function () { closeMore(); });
  (function () {
    var hd = document.createElement('div'); hd.className = 'kjt-more__head';
    var ic = (window.KJTB_OFFLINE_CONFIG && KJTB_OFFLINE_CONFIG.icon) || '';
    hd.innerHTML = (ic ? '<img alt="" width="44" height="44" src="' + ic + '">' : '') + '<div><strong>Bible Corner - KJT</strong><small></small></div>';
    hd.querySelector('small').textContent = T('The Holy Bible, to read, hear and study'); more.appendChild(hd);
  })();
  var ITEMS = [
    ['read', '📖', 'Read', function () { closeMore(); goTab('read'); }],
    ['listen', '🎧', 'Listen', function () { closeMore(); goTab('listen'); }],
    ['study', '📝', 'Study (tab)', function () { closeMore(); goTab('study'); }],
    ['today', '☀️', 'Today with God', function () { closeMore(); openToday(); }],
    ['dict', '📚', 'Bible Dictionary', function () { closeMore(); goTab('dict'); }],
    ['calendar', '\uD83D\uDDD3', 'Orthodox calendar', function () { closeMore(); openToday('cal'); }],
    ['pray', '🙏', 'Prayer', function () { closeMore(); openApp('pray'); }],
    ['fathers', '☦', 'The Holy Fathers', function () { closeMore(); openFathers(); }],
    ['fun', '🎲', 'Good Fun', function () { closeMore(); openFun(); }],
    ['church', '⛪', 'Churches near me', function () { closeMore(); var cu = (window.KJTB_OFFLINE_CONFIG && KJTB_OFFLINE_CONFIG.church) || ''; if (cu) openWeb(cu + (cu.indexOf('?') < 0 ? '?' : '&') + 'near=1', T('Churches near me')); }],
    ['offline', '⬇', 'Offline', function () { closeMore(); closePanel(); var o = $('kjtb-offline'); if (o && !o.open) click(o.querySelector('summary')); }],
    ['account', '👤', 'My account', function () { closeMore(); openAccount(); }],
    ['settings', '⚙', 'Settings', function () { closeMore(); openSettings(); }],
    ['kjt', '✝', 'Knowing Jesus Today', function () { closeMore(); var a = document.querySelector('.bc-credit a'); openWeb(a ? a.href : 'https://knowingjesus.today/', 'Knowing Jesus Today'); }]
  ];
  var list = document.createElement('div'); list.className = 'kjt-more__list';
  /* some of these are put on the page a little later: each row shows when what it opens is there */
  var NEEDS = { report: 'html.kjt-native', lang: 'html[data-kjt-langs]', church: 'html[data-kjt-church]', notes: 'html.kjt-native', fun: 'html[data-kjt-fun]', account: 'body', talk: '.kjt-talk__btn--mail', about: '.bc-foot__links a', compare: '#kjtb-compare-toggle', dict: '#kjtb-dict' };
  function fit() { [].forEach.call(list.children, function (r) { var n = NEEDS[r.dataset.k]; r.hidden = !!n && !document.querySelector(n); }); }
  ITEMS.forEach(function (it) {
    var row;
    if (it[0] === 'size') {
      row = document.createElement('div'); row.className = 'kjt-more__row kjt-more__size';
      row.innerHTML = '<span class="kjt-more__i" aria-hidden="true">A</span><span class="kjt-more__t"></span><button type="button" data-f="down">A−</button><button type="button" data-f="up">A+</button>';
      row.querySelector('.kjt-more__t').textContent = T(it[2]);
      row.addEventListener('click', function (e) { var b = e.target.closest('[data-f]'); if (b) click($(b.dataset.f === 'up' ? 'kjtb-font-up' : 'kjtb-font-down')); });
    } else {
      row = document.createElement('button'); row.type = 'button'; row.className = 'kjt-more__row';
      row.innerHTML = '<span class="kjt-more__i" aria-hidden="true">' + it[1] + '</span><span class="kjt-more__t"></span>';
      row.querySelector('.kjt-more__t').textContent = lbl(it[2]); row.addEventListener('click', it[3]);
    }
    row.dataset.k = it[0]; list.appendChild(row);
  });
  /* 4.43.0: the menu's settings (Offline, account, Talk to us, About, Knowing Jesus Today) have their own colour */
  [].forEach.call(list.children, function (r) { if (/^(lang|notes|offline|account|talk|about|report|kjt|settings)$/.test(r.dataset.k)) r.classList.add('kjt-more__row--set'); });
  if (window.KJTB_OFFLINE_CONFIG && KJTB_OFFLINE_CONFIG.church) document.documentElement.setAttribute('data-kjt-church', '');
  /* 4.43.0: text size, A− and A+, between the previous and next chapter buttons */
  [].forEach.call(card.querySelectorAll('.kjtb-verse-nav'), function (nv) {
    var nx = nv.querySelector('[data-kjtb-step="1"]'); if (!nx || nv.querySelector('.kjt-fs')) return;
    var g = document.createElement('span'); g.className = 'kjt-fs'; g.setAttribute('role', 'group'); g.setAttribute('aria-label', T('Text size'));
    g.innerHTML = '<button type="button" data-f="down"></button><button type="button" data-f="up"></button>';
    g.children[0].textContent = T('A−'); g.children[0].setAttribute('aria-label', T('Decrease Bible text size'));
    g.children[1].textContent = T('A+'); g.children[1].setAttribute('aria-label', T('Increase Bible text size'));
    g.addEventListener('click', function (e) { var b = e.target.closest('[data-f]'); if (b) click($(b.dataset.f === 'up' ? 'kjtb-font-up' : 'kjtb-font-down')); });
    nv.insertBefore(g, nx);
  });
  /* anything else chosen in More shows the Bible page, so an app page above it closes */
  list.addEventListener('click', function (e) { var r = e.target.closest('.kjt-more__row'); if (r && !/^(fun|today|calendar|size|you|pray|account|about|report|kjt|fathers|settings)$/.test(r.dataset.k)) closePage(); }, true);
  more.appendChild(list); root.appendChild(more);
  /* 4.47.0 (app 2.0): the Verse of the day for the home-screen widget */
  function widgetVerse() { var N = window.KJTNative, d = votdData(); if (N && N.verse && d && d.text) N.verse(d.ref, d.text, d.link); }
  window.addEventListener('kjt-native', function () { setTimeout(widgetVerse, 2500); });
  setTimeout(widgetVerse, 6000);
  /* ---------- 4.38.0: Verse of the day (the reference first), with Copy, Share and Read ---------- */
  var today = (function () { var d = new Date(); return d.getFullYear() + '-' + ('0' + (d.getMonth() + 1)).slice(-2) + '-' + ('0' + d.getDate()).slice(-2); })();
  var votd = null;
  function votdData() {
    var V = window.KJT394VERSES && KJT394VERSES.daily; if (!V) return null;
    var q = document.querySelector('#verse-of-day blockquote'), text = q ? q.textContent.trim().replace(/^[“"]+|[”"]+$/g, '') : '';
    var hash = ''; try { hash = new URL(V.link, location.href).hash; } catch (e) {}
    return { ref: V.reference, text: text || V.text, hash: hash, link: location.origin + location.pathname + hash };
  }
  /* ---------- 4.40.0: pages of the app's own (Today with God, Good Fun): full screen above the tabs; the
     phone's Back button closes them. The Read page stays only the Bible, quiet and focused. ---------- */
  var pages = {}, pageOpen = '';
  function page(k, title) {
    if (pages[k]) return pages[k];
    var pg = document.createElement('section'); pg.className = 'kjt-page kjt-page--' + k; pg.hidden = true; pg.setAttribute('role', 'dialog'); pg.setAttribute('aria-label', T(title));
    pg.innerHTML = '<div class="kjt-page__bar"><h2 class="kjt-page__t"></h2>' + (k === 'today' ? '' : '<button type="button" class="kjt-page__back" aria-label="' + T('Close') + '">✕</button>') + '</div><div class="kjt-page__body"></div>';
    pg.querySelector('.kjt-page__t').textContent = T(title);
    /* ← goes back one step, as the phone's Back does (from a prayer to the list, then out) */
    var bk = pg.querySelector('.kjt-page__back'); if (bk) bk.addEventListener('click', function () { if (history.state && history.state.kjtPage) history.back(); else closePage(); });
    root.appendChild(pg); pages[k] = pg; return pg;
  }
  function showPage(k) {
    /* a full-screen window that was open closes first: its own step back in the history comes a moment
       later, so this page's step is added after it (and that step back is not taken for this page's) */
    var hadFull = !!document.querySelector('.kjtb-full');
    closeMore(); closePanel(); if (pageOpen && pageOpen !== k) closePage();
    if (pageOpen === k) return;
    var pg = pages[k]; pg.hidden = false; pg.querySelector('.kjt-page__body').scrollTop = 0; pageOpen = k;
    document.documentElement.classList.add('kjt-page-on');
    var push = function () { try { if (pageOpen === k && !(history.state && history.state.kjtPage)) history.pushState({ kjtPage: k }, ''); } catch (e) {} };
    if (hadFull) { popQuietUntil = Date.now() + 600; setTimeout(push, 300); } else push();
    draw();
  }
  /* back: the button goes back in the history (as the phone's Back does); anything else just closes it */
  function closePage(back) {
    if (!pageOpen) return; var pg = pages[pageOpen]; pageOpen = ''; pg.hidden = true; document.documentElement.classList.remove('kjt-page-on', 'kjt-fun-play');
    try { var st = history.state; if (st && st.kjtPage) { if (back) history.go(st.sub ? -2 : -1); else history.replaceState(null, ''); } } catch (e) {}
    draw();
  }
  /* Back: inside a page (a prayer, a feeling) it returns to the page's list; otherwise it closes the page */
  var quietPop = false, popQuietUntil = 0; /* a step back taken by the app itself (a game was closed with its own button) */
  window.addEventListener('popstate', function () {
    if (quietPop) { quietPop = false; return; }
    if (Date.now() < popQuietUntil) return;
    if (!pageOpen) return; var pg = pages[pageOpen];
    if (history.state && history.state.kjtPage === pageOpen && !history.state.sub && pg.onBack && pg.onBack()) return;
    closePage();
  });
  /* You Today and Prayer: pages made by the app (assets/app-pages.js, loaded only in the app) */
  var APPJS = (window.KJTB_OFFLINE_CONFIG && KJTB_OFFLINE_CONFIG.appjs) || '', appLoading = null;
  function loadApp() {
    if (window.KJT_APP_PAGES) return Promise.resolve(); if (!APPJS) return Promise.reject();
    if (!appLoading) appLoading = new Promise(function (ok, no) { var sc = document.createElement('script'); sc.src = APPJS; sc.async = true; sc.onload = ok; sc.onerror = function () { appLoading = null; no(); }; document.head.appendChild(sc); });
    return appLoading;
  }
  setTimeout(function () { loadApp().catch(function () {}); }, 3000);
  function openApp(k) {
    var cfg = window.KJTB_OFFLINE_CONFIG || {}; if (!cfg[k]) return;
    var pg = page(k, k === 'you' ? 'You Today' : 'Prayer'), body = pg.querySelector('.kjt-page__body');
    showPage(k);
    if (pg.dataset.made) return;
    body.innerHTML = '<p class="kap-note">' + T('Loading…') + '</p>';
    loadApp().then(function () {
      pg.dataset.made = '1';
      KJT_APP_PAGES.render(k, body, {
        title: function (t) { pg.querySelector('.kjt-page__t').textContent = t; },
        sub: function () { try { history.pushState({ kjtPage: k, sub: 1 }, ''); } catch (e) {} },
        back: function () { history.back(); },
        onBack: function (fn) { pg.onBack = fn; },
        go: function (to) { openApp(to); },
        openRef: function (href) { var m = /#\/.*$/.exec(href || ''); closePage(); if (m) { location.hash = m[0]; window.scrollTo({ top: 0 }); } }
      });
    }, function () { body.innerHTML = '<p class="kap-note">' + T('Open this page once with internet: it is then kept on this device.') + '</p>'; });
  }
  var todayBody = page('today', 'Today with God').querySelector('.kjt-page__body');
  var todayCards = document.createElement('div'); todayCards.className = 'kjt-page__cards';
  [['you', '💬', 'You Today', 'How are you feeling?'], ['pray', '🙏', 'Prayer', 'Pray, and ask for prayer']].forEach(function (c) {
    var b = document.createElement('button'); b.type = 'button'; b.className = 'kjt-page__card kjt-page__card--' + c[0];
    b.innerHTML = '<span class="kjt-page__card-i" aria-hidden="true">' + c[1] + '</span><strong></strong><small></small>';
    b.querySelector('strong').textContent = T(c[2]); b.querySelector('small').textContent = T(c[3]);
    b.addEventListener('click', function () { openApp(c[0]); }); todayCards.appendChild(b);
  });
  todayBody.appendChild(todayCards);
  (function () {
    var box = document.createElement('section'); box.className = 'kjt-page__box kjt-page__box--read'; box.id = 'kjt-today-readings';
    box.innerHTML = '<div class="kjt-page__boxb"></div>'; /* the readings bring their own title and calendar button */
    todayBody.appendChild(box);
  })();
  function lectHere() { var b = document.querySelector('#kjt-today-readings .kjt-page__boxb'), sec = document.querySelector('.kjtb-lect'); if (b && sec && sec.parentNode !== b) b.appendChild(sec); return sec; }
  function showCal() { var sec = lectHere(); if (window.KJTB_LECT_CAL) KJTB_LECT_CAL(sec || undefined); var bx = $('kjt-today-readings'); if (bx) setTimeout(function () { bx.scrollIntoView({ block: 'start', behavior: 'smooth' }); }, 120); }
  function openToday(what) {
    votdShow(); lectHere();
    var tw = $('today-with-god'); if (tw && tw.parentNode !== todayBody) todayBody.appendChild(tw);
    showPage('today'); if (what === 'cal') setTimeout(showCal, 80);
  }
  /* Good Fun: the family's Bible games (from the main website), inside the app */
  var FUN = (window.KJTB_OFFLINE_CONFIG && KJTB_OFFLINE_CONFIG.fun) || '';
  if (FUN) document.documentElement.setAttribute('data-kjt-fun', '1');
  /* the games are kept on this device (by the app's offline copy) the first time they open with internet:
     the page, every game's file and the word lists, so they play without internet afterwards */
  function keepFun(fr) {
    if (!navigator.onLine) return; var done = ''; try { done = localStorage.getItem('kjt_fun_kept') || ''; } catch (e) {}
    var w; try { w = fr.contentWindow; } catch (e) { return; } if (!w || !w.document) return;
    var srcs = []; try { (w.KJT_LAZY || []).forEach(function (it) { srcs = srcs.concat(it.src || []); }); } catch (e) {}
    var g = w.document.querySelector('script[src*="/kids-games/games.js"]'); if (!g) return;
    var base = g.src.replace(/games\.js.*$/, ''), want = srcs.slice();
    if (done !== base + (srcs[0] || '')) {
      want.push(base + 'wordbuilder-words.txt?ver=3');
      'abcdefghijklmnopqrstuvwxyz'.split('').forEach(function (l) { want.push(base + 'wordbuilder-meanings/' + l + '.json?ver=2'); });
      ['ar', 'el', 'es', 'fr', 'hi', 'ru', 'tl', 'zh'].forEach(function (l) { want.push(base + 'lang/' + l + '.json'); });
    }
    var i = 0, next = function () { if (i >= want.length) { try { localStorage.setItem('kjt_fun_kept', base + (srcs[0] || '')); } catch (e) {} return; }
      fetch(want[i++], { credentials: 'same-origin' }).catch(function () {}).then(function () { setTimeout(next, 30); }); };
    next();
  }
  /* a game being played takes the whole screen (no bars); the phone's Back returns to all the games */
  function playWatch(fr) {
    var d; try { d = fr.contentDocument; } catch (e) { return; } var app = d && d.querySelector('.kg-app'); if (!app) return;
    var pg = pages.fun, set = function () {
      var on = !!app.querySelector(':scope > .kg-stage') && pageOpen === 'fun', was = document.documentElement.classList.contains('kjt-fun-play');
      document.documentElement.classList.toggle('kjt-fun-play', on);
      if (on && !was) { try { d.defaultView.scrollTo(0, 0); } catch (e) {} try { history.pushState({ kjtPage: 'fun', sub: 1 }, ''); } catch (e) {} }
      if (!on && was && history.state && history.state.sub && pageOpen === 'fun') { quietPop = true; try { history.back(); } catch (e) { quietPop = false; } }
    };
    if (pg) pg.onBack = function () { var b = d.querySelector('.kg-back'); if (b && app.querySelector(':scope > .kg-stage')) { b.click(); return true; } return false; };
    new MutationObserver(set).observe(app, { childList: true }); set();
  }
  function funFrame(body, join, game) {
    var u = new URL(FUN, location.href); u.searchParams.set('kjt_embed', '1');
    /* 4.43.0: a friend's game code opens that game, ready to join */
    if (join && /^[a-z]+$/.test(game || '')) { u.searchParams.set('kg_join', join); u.hash = '#play-' + game; }
    body.innerHTML = '<p class="kjt-page__wait"></p><iframe class="kjt-page__frame" title="" allow="fullscreen; web-share; clipboard-write"></iframe>';
    body.querySelector('.kjt-page__wait').textContent = T('Loading…');
    var fr = body.querySelector('iframe'); fr.title = T('Good Fun');
    fr.addEventListener('load', function () { body.classList.add('is-loaded'); setTimeout(function () { keepFun(fr); }, 1500); playWatch(fr); });
    fr.src = u.href;
  }
  /* in the app, once: the games are prepared in the background a little after the app opens */
  if (FUN) setTimeout(function () {
    var k = ''; try { k = localStorage.getItem('kjt_fun_kept') || ''; } catch (e) {}
    if (k || !navigator.onLine) return; var body = page('fun', 'Good Fun').querySelector('.kjt-page__body'); if (!body.firstChild) funFrame(body);
  }, 15000);
  function openFun(join, game) {
    if (!FUN) return; var pg = page('fun', 'Good Fun'), body = pg.querySelector('.kjt-page__body');
    if (!body.firstChild || join) funFrame(body, join, game);
    showPage('fun');
  }
  function votdShow() {
    var D = votdData(); if (!D) return;
    if (!votd) {
      votd = document.createElement('section'); votd.className = 'kjt-votd'; votd.setAttribute('aria-label', T('Verse of the day'));
      votd.innerHTML = '<p class="kjt-votd__k"></p><p class="kjt-votd__ref"></p><p class="kjt-votd__t"></p><div class="kjt-votd__b"><button type="button" data-v="copy"></button><button type="button" data-v="share"></button><button type="button" data-v="read"></button></div>';
      votd.querySelector('.kjt-votd__k').textContent = '📖 ' + T('Verse of the day');
      var lab = { copy: '⎘ ' + T('Copy'), share: '↗ ' + T('Share'), read: T('Read the chapter'), hide: '✕' };
      [].forEach.call(votd.querySelectorAll('[data-v]'), function (b) { b.textContent = lab[b.dataset.v]; if (b.dataset.v === 'hide') { b.title = T('Hide for today'); b.setAttribute('aria-label', T('Hide for today')); } });
      votd.addEventListener('click', function (e) {
        var b = e.target.closest('[data-v]'); if (!b) return; var D2 = votdData(); if (!D2) return; var out = D2.ref + '\n“' + D2.text + '”';
        var copy = function () { var ok = function () { var c = votd.querySelector('[data-v="copy"]'); c.textContent = '✓ ' + T('Copied'); setTimeout(function () { c.textContent = '⎘ ' + T('Copy'); }, 1800); };
          if (navigator.clipboard && navigator.clipboard.writeText) navigator.clipboard.writeText(out).then(ok, function () {}); else { var t = document.createElement('textarea'); t.value = out; document.body.appendChild(t); t.select(); try { document.execCommand('copy'); ok(); } catch (x) {} t.remove(); } };
        if (b.dataset.v === 'copy') copy();
        else if (b.dataset.v === 'share') { if (navigator.share) navigator.share({ title: D2.ref, text: out, url: D2.link }).catch(function () {}); else copy(); }
        else if (b.dataset.v === 'read') { closePage(); if (D2.hash) location.hash = D2.hash; window.scrollTo({ top: 0, behavior: 'smooth' }); }
      });
      todayBody.insertBefore(votd, todayCards.nextSibling);
    }
    votd.querySelector('.kjt-votd__ref').textContent = D.ref; votd.querySelector('.kjt-votd__t').textContent = '“' + D.text + '”';
    votd.hidden = false;
  }
  /* ---------- 4.38.0: signing in without leaving the app: an email, then the 6-digit code from that email ---------- */
  var sheet = null;
  function ajaxUrl() { return (window.KJTB_OFFLINE_CONFIG && KJTB_OFFLINE_CONFIG.ajax) || '/wp-admin/admin-ajax.php'; }
  function postUrl() { return ajaxUrl().replace(/admin-ajax\.php.*$/, 'admin-post.php'); }
  function backUrl() { var u = new URL(location.href); ['kjtb_email_status', 'kjtb_code', 'kjt_sso'].forEach(function (k) { u.searchParams.delete(k); }); u.searchParams.set('kjt_app', '1'); return u.href; }
  /* 4.40.0: signing in, all inside the app: a study key (no email), an email code, or a password */
  function nonces() { return fetch(ajaxUrl() + '?action=kjtb_email_nonce', { credentials: 'same-origin', cache: 'no-store' }).then(function (r) { return r.json(); }).then(function (j) { return j.data || {}; }); }
  function signedNow(how) { try { localStorage.setItem('kjtb_was_signed', '1'); } catch (x) {} var nu = new URL(backUrl()); nu.searchParams.set('kjt_si', String(Date.now())); if (how) nu.searchParams.set('kjt_acct', how); location.replace(nu.href); }
  function signIn() {
    if (!sheet) {
      sheet = document.createElement('div'); sheet.className = 'kjt-more kjt-signin'; sheet.setAttribute('role', 'dialog'); sheet.setAttribute('aria-label', T('Sign in'));
      sheet.innerHTML = '<div class="kjt-signin__in"><p class="kjt-signin__h"></p><p class="kjt-signin__p"></p>'
        + '<div class="kjt-signin__seg" role="tablist"><button type="button" data-m="key"></button><button type="button" data-m="mail"></button><button type="button" data-m="pw"></button></div>'
        + '<div class="kjt-signin__m" data-m="key"><p class="kjt-signin__s"></p><form class="kjt-signin__fk"><input type="text" name="n" maxlength="40" autocomplete="username"><div class="kjt-signin__pwrow"><input type="password" name="k" required autocapitalize="characters" spellcheck="false" autocomplete="current-password" placeholder="KJT-XXXX-XXXX-XXXX-XXXX"><button type="button" class="kjt-signin__eye">👁</button></div><button type="submit" class="kjt-signin__go"></button></form>'
        + '<p class="kjt-signin__or"></p><form class="kjt-signin__fn"><input type="text" name="n" maxlength="40" autocomplete="nickname"><button type="submit" class="kjt-signin__go kjt-signin__go--line"></button></form></div>'
        + '<div class="kjt-signin__m" data-m="mail" hidden><p class="kjt-signin__s"></p><form class="kjt-signin__f1"><input type="email" required autocomplete="email" inputmode="email"><button type="submit" class="kjt-signin__go"></button></form>'
        + '<form class="kjt-signin__f2" hidden><input type="text" required inputmode="numeric" autocomplete="one-time-code" maxlength="7" placeholder="123456"><button type="submit" class="kjt-signin__go"></button></form></div>'
        + '<div class="kjt-signin__m" data-m="pw" hidden><p class="kjt-signin__s"></p><form class="kjt-signin__fp"><input type="text" name="log" required autocomplete="username" autocapitalize="none"><input type="password" name="pwd" required autocomplete="current-password"><button type="submit" class="kjt-signin__go"></button></form></div>'
        + '<div class="kjt-signin__newkey" hidden><p class="kjt-signin__s"></p><p class="kjt-signin__key"></p><p class="kjt-signin__keyb"><button type="button" class="kjt-signin__copy"></button><button type="button" class="kjt-signin__done kjt-signin__go"></button></p></div>'
        + '<p class="kjt-signin__msg" role="status"></p><p class="kjt-signin__end"><button type="button" class="kjt-signin__close"></button></p></div>';
      root.appendChild(sheet);
      var Q = function (c) { return sheet.querySelector(c); }, msg = Q('.kjt-signin__msg'), token = '', email = '';
      Q('.kjt-signin__h').textContent = T('Sign in');
      Q('.kjt-signin__p').textContent = T('Your study, notes and progress follow you on all your devices. No password needed.');
      var segs = sheet.querySelectorAll('.kjt-signin__seg button');
      segs[0].textContent = '🔑 ' + T('Study key'); segs[1].textContent = '✉ ' + T('Email code'); segs[2].textContent = '🔒 ' + T('Password');
      var mode = function (m) { [].forEach.call(segs, function (b) { b.classList.toggle('on', b.dataset.m === m); }); [].forEach.call(sheet.querySelectorAll('.kjt-signin__m'), function (d) { d.hidden = d.dataset.m !== m; }); msg.textContent = ''; var i = sheet.querySelector('.kjt-signin__m:not([hidden]) form:not([hidden]) input:not([name="n"])'); if (i) setTimeout(function () { i.focus(); }, 60); };
      [].forEach.call(segs, function (b) { b.addEventListener('click', function () { mode(b.dataset.m); }); });
      var ms = sheet.querySelectorAll('.kjt-signin__m .kjt-signin__s');
      ms[0].textContent = T('Private, with no email: your study key opens your account on any device.');
      ms[1].textContent = T('Type your email. We send you a 6-digit code: type it here and you are signed in on this phone.');
      ms[2].textContent = T('For accounts that have a password.');
      var fk = Q('.kjt-signin__fk'), fn = Q('.kjt-signin__fn'), f1 = Q('.kjt-signin__f1'), f2 = Q('.kjt-signin__f2'), fp = Q('.kjt-signin__fp');
      fk.n.placeholder = T('Your name (optional)'); fk.querySelector('.kjt-signin__go').textContent = T('Open my account');
      Q('.kjt-signin__or').textContent = T('No study key yet? Create one: no email, no password.');
      fn.n.placeholder = T('Your name (optional)'); fn.querySelector('button').textContent = '✨ ' + T('Create my study key');
      Q('.kjt-signin__eye').addEventListener('click', function () { var k = fk.k; k.type = k.type === 'password' ? 'text' : 'password'; });
      f1.querySelector('input').placeholder = T('Your email'); f1.querySelector('button').textContent = T('Send me a code');
      f2.querySelector('button').textContent = T('Sign in');
      fp.log.placeholder = T('Username or email'); fp.pwd.placeholder = T('Password'); fp.querySelector('button').textContent = T('Sign in');
      Q('.kjt-signin__close').textContent = T('Close');
      Q('.kjt-signin__close').addEventListener('click', function () { sheet.hidden = true; });
      var post = function (data) { return fetch(postUrl(), { method: 'POST', body: new URLSearchParams(data), credentials: 'same-origin', redirect: 'follow' }).then(function (r) { return new URL(r.url); }); };
      var busy = function (f, on) { [].forEach.call(f.querySelectorAll('button'), function (b) { b.disabled = on; }); };
      var fail = function () { msg.textContent = T('Could not sign in. Check your connection and try again.'); };
      /* study key */
      fk.addEventListener('submit', function (e) {
        e.preventDefault(); busy(fk, true); msg.textContent = T('Signing in…');
        nonces().then(function (n) { return post({ action: 'kjtb_key_signin', kjtb_key_nonce: n.key_in, kjtb_key: fk.k.value, kjtb_name: fk.n.value, kjtb_return: backUrl() }); }).then(function (u) {
          var st = u.searchParams.get('kjtb_key_status');
          if (st === 'signed_in') { msg.textContent = '✓ ' + T('Signed in'); signedNow(); return; }
          msg.textContent = st === 'limit' ? T('Too many tries. Wait a minute, then try again.') : T('That study key is not right. Check it and try again.');
        }).catch(fail).then(function () { busy(fk, false); });
      });
      fn.addEventListener('submit', function (e) {
        e.preventDefault(); busy(fn, true); msg.textContent = T('Creating your study…');
        nonces().then(function (n) { return post({ action: 'kjtb_key_create', kjtb_key_nonce: n.key_new, kjtb_name: fn.n.value, kjtb_return: backUrl() }); }).then(function (u) {
          var st = u.searchParams.get('kjtb_key_status');
          if (st !== 'created') { msg.textContent = st === 'limit' ? T('Too many tries. Wait a minute, then try again.') : T('Could not create your study. Try again.'); return; }
          return fetch(ajaxUrl() + '?action=kjtb_app_newkey', { credentials: 'same-origin', cache: 'no-store' }).then(function (r) { return r.json(); }).then(function (j) {
            var key = (j && j.data && j.data.key) || ''; if (!key) { signedNow(); return; }
            [].forEach.call(sheet.querySelectorAll('.kjt-signin__m, .kjt-signin__seg, .kjt-signin__p'), function (x) { x.hidden = true; });
            var nk = Q('.kjt-signin__newkey'); nk.hidden = false; msg.textContent = '';
            nk.querySelector('.kjt-signin__s').textContent = T('Your private study key. Keep it safe: it is the only way into your study on another device. We cannot show it to anyone else.');
            nk.querySelector('.kjt-signin__key').textContent = key;
            var cp = nk.querySelector('.kjt-signin__copy'); cp.textContent = '⎘ ' + T('Copy');
            cp.onclick = function () { if (navigator.clipboard) navigator.clipboard.writeText(key).then(function () { cp.textContent = '✓ ' + T('Copied'); }, function () {}); };
            var dn = nk.querySelector('.kjt-signin__done'); dn.textContent = T('I have saved it'); dn.onclick = function () { signedNow(); };
          });
        }).catch(fail).then(function () { busy(fn, false); });
      });
      /* email code */
      f1.addEventListener('submit', function (e) {
        e.preventDefault(); email = f1.querySelector('input').value.trim(); if (!email) return; busy(f1, true); msg.textContent = T('Sending…');
        nonces().then(function (n) { return post({ action: 'kjtb_email_request', kjtb_email_nonce: n.nonce, kjtb_email: email, kjtb_return: backUrl() }); }).then(function (u) {
          var st = u.searchParams.get('kjtb_email_status'); token = u.searchParams.get('kjtb_code') || '';
          if (st === 'limit') { msg.textContent = T('Too many tries. Wait a minute, then try again.'); return; }
          if (!token) { msg.textContent = T('Could not send the code. Check your connection and try again.'); return; }
          f1.hidden = true; f2.hidden = false; msg.textContent = T('We sent a 6-digit code to') + ' ' + email + '. ' + T('Check your email (and spam).'); f2.querySelector('input').focus();
        }).catch(function () { msg.textContent = T('Could not send the code. Check your connection and try again.'); }).then(function () { busy(f1, false); });
      });
      f2.addEventListener('submit', function (e) {
        e.preventDefault(); var code = f2.querySelector('input').value.replace(/\D/g, ''); if (code.length !== 6) { msg.textContent = T('Enter the 6 digits from the email.'); return; }
        busy(f2, true); msg.textContent = T('Signing in…');
        post({ action: 'kjtb_email_code', kjtb_code_token: token, kjtb_code: code }).then(function (u) {
          var st = u.searchParams.get('kjtb_email_status');
          if (st === 'signed_in' || st === 'created') { msg.textContent = '✓ ' + T('Signed in'); signedNow(); return; }
          if (st === 'code_wrong') { token = u.searchParams.get('kjtb_code') || token; msg.textContent = T('That code is not right. Try again.'); }
          else { msg.textContent = T('The code has expired. Ask for a new one.'); f2.hidden = true; f1.hidden = false; }
        }).catch(fail).then(function () { busy(f2, false); });
      });
      /* password (inside the app; no WordPress page) */
      fp.addEventListener('submit', function (e) {
        e.preventDefault(); busy(fp, true); msg.textContent = T('Signing in…');
        nonces().then(function (n) { return fetch(ajaxUrl(), { method: 'POST', credentials: 'same-origin', body: new URLSearchParams({ action: 'kjtb_app_pw', nonce: n.pw, log: fp.log.value, pwd: fp.pwd.value }) }); })
          .then(function (r) { return r.json(); }).then(function (j) {
            if (j && j.success) { msg.textContent = '✓ ' + T('Signed in'); signedNow(); return; }
            msg.textContent = j && j.data && j.data.code === 'limit' ? T('Too many tries. Wait a minute, then try again.') : T('The username or password is not right.');
          }).catch(fail).then(function () { busy(fp, false); });
      });
      sheet.kjtMode = mode;
    }
    sheet.hidden = false; sheet.kjtMode('key');
  }
  /* 4.40.0 · My account, inside the app */
  function openAccount() {
    if (!document.body.classList.contains('logged-in')) { signIn(); return; }
    var pg = page('account', 'My account'), body = pg.querySelector('.kjt-page__body');
    showPage('account');
    body.innerHTML = '<div class="kap kjt-acct"><p class="kap-note">' + T('Loading…') + '</p></div>';
    var box = body.firstChild;
    fetch(ajaxUrl() + '?action=kjtb_app_me', { credentials: 'same-origin', cache: 'no-store' }).then(function (r) { return r.json(); }).then(function (j) {
      var me = (j && j.data) || {}; box.innerHTML = '';
      var mk = function (tag, cls, txt) { var e = document.createElement(tag); if (cls) e.className = cls; if (txt != null) e.textContent = txt; return e; };
      var hd = mk('section', 'kjt-acct__me'); hd.append(mk('span', 'kjt-acct__av', ((me.name || '✓').trim()[0] || '✓').toUpperCase()), mk('strong', null, me.name || T('My study')), mk('small', null, me.email || (me.key ? T('Signed in with a study key') : T('Signed in'))));
      box.appendChild(hd);
      var row = function (icon, title, sub, fn) { var b = mk('button', 'kjt-acct__row'); b.type = 'button'; b.append(mk('span', 'kjt-acct__i', icon), mk('span', 'kjt-acct__t', title), mk('small', null, sub || '')); b.addEventListener('click', fn); box.appendChild(b); return b; };
      var keyRow = row('🔑', T('My study key'), me.key ? T('Show it, to open your study on another device') : T('Add a study key, to sign in with no email'), function () {
        nonces().then(function (n) { return fetch(ajaxUrl() + '?action=kjtb_app_key&nonce=' + encodeURIComponent(n.out), { credentials: 'same-origin', cache: 'no-store' }); }).then(function (r) { return r.json(); }).then(function (k) {
          var d = (k && k.data) || {}, out = keyRow.querySelector('small');
          if (d.state === 'ok') { out.textContent = d.key; out.classList.add('kjt-acct__key'); if (navigator.clipboard) navigator.clipboard.writeText(d.key).then(function () { out.textContent = d.key + '  ✓ ' + T('Copied'); }, function () {}); }
          else openWeb(myUrl('#kjtb-key-panel'), T('My study key'));
        });
      });
      row('⇅', T('Backup & restore'), T('Save your study as a file, or bring one back'), function () { closePage(); openSj('study'); setTimeout(function () { var b = document.querySelector('[data-kjtb-toggle="kjtb-backup-panel"]'); if (b) b.click(); }, 400); });
      row('⚙', T('Account settings'), T('Name, email, Kids Corner reading, delete'), function () { openWeb(myUrl('#my-settings'), T('My account')); });
      row('🚪', T('Sign out'), T('On this phone'), function () {
        nonces().then(function (n) { return fetch(ajaxUrl(), { method: 'POST', credentials: 'same-origin', body: new URLSearchParams({ action: 'kjtb_app_out', nonce: n.out }) }); }).then(function () { try { localStorage.removeItem('kjtb_was_signed'); } catch (x) {} var nu = new URL(backUrl()); nu.searchParams.set('kjt_si', String(Date.now())); location.replace(nu.href); });
      });
    }).catch(function () { box.innerHTML = '<p class="kap-note">' + T('No internet now. Your study is kept on this phone and is sent when the internet is back.') + '</p>'; });
  }
  /* 4.47.0 (app 2.0) · About Bible Corner, a page of the app (kept on the phone for when there is no internet) */
  function openAbout() {
    var pg = page('about', 'About Bible Corner'), body = pg.querySelector('.kjt-page__body'), lang = (document.documentElement.lang || 'en').slice(0, 2), KEY = 'kjt_about_' + lang;
    showPage('about');
    var N = window.KJTNative, ic = (window.KJTB_OFFLINE_CONFIG && KJTB_OFFLINE_CONFIG.icon) || '';
    body.innerHTML = '<div class="kap kjt-about"><div class="kjt-about__head">' + (ic ? '<img alt="" width="72" height="72" src="' + ic + '">' : '') + '<div><strong>Bible Corner - KJT</strong><small></small></div></div><div class="kjt-about__body"></div><div class="kjt-about__more"></div></div>';
    body.querySelector('.kjt-about__head small').textContent = (N && N.version ? T('App version') + ' ' + N.version + ' · ' : '') + T('The Holy Bible, to read, hear and study');
    var main = body.querySelector('.kjt-about__body'), more = body.querySelector('.kjt-about__more'), kept = '';
    try { kept = localStorage.getItem(KEY) || ''; } catch (e) {}
    main.innerHTML = kept || '<p class="kap-note">' + T('Loading…') + '</p>';
    fetch(ajaxUrl() + '?action=kjtb_app_about&lang=' + encodeURIComponent(lang), { credentials: 'omit' }).then(function (r) { return r.json(); }).then(function (j) {
      if (j && j.success && j.data && j.data.html) { main.innerHTML = j.data.html; try { localStorage.setItem(KEY, j.data.html); } catch (e) {} }
    }).catch(function () { if (!kept) main.innerHTML = '<p class="kap-note">' + T('Open this page once with internet: it is then kept on this device.') + '</p>'; });
    var mk = function (txt, fn) { var b = document.createElement('button'); b.type = 'button'; b.className = 'kjt-about__btn'; b.textContent = txt; b.addEventListener('click', fn); more.appendChild(b); };
    mk('✝ Knowing Jesus Today', function () { var a = document.querySelector('.bc-credit a'); openWeb(a ? a.href : 'https://knowingjesus.today/', 'Knowing Jesus Today'); });
    if (N) mk('🛠 ' + T('Report a problem'), openReport);
  }
  /* 4.51.0 · Settings: Language, Notifications, Talk to us, About Bible Corner, Report a problem (and, for the website's admins, the daily post) */
  var SETTINGS = [
    ['lang', '🌐', 'Language', function () { openLang(); }],
    ['notes', '🔔', 'Notifications', function () { openNotes(); }],
    ['talk', '✉', 'Talk to us', function () { click(document.querySelector('.kjt-talk__btn--mail')); }],
    ['about', 'ℹ', 'About Bible Corner', function () { openAbout(); }],
    ['report', '🛠', 'Report a problem', function () { openReport(); }]
  ];
  function openSettings() {
    var pg = page('settings', 'Settings'), body = pg.querySelector('.kjt-page__body');
    showPage('settings');
    body.innerHTML = ''; var box = document.createElement('div'); box.className = 'kap kjt-set'; body.appendChild(box);
    function row(k, ic, t, fn) { var b = document.createElement('button'); b.type = 'button'; b.className = 'kjt-more__row kjt-more__row--set kjt-set__row'; b.dataset.k = k;
      b.innerHTML = '<span class="kjt-more__i" aria-hidden="true">' + ic + '</span><span class="kjt-more__t"></span><span class="kjt-set__go" aria-hidden="true">›</span>'; b.querySelector('.kjt-more__t').textContent = lbl(t); b.addEventListener('click', fn); box.appendChild(b); return b; }
    SETTINGS.forEach(function (it) { var n = NEEDS[it[0]]; if (n && !document.querySelector(n)) return; row(it[0], it[1], it[2], it[3]); });
    dpInfo().then(function (d) { if (d && !box.querySelector('[data-k=post]')) row('post', '📣', 'Daily verse post', openPost).classList.add('kjt-set__row--admin'); }, function () {});
  }
  /* 4.51.0 (app 2.2) · The daily Verse of the day post, for the website's admins: the picture in each chosen language and its words,
     sent with one tap to the Telegram channel and groups (set in WordPress: Tools > App notifications), or shared (SimpleX and others) */
  var DP_LANGS = [['en', 'English', 'eng-kjv', 'VERSE OF THE DAY'], ['ar', 'العربية', 'arb-vd', 'آية اليوم'], ['el', 'Ελληνικά', 'grcorth', 'ΕΔΑΦΙΟ ΤΗΣ ΗΜΕΡΑΣ'], ['ru', 'Русский', 'russyn', 'СТИХ ДНЯ'], ['zh', '中文', 'cmn-cu89s', '每日经文'], ['fr', 'Français', 'fraLSG', 'VERSET DU JOUR'], ['hi', 'हिन्दी', 'hin2017', 'आज का वचन'], ['es', 'Español', 'spaRV1909', 'VERSÍCULO DEL DÍA'], ['tl', 'Tagalog', 'tglulb', 'TALATA NG ARAW']];
  var dpCache = null;
  function dpInfo(fresh) {
    if (dpCache && !fresh) return dpCache;
    dpCache = fetch(ajaxUrl() + '?action=kjtb_dpost_info&_=' + Date.now(), { credentials: 'same-origin' }).then(function (r) { return r.status === 403 || r.status === 400 ? null : r.json(); }).then(function (j) { return j && j.success ? j.data : null; });
    dpCache.catch(function () { dpCache = null; }); return dpCache;
  }
  function dpGet(k, d) { try { var v = JSON.parse(localStorage.getItem('kjt_dp_' + k) || 'null'); return v == null ? d : v; } catch (e) { return d; } }
  function dpSet(k, v) { try { localStorage.setItem('kjt_dp_' + k, JSON.stringify(v)); } catch (e) {} }
  function openPost() {
    var pg = page('post', 'Daily verse post'), body = pg.querySelector('.kjt-page__body'), N = window.KJTNative || {};
    showPage('post');
    body.innerHTML = ''; var box = document.createElement('div'); box.className = 'kap kjt-dp'; body.appendChild(box);
    function note(t) { box.innerHTML = ''; var p = document.createElement('p'); p.className = 'kap-note'; p.textContent = t; box.appendChild(p); }
    note(T('Loading…'));
    dpInfo(true).then(function (info) {
      if (!info) { note('This page is for the website\'s administrators. Sign in with your admin account (menu › My account), then open it again.'); return; }
      draw(info);
    }, function () { note(T('Open this page once with internet: it is then kept on this device.')); });
    function el(tag, cls, text) { var n = document.createElement(tag); if (cls) n.className = cls; if (text != null) n.textContent = text; return n; }
    function draw(info) {
      box.innerHTML = '';
      box.appendChild(el('p', 'kjt-dp__lead', 'The Verse of the day as a picture and words in each language you tick. Look at them, then send with one tap.'));
      if (!info.telegram) box.appendChild(el('p', 'kjt-dp__warn', 'Telegram is not set up yet: in WordPress, Tools › App notifications › Daily Verse of the day post (the bot\'s token and your channel and groups). Share works already.'));
      /* the morning reminder (app 2.2) */
      if (N.setPostReminder) {
        var rm = N.postReminder ? N.postReminder() : {}, rw = el('div', 'kjt-dp__rem'), cb = el('input'); cb.type = 'checkbox'; cb.checked = !!rm.on;
        var tm = el('input'); tm.type = 'time'; tm.value = ('0' + (rm.h != null ? rm.h : 7)).slice(-2) + ':' + ('0' + (rm.m || 0)).slice(-2);
        var lb = el('label'); lb.appendChild(cb); lb.appendChild(document.createTextNode(' 🔔 Remind me every morning at ')); rw.appendChild(lb); rw.appendChild(tm);
        var save = function () { var p = (tm.value || '07:00').split(':'); N.setPostReminder(cb.checked, +p[0], +p[1], 'Verse of the day', 'Today\'s post is ready: look and send.'); };
        cb.addEventListener('change', save); tm.addEventListener('change', save); box.appendChild(rw);
      }
      /* where to (Telegram) */
      var picked = dpGet('chats', null), chatBox = el('div', 'kjt-dp__chats');
      if (info.telegram) {
        chatBox.appendChild(el('strong', '', 'Telegram: '));
        info.chats.forEach(function (c) { var l = el('label', 'kjt-dp__chip'), x = el('input'); x.type = 'checkbox'; x.value = c.i; x.checked = !picked || picked.indexOf(c.i) >= 0; l.appendChild(x); l.appendChild(document.createTextNode(' ' + c.l)); chatBox.appendChild(l); });
        chatBox.addEventListener('change', function () { dpSet('chats', chosenChats()); });
        box.appendChild(chatBox);
      }
      function chosenChats() { return [].map.call(chatBox.querySelectorAll('input:checked'), function (x) { return +x.value; }); }
      /* the languages */
      var langs = dpGet('langs', null) || info.langs || ['en'], lw = el('div', 'kjt-dp__langs');
      DP_LANGS.forEach(function (L) { var l = el('label', 'kjt-dp__chip'), x = el('input'); x.type = 'checkbox'; x.value = L[0]; x.checked = langs.indexOf(L[0]) >= 0; l.appendChild(x); l.appendChild(document.createTextNode(' ' + L[1])); lw.appendChild(l); });
      box.appendChild(lw);
      var all = el('button', 'kjt-dp__all', '📤 Send all to Telegram'); all.type = 'button'; all.hidden = !info.telegram; box.appendChild(all);
      var list = el('div', 'kjt-dp__list'); box.appendChild(list);
      var cards = {};
      function sync() {
        langs = [].map.call(lw.querySelectorAll('input:checked'), function (x) { return x.value; }); dpSet('langs', langs);
        DP_LANGS.forEach(function (L) { var on = langs.indexOf(L[0]) >= 0; if (on && !cards[L[0]]) { cards[L[0]] = card(L); list.appendChild(cards[L[0]].el); } if (cards[L[0]]) cards[L[0]].el.hidden = !on; });
        DP_LANGS.forEach(function (L) { if (cards[L[0]]) list.appendChild(cards[L[0]].el); });
        all.disabled = !langs.length;
      }
      lw.addEventListener('change', sync);
      all.addEventListener('click', function () {
        var todo = DP_LANGS.filter(function (L) { return langs.indexOf(L[0]) >= 0 && cards[L[0]] && cards[L[0]].ready(); }).map(function (L) { return cards[L[0]]; });
        if (!todo.length) return; all.disabled = true;
        (function next(i) { if (i >= todo.length) { all.disabled = false; return; } todo[i].send().then(function () { next(i + 1); }); })(0);
      });
      function card(L) {
        var c = el('section', 'kjt-dp__card'), h = el('h3', '', L[1]), st = el('p', 'kjt-dp__st'), img = el('img', 'kjt-dp__img'), cap = el('textarea', 'kjt-dp__cap'), row = el('div', 'kjt-dp__btns');
        var tg = el('button', 'kjt-dp__tg', '📤 Telegram'), sh = el('button', 'kjt-dp__sh', '↗ ' + T('Share')); tg.type = sh.type = 'button'; tg.hidden = !info.telegram;
        img.alt = ''; cap.rows = 6; cap.dir = 'auto'; c.appendChild(h); c.appendChild(st); c.appendChild(img); c.appendChild(cap); row.appendChild(tg); row.appendChild(sh); c.appendChild(row);
        var b64 = '', ok = false, lg = info.log && info.log[L[0]];
        function posted(t) { st.textContent = '✓ Sent today at ' + t; st.className = 'kjt-dp__st is-ok'; tg.textContent = '📤 Send again'; }
        if (lg && lg.d === info.today) posted(lg.t); else st.textContent = '';
        tg.disabled = sh.disabled = true; img.src = ''; cap.value = T('Loading…');
        fetch(ajaxUrl() + '?action=kjtb_app_notices&since=0&votd=1&lang=' + L[0] + '&tr=' + encodeURIComponent(L[2]) + '&_=' + Date.now(), { credentials: 'omit' }).then(function (r) { return r.json(); }).then(function (j) {
          var v = j && j.success && j.data && j.data.votd; if (!v || !v.text) throw new Error('none');
          var bib = (window.KJTB && KJTB.versions && KJTB.versions[L[2]] && KJTB.versions[L[2]][1]) || '', rtl = /[֐-ࣿ]/.test(v.text);
          var date = ''; try { date = new Date().toLocaleDateString(L[0] === 'tl' ? 'fil' : L[0], { day: 'numeric', month: 'long', year: 'numeric' }); } catch (e) {}
          if (!window.KJTB_VERSE_CARD) throw new Error('card');
          var cv = KJTB_VERSE_CARD({ text: v.text, ref: v.ref, bible: bib, kicker: L[3], date: date }), url = cv.toDataURL('image/png');
          b64 = url.split(',')[1]; img.src = url;
          var site = location.origin && /biblecorner/.test(location.host) ? location.origin + '/' : 'https://biblecorner.com/';
          cap.value = '☦ ' + L[3] + (date ? ' · ' + date : '') + '\n\n' + (rtl ? '«' + v.text + '»' : '“' + v.text + '”') + '\n— ' + v.ref + (bib ? ' (' + bib + ')' : '') + '\n\n' + site;
          ok = true; tg.disabled = sh.disabled = false;
          if (v.tr && v.tr !== L[2]) { st.textContent = '⚠ ' + (bib || L[2]) + ' is not on the website: the verse is in another Bible (' + v.tr + '). Install it in KJT Local Bible > Bibles before sending.'; st.className = 'kjt-dp__st is-bad'; }
        }).catch(function (e) { cap.value = ''; st.textContent = e && e.message === 'card' ? 'The picture maker is not on this page: open Read once, then come back.' : 'The Verse of the day could not be loaded (internet?).'; st.className = 'kjt-dp__st is-bad'; });
        function send() {
          var ch = chosenChats(); if (!ok) return Promise.resolve();
          if (!ch.length) { st.textContent = 'Tick at least one Telegram chat above.'; st.className = 'kjt-dp__st is-bad'; return Promise.resolve(); }
          tg.disabled = true; st.textContent = 'Sending…'; st.className = 'kjt-dp__st';
          var fd = new FormData(); fd.append('action', 'kjtb_dpost_send'); fd.append('nonce', info.nonce); fd.append('img', b64); fd.append('caption', cap.value); fd.append('lang', L[0]); fd.append('chats', ch.join(','));
          return fetch(ajaxUrl(), { method: 'POST', body: fd, credentials: 'same-origin' }).then(function (r) { return r.json(); }).then(function (j) {
            var sent = (j && j.success && j.data && j.data.sent) || [], good = sent.filter(function (x) { return x.ok; }), bad = sent.filter(function (x) { return !x.ok; });
            if (good.length && !bad.length) { var t = new Date(); posted(('0' + t.getHours()).slice(-2) + ':' + ('0' + t.getMinutes()).slice(-2)); st.textContent += ' · ' + good.map(function (x) { return x.l; }).join(', '); }
            else { st.textContent = (good.length ? '✓ ' + good.map(function (x) { return x.l; }).join(', ') + ' · ' : '') + '✗ ' + (bad.length ? bad.map(function (x) { return x.l + ': ' + x.err; }).join(' · ') : 'Not sent (' + ((j && j.data && j.data.why) || 'error') + ')'); st.className = 'kjt-dp__st is-bad'; }
          }).catch(function () { st.textContent = '✗ Not sent: no internet?'; st.className = 'kjt-dp__st is-bad'; }).then(function () { tg.disabled = false; });
        }
        tg.addEventListener('click', send);
        sh.addEventListener('click', function () {
          if (!ok) return; var name = 'verse-of-the-day-' + L[0] + '.png';
          if (N.shareImage) { N.shareImage(b64, name, cap.value); return; }
          fetch(img.src).then(function (r) { return r.blob(); }).then(function (bl) { var f = new File([bl], name, { type: 'image/png' });
            if (navigator.canShare && navigator.canShare({ files: [f] })) return navigator.share({ files: [f], text: cap.value });
            var a = document.createElement('a'); a.href = img.src; a.download = name; document.body.appendChild(a); a.click(); a.remove();
          }).catch(function () {});
        });
        return { el: c, send: send, ready: function () { return ok; } };
      }
      sync();
    }
  }
  /* 4.47.0 (app 2.0) · Report a problem: what is sent is shown first, and nothing is sent until Send is tapped */
  function openReport() {
    var pg = page('report', 'Report a problem'), body = pg.querySelector('.kjt-page__body'), N = window.KJTNative || {};
    showPage('report');
    var errs = []; try { errs = N.errors ? N.errors() : []; } catch (e) {}
    var ua = navigator.userAgent, andr = (/Android [\d.]+/.exec(ua) || [''])[0], chrome = (/Chrome\/[\d]+/.exec(ua) || [''])[0];
    var info = 'App ' + (N.version || '?') + ' · ' + (andr || 'Android ?') + ' · ' + chrome + ' · ' + T('Language') + ': ' + (document.documentElement.lang || 'en') + ' · ' + T('Bible') + ': ' + (($('kjtb-translation') || {}).value || '') + ' · ' + T('Screen') + ': ' + screen.width + '×' + screen.height + ' · ' + (navigator.onLine ? 'online' : 'offline') + (errs.length ? '\n' + errs.slice(-10).join('\n') : '');
    body.innerHTML = '<div class="kap kjt-report"><p></p><textarea rows="6" maxlength="2000"></textarea><details><summary></summary><pre></pre></details><button type="button" class="kjt-report__send"></button><p class="kjt-report__msg" aria-live="polite"></p></div>';
    var P = body.querySelector('p'), ta = body.querySelector('textarea'), pre = body.querySelector('pre'), send = body.querySelector('.kjt-report__send'), msg = body.querySelector('.kjt-report__msg');
    P.textContent = T('Tell us what went wrong, and what you were doing just before. No name, email or account is sent: only what you write and the details below.');
    ta.placeholder = T('What happened?'); body.querySelector('summary').textContent = T('Details sent with it'); pre.textContent = info; send.textContent = T('Send');
    send.addEventListener('click', function () {
      if (send.disabled) return; if (!ta.value.trim()) { msg.textContent = T('Please write a few words first.'); ta.focus(); return; }
      if (!navigator.onLine) { msg.textContent = T('This needs the internet. Try again when you are connected.'); return; }
      send.disabled = true; msg.textContent = T('Sending…');
      fetch(ajaxUrl(), { method: 'POST', credentials: 'omit', body: new URLSearchParams({ action: 'kjtb_app_report', msg: ta.value, info: info }) }).then(function (r) { return r.json(); }).then(function (j) {
        if (j && j.success) { msg.textContent = '✓ ' + T('Thank you! Your report was sent.'); ta.value = ''; try { sessionStorage.removeItem('kjt_errs'); } catch (e) {} }
        else { send.disabled = false; msg.textContent = T('Could not send. Please try again later.'); }
      }).catch(function () { send.disabled = false; msg.textContent = T('Could not send. Please try again later.'); });
    });
  }
  /* 4.48.0 · The Holy Fathers: their writings, a page of the app (assets/fathers.js, loaded the first time);
     a Father's writings can be kept on the phone to read without internet */
  var hfLoading = null;
  function openFathers() {
    var pg = page('fathers', 'The Holy Fathers'), body = pg.querySelector('.kjt-page__body');
    showPage('fathers');
    if (pg.dataset.made) return;
    var src = APPJS ? APPJS.replace(/app-pages\.js(\?.*)?$/, 'fathers.js$1') : '';
    if (!src) return;
    body.innerHTML = '<p class="kap-note">' + T('Loading…') + '</p>';
    if (!hfLoading) hfLoading = new Promise(function (ok, no) { if (window.KJT_FATHERS) return ok(); var sc = document.createElement('script'); sc.src = src; sc.async = true; sc.onload = ok; sc.onerror = function () { hfLoading = null; no(); }; document.head.appendChild(sc); });
    hfLoading.then(function () {
      pg.dataset.made = '1'; var box = document.createElement('div'); body.innerHTML = ''; body.appendChild(box);
      KJT_FATHERS.mount(box, { app: true,
        title: function (t) { pg.querySelector('.kjt-page__t').textContent = t; },
        sub: function () { try { history.pushState({ kjtPage: 'fathers', sub: 1 }, ''); } catch (e) {} },
        onBack: function (fn) { pg.onBack = fn; },
        scrollTop: function () { body.scrollTop = 0; } });
    }, function () { body.innerHTML = '<p class="kap-note">' + T('Open this page once with internet: it is then kept on this device.') + '</p>'; });
  }
  /* My KJT, on this address (so the app's sign-in holds) */
  function myUrl(hash) { var a = document.querySelector('.kjt-myh__btn'), u; try { u = new URL(a ? a.href : '/my-kjt/', location.href); } catch (e) { u = new URL('/my-kjt/', location.href); } return location.origin + u.pathname + (hash || ''); }
  /* 4.40.0 · a page of the website, shown inside the app (only its content: no header, footer or browser) */
  function openWeb(url, title) {
    var pg = page('web', title || ''), body = pg.querySelector('.kjt-page__body'); pg.querySelector('.kjt-page__t').textContent = title || '';
    var u; try { u = new URL(url, location.href); } catch (e) { return; } u.searchParams.set('kjt_embed', '1');
    var h = u.hash; u.hash = ''; var src = u.href + h;
    if (!navigator.onLine) { body.innerHTML = '<p class="kap-note">' + T('This page needs the internet. Try again when you are connected.') + '</p>'; showPage('web'); return; }
    body.innerHTML = '<p class="kjt-page__wait"></p><iframe class="kjt-page__frame" title="" allow="geolocation; web-share; clipboard-write; fullscreen"></iframe>'; body.classList.remove('is-loaded');
    body.querySelector('.kjt-page__wait').textContent = T('Loading…');
    var fr = body.querySelector('iframe'); fr.title = title || ''; fr.addEventListener('load', function () { body.classList.add('is-loaded'); }); fr.src = src;
    showPage('web');
  }
  /* 4.46.0: the app's language (inside the app the website's language menu is hidden): everything - the
     menus, Today, the Verse of the day - in the chosen language, with that language's Bible; the passage stays */
  var LANG_NAMES = { en: 'English', ar: 'العربية', el: 'Ελληνικά', es: 'Español', fr: 'Français', hi: 'हिन्दी', ru: 'Русский', tl: 'Filipino', zh: '中文' };
  var curLang = function () { return (window.KJTB_UI_LANG || document.documentElement.lang || 'en').slice(0, 2); };
  if (window.KJTB_LANG_URLS) document.documentElement.setAttribute('data-kjt-langs', '');
  function goLang(l) {
    var U = window.KJTB_LANG_URLS || {}; if (!U[l]) return;
    var u; try { u = new URL(U[l], location.href); } catch (e) { return; }
    var here = new URL(location.href);
    ['kjt_app', 'kjt_appv'].forEach(function (k) { if (here.searchParams.get(k)) u.searchParams.set(k, here.searchParams.get(k)); });
    if (!u.searchParams.get('kjt_app')) u.searchParams.set('kjt_app', '1');
    if (l === 'en') u.searchParams.set('lang', 'en');
    u.hash = here.hash;
    try { localStorage.setItem('kjt_app_lang', l); } catch (e) {}
    location.href = u.href;
  }
  function openLang() {
    var pg = page('lang', 'Language'), body = pg.querySelector('.kjt-page__body'), cur = curLang();
    body.innerHTML = ''; var box = document.createElement('div'); box.className = 'kjt-langs';
    Object.keys(LANG_NAMES).forEach(function (l) {
      if (!(window.KJTB_LANG_URLS || {})[l]) return;
      var b = document.createElement('button'); b.type = 'button'; b.className = 'kjt-langs__b' + (l === cur ? ' is-on' : ''); b.lang = l; if (l === 'ar') b.dir = 'rtl';
      b.textContent = LANG_NAMES[l]; if (l === cur) b.setAttribute('aria-current', 'true');
      b.addEventListener('click', function () { if (l !== cur) goLang(l); else closePage(); });
      box.appendChild(b);
    });
    body.appendChild(box); showPage('lang');
  }
  /* a Bible chosen in another of the app's languages: offer the whole app in that language */
  (function () {
    var sel = $('kjtb-language'); if (!sel || !window.KJTB_READER_LANG || !window.KJTB || !KJTB.versions) return;
    sel.addEventListener('change', function () {
      var B = KJTB_READER_LANG.bibles || {}, want = '';
      Object.keys(B).forEach(function (l) { var v = KJTB.versions[B[l]]; if (v && v[0] === sel.value) want = l; });
      if (!want || want === curLang() || !(window.KJTB_LANG_URLS || {})[want]) return;
      try { if (sessionStorage.getItem('kjt_lang_no_' + want)) return; } catch (e) {}
      var old = document.querySelector('.kjt-langask'); if (old) old.remove();
      var a = document.createElement('div'); a.className = 'kjt-langask'; a.setAttribute('role', 'dialog');
      a.innerHTML = '<p></p><div><button type="button" class="kjt-langask__yes"></button><button type="button" class="kjt-langask__no"></button></div>';
      a.querySelector('p').textContent = '🌐 ' + T('Show the whole app in this language?') + ' ' + (LANG_NAMES[want] || want);
      a.querySelector('.kjt-langask__yes').textContent = LANG_NAMES[want] || want;
      a.querySelector('.kjt-langask__no').textContent = T('Only the Bible');
      a.querySelector('.kjt-langask__yes').addEventListener('click', function () { goLang(want); });
      a.querySelector('.kjt-langask__no').addEventListener('click', function () { try { sessionStorage.setItem('kjt_lang_no_' + want, '1'); } catch (e) {} a.remove(); });
      root.appendChild(a); setTimeout(function () { if (a.parentNode) a.remove(); }, 15000);
    });
  })();
  /* the language chosen last time, when the app starts in another (a link, or an older app version) */
  (function () {
    var want = ''; try { want = localStorage.getItem('kjt_app_lang') || ''; } catch (e) {}
    var here = new URL(location.href);
    if (!want || here.searchParams.get('lang') || want === curLang() || !(window.KJTB_LANG_URLS || {})[want]) return;
    try { if (sessionStorage.getItem('kjt_lang_moved')) return; sessionStorage.setItem('kjt_lang_moved', '1'); } catch (e) { return; }
    goLang(want);
  })();
  /* 4.44.0: Notifications (in the Bible Corner app for Android): allow them, news from Bible Corner, the Verse of the day each morning */
  function openNotes() {
    var N = window.KJTNative; if (!N) return;
    var pg = page('notes', 'Notifications'), body = pg.querySelector('.kjt-page__body');
    function draw() {
      var st = N.notes() || {};
      body.innerHTML = '';
      var box = document.createElement('div'); box.className = 'kjt-notes';
      var stat = document.createElement('p'); stat.className = 'kjt-notes__stat' + (st.allowed ? ' is-on' : '');
      stat.textContent = st.allowed ? '✓ ' + T('Notifications are on.') : T('Notifications are off on this phone.');
      box.appendChild(stat);
      if (!st.allowed) { var al = document.createElement('button'); al.type = 'button'; al.className = 'kjt-notes__allow'; al.textContent = '🔔 ' + T('Allow notifications'); al.addEventListener('click', function () { N.askNotes(); setTimeout(draw, 1500); }); box.appendChild(al); }
      [['news', 'News from Bible Corner', 'When we have something to tell you.'], ['verse', 'Verse of the day each morning', 'A verse from the Bible, in your language.']].forEach(function (x) {
        var row = document.createElement('label'); row.className = 'kjt-notes__row';
        row.innerHTML = '<span class="kjt-notes__t"><strong></strong><small></small></span><input type="checkbox" role="switch">';
        row.querySelector('strong').textContent = T(x[1]); row.querySelector('small').textContent = T(x[2]);
        var cb = row.querySelector('input'); cb.checked = st[x[0]] !== false;
        cb.addEventListener('change', function () { var s2 = N.notes() || {}; s2[x[0]] = cb.checked; N.setNotes(s2.news !== false, s2.verse !== false); });
        box.appendChild(row);
      });
      var test = document.createElement('button'); test.type = 'button'; test.className = 'kjt-notes__test'; test.textContent = T('Send a test notification');
      var done = document.createElement('p'); done.className = 'kjt-notes__done'; done.setAttribute('aria-live', 'polite');
      test.addEventListener('click', function () { if (!(N.notes() || {}).allowed) { N.askNotes(); return; } N.testNote(T('Bible Corner'), T('This is how notifications from Bible Corner look.')); done.textContent = T('Test notification sent.'); });
      box.appendChild(test); box.appendChild(done);
      /* 4.46.0: vibration */
      var vrow = document.createElement('div'); vrow.className = 'kjt-notes__row kjt-notes__vib';
      vrow.innerHTML = '<span class="kjt-notes__t"><strong></strong><small></small></span><button type="button"></button>';
      vrow.querySelector('strong').textContent = T('Vibration'); vrow.querySelector('small').textContent = T('If you feel nothing, check that vibration is on in your phone’s sound settings.');
      var vb = vrow.querySelector('button'); vb.textContent = T('Test vibration'); vb.addEventListener('click', function () { try { navigator.vibrate([200, 120, 200]); } catch (e) {} });
      box.appendChild(vrow);
      /* 4.47.0 (app 2.0): a daily reminder to read, at the time chosen */
      if (N.reminder) {
        var rm = N.reminder() || {}, pad = function (n) { return ('0' + n).slice(-2); };
        var rrow = document.createElement('label'); rrow.className = 'kjt-notes__row kjt-notes__remind';
        rrow.innerHTML = '<span class="kjt-notes__t"><strong></strong><small></small></span><input type="checkbox" role="switch">';
        rrow.querySelector('strong').textContent = T('Daily reading reminder'); rrow.querySelector('small').textContent = T('A gentle reminder each day to read the Bible, at the time you choose.');
        var rcb = rrow.querySelector('input'); rcb.checked = !!rm.on;
        var trow = document.createElement('div'); trow.className = 'kjt-notes__time'; trow.hidden = !rm.on;
        trow.innerHTML = '<span></span><input type="time" step="300">'; trow.querySelector('span').textContent = T('Remind me at');
        var tin = trow.querySelector('input'); tin.value = pad(rm.h == null ? 7 : rm.h) + ':' + pad(rm.m == null ? 30 : rm.m);
        var saveR = function () { var t = (tin.value || '07:30').split(':'); N.setReminder(rcb.checked, +t[0] || 0, +t[1] || 0, T('Time to read the Bible'), T('Your daily reading is waiting. Tap to open it.')); trow.hidden = !rcb.checked; if (rcb.checked && !(N.notes() || {}).allowed) N.askNotes(); };
        rcb.addEventListener('change', saveR); tin.addEventListener('change', saveR);
        box.appendChild(rrow); box.appendChild(trow);
      }
      body.appendChild(box);
    }
    draw(); showPage('notes');
    if (!openNotes.bound) { openNotes.bound = true; window.addEventListener('kjt-native-notes', function () { if (pageOpen === 'notes') draw(); }); document.addEventListener('visibilitychange', function () { if (!document.hidden && pageOpen === 'notes') draw(); }); }
  }
  /* the menu shows Notifications once the app's helpers are there */
  window.addEventListener('kjt-native', function () { try { fit(); } catch (e) {} });
  /* the study window's "Sign in" buttons open this window in the app */
  document.addEventListener('click', function (e) {
    var a = e.target.closest && e.target.closest('a.kjtb-top-btn--main, a[href*="#kjtb-account-zone"]');
    if (!a || document.body.classList.contains('logged-in')) return; e.preventDefault(); e.stopPropagation(); closePanel(); signIn();
  }, true);
  /* ---------- 4.38.0: a new version of the app on the website ---------- */
  (function () {
    var apk = (window.KJTB_OFFLINE_CONFIG && KJTB_OFFLINE_CONFIG.apk) || '', m = /bible-corner-kjt-([0-9.]+)\.apk/.exec(apk); if (!m) return;
    var isApk = false, mine = ''; try { isApk = sessionStorage.getItem('kjtb_apk') === '1'; mine = localStorage.getItem('kjtb_appv') || ''; } catch (e) {}
    if (!isApk) return;
    var newer = function (a, b) { a = a.split('.').map(Number); b = b.split('.').map(Number); for (var i = 0; i < Math.max(a.length, b.length); i++) { if ((a[i] || 0) !== (b[i] || 0)) return (a[i] || 0) > (b[i] || 0); } return false; };
    if (mine && !newer(m[1], mine)) return;
    try { if (sessionStorage.getItem('kjtb_upd_later') === m[1]) return; } catch (e) {}
    var bar = document.createElement('div'); bar.className = 'kjt-update'; bar.setAttribute('role', 'status');
    bar.innerHTML = '<span></span><a class="kjt-update__go"></a><button type="button" class="kjt-update__later"></button>';
    bar.querySelector('span').textContent = '⬆ ' + T('A new version of the app is ready') + ' (' + m[1] + ')';
    var go = bar.querySelector('a'); go.href = apk; go.setAttribute('download', 'bible-corner-kjt-' + m[1] + '.apk'); go.textContent = T('Update');
    /* 4.47.0 (app 2.0): the update is downloaded and installed from inside the app (the phone asks to confirm) */
    {
      go.addEventListener('click', function (e) {
        var NI = window.KJTNative; if (!NI || !NI.install) return; /* an older app: the phone's download, as before */
        e.preventDefault(); if (go.dataset.busy) return; go.dataset.busy = '1'; go.textContent = T('Downloading…');
        try { NI.install(new URL(apk, location.href).href); } catch (x) {}
      });
      window.addEventListener('kjt-upd', function (e) {
        var p = e.detail;
        if (p === 'fail') { delete go.dataset.busy; go.textContent = T('Try again'); bar.querySelector('span').textContent = '⚠ ' + T('The update could not be installed. Check your internet connection and try again.'); }
        else if (p === 'ask') { delete go.dataset.busy; go.textContent = T('Update'); bar.querySelector('span').textContent = '⬆ ' + T('Confirm the update on your phone’s screen.'); }
        else go.textContent = T('Downloading…') + ' ' + p + '%';
      });
    }
    bar.querySelector('button').textContent = T('Later');
    bar.querySelector('button').addEventListener('click', function () { try { sessionStorage.setItem('kjtb_upd_later', m[1]); } catch (e) {} bar.remove(); });
    root.appendChild(bar);
  })();
  /* Study: one place, with its two parts side by side (My study · Bible Study Journey) */
  var seg = null;
  function studySeg(sjEl) {
    if (!sjEl) { if (seg) seg.hidden = true; return; }
    if (!seg) {
      seg = document.createElement('div'); seg.className = 'kjt-sseg'; seg.setAttribute('role', 'tablist');
      [['study', '📒', 'My study'], ['journey', '🧭', 'Bible Study Journey']].forEach(function (x) {
        var b = document.createElement('button'); b.type = 'button'; b.dataset.s = x[0]; b.setAttribute('role', 'tab'); b.textContent = x[1] + ' ' + T(x[2]);
        b.addEventListener('click', function () { if (window.KJTB_OPEN_SJ) KJTB_OPEN_SJ(x[0]); setTimeout(draw, 30); }); seg.appendChild(b);
      });
    }
    var body = sjEl.querySelector('.kjtb-sj__body'); if (body && seg.parentNode !== body) body.insertBefore(seg, body.firstChild);
    seg.hidden = false; var cur = sjEl.getAttribute('data-tab');
    [].forEach.call(seg.children, function (b) { var on = b.dataset.s === cur; b.classList.toggle('on', on); b.setAttribute('aria-selected', on ? 'true' : 'false'); });
  }
  function closeMore() { if (!more.hidden) { more.hidden = true; scrim.hidden = true; document.documentElement.classList.remove('kjt-menu-on'); draw(); } }
  /* which tab is lit */
  function draw() {
    var sjEl = $('kjtb-sj'), full = document.querySelector('.kjtb-full'), tab = 'read';
    if (pageOpen) tab = /^(today|you|pray)$/.test(pageOpen) ? 'today' : '';
    else if (full && full === sjEl) { var t = sjEl.getAttribute('data-tab'); tab = t === 'listen' ? 'listen' : t === 'study' || t === 'journey' ? 'study' : t === 'today' ? 'today' : ''; if (tab === 'study') lastStudyTab = t; }
    else if (full && full.id === 'kjtb-dict') tab = 'dict';
    else if (full) tab = '';
    studySeg(full && full === sjEl && /^(study|journey)$/.test(sjEl.getAttribute('data-tab')) ? sjEl : null);
    /* the window's title says what it shows (its own tab row is not shown in the app) */
    if (full && full === sjEl) { var TITLES = { listen: 'Listen', study: 'Study (tab)', passage: 'Search', journey: 'Study (tab)', today: "Today's readings" }, ti = document.querySelector('.kjtb-full-bar .kjtb-full-title'), want = lbl(TITLES[sjEl.getAttribute('data-tab')] || 'Study (tab)'); if (ti && ti.textContent !== want) ti.textContent = want; }
    if (!more.hidden) tab = 'menu';
    var cmpOn = !!document.querySelector('#kjtb-compare-options:not([hidden])'); [].forEach.call(document.querySelectorAll('.kjtb-head__cmp'), function (c) { c.classList.toggle('is-on', cmpOn); c.setAttribute('aria-pressed', cmpOn ? 'true' : 'false'); });
    [].forEach.call(nav.children, function (b) { var on = b.dataset.tab === tab; b.classList.toggle('is-on', on); b.setAttribute('aria-current', on ? 'page' : 'false'); });
  }
  nav.addEventListener('click', function (e) { var b = e.target.closest('[data-tab]'); if (b) goTab(b.dataset.tab); });
  function goTab(t) {
    closeMore();
    if (t === 'today') { if (pageOpen === 'today') return; openToday(); return; }
    closePage();
    if (t === 'dict') { var dd = $('kjtb-dict'); if (!(dd && dd.open)) { closePanel(); click(dd && dd.querySelector('summary')); } setTimeout(draw, 60); return; }
    if (t === 'study') { openSj(lastStudyTab || 'study'); setTimeout(draw, 60); return; }
    if (t === 'read') { closePanel(); var o = $('kjtb-offline'); if (o && o.open) click(o.querySelector('summary')); window.scrollTo({ top: Math.max(0, card.getBoundingClientRect().top + window.pageYOffset - 2), behavior: 'smooth' }); }
    else openSj(t);
    setTimeout(draw, 60);
  }
  var lastStudyTab = 'study';
  /* ⋯ More is in the top bar (and in the app's own pages) */
  function toggleMore() { var show = more.hidden; if (show) fit(); more.hidden = !show; scrim.hidden = !show; document.documentElement.classList.toggle('kjt-menu-on', show); draw(); }
  (function () {
    var head = card.querySelector('.kjtb-reader-card__head'); if (!head) return;
    /* 4.42.0: no ☰ here any more: the menu is the centre button of the bottom bar */
  })();
  document.addEventListener('click', function (e) { var b = e.target.closest && e.target.closest('.kjt-more-btn'); if (!b) return; e.preventDefault(); e.stopPropagation(); toggleMore(); }, true);
  document.addEventListener('click', function (e) { if (!more.hidden && !more.contains(e.target) && !nav.contains(e.target) && !(e.target.closest && e.target.closest('.kjt-more-btn'))) closeMore(); });
  document.addEventListener('keydown', function (e) { if (e.key === 'Escape') closeMore(); });
  var raf = 0; new MutationObserver(function () { if (!raf) raf = requestAnimationFrame(function () { raf = 0; draw(); }); }).observe(root, { subtree: true, attributes: true, attributeFilter: ['class', 'data-tab', 'hidden', 'open'] });
  /* 4.43.0 · a little more like a phone app: swipe the Bible text sideways for the next or previous chapter,
     and a soft tick when a tab is tapped */
  (function () {
    var rd = $('kjtb-reader'); if (!rd) return;
    var x0 = 0, y0 = 0, t0 = 0, on = false;
    rd.addEventListener('touchstart', function (e) { if (e.touches.length !== 1) { on = false; return; } on = true; x0 = e.touches[0].clientX; y0 = e.touches[0].clientY; t0 = Date.now(); }, { passive: true });
    rd.addEventListener('touchend', function (e) {
      if (!on) return; on = false;
      var t = e.changedTouches[0], dx = t.clientX - x0, dy = t.clientY - y0;
      if (Date.now() - t0 > 700 || Math.abs(dx) < 90 || Math.abs(dy) > Math.abs(dx) * 0.5) return;
      try { var sl = window.getSelection(); if (sl && String(sl).length) return; } catch (x) {}
      if (document.querySelector('.kjtb-full') || pageOpen) return;
      var rtl = getComputedStyle(rd).direction === 'rtl', step = (dx < 0) !== rtl ? 1 : -1;
      var b = card.querySelector('.kjtb-verse-nav [data-kjtb-step="' + step + '"]'); if (!b || b.disabled) return;
      var cl = dx < 0 ? 'kjt-swipe-l' : 'kjt-swipe-r'; rd.classList.remove('kjt-swipe-l', 'kjt-swipe-r'); void rd.offsetWidth; rd.classList.add(cl);
      setTimeout(function () { rd.classList.remove(cl); }, 380);
      b.click();
    }, { passive: true });
  })();
  nav.addEventListener('click', function () { try { if (navigator.vibrate) navigator.vibrate(8); } catch (e) {} }, true);
  /* 4.43.0: the app opened at one place: a home-screen shortcut (?kjt_go=listen) or a friend's game link (?kg_join=CODE&kg_game=chess) */
  (function () {
    var u; try { u = new URL(location.href); } catch (e) { return; }
    var go = u.searchParams.get('kjt_go') || '', join = (u.searchParams.get('kg_join') || '').toUpperCase().replace(/[^A-Z0-9]/g, '').slice(0, 6), game = (u.searchParams.get('kg_game') || '').replace(/[^a-z]/g, '');
    if (!go && !join) return;
    ['kjt_go', 'kg_join', 'kg_game'].forEach(function (k) { u.searchParams.delete(k); }); try { history.replaceState(history.state, '', u.pathname + u.search + u.hash); } catch (e) {}
    setTimeout(function () {
      if (join) return openFun(join, game);
      if (/^(read|listen|today|study|dict)$/.test(go)) goTab(go); else if (go === 'church') { var ch = list.querySelector('[data-k="church"]'); if (ch) ch.click(); } else if (go === 'plan') openSj('journey'); else if (go === 'fathers') openFathers(); else if (go === 'post') openPost(); else if (go === 'settings') openSettings(); else if (go === 'fun') openFun(); else if (go === 'pray' || go === 'you') openApp(go); else if (go === 'calendar') openToday('cal');
    }, 400);
  })();
  draw();
})();
/* ---------- 4.47.0 (app 2.0): the phone's dark mode. The app tells the page (html.kjt-dark); the page's own
   colours are turned into dark ones once, here on the phone: light backgrounds become dark, dark text becomes
   light, the brand's purple and gold stay recognisable. Pictures are not changed. ---------- */
(function () {
  'use strict';
  var made = false, tag = null, seen = 0;
  function hex2(n) { return ('0' + Math.round(Math.max(0, Math.min(255, n))).toString(16)).slice(-2); }
  function parse(c) {
    var m;
    if ((m = /^#([0-9a-f]{3,8})$/i.exec(c))) { var h = m[1]; if (h.length <= 4) h = h.split('').map(function (x) { return x + x; }).join(''); return [parseInt(h.slice(0, 2), 16), parseInt(h.slice(2, 4), 16), parseInt(h.slice(4, 6), 16), h.length === 8 ? parseInt(h.slice(6, 8), 16) / 255 : 1]; }
    if ((m = /^rgba?\(\s*([\d.]+)[\s,]+([\d.]+)[\s,]+([\d.]+)(?:[\s,/]+([\d.]+%?))?\s*\)$/i.exec(c))) { var a = m[4] === undefined ? 1 : /%$/.test(m[4]) ? parseFloat(m[4]) / 100 : +m[4]; return [+m[1], +m[2], +m[3], a]; }
    if (/^white$/i.test(c)) return [255, 255, 255, 1]; if (/^black$/i.test(c)) return [0, 0, 0, 1];
    return null;
  }
  function hsl(r, g, b) { r /= 255; g /= 255; b /= 255; var mx = Math.max(r, g, b), mn = Math.min(r, g, b), l = (mx + mn) / 2, h = 0, s = 0, d = mx - mn;
    if (d) { s = l > .5 ? d / (2 - mx - mn) : d / (mx + mn); h = mx === r ? (g - b) / d + (g < b ? 6 : 0) : mx === g ? (b - r) / d + 2 : (r - g) / d + 4; h /= 6; } return [h, s, l]; }
  function rgb(h, s, l) { function f(p, q, t) { if (t < 0) t += 1; if (t > 1) t -= 1; return t < 1 / 6 ? p + (q - p) * 6 * t : t < .5 ? q : t < 2 / 3 ? p + (q - p) * (2 / 3 - t) * 6 : p; }
    if (!s) return [l * 255, l * 255, l * 255]; var q = l < .5 ? l * (1 + s) : l + s - l * s, p = 2 * l - q; return [f(p, q, h + 1 / 3) * 255, f(p, q, h) * 255, f(p, q, h - 1 / 3) * 255]; }
  /* kind: 'bg' a surface, 'fg' text, 'line' a border */
  function map(c, kind) {
    var v = parse(c.trim()); if (!v) return null; var x = hsl(v[0], v[1], v[2]), h = x[0], s = x[1], l = x[2];
    if (kind === 'bg') { if (l > .55) { l = .1 + (1 - l) * .45; s = Math.min(s, .18); } else if (l > .3) l = l * .75; }
    else if (kind === 'fg') { if (l < .55) { l = .93 - l * .45; s = Math.min(s, .5); } }
    else { if (l > .5) { l = .22 + (1 - l) * .4; s = Math.min(s, .3); } }
    var o = rgb(h, s, l); return v[3] < 1 ? 'rgba(' + o.map(Math.round).join(',') + ',' + v[3] + ')' : '#' + hex2(o[0]) + hex2(o[1]) + hex2(o[2]);
  }
  var COLOR = /#[0-9a-f]{3,8}\b|rgba?\([^)]*\)|\bwhite\b|\bblack\b/gi;
  function swap(val, kind) { var ch = false, out = val.replace(COLOR, function (c) { var m = map(c, kind); if (m) { ch = true; return m; } return c; }); return ch ? out : null; }
  var PROPS = [['color', 'fg'], ['background-color', 'bg'], ['background-image', 'bg'], ['border-top-color', 'line'], ['border-right-color', 'line'], ['border-bottom-color', 'line'], ['border-left-color', 'line'], ['outline-color', 'line'], ['fill', 'fg'], ['stroke', 'line'], ['text-decoration-color', 'fg'], ['caret-color', 'fg']];
  function splitSel(s) { var out = [], d = 0, cur = ''; for (var i = 0; i < s.length; i++) { var ch = s[i]; if (ch === '(' || ch === '[') d++; else if (ch === ')' || ch === ']') d--; if (ch === ',' && !d) { out.push(cur); cur = ''; } else cur += ch; } out.push(cur); return out; }
  function scope(sel) { return splitSel(sel).map(function (x) { x = x.trim(); if (/^:root\b/.test(x)) return x.replace(/^:root/, 'html.kjt-dark'); if (/^html\b/.test(x)) return x.replace(/^html/, 'html.kjt-dark'); return 'html.kjt-dark ' + x; }).join(','); }
  function rules(list, out) {
    for (var i = 0; i < list.length; i++) {
      var r = list[i];
      if (r.cssRules && r.media) { var inner = []; rules(r.cssRules, inner); if (inner.length) out.push('@media ' + r.media.mediaText + '{' + inner.join('') + '}'); continue; }
      if (r.cssRules && !r.selectorText) { rules(r.cssRules, out); continue; }
      if (!r.selectorText || !r.style) continue;
      var st = r.style, decl = '';
      var clip = /text/.test(st.getPropertyValue('background-clip') + st.getPropertyValue('-webkit-background-clip'));
      PROPS.forEach(function (p) { var v = st.getPropertyValue(p[0]); if (!v || /var\(/.test(v) || (clip && /^background/.test(p[0]))) return; var m = swap(v, p[1]); if (m) decl += p[0] + ':' + m + (st.getPropertyPriority(p[0]) ? ' !important' : '') + ';'; });
      for (var j = 0; j < st.length; j++) { var n = st[j]; if (n.indexOf('--') !== 0) continue; var kind = /paper|cream|parch|line|soft|bg|light|white/.test(n) ? 'bg' : /ink|muted|text|dark/.test(n) ? 'fg' : ''; if (!kind) continue; var mv = swap(st.getPropertyValue(n), kind); if (mv) decl += n + ':' + mv + ';'; }
      if (decl) out.push(scope(r.selectorText) + '{' + decl + '}');
    }
  }
  function build() {
    var out = ['html.kjt-dark{color-scheme:dark}html.kjt-dark body{background:#141016;color:#ece6ef}html.kjt-dark img,html.kjt-dark video,html.kjt-dark iframe{color-scheme:normal}'], sheets = document.styleSheets;
    for (var i = 0; i < sheets.length; i++) { var sh = sheets[i]; if (sh.ownerNode === tag) continue; var rl; try { rl = sh.cssRules; } catch (e) { continue; } if (rl) rules(rl, out); }
    if (!tag) { tag = document.createElement('style'); tag.id = 'kjt-dark-css'; document.head.appendChild(tag); }
    tag.textContent = out.join('\n'); made = true; seen = document.styleSheets.length;
  }
  function on() { return document.documentElement.classList.contains('kjt-dark'); }
  window.addEventListener('kjt-dark', function () { if (on()) build(); });
  /* panels and pages that bring their own styles later: made again when new styles arrive */
  setInterval(function () { if (on() && document.styleSheets.length !== seen) build(); }, 4000);
  if (on()) build();
  window.KJT_DARK_BUILD = build;
})();
