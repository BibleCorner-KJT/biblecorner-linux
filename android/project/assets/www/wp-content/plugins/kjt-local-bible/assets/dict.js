/* KJT Local Bible 4.17.0 - the Bible Dictionary (dictionary.php); 4.18.0: also open on its own page ([kjt_bible_dictionary])
   - The "Bible Dictionary" card opens full screen (panels.js): search, four kinds of entries,
     a card for each, and the entry itself, in the page's language.
   - While reading: a slim line under the chapter title names the entries found in that chapter;
     a tap shows a short card, "Read the full entry" opens it.
   - Scripture quoted in an entry, in another language, comes from that language's Bible. */
(function () {
  'use strict';
  var C = window.KJTB_DICT; if (!C) return;
  var root = document.querySelector('.kjtb'); if (!root) return;
  var box = root.querySelector('[data-kjtb-dict]'), panel = document.getElementById('kjtb-dict');
  function lang() { var l = C.lang || window.KJTB_UI_LANG || 'en'; return C.langs.indexOf(l) >= 0 ? l : 'en'; }
  function T(k, a) { var s = C.words[k] || k; s = (window.KJTB_T ? window.KJTB_T(s) : s) || s; if (a) s = s.replace('{0}', a); return s; }
  function el(tag, cls, txt) { var n = document.createElement(tag); if (cls) n.className = cls; if (txt != null) n.textContent = txt; return n; }
  function norm(s) { return String(s || '').toLowerCase().normalize('NFD').replace(/[̀-ًͯ-ْ]/g, ''); }
  /* 4.18.0: the dictionary open on its own page of the main website ([kjt_bible_dictionary]) */
  function pageGo(id) {
    if (!C.page) return;
    try { var u = new URL(location.href); if (id) u.searchParams.set('kjtb_dict', id); else u.searchParams.delete('kjtb_dict'); history.replaceState(history.state, '', u.pathname + u.search + u.hash); } catch (e) {}
    if (box) { var r = box.getBoundingClientRect(); if (r.top < 0 || r.top > innerHeight * 0.6) box.scrollIntoView({ block: 'start' }); }
  }
  var ICON = { place: '🏛️', name: '👤', apostle: '🕊️', father: '📖', people: '🏕️', faith: '✝️' };

  /* ---------- the data (a small index first; every entry when the dictionary is opened) ---------- */
  var idx = {}, full = {};
  function get(url) { return fetch(url, { credentials: 'same-origin' }).then(function (r) { if (!r.ok) throw 0; return r.json(); }); }
  function index(l) { return idx[l] || (idx[l] = get(C.base + l + '-index.json?ver=' + C.ver).then(function (j) { return j.entries || []; }).catch(function () { delete idx[l]; return []; })); }
  function entries(l) { return full[l] || (full[l] = get(C.base + l + '.json?ver=' + C.ver).then(function (j) { return j.entries || []; }).catch(function () { delete full[l]; return []; })); }

  /* ---------- the dictionary, full screen ---------- */
  var state = { q: '', g: '', open: '' }, drawn = '';
  function draw(force) {
    if (!box) return;
    var l = lang(); if (!force && drawn === l + '|' + state.open) return; drawn = l + '|' + state.open;
    box.setAttribute('data-kjt-notr', ''); box.setAttribute('lang', l); if (l === 'ar') box.setAttribute('dir', 'rtl'); else box.removeAttribute('dir');
    entries(l).then(function (list) {
      box.innerHTML = '';
      if (state.open) { var e = list.filter(function (x) { return x.id === state.open; })[0]; if (e) return article(e, list); state.open = ''; }
      browse(list);
    });
  }
  function browse(list) {
    var head = el('div', 'kd-head');
    var h = el('p', 'kd-kicker', '📜 ' + T('sub'));
    var form = el('div', 'kd-search');
    var inp = el('input'); inp.type = 'search'; inp.placeholder = T('search'); inp.value = state.q; inp.setAttribute('aria-label', T('search'));
    form.appendChild(inp); head.appendChild(h); head.appendChild(form);
    var chips = el('div', 'kd-chips'); chips.setAttribute('role', 'group');
    [['', T('all')], ['place', T('place')], ['name', T('name')], ['apostle', T('apostle')], ['father', T('father')], ['people', T('people')], ['faith', T('faith')]].forEach(function (c) {
      var b = el('button', 'kd-chip', (c[0] ? ICON[c[0]] + ' ' : '') + c[1]); b.type = 'button'; b.setAttribute('aria-pressed', state.g === c[0] ? 'true' : 'false');
      b.addEventListener('click', function () { state.g = c[0]; fill(); [].forEach.call(chips.children, function (x) { x.setAttribute('aria-pressed', x === b ? 'true' : 'false'); }); });
      chips.appendChild(b);
    });
    head.appendChild(chips);
    var count = el('p', 'kd-count'); head.appendChild(count);
    var grid = el('ul', 'kd-grid');
    box.appendChild(head); box.appendChild(grid);
    function fill() {
      var q = norm(state.q.trim()), n = 0; grid.innerHTML = '';
      var hits = list.filter(function (e) { return !state.g || e.g === state.g; });
      if (q) {
        /* names that begin with the words first, then names that hold them, then the rest of the text */
        var rank = function (e) { var t = norm(e.t); return t.indexOf(q) === 0 ? 0 : t.indexOf(q) > 0 ? 1 : norm(e.x).indexOf(q) >= 0 ? 2 : 9; };
        hits = hits.map(function (e) { return [rank(e), e]; }).filter(function (r) { return r[0] < 9; }).sort(function (a, b) { return a[0] - b[0]; }).map(function (r) { return r[1]; });
      }
      hits.forEach(function (e) {
        n++;
        var li = el('li'), a = el('button', 'kd-card kd-card--' + e.g); a.type = 'button';
        var ini = el('span', 'kd-card__ini', (e.t.replace(/^[^\p{L}]+/u, '').charAt(0) || '·').toUpperCase()); ini.setAttribute('aria-hidden', 'true');
        var tx = el('span', 'kd-card__tx'); tx.appendChild(el('strong', '', e.t)); tx.appendChild(el('small', '', e.x));
        a.appendChild(ini); a.appendChild(tx); a.addEventListener('click', function () { show(e.id); });
        li.appendChild(a); grid.appendChild(li);
      });
      count.textContent = n ? T('count', n) : T('none');
    }
    var t; inp.addEventListener('input', function () { state.q = inp.value; clearTimeout(t); t = setTimeout(fill, 120); });
    fill();
  }
  function article(e, list) {
    var art = el('article', 'kd-art kd-art--' + e.g);
    var back = el('button', 'kd-back', (lang() === 'ar' ? '→ ' : '← ') + T('back')); back.type = 'button';
    back.addEventListener('click', function () { state.open = ''; draw(true); if (panel) panel.scrollTop = 0; pageGo(''); });
    art.appendChild(back);
    art.appendChild(el('p', 'kd-art__kind', ICON[e.g] + ' ' + T(e.g)));
    art.appendChild(el('h2', 'kd-art__title', e.t));
    var body = el('div', 'kd-art__body'); body.innerHTML = e.h; art.appendChild(body);
    art.appendChild(sources(e));
    /* "Find in the Bible": the name or word; none for words the Bible itself does not use */
    var word = /^(holy-trinity|theosis|apocrypha|i-n-r-i|eucharist|pascha|followers-of-the-way)$/.test(e.id) ? '' : (e.g === 'faith' && e.k && e.k[0]) || e.t.replace(/\s*\(.*$/, '');
    if (word && (C.find || document.getElementById('kjtb-q'))) {
      var acts = el('p', 'kd-art__acts');
      var find = el('button', 'kd-btn', '🔍 ' + T('find') + ': ' + word); find.type = 'button';
      find.addEventListener('click', function () { var q = document.getElementById('kjtb-q'), f = document.getElementById('kjtb-search'); if ((!q || !f) && C.find) { location.href = C.find + encodeURIComponent(word); return; } if (!q || !f) return; q.value = word; closePanel(); setTimeout(function () { if (f.requestSubmit) f.requestSubmit(); else f.dispatchEvent(new Event('submit', { cancelable: true })); }, 200); });
      acts.appendChild(find); art.appendChild(acts);
    }
    /* the other entries named in this one */
    var rel = list.filter(function (x) { return x.id !== e.id && x.k && x.k.some(function (k) { return k.length > 3 && new RegExp('(^|[^\\p{L}])' + k.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') + '([^\\p{L}]|$)', 'u').test(body.textContent); }); }).slice(0, 8);
    if (rel.length) {
      var rl = el('p', 'kd-art__rel'); rl.appendChild(el('span', '', T('in')));
      rel.forEach(function (x) { var b = el('button', 'kd-chip', x.t); b.type = 'button'; b.addEventListener('click', function () { show(x.id); }); rl.appendChild(b); });
      art.appendChild(rl);
    }
    /* 4.17.1: a second "Back to the dictionary" at the end of the entry */
    var back2 = el('button', 'kd-back kd-back--end', (lang() === 'ar' ? '→ ' : '← ') + T('back')); back2.type = 'button';
    back2.addEventListener('click', function () { state.open = ''; draw(true); if (panel) panel.scrollTop = 0; pageGo(''); });
    art.appendChild(back2);
    box.appendChild(art);
    verses(body);
    /* a link to another entry of the dictionary (#kd:holy-sepulchre) opens it here */
    [].forEach.call(body.querySelectorAll('a[href^="#kd:"]'), function (a) { a.addEventListener('click', function (ev) { ev.preventDefault(); show(a.getAttribute('href').slice(4)); }); });
    /* a Bible link opens the passage in the reader (and closes the dictionary) */
    [].forEach.call(body.querySelectorAll('a[href*="#/p/"]'), function (a) { var h = a.getAttribute('href'); a.setAttribute('href', h.slice(h.indexOf('#'))); });
  }
  /* where the entry comes from: each source named, and linked to the text it quotes (CCEL) */
  function sources(e) {
    var wrap = el('div', 'kd-art__src'), c = e.c || [], keys = e.s.split(',');
    wrap.appendChild(el('p', 'kd-src__h', T(c.length ? 'sources' : 'source')));
    var ul = el('ul', 'kd-src');
    keys.forEach(function (k) {
      var cs = c.filter(function (x) { return x[0] === k; }); if (!cs.length) cs = [[k, '', '']];
      cs.forEach(function (x) {
        var li = el('li'), name = T(x[0]), d = String(x[1] || '');
        var m = d.match(/^Q\. ?(\d+)$/); if (m) d = T('qn', m[1]);
        var lab = name + (d ? ({ ar: '، ', zh: '，' }[lang()] || ', ') + d : '');
        if (x[2]) { var a = el('a', '', lab); a.href = x[2]; a.target = '_blank'; a.rel = 'noopener'; li.appendChild(a); } else li.textContent = lab;
        ul.appendChild(li);
      });
    });
    wrap.appendChild(ul);
    return wrap;
  }
  function show(id) { state.open = id; draw(true); pageGo(id); if (panel) { if (!panel.open) openPanel(); panel.scrollTop = 0; } }
  function openPanel() { if (!panel) return; if (typeof window.KJTB_OPEN_PANEL === 'function') window.KJTB_OPEN_PANEL(panel); else panel.open = true; }
  function closePanel() { var x = document.querySelector('.kjtb-full-close'); if (x && panel && panel.classList.contains('kjtb-full')) x.click(); else if (panel) panel.open = false; }
  if (panel) { panel.addEventListener('toggle', function () { if (panel.open) draw(false); }); if (panel.open) setTimeout(function () { draw(false); }, 0); }

  /* Scripture in the entry, from the Bible of the page's language */
  function verses(body) {
    var spots = [].slice.call(body.querySelectorAll('.kd-v[data-v]')); if (!spots.length) return;
    var bible = (C.bibles || {})[lang()] || '';
    var fallback = function (s) { var p = s.getAttribute('data-v').split('.'); s.textContent = '📖 ' + p[1] + ':' + p[2] + (p[3] !== p[2] ? '–' + p[3] : ''); s.className = 'kd-v kd-v--ref'; };
    if (!C.passages || !bible) { spots.forEach(fallback); return; }
    fetch(C.passages + (C.passages.indexOf('?') < 0 ? '?' : '&') + 'tr=' + encodeURIComponent(bible) + '&q=' + spots.map(function (s) { return s.getAttribute('data-v'); }).join(','))
      .then(function (r) { return r.ok ? r.json() : null; }).then(function (j) {
        spots.forEach(function (s, i) {
          var it = j && j.items && j.items[i];
          if (!it || !it.length) return fallback(s);
          s.textContent = it.map(function (x) { return String(x[2]).replace(/<[^>]+>/g, ''); }).join(' ');
        });
      }).catch(function () { fromSaved(bible, spots, fallback); });
  }
  /* 4.36.0: without internet, the verses come from the Bible saved on this device (Offline window), when it is there */
  function fromSaved(bible, spots, fallback) {
    var O = window.KJTB_OFFLINE_CONFIG; if (!O || !window.caches) { spots.forEach(fallback); return; }
    var books = {};
    caches.open('kjtb-public-verses-3.6.0').then(function (cache) {
      return Promise.all(spots.map(function (s) {
        var p = s.getAttribute('data-v').split('.'), code = p[0];
        if (!books[code]) { var u = new URL(O.ajax); u.search = new URLSearchParams({ action: 'kjtb_data', op: 'offline_book', tr: bible, book: code }); books[code] = cache.match(u.href).then(function (r) { return r ? r.json() : null; }).catch(function () { return null; }); }
        return books[code].then(function (j) {
          var vs = j && Array.isArray(j.data) ? j.data.filter(function (x) { return +x.chapter === +p[1] && +x.verse >= +p[2] && +x.verse <= +(p[3] || p[2]); }) : [];
          if (!vs.length) return fallback(s);
          s.textContent = vs.map(function (x) { return String(x.text).replace(/<[^>]+>/g, ''); }).join(' ');
        });
      }));
    }).catch(function () { spots.forEach(fallback); });
  }
  /* 4.36.0: in the app (and once a Bible is saved for offline reading) the dictionary of the page's language is kept
     on the device too, quietly, so it opens without internet */
  function keep() { try { if (!navigator.onLine) return; var l = lang(); index(l); entries(l); } catch (e) {} }
  if (document.documentElement.classList.contains('kjt-app')) setTimeout(function () { if (window.requestIdleCallback) requestIdleCallback(keep); else keep(); }, 4000);
  window.addEventListener('kjtb-offline-saved', keep);

  /* ---------- while reading: the entries of this chapter ---------- */
  var reader = document.getElementById('kjtb-reader'), quick = null;
  function chapterLine() {
    if (!reader) return;
    var h2 = reader.querySelector('h2'); var old = reader.querySelector('.kd-line');
    if (!h2) { if (old) old.remove(); return; }
    var key = h2.textContent + '|' + lang(); if (old && old.getAttribute('data-key') === key) return;
    var L = lang();
    var text = plain([].map.call(reader.querySelectorAll('p[data-v]'), function (p) { return p.textContent; }).join(' '), L);
    index(L).then(function (list) {
      var found = [];
      list.forEach(function (e) {
        if (!e.k || !e.k.length) return;
        for (var i = 0; i < e.k.length; i++) {
          var k = e.k[i]; if (!k) continue;
          if (kwRe(k, L).test(text)) { found.push(e); break; }
        }
      });
      var cur = reader.querySelector('.kd-line'); if (cur) cur.remove();
      if (!found.length || !reader.contains(h2)) return;
      var line = el('p', 'kd-line'); line.setAttribute('data-key', key); line.setAttribute('data-kjt-notr', '');
      line.appendChild(el('span', 'kd-line__h', '📜 ' + T('in')));
      found.slice(0, 8).forEach(function (e) { var b = el('button', 'kd-line__b', e.t.replace(/\s*\(.*$/, '')); b.type = 'button'; b.addEventListener('click', function (ev) { peek(e, b); ev.stopPropagation(); }); line.appendChild(b); });
      h2.insertAdjacentElement('afterend', line);
    });
  }
  /* a name as a whole word; Russian, Greek and Hindi add endings (Вавилона), Arabic joins
     "and", "in", "to" to the front (وبابل), Chinese has no spaces between words */
  function kwRe(k, l) {
    k = plain(k, l);
    if (/^(ru|el)$/.test(l) && k.length > 5) k = k.replace(/[\u0430\u044f\u043e\u0435\u0438\u044b\u0439\u044c\u03b1\u03b7\u03bf\u03c5\u03c2\u03b9]{1,2}$/, '');
    var w = k.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    if (l === 'zh') return new RegExp(w);
    var pre = l === 'ar' ? '(^|[^\\p{L}])(?:[\u0648\u0641\u0628\u0644\u0643]{1,2})?' : '(^|[^\\p{L}])';
    var post = /^(ru|el|hi)$/.test(l) ? '\\p{L}{0,4}([^\\p{L}]|$)' : '([^\\p{L}]|$)';
    return new RegExp(pre + w + post, /^[a-z]/.test(k) ? 'iu' : 'u');
  }
  /* without accents and vowel marks (the Arabic and Greek Bibles have them, the dictionary's names mostly not) */
  function plain(t, l) {
    t = String(t).normalize('NFD').replace(/\p{M}/gu, '');
    if (l === 'ar') t = t.replace(/[\u0623\u0625\u0622\u0671]/g, '\u0627').replace(/\u0640/g, '');
    return l === 'el' || l === 'ru' ? t.toLowerCase() : t;
  }
  function peek(e, near) {
    if (quick) quick.remove();
    quick = el('div', 'kd-peek'); quick.setAttribute('role', 'dialog'); quick.setAttribute('data-kjt-notr', ''); if (lang() === 'ar') quick.setAttribute('dir', 'rtl');
    var x = el('button', 'kd-peek__x', '✕'); x.type = 'button'; x.setAttribute('aria-label', T('close')); x.addEventListener('click', function () { quick.remove(); quick = null; });
    quick.appendChild(x);
    quick.appendChild(el('p', 'kd-art__kind', ICON[e.g] + ' ' + T(e.g)));
    quick.appendChild(el('h3', 'kd-peek__t', e.t));
    quick.appendChild(el('p', 'kd-peek__x2', e.x));
    var more = el('button', 'kd-btn', T('more') + (lang() === 'ar' ? ' ←' : ' →')); more.type = 'button';
    more.addEventListener('click', function () { quick.remove(); quick = null; show(e.id); });
    quick.appendChild(more);
    near.closest('.kd-line').insertAdjacentElement('afterend', quick);
  }
  document.addEventListener('click', function (ev) { if (quick && !quick.contains(ev.target)) { quick.remove(); quick = null; } });
  if (reader) {
    var tm; new MutationObserver(function (list) { for (var i = 0; i < list.length; i++) { var t = list[i].target; if (t.closest && t.closest('.kd-line,.kd-peek')) continue; clearTimeout(tm); tm = setTimeout(chapterLine, 250); return; } }).observe(reader, { childList: true, subtree: false });
    setTimeout(chapterLine, 800);
  }

  /* ---------- opened from another page: ?kjtb_open=dict&kjtb_dict=babylon ---------- */
  try {
    var u = new URL(location.href), want = u.searchParams.get('kjtb_dict');
    if (want) { state.open = want.replace(/[^a-z0-9-]/g, ''); if (!C.page) u.searchParams.delete('kjtb_dict'); history.replaceState(history.state, '', u.pathname + u.search + u.hash); }
  } catch (e) {}
  window.KJTB_DICT_SHOW = show;
  if (C.page && box && !panel) draw(true);
})();
