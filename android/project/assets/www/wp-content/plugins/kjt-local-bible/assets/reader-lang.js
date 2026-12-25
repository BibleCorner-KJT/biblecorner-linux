/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Local Bible - the Bible follows the page language (4.13.1)
   Runs in the head, before the reader starts, and only rewrites the address of the passage:
   1. A link with King James numbers (#/p/kjva/...) opened in Russian or Greek is turned into that
      Bible's own chapter and verse numbers (Psalm 23 in English is Psalm 22 in the Synodal Bible).
   2. When you change the page language, the Bible changes to that language's Bible and stays on
      the same verse. (It used to stay in the language you came from.)
   A translation you chose yourself from the list is kept when you only reload the page.
   3. The language menu takes you to the same book, chapter and verse in the other language.
   Nothing is sent anywhere; the last page language is kept for this browser tab only. */
(function () {
  'use strict';
  var C = window.KJTB_READER_LANG; if (!C) return;
  var lang = window.KJTB_UI_LANG || C.lang || 'en', last = null;
  try { last = sessionStorage.getItem('kjtb_page_lang'); sessionStorage.setItem('kjtb_page_lang', lang); } catch (e) {}
  /* 3. a language link on the reader page carries the place being read */
  function place() {
    var tr = document.getElementById('kjtb-translation'), bk = document.getElementById('kjtb-book'), ch = document.getElementById('kjtb-chapter'), rd = document.getElementById('kjtb-reader');
    if (!tr || !bk || !ch || !tr.value || !bk.value || !ch.value) return '';
    var v = '', ps = rd ? rd.querySelectorAll('p[data-v],p[data-verse]') : [];
    for (var i = 0; i < ps.length; i++) { var r = ps[i].getBoundingClientRect(); if (r.bottom > 90 && r.height) { v = ps[i].getAttribute('data-v') || ps[i].getAttribute('data-verse'); break; } }
    return '#/p/' + encodeURIComponent(tr.value) + '/' + encodeURIComponent(bk.value) + '/' + (+ch.value) + (v ? '/' + v : '');
  }
  var LANGS = Object.keys(C.bibles);
  document.addEventListener('click', function (e) {
    var a = e.target.closest && e.target.closest('a[href]'); if (!a || a.target === '_blank') return;
    var u; try { u = new URL(a.href, location.href); } catch (x) { return; }
    if (u.host !== location.host || u.hash) return;
    var ql = u.searchParams.get('lang'), pl = (/^\/([a-z]{2})\//.exec(u.pathname) || [])[1];
    var strip = function (p) { return p.replace(/^\/[a-z]{2}\//, '/'); };
    var isLang = a.hasAttribute('lang') || (ql && LANGS.indexOf(ql) >= 0) || (pl && LANGS.indexOf(pl) >= 0);
    if (!isLang || strip(u.pathname) !== strip(location.pathname)) return;
    var h = place(); if (!h) return;
    e.preventDefault(); e.stopImmediatePropagation(); location.href = u.href + h;
  }, true);
  var m = /^#\/(p|read)\/([^/]+)\/([^/]+)\/(\d+)(?:\/([^/]*))?/.exec(location.hash || ''); if (!m) return;
  var tr = decodeURIComponent(m[2]), book = decodeURIComponent(m[3]), c = +m[4], vp = decodeURIComponent(m[5] || '');
  var KJV = /^(kjva|kjv|eng-kjva|eng-kjv)$/i.test(tr), target = C.bibles[lang] || 'eng-kjv';
  var from = null;
  if (KJV && target !== 'eng-kjv') from = 'eng-kjv';                       /* 1 */
  else if (!KJV && last && last !== lang && tr === C.bibles[last] && tr !== target) from = tr; /* 2 */
  if (!from) return;
  var code = C.codes[book.toLowerCase().replace(/\s+/g, '')] || book.toUpperCase();
  var ALT = { JOH: 'JHN', MAR: 'MRK', JAM: 'JAS', '1JO': '1JN', '2JO': '2JN', '3JO': '3JN', EZE: 'EZK', JOE: 'JOL', PHI: 'PHP', NAH: 'NAM', SOL: 'SNG' };
  code = ALT[code] || code;
  function tab(t) { var s = C.schemes[t]; return s ? C.vers[s] || [] : []; }
  function toKJV(t, cc, v) { var T = tab(t); for (var i = 0; i < T.length; i++) { var r = T[i]; if (r[0] === code && r[4] === cc && v >= r[5] && v <= r[5] + r[3] - r[2]) return [r[1], r[2] + v - r[5]]; } return [cc, v]; }
  function fromKJV(t, cc, v) { var T = tab(t); for (var i = 0; i < T.length; i++) { var r = T[i]; if (r[0] === code && r[1] === cc && v >= r[2] && v <= r[3]) return [r[4], r[5] + v - r[2]]; } return [cc, v]; }
  var vm = /^(\d+)(?:[-–](?:(\d+):)?(\d+))?$/.exec(vp), v1 = vm ? +vm[1] : 0, c2 = vm && vm[2] ? +vm[2] : c, v2 = vm && vm[3] ? +vm[3] : 0;
  function move(cc, v) { if (!v) { var a = from === 'eng-kjv' ? [cc, 1] : toKJV(from, cc, 1); return [fromKJV(target, a[0], a[1])[0], 0]; } var k = from === 'eng-kjv' ? [cc, v] : toKJV(from, cc, v); return fromKJV(target, k[0], k[1]); }
  var a = move(c, v1), z = v2 ? move(c2, v2) : null;
  var part = a[1] ? String(a[1]) + (z ? '-' + (z[0] !== a[0] ? z[0] + ':' : '') + z[1] : '') : '';
  var t = target === 'eng-kjv' ? 'kjva' : target, b = target === 'eng-kjv' ? (C.names[code] || code) : code;
  var h = '#/' + m[1] + '/' + encodeURIComponent(t) + '/' + encodeURIComponent(b) + '/' + a[0] + (part ? '/' + part : '');
  try { history.replaceState(history.state, '', location.pathname + location.search + h); } catch (e) { location.hash = h; }
})();
