/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Local Bible - grid picker for the reader (4.19.0)
   Language, Translation, Book, Chapter, From verse and To verse open a panel
   of tiles instead of a long drop-down list:
   - Books in a grid under Old Testament and New Testament (the
     deuterocanonical books, where a translation has them, are in the Old
     Testament, in the translation's own order, marked lightly).
   - Chapters and verses as a grid of numbers (Psalms' 150 fit on one screen).
     Picking a book goes on to its chapters, then to its verses
     ("Whole chapter" reads the whole chapter).
   - Languages each in their own language, with a search box; translations as
     a list. Long lists get the search box too.
   On a phone the panel fills the screen; on a computer it opens under the
   button. Esc or a tap outside closes it; arrow keys move between tiles.
   The original <select> elements stay in the page (hidden) and keep their
   values, so every other part of the Bible page works exactly as before. */
(function () {
  'use strict';
  function start() {
    var root = document.querySelector('.kjtb'); if (!root) return;
    var controls = root.querySelector('#kjtb-controls'); if (!controls || controls.dataset.kjtbPick) return;
    controls.dataset.kjtbPick = '1';
    var T = function (x) { return window.KJTB_T ? window.KJTB_T(x) : x; };
    var IDS = ['kjtb-language', 'kjtb-translation', 'kjtb-book', 'kjtb-chapter', 'kjtb-verse', 'kjtb-verse-to'];
    var KIND = { 'kjtb-language': 'lang', 'kjtb-translation': 'list', 'kjtb-book': 'book', 'kjtb-chapter': 'num', 'kjtb-verse': 'num', 'kjtb-verse-to': 'num' };
    var TITLE = { 'kjtb-language': 'Language', 'kjtb-translation': 'Translation', 'kjtb-book': 'Book', 'kjtb-chapter': 'Chapter', 'kjtb-verse': 'From verse', 'kjtb-verse-to': 'To verse' };
    var NEXT = { 'kjtb-book': 'kjtb-chapter', 'kjtb-chapter': 'kjtb-verse' };
    var buttons = {}, panel = null, openFor = null, chain = false;
    /* 4.27.0: the books coloured by their kind, with a small legend beside them. Hebrews is with the
       Epistles of St Paul, as the Orthodox Church receives it (his fourteenth epistle); the seven General
       (Catholic) Epistles are James, 1-2 Peter, 1-3 John and Jude. Books not listed
       here (Tobit, Wisdom, Sirach, the Maccabees...) are the deuterocanonical books. */
    var CATS = [
      ['law', 'Law (Pentateuch)', 'GEN EXO LEV NUM DEU'],
      ['hist', 'History', 'JOS JDG RUT 1SA 2SA 1KI 2KI 1CH 2CH EZR NEH EST'],
      ['wis', 'Wisdom and Poetry', 'JOB PSA PRO ECC SNG SOL'],
      ['major', 'Major Prophets', 'ISA JER LAM EZK EZE DAN'],
      ['minor', 'Minor Prophets', 'HOS JOL JOE AMO OBA JON MIC NAM HAB ZEP HAG ZEC MAL'],
      ['dc', 'Deuterocanonical books', ''],
      ['gosp', 'Gospels', 'MAT MRK MAR LUK JHN'],
      ['acts', 'Church History', 'ACT'],
      ['paul', 'Epistles of St Paul', 'ROM 1CO 2CO GAL EPH PHP PHI COL 1TH 2TH 1TI 2TI TIT PHM HEB'],
      ['gen', 'General Epistles', 'JAS 1PE 2PE 1JN 2JN 3JN JUD'],
      ['rev', 'Prophecy (Revelation)', 'REV']
    ];
    var CAT = {}; CATS.forEach(function (c) { c[2].split(' ').forEach(function (b) { if (b) CAT[b] = c[0]; }); });
    /* 4.27.1: every spelling of a code (the KJV has JOH, JAM, 1JO, NAH...) through the reader's own list */
    function catOf(code) { var c = window.KJTB_CANON ? window.KJTB_CANON(code) : String(code || '').toUpperCase(); return CAT[c] || 'dc'; }

    function sel(id) { return document.getElementById(id); }
    function textOf(s) { var o = s.options[s.selectedIndex]; return o ? o.text : '—'; }
    function refresh(id) {
      var s = sel(id), b = buttons[id]; if (!s || !b) return;
      var v = b.querySelector('.kjtb-pick__val'); var t = textOf(s);
      if (v.textContent !== t) v.textContent = t;
      b.disabled = !s.options.length || s.disabled;
      var o = s.options[s.selectedIndex];
      if (o && o.lang) b.querySelector('.kjtb-pick__val').setAttribute('lang', o.lang); else v.removeAttribute('lang');
    }
    /* the button shows the select's choice even when a script sets .value directly */
    function watchValue(s, id) {
      ['value', 'selectedIndex'].forEach(function (prop) {
        var d = Object.getOwnPropertyDescriptor(HTMLSelectElement.prototype, prop); if (!d || !d.set) return;
        try { Object.defineProperty(s, prop, { configurable: true, get: function () { return d.get.call(this); }, set: function (x) { d.set.call(this, x); refresh(id); } }); } catch (e) {}
      });
      s.addEventListener('change', function () { refresh(id); });
      new MutationObserver(function () { refresh(id); if (openFor === id && panel && !chain) draw(id); }).observe(s, { childList: true, subtree: true });
    }
    IDS.forEach(function (id) {
      var s = sel(id); if (!s) return;
      var b = document.createElement('button'); b.type = 'button'; b.className = 'kjtb-pick'; b.setAttribute('aria-haspopup', 'dialog'); b.setAttribute('aria-expanded', 'false');
      b.dataset.for = id; b.innerHTML = '<span class="kjtb-pick__val"></span><span class="kjtb-pick__arrow" aria-hidden="true">▾</span>';
      var lab = s.closest('label');
      b.setAttribute('aria-label', T(TITLE[id]));
      s.parentNode.insertBefore(b, s); /* before the select: the label's text opens the picker */
      s.classList.add('kjtb-pick-native'); s.tabIndex = -1; s.setAttribute('aria-hidden', 'true');
      if (lab) lab.classList.add('kjtb-pick-label');
      buttons[id] = b; watchValue(s, id); refresh(id);
      b.addEventListener('click', function (e) { e.preventDefault(); e.stopPropagation(); if (openFor === id) close(); else open(id, false); });
      b.addEventListener('keydown', function (e) { if (e.key === 'ArrowDown' || e.key === 'Enter' || e.key === ' ') { e.preventDefault(); open(id, false); } });
    });

    function el(tag, cls, text) { var n = document.createElement(tag); if (cls) n.className = cls; if (text != null) n.textContent = text; return n; }
    function phone() { return window.matchMedia('(max-width: 640px)').matches; }

    function open(id, chained) {
      var s = sel(id); if (!s || !s.options.length) { chain = false; return; }
      close(true); openFor = id; chain = !!chained;
      panel = el('div', 'kjtb-pickpanel kjtb-pickpanel--' + KIND[id]); panel.setAttribute('role', 'dialog'); panel.setAttribute('aria-label', T(TITLE[id]));
      panel.dataset.for = id;
      root.appendChild(panel); /* inside the Bible page, so it follows its language and direction */
      draw(id); place(true);
      buttons[id].setAttribute('aria-expanded', 'true');
      /* 4.32.4: on phones and tablets the search box is not focused, so the on-screen keyboard stays down
         and every book or Bible is visible; the chosen one is brought into view. With a mouse and
         keyboard, typing still goes straight into the search. */
      setTimeout(function () { chain = false; if (!panel) return;
        var touch = false; try { touch = !window.matchMedia('(hover: hover) and (pointer: fine)').matches; } catch (e) {}
        var on = panel.querySelector('.kjtb-tile.is-on') || panel.querySelector('.kjtb-tile');
        var f = touch ? on : (panel.querySelector('.kjtb-pickpanel__search') || on);
        if (f) f.focus({ preventScroll: true });
        if (on && on.scrollIntoView && (touch || f === on)) on.scrollIntoView({ block: 'nearest' });
      }, 20);
    }
    function close(silent) {
      if (!panel) return; var id = openFor;
      panel.remove(); panel = null; openFor = null;
      if (buttons[id]) { buttons[id].setAttribute('aria-expanded', 'false'); if (!silent) buttons[id].focus({ preventScroll: true }); }
      document.documentElement.classList.remove('kjtb-pick-on');
    }
    function place(first) {
      if (!panel) return; var b = buttons[openFor];
      if (phone()) { panel.classList.add('is-full'); document.documentElement.classList.add('kjtb-pick-on'); panel.style.cssText = ''; return; }
      panel.classList.remove('is-full'); document.documentElement.classList.remove('kjtb-pick-on');
      /* low on the screen: bring the row of buttons up first, so the grid has room under it */
      if (first && b.getBoundingClientRect().top > window.innerHeight * 0.42) { var hb = document.documentElement, sb = hb.style.scrollBehavior; hb.style.scrollBehavior = 'auto'; window.scrollBy(0, b.getBoundingClientRect().top - 120); hb.style.scrollBehavior = sb; }
      var r = b.getBoundingClientRect(), w = Math.min(KIND[openFor] === 'num' ? 460 : KIND[openFor] === 'book' ? 900 : 720, window.innerWidth - 24);
      var rtl = getComputedStyle(root).direction === 'rtl';
      var left = rtl ? r.right - w : r.left; left = Math.max(12, Math.min(left, window.innerWidth - w - 12));
      var below = window.innerHeight - r.bottom - 16, above = r.top - 16, up = below < 280 && above > below;
      /* fixed to the screen, next to its button (it follows the button when the page scrolls) */
      panel.style.width = w + 'px'; panel.style.left = left + 'px';
      panel.style.maxHeight = Math.max(240, Math.min(up ? above : below, window.innerHeight * 0.72)) + 'px';
      if (up) { panel.style.top = ''; panel.style.bottom = (window.innerHeight - r.top + 6) + 'px'; } else { panel.style.bottom = ''; panel.style.top = (r.bottom + 6) + 'px'; }
      if (r.bottom < 0 || r.top > window.innerHeight) close(true);
    }
    function choose(id, value) {
      var s = sel(id); if (!s) return;
      var changed = s.value !== String(value);
      s.value = String(value);
      var next = NEXT[id];
      close(!!next);
      if (changed) s.dispatchEvent(new Event('change', { bubbles: true }));
      if (!next) return;
      /* go on to the chapters (then the verses) once the list for the new book or chapter is ready */
      var n = sel(next); if (!n) return;
      if (!changed) { open(next, true); return; }
      var tries = 0;
      (function wait() {
        if (n.options.length && n.dataset.kjtbFor === s.value + '|' + (id === 'kjtb-chapter' ? sel('kjtb-book').value : '')) { open(next, true); return; }
        if (tries++ > 40) { if (n.options.length) open(next, true); return; }
        setTimeout(wait, 60);
      })();
    }
    /* which book/chapter a list was filled for (so the next grid is not the old one) */
    (function () {
      var bk = sel('kjtb-book'), ch = sel('kjtb-chapter'), vs = sel('kjtb-verse');
      if (ch && bk) new MutationObserver(function () { ch.dataset.kjtbFor = bk.value + '|'; }).observe(ch, { childList: true });
      if (vs && ch && bk) new MutationObserver(function () { vs.dataset.kjtbFor = ch.value + '|' + bk.value; }).observe(vs, { childList: true });
    })();

    function draw(id) {
      var s = sel(id); if (!panel || !s) return;
      var keepQ = panel.querySelector('.kjtb-pickpanel__search'), q = keepQ ? keepQ.value : '';
      panel.replaceChildren();
      var head = el('div', 'kjtb-pickpanel__head');
      var title = el('p', 'kjtb-pickpanel__title', T(TITLE[id]));
      if (id === 'kjtb-chapter' || id === 'kjtb-verse' || id === 'kjtb-verse-to') { var bk = sel('kjtb-book'); if (bk && bk.options[bk.selectedIndex]) title.textContent = textOf(bk) + (id === 'kjtb-chapter' ? '' : ' ' + sel('kjtb-chapter').value) + ' · ' + T(TITLE[id]); }
      var x = el('button', 'kjtb-pickpanel__close', '✕'); x.type = 'button'; x.setAttribute('aria-label', T('Close')); x.title = T('Close'); x.addEventListener('click', function () { close(); });
      head.append(title, x); panel.append(head);
      var opts = [].slice.call(s.options);
      var search = null;
      if (KIND[id] === 'lang' || KIND[id] === 'book' || (KIND[id] === 'list' && opts.length > 8)) {
        search = el('input', 'kjtb-pickpanel__search'); search.type = 'search'; search.placeholder = T(KIND[id] === 'book' ? 'Find a book' : KIND[id] === 'lang' ? 'Find a language' : 'Find a translation'); search.setAttribute('aria-label', search.placeholder); search.value = q;
        panel.append(search);
      }
      var body = el('div', 'kjtb-pickpanel__body'); panel.append(body);
      function tile(o, extra) {
        var b = el('button', 'kjtb-tile' + (extra || ''), o.text); b.type = 'button'; b.dataset.value = o.value;
        if (o.lang) b.setAttribute('lang', o.lang); if (o.dir) b.setAttribute('dir', o.dir);
        if (o.title && o.title !== o.text) b.title = o.title;
        if (o.value === s.value) { b.classList.add('is-on'); b.setAttribute('aria-current', 'true'); }
        if (o.dataset && o.dataset.dc) b.classList.add('is-dc');
        if (KIND[id] === 'book') b.classList.add('kjtb-tile--' + catOf(o.value));
        b.addEventListener('click', function () { choose(id, o.value); });
        return b;
      }
      function grid(list, cls) { var g = el('div', 'kjtb-grid ' + cls); list.forEach(function (o) { g.append(tile(o)); }); return g; }
      if (KIND[id] === 'book') {
        var wrap = el('div', 'kjtb-pick-books'), main = el('div', 'kjtb-pick-books__main');
        [].slice.call(s.querySelectorAll('optgroup')).forEach(function (og) {
          var part = og.dataset.part || ''; var sec = el('section', 'kjtb-pick-sec kjtb-pick-sec--' + part);
          sec.append(el('h3', 'kjtb-pick-sec__h', og.label));
          sec.append(grid([].slice.call(og.querySelectorAll('option')), 'kjtb-grid--books'));
          main.append(sec);
        });
        var loose = opts.filter(function (o) { return o.parentNode === s; }); if (loose.length) main.append(grid(loose, 'kjtb-grid--books'));
        /* the legend: only the kinds this translation has */
        var have = {}; opts.forEach(function (o) { have[catOf(o.value)] = 1; });
        var leg = el('aside', 'kjtb-booklegend'); leg.setAttribute('aria-label', T('Colours of the books'));
        leg.append(el('p', 'kjtb-booklegend__h', T('Colours of the books')));
        var ul = el('ul', 'kjtb-booklegend__list');
        CATS.forEach(function (c) { if (!have[c[0]]) return; var li = el('li', 'kjtb-booklegend__item kjtb-tile--' + c[0]); li.append(el('span', 'kjtb-booklegend__dot'), el('span', 'kjtb-booklegend__name', T(c[1]))); ul.append(li); });
        leg.append(ul);
        wrap.append(main, leg); body.append(wrap);
      } else if (KIND[id] === 'num') {
        var nums = opts.filter(function (o) { return /^\d+$/.test(o.value); }), other = opts.filter(function (o) { return !/^\d+$/.test(o.value); });
        nums.forEach(function (o) { o.__n = o.value; });
        if (other.length) { var row = el('div', 'kjtb-pick-extra'); other.forEach(function (o) { var b = tile(o, ' kjtb-tile--wide'); if (id === 'kjtb-verse' && o.value === '') b.textContent = T('Whole chapter'); if (id === 'kjtb-verse-to' && o.value === '') b.textContent = T('No end verse'); row.append(b); }); body.append(row); }
        var g = el('div', 'kjtb-grid kjtb-grid--nums');
        nums.forEach(function (o) { var b = tile(o); b.textContent = o.value; b.setAttribute('aria-label', o.text); g.append(b); });
        body.append(g);
        if (id === 'kjtb-verse-to') { var from = +sel('kjtb-verse').value || 0; [].forEach.call(g.children, function (b) { if (+b.dataset.value <= from) b.classList.add('is-before'); }); }
      } else if (KIND[id] === 'lang') {
        body.append(grid(opts, 'kjtb-grid--langs'));
      } else {
        body.append(grid(opts, 'kjtb-grid--list'));
      }
      if (search) {
        var norm = function (v) { return String(v || '').toLocaleLowerCase().normalize('NFD').replace(/[̀-ًͯ-ٰٟ]/g, ''); };
        var filter = function () {
          var w = norm(search.value.trim());
          [].forEach.call(body.querySelectorAll('.kjtb-tile'), function (b) { b.hidden = !!w && norm(b.textContent + ' ' + (b.title || '') + ' ' + b.dataset.value).indexOf(w) < 0; });
          [].forEach.call(body.querySelectorAll('.kjtb-pick-sec'), function (sec) { sec.hidden = !sec.querySelector('.kjtb-tile:not([hidden])'); });
        };
        search.addEventListener('input', filter);
        search.addEventListener('keydown', function (e) {
          if (e.key === 'Enter') { var f = body.querySelector('.kjtb-tile:not([hidden])'); if (f) { e.preventDefault(); f.click(); } }
          else if (e.key === 'ArrowDown') { var g2 = body.querySelector('.kjtb-tile:not([hidden])'); if (g2) { e.preventDefault(); g2.focus(); } }
        });
        filter();
      }
      body.addEventListener('keydown', arrows);
    }
    /* arrow keys move between the tiles of a grid */
    function arrows(e) {
      var k = e.key; if (['ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown', 'Home', 'End'].indexOf(k) < 0) return;
      var cur = e.target.closest && e.target.closest('.kjtb-tile'); if (!cur) return;
      var tiles = [].slice.call(panel.querySelectorAll('.kjtb-tile:not([hidden])')), i = tiles.indexOf(cur); if (i < 0) return;
      e.preventDefault();
      var rtl = getComputedStyle(cur).direction === 'rtl', r = cur.getBoundingClientRect(), j = i;
      if (k === 'Home') j = 0; else if (k === 'End') j = tiles.length - 1;
      else if (k === 'ArrowRight') j = i + (rtl ? -1 : 1); else if (k === 'ArrowLeft') j = i + (rtl ? 1 : -1);
      else {
        var down = k === 'ArrowDown', best = -1, bd = 1e9;
        tiles.forEach(function (t, n) { var q = t.getBoundingClientRect(); var dy = down ? q.top - r.bottom : r.top - q.bottom; if (dy < -2) return; var d = dy * 4 + Math.abs(q.left - r.left); if (n !== i && d < bd) { bd = d; best = n; } });
        if (best >= 0) j = best; else if (k === 'ArrowUp') { var sr = panel.querySelector('.kjtb-pickpanel__search'); if (sr) { sr.focus(); return; } }
      }
      j = Math.max(0, Math.min(tiles.length - 1, j)); tiles[j].focus(); tiles[j].scrollIntoView({ block: 'nearest' });
    }
    document.addEventListener('keydown', function (e) { if (e.key === 'Escape' && panel) { e.stopPropagation(); close(); } }, true);
    document.addEventListener('pointerdown', function (e) { if (!panel) return; if (panel.contains(e.target)) return; var b = e.target.closest && e.target.closest('.kjtb-pick'); if (b && b.dataset.for === openFor) return; close(true); }, true);
    window.addEventListener('resize', function () { if (panel) place(); });
    window.addEventListener('scroll', function () { if (panel && !panel.classList.contains('is-full')) place(); }, { passive: true });
    window.KJTB_PICKER = { open: function (id) { open(id, false); }, close: function () { close(true); }, refresh: function () { IDS.forEach(refresh); } };
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', start); else start();
})();
