/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later.
   KJT Fun & Games · In the Footsteps of Saint Paul (Site Core 8.2.0), the sailing game of KJT PilgrimWings, made deeper
   for the website and Bible Corner:
   - nineteen crossings of the Book of Acts on the real Mediterranean (coasts from Natural Earth, public domain);
   - the wind, rocks, storm clouds, dolphins and the great storm of Acts 27;
   - the friends who sailed with Paul in Acts: tap the ship, and the one on board helps once on every crossing;
   - on every crossing a letter in the sea: a verse of Saint Paul to keep in the collection. */
(function () {
  'use strict';
  if (!window.KJTBig) return;
  var B = window.KJTBig, T = B.T, K = window.KJTGames.kit, el = K.el, PI = Math.PI, TAU = PI * 2, SQ = .8039, GOLD = '#F2C14E';
  var VOY = ['First journey', 'Second journey', 'Third journey', 'The way to Rome'];
  var SCENE = ['Salamis', 'Attalia', 'Seleucia', 'Neapolis', 'Athens', 'Ephesus', 'Caesarea', 'Troas', 'Miletus', 'Patara', 'Tyre', 'Sidon', 'Myra', 'Fair Havens', 'Malta', 'Syracuse', 'Rhegium', 'Puteoli'];
  /* what happened there, where it is written, the friends on board, and the verse in the letter (book, chapter, verse) */
  var LEG = [
    ['Paul and Barnabas speak in the synagogues, and John Mark helps them.', 'Acts 13:5', ['barnabas', 'mark'], 'Colossians 1:15'],
    ['Behind you, on Cyprus, the governor Sergius Paulus believed. Near here John Mark leaves and goes home to Jerusalem.', 'Acts 13:6-13', ['barnabas', 'mark'], 'Galatians 2:20'],
    ['Home again. In Antioch they tell how God opened the door of faith to the nations.', 'Acts 14:26-28', ['barnabas'], 'Galatians 3:28'],
    ['In a vision a man of Macedonia called for help. At Philippi, close by, Lydia believes and is baptised with her household.', 'Acts 16:9-15', ['silas', 'timothy'], 'Philippians 4:4'],
    ['On the Areopagus Paul speaks of the unknown God. Dionysius and Damaris believe.', 'Acts 17:16-34', ['silas', 'timothy'], '1 Thessalonians 5:17'],
    ['Priscilla and Aquila came along, and they stay here. Paul promises to come back, if God wills.', 'Acts 18:18-21', ['aquila', 'silas'], '1 Corinthians 13:4'],
    ['The long way over the open sea is done. Paul greets the church and goes on to Antioch.', 'Acts 18:22', ['silas', 'timothy'], '1 Corinthians 13:13'],
    ['Paul speaks until midnight. Young Eutychus falls from a window, and is given back alive.', 'Acts 20:6-12', ['luke', 'timothy'], '2 Corinthians 5:17'],
    ['Paul says goodbye to the elders of Ephesus. They kneel down and pray together, and weep.', 'Acts 20:17-38', ['luke', 'timothy'], 'Ephesians 4:32'],
    ['You came past Cos and Rhodes. Here Paul finds a ship that crosses over to Phoenicia.', 'Acts 21:1-2', ['luke', 'timothy'], 'Romans 8:28'],
    ['Seven days with the believers. Whole families walk with Paul to the beach, and pray with him there.', 'Acts 21:3-6', ['luke', 'timothy'], 'Ephesians 6:1'],
    ['In the house of Philip, Agabus warns Paul of chains. He is ready even to die for the Lord Jesus.', 'Acts 21:8-14', ['luke', 'timothy'], 'Philippians 1:21'],
    ['Paul is a prisoner now. Julius the centurion is kind and lets him visit his friends.', 'Acts 27:1-3', ['luke', 'julius'], '2 Timothy 1:7'],
    ['Julius finds a ship of Alexandria that sails to Italy. Everybody changes over.', 'Acts 27:4-6', ['luke', 'aristarchus'], 'Romans 12:12'],
    ['It is late in the year, and the sea is dangerous. Paul warns them, but they want to sail on.', 'Acts 27:7-12', ['luke', 'julius'], '2 Corinthians 4:8'],
    ['The ship breaks, but all 276 people reach the land alive, as the angel had promised. The islanders light a fire for them.', 'Acts 27:13-28:10', ['luke', 'aristarchus'], 'Romans 8:38'],
    ['After three months on Malta another ship took them along. They stay here for three days.', 'Acts 28:11-12', ['luke', 'aristarchus'], 'Philippians 4:13'],
    ['They wait one day for the south wind, and it comes.', 'Acts 28:13', ['luke', 'julius'], 'Ephesians 2:8'],
    ['The sea is behind you. Brothers welcome Paul, and others come out from Rome to meet him. He thanks God and takes courage.', 'Acts 28:13-16', ['luke', 'aristarchus'], '2 Timothy 4:7']];
  /* friend: name, what he does, in words */
  var FRIEND = {
    barnabas: ['Barnabas', 'push', 'Barnabas gives everybody new courage: for a while the ship flies along.'], aquila: ['Aquila', 'push', 'Aquila, the tentmaker, mends the sail: for a while the ship flies along.'], julius: ['Julius', 'push', 'Julius lets his soldiers row: for a while the ship flies along.'],
    silas: ['Silas', 'calm', 'Silas sings a psalm, and the dark clouds draw back.'], aristarchus: ['Aristarchus', 'calm', 'Aristarchus prays with Paul, and the dark clouds draw back.'],
    luke: ['Luke', 'mend', 'Luke, the physician, cares for everybody, and the ship is mended.'], timothy: ['Timothy', 'see', 'Timothy climbs the mast and sees the bread and the letter.'], mark: ['John Mark', 'see', 'John Mark climbs the mast and sees the bread and the letter.'] };
  var FACE = { push: '💨', calm: '🌤️', mend: '❤️', see: '👁️' };

  function rng(s) { return function () { s |= 0; s = s + 0x6D2B79F5 | 0; var t = Math.imul(s ^ s >>> 15, 1 | s); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }; }
  function clamp(v, a, b) { return v < a ? a : v > b ? b : v; }
  function dist(a, b) { return Math.hypot(a.x - b.x, a.y - b.y); }

  /* ---------------- the sea, loaded once ---------------- */
  var SEA = null;
  function img(n) { return new Promise(function (ok, no) { var i = new Image(); i.onload = function () { ok(i); }; i.onerror = no; i.src = B.base + n; }); }
  function load() {
    if (SEA) return Promise.resolve(SEA);
    return Promise.all([fetch(B.base + 'sea.json').then(function (r) { if (!r.ok) throw 0; return r.json(); }), img('harbours.webp'), img('sea-pieces.webp')]).then(function (a) {
      var j = a[0], W = j.grid[0], H = j.grid[1], res = j.grid[2], g = new Uint8Array(W * H), box = j.box; j.rows.forEach(function (row, r) { var x = r * W, v = 0; row.forEach(function (n) { if (v) g.fill(1, x, x + n); x += n; v ^= 1; }); });
      function at(p) { return { x: (p[0] - box[0]) * 100 * SQ, y: (box[3] - p[1]) * 100 }; }
      SEA = { W: W / res * 100 * SQ, H: H / res * 100, art: a[1], pieces: a[2], box: box, at: at,
        land: function (x, y) { var c = Math.floor(x / SQ / 100 * res), r = Math.floor(y / 100 * res); return c < 0 || r < 0 || c >= W || r >= H ? true : g[r * W + c] === 1; },
        coasts: j.land.map(function (r) { var o = []; for (var i = 0; i < r.length; i += 2) o.push(at([r[i] / 100, r[i + 1] / 100])); return o; }),
        deco: j.deco.map(function (d) { var p = at(d); p.i = d[2]; return p; }),
        legs: j.legs.map(function (l, i) { var len = l.len * 100, L = { n: i, v: l.v, from: l.from, to: l.to, a: at(l.a), b: at(l.b), len: len, way: l.way.map(at), food: l.food.map(at), storm: l.from === 'Fair Havens', speed: len / clamp(len * .07, 22, 58), view: clamp(len * .85, 190, 400) }; L.wind = L.storm ? 2.75 : l.from === 'Rhegium' ? -1.7 : [.7, .9, .5, 1.1, .8][i % 5]; return L; }) };
      return SEA;
    });
  }
  function piece(c, i, x, y, s, turn, flip, alpha) { c.save(); c.translate(x, y); if (turn) c.rotate(turn); if (flip) c.scale(-1, 1); if (alpha != null) c.globalAlpha = Math.max(0, alpha); c.drawImage(SEA.pieces, i % 6 * 128, (i / 6 | 0) * 128, 128, 128, -s / 2, -s / 2, s, s); c.restore(); }
  function harbour(name) { var cv = el('canvas', { width: 478, height: 269, 'aria-hidden': 'true', style: 'position:static;width:100%;height:auto;aspect-ratio:16/9;display:block' }), i = Math.max(0, SCENE.indexOf(name)); cv.getContext('2d').drawImage(SEA.art, i % 3 * 480 + 1, (i / 3 | 0) * 270 + 1, 478, 268, 0, 0, 478, 269); return cv; }
  function verse(ref) { return (B.text['§v'] || {})[ref]; }

  /* ================= one crossing ================= */
  function sail(F, n, D, done) {
    var L = SEA.legs[n], S = F.S, G = { name: T('To {0}', T(L.to)), back: T('Back to the harbours'), help: T('Hold your finger where the ship should go. Tap the ship: a friend on board helps you once.') }, R = rng(n + 11);
    var p = { x: L.a.x, y: L.a.y }, v = { x: 0, y: 0 }, want = null, finger = null, w3 = L.way[Math.min(3, L.way.length - 1)], head = Math.atan2(w3.y - L.a.y, w3.x - L.a.x), t = 0, safe = 0, boost = 0, shake = 0, calm = 0, see = 0, hull = 3, eaten = {}, count = 0, letter = false, cargo = true, left = false, lean = 0, creak = 3, gullT = 6, lit = false;
    var clouds = [], dolphins = [], gulls = [], drops = [], foam = [], friend = null, helped = false, cx = p.x, cy = p.y, scale = 1, map = null, reg = null, drawn = 0, tint = L.storm ? 'storm' : [null, 'dawn', null, 'dusk', null][(n * 2 + 1) % 5];
    function near(k, far) { for (var i = 0; i < 60; i++) { var w = L.way[clamp(Math.floor(L.way.length * k), 0, L.way.length - 1)], a = R() * TAU, d = far * R(), q = { x: w.x + Math.cos(a) * d, y: w.y + Math.sin(a) * d }; if (!SEA.land(q.x, q.y)) return q; } return L.way[clamp(Math.floor(L.way.length * k), 0, L.way.length - 1)]; }
    if (n > 0) for (var i = 0; i < Math.min(L.storm ? 5 : 3, L.len / 130 | 0); i++) { var q = near(.3 + .5 * i / 3, 45); clouds.push({ x: q.x, y: q.y, s: 15 + R() * 10, f: R() * 6 }); }
    for (i = 0; i < (L.len > 180 ? 2 : 1); i++) dolphins.push(near(.4 + .3 * i, 26));
    /* the letter lies off the way: far enough to be a choice */
    var scroll = (function () { var best = null, bd = -1; for (var i = 0; i < 90; i++) { var q = near(.25 + .5 * R(), L.view * .3), ok = true; for (var a = 0; a < 6; a++) if (SEA.land(q.x + Math.cos(a) * 9, q.y + Math.sin(a) * 9)) ok = false; if (!ok) continue; var d = 1e9; L.way.forEach(function (w) { d = Math.min(d, dist(w, q)); }); if (d > bd && d < L.view * .24) { bd = d; best = q; } } return best || near(.5, 20); })();
    for (i = 0; i < 80; i++) drops.push([Math.random(), Math.random()]);
    G.about = function () { return T('Bread {0} of 3', count) + ' · ' + T('Letter') + ' ' + (letter ? '✓' : '–'); };
    G.again = function () { return sail(F, n, D, done); }; G.end = function () {};
    G.size = function (w, h) { scale = Math.max(Math.min(w, h) / L.view, w / SEA.W, h / SEA.H); paint(); };
    G.start = function () {
      S.music([147, 156, 185, 196, 220, 233, 262, 294], 820, L.storm ? .02 : .04);
      F.say(L.storm ? T('A storm! Follow the lightning to Malta. Tap the ship to throw the cargo overboard.') : n === 0 || !Object.keys(D.s).length ? T('Hold your finger where the ship should go. With the wind it is fast, against it slow.') : n % 2 ? T('Collect the bread, and look for the letter in the sea. Rocks hurt the ship.') : T('Tap the ship: a friend on board helps you once.'), 7);
    };
    function wind() { return L.wind + .45 * Math.sin(t * .21 + n) + (L.storm ? .5 * Math.sin(t * .6) : 0); }
    function cl(c) { var o = calm > 0 ? 1 + (1 - Math.min(1, Math.abs(calm - 6) / 6)) * 4 : 1; return { x: c.x + Math.cos(t * .35 + c.f) * c.s * 1.5 * o, y: c.y + Math.sin(t * .27 + c.f) * c.s * 1.2 * o }; }
    function inCloud() { return calm <= 0 && clouds.some(function (c) { return dist(cl(c), p) < c.s; }); }
    function flash() { return L.storm && t % 5 < 1.7; }
    function world(q) { return { x: (q[0] - G.w / 2) / scale + cx, y: (q[1] - G.h / 2) / scale + cy }; }
    G.down = function (q) { var w = world(q); if (dist(w, p) < Math.max(L.view * .06, 30 / scale)) { aboard(); return; } finger = q; };
    G.move = function (q) { if (finger) finger = q; }; G.up = function () { finger = null; };
    var keys = {}; G.key = function (e) { var k = { ArrowLeft: PI, ArrowRight: 0, ArrowUp: -PI / 2, ArrowDown: PI / 2 }[e.key]; if (k == null) { if (e.key === ' ' || e.key === 'Enter') { aboard(); return true; } return false; } keys.a = k; keys.t = t + .6; return true; };
    /* the ship was tapped: first the cargo in the storm, then a friend */
    function aboard() {
      if (L.storm && cargo) { cargo = false; S.play('splash'); F.say(T('The cargo is gone, and the ship is lighter.'), 3); for (var i = 0; i < 3; i++) foam.push({ x: p.x + (i - 1) * 6, y: p.y + 7, t: 0, l: 5, box: 1 }); return; }
      if (helped) { F.say(T('Your friend has already helped on this crossing.'), 2); return; }
      var who = LEG[n][2]; if (who.length === 1) return help(who[0]);
      F.card([el('h2', { text: T('Who should help you?') })].concat(who.map(function (id) { return F.button(FACE[FRIEND[id][1]] + ' ' + T(FRIEND[id][0]), function () { on(); help(id); }); })).concat([F.button(T('Not now'), on, true)])); finger = null;
      function on() { F.unhold(); }
    }
    function help(id) { helped = true; friend = id; var w = FRIEND[id]; S.play('good'); F.say(T(w[2]), 4.5); if (w[1] === 'push') boost = 9; else if (w[1] === 'calm') calm = 12; else if (w[1] === 'mend') hull = 3; else see = 22; }
    G.step = function (dt) { var k = Math.max(1, Math.ceil(dt / .02)); for (var i = 0; i < k && !G.over; i++) step(dt / k); if (!G.over) hear(); };
    function step(dt) {
      t += dt; safe = Math.max(0, safe - dt); boost = Math.max(0, boost - dt); shake = Math.max(0, shake - dt); calm = Math.max(0, calm - dt); see = Math.max(0, see - dt); want = null;
      if (finger) { var f = world(finger); if (dist(f, p) > 4) want = Math.atan2(f.y - p.y, f.x - p.x); } else if (keys.t > t) want = keys.a;
      var gx = 0, gy = 0, W = wind(), storm = L.storm && calm <= 0;
      if (want != null) { var d = Math.atan2(Math.sin(want - head), Math.cos(want - head)); head += clamp(d, -2.6 * dt, 2.6 * dt); var s = L.speed * (boost > 0 ? 1.45 : .7 + .3 * Math.cos(head - W)) * (L.storm ? cargo ? .82 : 1.12 : 1); gx = Math.cos(head) * s; gy = Math.sin(head) * s; }
      var ic = inCloud(); if (ic || storm && want != null) { var pw = L.speed * (ic ? .5 : .18); gx += Math.cos(W) * pw; gy += Math.sin(W) * pw; }
      var e = 1 - Math.exp(-3.2 * dt); v.x += (gx - v.x) * e; v.y += (gy - v.y) * e; var nx = p.x + v.x * dt, ny = p.y + v.y * dt, sp = Math.hypot(v.x, v.y);
      if (SEA.land(nx, ny)) {
        if (!safe && sp > L.speed * .3) { hull--; safe = 2.6; shake = .5; S.play('hit'); if (hull > 0) F.say(hull === 2 ? T('A rock! Stay away from the shore.') : T('One more rock and the ship must be repaired.'), 2.5); if (!hull) return end(false); }
        if (!SEA.land(p.x + v.x * dt, p.y)) { v.x *= .7; v.y = 0; } else if (!SEA.land(p.x, p.y + v.y * dt)) { v.y *= .7; v.x = 0; } else { v.x *= -.5; v.y *= -.5; } nx = p.x + v.x * dt; ny = p.y + v.y * dt; if (!SEA.land(nx, ny)) { p.x = nx; p.y = ny; }
      } else { p.x = nx; p.y = ny; }
      L.food.forEach(function (f, i) { if (!eaten[i] && dist(f, p) < Math.max(9, L.view * .032)) { eaten[i] = 1; count++; S.play('good'); } });
      if (!letter && dist(scroll, p) < Math.max(9, L.view * .034)) { letter = true; S.play('letter'); F.say(T('A letter of Saint Paul! You can read it in the harbour.'), 3); }
      dolphins.forEach(function (d) { if (dist(d, p) < 11 && boost < 2) { boost = 4; S.play('dolphin', 1); S.play('splash', 1); } });
      foam.push && Math.random() < dt * 14 * sp / L.speed && foam.push({ x: p.x - Math.cos(Math.atan2(v.y, v.x)) * 7 + (Math.random() - .5) * 3, y: p.y + 4 - Math.sin(Math.atan2(v.y, v.x)) * 7 + (Math.random() - .5) * 3, t: 0, l: 1.6 }); foam = foam.filter(function (f) { f.t += dt; return f.t < f.l; });
      if (Math.abs(v.x) > 1.5) left = v.x < 0; lean += (clamp(v.y / L.speed, -1, 1) * .22 * (left ? -1 : 1) - lean) * Math.min(1, 5 * dt);
      if (dist(L.b, p) < 9) end(true);
    }
    function hear() {
      var run = clamp(Math.hypot(v.x, v.y) / L.speed, 0, 1.3) / 1.3, wild = L.storm || inCloud(); S.loop('sea', (.35 + .5 * run) * (L.storm ? 1.4 : 1)); S.loop('wind', wild ? 1.5 : .2 + .4 * run); S.loop('rain', L.storm ? 1 : inCloud() ? .6 : 0); if (t > creak) { creak = t + (wild ? 2 : 5) + Math.random() * 5; if (run > .2) S.play('creak'); }
      if (!L.storm && t > gullT) { gullT = t + 7 + Math.random() * 10; S.play('gull'); gulls.push({ x: cx + (Math.random() < .5 ? -1 : 1) * G.w / scale * .6, y: cy - G.h / scale * (Math.random() * .35), v: 0 }); var u = gulls[gulls.length - 1]; u.v = u.x < cx ? 16 : -16; if (gulls.length > 4) gulls.shift(); } if (flash() && !lit) S.play('thunder', 2); lit = flash();
    }
    function end(ok) { G.over = true; S.quiet(); S.still(); S.play(ok ? 'bell' : 'sad'); if (ok) S.loop('sea', .3); var st = !ok ? 0 : 1 + (hull === 3 ? 1 : 0) + (count === 3 ? 1 : 0); setTimeout(function () { if (F.game() === G) done(n, ok, st, letter); }, 700); }
    G.test = function (o) { Object.assign(o, { t: t, x: p.x, y: p.y, hull: hull, count: count, letter: letter, L: L }); return o; }; G.put = function (k) { var w = L.way[Math.round((L.way.length - 1) * k)], z = L.way[Math.min(L.way.length - 1, Math.round((L.way.length - 1) * k) + 2)]; p.x = w.x; p.y = w.y; head = Math.atan2(z.y - w.y, z.x - w.x); v.x = Math.cos(head) * L.speed; v.y = Math.sin(head) * L.speed; }; G.steer = function (x, y) { finger = [(x - cx) * scale + G.w / 2, (y - cy) * scale + G.h / 2]; }; G.aboard = aboard;

    /* land and shallows, drawn once for this crossing */
    function paint() {
      var want = scale * G.d; if (map && Math.abs(drawn - want) < want * .15) return; drawn = want; var x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9; L.way.concat([L.a, L.b]).forEach(function (w) { x0 = Math.min(x0, w.x); x1 = Math.max(x1, w.x); y0 = Math.min(y0, w.y); y1 = Math.max(y1, w.y); }); var mw = G.w / scale * .9, mh = G.h / scale * .9;
      x0 = Math.max(0, x0 - mw); y0 = Math.max(0, y0 - mh); x1 = Math.min(SEA.W, x1 + mw); y1 = Math.min(SEA.H, y1 + mh); reg = { x: x0, y: y0, w: x1 - x0, h: y1 - y0 }; var k = Math.min(want, 3.4, 3600 / Math.max(reg.w, reg.h)); map = document.createElement('canvas'); map.width = Math.ceil(reg.w * k); map.height = Math.ceil(reg.h * k);
      var c = map.getContext('2d'), r = rng(5), i; c.scale(k, k); c.translate(-x0, -y0); var g = c.createLinearGradient(0, y0, 0, y1); g.addColorStop(0, '#2F8FAF'); g.addColorStop(1, '#1D6A92'); c.fillStyle = g; c.fillRect(x0, y0, reg.w, reg.h);
      for (i = 0; i < 90; i++) { var bx = x0 + r() * reg.w, by = y0 + r() * reg.h, br = 30 + r() * 70, bg = c.createRadialGradient(bx, by, 0, bx, by, br); bg.addColorStop(0, i % 2 ? 'rgba(12,58,92,.2)' : 'rgba(110,200,214,.13)'); bg.addColorStop(1, 'rgba(0,0,0,0)'); c.fillStyle = bg; c.fillRect(bx - br, by - br, br * 2, br * 2); }
      var land = new Path2D(); SEA.coasts.forEach(function (q) { q.forEach(function (w, i) { land[i ? 'lineTo' : 'moveTo'](w.x, w.y); }); land.closePath(); }); c.lineJoin = 'round';
      [[34, 'rgba(120,214,216,.13)'], [22, 'rgba(140,226,222,.18)'], [12, 'rgba(172,238,228,.3)'], [5, 'rgba(214,248,240,.5)']].forEach(function (w) { c.lineWidth = w[0]; c.strokeStyle = w[1]; c.stroke(land); });
      c.save(); c.translate(1.6, 2.6); c.fillStyle = 'rgba(16,50,66,.35)'; c.fill(land, 'evenodd'); c.restore(); g = c.createLinearGradient(0, 150, 0, 1150); g.addColorStop(0, '#BFCB92'); g.addColorStop(.55, '#DDD39C'); g.addColorStop(1, '#EACF98'); c.fillStyle = g; c.fill(land, 'evenodd');
      c.save(); c.clip(land, 'evenodd'); for (i = 0; i < 900; i++) { var hx = x0 + r() * reg.w, hy = y0 + r() * reg.h, hr = 6 + r() * 20; c.fillStyle = ['rgba(120,146,86,.12)', 'rgba(255,248,214,.14)', 'rgba(160,122,70,.09)'][i % 3]; c.beginPath(); c.ellipse(hx, hy, hr, hr * .5, r(), 0, TAU); c.fill(); }
      c.lineWidth = 9; c.strokeStyle = 'rgba(247,232,186,.5)'; c.stroke(land); c.restore(); c.lineWidth = 1.2; c.strokeStyle = '#A98A55'; c.stroke(land);
      /* between Sicily and Italy the sea is so narrow that the coasts would touch */
      function thin(l, w, col) { c.lineWidth = w; c.strokeStyle = col; c.lineCap = 'round'; c.beginPath(); l.forEach(function (q, i) { q = SEA.at(q); c[i ? 'lineTo' : 'moveTo'](q.x, q.y); }); c.stroke(); } thin([[15.625, 38.15], [15.63, 38.18], [15.655, 38.24]], 6.4, '#A98A55'); thin([[15.61, 38.1], [15.63, 38.18], [15.66, 38.25], [15.675, 38.29]], 4.4, '#7CC6CC');
      SEA.deco.filter(function (d) { return d.x > x0 - 20 && d.x < x1 + 20 && d.y > y0 - 20 && d.y < y1 + 20; }).sort(function (a, b) { return a.y - b.y; }).forEach(function (d) { c.fillStyle = 'rgba(40,50,30,.16)'; c.beginPath(); c.ellipse(d.x + 2, d.y + (d.i ? 6 : 9), d.i ? 7 : 11, d.i ? 2.2 : 3.2, 0, 0, TAU); c.fill(); piece(c, d.i, d.x, d.y, d.i ? 18 : 26); });
    }
    G.draw = function (c) {
      var W = G.w, H = G.h, hw = W / scale / 2, hh = H / scale / 2, ax = p.x + Math.cos(head) * 14, ay = p.y + Math.sin(head) * 14, i; ax = clamp(ax, Math.min(hw, SEA.W / 2), Math.max(SEA.W - hw, SEA.W / 2)); ay = clamp(ay, Math.min(hh, SEA.H / 2), Math.max(SEA.H - hh, SEA.H / 2)); if (t < .1) { cx = ax; cy = ay; } cx += (ax - cx) * .12; cy += (ay - cy) * .12;
      c.save(); c.translate(W / 2 + (shake ? Math.sin(t * 70) * 5 * shake : 0), H / 2 + (shake ? Math.cos(t * 57) * 5 * shake : 0)); c.scale(scale, scale); c.translate(-cx, -cy); c.fillStyle = '#236F95'; c.fillRect(cx - hw - 9, cy - hh - 9, hw * 2 + 18, hh * 2 + 18); c.drawImage(map, reg.x, reg.y, reg.w, reg.h);
      /* waves run with the wind; the sun glitters on them */
      var wd = wind(), cell = 26, ux = Math.cos(wd), uy = Math.sin(wd), rough = L.storm && calm <= 0 ? 1 : 0; c.lineCap = 'round';
      for (var gx = Math.floor((cx - hw - 20) / cell); gx * cell < cx + hw + 20; gx++) for (var gy = Math.floor((cy - hh - 20) / cell); gy * cell < cy + hh + 20; gy++) {
        var h = (gx * 73856093 ^ gy * 19349663) & 1023, ph = (t * (.3 + rough * .25) + h / 1023) % 1, x = (gx + h % 31 / 31) * cell + ux * ph * 22, y = (gy + h % 17 / 17) * cell + uy * ph * 22; if (SEA.land(x, y) || SEA.land(x + ux * 6, y + uy * 6)) continue; var a = Math.sin(ph * PI), z = 5 + h % 5 + rough * 4;
        c.strokeStyle = 'rgba(255,255,255,' + (.16 + .4 * (h % 7 / 7) + rough * .15) * a + ')'; c.lineWidth = .9 + rough * .5; c.beginPath(); c.moveTo(x - uy * z * .5, y + ux * z * .5); c.quadraticCurveTo(x + ux * 2.6, y + uy * 2.6, x + uy * z * .5, y - ux * z * .5); c.stroke();
        if (!rough && h % 9 === 0 && a > .75) { c.fillStyle = 'rgba(255,250,214,' + (a - .75) * 3 + ')'; c.beginPath(); c.arc(x, y, .9, 0, TAU); c.fill(); }
      }
      var big = L.view * .125; foam.forEach(function (f) { if (f.box) { piece(c, 11, f.x, f.y + Math.sin(t * 3 + f.x) * 1, big * .32, Math.sin(t + f.x) * .3, 0, 1 - f.t / f.l); return; } c.fillStyle = 'rgba(255,255,255,' + .5 * (1 - f.t / f.l) + ')'; c.beginPath(); c.arc(f.x, f.y, .8 + 2.4 * f.t / f.l, 0, TAU); c.fill(); });
      [[L.a, L.from, 0], [L.b, L.to, 1]].forEach(function (q) { var o = q[0]; if (q[2]) { var r = t * .6 % 1; c.strokeStyle = 'rgba(242,193,78,' + (1 - r) + ')'; c.lineWidth = 1.6; c.beginPath(); c.arc(o.x, o.y, 8 + 12 * r, 0, TAU); c.stroke(); } piece(c, 10, o.x, o.y - big * .3, big * .9); c.font = '700 ' + 15 / scale + 'px system-ui,"Noto Sans",sans-serif'; c.textAlign = 'center'; c.lineWidth = 4 / scale; c.strokeStyle = 'rgba(14,34,48,.75)'; c.lineJoin = 'round'; c.fillStyle = '#fff'; var nm = T(q[1]); c.strokeText(nm, o.x, o.y + 7 + 12 / scale); c.fillText(nm, o.x, o.y + 7 + 12 / scale); });
      function glow(x, y, r) { var g = c.createRadialGradient(x, y, 0, x, y, r); g.addColorStop(0, 'rgba(255,236,170,.7)'); g.addColorStop(1, 'rgba(255,236,170,0)'); c.fillStyle = g; c.beginPath(); c.arc(x, y, r, 0, TAU); c.fill(); }
      L.food.forEach(function (f, i) { if (eaten[i]) return; glow(f.x, f.y, big * .46); piece(c, 7, f.x, f.y + Math.sin(t * 2 + i) * 1.2, big * .52); });
      if (!letter) { var sy = scroll.y + Math.sin(t * 2.1) * 1.2, z2 = big * .15; glow(scroll.x, sy, big * .5); c.save(); c.translate(scroll.x, sy); c.rotate(-.35 + Math.sin(t) * .08); c.fillStyle = '#F7ECCB'; c.strokeStyle = '#8A6A36'; c.lineWidth = .8; c.fillRect(-z2 * 1.3, -z2 * .8, z2 * 2.6, z2 * 1.6); c.strokeRect(-z2 * 1.3, -z2 * .8, z2 * 2.6, z2 * 1.6); c.fillStyle = '#D9BE84'; [-1, 1].forEach(function (k) { c.beginPath(); c.ellipse(k * z2 * 1.35, 0, z2 * .3, z2 * 1.05, 0, 0, TAU); c.fill(); c.stroke(); }); c.strokeStyle = 'rgba(90,64,30,.6)'; c.lineWidth = .5; c.beginPath(); for (i = -1; i < 2; i++) { c.moveTo(-z2 * .85, i * z2 * .4); c.lineTo(z2 * .85, i * z2 * .4); } c.stroke(); c.fillStyle = '#B3382C'; c.beginPath(); c.arc(0, z2 * .75, z2 * .28, 0, TAU); c.fill(); c.restore(); }
      dolphins.forEach(function (d, i) { var a = t * 1.1 + i * 2, up = Math.sin(a); if (up > -.15) piece(c, 8, d.x + Math.cos(a) * -11, d.y - up * 6, big * .6, Math.cos(a) * -.5, 0, clamp(up * 4 + .6, 0, 1)); });
      /* the wake, then the ship on its waves */
      var bk = Math.hypot(v.x, v.y) / L.speed, dir = Math.atan2(v.y, v.x) + PI; if (bk > .12) { var bx = Math.cos(dir), by = Math.sin(dir); [-1, 1].forEach(function (m) { c.strokeStyle = 'rgba(255,255,255,' + .55 * Math.min(1, bk) + ')'; c.lineWidth = 1.7; c.beginPath(); c.moveTo(p.x + bx * 3 - by * 2 * m, p.y + 3 + by * 3 + bx * 2 * m); c.quadraticCurveTo(p.x + bx * 13 - by * 3 * m, p.y + 3 + by * 13 + bx * 3 * m, p.x + (bx * 28 - by * 9 * m) * bk, p.y + 3 + (by * 28 + bx * 9 * m) * bk); c.stroke(); }); }
      c.fillStyle = 'rgba(10,40,60,.3)'; c.beginPath(); c.ellipse(p.x + 1.5, p.y + big * .32, big * .42, big * .12, 0, 0, TAU); c.fill(); var rg = L.storm || inCloud() ? 2.4 : 1; if (!(safe > 0 && Math.floor(t * 9) % 2)) piece(c, 6, p.x, p.y + Math.sin(t * 2.3) * .7 * rg - big * .1, big, lean + Math.sin(t * 1.7) * .035 * rg, left);
      if (boost > 0) { c.strokeStyle = 'rgba(255,255,255,.6)'; c.lineWidth = .9; for (i = 0; i < 6; i++) { var k = (t * 1.8 + i / 6) % 1, ox = -Math.sin(head) * (i - 2.5) * 5, oy = Math.cos(head) * (i - 2.5) * 5; c.beginPath(); c.moveTo(p.x + ox + Math.cos(head) * (18 - 40 * k), p.y + oy + Math.sin(head) * (18 - 40 * k)); c.lineTo(p.x + ox + Math.cos(head) * (11 - 40 * k), p.y + oy + Math.sin(head) * (11 - 40 * k)); c.stroke(); } }
      clouds.forEach(function (q) { var o = cl(q), a = calm > 0 ? .35 : .92; c.fillStyle = 'rgba(16,26,44,' + .22 * a + ')'; c.beginPath(); c.ellipse(o.x + 4, o.y + 12, q.s, q.s * .55, 0, 0, TAU); c.fill(); piece(c, 9, o.x, o.y, q.s * 2.5, 0, 0, a); });
      gulls.forEach(function (u) { u.x += u.v * .016; var f = Math.sin(t * 7 + u.y) * 2.2; c.strokeStyle = '#fff'; c.lineWidth = 1.3; c.beginPath(); c.moveTo(u.x - 5, u.y - f); c.quadraticCurveTo(u.x - 2, u.y - 2, u.x, u.y); c.quadraticCurveTo(u.x + 2, u.y - 2, u.x + 5, u.y - f); c.stroke(); }); c.restore();
      if (tint === 'dawn' || tint === 'dusk') { var tg = c.createLinearGradient(0, 0, W, H); tg.addColorStop(0, tint === 'dawn' ? 'rgba(255,196,120,.26)' : 'rgba(255,140,80,.24)'); tg.addColorStop(1, tint === 'dawn' ? 'rgba(120,120,200,.08)' : 'rgba(80,40,110,.24)'); c.fillStyle = tg; c.fillRect(0, 0, W, H); }
      if (L.storm) {
        var li = flash() ? 1 - (t % 5) / 1.7 : 0, sm = calm > 0 ? .5 : 1, exx = (p.x - cx) * scale + W / 2, eyy = (p.y - cy) * scale + H / 2, ng = c.createRadialGradient(exx, eyy, 0, exx, eyy, Math.min(W, H) * .8); ng.addColorStop(0, 'rgba(10,16,40,' + .28 * (1 - li) * sm + ')'); ng.addColorStop(1, 'rgba(8,12,32,' + .84 * (1 - li * .8) * sm + ')'); c.fillStyle = ng; c.fillRect(0, 0, W, H);
        if (t % 5 < .12) { c.fillStyle = 'rgba(232,238,255,.5)'; c.fillRect(0, 0, W, H); } if (t % 5 < .28) { var bx0 = (L.b.x - cx) * scale + W / 2, by0 = (L.b.y - cy) * scale + H / 2, ba = Math.atan2(by0 - eyy, bx0 - exx), br0 = Math.min(W, H) * .46, zx = clamp(exx + Math.cos(ba) * br0, 20, W - 20), zy = clamp(eyy + Math.sin(ba) * br0, 80, H - 20); c.strokeStyle = '#F4F1D0'; c.lineWidth = 3; c.lineJoin = 'round'; c.beginPath(); c.moveTo(zx + 26, zy - 130); c.lineTo(zx - 6, zy - 74); c.lineTo(zx + 14, zy - 66); c.lineTo(zx, zy); c.stroke(); }
        if (calm <= 0) { c.strokeStyle = 'rgba(207,224,244,.36)'; c.lineWidth = 1.3; c.beginPath(); drops.forEach(function (q) { var rx = ((q[0] * W * 1.3 - t * 210 + q[1] * 400) % (W * 1.2) + W * 1.2) % (W * 1.2), ry = (q[1] * H + t * 760) % (H + 40) - 20; c.moveTo(rx, ry); c.lineTo(rx - 10, ry + 24); }); c.stroke(); }
      }
      /* small signs only: the wind, an arrow to the harbour, hearts and bread */
      function arrow(to, col) { var X = (to.x - cx) * scale + W / 2, Y = (to.y - cy) * scale + H / 2; if (X > 20 && X < W - 20 && Y > 50 && Y < H - 20) return; var px = (p.x - cx) * scale + W / 2, py = (p.y - cy) * scale + H / 2, a = Math.atan2(Y - py, X - px); c.save(); c.translate(px + Math.cos(a) * 78, py + Math.sin(a) * 78); c.rotate(a); c.fillStyle = col; c.strokeStyle = 'rgba(40,28,8,.7)'; c.lineWidth = 2; c.lineJoin = 'round'; c.beginPath(); c.moveTo(18, 0); c.lineTo(-11, -13); c.lineTo(-5, 0); c.lineTo(-11, 13); c.closePath(); c.fill(); c.stroke(); c.restore(); }
      if (!G.over) { if (!L.storm || flash()) arrow(L.b, GOLD); if (see > 0) { L.food.forEach(function (f, i) { if (!eaten[i]) arrow(f, '#FFF3C4'); }); if (!letter) arrow(scroll, '#E98A6B'); } }
      c.save(); var rtl = /^(ar|ur|fa)$/.test(K.lang), wx = rtl ? W - 32 : 32; c.fillStyle = 'rgba(16,28,40,.34)'; c.beginPath(); c.arc(wx, 32, 20, 0, TAU); c.fill(); c.translate(wx, 32); c.rotate(wd); c.strokeStyle = '#fff'; c.lineWidth = 2.6; c.lineCap = c.lineJoin = 'round'; c.beginPath(); c.moveTo(-11, 0); c.lineTo(11, 0); c.moveTo(5, -6); c.lineTo(11, 0); c.lineTo(5, 6); c.stroke(); c.restore();
      c.save(); c.font = '16px "Apple Color Emoji","Segoe UI Emoji","Noto Color Emoji",sans-serif'; c.textBaseline = 'middle'; c.textAlign = 'center'; var ic = ['❤️', '❤️', '❤️', '🍞', '🍞', '🍞', '📜']; ic.forEach(function (e, i) { c.globalAlpha = (i < 3 ? i < hull : i < 6 ? i - 3 < count : letter) ? .95 : .22; c.fillStyle = '#fff'; c.fillText(e, rtl ? W - 66 - i * 21 : 66 + i * 21, 33); }); c.restore();
    };
    return G;
  }

  /* ================= the harbours to choose from ================= */
  function run(box) {
    var F = B.open(T('In the Footsteps of Saint Paul')), D = K.store('sail') || { s: {}, l: {} };
    /* a card over the game: the game goes on when it is closed */
    F.unhold = F.resume;
    F.page([el('p', { text: T('Loading…') })]);
    function free(l) { return l.n === 0 || SEA.legs[l.n - 1].v !== l.v || D.s[l.n - 1] > 0; }
    F.home = function () {
      var out = [el('p', { text: T('Sail the great sea from harbour to harbour, through wind and storm') })], all = SEA.legs.every(function (l) { return D.s[l.n]; }), nl = Object.keys(D.l).length; if (all) out.push(el('p', {}, [el('strong', { text: T('You have sailed every way of Saint Paul.') })]));
      out.push(F.button('📜 ' + T('My letters of Saint Paul: {0} of 19', nl), letters, true));
      VOY.forEach(function (name, v) { out.push(el('h3', { text: T(name) })); out.push(el('div', { class: 'kbig__grid' }, SEA.legs.filter(function (l) { return l.v === v; }).map(function (l) { var ok = free(l); return el('button', { type: 'button', class: 'kbig__pick', disabled: ok ? null : 'disabled', onclick: function () { F.play(sail(F, l.n, D, done)); } }, [harbour(l.to), el('span', {}, [el('b', { text: T(l.to) }), el('small', { text: T('from {0}', T(l.from)) }), ok ? el('span', { style: 'padding:0' }, [B.stars(D.s[l.n] || 0), D.l[l.n] ? ' 📜' : '']) : el('small', { text: '🔒' })])]); }))); });
      F.page(out);
    };
    function letters() {
      F.page([el('p', { text: T('Every crossing hides a letter with a verse of Saint Paul.') }), el('div', { class: 'kbig__letters' }, SEA.legs.map(function (l) { var x = verse(LEG[l.n][3]); return D.l[l.n] ? el('p', { class: 'kbig__verse' }, [x[0], el('b', { text: x[1] })]) : el('p', { class: 'kbig__verse', style: 'opacity:.55' }, ['📜 ' + T('Still in the sea between {0} and {1}', T(l.from), T(l.to))]); }))], F.home);
    }
    function done(n, ok, st, letter) {
      var l = SEA.legs[n], g = LEG[n], nx = SEA.legs[n + 1], o; if (letter && ok) D.l[n] = 1; if (st > (D.s[n] || 0)) D.s[n] = st; K.store('sail', D);
      if (!ok) { F.card([el('h2', { text: T('The ship needs repair. Nobody is hurt.') }), F.button('↻ ' + T('Try again'), function () { F.play(sail(F, n, D, done)); }), F.button(T('Back to the harbours'), F.home, true)]); return; }
      var c = 0, c3 = 0; for (var i = 0; i < 19; i++) { if (D.s[i]) c++; if (D.s[i] === 3) c3++; } B.trophy('sail', c, 19, c3); var x = verse(g[3]);
      F.card([el('h2', { text: T(l.to) }), B.stars(st), el('p', { text: T(g[0]) }), el('p', {}, [el('strong', { text: B.text['§r'] && B.text['§r'][g[1]] || g[1] })]), letter ? el('p', { class: 'kbig__verse' }, ['📜 ' + x[0], el('b', { text: x[1] })]) : null,
        nx && nx.v === l.v ? F.button('⛵ ' + T('Sail on to {0}', T(nx.to)), function () { F.play(sail(F, n + 1, D, done)); }) : null, st < 3 || !letter ? F.button('↻ ' + T('Sail this way again'), function () { F.play(sail(F, n, D, done)); }, true) : null, F.button(T('Back to the harbours'), F.home, true)].filter(Boolean), harbour(l.to));
    }
    load().then(function () { if (document.body.contains(F.root)) F.home(); }).catch(function () { F.page([el('p', { text: T('This game needs the internet the first time. Try again when you are connected.') })]); });
    B.testSail = function (n) { var g = sail(F, n, D, done); F.play(g); return g; };
  }
  window.KJTGames.register({ id: 'sail', cat: 'explore', icon: '⛵', name: 'In the Footsteps of Saint Paul', blurb: 'Sail with Saint Paul through wind and storm, from harbour to harbour', daily: false, noLevels: true, run: run });
})();
