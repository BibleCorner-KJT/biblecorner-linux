/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Local Bible - keep your place (4.5.0)
   1. Changing the translation keeps the reader on the same chapter and the same
      verse at the same spot on the screen (it used to go back to chapter 1 / the top).
   2. Compare translations: "Scroll together" (on by default, remembered on this
      device) keeps the columns on the same verse while one of them is scrolled.
      On phones, where the columns are swiped sideways, the next column opens at
      the verse you were reading. */
(function () {
  'use strict';
  var root = document.querySelector('.kjtb'), reader = document.getElementById('kjtb-reader'), tr = document.getElementById('kjtb-translation');
  if (!root || !reader || !tr) return;
  var VERSES = 'p[data-v],p[data-verse]';
  function vnum(p) { return p.getAttribute('data-v') || p.getAttribute('data-verse'); }
  /* the first verse whose bottom is below the top bar, and where its top is on screen */
  function topVerse(scope, limit) {
    var ps = scope.querySelectorAll(VERSES), lim = limit == null ? 80 : limit;
    for (var i = 0; i < ps.length; i++) { var r = ps[i].getBoundingClientRect(); if (r.bottom > lim && r.height) return { p: ps[i], v: vnum(ps[i]), top: r.top }; }
    return null;
  }
  function instant(fn) { var h = document.documentElement, s = h.style.scrollBehavior; h.style.scrollBehavior = 'auto'; fn(); h.style.scrollBehavior = s; }

  /* ---------- 1. translation change ---------- */
  tr.addEventListener('change', function () {
    var chap = document.getElementById('kjtb-chapter'), book = document.getElementById('kjtb-book');
    var col = reader.classList.contains('is-comparing') ? reader.querySelector('.kjtb-compare-col') : reader;
    var t = topVerse(col || reader);
    window.KJTB_KEEP = { c: chap ? chap.value : '', b: book ? book.value : '', v: t ? t.v : '', top: t ? t.top : 0, y: window.pageYOffset, until: Date.now() + 6000 };
  }, true);
  function restore() {
    var k = window.KJTB_KEEP; if (!k) return;
    if (Date.now() > k.until) { window.KJTB_KEEP = null; return; }
    var p = k.v ? reader.querySelector('p[data-v="' + k.v + '"],p[data-verse="' + k.v + '"]') : null;
    if (!p) { instant(function () { window.scrollTo(0, k.y); }); return; }
    var col = p.closest('.kjtb-compare-col');
    if (col && col.scrollHeight > col.clientHeight + 4) { col.scrollTop += p.getBoundingClientRect().top - col.getBoundingClientRect().top - 8; }
    else { var d = p.getBoundingClientRect().top - k.top; if (Math.abs(d) > 1) instant(function () { window.scrollBy(0, d); }); }
  }
  var timer = 0;
  new MutationObserver(function () {
    if (!window.KJTB_KEEP) return;
    clearTimeout(timer); timer = setTimeout(function () { restore(); setTimeout(restore, 250); setTimeout(function () { restore(); window.KJTB_KEEP = null; }, 700); }, 60);
  }).observe(reader, { childList: true });

  /* ---------- 2. compare: scroll together ---------- */
  var KEY = 'kjtb_compare_sync', on = true;
  try { on = localStorage.getItem(KEY) !== '0'; } catch (e) {}
  var bar = root.querySelector('.kjtb-comparebar'), btn = document.createElement('button');
  btn.type = 'button'; btn.id = 'kjtb-compare-sync'; btn.className = 'kjtb-compare-sync'; btn.hidden = true;
  function label() { btn.textContent = on ? '🔗 Scrolling together' : '⛓️‍💥 Scroll together'; btn.setAttribute('aria-pressed', on ? 'true' : 'false'); btn.classList.toggle('is-on', on); }
  btn.addEventListener('click', function () { on = !on; try { localStorage.setItem(KEY, on ? '1' : '0'); } catch (e) {} label(); if (on) lastCol = null; });
  label();
  var toggle = document.getElementById('kjtb-compare-toggle');
  if (bar && toggle) toggle.after(btn);
  function cols() { return [].slice.call(reader.querySelectorAll('.kjtb-compare-col')); }
  function showBtn() { btn.hidden = !(reader.classList.contains('is-comparing') && cols().length > 1); }
  new MutationObserver(showBtn).observe(reader, { childList: true, attributes: true, attributeFilter: ['class'] });
  showBtn();

  /* wide screens: each column scrolls by itself */
  var busy = false;
  function posIn(p, col) { return p.getBoundingClientRect().top - col.getBoundingClientRect().top + col.scrollTop; }
  function syncFrom(src) {
    if (!on || busy) return;
    var all = cols(); if (all.length < 2 || src.scrollHeight <= src.clientHeight + 4) return;
    var head = src.querySelector('h3'), off = head ? head.offsetHeight : 0;
    var ps = src.querySelectorAll('p[data-verse]'), at = null;
    for (var i = 0; i < ps.length; i++) { if (posIn(ps[i], src) + ps[i].offsetHeight > src.scrollTop + off) { at = ps[i]; break; } }
    if (!at) return;
    var ratio = (src.scrollTop + off - posIn(at, src)) / Math.max(1, at.offsetHeight);
    busy = true;
    all.forEach(function (c) {
      if (c === src) return;
      var q = c.querySelector('p[data-verse="' + at.getAttribute('data-verse') + '"]'); if (!q) return;
      var h3 = c.querySelector('h3'), o = h3 ? h3.offsetHeight : 0;
      c.scrollTop = posIn(q, c) + ratio * q.offsetHeight - o;
    });
    requestAnimationFrame(function () { requestAnimationFrame(function () { busy = false; }); });
  }
  document.addEventListener('scroll', function (e) { var c = e.target; if (c && c.classList && c.classList.contains('kjtb-compare-col')) syncFrom(c); }, true);

  /* phones: the columns are swiped sideways and the page scrolls */
  var restLeft = 0, swipeT = 0, before = null;
  function colAt(left) {
    var rr = reader.getBoundingClientRect(), best = null, bd = 1e9;
    cols().forEach(function (c) { var x = c.getBoundingClientRect().left - rr.left + reader.scrollLeft, d = Math.abs(x - left); if (d < bd) { bd = d; best = c; } });
    return best;
  }
  reader.addEventListener('scroll', function () {
    if (!reader.classList.contains('is-comparing')) return;
    if (on && !before) { var from = colAt(restLeft); before = from ? { col: from, t: topVerse(from, 90) } : { col: null, t: null }; }
    clearTimeout(swipeT);
    swipeT = setTimeout(function () {
      var now = colAt(reader.scrollLeft);
      if (on && before && before.t && now && now !== before.col) {
        var q = now.querySelector('p[data-verse="' + before.t.v + '"]');
        if (q) { var d = q.getBoundingClientRect().top - before.t.top; instant(function () { window.scrollBy(0, d); }); }
      }
      restLeft = reader.scrollLeft; before = null;
    }, 140);
  }, { passive: true });
  new MutationObserver(function () { restLeft = reader.scrollLeft; before = null; }).observe(reader, { childList: true });

  /* ---------- 3. 4.13.1: "Clear" empties the search and its results ---------- */
  (function () {
    var q = document.getElementById('kjtb-q'), clr = document.getElementById('kjtb-q-clear'), res = document.getElementById('kjtb-results');
    if (!q || !clr) return;
    function show() { clr.hidden = !(q.value.trim() || (res && res.children.length)); }
    q.addEventListener('input', show);
    if (res) new MutationObserver(show).observe(res, { childList: true });
    clr.addEventListener('click', function () {
      q.value = ''; if (res) res.innerHTML = '';
      var st = document.getElementById('kjtb-status'); if (st && /search|no match|found/i.test(st.textContent)) st.textContent = '';
      show(); q.focus();
    });
    show();
  })();
})();
