/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Local Bible - My Reading Journey (3.8.0)
   Helps readers read the whole Bible in the spirit of the Orthodox Church:
   "Mark as read" under every chapter, progress for every book (grouped the
   Orthodox way, with the Anagignoskomena), reading plans from the Church's
   life, the Orthodox Paschal season, milestones with verses, the prayer
   before the Gospel and a daily word from the Fathers.
   Guests: kept privately in this browser. Signed in: kept on the account and
   synced across devices (never public). */
(function () {
  'use strict';
  var R = window.KJTB_READING, root = document.querySelector('.kjtb');
  if (!R || !root || !document.getElementById('kjtb-reader')) return;

  /* ---------- books and groups ---------- */
  var GROUPS = [
    ['law', 'The Law \u00b7 Books of Moses', 'ot'], ['history', 'Historical Books', 'ot'], ['wisdom', 'Wisdom and Poetry', 'ot'], ['prophets', 'The Prophets', 'ot'],
    ['anag', 'Anagignoskomena \u00b7 \u201cworthy to be read\u201d', 'anag'], ['appendix', 'Appendix of the Slavonic Bible (not counted)', 'appendix'],
    ['gospels', 'The Holy Gospels', 'nt'], ['acts', 'The Acts of the Apostles', 'nt'], ['paul', 'The Epistles of St Paul', 'nt'], ['catholic', 'The Catholic Epistles', 'nt'], ['revelation', 'The Revelation of St John', 'nt']
  ];
  var TESTAMENT = {}; GROUPS.forEach(function (g) { TESTAMENT[g[0]] = g[2]; });
  var BOOKS = R.books.map(function (b) { return { code: b[0], name: b[1], ch: b[2], group: b[3] }; });
  /* 4.9.11: parts of chapters (e.g. the Church readings of the day, Luke 4:31-36) count too.
     parts: { "LUK.4": [[31, 36]] }; a chapter whose parts cover every verse is read. */
  var VC = R.verses || {};
  function vcount(k) { var m = /^(.+)\.(\d+)$/.exec(k); return m && VC[m[1]] ? +VC[m[1]][+m[2] - 1] || 0 : 0; }
  function union(list) {
    var a = (list || []).filter(function (x) { return Array.isArray(x) && +x[0] > 0 && +x[1] >= +x[0]; }).map(function (x) { return [+x[0], Math.min(+x[1], 999)]; }).sort(function (x, y) { return x[0] - y[0]; }), o = [];
    a.forEach(function (x) { var l = o[o.length - 1]; if (l && x[0] <= l[1] + 1) l[1] = Math.max(l[1], x[1]); else o.push([x[0], x[1]]); });
    return o.slice(0, 60);
  }
  function partShare(k) { var n = vcount(k), p = S.parts && S.parts[k]; if (!n || !p) return 0; var got = 0; p.forEach(function (x) { got += Math.max(0, Math.min(x[1], n) - x[0] + 1); }); return Math.min(1, got / n); }
  function promote(o, day) {
    Object.keys(o.parts || {}).forEach(function (k) {
      var n = vcount(k), p = o.parts[k]; if (!n) return;
      if (p.length === 1 && p[0][0] <= 1 && p[0][1] >= n) { if (!o.read[k]) o.read[k] = [day, day, 1]; delete o.parts[k]; }
      else if (o.read[k]) delete o.parts[k];
    });
    return o;
  }
  if (window.KJTB_UI_LANG && window.KJTB_UI_LANG !== 'en' && window.KJTB_UI_BOOKS) BOOKS.forEach(function (b) { b.name = window.KJTB_UI_BOOKS[b.code] || b.name; });
  var BY = {}; BOOKS.forEach(function (b) { BY[b.code] = b; });
  function chapters(codes) { var out = []; codes.forEach(function (c) { var b = BY[c]; if (b) for (var i = 1; i <= b.ch; i++) out.push(c + '.' + i); }); return out; }
  function groupCodes(groups) { return BOOKS.filter(function (b) { return groups.indexOf(b.group) >= 0; }).map(function (b) { return b.code; }); }

  /* ---------- state ---------- */
  var KEY = R.signedIn ? 'kjtb_reading_u' + R.userId : 'kjtb_reading_guest';
  function today() { var d = new Date(); return Math.floor((d.getTime() - d.getTimezoneOffset() * 60000) / 86400000); }
  function dateOf(day) { return new Date(day * 86400000 + new Date().getTimezoneOffset() * 60000); }
  function fmt(day) { return dateOf(day).toLocaleDateString(window.KJTB_UI && window.KJTB_UI_LANG !== 'en' ? window.KJTB_UI.locale : undefined, { day: 'numeric', month: 'short', year: 'numeric' }); }
  function blank() { return { v: 1, read: {}, days: {}, earned: {}, church: {}, parts: {}, plan: null, settings: { anag: true, auto: false, streaks: true, prayer: false, at: 0 } }; }
  function loadLocal(k) { try { var s = JSON.parse(localStorage.getItem(k)); return s && s.v ? s : null; } catch (e) { return null; } }
  function merge(a, b) {
    a = a || blank(); b = b || blank();
    var o = { v: 1, read: {}, days: {}, earned: {}, church: {}, parts: {} };
    [a, b].forEach(function (x) {
      Object.keys(x.parts || {}).forEach(function (k) { o.parts[k] = union((o.parts[k] || []).concat(x.parts[k] || [])); });
      Object.keys(x.church || {}).forEach(function (d) { var it = x.church[d] || {}; o.church[d] = o.church[d] || {}; Object.keys(it).forEach(function (k) { o.church[d][k] = it[k]; }); });
      Object.keys(x.read || {}).forEach(function (k) { var v = x.read[k], c = o.read[k]; o.read[k] = c ? [Math.min(c[0], v[0]), Math.max(c[1], v[1]), Math.max(c[2], v[2] || 1)] : [v[0], v[1], v[2] || 1]; });
      Object.keys(x.days || {}).forEach(function (d) { o.days[d] = Math.max(o.days[d] || 0, x.days[d]); });
      Object.keys(x.earned || {}).forEach(function (e) { o.earned[e] = o.earned[e] ? Math.min(o.earned[e], x.earned[e]) : x.earned[e]; });
    });
    ['plan', 'settings'].forEach(function (k) { var pa = a[k], pb = b[k]; o[k] = ((pb && pb.at) || 0) >= ((pa && pa.at) || 0) ? (pb !== undefined ? pb : pa) : pa; });
    o.settings = Object.assign(blank().settings, o.settings || {});
    Object.keys(o.parts).forEach(function (k) { if (o.read[k] || !o.parts[k].length) delete o.parts[k]; });
    return o;
  }
  /* Church readings marked before 4.9.11 count as parts of chapters too */
  function fromChurch(o) {
    var add = {};
    Object.keys(o.church || {}).forEach(function (d) { var it = o.church[d] || {}; Object.keys(it).forEach(function (k) {
      var m = /^([0-9A-Z]{2,4})\.(\d+)\.(\d+)-(\d+)\.(\d+)$/.exec(String(it[k])); if (!m) return;
      for (var c = +m[2]; c <= +m[4]; c++) { var key = m[1] + '.' + c; if (o.read[key]) continue; (add[key] = add[key] || []).push([c === +m[2] ? +m[3] : 1, c === +m[4] ? +m[5] : 999]); }
    }); });
    Object.keys(add).forEach(function (k) { o.parts[k] = union((o.parts[k] || []).concat(add[k])); });
    return o;
  }
  var S = promote(fromChurch(merge(loadLocal(KEY), null)), today());
  var pending = false, timer = null;
  /* 4.34.0: "not sent yet" is remembered on the device, so progress made offline is sent the next time
     the Bible opens with a connection, even if the app was closed in between. */
  var PKEY = KEY + '_unsent';
  try { pending = localStorage.getItem(PKEY) === '1'; } catch (e) {}
  function setPending(v) { pending = v; try { if (v) localStorage.setItem(PKEY, '1'); else localStorage.removeItem(PKEY); } catch (e) {} try { window.dispatchEvent(new CustomEvent('kjtb-sync-state', { detail: { journey: v ? 1 : 0 } })); } catch (e) {} }
  function persist() {
    try { localStorage.setItem(KEY, JSON.stringify(S)); } catch (e) {}
    if (!R.signedIn) return;
    setPending(true); clearTimeout(timer); timer = setTimeout(push, 1500);
  }
  function post(op, data) {
    var body = new URLSearchParams({ action: 'kjtb_reading', nonce: R.nonce, op: op }); if (data) body.append('data', JSON.stringify(data));
    return fetch(R.ajax, { method: 'POST', credentials: 'same-origin', headers: { 'Content-Type': 'application/x-www-form-urlencoded' }, body: body }).then(function (r) { return r.json(); });
  }
  function push() {
    if (!navigator.onLine) return;
    post('save', S).then(function (j) { if (j && j.success) { setPending(false); if (j.data && j.data.data) { S = promote(fromChurch(merge(S, j.data.data)), today()); try { localStorage.setItem(KEY, JSON.stringify(S)); } catch (e) {} } } }).catch(function () {});
  }
  window.addEventListener('online', function () { if (pending) push(); });
  /* 4.1.5: Backup & restore (in Sign in & backup) saves and restores the reading journey too.
     add() merges a backup in: nothing already read is ever lost. Returns true when something was added. */
  function clean(x) {
    if (!x || typeof x !== 'object') return null;
    var o = blank(), ok = false;
    Object.keys(x.read || {}).forEach(function (k) { var v = x.read[k]; if (/^[0-9A-Z]{2,4}\.\d{1,3}$/.test(k) && Array.isArray(v) && +v[0] > 0) { o.read[k] = [+v[0], +v[1] || +v[0], Math.max(1, +v[2] || 1)]; ok = true; } });
    Object.keys(x.days || {}).forEach(function (d) { if (+d > 0 && +x.days[d] > 0) { o.days[d] = +x.days[d]; ok = true; } });
    Object.keys(x.earned || {}).forEach(function (e) { if (/^[a-z0-9_-]{1,40}$/.test(e) && +x.earned[e] > 0) o.earned[e] = +x.earned[e]; });
    Object.keys(x.church || {}).forEach(function (d) { if (!/^\d{4}-\d{2}-\d{2}$/.test(d)) return; var it = x.church[d] || {}; Object.keys(it).forEach(function (k) { if (/^[0-9A-Z]{2,4}\.\d{1,3}\.\d{1,3}-\d{1,3}\.\d{1,3}$/.test(String(it[k])) && k.length <= 60) { (o.church[d] = o.church[d] || {})[k] = String(it[k]); ok = true; } }); });
    Object.keys(x.parts || {}).forEach(function (k) { if (/^[0-9A-Z]{2,4}\.\d{1,3}$/.test(k) && Array.isArray(x.parts[k])) { var u = union(x.parts[k]); if (u.length) { o.parts[k] = u; ok = true; } } });
    if (x.plan && typeof x.plan === 'object') o.plan = x.plan;
    if (x.settings && typeof x.settings === 'object') o.settings = Object.assign(blank().settings, x.settings);
    return ok ? o : null;
  }
  window.KJTB_JOURNEY = {
    sync: function () { if (R.signedIn && pending) push(); },
    /* 4.40.0: the player marks the chapter it has played (button, or heard to the end when "Mark chapters automatically" is on) */
    isRead: function () { var k = current(); return !!(k && S.read[k]); },
    markCurrent: function (how) { var k = current(); if (!k) return false; if (!S.read[k]) mark(k, how || 'button'); return true; },
    autoOn: function () { return !!(S.settings && S.settings.auto); },
    get: function () { return Object.keys(S.read || {}).length || Object.keys(S.days || {}).length ? JSON.parse(JSON.stringify(S)) : null; },
    church: function () { return JSON.parse(JSON.stringify(S.church || {})); },
    /* 4.139.0: continuous reading marks the chapters added under the reader */
    readOf: function (k) { return S.read[k] || null; },
    markKey: function (k, how) { if (k && !S.read[k]) mark(k, how || 'button'); },
    again: function (k) { if (k) mark(k, 'again'); },
    unmarkKey: function (k) { unmark(k); },
    label: function (k) { return label(k); },
    today: function () { return today(); },
    fmt: function (d) { return fmt(d); },
    open: function (k) { openChapter(k); },
    add: function (x) { var c = clean(x); if (!c) return false; S = promote(merge(S, c), today()); persist(); if (R.signedIn) push(); try { drawPanel(); drawBar(); checkMilestones(true); } catch (e) {} return true; }
  };
  /* 4.34.0: back in the app or the tab: send what waits, and bring in what you read on your other devices */
  var lastPull = Date.now();
  document.addEventListener('visibilitychange', function () {
    if (document.hidden) { if (pending) push(); return; }
    if (!R.signedIn || !navigator.onLine || Date.now() - lastPull < 20000) return; lastPull = Date.now();
    if (pending) { push(); return; }
    post('get').then(function (j) { if (!j || !j.success || !j.data || !j.data.data) return; S = promote(fromChurch(merge(S, j.data.data)), today()); try { localStorage.setItem(KEY, JSON.stringify(S)); } catch (e) {} try { drawPanel(); drawBar(); } catch (e) {} }).catch(function () {});
  });

  /* ---------- the Orthodox Paschal season ---------- */
  function pascha(y) { /* Julian computus, then Julian -> Gregorian (valid 1900-2099) */
    var a = y % 4, b = y % 7, c = y % 19, d = (19 * c + 15) % 30, e = (2 * a + 4 * b - d + 34) % 7, m = Math.floor((d + e + 114) / 31), day = ((d + e + 114) % 31) + 1;
    var dt = new Date(Date.UTC(y, m - 1, day)); dt.setUTCDate(dt.getUTCDate() + 13); return Math.floor(dt.getTime() / 86400000);
  }
  function season() {
    var t = today(), y = dateOf(t).getFullYear(), P = pascha(y);
    if (t >= P - 48 && t <= P - 9) return { id: 'lent', title: '\ud83d\udd4a\ufe0f Great Lent', text: 'A blessed Lent! During the Fast the Church reads Genesis, Isaiah and Proverbs on weekdays.', plan: 'lent' };
    if (t >= P - 8 && t < P) return { id: 'holyweek', title: '\u271d\ufe0f Holy Week', text: 'Walk with Christ to His Passion: read the last chapters of the Gospels.', plan: 'gospels40' };
    if (t >= P && t <= P + 39) return { id: 'pascha', title: '\u2600\ufe0f Christ is risen! Truly He is risen!', text: 'From Pascha to Pentecost the Church reads the Acts of the Apostles and the Gospel of St John.', plan: 'pascha' };
    if (t > P + 39 && t <= P + 49) return { id: 'pentecost', title: '\ud83d\udd25 Towards Pentecost', text: 'O Heavenly King, the Comforter, the Spirit of Truth, come and abide in us.', plan: 'pascha' };
    return null;
  }

  /* ---------- plans ---------- */
  var KATHISMATA = [[1, 8], [9, 17], [18, 24], [25, 32], [33, 37], [38, 46], [47, 55], [56, 64], [65, 70], [71, 77], [78, 85], [86, 91], [92, 101], [102, 105], [106, 109], [110, 118], [119, 119], [120, 134], [135, 143], [144, 150]]; /* the Church's 20 kathismata, in the Psalm numbering of these Bibles */
  function ot() { return groupCodes(['law', 'history', 'wisdom', 'prophets'].concat(S.settings.anag ? ['anag'] : [])); }
  var NT = groupCodes(['gospels', 'acts', 'paul', 'catholic', 'revelation']);
  var PLANS = [
    { id: 'psalter', icon: '\ud83d\udcdc', title: 'The Psalter in 20 Kathismata', days: 20, blurb: 'The whole Psalter as the Church divides it for prayer: one kathisma a day. Monks read it every week; begin with one kathisma a day.', portions: function () { return KATHISMATA.map(function (k) { var o = []; for (var i = k[0]; i <= k[1]; i++) o.push('PSA.' + i); return o; }); } },
    { id: 'pascha', icon: '\u2600\ufe0f', title: 'From Pascha to Pentecost: Acts and St John', days: 50, blurb: 'The Acts of the Apostles and the Gospel of St John, as read in church between Pascha and Pentecost. One chapter a day.', tracks: function () { return [chapters(['ACT']), chapters(['JHN'])]; }, sequential: true },
    { id: 'lent', icon: '\ud83d\udd4a\ufe0f', title: 'Great Lent: Genesis, Isaiah and Proverbs', days: 40, blurb: 'The Old Testament books read through the Lenten weekdays: Genesis and Proverbs at Vespers, Isaiah at the Sixth Hour.', tracks: function () { return [chapters(['GEN']), chapters(['ISA']), chapters(['PRO'])]; } },
    { id: 'gospels40', icon: '\u271d\ufe0f', title: 'The Four Holy Gospels in 40 days', days: 40, blurb: 'Matthew, Mark, Luke and John: about two chapters a day. Beautiful for a fasting season.', tracks: function () { return [chapters(['MAT', 'MRK', 'LUK', 'JHN'])]; } },
    { id: 'nt90', icon: '\ud83d\udcd6', title: 'The New Testament in 90 days', days: 90, blurb: 'The whole New Testament, about three chapters a day.', tracks: function () { return [chapters(NT)]; } },
    { id: 'year', icon: '\ud83d\udcda', title: 'The Holy Bible in a Year', days: 365, blurb: 'The Old Testament and the New Testament side by side each day' + '. Include the Anagignoskomena in Settings if you wish.', tracks: function () { return [chapters(ot()), chapters(NT)]; } }
  ];
  function planDef(id) { return PLANS.filter(function (p) { return p.id === id; })[0]; }
  function portions(p) {
    if (p.portions) return p.portions();
    var tr = p.tracks(), out = [];
    if (p.sequential) { var all = [].concat.apply([], tr), per = Math.ceil(all.length / p.days); for (var d = 0; d < p.days; d++) out.push(all.slice(d * per, (d + 1) * per)); return out; }
    for (var i = 0; i < p.days; i++) { var day = []; tr.forEach(function (t) { day = day.concat(t.slice(Math.floor(i * t.length / p.days), Math.floor((i + 1) * t.length / p.days))); }); out.push(day); }
    return out;
  }
  function planStatus() {
    if (!S.plan) return null; var p = planDef(S.plan.id); if (!p) return null;
    var parts = portions(p), day = Math.min(parts.length - 1, Math.max(0, today() - S.plan.start)), due = [].concat.apply([], parts.slice(0, day + 1)), all = [].concat.apply([], parts);
    var behind = due.filter(function (k) { return !S.read[k]; }).length, done = all.filter(function (k) { return S.read[k]; }).length;
    return { p: p, parts: parts, day: day, today: parts[day], behind: Math.max(0, behind - parts[day].filter(function (k) { return !S.read[k]; }).length), done: done, total: all.length, complete: done === all.length };
  }

  /* ---------- statistics and milestones ---------- */
  function counted(b) { return b.group !== 'appendix' && (b.group !== 'anag' || S.settings.anag); }
  function stats() {
    var st = { books: {}, part: {}, groups: {}, read: 0, total: 0, ot: [0, 0], nt: [0, 0], chapters: Object.keys(S.read).length };
    BOOKS.forEach(function (b) {
      var n = 0, part = 0, pn = 0; for (var i = 1; i <= b.ch; i++) { if (S.read[b.code + '.' + i]) n++; else { var sh = partShare(b.code + '.' + i); if (sh > 0) { part += sh; pn++; } } }
      st.books[b.code] = n; st.part[b.code] = [part, pn];
      var g = st.groups[b.group] = st.groups[b.group] || [0, 0]; g[0] += n; g[1] += b.ch;
      if (!counted(b)) return;
      st.read += n; st.total += b.ch;
      var t = TESTAMENT[b.group] === 'nt' ? st.nt : st.ot; t[0] += n; t[1] += b.ch;
    });
    var t = today(), run = 0, d = S.days[t] ? t : t - 1; while (S.days[d]) { run++; d--; }
    st.streak = run; st.daysRead = Object.keys(S.days).length;
    var best = 0, r = 0; Object.keys(S.days).map(Number).sort(function (x, y) { return x - y; }).forEach(function (x, i, a) { r = i && a[i - 1] === x - 1 ? r + 1 : 1; best = Math.max(best, r); });
    st.bestStreak = best;
    return st;
  }
  function full(st, g) { var x = st.groups[g]; return !!x && x[1] > 0 && x[0] >= x[1]; }
  var MILESTONES = [
    ['first', '\ud83d\udd6f\ufe0f', 'In the beginning', 'Read your first chapter', function (s) { return s.chapters >= 1; }, 'Thy word is a lamp unto my feet, and a light unto my path.', 'Psalm 119:105'],
    ['ch100', '\ud83d\udcdc', 'One hundred chapters', 'Read 100 chapters', function (s) { return s.chapters >= 100; }, 'But his delight is in the law of the LORD; and in his law doth he meditate day and night.', 'Psalm 1:2'],
    ['ch500', '\ud83c\udf6f', 'Sweeter than honey', 'Read 500 chapters', function (s) { return s.chapters >= 500; }, 'How sweet are thy words unto my taste! yea, sweeter than honey to my mouth!', 'Psalm 119:103'],
    ['ch1000', '\ud83d\udc8e', 'Hidden in the heart', 'Read 1,000 chapters', function (s) { return s.chapters >= 1000; }, 'Thy word have I hid in mine heart, that I might not sin against thee.', 'Psalm 119:11'],
    ['law', '\ud83e\udea8', 'The Books of Moses', 'Read the whole Law, Genesis to Deuteronomy', function (s) { return full(s, 'law'); }, 'The law of the LORD is perfect, converting the soul.', 'Psalm 19:7'],
    ['history', '\ud83c\udff0', 'The Historical Books', 'Read Joshua to Esther', function (s) { return full(s, 'history'); }, 'For whatsoever things were written aforetime were written for our learning.', 'Romans 15:4'],
    ['psalter', '\ud83c\udfb6', 'The Psalter', 'Read all 150 Psalms', function (s) { return s.books.PSA >= (BY.PSA ? BY.PSA.ch : 150); }, 'Let every thing that hath breath praise the LORD.', 'Psalm 150:6'],
    ['wisdom', '\ud83e\udd89', 'The Books of Wisdom', 'Read Job, Psalms, Proverbs, Ecclesiastes and the Song', function (s) { return full(s, 'wisdom'); }, 'The fear of the LORD is the beginning of wisdom.', 'Proverbs 9:10'],
    ['prophets', '\ud83d\udde3\ufe0f', 'The Holy Prophets', 'Read all the Prophets, Isaiah to Malachi', function (s) { return full(s, 'prophets'); }, 'Surely the Lord GOD will do nothing, but he revealeth his secret unto his servants the prophets.', 'Amos 3:7'],
    ['anag', '\ud83d\udcd7', 'Worthy to be read', 'Read the Anagignoskomena', function (s) { return full(s, 'anag'); }, 'For she is the brightness of the everlasting light, the unspotted mirror of the power of God, and the image of his goodness.', 'Wisdom 7:26'],
    ['ot', '\ud83c\udf33', 'The Old Testament', 'Read the whole Old Testament', function (s) { return s.ot[1] > 0 && s.ot[0] >= s.ot[1]; }, 'And beginning at Moses and all the prophets, he expounded unto them in all the scriptures the things concerning himself.', 'Luke 24:27'],
    ['gospels', '\u271d\ufe0f', 'The Four Holy Gospels', 'Read Matthew, Mark, Luke and John', function (s) { return full(s, 'gospels'); }, 'But these are written, that ye might believe that Jesus is the Christ, the Son of God.', 'John 20:31'],
    ['acts', '\ud83d\udd25', 'The Acts of the Apostles', 'Read the book of Acts', function (s) { return full(s, 'acts'); }, 'But ye shall receive power, after that the Holy Ghost is come upon you.', 'Acts 1:8'],
    ['paul', '\u2709\ufe0f', 'The Epistles of St Paul', 'Read Romans to Hebrews', function (s) { return full(s, 'paul'); }, 'I have fought a good fight, I have finished my course, I have kept the faith.', '2 Timothy 4:7'],
    ['catholic', '\ud83e\udd1d', 'The Catholic Epistles', 'Read James to Jude', function (s) { return full(s, 'catholic'); }, 'Beloved, let us love one another: for love is of God.', '1 John 4:7'],
    ['revelation', '\ud83d\udc51', 'The Revelation', 'Read the Revelation of St John', function (s) { return full(s, 'revelation'); }, 'Even so, come, Lord Jesus.', 'Revelation 22:20'],
    ['nt', '\ud83d\udcd6', 'The New Testament', 'Read the whole New Testament', function (s) { return s.nt[1] > 0 && s.nt[0] >= s.nt[1]; }, 'For the word of God is quick, and powerful, and sharper than any twoedged sword.', 'Hebrews 4:12'],
    ['bible', '\u2626', 'The whole Holy Bible', 'Read every chapter of the Bible. Glory to God for all things!', function (s) { return s.total > 0 && s.read >= s.total; }, 'The grass withereth, the flower fadeth: but the word of our God shall stand for ever.', 'Isaiah 40:8'],
    ['streak7', '\ud83c\udf05', 'New every morning', 'Read on 7 days in a row', function (s) { return s.bestStreak >= 7; }, 'His compassions fail not. They are new every morning.', 'Lamentations 3:22-23'],
    ['streak40', '\ud83c\udfd4\ufe0f', 'Forty days', 'Read on 40 days in a row, like the forty days of the Fast', function (s) { return s.bestStreak >= 40; }, 'Man shall not live by bread alone, but by every word that proceedeth out of the mouth of God.', 'Matthew 4:4'],
    ['plan', '\ud83c\udfc1', 'A plan completed', 'Finish a reading plan', function () { return !!S.earned.plan || (planStatus() || {}).complete; }, 'I press toward the mark for the prize of the high calling of God in Christ Jesus.', 'Philippians 3:14']
  ];
  var FATHERS = [
    ['This is the cause of all evils, the not knowing the Scriptures.', 'St John Chrysostom, Homily 9 on Colossians'],
    ['Ignorance of the Scriptures is ignorance of Christ.', 'St Jerome, Commentary on Isaiah'],
    ['Who is able to understand, Lord, even one of your words? We lose more of it than we grasp, like those who drink from a living spring.', 'St Ephrem the Syrian, Commentary on the Diatessaron'],
    ['A psalm is the calm of souls, the bringer of peace.', 'St Basil the Great, Homily on Psalm 1'],
    ['The soul should be nourished with the word of God; above all, with reading the New Testament and the Psalter.', 'St Seraphim of Sarov, Spiritual Instructions (paraphrased)'],
    ['If an earthly king wrote you a letter, would you not read it with joy? The King of Heaven has written to you.', 'after St Tikhon of Zadonsk']
  ];
  var PRAYER = 'Illumine our hearts, O Master who lovest mankind, with the pure light of Thy divine knowledge, and open the eyes of our mind to the understanding of Thy Gospel teachings. Implant in us also the fear of Thy blessed commandments, that trampling down all carnal desires, we may enter upon a spiritual manner of living, both thinking and doing all things that are well-pleasing unto Thee. For Thou art the illumination of our souls and bodies, O Christ our God, and unto Thee we ascribe glory, together with Thy Father, who is from everlasting, and Thine all-holy, good and life-creating Spirit, now and ever, and unto ages of ages. Amen.';
  function checkMilestones(quiet) {
    var st = stats(), got = [];
    MILESTONES.forEach(function (m) { if (!S.earned[m[0]] && m[4](st)) { S.earned[m[0]] = today(); got.push(m); } });
    if (got.length) { persist(); if (!quiet) got.forEach(function (m) { toast(m[1], m[2], '\u201c' + m[5] + '\u201d ' + m[6]); }); }
  }

  /* ---------- helpers ---------- */
  function el(tag, attrs, kids) {
    var n = document.createElement(tag);
    if (attrs) Object.keys(attrs).forEach(function (k) { var v = attrs[k]; if (v == null || v === false) return; if (k === 'text') n.textContent = v; else if (k === 'class') n.className = v; else if (k === 'style') n.style.cssText = v; else if (k.indexOf('on') === 0) n.addEventListener(k.slice(2), v); else n.setAttribute(k, v); });
    (kids || []).forEach(function (c) { if (c) n.appendChild(typeof c === 'string' ? document.createTextNode(c) : c); });
    return n;
  }
  function barW(a, b) { return b ? Math.floor(a / b * 100) : 0; }
  function pct(a, b) { if (!b) return 0; var v = Math.floor(a / b * 100); return v === 0 && a > 0 ? '<1' : v; }
  function label(k) { var p = k.split('.'), b = BY[p[0]]; return (b ? b.name : p[0]) + ' ' + p[1]; }
  function sel(id) { return document.getElementById(id); }
  function current() { var b = sel('kjtb-book'), c = sel('kjtb-chapter'); if (!b || !c || !b.value || !c.value) return null; return b.value + '.' + parseInt(c.value, 10); }
  function openChapter(k) {
    var p = k.split('.'), tr = (sel('kjtb-translation') || {}).value || 'eng-kjv';
    location.hash = '#/read/' + [tr, p[0], p[1], 1].map(encodeURIComponent).join('/');
    try { window.dispatchEvent(new HashChangeEvent('hashchange')); } catch (e) {}
    var r = sel('kjtb-reader'); if (r) setTimeout(function () { r.scrollIntoView({ behavior: 'smooth', block: 'start' }); }, 300);
  }
  function nextUnread(list) { list = list || chapters(BOOKS.filter(counted).map(function (b) { return b.code; })); for (var i = 0; i < list.length; i++) if (!S.read[list[i]]) return list[i]; return null; }
  var toastQ = [], toasting = false;
  function toast(icon, title, text) { toastQ.push([icon, title, text]); if (!toasting) nextToast(); }
  function nextToast() {
    var t = toastQ.shift(); if (!t) { toasting = false; return; } toasting = true;
    var n = el('div', { class: 'kr-toast', role: 'status' }, [el('span', { class: 'kr-toast__icon', text: t[0] }), el('span', {}, [el('strong', { text: t[1] }), el('small', { text: t[2] })])]);
    document.body.appendChild(n); setTimeout(function () { n.classList.add('in'); }, 20);
    setTimeout(function () { n.classList.remove('in'); setTimeout(function () { n.remove(); nextToast(); }, 450); }, 5200);
  }

  /* ---------- marking a chapter as read ---------- */
  function mark(k, how) {
    var t = today(), r = S.read[k];
    S.read[k] = r ? [r[0], t, (r[2] || 1) + 1] : [t, t, 1];
    S.days[t] = (S.days[t] || 0) + 1;
    persist(); drawBar(); checkMilestones(false); drawPanel();
    try { document.dispatchEvent(new Event('kjtb-journey')); } catch (e) {}
    var b = BY[k.split('.')[0]];
    lastNote = b && b.group === 'gospels' ? 'Glory to Thee, O Lord, glory to Thee!' : how === 'auto' ? 'Marked as read.' : 'Glory to God!';
    drawBar();
  }
  function unmark(k) {
    var r = S.read[k]; if (!r) return;
    if ((r[2] || 1) > 1) S.read[k] = [r[0], r[1], r[2] - 1]; else delete S.read[k];
    var t = today(); if (S.days[t]) { S.days[t]--; if (!S.days[t]) delete S.days[t]; }
    lastNote = ''; persist(); drawBar(); drawPanel();
    try { document.dispatchEvent(new Event('kjtb-journey')); } catch (e) {}
  }
  var bar = null, barTop = null, lastNote = '', shownAt = 0, shownKey = null, autoDone = false;
  /* 4.3.1: the same "Mark as read" control above the chapter too (bar at the end stays) */
  function drawBar() {
    var reader = sel('kjtb-reader'); if (!reader) return;
    if (!bar) { bar = el('div', { class: 'kr-bar', 'aria-live': 'polite' }); reader.parentNode.insertBefore(bar, reader.nextSibling); watchBar(); }
    if (!barTop) { barTop = el('div', { class: 'kr-bar kr-bar--top' }); reader.parentNode.insertBefore(barTop, reader); }
    fillBar(bar, false); fillBar(barTop, true);
  }
  function fillBar(b, top) {
    var k = current(); b.innerHTML = ''; b.hidden = !k; if (!k) return;
    var r = S.read[k];
    if (!r) b.appendChild(el('button', { class: 'kr-mark', type: 'button', onclick: function () { mark(k, 'button'); } }, [el('span', { text: '\u2713', 'aria-hidden': 'true' }), 'Mark ' + label(k) + ' as read']));
    else {
      b.appendChild(el('span', { class: 'kr-done' }, [el('span', { text: '\u2713', 'aria-hidden': 'true' }), ' ' + label(k) + ' read' + (r[2] > 1 ? ' ' + r[2] + ' times' : '') + ' \u00b7 ' + fmt(r[1])]));
      if (r[1] === today()) b.appendChild(el('button', { class: 'kr-link', type: 'button', text: 'Undo', onclick: function () { unmark(k); } }));
      else if (!top) b.appendChild(el('button', { class: 'kr-link', type: 'button', text: 'I read it again', onclick: function () { mark(k, 'again'); } }));
    }
    if (top) return;
    if (lastNote && r) b.appendChild(el('span', { class: 'kr-note', text: lastNote }));
    var ps = planStatus(), nx = ps ? nextUnread([].concat.apply([], ps.parts)) : null;
    if (r && nx && nx !== k) b.appendChild(el('button', { class: 'kr-next', type: 'button', text: 'Next in my plan: ' + label(nx) + ' \u2192', onclick: function () { openChapter(nx); } }));
  }
  /* Optional: mark automatically after reading to the end (at least 40 seconds on the chapter). */
  function watchBar() {
    if (!('IntersectionObserver' in window)) return;
    new IntersectionObserver(function (es) {
      es.forEach(function (e) {
        if (!e.isIntersecting || !S.settings.auto || autoDone) return;
        var k = current(); if (!k || S.read[k] || k !== shownKey) return;
        if (Date.now() - shownAt >= 40000) { autoDone = true; mark(k, 'auto'); }
        else setTimeout(function () { if (current() === k && !S.read[k] && S.settings.auto && !autoDone && bar && bar.getBoundingClientRect().top < window.innerHeight) { autoDone = true; mark(k, 'auto'); } }, 40000 - (Date.now() - shownAt));
      });
    }, { threshold: 0.6 }).observe(bar);
  }
  function onChapter() { var k = current(); if (k !== shownKey) { var bookChanged = !shownKey || !k || shownKey.split('.')[0] !== k.split('.')[0]; shownKey = k; shownAt = Date.now(); autoDone = false; lastNote = ''; if (bookChanged && panel && tab === 'books') drawPanel(); } drawBar(); }
  new MutationObserver(function () { onChapter(); }).observe(sel('kjtb-reader'), { childList: true });
  ['kjtb-book', 'kjtb-chapter'].forEach(function (id) { var s = sel(id); if (s) s.addEventListener('change', function () { setTimeout(onChapter, 50); }); });

  /* ---------- the panel ---------- */
  var panel = null, tab = 'today';
  function drawPanel() {
    if (!panel) {
      panel = el('details', { class: 'kr-panel', id: 'kjtb-journey' });
      panel.addEventListener('toggle', function () { var h = panel.querySelector('.kr-hint'); if (h) h.textContent = panel.open ? 'Tap to close' : 'Tap to open your plan, books and milestones'; });
      /* 3.8.1: the Reading Journey comes first, beside My Bible study, in the tools area above the reader. */
      var study = sel('kjtb-study'), tools = sel('kjtb-tools');
      if (study) study.parentNode.insertBefore(panel, study); else if (tools) tools.appendChild(panel); else root.insertBefore(panel, root.firstChild);
      var nav = root.querySelector('.kjtb-quick-nav'), link = root.querySelector('.kjtb-cards [href="#kjtb-journey"]') || (nav && nav.querySelector('[href="#kjtb-journey"]'));
      if (nav && !link) { link = el('a', { href: '#kjtb-journey', text: 'My reading journey' }); var sl = nav.querySelector('[href="#kjtb-study"]'); nav.insertBefore(link, sl || null); }
      if (link) link.addEventListener('click', function () { panel.open = true; });
      var sl2 = root.querySelector('.kjtb-cards [href="#kjtb-study"]') || (nav && nav.querySelector('[href="#kjtb-study"]')); if (sl2 && study) sl2.addEventListener('click', function () { study.open = true; });
    }
    var open = panel.open; panel.innerHTML = ''; panel.open = open;
    var st = stats(), sn = season();
    panel.appendChild(el('summary', { class: 'kr-summary' }, [el('span', { class: 'kr-cross', text: '\u2626', 'aria-hidden': 'true' }), el('span', { class: 'kr-sumtext' }, [el('strong', { text: 'My Reading Journey' }), el('span', { text: pct(st.read, st.total) + '% of the Holy Bible \u00b7 ' + st.read + ' of ' + st.total + ' chapters' + (S.settings.streaks && st.streak ? ' \u00b7 \ud83d\udd25 ' + st.streak + '-day streak' : '') }), el('em', { class: 'kr-hint', text: open ? 'Tap to close' : 'Tap to open your plan, books and milestones' })]), el('span', { class: 'kjtb-chevron', 'aria-hidden': 'true' })]));
    var body = el('div', { class: 'kr-body' });
    var tabs = el('div', { class: 'kr-tabs', role: 'tablist' });
    [['today', 'Today'], ['books', 'Books'], ['milestones', 'Milestones'], ['plans', 'Reading plans'], ['settings', 'Settings']].forEach(function (t) { tabs.appendChild(el('button', { class: 'kr-tab', type: 'button', role: 'tab', 'aria-selected': tab === t[0] ? 'true' : 'false', text: t[1], onclick: function () { tab = t[0]; drawPanel(); } })); });
    body.appendChild(tabs);
    var view = el('div', { class: 'kr-view' });
    ({ today: viewToday, books: viewBooks, milestones: viewMilestones, plans: viewPlans, settings: viewSettings })[tab](view, st, sn);
    body.appendChild(view); panel.appendChild(body);
  }
  /* 4.9.0: the Church readings of the day that were marked as read ("Today's readings") */
  function churchBox() {
    var ch = S.church || {}, dates = Object.keys(ch).filter(function (d) { return Object.keys(ch[d] || {}).length; }).sort();
    if (!dates.length) return null;
    var dn = function (d) { var p = d.split('-'); return Math.round(Date.UTC(+p[0], +p[1] - 1, +p[2]) / 86400000); };
    var tdy = (function () { var x = new Date(); return Math.round(Date.UTC(x.getFullYear(), x.getMonth(), x.getDate()) / 86400000); })();
    var set = {}; dates.forEach(function (d) { set[dn(d)] = 1; });
    var run = 0, k = set[tdy] ? tdy : tdy - 1; while (set[k]) { run++; k--; }
    var lab = function (v) { var m = /^([0-9A-Z]{2,4})\.(\d+)\.(\d+)-(\d+)\.(\d+)$/.exec(v); if (!m) return v; var b = BY[m[1]], n = b ? b.name : m[1];
      return n + ' ' + m[2] + (window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':')) + m[3] + (m[4] !== m[2] ? '\u2013' + m[4] + (window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':')) + m[5] : (m[5] !== m[3] ? '\u2013' + m[5] : '')); };
    var box = el('div', { class: 'kr-church' }, [el('p', { class: 'kr-church__title', text: '\u271D Church readings' }),
      el('div', { class: 'kr-stats kr-stats--small' }, [stat(dates.length, dates.length === 1 ? 'day kept' : 'days kept'), stat(run, run === 1 ? 'day in a row' : 'days in a row')])]);
    var ul = el('ul', { class: 'kr-church__list' });
    dates.slice(-7).reverse().forEach(function (d) {
      var it = ch[d], parts = Object.keys(it).map(function (key) { return (key.split('|')[0] || '') + ': ' + lab(it[key]); });
      var p = d.split('-'), when = new Date(+p[0], +p[1] - 1, +p[2]).toLocaleDateString(window.KJTB_UI && window.KJTB_UI_LANG !== 'en' ? window.KJTB_UI.locale : undefined, { weekday: 'short', day: 'numeric', month: 'short' });
      ul.appendChild(el('li', {}, [el('strong', { text: when }), el('span', { text: ' \u00b7 ' + parts.join(' \u00b7 ') + ' \u2713' })]));
    });
    box.appendChild(ul);
    return box;
  }
  function viewToday(v, st, sn) {
    if (sn) v.appendChild(el('div', { class: 'kr-season kr-season--' + sn.id }, [el('strong', { text: sn.title }), el('span', { text: sn.text }), (!S.plan || S.plan.id !== sn.plan) ? el('button', { class: 'kr-btn kr-btn--gold', type: 'button', text: 'Begin: ' + planDef(sn.plan).title, onclick: function () { startPlan(sn.plan); } }) : null]));
    v.appendChild(el('div', { class: 'kr-stats' }, [
      stat(pct(st.read, st.total) + '%', 'of the Holy Bible'), stat(pct(st.ot[0], st.ot[1]) + '%', 'Old Testament'), stat(pct(st.nt[0], st.nt[1]) + '%', 'New Testament'),
      S.settings.streaks ? stat(st.streak, st.streak === 1 ? 'day in a row' : 'days in a row') : stat(st.chapters, 'chapters read'), stat(st.daysRead, st.daysRead === 1 ? 'reading day' : 'reading days')
    ]));
    var cb = churchBox(); if (cb) v.appendChild(cb);
    if (window.KJTB_PILGRIM_LINK && window.KJTB_PILGRIM_LINK.child) v.appendChild(kidChart());
    var ps = planStatus();
    if (ps) {
      var box = el('div', { class: 'kr-plan' }, [el('p', { class: 'kr-plan__title', text: ps.p.icon + ' ' + ps.p.title + ' \u00b7 day ' + (ps.day + 1) + ' of ' + ps.p.days }),
        el('div', { class: 'kr-progress', role: 'progressbar', 'aria-valuenow': String(barW(ps.done, ps.total)), 'aria-valuemin': '0', 'aria-valuemax': '100' }, [el('span', { style: 'width:' + barW(ps.done, ps.total) + '%' })]),
        el('p', { class: 'kr-small', text: ps.complete ? 'Plan complete. Glory to God!' : "Today's reading:" })]);
      if (!ps.complete) { var chips = el('div', { class: 'kr-chips' }); ps.today.forEach(function (k) { chips.appendChild(el('button', { class: 'kr-chip' + (S.read[k] ? ' done' : ''), type: 'button', text: (S.read[k] ? '\u2713 ' : '') + label(k), onclick: function () { openChapter(k); } })); }); box.appendChild(chips); }
      if (ps.behind) box.appendChild(el('p', { class: 'kr-small', text: ps.behind + ' earlier chapter' + (ps.behind === 1 ? '' : 's') + ' still to read. No worries: take them at your own pace. God is patient with us.' }));
      var nx = nextUnread([].concat.apply([], ps.parts)); if (nx) box.appendChild(el('button', { class: 'kr-btn', type: 'button', text: 'Continue with ' + label(nx) + ' \u2192', onclick: function () { openChapter(nx); } }));
      v.appendChild(box);
    } else {
      var nu = nextUnread();
      v.appendChild(el('div', { class: 'kr-plan' }, [el('p', { class: 'kr-plan__title', text: 'Read the whole Bible, one chapter at a time' }), el('p', { class: 'kr-small', text: 'Choose a reading plan, or simply continue from where you are. Tap \u201cMark as read\u201d under each chapter.' }),
        el('div', { class: 'kr-row' }, [nu ? el('button', { class: 'kr-btn', type: 'button', text: 'Continue with ' + label(nu) + ' \u2192', onclick: function () { openChapter(nu); } }) : null, el('button', { class: 'kr-btn kr-btn--ghost', type: 'button', text: 'Choose a reading plan', onclick: function () { tab = 'plans'; drawPanel(); } })])]));
    }
    var pr = el('details', { class: 'kr-prayer' }); if (S.settings.prayer) pr.open = true;
    pr.appendChild(el('summary', { text: '\ud83d\udd6f\ufe0f Prayer before reading' })); pr.appendChild(el('p', { text: PRAYER })); pr.appendChild(el('p', { class: 'kr-small', text: 'From the Divine Liturgy, before the reading of the Holy Gospel.' }));
    v.appendChild(pr);
    var q = FATHERS[today() % FATHERS.length];
    v.appendChild(el('blockquote', { class: 'kr-father' }, [el('span', { text: '\u201c' + q[0] + '\u201d' }), el('cite', { text: q[1] })]));
    if (S.settings.streaks) v.appendChild(calendar());
  }
  /* 4.0.0: children's reading chart (signed in with a Pilgrim Key): chapters read each of the last 14 days */
  function kidChart() {
    var t = today(), max = 1, d; for (d = t - 13; d <= t; d++) max = Math.max(max, S.days[d] || 0);
    var bars = el('div', { class: 'kr-kidchart__bars', role: 'img', 'aria-label': 'Chapters read in the last 14 days' });
    for (d = t - 13; d <= t; d++) {
      var n = S.days[d] || 0, day = dateOf(d);
      bars.appendChild(el('div', { class: 'kr-kidchart__col' + (d === t ? ' today' : '') }, [
        el('span', { class: 'kr-kidchart__n', text: n ? String(n) : '' }),
        el('span', { class: 'kr-kidchart__bar' + (n ? ' on' : ''), style: 'height:' + Math.max(n ? 12 : 4, Math.round(n / max * 100)) + '%' }),
        el('small', { text: day.toLocaleDateString(window.KJTB_UI && window.KJTB_UI_LANG !== 'en' ? window.KJTB_UI.locale : undefined, { weekday: 'narrow' }) })]));
    }
    return el('div', { class: 'kr-kidchart' }, [el('p', { class: 'kr-kidchart__title', text: '\ud83d\udcca My reading chart' }), el('p', { class: 'kr-small', text: 'Chapters read in the last 14 days' }), bars, el('p', { class: 'kr-small', text: '\u2b50 Every chapter you read earns stars in Kids Corner.' })]);
  }
  function stat(n, l) { return el('div', { class: 'kr-stat' }, [el('strong', { text: String(n) }), el('span', { text: l })]); }
  function calendar() {
    var t = today(), start = t - 69 - ((dateOf(t).getDay() + 6) % 7) + 6, grid = el('div', { class: 'kr-cal', 'aria-label': 'Reading days in the last ten weeks' });
    for (var d = t - 69; d <= t; d++) grid.appendChild(el('span', { class: 'kr-cal__d' + (S.days[d] ? ' on' : '') + (d === t ? ' today' : ''), title: fmt(d) + (S.days[d] ? ': ' + S.days[d] + ' chapter' + (S.days[d] === 1 ? '' : 's') : '') }));
    return el('div', { class: 'kr-calwrap' }, [el('p', { class: 'kr-small', text: 'Your reading days, last ten weeks' }), grid]);
  }
  function viewBooks(v, st) {
    GROUPS.forEach(function (g) {
      var books = BOOKS.filter(function (b) { return b.group === g[0]; }); if (!books.length) return;
      if (g[0] === 'anag' && !S.settings.anag) { v.appendChild(el('p', { class: 'kr-small', text: 'The Anagignoskomena are hidden. Turn them on in Settings to count and track them.' })); return; }
      var x = st.groups[g[0]] || [0, 0];
      v.appendChild(el('h4', { class: 'kr-group', text: g[1] + ' \u00b7 ' + pct(x[0], x[1]) + '%' }));
      var grid = el('div', { class: 'kr-books' });
      var cur = (current() || '').split('.')[0];
      books.forEach(function (b) {
        var n = st.books[b.code], done = n >= b.ch, here = b.code === cur;
        grid.appendChild(el('button', { class: 'kr-book' + (done ? ' done' : '') + (here ? ' current' : ''), type: 'button', title: 'Open ' + b.name, 'aria-current': here ? 'true' : null, onclick: function () { var k = nextUnread(chapters([b.code])) || b.code + '.1'; openChapter(k); } }, [
          here ? el('span', { class: 'kr-book__now', text: '\ud83d\udcd6 Reading now' }) : null,
          el('span', { class: 'kr-book__name', text: (done ? '\u2713 ' : '') + b.name }), el('span', { class: 'kr-book__bar' }, [el('span', { style: 'width:' + barW(n, b.ch) + '%' }), (st.part[b.code] || [0])[0] ? el('span', { class: 'kr-book__part', style: 'width:' + Math.max(1, barW(st.part[b.code][0], b.ch)) + '%' }) : null]), el('small', { text: n + ' / ' + b.ch }), (st.part[b.code] || [0, 0])[1] ? el('small', { class: 'kr-book__parts' }, [el('b', { text: '+' + st.part[b.code][1] }), document.createTextNode(' ' + (st.part[b.code][1] === 1 ? 'chapter in part' : 'chapters in part'))]) : null]));
      });
      v.appendChild(grid);
    });
  }
  function viewMilestones(v) {
    var grid = el('div', { class: 'kr-miles' });
    MILESTONES.forEach(function (m) {
      if (m[0] === 'anag' && !S.settings.anag) return;
      var got = S.earned[m[0]];
      grid.appendChild(el('div', { class: 'kr-mile' + (got ? ' got' : '') }, [el('span', { class: 'kr-mile__icon', text: got ? m[1] : '\ud83d\udd12' }), el('strong', { text: m[2] }), el('small', { text: got ? 'Reached on ' + fmt(got) : m[3] }), got ? el('em', { text: '\u201c' + m[5] + '\u201d ' + m[6] }) : null]));
    });
    v.appendChild(grid);
  }
  function startPlan(id) {
    if (S.plan && S.plan.id !== id && !window.confirm('Begin this plan instead of your current one? Chapters you have read stay read.')) return;
    S.plan = { id: id, start: today(), at: Date.now() }; persist(); tab = 'today'; drawPanel(); drawBar();
  }
  function viewPlans(v) {
    v.appendChild(el('p', { class: 'kr-small', text: 'One plan at a time. Chapters you have already read count towards any plan.' }));
    PLANS.forEach(function (p) {
      var cur = S.plan && S.plan.id === p.id, all = [].concat.apply([], portions(p)), done = all.filter(function (k) { return S.read[k]; }).length;
      v.appendChild(el('div', { class: 'kr-plancard' + (cur ? ' current' : '') }, [
        el('span', { class: 'kr-plancard__icon', text: p.icon }),
        el('div', { class: 'kr-plancard__text' }, [el('strong', { text: p.title }), el('span', { text: p.blurb }), el('small', { text: p.days + ' days \u00b7 ' + all.length + ' chapters' + (done ? ' \u00b7 ' + done + ' already read' : '') })]),
        cur ? el('div', { class: 'kr-row' }, [el('button', { class: 'kr-btn kr-btn--ghost', type: 'button', text: 'Start again today', onclick: function () { S.plan = { id: p.id, start: today(), at: Date.now() }; persist(); drawPanel(); } }), el('button', { class: 'kr-link', type: 'button', text: 'Stop this plan', onclick: function () { S.plan = null; persist(); drawPanel(); drawBar(); } })])
          : el('button', { class: 'kr-btn', type: 'button', text: 'Begin', onclick: function () { startPlan(p.id); } })
      ]));
    });
  }
  function viewSettings(v) {
    function toggle(key, text, note) {
      var box = el('input', { type: 'checkbox' }); box.checked = !!S.settings[key];
      box.addEventListener('change', function () { S.settings[key] = box.checked; S.settings.at = Date.now(); persist(); drawPanel(); drawBar(); });
      return el('label', { class: 'kr-setting' }, [box, el('span', {}, [el('strong', { text: text }), note ? el('small', { text: note }) : null])]);
    }
    v.appendChild(toggle('anag', 'Include the Anagignoskomena', 'Tobit, Judith, Wisdom, Sirach, Baruch, the Maccabees and more, read in the Orthodox Church. 2 Esdras is never counted.'));
    v.appendChild(toggle('auto', 'Mark chapters automatically', 'After you reach the end of a chapter and have spent at least 40 seconds on it.'));
    v.appendChild(toggle('streaks', 'Show reading streaks and the calendar', 'Turn off if you prefer to read without counting days.'));
    v.appendChild(toggle('prayer', 'Show the prayer before reading open', null));
    v.appendChild(el('p', { class: 'kr-small', text: R.signedIn ? 'Your reading journey is saved privately to your account and follows you to any device where you sign in. It is never shown publicly.' : 'Your reading journey is saved privately in this browser. To keep it on all your devices, sign in with the button above: your progress will be moved into it.' }));
    v.appendChild(el('div', { class: 'kr-row' }, [
      el('button', { class: 'kr-btn kr-btn--ghost', type: 'button', text: '\u2b07\ufe0f Download my reading record', onclick: function () { var b = new Blob([JSON.stringify(S, null, 1)], { type: 'application/json' }), u = URL.createObjectURL(b), a = el('a', { href: u, download: 'my-reading-journey.json' }); document.body.appendChild(a); a.click(); a.remove(); setTimeout(function () { URL.revokeObjectURL(u); }, 4000); } }),
      el('button', { class: 'kr-link kr-danger', type: 'button', text: 'Delete my reading history', onclick: function () {
        if (!window.confirm('Delete your whole reading history, plan and milestones? This cannot be undone.')) return;
        S = blank(); try { localStorage.removeItem(KEY); } catch (e) {} if (R.signedIn) post('clear'); drawPanel(); drawBar();
      } })
    ]));
  }

  /* ---------- start: sync with the account, move guest progress in ---------- */
  function boot() {
    drawPanel(); onChapter(); checkMilestones(true);
    if (!R.signedIn) return;
    post('get').then(function (j) {
      if (!j || !j.success) return;
      S = promote(fromChurch(merge(S, j.data && j.data.data)), today());
      var guest = loadLocal('kjtb_reading_guest'), asked = 'kjtb_reading_guest_asked_' + R.userId;
      if (guest && Object.keys(guest.read || {}).length && !localStorage.getItem(asked)) {
        localStorage.setItem(asked, '1');
        if (window.confirm('Add the ' + Object.keys(guest.read).length + ' chapters read on this device before you signed in to your reading journey?')) { S = merge(S, guest); localStorage.removeItem('kjtb_reading_guest'); }
      }
      persist(); checkMilestones(true); drawPanel(); drawBar();
    }).catch(function () { if (pending) push(); });
  }
  setTimeout(boot, 0);
})();
