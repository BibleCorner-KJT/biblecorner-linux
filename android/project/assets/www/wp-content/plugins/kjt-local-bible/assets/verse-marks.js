/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Local Bible - your notes beside the verses (4.6.0)
   - A small sign beside the verse number shows where one of your bookmarks starts:
       memo = it has a note, notebook = it is in a Study Pad, bookmark = no note yet
     (a number after it when several of your bookmarks start on that verse).
   - Tapping the sign opens a card under the verse with your note, tags and Study
     Pads, a button to edit them, and buttons that open each Study Pad.
   - Above the chapter: how many of your notes and bookmarks are in this chapter,
     a "Next" button that steps from one to the next, and a switch to hide the signs.
   - Works in Compare translations too (in every column), offline, in children's
     accounts and in all nine page languages. Only you see your own notes. */
(function () {
  'use strict';
  var root = document.querySelector('.kjtb'), reader = document.getElementById('kjtb-reader');
  if (!root || !reader) return;
  var SKEY = 'kjtb_show_marks';
  function $(id) { return document.getElementById(id); }
  function api() { return window.KJTB_STUDY_API || null; }
  function pads() { return window.KJTB_PADS || null; }
  function T(s) { try { var o = window.KJTB_T ? window.KJTB_T(s) : null; return o || s; } catch (e) { return s; } }
  function showing() { try { return localStorage.getItem(SKEY) !== '0'; } catch (e) { return true; } }
  function el(tag, cls, text) { var n = document.createElement(tag); if (cls) n.className = cls; if (text != null) n.textContent = text; return n; }
  function btn(cls, text, fn) { var b = el('button', cls, text); b.type = 'button'; b.addEventListener('click', fn); return b; }
  function bookCode() { return ($('kjtb-book') || {}).value || ''; }
  function chapter() { return +(($('kjtb-chapter') || {}).value || 0); }
  var records = [];
  function isPad(t) { var P = pads(); return !!(P && P.isPad(t)); }
  function hasNote(r) { return !!String(r.note || '').trim(); }
  function padTags(r) { return (r.tags || []).filter(isPad); }
  function plainTags(r) { return (r.tags || []).filter(function (t) { return !isPad(t); }); }

  /* bookmarks that start on a verse of the chapter on screen, grouped by verse */
  function byVerse() {
    var b = bookCode(), c = chapter(), out = {};
    records.forEach(function (r) {
      if (r.book !== b || +r.chapter !== c) return;
      var v = Math.max(1, +r.verse || 0);
      (out[v] = out[v] || []).push(r);
    });
    return out;
  }
  function iconOf(list) {
    if (list.some(hasNote)) return '\uD83D\uDCDD';
    if (list.some(function (r) { return padTags(r).length; })) return '\uD83D\uDCD2';
    return '\uD83D\uDD16';
  }
  function titleOf(list) {
    if (list.some(hasNote)) return T('Your note - tap to read it');
    if (list.some(function (r) { return padTags(r).length; })) return T('In your Study Pad - tap to see it');
    return T('Your bookmark - tap to add a note');
  }
  function padColour(list) {
    var P = pads(); if (!P) return '';
    for (var i = 0; i < list.length; i++) { var t = padTags(list[i]); for (var j = 0; j < t.length; j++) { var c = P.colorOf(t[j]); if (c) return c; } }
    return '';
  }

  /* ---------- the signs beside the verses ---------- */
  var openAt = null; /* { v, col } of the open card */
  function colIndex(p) { var col = p.closest('.kjtb-compare-col'); return col ? [].indexOf.call(reader.querySelectorAll('.kjtb-compare-col'), col) : -1; }
  function draw() {
    [].slice.call(reader.querySelectorAll('.kjtb-vmark')).forEach(function (n) { n.remove(); });
    var groups = byVerse(), on = showing();
    drawSummary(groups);
    if (on) {
      [].slice.call(reader.querySelectorAll('p[data-v]')).forEach(function (p) {
        if (+p.dataset.c !== chapter()) return;
        var list = groups[+p.dataset.v]; if (!list) return;
        var m = btn('kjtb-vmark', iconOf(list) + (list.length > 1 ? list.length : ''), function (e) { e.stopPropagation(); toggleCard(p); });
        var t = titleOf(list); m.title = t; m.setAttribute('aria-label', t); m.setAttribute('aria-expanded', 'false');
        var pc = padColour(list); if (pc) m.style.borderColor = pc;
        var sup = p.querySelector('sup'); if (sup) sup.after(m); else p.prepend(m);
      });
    }
    /* keep the open card (it is redrawn with the latest note) */
    var card = reader.querySelector('.kjtb-vcard');
    if (card) {
      var at = openAt, p = at && findP(at);
      card.remove();
      if (p && on && groups[at.v]) openCard(p); else openAt = null;
    }
  }
  function findP(at) {
    var scope = at.col >= 0 ? reader.querySelectorAll('.kjtb-compare-col')[at.col] : reader;
    return scope ? scope.querySelector('p[data-c="' + chapter() + '"][data-v="' + at.v + '"]') : null;
  }
  function toggleCard(p) {
    var card = reader.querySelector('.kjtb-vcard'), same = card && card.previousElementSibling === p;
    if (card) closeCard();
    if (!same) openCard(p);
  }
  function closeCard() {
    var card = reader.querySelector('.kjtb-vcard'); if (!card) return;
    var p = card.previousElementSibling; card.remove(); openAt = null;
    var m = p && p.querySelector('.kjtb-vmark'); if (m) m.setAttribute('aria-expanded', 'false');
  }
  function openCard(p) {
    var list = byVerse()[+p.dataset.v]; if (!list) return;
    var A = api(), P = pads(), child = !!(A && A.child && A.child()), stickers = (A && A.stickers) || {};
    var card = el('div', 'kjtb-vcard'); card.setAttribute('role', 'region');
    var head = el('div', 'kjtb-vcard__head');
    head.appendChild(el('strong', 'kjtb-vcard__title', T(list.some(hasNote) ? 'Your note' : 'Your bookmark')));
    head.appendChild(btn('kjtb-vcard__x', '\u2715', closeCard)).setAttribute('aria-label', T('Close'));
    card.appendChild(head);
    list.forEach(function (r) {
      var item = el('div', 'kjtb-vcard__item');
      var ref = el('p', 'kjtb-vcard__ref kjtb-note-line', A && A.label ? A.label(r) : (r.book + ' ' + r.chapter + (window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':')) + r.verse));
      item.appendChild(ref);
      if (hasNote(r)) item.appendChild(el('p', 'kjtb-vcard__note kjtb-study-note', r.note));
      else item.appendChild(el('p', 'kjtb-vcard__empty', T('No note yet.')));
      /* 4.32.6: no hashtags; only a child's picture stickers show here (Study Pads show below) */
      var tags = plainTags(r).filter(function (t) { return child && stickers[t]; });
      if (tags.length) {
        var tg = el('div', 'kjtb-vcard__tags');
        tags.forEach(function (t) { var sk = child && stickers[t]; var c = el('span', 'kjtb-chip', sk ? sk[0] : '#' + t); if (sk) c.title = sk[1]; tg.appendChild(c); });
        item.appendChild(tg);
      }
      var pt = padTags(r);
      if (pt.length && P) {
        var pw = el('div', 'kjtb-vcard__pads');
        pw.appendChild(el('span', 'kjtb-vcard__label', T('Study Pads:')));
        pt.forEach(function (t) {
          var b = btn('kjtb-vcard__pad', '', function () { openPad(t); });
          var dot = el('span', 'kjtb-vcard__dot'); dot.style.background = P.colorOf(t) || '#c9a227';
          b.appendChild(dot); b.appendChild(el('span', 'kjtb-chip', P.nameOf ? P.nameOf(t) : t));
          b.title = T('Open this Study Pad'); pw.appendChild(b);
        });
        item.appendChild(pw);
      }
      if (A && A.askDetails) {
        var acts = el('div', 'kjtb-vcard__acts');
        var eb = btn('kjtb-vcard__edit', '\u270F\uFE0F ', function () { A.askDetails(r); });
        eb.appendChild(el('span', '', T(child ? 'Edit note and stickers' : 'Edit note and Study Pads'))); acts.appendChild(eb);
        item.appendChild(acts);
      }
      card.appendChild(item);
    });
    p.after(card);
    openAt = { v: +p.dataset.v, col: colIndex(p) };
    var m = p.querySelector('.kjtb-vmark'); if (m) m.setAttribute('aria-expanded', 'true');
  }
  function openPad(tag) {
    var study = $('kjtb-study'), P = pads();
    if (study && !study.open) study.open = true;
    setTimeout(function () { if (P && P.open) P.open(tag); }, 60);
  }

  /* ---------- the line above the chapter ---------- */
  var sum = el('div', 'kjtb-vsum'); sum.hidden = true; sum.setAttribute('aria-live', 'polite');
  reader.before(sum);
  function drawSummary(groups) {
    var n = 0, notes = 0; Object.keys(groups).forEach(function (v) { n += groups[v].length; notes += groups[v].filter(hasNote).length; });
    sum.innerHTML = '';
    if (!n) { sum.hidden = true; return; }
    sum.hidden = false;
    var txt = el('span', 'kjtb-vsum__text');
    txt.appendChild(el('span', 'kjtb-vsum__icon', notes ? '\uD83D\uDCDD' : '\uD83D\uDD16'));
    txt.appendChild(el('span', '', T('Your notes and bookmarks in this chapter:')));
    txt.appendChild(el('b', 'kjtb-vsum__n', ' ' + n));
    sum.appendChild(txt);
    if (showing()) { var nb = btn('kjtb-vsum__next', '', next); nb.appendChild(el('span', '', T('Next'))); nb.appendChild(el('span', '', ' \u2193')); sum.appendChild(nb); }
    var lab = el('label', 'kjtb-vsum__show'), cb = document.createElement('input'); cb.type = 'checkbox'; cb.checked = showing();
    cb.addEventListener('change', function () { try { localStorage.setItem(SKEY, cb.checked ? '1' : '0'); } catch (e) {} if (!cb.checked) closeCard(); draw(); });
    lab.appendChild(cb); lab.appendChild(el('span', '', T('Show beside the verses')));
    sum.appendChild(lab);
  }
  var lastNext = null;
  function next() {
    var scope = reader.querySelector('.kjtb-compare-col') || reader;
    var ms = [].slice.call(scope.querySelectorAll('.kjtb-vmark')); if (!ms.length) return;
    var i = lastNext ? ms.indexOf(lastNext) + 1 : -1;
    if (i < 0) { i = ms.findIndex(function (m) { return m.getBoundingClientRect().top > 110; }); if (i < 0) i = 0; }
    if (i >= ms.length) i = 0;
    var m = ms[i]; lastNext = m;
    m.scrollIntoView({ behavior: 'smooth', block: 'center' });
    m.classList.remove('is-pulse'); void m.offsetWidth; m.classList.add('is-pulse');
    setTimeout(function () { m.focus({ preventScroll: true }); }, 400);
  }

  /* ---------- keep up to date ---------- */
  var t = 0;
  function soon() { clearTimeout(t); t = setTimeout(draw, 30); }
  window.addEventListener('kjtb-study-records', function (e) { records = (e.detail && e.detail.records) || []; soon(); });
  window.addEventListener('kjtb-pads-changed', soon);
  if (api()) records = api().records();
  new MutationObserver(function (list) {
    var mine = list.every(function (m) { return [].slice.call(m.addedNodes).concat([].slice.call(m.removedNodes)).every(function (n) { return n.classList && n.classList.contains('kjtb-vcard'); }); });
    if (mine) return;
    lastNext = null; openAt = null; soon();
  }).observe(reader, { childList: true });
  ['kjtb-book', 'kjtb-chapter'].forEach(function (id) { var x = $(id); if (x) x.addEventListener('change', function () { openAt = null; }); });
  document.addEventListener('keydown', function (e) { if (e.key === 'Escape' && reader.querySelector('.kjtb-vcard') && !document.querySelector('.kjtb-dlg-overlay')) closeCard(); });
  draw();
})();
