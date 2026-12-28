/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later.
   KJT Fun & Games · the frame of the big games (Site Core 8.2.0): Control Tower and In the Footsteps of Saint Paul.
   - the game fills the whole screen; while it is played there is nothing on it but one small button in the corner,
     which stops the game and shows every other button (go on, sound, start again, leave);
   - all sound is made by the browser itself (Web Audio): no files, works without the internet. */
(function () {
  'use strict';
  if (!window.KJTGames || window.KJTBig) return;
  var K = window.KJTGames.kit, el = K.el, L = (window.KJT_BIG_TEXT || {})[K.lang] || {};
  /* a text in the page's language; {0} {1} are filled in after */
  function T(s) {
    var a = arguments, x = L[s] || K.T(s);
    return x.replace(/\{(\d)\}/g, function (m, i) { return a[+i + 1] == null ? m : a[+i + 1]; });
  }
  function muted() { return !!(window.KJTSound && window.KJTSound.muted && window.KJTSound.muted()); }

  /* ---------------- sound ---------------- */
  function Sounds() {
    var AC = window.AudioContext || window.webkitAudioContext, c = null, out = null, wet = null, buf = null, loops = {}, last = {}, music = null, me = this;
    function on() {
      if (c || !AC) { if (c && c.state === 'suspended') c.resume(); return c; }
      try {
        c = new AC(); out = c.createGain(); out.gain.value = muted() ? 0 : .8;
        var comp = c.createDynamicsCompressor(); out.connect(comp); comp.connect(c.destination);
        var n = c.sampleRate * 2.6, im = c.createBuffer(2, n, c.sampleRate);
        for (var h = 0; h < 2; h++) { var d = im.getChannelData(h); for (var i = 0; i < n; i++) d[i] = (Math.random() * 2 - 1) * Math.pow(1 - i / n, 3); }
        var cv = c.createConvolver(); cv.buffer = im; wet = c.createGain(); wet.gain.value = .35; wet.connect(cv); cv.connect(out);
        buf = c.createBuffer(1, c.sampleRate * 4, c.sampleRate); var b = buf.getChannelData(0); for (i = 0; i < b.length; i++) b[i] = Math.random() * 2 - 1;
      } catch (e) { c = null; }
      return c;
    }
    function env(g, t, a, v, d) { g.gain.setValueAtTime(.0001, t); g.gain.exponentialRampToValueAtTime(v, t + a); g.gain.exponentialRampToValueAtTime(.0001, t + a + d); }
    function tone(f, at, d, type, v, to, far, a) {
      var o = c.createOscillator(), g = c.createGain(), t = c.currentTime + at; o.type = type || 'sine'; o.frequency.setValueAtTime(f, t); if (to) o.frequency.exponentialRampToValueAtTime(to, t + d);
      env(g, t, a || .01, v, d); o.connect(g); g.connect(out); if (far) g.connect(wet); o.start(t); o.stop(t + d + (a || .01) + .05);
    }
    function hiss(at, d, v, type, f, q, to, far, a) {
      var s = c.createBufferSource(), fl = c.createBiquadFilter(), g = c.createGain(), t = c.currentTime + at; s.buffer = buf; s.loop = true; fl.type = type; fl.frequency.setValueAtTime(f, t); fl.Q.value = q; if (to) fl.frequency.exponentialRampToValueAtTime(to, t + d);
      env(g, t, a || .01, v, d); s.connect(fl); fl.connect(g); g.connect(out); if (far) g.connect(wet); s.start(t, Math.random() * 3); s.stop(t + d + (a || .01) + .05);
    }
    /* a plucked string (for the lyre): bright at first, then soft */
    function pluck(f, at, v) { [1, 2, 3, 4].forEach(function (h, i) { tone(f * h * (1 + i * .0009), at, 1.9 / h, i ? 'sine' : 'triangle', v / (h * h * .8), 0, true, .004); }); }
    var ONE = {
      tick: function () { tone(880, 0, .07, 'sine', .07); },
      fix: function () { tone(740, 0, .09, 'sine', .08); tone(1110, .07, .16, 'sine', .08, 0, true); },
      /* a voice far away on the radio: only its rhythm */
      radio: function () { hiss(0, .05, .05, 'bandpass', 1900, 3); for (var i = 0, t = .06; i < 6; i++) { var d = .05 + Math.random() * .08; hiss(t, d, .045, 'bandpass', 700 + Math.random() * 900, 7); tone(150 + Math.random() * 70, t, d, 'sawtooth', .012); t += d + .02; } hiss(t, .06, .05, 'bandpass', 2300, 3); },
      tyre: function () { hiss(0, .16, .13, 'bandpass', 1500, 6, 900); hiss(.03, .5, .07, 'lowpass', 320, .7, 120); },
      roar: function () { hiss(0, 2.6, .16, 'lowpass', 300, .6, 1300, true, 1.1); tone(95, 0, 2.4, 'sawtooth', .018, 210, false, .9); },
      alarm: function () { [0, .2, .4].forEach(function (t) { tone(620, t, .13, 'triangle', .13); tone(930, t, .13, 'sine', .05); }); },
      medic: function () { [0, .26, .52].forEach(function (t, i) { tone(i % 2 ? 660 : 880, t, .22, 'sine', .09, 0, true); }); },
      wind: function () { hiss(0, 1.8, .1, 'bandpass', 380, 1.2, 760, true, .7); },
      good: function () { [523, 659, 784].forEach(function (f, i) { pluck(f, i * .09, .09); }); },
      win: function () { [392, 494, 587, 784, 988].forEach(function (f, i) { pluck(f, i * .13, .12); }); pluck(196, 0, .14); pluck(392, .8, .1); },
      sad: function () { pluck(330, 0, .1); pluck(294, .25, .1); pluck(247, .5, .1); },
      hit: function () { hiss(0, .3, .3, 'lowpass', 420, .8, 90); tone(110, 0, .25, 'triangle', .2, 55); hiss(.06, .4, .08, 'highpass', 1800, .6); },
      splash: function () { hiss(0, .7, .15, 'bandpass', 900, .7, 2200, true, .05); hiss(.1, .8, .08, 'highpass', 2600, .5, 1400, false, .08); },
      creak: function () { var f = 85 + Math.random() * 50; tone(f, 0, .5, 'sawtooth', .02, f * 1.35, true, .12); hiss(0, .4, .015, 'bandpass', 600, 12, 760, false, .1); },
      gull: function () { [0, .28, .52].forEach(function (t, i) { tone(1350 - i * 90, t, .2, 'triangle', .02, 950 - i * 60, true, .04); }); },
      thunder: function () { hiss(.05, 2.8, .5, 'lowpass', 190, .7, 50, true, .04); hiss(0, .25, .16, 'lowpass', 1500, .5, 200); },
      bell: function () { [1, 2.02, 2.98, 4.1].forEach(function (h, i) { tone(330 * h, 0, 2.6 / (i + 1), 'sine', .11 / (i + 1), 0, true); }); },
      dolphin: function () { tone(1900, 0, .16, 'sine', .03, 3300, true); tone(2300, .18, .2, 'sine', .03, 3600, true); },
      letter: function () { [659, 784, 988, 1319].forEach(function (f, i) { pluck(f, i * .11, .07); }); hiss(0, .3, .02, 'highpass', 3000, .5); }
    };
    this.play = function (n, gap) { if (muted() || !on() || !ONE[n]) return; var t = c.currentTime; if (last[n] && t - last[n] < (gap || 0)) return; last[n] = t; try { ONE[n](); } catch (e) {} };
    /* sounds that go on: the sea, the wind, the rain, the engines */
    var KIND = { sea: ['lowpass', 520, .6, .13, .35], wind: ['bandpass', 420, .9, .23, .3], rain: ['highpass', 1500, .3, 0, .11], jet: ['lowpass', 260, .5, .1, .3], rotor: ['lowpass', 190, 1, 9.5, .34] };
    this.loop = function (n, v) {
      if (!on()) return; var x = loops[n], k = KIND[n];
      if (!x) {
        if (!v) return; var s = c.createBufferSource(), f = c.createBiquadFilter(), g = c.createGain(), sw = c.createGain(); s.buffer = buf; s.loop = true; f.type = k[0]; f.frequency.value = k[1]; f.Q.value = k[2]; g.gain.value = .0001; sw.gain.value = 1;
        s.connect(f); f.connect(sw); sw.connect(g); g.connect(out); var o = null;
        if (k[3]) { o = c.createOscillator(); var og = c.createGain(); o.frequency.value = k[3]; og.gain.value = n === 'rotor' ? .7 : .4; o.connect(og); og.connect(sw.gain); o.start(); }
        s.start(0, Math.random() * 3); x = loops[n] = { g: g, s: s, o: o };
      }
      x.g.gain.setTargetAtTime(Math.max(.0001, v * k[4]), c.currentTime, .4);
    };
    this.quiet = function () { Object.keys(loops).forEach(function (n) { loops[n].g.gain.setTargetAtTime(.0001, c.currentTime, .15); }); };
    /* a calm tune that is never the same twice: slow broken chords on a lyre */
    this.music = function (scale, slow, vol) {
      me.still(); if (!AC) return; var i = 0, root = 0, roots = [0, 3, 4, 2, 5, 3];
      function note(k) { var n = scale.length - 1, o = Math.floor(k / n); return scale[((k % n) + n) % n] * Math.pow(2, o); }
      music = setInterval(function () {
        if (muted() || !on() || document.hidden) return; if (i % 8 === 0) { root = roots[(i / 8 | 0) % roots.length]; pluck(note(root) / 2, 0, vol * 1.3); }
        if (Math.random() < .72) pluck(note(root + [0, 2, 4, 6, 7, 4, 2, 5][i % 8] + (Math.random() < .15 ? 7 : 0)), Math.random() * .03, vol * (.6 + .4 * Math.random())); i++;
      }, slow);
    };
    this.still = function () { if (music) clearInterval(music); music = null; };
    this.wake = function () { on(); if (c && out) out.gain.setTargetAtTime(muted() ? 0 : .8, c.currentTime, .05); };
    this.close = function () { me.still(); if (c) { try { c.close(); } catch (e) {} } c = null; loops = {}; };
  }

  /* ---------------- the frame ---------------- */
  var CSS = '.kbig{position:fixed;inset:0;z-index:2147483000;background:#12283a;color:#1b2733;font:500 17px/1.45 system-ui,"Noto Sans",sans-serif;overflow:hidden;-webkit-user-select:none;user-select:none;-webkit-tap-highlight-color:transparent}'
    + '.kbig *{box-sizing:border-box}.kbig canvas{position:absolute;inset:0;width:100%;height:100%;touch-action:none;display:block}'
    + '.kbig__btn{position:absolute;top:calc(10px + env(safe-area-inset-top));inset-inline-end:calc(10px + env(safe-area-inset-right));width:44px;height:44px;border:0;border-radius:50%;background:rgba(16,28,40,.34);color:#fff;font-size:20px;line-height:1;cursor:pointer;z-index:3;padding:0;opacity:.75}.kbig__btn:hover,.kbig__btn:focus-visible{opacity:1;background:rgba(16,28,40,.7)}'
    + '.kbig__say{position:absolute;left:50%;bottom:calc(22px + env(safe-area-inset-bottom));transform:translateX(-50%);width:max-content;max-width:min(92%,34rem);padding:.6rem 1rem;border-radius:1rem;background:rgba(255,253,247,.94);text-align:center;font-weight:600;pointer-events:none;opacity:0;transition:opacity .35s;z-index:2}.kbig__say.on{opacity:1}'
    + '.kbig__over{position:absolute;inset:0;z-index:4;overflow:auto;display:flex;padding:18px;background:rgba(8,18,28,.5)}.kbig__card{margin:auto;width:100%;max-width:30rem;background:#fffdf8;border-radius:26px;overflow:hidden;box-shadow:0 24px 70px rgba(0,0,0,.4)}.kbig__in{padding:22px;display:grid;gap:12px;text-align:center}'
    + '.kbig h2,.kbig h3,.kbig p{margin:0;color:inherit}.kbig h2{font:700 26px/1.2 Georgia,"Noto Serif",serif}.kbig h3{font:700 19px/1.25 Georgia,"Noto Serif",serif}.kbig small{color:#5c6873;font-size:15px}'
    + '.kbig__b{display:block;width:100%;min-height:50px;padding:.6rem 1rem;border:0;border-radius:16px;background:#1f5f8b;color:#fff;font-family:inherit;font-size:17px;font-weight:700;line-height:1.25;cursor:pointer}.kbig__b--q{background:#e8eef2;color:#1b2733}.kbig__b:disabled{opacity:.45;cursor:default}.kbig__b:focus-visible,.kbig__pick:focus-visible{outline:3px solid #f2c14e;outline-offset:2px}'
    + '.kbig__home{position:absolute;inset:0;overflow:auto;background:linear-gradient(#eef5f8,#fbf7ec);padding:calc(16px + env(safe-area-inset-top)) 16px 34px}.kbig__home>div{max-width:62rem;margin:auto;display:grid;gap:14px}.kbig__top{display:flex;gap:12px;align-items:center}.kbig__top h2{flex:1}.kbig__top button{width:46px;height:46px;border:0;border-radius:14px;background:#fff;font-size:20px;cursor:pointer;box-shadow:0 2px 8px rgba(20,40,60,.14);color:#1b2733}'
    + '.kbig__grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(min(15rem,44vw),1fr));gap:14px}.kbig__pick{padding:0;border:0;border-radius:20px;overflow:hidden;background:#fff;box-shadow:0 4px 16px rgba(20,40,60,.13);text-align:start;cursor:pointer;font:inherit;color:inherit;display:flex;flex-direction:column}.kbig__pick:disabled{opacity:.5;cursor:default}.kbig__pick canvas{position:static;width:100%;height:auto;aspect-ratio:16/9;touch-action:auto}.kbig__pick span{display:block;padding:10px 12px 12px}.kbig__pick b{display:block;font-size:17px}.kbig__pick small{display:block;font-size:14px}.kbig__stars{color:#d99a16;letter-spacing:2px;font-size:19px}'
    + '.kbig__verse{padding:12px 14px;border-radius:14px;background:#f4eddc;font-style:italic}.kbig__verse b{display:block;margin-top:4px;font-style:normal;font-size:15px}.kbig__row{display:grid;grid-template-columns:1fr 1fr;gap:10px}.kbig__letters{display:grid;gap:10px;text-align:start}';
  function stars(n) { return el('span', { class: 'kbig__stars', role: 'img', 'aria-label': n + '/3', text: '★★★'.slice(0, n) + '☆☆☆'.slice(n) }); }
  function button(text, fn, quiet) { return el('button', { type: 'button', class: 'kbig__b' + (quiet ? ' kbig__b--q' : ''), text: text, onclick: fn }); }

  /* open(): the empty full screen. F.home(nodes) shows a page to choose from; F.play(game) starts a game. */
  function open(title) {
    if (!document.getElementById('kbig-css')) document.head.appendChild(el('style', { id: 'kbig-css', text: CSS }));
    var root = el('div', { class: 'kbig', role: 'dialog', 'aria-label': title, 'data-kjt-notr': '1' }), S = new Sounds(), game = null, id = 0, prev = 0, over = null, sayT = 0, closed = false;
    if (/^(ar|ur|fa)$/.test(K.lang)) root.dir = 'rtl'; else root.dir = 'ltr';
    document.body.appendChild(root); var was = document.documentElement.style.overflow; document.documentElement.style.overflow = 'hidden';
    try { if (!window.webkit && root.requestFullscreen && window.top === window) root.requestFullscreen({ navigationUI: 'hide' }).catch(function () {}); } catch (e) {}
    var F = { root: root, S: S, T: T, el: el, stars: stars, button: button, title: title };
    function clear() { stop(); root.innerHTML = ''; over = null; }
    function stop() { cancelAnimationFrame(id); if (game && game.end) game.end(); game = null; S.quiet(); S.still(); }
    F.close = function () { if (closed) return; closed = true; stop(); S.close(); document.documentElement.style.overflow = was; window.removeEventListener('keydown', key); window.removeEventListener('resize', size); document.removeEventListener('visibilitychange', hid); if (document.fullscreenElement) document.exitFullscreen().catch(function () {}); root.remove(); };
    F.leave = function () { F.close(); K.menu(); };
    function key(e) { if (e.key === 'Escape' || e.key === 'p' || e.key === 'P') { if (game && !game.over) { e.preventDefault(); over ? go() : menu(); } } else if (game && game.key && !over) { if (game.key(e)) e.preventDefault(); } }
    function hid() { if (document.hidden && game && !game.over && !over) menu(); }
    window.addEventListener('keydown', key); window.addEventListener('resize', size); document.addEventListener('visibilitychange', hid);
    function size() {
      if (!game) return; var cv = game.cv, w = root.clientWidth, h = root.clientHeight, d = Math.min(2, window.devicePixelRatio || 1);
      if (cv.width !== Math.round(w * d) || cv.height !== Math.round(h * d)) { cv.width = Math.round(w * d); cv.height = Math.round(h * d); }
      game.w = w; game.h = h; game.d = d; if (game.size) game.size(w, h, d);
    }
    function frame(t) {
      if (closed || !game) return; id = requestAnimationFrame(frame); var dt = Math.min(.1, (t - prev) / 1000 || 0); prev = t;
      if (!over && !game.over) game.step(dt * (game.fast ? 2.2 : 1)); if (!game) return; var g = game.g; g.setTransform(game.d, 0, 0, game.d, 0, 0); game.draw(g);
    }
    F.say = function (text, secs) { var s = root.querySelector('.kbig__say'); if (!s) return; s.textContent = text; s.classList.add('on'); clearTimeout(sayT); sayT = setTimeout(function () { s.classList.remove('on'); }, (secs || 4) * 1000); };
    F.card = function (nodes, pic) { if (over) over.remove(); over = el('div', { class: 'kbig__over' }, [el('div', { class: 'kbig__card' }, [pic || null, el('div', { class: 'kbig__in' }, nodes)])]); root.appendChild(over); var b = over.querySelector('button'); if (b) b.focus({ preventScroll: true }); return over; };
    function go() { if (over) over.remove(); over = null; prev = performance.now(); S.wake(); }
    function sndText() { return (muted() ? '🔇 ' : '🔊 ') + T(muted() ? 'Sound is off' : 'Sound is on'); }
    function sndBtn() { return el('button', { type: 'button', class: 'kbig__b kbig__b--q', text: sndText(), onclick: function () { if (window.KJTSound) window.KJTSound.toggle(); S.wake(); this.textContent = sndText(); } }); }
    /* the one button of the game: it stops the game and shows all the others */
    function menu() {
      S.quiet(); var g = game;
      F.card([el('h2', { text: g.name || title }), g.about ? el('p', {}, [el('small', { text: g.about() })]) : null, button('▶ ' + T('Go on'), go),
        el('div', { class: 'kbig__row' }, [g.canFast ? el('button', { type: 'button', class: 'kbig__b kbig__b--q', text: g.fast ? '▶ ' + T('Normal speed') : '⏩ ' + T('Faster'), onclick: function () { g.fast = !g.fast; go(); } }) : null, sndBtn()].filter(Boolean)),
        g.help ? el('p', {}, [el('small', { text: g.help })]) : null, button('↻ ' + T('Start again'), function () { F.play(g.again()); }, true), button(g.back, function () { F.home(); }, true)].filter(Boolean));
    }
    F.play = function (make) {
      clear(); var cv = el('canvas', { 'aria-label': title }); root.appendChild(cv);
      root.appendChild(el('button', { type: 'button', class: 'kbig__btn', 'aria-label': T('Show the buttons'), title: T('Show the buttons'), text: '☰', onclick: function () { if (game && !game.over) menu(); } }));
      root.appendChild(el('p', { class: 'kbig__say', role: 'status' }));
      game = window.KJTBig.playing = make; game.cv = cv; game.g = cv.getContext('2d'); size(); S.wake();
      function at(e) { var r = cv.getBoundingClientRect(); return [e.clientX - r.left, e.clientY - r.top]; }
      cv.addEventListener('pointerdown', function (e) { if (!game || over || game.over) return; e.preventDefault(); S.wake(); try { cv.setPointerCapture(e.pointerId); } catch (x) {} game.down(at(e), e.pointerId); });
      cv.addEventListener('pointermove', function (e) { if (game && !over && !game.over) game.move(at(e), e.pointerId); });
      ['pointerup', 'pointercancel'].forEach(function (n) { cv.addEventListener(n, function (e) { if (game && game.up) game.up(e.pointerId); }); });
      if (game.start) game.start(); prev = performance.now(); id = requestAnimationFrame(frame);
    };
    F.page = function (nodes, back) {
      clear(); root.appendChild(el('div', { class: 'kbig__home' }, [el('div', {}, [el('div', { class: 'kbig__top' }, [
        el('button', { type: 'button', 'aria-label': T('Back'), text: /^(ar|ur|fa)$/.test(K.lang) ? '→' : '←', onclick: back || F.leave }), el('h2', { text: title }),
        el('button', { type: 'button', 'aria-label': T('Sound on or off'), text: muted() ? '🔇' : '🔊', onclick: function () { if (window.KJTSound) window.KJTSound.toggle(); this.textContent = muted() ? '🔇' : '🔊'; S.wake(); } })])].concat(nodes))]));
    };
    F.game = function () { return game; };
    F.resume = go;
    K.onLeave(F.close);
    return F;
  }
  /* a trophy of the shelf: bronze, silver, gold */
  function trophy(id, n, all, three) { if (n >= 3) K.award(id, 'easy'); if (n >= all) K.award(id, 'medium'); if (three >= all) K.award(id, 'hard'); }
  var here = (document.currentScript && document.currentScript.src || '').replace(/games-big\.js.*$/, '');
  if (!here) { var sc = document.querySelector('script[src*="kids-games/games.js"]'); here = sc ? sc.src.replace(/games\.js.*$/, '') : ''; }
  window.KJTBig = { open: open, T: T, stars: stars, trophy: trophy, base: here + 'big/', text: L };
})();
