/* KJT Kids Corner - Bible Games (Site Core 5.5.0)
   A menu of games in four groups (Action, Thinking & Puzzles, Family, Explore),
   with a Daily Challenge, personal bests and a trophy shelf (bronze = Easy,
   silver = Medium, gold = Hard). Everything runs in the browser; scores and
   trophies are kept on this device only.
   Games live in: this file (Word Seek, Spot the Difference, Picture Puzzle),
   games-action.js, games-think.js, games-family.js, games-explore.js.
   Each registers itself with window.KJTGames.register({...}).
   Site Core 7.0.0: those four files load when Bible Games comes near the screen. */
(function () {
  'use strict';
  /* 7.9.12: two places draw games: Bible Games ([data-kjt-games]) and Little Lambs, the early learning games ([data-kjt-early]).
     One game plays at a time; root is the place of the game being played. */
  var ROOT_MAIN = document.querySelector('[data-kjt-games]'), ROOT_EARLY = document.querySelector('[data-kjt-early]'), root = ROOT_MAIN || ROOT_EARLY;
  /* 7.9.20: Little Lambs (action) live in Kids Corner, every other game on the Fun & Games page */
  function rootOf(g) { return g && g.cat === 'action' ? ROOT_EARLY : ROOT_MAIN; }
  var dataEl = document.getElementById('kjt-games-data');
  var DATA = {}; try { DATA = JSON.parse(dataEl ? dataEl.textContent : '{}'); } catch (e) {}
  var THEMES = DATA.words || [], IMAGES = DATA.images || [], EXTRA = DATA.extra || {};
  var REG = [];
  /* 7.9.0: Kids Corner in another language - the letter games use that language's own words
     (assets/kids-games/lang/<lang>.json); letters are counted as the reader sees them (graphemes). */
  var PL = (window.KJT_LANG || {}).lang || 'en', LW = null;
  if (PL !== 'en' && DATA.langBase) fetch(DATA.langBase + PL + '.json', { credentials: 'same-origin' }).then(function (r) { return r.ok ? r.json() : null; }).then(function (j) { LW = j; }).catch(function () {});
  var SEG = null; try { if (window.Intl && Intl.Segmenter) SEG = new Intl.Segmenter(undefined, { granularity: 'grapheme' }); } catch (e) {}
  function G(s) { s = String(s || ''); if (SEG) return Array.from(SEG.segment(s), function (x) { return x.segment; }); try { return s.match(/\P{M}\p{M}*/gu) || []; } catch (e) { return s.split(''); } }
  function T(s) { return (PL !== 'en' && window.KJT_LANG) ? window.KJT_LANG.t(s) : s; }
  var FILL = { en: 'ABCDEFGHIJKLMNOPRSTUVWY', tl: 'ABDEGHIKLMNOPRSTUWY', ru: 'АБВГДЕИКЛМНОПРСТУЯ', el: 'ΑΒΓΔΕΗΙΚΛΜΝΟΠΡΣΤΥΩ', fr: 'ABCDEFGHIJLMNOPRSTUVE', es: 'ABCDEFGHIJLMNOPRSTUVYZ', ar: 'ابتثجحخدذرزسشصضطظعغفقكلمنهوي', zh: '主神爱光人天王山水火日月心生羊石', hi: 'कखगचजतदनपबमयरलवसह' };

  /* ---------- helpers shared by every game (the "kit") ---------- */
  var seed = 0;
  function mulberry() { seed |= 0; seed = seed + 0x6D2B79F5 | 0; var t = Math.imul(seed ^ seed >>> 15, 1 | seed); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }
  function rand() { return seed ? mulberry() : Math.random(); }
  function el(tag, attrs, kids) {
    var n = document.createElement(tag);
    if (attrs) Object.keys(attrs).forEach(function (k) {
      var v = attrs[k];
      if (v === null || v === undefined || v === false) return;
      if (k === 'text') n.textContent = v; else if (k === 'class') n.className = v;
      else if (k === 'style') n.style.cssText = v;
      else if (k === 'html') n.innerHTML = v;
      else if (k.indexOf('on') === 0) n.addEventListener(k.slice(2), v); else n.setAttribute(k, v);
    });
    (kids || []).forEach(function (c) { if (c) n.appendChild(typeof c === 'string' ? document.createTextNode(c) : c); });
    return n;
  }
  function rnd(a, b) { return a + rand() * (b - a); }
  function ri(a, b) { return Math.floor(rnd(a, b + 1)); }
  function pick(a) { return a[Math.floor(rand() * a.length)]; }
  function shuffle(a) { a = a.slice(); for (var i = a.length - 1; i > 0; i--) { var j = Math.floor(rand() * (i + 1)), t = a[i]; a[i] = a[j]; a[j] = t; } return a; }
  function store(k, v) { try { if (v === undefined) return JSON.parse(localStorage.getItem('kjt_games_' + k)); localStorage.setItem('kjt_games_' + k, JSON.stringify(v)); } catch (e) { return null; } }
  function sound(n) { if (window.KJTSound) window.KJTSound.play(n); }
  var PRAISE = ['Wonderful!', 'Well done!', 'Brilliant!', 'Great job!', 'Super!', 'Amazing!', 'Glory to God!'];
  function celebrate(box, text, again, extra) {
    var c = el('div', { class: 'kg-done', role: 'status' }, [
      el('p', { class: 'kg-done__stars', text: '\u2b50 \ud83c\udf89 \u2b50', 'aria-hidden': 'true' }),
      el('p', { class: 'kg-done__text' }, [el('span', { text: pick(PRAISE) }), ' ', el('span', { text: text })]),
      extra || null,
      el('div', { class: 'kt-row', style: 'justify-content:center' }, [
        el('button', { class: 'kt-btn kt-btn--yellow', type: 'button', text: 'Play again \u2192', onclick: again || function () { start(); } }),
        el('button', { class: 'kt-btn kt-btn--ghost', type: 'button', text: '\ud83c\udfae All games', onclick: function () { showMenu(); } })
      ])
    ]);
    box.appendChild(c);
    c.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
  }
  function note(box, text, cls) { var n = box.querySelector('.kg-note'); if (!n) { n = el('p', { class: 'kg-note', 'aria-live': 'polite' }); box.appendChild(n); } n.className = 'kg-note ' + (cls || ''); n.textContent = text; }
  function nextImages(filter) {
    var list = IMAGES.filter(filter || function () { return true; });
    var recent = store('recentimg') || [];
    function rank(x) { var i = recent.indexOf(x.src); return i < 0 ? -1 : 1000 - i; }
    return shuffle(list).sort(function (a, b) { return rank(a) - rank(b); });
  }
  function rememberImage(src) { var r = (store('recentimg') || []).filter(function (x) { return x !== src; }); r.unshift(src); store('recentimg', r.slice(0, Math.max(3, Math.floor(IMAGES.length / 2)))); }
  function loadImage(src) { return new Promise(function (res, rej) { var i = new Image(); i.decoding = 'async'; i.onload = function () { res(i); }; i.onerror = rej; i.src = src; }); }
  /* Trophies: bronze (Easy), silver (Medium), gold (Hard); the best one is kept. */
  var MEDAL = { easy: 1, medium: 2, hard: 3, ultra: 3 }, MEDAL_ICON = ['', '\ud83e\udd49', '\ud83e\udd48', '\ud83e\udd47'];
  function award(id, level) {
    var t = store('trophies') || {}, m = MEDAL[level] || 1, isNew = (t[id] || 0) < m;
    if (isNew) { t[id] = m; store('trophies', t); }
    try { window.dispatchEvent(new CustomEvent('kjt-achieve', { detail: { type: 'trophy' } })); } catch (e) {}
    if (daily && daily.id === id && daily.level === level) { var d = store('daily') || {}; d[daily.key] = 1; store('daily', d); }
    return isNew;
  }
  /* Personal bests per game and level ('high' = bigger is better, 'low' = smaller). */
  function best(id, level, score, dir) {
    var b = store('best') || {}, k = id + ':' + level, old = b[k], better = old === undefined || old === null || (dir === 'low' ? score < old : score > old);
    if (better) { b[k] = score; store('best', b); }
    return { best: better ? score : old, isNew: better && old !== undefined && old !== null, first: old === undefined || old === null };
  }
  function bestOf(id, level) { var b = store('best') || {}; return b[id + ':' + level]; }
  var cleanups = [];
  function onLeave(fn) { cleanups.push(fn); }
  function leave() { if (window.KJTVoice) window.KJTVoice.stop(); cleanups.splice(0).forEach(function (f) { try { f(); } catch (e) {} }); }
  /* Questions: the game bank, plus the Adventure Trail quizzes and Who Am I? riddles already on the page. */
  var QCACHE = null;
  function questions() {
    if (QCACHE) return QCACHE;
    var out = (EXTRA.questions || []).map(function (q) { return { cat: q.cat, lvl: q.lvl, q: q.q, a: q.a.slice() }; });
    try { JSON.parse(document.getElementById('kjt-trail-data').textContent).trails.forEach(function (t) { t.stops.forEach(function (s) { (s.quiz || []).forEach(function (q) { var r = q[q.correct]; var w = ['a', 'b', 'c'].filter(function (k) { return k !== q.correct && q[k]; }).map(function (k) { return q[k]; }); if (r && w.length) out.push({ cat: t.key === 'saints' ? 'church' : t.key === 'jesus' ? 'nt' : 'ot', lvl: 1, q: q.q, a: [r].concat(w) }); }); }); }); } catch (e) {}
    try { JSON.parse(document.getElementById('kjt-whoami-data').textContent).forEach(function (r) { if (r.answer && r.wrong1 && r.wrong2) out.push({ cat: /^Saint/.test(r.answer) ? 'church' : 'mixed', lvl: 2, q: 'Who am I? ' + r.clues.join(' '), a: [r.answer, r.wrong1, r.wrong2] }); }); } catch (e) {}
    return (QCACHE = out);
  }
  /* ---------- 7.20.0: play with a friend by a game code (chess and Word Builder) ----------
     One player starts a game and gets a code (or a link to send); the friend types the code or opens the link.
     The two phones read a small file on the site every few seconds while waiting; nothing else is kept. */
  var MP = window.KJT_MP || null;
  function mpPost(data) {
    var fd = new URLSearchParams(); fd.set('action', 'kjt_mp');
    Object.keys(data).forEach(function (k) { fd.set(k, typeof data[k] === 'object' ? JSON.stringify(data[k]) : String(data[k])); });
    return fetch(MP.a, { method: 'POST', body: fd, credentials: 'omit', cache: 'no-store' }).then(function (r) {
      return r.json().catch(function () { return { success: false, data: { why: 'net' } }; }).then(function (j) {
        if (!j || !j.success) { var e = new Error((j && j.data && j.data.why) || 'net'); e.why = e.message; e.data = j && j.data && j.data.data; throw e; }
        return j.data;
      });
    });
  }
  var net = {
    ok: function () { return !!MP; },
    saved: function (game) { var x = store('mp_' + game); return x && x.code ? x : null; },
    forget: function (game) { store('mp_' + game, null); },
    create: function (game, state, seats) { return mpPost({ op: 'new', game: game, state: state, seats: seats || 2 }).then(function (s) { store('mp_' + game, s); return s; }); },
    join: function (game, code) { return mpPost({ op: 'join', code: code }).then(function (s) { if (s.game !== game) { var e = new Error('other'); e.why = 'other'; e.game = s.game; throw e; } store('mp_' + game, { code: s.code, key: s.key, seat: s.seat, v: s.v, game: s.game }); return s; }); },
    get: function (s) { return fetch(MP.f + s.code + '.json?n=' + Date.now(), { cache: 'no-store', credentials: 'omit' }).then(function (r) { if (r.status === 404) return mpPost({ op: 'get', code: s.code }); if (!r.ok) throw new Error('net'); return r.json(); }); },
    /* 7.21.0: change the shared game with fn(state) (both players at once: tried again on the latest) */
    update: function (s, fn, tries) {
      tries = tries || 0;
      return net.get(s).then(function (d) { s.v = d.v; return net.put(s, fn(d.state)).then(function () { return d; }); }).catch(function (e) { if (e && e.why === 'late' && tries < 5) return net.update(s, fn, tries + 1); throw e; });
    },
    put: function (s, state) { return mpPost({ op: 'put', code: s.code, key: s.key, seat: s.seat, v: s.v, state: state }).then(function (r) { s.v = r.v; store('mp_' + s.game, s); return r.v; }); },
    /* calls back with the game's file whenever it changes; slows down when the page is hidden */
    watch: function (s, cb) {
      var stopped = false, timer = null, fails = 0;
      function tick() {
        timer = null; if (stopped) return;
        if (document.hidden) { timer = setTimeout(tick, 6000); return; }
        net.get(s).then(function (d) { fails = 0; if (stopped) return; if (d && d.v > s.v) { s.v = d.v; store('mp_' + s.game, s); cb(d); } else if (d && d.seats) cb(d, true); })
          .catch(function (e) { fails++; if (e && e.why === 'gone') { stopped = true; cb(null); } })
          .then(function () { if (!stopped) timer = setTimeout(tick, fails ? Math.min(15000, 2500 * (fails + 1)) : 2500); });
      }
      function vis() { if (!document.hidden && !stopped && timer) { clearTimeout(timer); tick(); } }
      document.addEventListener('visibilitychange', vis); tick();
      var stop = function () { stopped = true; clearTimeout(timer); document.removeEventListener('visibilitychange', vis); };
      onLeave(stop); return stop;
    },
    link: function (game, code) { return location.origin + '/fun-and-games/?kg_join=' + code + '#play-' + game; },
    /* a game code asked for in the address (?kg_join=CODE), used once */
    pending: function (game) {
      try { var u = new URL(location.href), c = (u.searchParams.get('kg_join') || '').toUpperCase().replace(/[^A-Z0-9]/g, ''); if (!c || !new RegExp('#play-' + game + '$').test(location.hash)) return ''; u.searchParams.delete('kg_join'); history.replaceState(history.state, '', u.pathname + u.search + u.hash); return c; } catch (e) { return ''; }
    },
    why: function (e) {
      var w = e && e.why;
      return T(w === 'full' ? 'This game is already full.' : w === 'gone' || w === 'code' ? 'No game has this code. Check the code, or start a new game.' : w === 'other' ? 'This code is for a different game.' : w === 'busy' ? 'Too many new games just now. Try again in a little while.' : 'There is no internet connection. Playing with a friend online needs the internet on both phones.');
    },
    /* the code, big, with Copy and Share */
    card: function (game, code, waiting) {
      var link = net.link(game, code), msg = el('p', { class: 'kg-net__msg', 'aria-live': 'polite' });
      var box = el('div', { class: 'kg-net' }, [
        el('p', { class: 'kg-net__t', text: T('Your game code') }),
        el('p', { class: 'kg-net__code', text: code.replace(/(...)(...)/, '$1 $2') }),
        el('p', { class: 'kg-net__how', text: T('Your friend opens this game, chooses "Play with a friend", and types the code. Or send them the link.') }),
        el('div', { class: 'kt-row', style: 'justify-content:center' }, [
          navigator.share ? el('button', { class: 'kt-btn kt-btn--yellow', type: 'button', text: '📤 ' + T('Send the link'), onclick: function () { navigator.share({ title: T('Play with me'), text: T('Play with me! Game code:') + ' ' + code, url: link }).catch(function () {}); } }) : null,
          el('button', { class: 'kt-btn kt-btn--ghost', type: 'button', text: '📋 ' + T('Copy the link'), onclick: function () { var done = function () { msg.textContent = T('Copied.'); }; if (navigator.clipboard) navigator.clipboard.writeText(link).then(done, function () { msg.textContent = link; }); else msg.textContent = link; } })
        ]),
        msg
      ]);
      if (waiting) box.appendChild(el('p', { class: 'kg-net__wait' }, [el('span', { class: 'kgm-spin', 'aria-hidden': 'true' }), el('span', { text: T('Waiting for your friend to join…') })]));
      return box;
    },
    /* the "Play with a friend" choices: start a game, or join one with a code */
    chooser: function (game, onNew, onJoin, code0) {
      var msg = el('p', { class: 'kg-net__msg', 'aria-live': 'polite' });
      var inp = el('input', { class: 'kg-net__in', type: 'text', inputmode: 'text', autocomplete: 'off', autocapitalize: 'characters', spellcheck: 'false', maxlength: '7', placeholder: 'ABC 123', 'aria-label': T('Game code') });
      if (code0) inp.value = code0;
      var busy = false;
      function run(p) { if (busy) return; if (!navigator.onLine) { msg.textContent = net.why({}); return; } busy = true; msg.textContent = T('One moment…'); p().catch(function (e) { msg.textContent = net.why(e); }).then(function () { busy = false; }); }
      var box = el('div', { class: 'kg-net kg-net--choose' }, [
        el('p', { class: 'kg-net__t', text: '🌐 ' + T('Play with a friend online') }),
        el('p', { class: 'kg-net__how', text: T('On two phones, near or far. Both need the internet. No account is needed.') }),
        el('div', { class: 'kt-row', style: 'justify-content:center' }, [el('button', { class: 'kt-btn kt-btn--yellow', type: 'button', text: '➕ ' + T('Start a new game'), onclick: function () { run(onNew); } })]),
        el('p', { class: 'kg-net__or', text: T('or join your friend’s game:') }),
        el('div', { class: 'kg-net__join' }, [inp, el('button', { class: 'kt-btn kt-btn--ghost', type: 'button', text: T('Join'), onclick: function () { var c = inp.value.toUpperCase().replace(/[^A-Z0-9]/g, ''); if (c.length !== 6) { msg.textContent = T('The code has 6 letters and numbers.'); return; } run(function () { return onJoin(c); }); } })]),
        msg
      ]);
      inp.addEventListener('keydown', function (e) { if (e.key === 'Enter') box.querySelector('.kg-net__join button').click(); });
      return box;
    },
    /* your turn: a sound and a little buzz */
    nudge: function () { sound('bell'); try { if (navigator.vibrate) navigator.vibrate(120); } catch (e) {} }
  };
  var KIT = { net: net, el: el, rnd: rnd, ri: ri, pick: pick, shuffle: shuffle, store: store, sound: sound, celebrate: celebrate, note: note, rand: rand,
    nextImages: nextImages, rememberImage: rememberImage, loadImage: loadImage, award: award, best: best, bestOf: bestOf, onLeave: onLeave, questions: questions,
    words: THEMES, images: IMAGES, pics: DATA.pics || [], data: EXTRA, G: G, T: T, lang: PL, lw: function () { return LW; }, start: function () { start(); }, menu: function () { showMenu(); } };
  window.KJTGames = { register: function (g) { REG.push(g); }, kit: KIT };

  /* ---------- the menu, the Daily Challenge and the trophy shelf ---------- */
  /* 7.9.18: colourful drawn icons for games whose emoji looked grey and dull */
  var ART = {
    seek: '<svg viewBox="0 0 48 48" aria-hidden="true"><rect x="2" y="2" width="36" height="36" rx="7" fill="#FFF3C4" stroke="#3E093F" stroke-width="2.5"/><g font-family="Georgia,serif" font-weight="800" font-size="9" text-anchor="middle" fill="#3E093F"><text x="10" y="15">J</text><text x="20" y="15">O</text><text x="30" y="15">Y</text><text x="10" y="25">K</text><text x="20" y="25">I</text><text x="30" y="25">N</text><text x="10" y="35">G</text><text x="20" y="35">A</text><text x="30" y="35">B</text></g><rect x="4.5" y="7" width="31" height="11" rx="5.5" fill="none" stroke="#0B9A8C" stroke-width="2.5"/><circle cx="31" cy="31" r="9" fill="#BDE6FF" fill-opacity=".75" stroke="#2E86C1" stroke-width="3.5"/><path d="M37.5 37.5 L45 45" stroke="#C0392B" stroke-width="5.5" stroke-linecap="round"/></svg>',
    sudoku: '<svg viewBox="0 0 48 48" aria-hidden="true"><rect x="2" y="2" width="44" height="44" rx="8" fill="#3E093F"/><g><rect x="5" y="5" width="12" height="12" rx="3" fill="#F3C548"/><rect x="18" y="5" width="12" height="12" rx="3" fill="#2E86C1"/><rect x="31" y="5" width="12" height="12" rx="3" fill="#5DC1B9"/><rect x="5" y="18" width="12" height="12" rx="3" fill="#2E9E6B"/><rect x="18" y="18" width="12" height="12" rx="3" fill="#FF9F4A"/><rect x="31" y="18" width="12" height="12" rx="3" fill="#7A5BB5"/><rect x="5" y="31" width="12" height="12" rx="3" fill="#C0392B"/><rect x="18" y="31" width="12" height="12" rx="3" fill="#F3C548"/><rect x="31" y="31" width="12" height="12" rx="3" fill="#2E86C1"/></g><g font-family="Georgia,serif" font-weight="800" font-size="10" text-anchor="middle" fill="#fff"><text x="11" y="15">5</text><text x="24" y="15">3</text><text x="37" y="15">9</text><text x="11" y="28">1</text><text x="24" y="28">7</text><text x="37" y="28">4</text><text x="11" y="41">8</text><text x="24" y="41">2</text><text x="37" y="41">6</text></g></svg>',
    words: '<svg viewBox="0 0 48 48" aria-hidden="true"><defs><linearGradient id="kgwt" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFF7DA"/><stop offset="1" stop-color="#F3C548"/></linearGradient></defs><rect x="2" y="2" width="44" height="44" rx="9" fill="#0B7778"/><g stroke="#3E093F" stroke-width="2.2"><rect x="5" y="7" width="18" height="18" rx="3.5" fill="url(#kgwt)"/><rect x="25" y="7" width="18" height="18" rx="3.5" fill="url(#kgwt)"/><rect x="15" y="25" width="18" height="18" rx="3.5" fill="url(#kgwt)"/></g><g font-family="Georgia,serif" font-weight="900" font-size="14" text-anchor="middle" fill="#3E093F"><text x="14" y="21">J</text><text x="34" y="21">O</text><text x="24" y="39">Y</text></g></svg>',
    solitaire: '<svg viewBox="0 0 48 48" aria-hidden="true"><rect x="2" y="2" width="44" height="44" rx="9" fill="#0E5E4A"/><g transform="rotate(-12 17 26)"><rect x="6" y="9" width="20" height="28" rx="3" fill="#25458F" stroke="#fff" stroke-width="1.6"/><path d="M15 15h2v16h-2z M12.5 19h7v2h-7z M13 25.5l6 1.5v1.6l-6-1.5z" fill="#F3C548"/></g><rect x="20" y="10" width="20" height="28" rx="3" fill="#FFFDF5" stroke="#BFA66C" stroke-width="1.2"/><text x="23" y="18" font-family="Georgia,serif" font-weight="800" font-size="7" fill="#B0182E">7</text><path d="M30 20l1.6 3.4 3.6.4-2.7 2.4.8 3.6-3.3-1.9-3.3 1.9.8-3.6-2.7-2.4 3.6-.4z" fill="#B0182E"/><rect x="24" y="31" width="20" height="14" rx="3" fill="#F7ECD0" stroke="#9A7536" stroke-width="1.4"/><path d="M28 38 C31 34 37 34 39 37.5 L42 35 41.4 38 42 41 39 38.6 C37 42 31 42 28 38Z" fill="#0B7778"/></svg>',
    chess: '<svg viewBox="0 0 48 48" aria-hidden="true"><rect x="2" y="2" width="44" height="44" rx="9" fill="#F3C548"/><path d="M2 24 H46 V37 a9 9 0 0 1 -9 9 H11 a9 9 0 0 1 -9 -9Z" fill="#2E86C1"/><path d="M14 40 H34 L32 34 H16Z" fill="#3E093F"/><path d="M17 34 C17 27 21 24 22 20 L15 23 L12 19 L20 9 L22 6 L24 9 C31 9 35 15 34 22 C33 28 31 31 31 34Z" fill="#fff" stroke="#3E093F" stroke-width="2.6" stroke-linejoin="round"/><circle cx="24" cy="13.5" r="1.8" fill="#3E093F"/><path d="M26 6 v-4 M24 4 h4" stroke="#C0392B" stroke-width="2" stroke-linecap="round"/></svg>'
  };
  /* 7.20.2: games for more than one player say so on their card (👥), and those you can play with a friend online too (🌐) */
  var MULTI = { chess: ['2 players', 1], words: ['2 players', 1], ttt: ['2 players', 1], duel: ['2 players', 1], journey: ['1–4 players', 1], c4: ['2 players', 1], checkers: ['2 players', 1], mancala: ['2 players', 1], morris: ['2 players', 1], hunt: ['1–2 players', 1], tavli: ['2 players', 1], whoami2: ['2 players', 1], verserace: ['2 players', 1], seekrace: ['2 players', 1] };
  function multiBadge(id) {
    var m = MULTI[id]; if (!m) return null;
    var b = el('span', { class: 'kg-card__multi' }, [el('span', { class: 'kg-card__multi-i', 'aria-hidden': 'true', text: '👥' }), el('span', { text: T(m[0]) })]);
    if (m[1]) b.appendChild(el('span', { class: 'kg-card__multi-o' }, [el('span', { 'aria-hidden': 'true', text: '🌐 ' }), el('span', { text: T('online') })]));
    return b;
  }
  function iconEl(g) { var s = el('span', { class: 'kg-card__icon' + (ART[g.id] ? ' kg-card__icon--art' : ''), 'aria-hidden': 'true' }); if (ART[g.id]) s.innerHTML = ART[g.id]; else s.textContent = g.icon; return s; }
  var CATS = [['action', '\ud83d\udc11', 'Little Lambs: early learning', 'Gentle, simple games made for little ones (about ages 3 to 7).'], ['think', '\ud83e\udde0', 'Thinking & Puzzles'], ['family', '\ud83c\udfb2', 'Family & Board Games'], ['explore', '\ud83d\uddfa\ufe0f', 'Explore']];
  var LEVELS = [['easy', 'Easy'], ['medium', 'Medium'], ['hard', 'Hard']];
  /* 7.9.16: a game can have its own levels (Sudoku adds Ultra Hard) and can be for one language only (Word Builder: English) */
  function levelsOf(g) { return (g && g.levels) || LEVELS; }
  function shown(g) { return !g.langs || g.langs.indexOf(PL) >= 0; }
  var state = { game: null, level: store('level') || 'easy' }, daily = null, stage = null, token = 0;
  function dayNumber() { var d = new Date(); return Math.floor(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()) / 86400000); }
  function dailyPick() {
    var list = REG.filter(function (g) { return g.daily && shown(g) && rootOf(g) === ROOT_MAIN; }); if (!list.length) return null;
    var n = dayNumber(), g = list[(n * 7 + 3) % list.length];
    return { id: g.id, level: LEVELS[n % 3][0], key: String(n), seed: (n * 2654435761) % 4294967296 || 7 };
  }
  function streak() { var d = store('daily') || {}, n = dayNumber(), c = 0; if (!d[n]) n--; while (d[n]) { c++; n--; } return c; }
  function find(id) { for (var i = 0; i < REG.length; i++) if (REG[i].id === id) return REG[i]; return null; }
  function showMenu() {
    leave(); seed = 0; daily = null; state.game = null; stage = null;
    if (ROOT_EARLY && ROOT_MAIN) { drawMenu(ROOT_EARLY, true); drawMenu(ROOT_MAIN, false); }
    else drawMenu(root, root === ROOT_EARLY);
  }
  function drawMenu(root, early) {
    root.innerHTML = '';
    if (early) return drawEarly(root);
    var t = store('trophies') || {}, counts = [0, 0, 0, 0];
    REG.forEach(function (g) { if (rootOf(g) === root) counts[t[g.id] || 0]++; });
    var dp = dailyPick(), done = dp && (store('daily') || {})[dp.key], dg = dp && find(dp.id), st = streak();
    if (dg) root.appendChild(el('button', { class: 'kg-daily' + (done ? ' done' : ''), type: 'button', onclick: function () { open(dg.id, dp.level, dp); } }, [
      el('span', { class: 'kg-daily__icon', text: done ? '\u2705' : '\ud83d\udcc5', 'aria-hidden': 'true' }),
      el('span', { class: 'kg-daily__text' }, [el('small', { text: 'Daily Challenge' + (st ? ' \u00b7 \ud83d\udd25 ' + st + '-day streak' : '') }),
        el('strong', { text: dg.icon + ' ' + dg.name + ' \u00b7 ' + LEVELS.filter(function (l) { return l[0] === dp.level; })[0][1] }),
        el('span', { text: done ? 'Done for today! Come back tomorrow for a new one.' : 'The same challenge for everyone today. Can you do it?' })]),
      el('span', { class: 'kg-daily__go', text: '\u2192', 'aria-hidden': 'true' })
    ]));
    root.appendChild(el('p', { class: 'kg-shelf' }, [el('strong', { text: '\ud83c\udfc6 My trophies: ' }), '\ud83e\udd47 ' + counts[3] + '   \ud83e\udd48 ' + counts[2] + '   \ud83e\udd49 ' + counts[1], el('small', { text: '   Easy = bronze, Medium = silver, Hard = gold' })]));
    CATS.forEach(function (c) {
      var games = REG.filter(function (g) { return g.cat === c[0] && shown(g) && rootOf(g) === root; }); if (!games.length) return;
      var grid = el('div', { class: 'kg-menu' });
      games.forEach(function (g) {
        var m = t[g.id] || 0;
        grid.appendChild(el('button', { class: 'kg-card', type: 'button', onclick: function () { open(g.id); } }, [
          iconEl(g),
          el('span', { class: 'kg-card__name', text: g.name }),
          el('span', { class: 'kg-card__blurb', text: g.blurb }),
          m ? el('span', { class: 'kg-card__medal', text: MEDAL_ICON[m], title: 'Best trophy' }) : null,
          multiBadge(g.id)
        ]));
      });
      root.appendChild(el('div', { class: 'kg-group' + (c[3] ? ' kg-group--young' : '') }, [el('h4', { class: 'kg-group__title', text: c[1] + ' ' + c[2] }), c[3] ? el('p', { class: 'kg-group__note', text: c[3] }) : null, grid]));
    });
  }
  /* the Little Lambs menu: big, friendly cards, no trophies talk */
  function drawEarly(root) {
    var t = store('trophies') || {}, grid = el('div', { class: 'kg-menu kg-menu--early' });
    REG.filter(function (g) { return rootOf(g) === root; }).forEach(function (g) {
      var m = t[g.id] || 0;
      grid.appendChild(el('button', { class: 'kg-card kg-card--early', type: 'button', onclick: function () { open(g.id); } }, [
        iconEl(g),
        el('span', { class: 'kg-card__name', text: g.name }),
        el('span', { class: 'kg-card__blurb', text: g.blurb }),
        m ? el('span', { class: 'kg-card__medal', text: MEDAL_ICON[m], title: 'Best trophy' }) : null
      ]));
    });
    if (!grid.children.length) { root.appendChild(el('p', { class: 'kt-note', text: 'Loading the games…' })); return; }
    root.appendChild(el('p', { class: 'kg-early-note', text: 'Tap a picture to play. A grown-up can choose Easy, Medium or Hard.' }));
    root.appendChild(grid);
  }
  function open(id, level, dailySpec) {
    var g = find(id); if (!g) return showMenu();
    var was = root; leave(); root = rootOf(g);
    if (was && was !== root && ROOT_MAIN && ROOT_EARLY) drawMenu(was, was === ROOT_EARLY);
    state.game = id; daily = dailySpec || null;
    if (level) state.level = level;
    root.innerHTML = '';
    var levels = el('div', { class: 'kg-levels', role: 'group', 'aria-label': 'Difficulty' });
    function drawLevels() {
      levels.innerHTML = '';
      if (g.noLevels) return;
      var GL = levelsOf(g); if (!GL.some(function (l) { return l[0] === state.level; })) state.level = GL[Math.min(GL.length - 1, ['easy', 'medium', 'hard', 'ultra'].indexOf(state.level))] ? GL[Math.min(GL.length - 1, Math.max(0, ['easy', 'medium', 'hard', 'ultra'].indexOf(state.level)))][0] : GL[0][0];
      GL.forEach(function (l) {
        levels.appendChild(el('button', { class: 'kg-level', type: 'button', 'aria-pressed': l[0] === state.level ? 'true' : 'false', text: l[1], disabled: daily ? 'disabled' : null,
          onclick: function () { state.level = l[0]; store('level', l[0]); drawLevels(); start(); } }));
      });
    }
    drawLevels();
    root.appendChild(el('div', { class: 'kg-head' }, [
      el('button', { class: 'kt-btn kt-btn--ghost kg-back', type: 'button', text: root === ROOT_EARLY && ROOT_MAIN ? '\ud83d\udc11 All Little Lambs games' : '\ud83c\udfae All games', onclick: showMenu }),
      el('h4', { class: 'kg-title', text: g.icon + ' ' + g.name + (daily ? '  \u00b7  \ud83d\udcc5 Daily Challenge' : '') })
    ]));
    root.appendChild(el('div', { class: 'kg-bar' }, [levels, el('button', { class: 'kt-btn kt-btn--ghost', type: 'button', text: '\ud83d\udd04 New game', onclick: function () { start(); } })]));
    stage = el('div', { class: 'kg-stage' });
    root.appendChild(stage);
    start();
    root.scrollIntoView({ behavior: 'smooth', block: 'start' });
  }
  function start() {
    var g = find(state.game); if (!g || !stage) return;
    leave(); token++; var my = token, st = stage;
    seed = daily ? daily.seed : 0;
    st.innerHTML = '';
    var alive = function () { return my === token && document.body.contains(st); };
    try { Promise.resolve(g.run(st, state.level, alive, KIT)).catch(function () { note(st, 'Something went wrong loading this game. Press New game to try again.', 'try'); }); }
    catch (e) { note(st, 'Something went wrong loading this game. Press New game to try again.', 'try'); }
  }

  /* =================================================================
     1. WORD SEEK
     ================================================================= */
  function wordSeek(box, level) {
    var cfg = { easy: { n: 8, count: 6, dirs: [[0, 1], [1, 0]] },
                medium: { n: 10, count: 8, dirs: [[0, 1], [1, 0], [1, 1], [-1, 1]] },
                hard: { n: 12, count: 11, dirs: [[0, 1], [1, 0], [1, 1], [-1, 1], [0, -1], [-1, 0], [-1, -1], [1, -1]] } }[level];
    var recentW = store('recentwords') || [], recentT = store('recentthemes') || [];
    var THM = (LW && LW.themes && LW.themes.length) ? LW.themes : THEMES;
    var themes = shuffle(THM).sort(function (a, b) { return recentT.indexOf(a.theme) - recentT.indexOf(b.theme); });
    var grid, placed, theme;
    for (var t = 0; t < themes.length; t++) {
      theme = themes[t];
      var words = shuffle(theme.words.filter(function (w) { var n = G(w).length; return n <= cfg.n && n >= (PL === 'zh' ? 2 : 3); }))
        .sort(function (a, b) { return (recentW.indexOf(a) >= 0) - (recentW.indexOf(b) >= 0); });
      if (words.length < Math.min(4, cfg.count)) continue;
      grid = []; for (var r = 0; r < cfg.n; r++) grid.push(new Array(cfg.n).fill(''));
      placed = [];
      for (var w = 0; w < words.length && placed.length < cfg.count; w++) {
        var cells = place(words[w]);
        if (cells) placed.push({ word: words[w], cells: cells, found: false });
      }
      if (placed.length >= Math.min(4, cfg.count)) break;
    }
    function place(word) {
      if (placed.some(function (p) { return p.word === word || p.word.indexOf(word) >= 0 || word.indexOf(p.word) >= 0; })) return null;
      var g = G(word);
      for (var tries = 0; tries < 250; tries++) {
        var d = pick(cfg.dirs), r0 = ri(0, cfg.n - 1), c0 = ri(0, cfg.n - 1), cells = [], ok = true;
        for (var i = 0; i < g.length; i++) {
          var r = r0 + d[0] * i, c = c0 + d[1] * i;
          if (r < 0 || c < 0 || r >= cfg.n || c >= cfg.n || (grid[r][c] && grid[r][c] !== g[i])) { ok = false; break; }
          cells.push([r, c]);
        }
        if (!ok) continue;
        cells.forEach(function (rc, i) { grid[rc[0]][rc[1]] = g[i]; });
        return cells;
      }
      return null;
    }
    /* Fill with letters from the hidden words so the puzzle is not too easy. */
    var pool = G(placed.map(function (p) { return p.word; }).join('') + (FILL[PL] || FILL.en));
    grid.forEach(function (row) { for (var c = 0; c < row.length; c++) if (!row[c]) row[c] = pool[ri(0, pool.length - 1)]; });
    store('recentwords', placed.map(function (p) { return p.word; }).concat(recentW).slice(0, 60));
    store('recentthemes', [theme.theme].concat(recentT.filter(function (x) { return x !== theme.theme; })).slice(0, 12));

    var board = el('div', { class: 'kg-seek', style: '--n:' + cfg.n, role: 'grid', 'aria-label': 'Letter grid' });
    var cellsEl = [];
    grid.forEach(function (row, r) { row.forEach(function (ch, c) {
      var b = el('div', { class: 'kg-cell', 'data-r': r, 'data-c': c, role: 'gridcell', text: ch });
      board.appendChild(b); cellsEl.push(b);
    }); });
    var list = el('ul', { class: 'kg-words' });
    placed.sort(function (a, b) { return a.word < b.word ? -1 : 1; }).forEach(function (p) { p.li = el('li', { text: p.word }); list.appendChild(p.li); });
    box.appendChild(el('p', { class: 'kg-theme', text: 'Theme: ' + theme.theme }));
    box.appendChild(el('div', { class: 'kg-seek-wrap' }, [board, el('div', { class: 'kg-side' }, [
      el('p', { class: 'kt-note', text: level === 'hard' ? 'Words can go in any direction, even backwards!' : level === 'medium' ? 'Words go across, down and diagonally.' : 'Words go across and down.' }),
      list,
      el('button', { class: 'kt-btn kt-btn--ghost', type: 'button', text: '\ud83d\udca1 Hint', onclick: hint }),
      el('p', { class: 'kt-note', text: 'Drag across a word, or tap its first and last letter.' })
    ])]));
    var colours = ['#F3C548', '#8BD18F', '#9AD0F5', '#F7A8C8', '#FFB27A', '#C9B6F2', '#7FD6C9', '#FFD37A', '#B7E07F', '#F4A6A6', '#A7C7FF', '#E7B8FF'];
    function cellAt(x, y) { var t = document.elementFromPoint(x, y); return t && t.classList && t.classList.contains('kg-cell') && board.contains(t) ? t : null; }
    function rc(e) { return [+e.getAttribute('data-r'), +e.getAttribute('data-c')]; }
    function line(a, b) {
      var dr = b[0] - a[0], dc = b[1] - a[1], len = Math.max(Math.abs(dr), Math.abs(dc));
      if (len === 0) return [a];
      if (!(dr === 0 || dc === 0 || Math.abs(dr) === Math.abs(dc))) return null;
      var sr = dr / len, sc = dc / len, out = [];
      for (var i = 0; i <= len; i++) out.push([a[0] + sr * i, a[1] + sc * i]);
      return out;
    }
    function paint(cells, cls, on) { cellsEl.forEach(function (e) { e.classList.remove(cls); }); if (on && cells) cells.forEach(function (p) { cellsEl[p[0] * cfg.n + p[1]].classList.add(cls); }); }
    function check(cells) {
      if (!cells || cells.length < 2) return false;
      var key = cells.map(function (p) { return p.join(','); }).join('|'), rev = cells.slice().reverse().map(function (p) { return p.join(','); }).join('|');
      for (var i = 0; i < placed.length; i++) {
        var p = placed[i]; if (p.found) continue;
        var k = p.cells.map(function (q) { return q.join(','); }).join('|');
        if (k === key || k === rev) {
          p.found = true; p.li.classList.add('found');
          var col = colours[placed.indexOf(p) % colours.length];
          p.cells.forEach(function (q) { var e = cellsEl[q[0] * cfg.n + q[1]]; e.classList.add('got'); e.style.background = col; });
          note(box, '\u2b50 ' + p.word + '!');
          if (placed.every(function (x) { return x.found; })) { award('seek', level); celebrate(box, 'You found all ' + placed.length + ' words!', start); }
          return true;
        }
      }
      return false;
    }
    var from = null, pending = null, moved = false;
    board.addEventListener('pointerdown', function (e) {
      var c = cellAt(e.clientX, e.clientY); if (!c) return;
      e.preventDefault(); board.setPointerCapture && board.setPointerCapture(e.pointerId);
      from = rc(c); moved = false; paint([from], 'sel', true);
    });
    board.addEventListener('pointermove', function (e) {
      if (!from) return; var c = cellAt(e.clientX, e.clientY); if (!c) return;
      var to = rc(c); if (to[0] !== from[0] || to[1] !== from[1]) moved = true;
      paint(line(from, to), 'sel', true);
    });
    board.addEventListener('pointerup', function (e) {
      if (!from) return; var c = cellAt(e.clientX, e.clientY), to = c ? rc(c) : from;
      if (!moved && (to[0] === from[0] && to[1] === from[1])) {
        if (pending && (pending[0] !== to[0] || pending[1] !== to[1])) { var l = line(pending, to); if (!check(l)) note(box, 'Not a word yet. Try again!', 'try'); pending = null; paint(null, 'sel'); paint(null, 'first'); }
        else { pending = to; paint([to], 'first', true); paint(null, 'sel'); }
      } else { if (!check(line(from, to))) note(box, 'Not a word yet. Try again!', 'try'); pending = null; paint(null, 'first'); paint(null, 'sel'); }
      from = null;
    });
    function hint() {
      var p = placed.filter(function (x) { return !x.found; })[0]; if (!p) return;
      var e = cellsEl[p.cells[0][0] * cfg.n + p.cells[0][1]]; e.classList.add('hint'); setTimeout(function () { e.classList.remove('hint'); }, 1600);
      note(box, 'Look for ' + p.word + '. It starts at the flashing letter.');
    }
  }

  /* =================================================================
     3. SPOT THE DIFFERENCE (holy icons are never altered)
     ================================================================= */
  async function spotDiff(box, level, alive) {
    var cfg = { easy: { K: 5, rf: 0.07, hints: 3 }, medium: { K: 7, rf: 0.056, hints: 2 }, hard: { K: 9, rf: 0.046, hints: 1 } }[level];
    note(box, 'Preparing the pictures\u2026');
    /* Real photos, paintings and drawings (not the simple menu pictures); holy icons are never altered. */
    var pool = nextImages(function (x) { return !x.sacred && x.src.indexOf('/kids-extras/cards/') < 0; });
    if (!pool.length) pool = nextImages(function (x) { return !x.sacred; });
    var img = null, item = null, built = null;
    for (var i = 0; i < pool.length && !built; i++) {
      try { img = await loadImage(pool[i].src); } catch (e) { continue; }
      if (!alive()) return;
      item = pool[i]; built = build(img);
    }
    if (!built) { note(box, 'No picture has enough detail for this level. Try an easier level or another game.', 'try'); return; }
    rememberImage(item.src);
    var A = built.A, B = built.B, W = built.W, H = built.H, spots = built.spots, side = built.side;
    function build(img) {
    var boxW = box.clientWidth || 800, side = boxW >= 700, W = Math.min(side ? Math.floor((boxW - 20) / 2) : boxW, side ? 540 : 640);
    var H = Math.round(W * img.naturalHeight / img.naturalWidth); if (H > 460) { H = 460; W = Math.round(H * img.naturalWidth / img.naturalHeight); }
    var A = el('canvas', { width: W, height: H }), B = el('canvas', { width: W, height: H });
    var ga = A.getContext('2d', { willReadFrequently: true }), gb = B.getContext('2d', { willReadFrequently: true });
    ga.fillStyle = '#fff'; ga.fillRect(0, 0, W, H); ga.drawImage(img, 0, 0, W, H);
    var base; try { base = ga.getImageData(0, 0, W, H); } catch (e) { note(box, 'This picture cannot be used. Press New game.', 'try'); return; }
    gb.putImageData(base, 0, 0);
    var D = base.data, R = Math.max(10, Math.round(Math.min(W, H) * cfg.rf));
    function stats(cx, cy, r) { var n = 0, s = 0, s2 = 0, sat = 0; for (var y = cy - r; y <= cy + r; y += 2) for (var x = cx - r; x <= cx + r; x += 2) { if (x < 0 || y < 0 || x >= W || y >= H) continue; var i = (y * W + x) * 4, l = (D[i] * 3 + D[i + 1] * 6 + D[i + 2]) / 10, mx = Math.max(D[i], D[i + 1], D[i + 2]), mn = Math.min(D[i], D[i + 1], D[i + 2]); n++; s += l; s2 += l * l; sat += mx ? (mx - mn) / mx : 0; } var mean = s / n; return { v: Math.sqrt(Math.max(0, s2 / n - mean * mean)), sat: sat / n, mean: mean }; }
    function patch(g, x, y) { return g.getImageData(x - R, y - R, R * 2, R * 2); }
    function meanDiff(a, b) { var t = 0; for (var z = 0; z < a.length; z += 4) t += Math.abs(a[z] - b[z]) + Math.abs(a[z + 1] - b[z + 1]) + Math.abs(a[z + 2] - b[z + 2]); return t / (a.length / 4); }
    /* Edit a round area with a soft 1-2px edge. */
    function region(s, fn) { var im = gb.getImageData(s.x - R, s.y - R, R * 2, R * 2), d = im.data, n = R * 2; for (var y = 0; y < n; y++) for (var x = 0; x < n; x++) { var k = 1 - Math.hypot(x - R + 0.5, y - R + 0.5) / R; if (k <= 0) continue; fn(d, (y * n + x) * 4, Math.min(1, k * 4), x, y, n); } gb.putImageData(im, s.x - R, s.y - R); }
    function mix(d, i, rgb, a) { d[i] += (rgb[0] - d[i]) * a; d[i + 1] += (rgb[1] - d[i + 1]) * a; d[i + 2] += (rgb[2] - d[i + 2]) * a; }
    function ink(d, i) { var mx = Math.max(d[i], d[i + 1], d[i + 2]), mn = Math.min(d[i], d[i + 1], d[i + 2]), sat = mx ? (mx - mn) / mx : 0, lum = (d[i] * 3 + d[i + 1] * 6 + d[i + 2]) / 10; return Math.max(Math.min(1, Math.max(0, sat - 0.15) * 3), Math.min(1, Math.max(0, 225 - lum) / 70)); }
    function hueRotate(rgb, deg) { var c = Math.cos(deg * Math.PI / 180), s2 = Math.sin(deg * Math.PI / 180), r = rgb[0], g = rgb[1], b = rgb[2];
      return [r * (0.213 + c * 0.787 - s2 * 0.213) + g * (0.715 - c * 0.715 - s2 * 0.715) + b * (0.072 - c * 0.072 + s2 * 0.928),
              r * (0.213 - c * 0.213 + s2 * 0.143) + g * (0.715 + c * 0.285 + s2 * 0.140) + b * (0.072 - c * 0.072 - s2 * 0.283),
              r * (0.213 - c * 0.213 - s2 * 0.787) + g * (0.715 - c * 0.715 + s2 * 0.715) + b * (0.072 + c * 0.928 + s2 * 0.072)].map(function (v) { return Math.max(0, Math.min(255, v)); }); }
    function source(ox, oy) { return ga.getImageData(ox - R, oy - R, R * 2, R * 2).data; }
    /* Share of pixels on a detail edge: high for textured areas, low for a single smooth outline. */
    function texture(cx, cy) { var n = 0, e = 0; for (var y = cy - R + 1; y < cy + R - 1; y += 1) for (var x = cx - R + 1; x < cx + R - 1; x += 1) { if ((x - cx) * (x - cx) + (y - cy) * (y - cy) > R * R) continue; var i = (y * W + x) * 4, l = D[i] + D[i + 1] + D[i + 2], gx = Math.abs(l - (D[i + 4] + D[i + 5] + D[i + 6])), gy = Math.abs(l - (D[i + W * 4] + D[i + W * 4 + 1] + D[i + W * 4 + 2])); n++; if (gx + gy > 70) e++; } return n ? e / n : 0; }
    /* A natural same-coloured shape around (cx,cy), e.g. a sleeve, a stone, a window. */
    function segment(cx, cy) {
      var lim = R * 2.4, i0 = (cy * W + cx) * 4, c = [D[i0], D[i0 + 1], D[i0 + 2]], seen = new Uint8Array(W * H), q = [cy * W + cx], out = [], atLimit = 0; seen[q[0]] = 1;
      while (q.length && out.length < 12000) { var p = q.pop(), x = p % W, y = (p / W) | 0; out.push(p);
        [[1, 0], [-1, 0], [0, 1], [0, -1]].forEach(function (o) { var X = x + o[0], Y = y + o[1]; if (X < 0 || Y < 0 || X >= W || Y >= H) return; var j = Y * W + X; if (seen[j]) return; seen[j] = 1; var k = j * 4; if (Math.abs(D[k] - c[0]) + Math.abs(D[k + 1] - c[1]) + Math.abs(D[k + 2] - c[2]) > 60) return; if (Math.hypot(X - cx, Y - cy) > lim) { atLimit++; return; } q.push(j); }); }
      return { px: out, open: atLimit > out.length * 0.08 || atLimit > 60, lum: (c[0] * 3 + c[1] * 6 + c[2]) / 10, sat: Math.max(c[0], c[1], c[2]) ? (Math.max(c[0], c[1], c[2]) - Math.min(c[0], c[1], c[2])) / Math.max(c[0], c[1], c[2]) : 0 };
    }
    function paintSegment(sg, fn) { var im = gb.getImageData(0, 0, W, H), d = im.data; sg.px.forEach(function (p) { var k = p * 4, v = fn([d[k], d[k + 1], d[k + 2]]); d[k] = v[0]; d[k + 1] = v[1]; d[k + 2] = v[2]; }); gb.putImageData(im, 0, 0); }
    function inside(x, y) { return x >= R + 1 && y >= R + 1 && x < W - R - 1 && y < H - R - 1; }
    var EDITS = {
      colour: function (s) { var sg = segment(s.x, s.y); if (sg.open || sg.px.length < R * R * 0.5 || sg.sat < 0.2) return false; var deg = pick([-1, 1]) * rnd(80, 150); paintSegment(sg, function (c) { return hueRotate(c, deg); }); s.seg = sg; return true; },
      light: function (s) { var sg = segment(s.x, s.y); if (sg.open || sg.px.length < R * R * 0.5 || sg.lum > 235 || sg.lum < 25) return false; var f = sg.lum > 120 ? rnd(0.5, 0.65) : rnd(1.5, 1.9); paintSegment(sg, function (c) { return c.map(function (v) { return Math.min(255, v * f); }); }); s.seg = sg; return true; },
      mirror: function (s) { if (s.tx < 0.12) return false; var src = source(s.x, s.y); region(s, function (d, i, a, x, y, n) { var j = (y * n + (n - 1 - x)) * 4; mix(d, i, [src[j], src[j + 1], src[j + 2]], a); }); return true; },
      nudge: function (s) { if (s.tx < 0.12) return false; var ang = rnd(0, 6.283), dist = R * rnd(0.35, 0.5), ox = Math.round(s.x + Math.cos(ang) * dist), oy = Math.round(s.y + Math.sin(ang) * dist); if (!inside(ox, oy)) return false; var src = source(ox, oy); region(s, function (d, i, a, x, y, n) { var j = (y * n + x) * 4; mix(d, i, [src[j], src[j + 1], src[j + 2]], a); }); return true; },
      remove: function (s) { if (s.tx < 0.1) return false; /* fill with the most similar-looking neighbouring area, so the detail disappears */
        var best = null, bs = 1e9;
        [[2.2, 0], [-2.2, 0], [0, 2.2], [0, -2.2], [1.6, 1.6], [-1.6, 1.6], [1.6, -1.6], [-1.6, -1.6]].forEach(function (o) { var ox = Math.round(s.x + o[0] * R), oy = Math.round(s.y + o[1] * R); if (!inside(ox, oy)) return; var st = stats(ox, oy, R); if (st.v < bs && Math.abs(st.mean - s.st.mean) < 90) { bs = st.v; best = [ox, oy]; } });
        if (!best || bs > s.st.v * 0.8) return false; var src = source(best[0], best[1]); region(s, function (d, i, a, x, y, n) { var j = (y * n + x) * 4; mix(d, i, [src[j], src[j + 1], src[j + 2]], a); }); return true; },
      clone: function (s) { if (s.tx < 0.12) return false; for (var t = 0; t < 40; t++) { var ox = ri(R + 1, W - R - 2), oy = ri(R + 1, H - R - 2); if (Math.hypot(ox - s.x, oy - s.y) < R * 3) continue; if (stats(ox, oy, R).v < 18) continue; var src = source(ox, oy); region(s, function (d, i, a, x, y, n) { var j = (y * n + x) * 4; mix(d, i, [src[j], src[j + 1], src[j + 2]], a); }); return true; } return false; }
    };
    /* Detailed places first, spread out, not on the very edge. */
    var cands = [];
    for (var c0 = 0; c0 < 220; c0++) { var px = ri(R + 2, W - R - 3), py = ri(R + 2, H - R - 3); cands.push({ x: px, y: py, st: stats(px, py, R) }); }
    cands.sort(function (a, b) { return b.st.v - a.st.v; });
    /* Pictures that are mostly flat colour (e.g. silhouettes) can't hide differences fairly. */
    var detailed = 0; for (var cc = 0; cc < cands.length; cc += 3) if (texture(cands[cc].x, cands[cc].y) >= 0.12) detailed++;
    if (detailed / Math.ceil(cands.length / 3) < 0.3) return null;
    var spots = [], order = shuffle(['nudge', 'remove', 'mirror', 'colour', 'clone', 'light', 'nudge', 'remove', 'mirror', 'colour']), oi = 0;
    for (var ci = 0; ci < cands.length && spots.length < cfg.K; ci++) {
      var c = cands[ci];
      if (c.st.v < 9 || spots.some(function (s) { return Math.hypot(s.x - c.x, s.y - c.y) < R * 2.8; })) continue;
      var s = { x: c.x, y: c.y, r: R, st: c.st, tx: texture(c.x, c.y), found: false }, snapshot = gb.getImageData(0, 0, W, H), ok = false;
      for (var tries = 0; tries < 6 && !ok; tries++) {
        var kind = order[oi++ % order.length];
        if (!EDITS[kind](s)) continue;
        var diff = meanDiff(patch(gb, s.x, s.y).data, patch(ga, s.x, s.y).data);
        if (diff >= (s.seg ? 10 : 16)) ok = true; else { gb.putImageData(snapshot, 0, 0); s.seg = null; } /* too faint: undo and try another kind */
      }
      if (ok) {
        if (s.seg) { var sx = 0, sy = 0; s.seg.px.forEach(function (p) { sx += p % W; sy += (p / W) | 0; }); s.x = Math.round(sx / s.seg.px.length); s.y = Math.round(sy / s.seg.px.length); s.seg = null; }
        spots.push(s);
      }
    }
    if (spots.length < cfg.K - 1) return null; /* not enough natural places: use another picture */
    return { A: A, B: B, W: W, H: H, spots: spots, side: side };
    }
    var K = spots.length, found = 0, misses = 0, hintsLeft = cfg.hints, t0 = Date.now(), timer = null;
    var wrap = el('div', { class: 'kg-diff' + (side ? ' side' : '') });
    [['Picture 1', A], ['Picture 2', B]].forEach(function (p) {
      var frame = el('div', { class: 'kg-diff__frame', style: 'width:' + W + 'px;height:' + H + 'px' }, [p[1]]);
      p[1].style.cssText = 'width:' + W + 'px;height:' + H + 'px';
      frame.addEventListener('pointerdown', function (e) { tap(e, frame); });
      wrap.appendChild(el('figure', { class: 'kg-diff__fig' }, [frame, el('figcaption', { text: p[0] })]));
    });
    box.innerHTML = '';
    var counter = el('p', { class: 'kg-theme' });
    var hintBtn = el('button', { class: 'kt-btn kt-btn--ghost', type: 'button', onclick: hint });
    function clock() { var sec = Math.floor((Date.now() - t0) / 1000); return Math.floor(sec / 60) + ':' + ('0' + sec % 60).slice(-2); }
    function show() { counter.textContent = 'Found ' + found + ' of ' + K + '  \u00b7  \u23f1 ' + clock() + '  \u00b7  Misses: ' + misses; hintBtn.textContent = '\ud83d\udca1 Hint (' + hintsLeft + ' left)'; hintBtn.disabled = !hintsLeft; }
    show(); timer = setInterval(function () { if (!document.body.contains(counter)) return clearInterval(timer); show(); }, 1000);
    box.appendChild(counter);
    box.appendChild(el('p', { class: 'kt-note', text: 'Look closely: things may be moved, missing, mirrored, copied, or a different colour or brightness.' }));
    box.appendChild(wrap);
    box.appendChild(el('div', { class: 'kt-row' }, [hintBtn]));
    function ring(frame, s, cls) { var r = el('span', { class: cls, style: 'left:' + (s.x - s.r * 1.2) + 'px;top:' + (s.y - s.r * 1.2) + 'px;width:' + s.r * 2.4 + 'px;height:' + s.r * 2.4 + 'px' }); frame.appendChild(r); return r; }
    function hint() {
      if (!hintsLeft) return; var s = spots.filter(function (x) { return !x.found; })[0]; if (!s) return;
      hintsLeft--; show();
      wrap.querySelectorAll('.kg-diff__frame').forEach(function (f) { var h = ring(f, s, 'kg-ring kg-ring--hint'); setTimeout(function () { h.remove(); }, 1500); });
    }
    function tap(e, frame) {
      if (found === K) return;
      var r = frame.getBoundingClientRect(), x = (e.clientX - r.left) * W / r.width, y = (e.clientY - r.top) * H / r.height;
      var s = spots.filter(function (q) { return !q.found && Math.hypot(q.x - x, q.y - y) < q.r * 1.25; })[0];
      if (s) {
        s.found = true; found++;
        wrap.querySelectorAll('.kg-diff__frame').forEach(function (f) { ring(f, s, 'kg-ring'); });
        show();
        if (found === K) { clearInterval(timer); award('diff', level); celebrate(box, 'You spotted all ' + K + ' differences in ' + clock() + (misses ? ' with ' + misses + ' miss' + (misses === 1 ? '' : 'es') : ' without a single miss') + '!', start); }
      } else {
        misses++; show();
        var m = el('span', { class: 'kg-miss', text: '\u2715', style: 'left:' + (x - 10) + 'px;top:' + (y - 12) + 'px' }); frame.appendChild(m); setTimeout(function () { m.remove(); }, 700);
      }
    }
  }

  /* =================================================================
     4. PICTURE PUZZLE (tap two tiles to swap them, or drag)
     ================================================================= */
  async function picturePuzzle(box, level, alive) {
    var n = { easy: 3, medium: 4, hard: 5 }[level];
    var list = nextImages(), img = null, item = null;
    for (var i = 0; i < list.length && !img; i++) { try { img = await loadImage(list[i].src); item = list[i]; } catch (e) { img = null; } }
    if (!img || !alive()) return;
    rememberImage(item.src);
    var aspect = img.naturalWidth / img.naturalHeight, W = Math.min(box.clientWidth || 520, 520), H = Math.round(W / aspect);
    if (H > 480) { H = 480; W = Math.round(H * aspect); }
    var order = shuffle(Array.from({ length: n * n }, function (_, k) { return k; }));
    while (order.filter(function (v, k) { return v === k; }).length > Math.floor(n * n / 3)) order = shuffle(order);
    var boardEl = el('div', { class: 'kg-puzzle', style: 'width:' + W + 'px;height:' + H + 'px;--n:' + n });
    var tiles = [], sel = null, moves = 0, peek = null;
    function drawTiles() {
      boardEl.innerHTML = ''; tiles = [];
      order.forEach(function (piece, pos) {
        var t = el('button', { class: 'kg-tile' + (piece === pos && level === 'easy' ? ' ok' : '') + (sel === pos ? ' sel' : ''), type: 'button', 'data-pos': pos, 'aria-label': 'Tile ' + (pos + 1),
          style: 'background-image:url("' + item.src.replace(/"/g, '%22') + '");background-size:' + n * 100 + '% ' + n * 100 + '%;background-position:' + (n > 1 ? (piece % n) * 100 / (n - 1) : 0) + '% ' + (n > 1 ? Math.floor(piece / n) * 100 / (n - 1) : 0) + '%' });
        tiles.push(t); boardEl.appendChild(t);
      });
    }
    function swap(a, b) {
      var t = order[a]; order[a] = order[b]; order[b] = t; moves++; sel = null; drawTiles();
      counter.textContent = 'Moves: ' + moves;
      if (order.every(function (v, k) { return v === k; })) { boardEl.classList.add('solved'); award('puzzle', level); celebrate(box, 'Solved in ' + moves + ' moves! This picture is from the ' + item.page + ' page.', start); }
    }
    var downPos = null;
    boardEl.addEventListener('pointerdown', function (e) { var t = e.target.closest('.kg-tile'); if (!t || boardEl.classList.contains('solved')) return; downPos = +t.getAttribute('data-pos'); });
    boardEl.addEventListener('pointerup', function (e) {
      if (downPos === null) return; var t = document.elementFromPoint(e.clientX, e.clientY); t = t && t.closest ? t.closest('.kg-tile') : null;
      var up = t ? +t.getAttribute('data-pos') : downPos;
      if (up !== downPos) swap(downPos, up);
      else if (sel === null) { sel = up; drawTiles(); }
      else if (sel === up) { sel = null; drawTiles(); }
      else swap(sel, up);
      downPos = null;
    });
    var counter = el('p', { class: 'kg-theme', text: 'Moves: 0' });
    box.innerHTML = '';
    box.appendChild(el('p', { class: 'kt-note', text: 'Tap two pieces to swap them (or drag one onto another) until the picture is whole.' }));
    box.appendChild(counter);
    box.appendChild(el('div', { class: 'kg-puzzle-wrap' }, [boardEl]));
    box.appendChild(el('div', { class: 'kt-row' }, [el('button', { class: 'kt-btn kt-btn--ghost', type: 'button', text: '\ud83d\udc40 Peek at the picture', onclick: function () {
      if (peek) return; peek = el('img', { class: 'kg-peek', src: item.src, alt: '' }); boardEl.appendChild(peek); setTimeout(function () { peek.remove(); peek = null; }, 2000);
    } })]));
    drawTiles();
  }


  /* ---------- built-in games ---------- */
  REG.push({ id: 'seek', cat: 'think', icon: '\ud83d\udd24', name: 'Word Seek', blurb: 'Find hidden Bible words in the grid', daily: true, run: function (box, level) { return wordSeek(box, level); } });
  REG.push({ id: 'diff', cat: 'think', icon: '\ud83d\udd0d', name: 'Spot the Difference', blurb: 'Find what has changed between two pictures', daily: true, run: spotDiff });
  REG.push({ id: 'puzzle', cat: 'think', icon: '\ud83e\udde9', name: 'Picture Puzzle', blurb: 'Put the picture back together', daily: true, run: picturePuzzle });
  /* 7.9.2: Who Am I? is one of the Bible Games: its riddles open here, inside the games */
  if (document.querySelector('[data-kjt-whoami]')) REG.push({ id: 'whoami', cat: 'think', icon: '\u2753', name: 'Who Am I?', blurb: 'Read the clues and guess the Bible person', noLevels: true, run: function (box) {
    var app = document.querySelector('[data-kjt-whoami]'); if (!app) return;
    var mark = document.createComment('who-am-i'); app.parentNode.insertBefore(mark, app); box.appendChild(app);
    onLeave(function () { if (mark.parentNode) { mark.parentNode.insertBefore(app, mark); mark.remove(); } });
  } });

  /* 7.15.2: an address ending in #play-<game> (from the Site Map) opens that game */
  var asked = '';
  function fromHash() {
    var m = /^#play-([a-z0-9]+)$/.exec(location.hash || ''); if (!m || m[1] === asked || !find(m[1])) return;
    asked = m[1]; open(m[1]);
    var r = rootOf(find(m[1])); if (r && r.scrollIntoView) setTimeout(function () { r.scrollIntoView({ block: 'start' }); }, 60);
  }
  function boot() {
    /* 7.20.0: a friend's game link opened by the Bible Corner app: show it inside the app, not as a web page */
    try { var jm = /[?&]kg_join=([A-Za-z0-9]{6})/.exec(location.search), gm = /^#play-([a-z]+)$/.exec(location.hash); if (jm && gm && window.top === window && /^android-app:\/\/today\.knowingjesus\.biblecorner/.test(document.referrer)) { location.replace(location.origin + '/read/?kjt_app=1&kg_join=' + jm[1] + '&kg_game=' + gm[1]); return; } } catch (e) {}
    if (!root) return;
    showMenu();
    fromHash(); window.addEventListener('hashchange', function () { asked = ''; fromHash(); });
    /* Site Core 7.0.0: the other game files arrive a moment later; show them in the menu when they do. */
    window.addEventListener('kjt-games-parts', function () { if (!state.game) showMenu(); fromHash(); });
    /* In the activity hub the games are prepared while hidden; redraw the current game the first time it is shown at a different size. */
    var lastW = 0;
    window.addEventListener('kjt-activity-shown', function (e) {
      if (e.detail !== 'games' && e.detail !== 'early') return;
      if (state.game && stage && stage.clientWidth && Math.abs(stage.clientWidth - lastW) > 40) start();
      lastW = stage ? stage.clientWidth : 0;
    });
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', boot); else setTimeout(boot, 0);
})();
