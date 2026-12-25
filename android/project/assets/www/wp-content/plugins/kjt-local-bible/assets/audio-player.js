/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Local Bible - the reader plays our own audio Bible (4.20.0)
   When the chapter on the screen has audio (made in KJT > Audio Bible), the player
   under "Listen" plays it. While it plays, the verse being read is highlighted and
   kept in view (unless you are scrolling yourself), and at the end of the chapter
   the next one follows ("Keep listening", remembered on this device). */
/* 4.50.0: in the Bible Corner app (2.1 and later) the phone's own voice reads aloud: the app's window has no voice of
   its own, so "Read aloud" (the Bible) and Listen (the Church Fathers) speak through the app (Android's text-to-speech). */
(function () {
  var K = window.KJTApp; if (!K || !K.ttsSpeak || window.__kjtTts) return;
  var list = null, cbs = {}, cur = null, n = 0, ls = [], S;
  function voices() {
    if (list) return list;
    try { var a = JSON.parse(K.ttsVoices() || '[]'); if (a.length) list = a.map(function (v) { return { name: v.n, lang: v.l, localService: !!v.o, default: !!v.d, voiceURI: v.n }; }); } catch (e) {}
    return list || [];
  }
  function fire(u, k, ev) { var f = u && u[k]; if (typeof f === 'function') try { f.call(u, ev || {}); } catch (e) {} }
  window.__kjtTts = function (ev, id, x) {
    if (ev === 'ready') { list = null; voices(); var e = { type: 'voiceschanged' }; if (typeof S.onvoiceschanged === 'function') try { S.onvoiceschanged(e); } catch (er) {} ls.forEach(function (f) { try { f(e); } catch (er) {} }); return; }
    var u = cbs[id]; if (!u) return;
    if (ev === 'start') { S.speaking = true; fire(u, 'onstart'); return; }
    delete cbs[id]; if (cur === u) { cur = null; S.speaking = false; }
    if (ev === 'end') fire(u, 'onend'); else fire(u, 'onerror', { error: x || 'synthesis-failed' });
  };
  function Utt(t) { this.text = t == null ? '' : String(t); this.lang = ''; this.voice = null; this.rate = 1; this.pitch = 1; this.volume = 1; }
  function say(u) { var id = 'u' + (++n); cbs[id] = u; cur = u; S.speaking = true; try { K.ttsSpeak(id, u.text, (u.voice && u.voice.lang) || u.lang || '', (u.voice && u.voice.name) || '', +u.rate || 1); } catch (e) { window.__kjtTts('error', id, 'synthesis-failed'); } }
  function quiet() { var was = cbs; cbs = {}; cur = null; S.speaking = false; try { K.ttsStop(); } catch (e) {} return was; }
  S = {
    speaking: false, paused: false, pending: false, onvoiceschanged: null,
    getVoices: voices,
    speak: function (u) { S.paused = false; say(u); },
    cancel: function () { var was = quiet(); S.paused = false; Object.keys(was).forEach(function (k) { setTimeout(function () { fire(was[k], 'onerror', { error: 'interrupted' }); }, 0); }); },
    pause: function () { if (!cur) return; var u = cur; quiet(); S.paused = true; S._held = u; },
    resume: function () { if (!S.paused) return; S.paused = false; var u = S._held; S._held = null; if (u) say(u); },
    addEventListener: function (t, f) { if (t === 'voiceschanged') ls.push(f); },
    removeEventListener: function (t, f) { ls = ls.filter(function (x) { return x !== f; }); }
  };
  try { Object.defineProperty(window, 'speechSynthesis', { value: S, configurable: true }); } catch (e) { window.speechSynthesis = S; }
  window.SpeechSynthesisUtterance = Utt;
  voices();
})();
(function () {
  'use strict';
  function start() {
    var root = document.querySelector('.kjtb'), A = window.KJTB_AUDIO; if (!root || !A) return;
    var $ = function (id) { return document.getElementById(id); };
    var player = $('kjtb-audio-player'), reader = $('kjtb-reader'), box = $('kjtb-audio'); if (!player || !reader || !box) return;
    var note = box.querySelector('.kjtb-audio-note'), noteText = note ? note.textContent : '';
    var T = function (x) { return window.KJTB_T ? window.KJTB_T(x) : x; };
    var idx = {}, cur = null, times = [], lastScroll = 0, autoplay = false, now = null, curV = 0, curBy = '';
    /* keep listening: on unless switched off */
    var keepKey = 'kjtb_audio_keep', keep = true; try { keep = localStorage.getItem(keepKey) !== '0'; } catch (e) {}
    var row = document.createElement('label'); row.className = 'kjtb-audio-keep'; row.hidden = true;
    var cb = document.createElement('input'); cb.type = 'checkbox'; cb.checked = keep;
    cb.addEventListener('change', function () { keep = cb.checked; try { localStorage.setItem(keepKey, keep ? '1' : '0'); } catch (e) {} });
    var lab = document.createElement('span'); lab.textContent = 'Keep listening (the next chapter follows)';
    row.appendChild(cb); row.appendChild(document.createTextNode(' ')); row.appendChild(lab);
    player.after(row);
    function get(params) { var u = new URL(A.ajax); u.search = new URLSearchParams(Object.assign({ action: 'kjtb_audio' }, params)); return fetch(u, { credentials: 'same-origin' }).then(function (r) { return r.json(); }).then(function (j) { if (!j || !j.success) throw new Error('none'); return j.data; }); }
    var trk = {}; /* 4.24.0: more than one recording of a Bible (e.g. reading only / with music) */
    function chaptersOf(tr) { if (!idx[tr]) idx[tr] = get({ tr: tr }).then(function (d) { trk[tr] = d.tracks || []; return d.chapters || {}; }).catch(function () { return {}; }); return idx[tr]; }
    /* 4.27.0: no choice made yet (null): the recording the site lists first (in English, the one with music) */
    var tkKey = 'kjtb_audio_track', tkWant = null; try { tkWant = localStorage.getItem(tkKey); } catch (e) {}
    var tkBox = document.createElement('label'); tkBox.className = 'kjtb-audio-track'; tkBox.hidden = true;
    var tkLab = document.createElement('span'); tkLab.textContent = T('Recording') + ' ';
    var tkSel = document.createElement('select'); tkBox.appendChild(tkLab); tkBox.appendChild(tkSel);
    player.before(tkBox);
    /* 4.27.0: playback speed of the recordings, remembered on this device (the pitch of the voice stays the same) */
    var RATES = ['0.7', '0.75', '0.8', '0.85', '0.9', '0.95', '1', '1.1', '1.2', '1.25', '1.35', '1.5'];
    var spBox = document.createElement('label'); spBox.className = 'kjtb-audio-speed'; spBox.hidden = true;
    var spLab = document.createElement('span'); spLab.textContent = T('Speed') + ' ';
    var spSel = document.createElement('select'); RATES.forEach(function (r) { var o = document.createElement('option'); o.value = r; o.textContent = (r === '1' ? '1× · ' + T('Normal') : r + '×'); spSel.appendChild(o); });
    var rate = '1'; try { rate = localStorage.getItem('kjtb_audio_rate') || '1'; } catch (e) {} if (RATES.indexOf(rate) < 0) rate = '1'; spSel.value = rate;
    spBox.appendChild(spLab); spBox.appendChild(spSel); tkBox.after(spBox);
    function applyRate() { var r = +spSel.value || 1; player.defaultPlaybackRate = r; player.playbackRate = r; try { player.preservesPitch = true; player.webkitPreservesPitch = true; } catch (e) {} }
    spSel.addEventListener('change', function () { try { localStorage.setItem('kjtb_audio_rate', spSel.value); } catch (e) {} applyRate(); });
    player.addEventListener('loadedmetadata', applyRate); player.addEventListener('play', function () { if (player.playbackRate !== (+spSel.value || 1)) applyRate(); });
    applyRate();
    tkSel.addEventListener('change', function () { tkWant = tkSel.value; try { localStorage.setItem(tkKey, tkWant); } catch (e) {} var was = !player.paused; cur = null; autoplay = was; load(); });
    /* 4.26.0: download what is playing: the chapter (MP3) or the whole book (ZIP) */
    var dl = document.createElement('p'); dl.className = 'kjtb-audio-dl'; dl.hidden = true;
    var dlCh = document.createElement('a'), dlBk = document.createElement('a'), dlLab = document.createElement('span');
    dlLab.textContent = '⬇ ' + T('Download') + ': '; dl.appendChild(dlLab); dl.appendChild(dlCh); dl.appendChild(document.createTextNode(' · ')); dl.appendChild(dlBk); row.after(dl);
    function mb(n) { return n > 0 ? ' (' + (n / 1048576).toFixed(n < 10485760 ? 1 : 0) + ' MB)' : ''; }
    function showDl(p, d, track) {
      var bsel = $('kjtb-book'), bname = bsel && bsel.selectedOptions && bsel.selectedOptions[0] ? bsel.selectedOptions[0].textContent : p.book;
      dlCh.href = d.url; dlCh.setAttribute('download', d.name || (p.book + ' ' + p.ch + '.mp3')); dlCh.textContent = T('This chapter') + ' (MP3' + mb(d.size).replace(' (', ', ').replace(')', '') + ')';
      var u = new URL(A.ajax); u.search = new URLSearchParams({ action: 'kjtb_audio_zip', tr: p.tr, book: p.book, track: track || '' }); dlBk.href = u.toString();
      dlBk.textContent = T('All of') + ' ' + bname + ' (ZIP)'; dl.hidden = false;
    }
    function trackFor(p) {
      var list = (trk[p.tr] || []).filter(function (t) { return ((t.chapters || {})[p.book] || []).some(function (c) { return +c === p.ch; }); });
      tkBox.hidden = list.length < 2;
      if (list.length > 1) { tkSel.innerHTML = ''; list.forEach(function (t) { var o = document.createElement('option'); o.value = t.id; o.textContent = T(t.label); tkSel.appendChild(o); }); }
      var t = list.filter(function (x) { return x.id === tkWant; })[0] || list[0]; if (t && list.length > 1) tkSel.value = t.id;
      return t ? t.id : '';
    }
    function place() { var tr = $('kjtb-translation'), b = $('kjtb-book'), c = $('kjtb-chapter'); return tr && b && c && b.value && c.value ? { tr: tr.value, book: b.value, ch: +c.value } : null; }
    var t0 = 0;
    function check() { clearTimeout(t0); t0 = setTimeout(load, 120); }
    function load() {
      var p = place(); if (!p) return;
      if (cur && cur.tr === p.tr && cur.book === p.book && cur.ch === p.ch && cur.track === tkWant) { mark(); return; }
      var was = (cur && !player.paused && !player.ended) || (tts.state && tts.state() === 'play');
      chaptersOf(p.tr).then(function (m) {
        var q = place(); if (!q || q.tr !== p.tr || q.book !== p.book || q.ch !== p.ch) return;
        if (!(m[p.book] || []).some(function (c) { return +c === p.ch; })) { tkBox.hidden = true; spBox.hidden = true; dl.hidden = true; tts.show(p, (was && !!cur) || wants(p)); if (cur) { cur = null; times = []; clear(); try { player.pause(); player.removeAttribute('src'); player.load(); } catch (e) {} } if (note) note.textContent = noteText; row.hidden = !tts.ok; return; }
        var track = trackFor(p); p.track = tkWant;
        return get({ tr: p.tr, book: p.book, ch: p.ch, track: track }).then(function (d) {
          var q2 = place(); if (!q2 || q2.ch !== p.ch || q2.book !== p.book) return;
          tts.hide(); spBox.hidden = false; showDl(p, d, track); cur = p; times = (d.v || []).map(function (x) { return [+x[0], +x[1]]; }); clear();
          player.src = d.url; player.preload = 'metadata';
          if (note) note.textContent = d.by ? T(d.by) : T('Read aloud by a computer voice, from the text on this page.'); row.hidden = false; /* 4.23.0: a human recording names its reader */
          curBy = d.by ? T(d.by) : ''; curV = 0; changed();
          if (wantRec(p)) autoplay = false; else if (was) autoplay = true;
          if (autoplay) { autoplay = false; var r = player.play(); if (r && r.catch) r.catch(function () {}); }
        }).catch(function () {
          /* 4.35.0: the recording of this chapter cannot be reached (no internet and not saved on this device):
             stop the chapter that was playing instead of carrying on with it, say why, and offer the device voice */
          var q3 = place(); if (!q3 || q3.ch !== p.ch || q3.book !== p.book) return;
          cur = null; times = []; clear(); try { player.pause(); player.removeAttribute('src'); player.load(); } catch (e) {}
          tkBox.hidden = true; spBox.hidden = true; dl.hidden = true; tts.show(p, false); row.hidden = false; curBy = ''; changed();
          if (note) {
            note.textContent = T('The recording of this book is not saved on this device.') + ' ';
            var go = document.createElement('button'); go.type = 'button'; go.className = 'kjtb-audio-offline'; go.textContent = T('Save it for listening without internet');
            go.addEventListener('click', function () { var s = document.querySelector('#kjtb-offline > summary'); if (s) { var d = s.parentNode; if (!d.open) s.click(); setTimeout(function () { var a = document.querySelector('.kjtb-offline-audio'); if (a) a.scrollIntoView({ block: 'start', behavior: 'smooth' }); }, 300); } });
            note.appendChild(go);
          }
        });
      }).catch(function () {});
    }
    /* ---------- 4.22.0: no recording yet: the device reads the chapter aloud (Web Speech) ----------
       In every language the device has a voice for; verse by verse, the verse being read highlighted, the next
       chapter following ("Keep listening"). Free, nothing sent anywhere by this site. A recording, when there
       is one for the chapter, is always used instead. */
    var tts = (function () {
      var S = window.speechSynthesis, ok = !!(S && window.SpeechSynthesisUtterance);
      var LC = { English: 'en', Arabic: 'ar', Greek: 'el', Russian: 'ru', Chinese: 'zh', Hindi: 'hi', Spanish: 'es', French: 'fr', Filipino: 'fil', Tagalog: 'fil', Amharic: 'am', Bengali: 'bn', Farsi: 'fa', Persian: 'fa', Hebrew: 'he', Japanese: 'ja', Kannada: 'kn', Korean: 'ko', Nepali: 'ne', Tamil: 'ta', Thai: 'th', Ukrainian: 'uk', Urdu: 'ur', Czech: 'cs', German: 'de', Hausa: 'ha', Croatian: 'hr', Indonesian: 'id', Italian: 'it', Swahili: 'sw', Dutch: 'nl', Polish: 'pl', Portuguese: 'pt', Romanian: 'ro', Serbian: 'sr', Vietnamese: 'vi', Turkish: 'tr' };
      var wrap = document.createElement('div'); wrap.className = 'kjtb-tts'; wrap.hidden = true;
      wrap.innerHTML = '<div class="kjtb-tts__row"><button type="button" class="kjtb-tts__play"></button><button type="button" class="kjtb-tts__stop"></button>'
        + '<label class="kjtb-tts__f"><span></span><select class="kjtb-tts__rate">' + ['0.7', '0.75', '0.8', '0.85', '0.9', '0.95', '1', '1.1', '1.2', '1.25', '1.35', '1.5'].map(function (r) { return '<option value="' + r + '"' + (r === '1' ? ' selected' : '') + '>' + r + '×</option>'; }).join('') + '</select></label>'
        + '<label class="kjtb-tts__f kjtb-tts__vf"><span></span><select class="kjtb-tts__voice"></select></label></div><p class="kjtb-tts__note"></p>';
      var play = wrap.querySelector('.kjtb-tts__play'), stopB = wrap.querySelector('.kjtb-tts__stop'), rate = wrap.querySelector('.kjtb-tts__rate'), vsel = wrap.querySelector('.kjtb-tts__voice'), vf = wrap.querySelector('.kjtb-tts__vf'), tnote = wrap.querySelector('.kjtb-tts__note');
      var labels = wrap.querySelectorAll('.kjtb-tts__f span'); labels[0].textContent = T('Speed'); labels[1].textContent = T('Voice');
      stopB.textContent = '■ ' + T('Stop');
      player.after(wrap);
      var lang = 'en', voices = [], queue = [], at = 0, state = 'idle', auto = false, place0 = null, gen = 0, errs = 0, away = false, phone = !!(window.matchMedia && matchMedia('(pointer: coarse)').matches);
      try { var r0 = localStorage.getItem('kjtb_tts_rate'); if (r0) rate.value = r0; if (!rate.value) rate.value = '1'; } catch (e) {}
      rate.addEventListener('change', function () { try { localStorage.setItem('kjtb_tts_rate', rate.value); } catch (e) {} if (state === 'play') { S.cancel(); speak(); } });
      vsel.addEventListener('change', function () { try { localStorage.setItem('kjtb_tts_voice_' + lang, vsel.value); } catch (e) {} if (state === 'play') { S.cancel(); speak(); } });
      function btn() { changed(); play.textContent = state === 'play' ? '⏸ ' + T('Pause') : '▶ ' + T(state === 'pause' ? 'Continue' : 'Read aloud'); stopB.disabled = state === 'idle'; }
      function score(v) { var n = v.name || ''; return (/natural|neural|premium|enhanced/i.test(n) ? 8 : 0) + (/online|google|siri/i.test(n) ? 4 : 0) + (v.localService ? 0 : 1) + (v.default ? 1 : 0); }
      function fill() {
        if (!ok) return;
        var all = S.getVoices() || [], codes = lang === 'fil' ? ['fil', 'tl'] : [lang];
        voices = all.filter(function (v) { var l = String(v.lang || '').toLowerCase().replace('_', '-'); return codes.some(function (c) { return l === c || l.indexOf(c + '-') === 0; }); }).sort(function (a, b) { return score(b) - score(a); });
        vsel.innerHTML = ''; voices.forEach(function (v, i) { var o = document.createElement('option'); o.value = v.name; o.textContent = v.name.replace(/^(Microsoft|Google)\s+/, '').replace(/\s*-\s*.*$/, '') + (v.lang ? ' (' + v.lang + ')' : ''); vsel.appendChild(o); });
        var keepV = null; try { keepV = localStorage.getItem('kjtb_tts_voice_' + lang); } catch (e) {}
        if (keepV && voices.some(function (v) { return v.name === keepV; })) vsel.value = keepV;
        vf.hidden = voices.length < 2;
        tnote.textContent = voices.length ? T('Read aloud by the voice of your device. How it sounds depends on your device and browser: Microsoft Edge and phones have the most natural voices.') : T('This device has no voice for this language. You can add one in the settings of your device (Speech, or Text-to-speech), or try another browser.');
        if (voices.length && phone) tnote.textContent += ' ' + T('On a phone, this voice stops when you open another app and carries on from the same verse when you come back. Recordings keep playing.');
        play.disabled = !voices.length; btn();
      }
      if (ok && S.addEventListener) S.addEventListener('voiceschanged', fill); else if (ok) S.onvoiceschanged = fill;
      function verses() { return [].slice.call(reader.querySelectorAll('p[data-v]')); }
      function text(p) { var c = p.cloneNode(true); c.querySelectorAll('sup,button,.kjtb-note').forEach(function (x) { x.remove(); }); return c.textContent.replace(/\s+/g, ' ').trim(); }
      function hl(p) { clear(); now = p; if (!p) return; p.classList.add('kjtb-now'); changed(); saveResume(); if (followOK()) { var r = p.getBoundingClientRect(); if (r.top < 80 || r.bottom > window.innerHeight - 40) p.scrollIntoView({ behavior: 'smooth', block: 'center' }); } }
      function speak() {
        var my = ++gen;
        if (at >= queue.length) { state = 'idle'; btn(); clear(); if (!sleepEnd() && keep) { var next = root.querySelector('.kjtb-verse-nav [data-kjtb-step="1"]'); if (next && !next.disabled) { auto = true; next.click(); } } return; }
        var p = queue[at], u = new SpeechSynthesisUtterance(text(p)), v = voices.filter(function (x) { return x.name === vsel.value; })[0] || voices[0];
        if (v) { u.voice = v; u.lang = v.lang; } else u.lang = lang;
        u.rate = +rate.value || 1;
        u.onend = function () { if (my !== gen || state !== 'play') return; if (phone && document.hidden) { away = true; return; } at++; speak(); };
        u.onerror = function (e) { if (my !== gen || state !== 'play') return; if (phone && document.hidden) { away = true; return; } if (e && /interrupted|canceled/.test(e.error)) return; if (++errs > 2) { state = 'idle'; errs = 0; btn(); clear(); return; } at++; speak(); };
        u.onstart = function () { errs = 0; if (my === gen) hl(p); };
        S.speak(u);
      }
      function start() {
        queue = verses(); if (!queue.length || !voices.length) { state = 'idle'; btn(); return; }
        var from = now && queue.indexOf(now) >= 0 ? queue.indexOf(now) : 0; at = from;
        S.cancel(); state = 'play'; btn(); speak();
      }
      play.addEventListener('click', function () {
        if (!ok) return;
        if (state === 'play') { state = 'pause'; S.pause(); btn(); /* some browsers do not pause: they stop */ setTimeout(function () { if (state === 'pause' && !S.speaking) gen++; }, 300); return; }
        if (state === 'pause') { state = 'play'; btn(); if (S.paused && S.speaking) S.resume(); else { S.cancel(); speak(); } return; }
        start();
      });
      stopB.addEventListener('click', function () { if (!ok) return; gen++; state = 'idle'; S.cancel(); clear(); at = 0; btn(); });
      window.addEventListener('beforeunload', function () { if (ok) S.cancel(); });
      /* 4.31.2: on phones the browser silences the device voice as soon as another app is opened (a website cannot
         prevent this; recordings are not affected). Back in the browser, it carries on from the verse it reached. */
      document.addEventListener('visibilitychange', function () {
        if (!ok || !phone) return;
        if (document.hidden) { if (state === 'play') away = true; return; }
        if (away && state === 'play') { away = false; gen++; S.cancel(); setTimeout(function () { if (state === 'play' && !document.hidden) { queue = verses(); if (at >= queue.length) at = Math.max(0, queue.length - 1); speak(); } }, 300); }
        away = false;
      });
      return {
        ok: ok,
        state: function () { return state; },
        toggle: function () { if (ok && !play.disabled) play.click(); },
        stop: function () { if (ok) stopB.click(); },
        from: function (p) { if (!ok || play.disabled) return; queue = verses(); at = Math.max(0, queue.indexOf(p)); gen++; S.cancel(); state = 'play'; btn(); speak(); },
        step: function (d) { if (!ok || state === 'idle') return; queue = verses(); var i = now && queue.indexOf(now) >= 0 ? queue.indexOf(now) : at; at = Math.max(0, Math.min(queue.length - 1, i + d)); gen++; S.cancel(); state = 'play'; btn(); speak(); },
        pos: function () { return [at, queue.length]; },
        rate: function (r) { if (r == null) return rate.value; if ([].some.call(rate.options, function (o) { return o.value === r; })) { rate.value = r; rate.dispatchEvent(new Event('change')); } },
        can: function () { return ok && !play.disabled; },
        show: function (p, go) {
          var vv = (window.KJTB && KJTB.versions && KJTB.versions[p.tr]) || [];
          var nl = LC[vv[0]] || 'en', same = place0 && place0.tr === p.tr && place0.book === p.book && place0.ch === p.ch;
          if (!same && state !== 'idle') { if (state === 'play') auto = true; gen++; S.cancel(); state = 'idle'; clear(); }
          if (go) auto = true;
          place0 = p; lang = nl; wrap.hidden = !ok; player.hidden = ok; if (note) note.hidden = ok;
          if (!ok) return; fill();
          if (auto) { auto = false; setTimeout(function () { if (!wantTts()) start(); }, 400); }
        },
        hide: function () { if (state !== 'idle' && ok) { gen++; S.cancel(); state = 'idle'; } wrap.hidden = true; player.hidden = false; if (note) note.hidden = false; }
      };
    })();
    function clear() { if (now) now.classList.remove('kjtb-now'); now = null; }
    /* the verse being read */
    function mark() {
      if (!cur || !times.length || player.paused && player.currentTime === 0) return;
      var t = player.currentTime + 0.15, v = 0;
      for (var i = 0; i < times.length; i++) { if (times[i][1] <= t) v = times[i][0]; else break; }
      if (v !== curV) { curV = v; changed(); }
      var el = v ? reader.querySelector('p[data-v="' + v + '"][data-c="' + cur.ch + '"]') : null;
      if (el === now) return; clear(); now = el; if (!el) return;
      el.classList.add('kjtb-now');
      if (!player.paused && followOK()) { var r = el.getBoundingClientRect(); if (r.top < 80 || r.bottom > window.innerHeight - 40) el.scrollIntoView({ behavior: 'smooth', block: 'center' }); }
    }
    player.addEventListener('timeupdate', mark);
    player.addEventListener('seeked', mark);
    player.addEventListener('ended', function () {
      clear(); if (sleepEnd() || !keep) { dropResume(); changed(); return; }
      var next = root.querySelector('.kjtb-verse-nav [data-kjtb-step="1"]'); if (!next || next.disabled) return;
      autoplay = true; next.click();
    });
    ['wheel', 'touchmove', 'keydown'].forEach(function (e) { window.addEventListener(e, function (ev) { lastScroll = Date.now(); if (e === 'keydown' && !/^(Arrow|Page|Home|End| )/.test(ev.key || '')) return; if (playing()) awayUntil = Date.now() + 30000; }, { passive: true }); });

    /* ---------- 4.31.0: the Listen tab ----------
       The player lives in the side window ("Listen" tab). It never stops because the window closes or another
       tab is chosen; while it is out of sight a slim bar at the bottom of the screen keeps it at hand. The verse
       being read glows and the page follows it (unless the visitor scrolls away: then "Back to the verse");
       the next chapter follows by itself; a sleep timer; the chapters of the book to jump to; the phone's lock
       screen and earphone buttons; and on the next visit, "Continue" where you stopped. */
    var KEYF = 'kjtb_audio_follow', follow = true; try { follow = localStorage.getItem(KEYF) !== '0'; } catch (e) {}
    var awayUntil = 0, used = false, offer = null, want = null, sleep = 'off', sleepAt = 0;
    function followOK() { return follow && Date.now() > awayUntil; }
    function playing() { return cur ? (!player.paused && !player.ended) : (tts.state && tts.state() === 'play'); }
    function refName() { var b = $('kjtb-book'), c = $('kjtb-chapter'), o = b && b.selectedOptions && b.selectedOptions[0]; return (o ? o.textContent : '') + (c && c.value ? ' ' + c.value : ''); }
    function verseNow() { return cur ? curV : (now ? +now.dataset.v : 0); }
    function fmt(x) { x = Math.max(0, Math.floor(x || 0)); return Math.floor(x / 60) + ':' + ('0' + x % 60).slice(-2); }
    function svg(d) { return '<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="' + d + '" fill="currentColor"/></svg>'; }
    var I = { play: 'M8 5v14l11-7z', pause: 'M7 5h4v14H7zM13 5h4v14h-4z', prevCh: 'M6 6h2v12H6zM9.5 12L18 18V6z', nextCh: 'M16 6h2v12h-2zM6 18l8.5-6L6 6z', prevV: 'M11 18V6l-8.5 6zm.5-6l8.5 6V6z', nextV: 'M4 18l8.5-6L4 6zm9-12v12l8.5-6z', up: 'M7.4 15.4L12 10.8l4.6 4.6L18 14l-6-6-6 6z', moon: 'M12.3 2a9 9 0 1 0 9.7 11.7A7 7 0 0 1 12.3 2z', down: 'M7.4 8.6L12 13.2l4.6-4.6L18 10l-6 6-6-6z' };
    var LB = { prevCh: 'Previous chapter', prevV: 'Previous verse', nextV: 'Next verse', nextCh: 'Next chapter' };
    function ctlBtn(k) { return '<button type="button" class="kjtb-lis__b" data-k="' + k + '" aria-label="' + T(LB[k]) + '" title="' + T(LB[k]) + '">' + svg(I[k]) + '</button>'; }
    var lis = document.createElement('div'); lis.className = 'kjtb-lis';
    lis.innerHTML = '<div class="kjtb-lis__now"><span class="kjtb-lis__eq" aria-hidden="true"><i></i><i></i><i></i><i></i></span><span class="kjtb-lis__name"><strong class="kjtb-lis__t"></strong><small class="kjtb-lis__v" aria-live="polite"></small></span></div>'
      + '<div class="kjtb-lis__prog"><input type="range" class="kjtb-lis__seek" min="0" max="1000" step="1" value="0" aria-label="' + T('Position') + '"><span class="kjtb-lis__time"></span></div>'
      + '<div class="kjtb-lis__ctl">' + ctlBtn('prevCh') + ctlBtn('prevV') + '<button type="button" class="kjtb-lis__pp"></button>' + ctlBtn('nextV') + ctlBtn('nextCh') + '</div>'
      + '<div class="kjtb-lis__opts"><div class="kjtb-lis__row kjtb-lis__speed"><span class="kjtb-lis__lab">' + T('Speed') + '</span><span class="kjtb-lis__chips"></span></div>'
      + '<div class="kjtb-lis__row kjtb-lis__sleep"><span class="kjtb-lis__lab">' + svg(I.moon) + T('Sleep timer') + '</span><span class="kjtb-lis__chips"></span></div>'
      + '<div class="kjtb-lis__row kjtb-lis__sw"></div></div>'
      + '<div class="kjtb-lis__mark"><button type="button" class="kjtb-lis__mk"></button></div>'
      + '<div class="kjtb-lis__chs"><label class="kjtb-lis__bk"><span class="kjtb-lis__lab">' + T('Book') + '</span><select class="kjtb-lis__book" aria-label="' + T('Book') + '"></select></label><span class="kjtb-lis__lab">' + T('Chapters') + '</span><div class="kjtb-lis__grid" role="list"></div></div>';
    var ref0 = $('kjtb-audio-ref'); (ref0 || box.firstChild).after(lis);
    box.classList.add('kjtb-lis-on');
    var Q = function (c) { return lis.querySelector(c); };
    var pp = Q('.kjtb-lis__pp'), seek = Q('.kjtb-lis__seek'), grid = Q('.kjtb-lis__grid');
    /* speed */
    var SP = ['0.75', '0.8', '0.9', '1', '1.1', '1.25', '1.5'], spC = Q('.kjtb-lis__speed .kjtb-lis__chips');
    SP.forEach(function (r) { var b = document.createElement('button'); b.type = 'button'; b.className = 'kjtb-chip'; b.dataset.r = r; b.textContent = r + '×'; spC.appendChild(b); });
    spC.addEventListener('click', function (e) { var b = e.target.closest('[data-r]'); if (!b) return; spSel.value = b.dataset.r; spSel.dispatchEvent(new Event('change')); tts.rate(b.dataset.r); render(); });
    /* sleep timer */
    var SL = [['off', T('Off')], ['chapter', T('End of chapter')], ['15', '15 ' + T('min')], ['30', '30 ' + T('min')], ['60', '60 ' + T('min')]], slC = Q('.kjtb-lis__sleep .kjtb-lis__chips');
    SL.forEach(function (x) { var b = document.createElement('button'); b.type = 'button'; b.className = 'kjtb-chip'; b.dataset.s = x[0]; b.textContent = x[1]; slC.appendChild(b); });
    slC.addEventListener('click', function (e) { var b = e.target.closest('[data-s]'); if (b) setSleep(b.dataset.s); });
    function setSleep(m) { sleep = m; sleepAt = +m > 0 ? Date.now() + m * 60000 : 0; render(); }
    function sleepEnd() { if (sleep !== 'chapter') return false; setSleep('off'); return true; }
    function fadeStop() {
      if (cur && !player.paused) { var v0 = player.volume, k = 0, f = setInterval(function () { k++; player.volume = Math.max(0, v0 * (1 - k / 20)); if (k >= 20) { clearInterval(f); player.pause(); player.volume = v0; } }, 150); }
      else if (tts.state() === 'play') tts.toggle();
    }
    /* switches: keep listening, follow along */
    var swBox = Q('.kjtb-lis__sw');
    function sw(label, on, fn) { var l = document.createElement('label'); l.className = 'kjtb-switch'; var i = document.createElement('input'); i.type = 'checkbox'; i.checked = on; i.addEventListener('change', function () { fn(i.checked); }); var k = document.createElement('span'); k.className = 'kjtb-switch__k'; k.setAttribute('aria-hidden', 'true'); var t = document.createElement('span'); t.textContent = label; l.appendChild(i); l.appendChild(k); l.appendChild(t); swBox.appendChild(l); return i; }
    sw(T('Keep listening'), keep, function (v) { keep = v; cb.checked = v; try { localStorage.setItem(keepKey, v ? '1' : '0'); } catch (e) {} });
    sw(T('Follow along'), follow, function (v) { follow = v; awayUntil = 0; try { localStorage.setItem(KEYF, v ? '1' : '0'); } catch (e) {} render(); });
    /* controls */
    function toggle() { offer = null; if (cur) { if (player.paused || player.ended) { var r = player.play(); if (r && r.catch) r.catch(function () {}); } else player.pause(); } else tts.toggle(); render(); }
    function stepCh(d) { var b = root.querySelector('.kjtb-verse-nav [data-kjtb-step="' + d + '"]'); if (b && !b.disabled) b.click(); }
    function stepV(d) {
      if (!cur) { tts.step(d); return; }
      if (!times.length) { player.currentTime = Math.max(0, player.currentTime + d * 10); return; }
      var i = 0; for (var k = 0; k < times.length; k++) if (times[k][0] === curV) i = k;
      if (d < 0 && player.currentTime - times[i][1] > 2) d = 0;
      var j = Math.max(0, Math.min(times.length - 1, i + d)); player.currentTime = times[j][1] + 0.01;
      if (player.paused) { var r = player.play(); if (r && r.catch) r.catch(function () {}); }
      awayUntil = 0;
    }
    function from(c, v) {
      offer = null; awayUntil = 0;
      if (cur && cur.ch === +c && times.length) { var t = 0; times.forEach(function (x) { if (x[0] === +v) t = x[1]; }); player.currentTime = t + 0.01; var r = player.play(); if (r && r.catch) r.catch(function () {}); return; }
      var el = reader.querySelector('p[data-v="' + v + '"][data-c="' + c + '"]') || reader.querySelector('p[data-v="' + v + '"]'); if (el) tts.from(el);
    }
    pp.addEventListener('click', toggle);
    lis.querySelector('.kjtb-lis__ctl').addEventListener('click', function (e) { var b = e.target.closest('[data-k]'); if (!b) return; var k = b.dataset.k; if (k === 'prevCh') stepCh(-1); else if (k === 'nextCh') stepCh(1); else stepV(k === 'prevV' ? -1 : 1); });
    seek.addEventListener('input', function () { if (cur && player.duration) player.currentTime = seek.value / 1000 * player.duration; });
    /* the chapters of the book */
    var gridKey = '';
    function drawGrid() {
      var c = $('kjtb-chapter'), b = $('kjtb-book'); if (!c) return;
      var k = (b ? b.value : '') + '|' + c.options.length; if (k !== gridKey) { gridKey = k; grid.innerHTML = ''; [].forEach.call(c.options, function (o) { var x = document.createElement('button'); x.type = 'button'; x.setAttribute('role', 'listitem'); x.textContent = o.value; x.dataset.ch = o.value; grid.appendChild(x); }); }
      [].forEach.call(grid.children, function (x) { var on = x.dataset.ch === c.value; x.classList.toggle('is-cur', on); if (on) x.setAttribute('aria-current', 'true'); else x.removeAttribute('aria-current'); });
    }
    /* 4.40.0: any book from the player; the reader follows (and the player follows the reader) */
    var bkSel = Q('.kjtb-lis__book'), bkKey = '';
    function drawBooks() {
      var b = $('kjtb-book'); if (!b || !bkSel) return; var k = b.options.length + '|' + (b.options[0] ? b.options[0].value + b.options[0].text : '');
      if (k !== bkKey) { bkKey = k; bkSel.innerHTML = ''; [].forEach.call(b.options, function (o) { var x = document.createElement('option'); x.value = o.value; x.textContent = o.text; bkSel.appendChild(x); }); }
      bkSel.value = b.value;
    }
    if (bkSel) bkSel.addEventListener('change', function () { var b = $('kjtb-book'); if (!b || b.value === bkSel.value) return; b.value = bkSel.value; b.dispatchEvent(new Event('change', { bubbles: true })); setTimeout(function () { drawBooks(); drawGrid(); }, 400); });
    /* 4.40.0: "Mark as read" from the player (Bible Study Journey) */
    var mk = Q('.kjtb-lis__mk');
    function drawMark() { if (!mk) return; var J = window.KJTB_JOURNEY; if (!J || !J.isRead) { mk.parentNode.hidden = true; return; } mk.parentNode.hidden = false; var done = J.isRead(); mk.classList.toggle('is-done', done); mk.textContent = done ? '\u2713 ' + T('Read') + ' \u00B7 ' + T('Glory to God!') : '\u2610 ' + T('Mark as read'); mk.disabled = done; }
    if (mk) mk.addEventListener('click', function () { var J = window.KJTB_JOURNEY; if (J && J.markCurrent) { J.markCurrent('audio'); drawMark(); } });
    /* heard to the end: marked, when "Mark chapters automatically" is on in Bible Study Journey */
    player.addEventListener('ended', function () { var J = window.KJTB_JOURNEY; if (J && J.autoOn && J.autoOn() && player.duration && player.currentTime > player.duration * 0.9) { J.markCurrent('audio'); drawMark(); } }, true); /* before "Keep listening" moves on to the next chapter */
    setInterval(function () { if (lis.offsetParent) { drawBooks(); drawMark(); } }, 1500);
    grid.addEventListener('click', function (e) { var x = e.target.closest('[data-ch]'), c = $('kjtb-chapter'); if (!x || !c || c.value === x.dataset.ch) return; c.value = x.dataset.ch; c.dispatchEvent(new Event('change', { bubbles: true })); drawGrid(); });
    /* continue where you stopped */
    var RKEY = 'kjtb_audio_resume', lastSave = 0;
    function saveResume() {
      var p = cur || place(); if (!p || !playing()) return; if (Date.now() - lastSave < 4000 && cur) return; lastSave = Date.now();
      try { localStorage.setItem(RKEY, JSON.stringify({ tr: p.tr, book: p.book, ch: p.ch, v: verseNow() || 1, t: cur ? Math.floor(player.currentTime) : 0, name: refName(), at: Date.now() })); } catch (e) {}
    }
    function dropResume() { try { localStorage.removeItem(RKEY); } catch (e) {} }
    try { var r0 = JSON.parse(localStorage.getItem(RKEY) || 'null'); if (r0 && r0.book && Date.now() - r0.at < 30 * 864e5 && (r0.v > 1 || r0.t > 15)) offer = r0; } catch (e) {}
    function same(a, b) { return a && b && a.tr === b.tr && a.book === b.book && +a.ch === +b.ch; }
    function wants(p) { return !!(want && same(want, p)); }
    function wantRec(p) {
      if (!wants(p)) return false; var w = want; want = null;
      var go = function () { try { player.currentTime = w.t || 0; } catch (e) {} var r = player.play(); if (r && r.catch) r.catch(function () {}); };
      if (player.readyState >= 1) go(); else player.addEventListener('loadedmetadata', go, { once: true }); try { player.load(); } catch (e) {}
      return true;
    }
    function wantTts() { var p = place(); if (!wants(p)) return false; var w = want; want = null; var el = reader.querySelector('p[data-v="' + w.v + '"]'); if (el) tts.from(el); else return false; return true; }
    function resume() {
      var w = offer; offer = null; if (!w) return; var p = place();
      if (same(w, p)) { if (cur && same(cur, w)) { try { player.currentTime = w.t || 0; } catch (e) {} toggle(); } else from(w.ch, w.v); render(); return; }
      want = w; location.hash = '#/read/' + encodeURIComponent(w.tr) + '/' + encodeURIComponent(w.book) + '/' + w.ch;
      render();
    }
    /* the slim bar at the bottom */
    var mini = document.createElement('div'); mini.className = 'kjtb-mini'; mini.hidden = true; mini.setAttribute('role', 'region'); mini.setAttribute('aria-label', T('Listen'));
    mini.innerHTML = '<button type="button" class="kjtb-mini__pp"></button><span class="kjtb-mini__txt"><span class="kjtb-mini__t"></span><span class="kjtb-mini__line"><i></i></span></span><span class="kjtb-mini__sl"></span>'
      + '<button type="button" class="kjtb-mini__nx" aria-label="' + T('Next chapter') + '" title="' + T('Next chapter') + '">' + svg(I.nextCh) + '</button>'
      + '<button type="button" class="kjtb-mini__go" aria-label="' + T('Show the player') + '" title="' + T('Show the player') + '">' + svg(I.up) + '</button>'
      + '<button type="button" class="kjtb-mini__x" aria-label="' + T('Close') + '" title="' + T('Close') + '">✕</button>';
    root.appendChild(mini);
    grid.dataset.kjtRailBound = '1'; [].forEach.call(lis.querySelectorAll('button'), function (b) { b.dataset.kjtThemeRailWired = '1'; }); [].forEach.call(mini.querySelectorAll('button'), function (b) { b.dataset.kjtThemeRailWired = '1'; });
    var M = function (c) { return mini.querySelector(c); };
    M('.kjtb-mini__pp').addEventListener('click', function () { if (offer) resume(); else toggle(); });
    M('.kjtb-mini__nx').addEventListener('click', function () { stepCh(1); });
    M('.kjtb-mini__go').addEventListener('click', openPlayer);
    M('.kjtb-mini__x').addEventListener('click', function () { offer = null; dropResume(); render(); });
    function openPlayer() { if (window.KJTB_PANEL) window.KJTB_PANEL('listen'); else box.scrollIntoView({ behavior: 'smooth', block: 'center' }); }
    /* back to the verse */
    var back = document.createElement('button'); back.type = 'button'; back.className = 'kjtb-backv'; back.hidden = true; back.innerHTML = svg(I.down) + '<span>' + T('Back to the verse') + '</span>';
    back.addEventListener('click', function () { awayUntil = 0; if (now) now.scrollIntoView({ behavior: 'smooth', block: 'center' }); render(); });
    root.appendChild(back);
    function seen() {
      var pane = $('kjtb-sj-listen'), el = pane || box; if (!el.offsetParent && getComputedStyle(el).position !== 'fixed') return false;
      if (!el.getClientRects().length) return false; var r = box.getBoundingClientRect(); return r.bottom > 40 && r.top < window.innerHeight - 40;
    }
    /* the phone's lock screen and earphone buttons */
    var art = ''; try { art = String((window.KJTB && KJTB.redUrl) || '').replace(/red-letters\/?$/, 'app-icon.png'); } catch (e) {}
    var MS = 'mediaSession' in navigator, msTitle = '';
    if (MS) {
      var act = function (a, f) { try { navigator.mediaSession.setActionHandler(a, f); } catch (e) {} };
      act('play', function () { if (!playing()) toggle(); }); act('pause', function () { if (playing()) toggle(); });
      act('previoustrack', function () { stepCh(-1); }); act('nexttrack', function () { stepCh(1); });
      act('seekbackward', function () { if (cur) player.currentTime = Math.max(0, player.currentTime - 10); });
      act('seekforward', function () { if (cur) player.currentTime = Math.min(player.duration || 0, player.currentTime + 10); });
      act('seekto', function (d) { if (cur && d && isFinite(d.seekTime)) { if (d.fastSeek && player.fastSeek) player.fastSeek(d.seekTime); else player.currentTime = d.seekTime; posNow(); } });   /* 4.146.0: the lock screen's bar can be dragged */
    }
    /* 4.146.0: the lock screen shows how far the chapter has played, as in the apps */
    var posAt = 0;
    function posNow() {
      if (!MS || !navigator.mediaSession.setPositionState) return;
      try { if (cur && player.duration && isFinite(player.duration)) navigator.mediaSession.setPositionState({ duration: player.duration, playbackRate: player.playbackRate || 1, position: Math.min(player.currentTime, player.duration) }); } catch (e) {}
    }
    ['loadedmetadata', 'play', 'pause', 'ratechange', 'seeked'].forEach(function (ev) { player.addEventListener(ev, posNow); });
    player.addEventListener('timeupdate', function () { var n = Date.now(); if (n - posAt > 5000) { posAt = n; posNow(); } });
    function label() { if (cur) { var o = tkSel.selectedOptions && tkSel.selectedOptions[0]; return !tkBox.hidden && o ? o.textContent : (curBy || T('Listen')); } return T('Read aloud'); }
    /* draw everything */
    var rq = 0;
    function changed() { if (!lis || rq) return; rq = requestAnimationFrame(function () { rq = 0; render(); }); }
    function render() {
      if (!lis) return;
      var on = playing(), name = refName(), v = verseNow(), n = reader.querySelectorAll('p[data-v]').length, has = !!cur || tts.can();
      if (on) { used = true; offer = null; }
      lis.classList.toggle('is-playing', on);
      var rtl = getComputedStyle(lis).direction === 'rtl'; lis.classList.toggle('is-rtl', rtl); mini.classList.toggle('is-rtl', rtl); seek.style.setProperty('--d', rtl ? '270deg' : '90deg');
      Q('.kjtb-lis__t').textContent = name;
      Q('.kjtb-lis__v').textContent = v ? T('Verse {v} of {n}').replace('{v}', v).replace('{n}', n) : (has ? label() : T('Audio appears when a source is available for the selected translation and chapter.'));
      pp.innerHTML = svg(on ? I.pause : I.play); pp.setAttribute('aria-label', on ? T('Pause') : T('Play')); pp.disabled = !has;
      [].forEach.call(lis.querySelectorAll('.kjtb-lis__b'), function (b) { b.disabled = !has; });
      var pr = 0;
      if (cur && player.duration) { pr = player.currentTime / player.duration; Q('.kjtb-lis__time').textContent = fmt(player.currentTime) + ' / ' + fmt(player.duration); seek.disabled = false; }
      else { var ps = tts.pos ? tts.pos() : [0, 0]; pr = ps[1] ? ps[0] / ps[1] : 0; Q('.kjtb-lis__time').textContent = ''; seek.disabled = true; }
      if (document.activeElement !== seek) seek.value = Math.round(pr * 1000);
      seek.style.setProperty('--p', (pr * 100).toFixed(1) + '%');
      var rv = cur ? spSel.value : tts.rate();
      [].forEach.call(spC.children, function (b) { b.setAttribute('aria-pressed', b.dataset.r === rv ? 'true' : 'false'); });
      [].forEach.call(slC.children, function (b) { b.setAttribute('aria-pressed', b.dataset.s === sleep ? 'true' : 'false'); });
      drawGrid();
      /* sleep */
      if (sleepAt && Date.now() >= sleepAt) { setSleep('off'); fadeStop(); }
      var left = sleepAt ? Math.max(1, Math.ceil((sleepAt - Date.now()) / 60000)) : 0;
      var slTxt = sleep === 'chapter' ? '☾ ' + T('End of chapter') : (left ? '☾ ' + left + ' ' + T('min') : '');
      /* the bar */
      var show = (used || !!offer) && !seen();
      mini.hidden = !show; mini.classList.toggle('is-offer', !!offer && !used); mini.classList.toggle('is-playing', on);
      document.documentElement.classList.toggle('kjtb-mini-on', show);
      if (show) {
        var mp = M('.kjtb-mini__pp'); mp.innerHTML = svg(on ? I.pause : I.play); mp.setAttribute('aria-label', offer && !used ? T('Continue') : (on ? T('Pause') : T('Play')));
        M('.kjtb-mini__t').textContent = offer && !used ? T('Continue') + ' · ' + offer.name + (offer.v > 1 ? ':' + offer.v : '') : name + (v ? ':' + v : '');
        M('.kjtb-mini__line i').style.width = (pr * 100).toFixed(1) + '%';
        M('.kjtb-mini__sl').textContent = slTxt; M('.kjtb-mini__sl').hidden = !slTxt;
      }
      /* back to the verse */
      var off = false; if (on && now && follow && Date.now() < awayUntil) { var r = now.getBoundingClientRect(); off = r.bottom < 0 || r.top > window.innerHeight; }
      back.hidden = !off;
      /* lock screen */
      if (MS && (used || on)) { var tt = name + (v ? ':' + v : ''); if (tt !== msTitle) { msTitle = tt; try { navigator.mediaSession.metadata = new MediaMetadata({ title: tt, artist: label(), album: T('Holy Bible'), artwork: art ? [{ src: art, sizes: '512x512', type: 'image/png' }] : [] }); } catch (e) {} } try { navigator.mediaSession.playbackState = on ? 'playing' : 'paused'; } catch (e) {} }
    }
    ['play', 'pause', 'ended', 'loadedmetadata', 'emptied', 'timeupdate', 'ratechange'].forEach(function (ev) { player.addEventListener(ev, changed); });
    player.addEventListener('timeupdate', saveResume);
    player.addEventListener('pause', function () { lastSave = 0; if (!player.ended) { var p = cur; if (p) try { localStorage.setItem(RKEY, JSON.stringify({ tr: p.tr, book: p.book, ch: p.ch, v: curV || 1, t: Math.floor(player.currentTime), name: refName(), at: Date.now() })); } catch (e) {} } });
    window.addEventListener('scroll', changed, { passive: true });
    setInterval(render, 1000);
    /* for the rest of the page: the Listen button, "Listen from here" in the verse bar */
    window.KJTB_LISTEN = { play: function () { if (!playing()) { if (offer && !used && same(offer, place())) resume(); else toggle(); } }, from: from, toggle: toggle, open: openPlayer };
    new MutationObserver(check).observe(reader, { childList: true });
    ['kjtb-translation', 'kjtb-book', 'kjtb-chapter'].forEach(function (id) { var s = $(id); if (s) s.addEventListener('change', check); });
    check();
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', start); else start();
})();
