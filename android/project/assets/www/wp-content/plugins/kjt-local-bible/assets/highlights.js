/* KJT Local Bible - verse highlighting in the reader (3.9.3; 4.6.0: also in Compare translations)
   - Tap a verse to select it; tap another to select the range between them.
   - A small bar offers five highlight colours, "Bookmark", "Remove highlight"
     and a close button.
   - After highlighting: "Bookmark this highlight too?" (or automatically, if
     "Always bookmark my highlights" is ticked). Bookmarking asks for a note
     and tags (the study panel's window).
   - Every bookmarked passage is highlighted in the reader (in its colour, or
     soft gold), whatever translation is being read.
   - Highlights that are not bookmarked are kept privately on this device.
   4.33.0: highlighting IS bookmarking: the bar shows your Study Pads as coloured chips; tapping one
   bookmarks the verses into that Study Pad, and every bookmark is coloured in its Study Pad's colour
   (its first Study Pad), in every translation; a bookmark in no Study Pad is soft gold. Colours kept
   only on this device (before 4.33.0) become bookmarks in Study Pads named after their colour, once.
   A child's Bible (Kids mode) keeps the five colours as before.
   Works the same in the Arabic page (the bar sits inside the Bible section,
   so it is translated and mirrored). */
(function () {
  'use strict';
  var root = document.querySelector('.kjtb'), reader = document.getElementById('kjtb-reader');
  if (!root || !reader) return;
  var COLORS = ['yellow', 'green', 'blue', 'pink', 'purple'];
  var NAMES = { yellow: 'Yellow', green: 'Green', blue: 'Blue', pink: 'Pink', purple: 'Purple' };
  var HKEY = 'kjtb_highlights_v1', AKEY = 'kjtb_hl_auto';
  function $(id) { return document.getElementById(id); }
  function load() { try { return JSON.parse(localStorage.getItem(HKEY)) || {}; } catch (e) { return {}; } }
  function store(h) { try { localStorage.setItem(HKEY, JSON.stringify(h)); } catch (e) {} }
  function auto() { try { return localStorage.getItem(AKEY) === '1'; } catch (e) { return false; } }
  function api() { return window.KJTB_STUDY_API || null; }
  function bookCode() { return ($('kjtb-book') || {}).value || ''; }
  function bookName() { var b = $('kjtb-book'); return b && b.selectedOptions[0] ? b.selectedOptions[0].text : bookCode(); }
  function translation() { return ($('kjtb-translation') || {}).value || ''; }
  var records = [];
  /* 4.33.0: some Bibles use older book codes (JOH, JAM, 1JO...): a bookmark shows in every translation */
  var OLD = { JOH: 'JHN', EZE: 'EZK', JAM: 'JAS', SOL: 'SNG', PHI: 'PHP', MAR: 'MRK', JOE: 'JOL', NAH: 'NAM', '1JO': '1JN', '2JO': '2JN', '3JO': '3JN', ZCH: 'ZEC' };
  function nb(c) { c = String(c || '').toUpperCase(); return OLD[c] || c; }
  function child() { var a = api(); return !!(a && a.child && a.child()); }
  function TT(x) { return window.KJTB_T ? window.KJTB_T(x) : x; }
  window.addEventListener('kjtb-study-records', function (e) { records = (e.detail && e.detail.records) || []; paint(); });
  if (api()) records = api().records();

  /* ---------- what is highlighted ---------- */
  function endOf(x) {
    var c1 = +x.chapter, v1 = Math.max(1, +x.verse || 0), c2 = 0, v2 = 0, al = { EZE: 'EZK', JOE: 'JOL', MAR: 'MRK', PHI: 'PHP', SOL: 'SNG' };
    if (x.verse_end) { c2 = +(x.chapter_end || c1); v2 = +x.verse_end; }
    else if (x.range_end) { var m = /^([0-9A-Z]{2,4})\s+(\d+):(\d+)$/.exec(String(x.range_end)); if (m && nb(al[m[1]] || m[1]) === nb(al[x.book] || x.book)) { c2 = +m[2]; v2 = +m[3]; } }
    if (!c2 || !v2 || c2 < c1 || (c2 === c1 && v2 <= v1)) return [c1, v1];
    return [c2, v2];
  }
  function covers(x, c, v) {
    var c1 = +x.chapter, v1 = +x.verse || 0, e = endOf(x);
    if (!v1) return c === c1; /* a whole-chapter bookmark */
    if (c < c1 || c > e[0]) return false;
    if (c === c1 && v < v1) return false;
    if (c === e[0] && v > e[1]) return false;
    return true;
  }
  function padColourOf(r) { var P = window.KJTB_PADS; if (!P) return ''; var t = r.tags || []; for (var i = 0; i < t.length; i++) { var c = P.colorOf(t[i]); if (c) return c; } return ''; }
  function soft(hex) { var n = parseInt(hex.slice(1), 16); return 'rgba(' + ((n >> 16) & 255) + ',' + ((n >> 8) & 255) + ',' + (n & 255) + ',.38)'; }
  window.addEventListener('kjtb-pads-changed', function () { paint(); });
  function paint() {
    var ps = [].slice.call(reader.querySelectorAll('p[data-v]'));
    ps.forEach(function (p) { p.classList.remove('kjtb-hl', 'kjtb-bm', 'kjtb-hl--pad'); p.style.removeProperty('--kjtb-pad'); COLORS.concat(['gold']).forEach(function (c) { p.classList.remove('kjtb-hl--' + c); }); });
    var b = bookCode(), hl = load(), mine = records.filter(function (r) { return nb(r.book) === nb(b); });
    ps.forEach(function (p) {
      var c = +p.dataset.c, v = +p.dataset.v, colour = '', padColour = '', bookmarked = false;
      mine.forEach(function (r) { if (covers(r, c, v)) { bookmarked = true; if (!padColour) padColour = padColourOf(r); if (r.color && !colour) colour = r.color; } });
      /* 3.9.5: a bookmark in a coloured Study Pad is highlighted in that pad's colour */
      if (padColour) { p.classList.add('kjtb-hl', 'kjtb-hl--pad', 'kjtb-bm'); p.style.setProperty('--kjtb-pad', soft(padColour)); return; }
      (hl[b + '.' + c] || []).forEach(function (h) { if (v >= h.v1 && v <= h.v2) colour = colour || h.color; });
      if (!colour && bookmarked) colour = 'gold';
      if (colour) p.classList.add('kjtb-hl', 'kjtb-hl--' + colour);
      if (bookmarked) p.classList.add('kjtb-bm');
    });
    markSelection();
  }

  /* ---------- selecting verses ---------- */
  var sel = null;
  function markSelection() {
    [].slice.call(reader.querySelectorAll('p.kjtb-sel')).forEach(function (p) { p.classList.remove('kjtb-sel'); });
    if (!sel) return;
    [].slice.call(reader.querySelectorAll('p[data-v]')).forEach(function (p) { var c = +p.dataset.c, v = +p.dataset.v; if (c === sel.c && v >= sel.v1 && v <= sel.v2) p.classList.add('kjtb-sel'); });
  }
  reader.addEventListener('click', function (e) {
    var p = e.target.closest && e.target.closest('p[data-v]'); if (!p || !reader.contains(p)) return;
    if (e.target.closest('a,button,input,select,textarea')) return;
    var s = window.getSelection && window.getSelection(); if (s && String(s).trim().length > 2) return; /* the reader is selecting text to copy */
    var c = +p.dataset.c, v = +p.dataset.v;
    if (!sel || sel.c !== c) sel = { c: c, v1: v, v2: v };
    else if (sel.v1 === sel.v2 && sel.v1 === v) sel = null;
    else if (sel.v1 === sel.v2) sel = { c: c, v1: Math.min(sel.v1, v), v2: Math.max(sel.v1, v) };
    else sel = { c: c, v1: v, v2: v };
    asking = false; markSelection(); drawBar();
  });
  document.addEventListener('keydown', function (e) { if (e.key === 'Escape' && sel) { sel = null; markSelection(); drawBar(); } });
  new MutationObserver(function () { var still = sel && reader.querySelector('p[data-c="' + sel.c + '"][data-v="' + sel.v1 + '"]'); if (!still || bookCode() !== selBook) { sel = null; drawBar(); } paint(); }).observe(reader, { childList: true });
  var selBook = bookCode();
  ['kjtb-book', 'kjtb-chapter', 'kjtb-translation'].forEach(function (id) { var x = $(id); if (x) x.addEventListener('change', function () { sel = null; drawBar(); }); });

  /* ---------- the bar ---------- */
  var bar = document.createElement('div'); bar.className = 'kjtb-hlbar'; bar.hidden = true; bar.setAttribute('role', 'toolbar'); bar.setAttribute('aria-label', 'Highlight verses');
  root.appendChild(bar);
  var asking = false, lastColour = '';
  function rangeLabel() { return bookName() + ' ' + sel.c + ':' + sel.v1 + (sel.v2 > sel.v1 ? '\u2013' + sel.v2 : ''); }
  function overlapsHighlight() {
    if (!sel) return false; var hl = load()[bookCode() + '.' + sel.c] || [];
    if (hl.some(function (h) { return h.v2 >= sel.v1 && h.v1 <= sel.v2; })) return true;
    return records.some(function (r) { return r.book === bookCode() && r.color && [].concat(range(sel.v1, sel.v2)).some(function (v) { return covers(r, sel.c, v); }); });
  }
  function range(a, b) { var o = []; for (var i = a; i <= b; i++) o.push(i); return o; }
  function el(tag, cls, text) { var n = document.createElement(tag); if (cls) n.className = cls; if (text != null) n.textContent = text; return n; }
  function btn(cls, text, title, fn) { var b = el('button', cls, text); b.type = 'button'; if (title) { b.title = title; b.setAttribute('aria-label', title); } b.addEventListener('click', fn); return b; }
  function drawBar() {
    bar.innerHTML = '';
    if (!sel) { bar.hidden = true; return; }
    selBook = bookCode(); bar.hidden = false;
    var row = el('div', 'kjtb-hlbar__row');
    row.appendChild(el('strong', 'kjtb-hlbar__ref', rangeLabel()));
    var P = window.KJTB_PADS;
    if (api() && !child() && P) {
      /* 4.33.0: the Study Pads are the highlight colours */
      var here = bookmarkAny(), on = (here && here.tags) || [];
      var pr = el('div', 'kjtb-hlbar__pads'); pr.setAttribute('data-kjt-notr', ''); pr.setAttribute('role', 'group'); pr.setAttribute('aria-label', TT('Highlight in a Study Pad'));
      padOrder().forEach(function (t) {
        var isOn = on.indexOf(t) >= 0, b = btn('kjtb-hlbar__padc' + (isOn ? ' on' : ''), '', (isOn ? TT('Take out of the Study Pad') : TT('Highlight in the Study Pad')) + ': ' + P.nameOf(t), function () { togglePad(t); });
        b.setAttribute('aria-pressed', isOn ? 'true' : 'false'); b.style.setProperty('--pc', P.colorOf(t) || '#c9a227');
        var pd = (P.all ? P.all() : []).filter(function (x) { return x.tag === t; })[0], ic = pd && pd.icon ? pd.icon : ''; /* 4.38.0: the pad's icon */
        b.appendChild(el('i', ic ? 'has-icon' : '', ic)); b.appendChild(el('span', '', P.nameOf(t))); pr.appendChild(b);
      });
      pr.appendChild(btn('kjtb-hlbar__padnew', '\uFF0B ' + TT('New Study Pad'), TT('New Study Pad'), function () { newPad(); }));
      row.appendChild(pr);
      if (!here) row.appendChild(btn('kjtb-hlbar__bm', '\u2606 ' + TT('Bookmark'), TT('Bookmark these verses'), function () { bookmark(''); }));
    } else {
      var sw = el('div', 'kjtb-hlbar__swatches');
      COLORS.forEach(function (c) { sw.appendChild(btn('kjtb-sw kjtb-sw--' + c, '', 'Highlight ' + NAMES[c].toLowerCase(), function () { highlight(c); })); });
      row.appendChild(sw);
      if (api()) row.appendChild(btn('kjtb-hlbar__bm', '\u2606 Bookmark', 'Bookmark these verses', function () { bookmark(lastColour); }));
    }
    /* 4.12.1: copy the chosen verses (with the reference) to share them anywhere */
    /* 4.31.0: listen from the chosen verse */
    if (window.KJTB_LISTEN) { var T = window.KJTB_T || function (x) { return x; }; row.appendChild(btn('kjtb-hlbar__listen', '\u25B6 ' + T('Listen from here'), T('Listen from here'), function () { var c = sel.c, v = sel.v1; sel = null; markSelection(); drawBar(); window.KJTB_LISTEN.from(c, v); })); }
    row.appendChild(btn('kjtb-hlbar__share', '\ud83d\udccb Copy to share', 'Copy these verses to share them', copySelection));
    /* 4.47.0: the chosen verses as a picture to share, and their related verses */
    row.appendChild(btn('kjtb-hlbar__pic', '\ud83d\uddbc ' + TT('Picture'), TT('Share these verses as a picture'), function () { versePicture(); }));
    if (sel.v1 && !(sel.v2 > sel.v1)) row.appendChild(btn('kjtb-hlbar__xref', '\ud83d\udd17 ' + TT('Related verses'), TT('Related verses'), function () { related(); }));
    if (sel.v1 && !(sel.v2 > sel.v1) && window.KJTB_VERSE_WORDS) {
      var tool = function (cls, label, title, fn) { row.appendChild(btn(cls, label, title, function () { var bx = bar.querySelector('.kjtb-hlbar__tool'); var same = bx && bx.dataset.k === cls; if (bx) bx.remove(); [].forEach.call(bar.querySelectorAll('.kjtb-hlbar__xbox'), function (x) { x.remove(); }); if (same) return; bx = el('div', 'kjtb-hlbar__tool kjtb-hlbar__xbox'); bx.dataset.k = cls; bar.appendChild(bx); fn(bx, sel.c, sel.v1); })); };
      tool('kjtb-hlbar__ow', '\u03b1 ' + TT('Original words'), TT('The Greek or Hebrew words of this verse'), window.KJTB_VERSE_WORDS);
      if (window.KJTB_HAS_PLACES && KJTB_HAS_PLACES(sel.c, sel.v1)) tool('kjtb-hlbar__pl', '\ud83d\udccd ' + TT('Places'), TT('The places of this verse on a map'), window.KJTB_VERSE_PLACES);
    }
    if (sel.v1 && !(sel.v2 > sel.v1) && window.KJTB_FATHERS_VERSE) row.appendChild(btn('kjtb-hlbar__hf', '\u2626 ' + TT('The Fathers'), TT('What the Holy Fathers say on this verse'), function () {
      var bx = bar.querySelector('.kjtb-hlbar__hfbox'); if (bx) { bx.remove(); return; } bx = el('div', 'kjtb-hlbar__hfbox kjtb-hlbar__xbox'); bar.appendChild(bx); KJTB_FATHERS_VERSE(bx, sel.c, sel.v1); }));
    if ((child() || !P || !api()) && overlapsHighlight()) row.appendChild(btn('kjtb-hlbar__rm', 'Remove highlight', 'Remove highlight', removeHighlight));
    row.appendChild(btn('kjtb-hlbar__x', '\u2715', 'Close', function () { sel = null; markSelection(); drawBar(); }));
    bar.appendChild(row);
    if (newPadHost) bar.appendChild(newPadHost);
    if (asking && api()) {
      var ask = el('div', 'kjtb-hlbar__ask');
      ask.appendChild(el('span', '', 'Bookmark this highlight too?'));
      ask.appendChild(btn('kjtb-hlbar__yes', 'Bookmark', null, function () { bookmark(lastColour); }));
      ask.appendChild(btn('kjtb-hlbar__no', 'Not now', null, function () { asking = false; sel = null; markSelection(); drawBar(); }));
      var cb = document.createElement('input'); cb.type = 'checkbox'; cb.id = 'kjtb-hl-auto';
      cb.addEventListener('change', function () { try { localStorage.setItem(AKEY, cb.checked ? '1' : '0'); } catch (e) {} if (cb.checked) bookmark(lastColour); });
      var lb = el('label', 'kjtb-hlbar__always'); lb.htmlFor = 'kjtb-hl-auto'; lb.appendChild(cb); lb.appendChild(el('span', '', 'Always bookmark my highlights'));
      ask.appendChild(lb);
      bar.appendChild(ask);
    }
  }

  /* ---------- actions ---------- */
  function selectionText() {
    var seen = {}, parts = [];
    [].slice.call(reader.querySelectorAll('p.kjtb-sel')).forEach(function (p) {
      var k = p.dataset.c + ':' + p.dataset.v; if (seen[k]) return; seen[k] = 1;
      var x = p.cloneNode(true); [].slice.call(x.querySelectorAll('sup')).forEach(function (n) { n.remove(); });
      parts.push((sel.v2 > sel.v1 ? p.dataset.v + ' ' : '') + x.textContent.replace(/\s+/g, ' ').trim());
    });
    var tr = $('kjtb-translation'), trName = tr && tr.selectedOptions[0] ? tr.selectedOptions[0].text.split(' \u00b7 ')[0] : '';
    return '\u201c' + parts.join(' ') + '\u201d\n\u2014 ' + rangeLabel() + (trName ? ' (' + trName + ')' : '');
  }
  /* 4.47.0: the verses alone, and the reference with the Bible's name */
  function selParts() {
    var seen = {}, parts = [];
    [].slice.call(reader.querySelectorAll('p.kjtb-sel')).forEach(function (p) {
      var k = p.dataset.c + ':' + p.dataset.v; if (seen[k]) return; seen[k] = 1;
      var x = p.cloneNode(true); [].slice.call(x.querySelectorAll('sup, .kjtb-vmark, .kjtb-vcard, button')).forEach(function (n) { n.remove(); });
      parts.push(x.textContent.replace(/\s+/g, ' ').trim());
    });
    var tr = $('kjtb-translation'), trName = tr && tr.selectedOptions[0] ? tr.selectedOptions[0].text.split(' \u00b7 ')[0] : '';
    return { text: parts.join(' '), ref: rangeLabel(), bible: trName };
  }
  /* 4.47.0: a picture of the verses (purple and gold, with the reference), to share or keep */
  /* 4.51.0: the picture itself, also used for the daily Verse of the day post (window.KJTB_VERSE_CARD({text, ref, bible, kicker})) */
  function drawCard(d) {
    var rtl = /[\u0590-\u08FF]/.test(d.text), zh = /[\u3400-\u9FFF]/.test(d.text);
    var W = 1080, H = 1350, cv = document.createElement('canvas'); cv.width = W; cv.height = H; var g = cv.getContext('2d');
    var bg = g.createLinearGradient(0, 0, W, H); bg.addColorStop(0, '#4b0b4b'); bg.addColorStop(1, '#22061f'); g.fillStyle = bg; g.fillRect(0, 0, W, H);
    g.strokeStyle = '#c9a227'; g.lineWidth = 6; g.strokeRect(40, 40, W - 80, H - 80); g.lineWidth = 2; g.strokeRect(56, 56, W - 112, H - 112);
    g.textAlign = 'center';
    if (d.kicker) { g.direction = /[\u0590-\u08FF]/.test(d.kicker) ? 'rtl' : 'ltr'; g.fillStyle = '#f3c548'; g.font = 'bold 40px system-ui, sans-serif'; g.fillText('\u2626  ' + d.kicker + '  \u2626', W / 2, 150); if (d.date) { g.fillStyle = '#d9c6dc'; g.font = '30px system-ui, sans-serif'; g.fillText(d.date, W / 2, 200); } }
    g.direction = rtl ? 'rtl' : 'ltr'; g.fillStyle = '#fff8e6';
    var text = rtl ? '\u00ab' + d.text + '\u00bb' : '\u201c' + d.text + '\u201d', size = 64, lines, top = d.kicker ? 160 : 0;
    function wrap(fs) { g.font = fs + 'px Georgia, "Noto Serif", "Times New Roman", serif'; var words = zh ? text.split('') : text.split(' '), out = [], cur = '';
      words.forEach(function (w) { var t = cur ? cur + (zh ? '' : ' ') + w : w; if (g.measureText(t).width > W - 220 && cur) { out.push(cur); cur = w; } else cur = t; }); if (cur) out.push(cur); return out; }
    for (; size >= 26; size -= 2) { lines = wrap(size); if (lines.length * size * 1.42 < H - 520 - top) break; }
    var lh = size * 1.42, y = top / 2 + (H - 120 - lines.length * lh) / 2 + size * .6;
    lines.forEach(function (l, i) { g.fillText(l, W / 2, y + i * lh); });
    g.fillStyle = '#f3c548'; g.font = 'bold 46px system-ui, sans-serif'; g.fillText(d.ref, W / 2, y + lines.length * lh + 50);
    if (d.bible) { g.fillStyle = '#d9c6dc'; g.font = '32px system-ui, sans-serif'; g.fillText(d.bible, W / 2, y + lines.length * lh + 100); }
    g.fillStyle = '#e9d9a6'; g.font = '600 30px system-ui, sans-serif'; g.direction = 'ltr'; g.fillText('Bible Corner \u00b7 biblecorner.com', W / 2, H - 100);
    return cv;
  }
  window.KJTB_VERSE_CARD = drawCard;
  function versePicture() {
    if (!sel) return; var d = selParts(), cv = drawCard(d);
    var name = ('bible-corner-' + d.ref).replace(/[^\w\u00C0-\uFFFF-]+/g, '-').replace(/-+/g, '-').toLowerCase() + '.png', caption = '\u201c' + d.text + '\u201d \u2014 ' + d.ref;
    var N = window.KJTNative;
    if (N && N.shareImage) { N.shareImage(cv.toDataURL('image/png').split(',')[1], name, caption); return; }
    cv.toBlob(function (b) {
      if (!b) return; var f = null; try { f = new File([b], name, { type: 'image/png' }); } catch (e) {}
      if (f && navigator.canShare && navigator.canShare({ files: [f] })) { navigator.share({ files: [f], text: caption }).catch(function () {}); return; }
      var a = document.createElement('a'); a.href = URL.createObjectURL(b); a.download = name; document.body.appendChild(a); a.click(); setTimeout(function () { URL.revokeObjectURL(a.href); a.remove(); }, 4000);
    }, 'image/png');
  }
  /* 4.47.0: related verses (OpenBible.info cross-references) for the chosen verse, under the bar */
  function related() {
    if (!sel) return; var s = sel, box = bar.querySelector('.kjtb-hlbar__xbox');
    if (box) { box.remove(); return; }
    box = el('div', 'kjtb-hlbar__xbox kjtb-xbox', TT('Searching…')); bar.appendChild(box);
    var aj = (window.KJTB_OFFLINE_CONFIG && KJTB_OFFLINE_CONFIG.ajax) || (window.KJTB_STUDY && KJTB_STUDY.ajax) || '/wp-admin/admin-ajax.php', u;
    try { u = new URL(aj, location.href); u.search = new URLSearchParams({ action: 'kjtb_data', op: 'xref', tr: translation(), book: bookCode(), ch: String(s.c), v: String(s.v1) }); } catch (e) { return; }
    fetch(u.href, { credentials: 'same-origin' }).then(function (r) { return r.json(); }).then(function (j) {
      var vs = (j && j.data && j.data.verses) || []; box.innerHTML = '';
      if (!vs.length) { box.appendChild(el('p', 'kjtb-xcredit', TT('No related verses for this verse.'))); return; }
      vs.forEach(function (y) {
        var b = el('button', 'kjtb-hit'); b.type = 'button';
        b.appendChild(el('b', '', (y.book || y.book_code) + ' ' + y.chapter + ':' + y.verse + (y.verse_end ? '\u2013' + y.verse_end : '') + ' '));
        var t = document.createElement('span'); t.innerHTML = y.text; b.appendChild(t);
        b.addEventListener('click', function () { sel = null; markSelection(); drawBar(); location.hash = '#/read/' + [translation(), y.book_code, y.chapter, y.verse].map(encodeURIComponent).join('/'); });
        box.appendChild(b);
      });
      box.appendChild(el('p', 'kjtb-xcredit', TT('Cross-references: OpenBible.info (CC BY)')));
    }).catch(function () { box.textContent = TT('Open this once with internet: it is then kept on this device.'); });
  }
  function copySelection(e) {
    if (!sel) return; var b = e && e.currentTarget, text = selectionText();
    function done(ok) { if (!b) return; var old = b.textContent; b.textContent = ok ? '\u2713 Copied! Paste them anywhere to share.' : 'Could not copy. Select the text and copy it yourself.'; b.classList.add('is-done'); setTimeout(function () { if (b.isConnected) { b.textContent = old; b.classList.remove('is-done'); } }, 2600); }
    function fallback() { var t = document.createElement('textarea'); t.value = text; t.setAttribute('readonly', ''); t.style.position = 'fixed'; t.style.opacity = '0'; document.body.appendChild(t); t.select(); var ok = false; try { ok = document.execCommand('copy'); } catch (x) {} t.remove(); done(ok); }
    if (navigator.clipboard && window.isSecureContext) navigator.clipboard.writeText(text).then(function () { done(true); }, fallback); else fallback();
  }
  function setDeviceHighlight(c, v1, v2, colour) {
    var hl = load(), k = bookCode() + '.' + c, list = (hl[k] || []).filter(function (h) { return h.v2 < v1 || h.v1 > v2; });
    if (colour) list.push({ v1: v1, v2: v2, color: colour });
    if (list.length) hl[k] = list; else delete hl[k];
    store(hl);
  }
  function bookmarkHere() { return records.find(function (r) { return r.book === bookCode() && r.translation === translation() && +r.chapter === sel.c && +r.verse === sel.v1; }); }
  function highlight(colour) {
    if (!sel) return; lastColour = colour;
    var existing = bookmarkHere();
    if (existing && api()) {
      /* a bookmark already starts here: just give it the colour (and this range) */
      api().bookmark({ translation: existing.translation, book: existing.book, chapter: sel.c, verse: sel.v1, verse_end: sel.v2 > sel.v1 ? sel.v2 : 0, color: colour }).then(function () { setDeviceHighlight(sel.c, sel.v1, sel.v2, ''); sel = null; asking = false; paint(); drawBar(); });
      return;
    }
    setDeviceHighlight(sel.c, sel.v1, sel.v2, colour); paint();
    if (!api()) { sel = null; markSelection(); drawBar(); return; }
    if (auto()) { bookmark(colour); return; }
    asking = true; drawBar();
  }
  function bookmark(colour, toPad) {
    if (!sel || !api()) return;
    var s = sel, pos = { translation: translation(), book: bookCode(), chapter: s.c, verse: s.v1, verse_end: s.v2 > s.v1 ? s.v2 : 0 };
    if (colour) pos.color = colour;
    api().bookmark(pos).then(function (item) {
      if (colour) setDeviceHighlight(s.c, s.v1, s.v2, ''); /* the bookmark now carries the colour */
      sel = null; asking = false; paint(); drawBar();
      if (item && toPad) api().askDetails(item, { fresh: true, focus: 'pads' });
      else if (item && api().shouldAsk()) api().askDetails(item, { fresh: true });
    }).catch(function () {});
  }
  /* ---------- 4.33.0: Study Pads as highlights ---------- */
  var RKEY = 'kjtb_pad_recent', newPadHost = null;
  function recent() { try { return JSON.parse(localStorage.getItem(RKEY)) || []; } catch (e) { return []; } }
  function used(t) { var r = recent().filter(function (x) { return x !== t; }); r.unshift(t); try { localStorage.setItem(RKEY, JSON.stringify(r.slice(0, 30))); } catch (e) {} }
  function padOrder() {
    var P = window.KJTB_PADS, all = P ? P.names() : [], r = recent().filter(function (t) { return all.indexOf(t) >= 0; });
    return r.concat(all.filter(function (t) { return r.indexOf(t) < 0; }));
  }
  /* the bookmark that starts at the chosen verse (this translation first, then any) */
  function bookmarkAny() {
    if (!sel) return null; var b = nb(bookCode());
    var same = records.filter(function (r) { return nb(r.book) === b && +r.chapter === sel.c && +r.verse === sel.v1; });
    return same.filter(function (r) { return r.translation === translation(); })[0] || same[0] || null;
  }
  function say(msg) { var st = $('kjtb-study-message') || $('kjtb-status'); if (st) st.textContent = msg; }
  function togglePad(tag) {
    if (!sel || !api()) return; var s = sel, P = window.KJTB_PADS, here = bookmarkAny();
    var pos = { translation: translation(), book: bookCode(), chapter: s.c, verse: s.v1, verse_end: s.v2 > s.v1 ? s.v2 : 0 };
    /* a bookmark already starts here: it gets the Study Pad (and the chosen verses, when more were chosen) */
    var wider = here && s.v2 > s.v1 && +(here.verse_end || 0) !== s.v2 && !(here.chapter_end && +here.chapter_end !== s.c);
    Promise.resolve(here || api().bookmark(pos)).then(function (item) {
      if (!item) return;
      var tags = (item.tags || []).slice(), i = tags.indexOf(tag), adding = i < 0;
      if (adding) { tags = [tag].concat(tags).slice(0, 12); used(tag); } else tags.splice(i, 1);
      var job = wider && api().edit ? api().edit({ id: item.id, chapter: String(s.c), verse: String(s.v1), chapter_end: '0', verse_end: String(s.v2), note: item.note || '', tags: tags.join(',') }) : api().tags(item.id, tags);
      return job.then(function () { say((adding ? TT('Highlighted in the Study Pad') : TT('Taken out of the Study Pad')) + ': ' + (P ? P.nameOf(tag) : tag)); });
    }).then(function () { sel = null; newPadHost = null; paint(); drawBar(); }).catch(function (e) { say((e && e.message) || TT('Could not save. Check your connection and try again.')); });
  }
  function newPad() {
    var P = window.KJTB_PADS; if (!P || !P.newPadForm) return;
    newPadHost = el('div', 'kjtb-hlbar__newpad');
    P.newPadForm(function (tag) { newPadHost = null; if (tag) togglePad(tag); else drawBar(); }, newPadHost);
    drawBar();
  }
  /* colours kept only on this device before 4.33.0 (and bookmarks with a colour of their own)
     become bookmarks in a Study Pad named after the colour: nothing is lost, and they are saved */
  var migrating = false;
  function migrate() {
    var P = window.KJTB_PADS, A = api();
    if (migrating || !A || child() || !P || !P.ready || !P.ready() || !P.create) return;
    var hl = load(), jobs = [];
    Object.keys(hl).forEach(function (k) { var m = /^(.+)\.(\d+)$/.exec(k); if (!m) return; (hl[k] || []).forEach(function (h) { if (h && h.color && COLORS.indexOf(h.color) >= 0) jobs.push({ k: k, book: m[1], c: +m[2], v1: +h.v1, v2: +h.v2, color: h.color }); }); });
    records.forEach(function (r) { if (r.color && COLORS.indexOf(r.color) >= 0 && !(r.tags || []).some(function (t) { return P.isPad(t); })) jobs.push({ rec: r, color: r.color }); });
    if (!jobs.length) return;
    migrating = true;
    var pads = {}, i = 0;
    function padFor(c) { if (pads[c]) return Promise.resolve(pads[c]); return P.create(TT(NAMES[c]), P.hex(c)).then(function (t) { pads[c] = t; return t; }); }
    (function next() {
      if (i >= jobs.length) { migrating = false; paint(); return; }
      var j = jobs[i++];
      padFor(j.color).then(function (tag) {
        if (!tag) return;
        if (j.rec) { var t = (j.rec.tags || []).slice(); if (t.indexOf(tag) < 0) t.unshift(tag); return A.tags(j.rec.id, t.slice(0, 12)); }
        var r0 = records.filter(function (r) { return nb(r.book) === nb(j.book) && +r.chapter === j.c && +r.verse === j.v1; })[0];
        return Promise.resolve(r0 || A.bookmark({ translation: translation(), book: j.book, chapter: j.c, verse: j.v1, verse_end: j.v2 > j.v1 ? j.v2 : 0 })).then(function (item) {
          if (!item) return; var t = (item.tags || []).slice(); if (t.indexOf(tag) < 0) t.unshift(tag);
          return A.tags(item.id, t.slice(0, 12)).then(function () { var h = load(), list = (h[j.k] || []).filter(function (x) { return !(+x.v1 === j.v1 && +x.v2 === j.v2); }); if (list.length) h[j.k] = list; else delete h[j.k]; store(h); });
        });
      }).then(next, next);
    })();
  }
  window.addEventListener('kjtb-pads-changed', function () { setTimeout(migrate, 400); });
  window.addEventListener('kjtb-study-records', function () { setTimeout(migrate, 400); });
  function removeHighlight() {
    if (!sel) return; var s = sel;
    setDeviceHighlight(s.c, s.v1, s.v2, '');
    var jobs = records.filter(function (r) { return r.book === bookCode() && r.color && range(s.v1, s.v2).some(function (v) { return covers(r, s.c, v); }); })
      .map(function (r) { return api() ? api().bookmark({ translation: r.translation, book: r.book, chapter: r.chapter, verse: r.verse, color: '' }) : null; });
    Promise.all(jobs).then(function () { sel = null; asking = false; paint(); drawBar(); });
  }
  paint();
})();
/* KJT Local Bible 4.47.0 · marking part of a verse: select some words (press and hold, then drag), and a small bar
   offers four colours and "Underline". The marks are kept on this device, and on your account when you are signed
   in (merged with your other devices; they work offline and are sent when the internet is back). Tap a mark to remove it.
   Marks belong to one translation (the words differ between Bibles). */
(function () {
  'use strict';
  var root = document.querySelector('.kjtb'), reader = document.getElementById('kjtb-reader');
  if (!root || !reader) return;
  var KEY = 'kjtb_pmarks_v1', R = window.KJTB_READING || {}, KINDS = ['yellow', 'green', 'blue', 'pink', 'ul'];
  function TT(x) { return window.KJTB_T ? window.KJTB_T(x) : x; }
  function $(id) { return document.getElementById(id); }
  function load() { try { return JSON.parse(localStorage.getItem(KEY + '_' + (R.userId || 0))) || []; } catch (e) { return []; } }
  function store(l) { try { localStorage.setItem(KEY + '_' + (R.userId || 0), JSON.stringify(l)); } catch (e) {} }
  var marks = load();
  function tr() { return ($('kjtb-translation') || {}).value || ''; }
  function book() { return ($('kjtb-book') || {}).value || ''; }
  /* the verse's own words: its text, without the verse number and the buttons put beside it */
  function texts(p) {
    var out = [], w = document.createTreeWalker(p, NodeFilter.SHOW_TEXT, { acceptNode: function (n) { return n.parentNode.closest('sup, button, .kjtb-vmark') ? NodeFilter.FILTER_REJECT : NodeFilter.FILTER_ACCEPT; } });
    while (w.nextNode()) out.push(w.currentNode); return out;
  }
  function offsetOf(p, node, off) {
    var r = document.createRange(), n = 0; try { r.selectNodeContents(p); r.setEnd(node, off); } catch (e) { return -1; }
    texts(p).forEach(function (t) { if (t === node) n += off; else if (r.comparePoint(t, t.length) === 0) n += t.length; });
    return n;
  }
  function unwrap() { [].slice.call(reader.querySelectorAll('mark.kjtb-pm')).forEach(function (m) { var p = m.parentNode; while (m.firstChild) p.insertBefore(m.firstChild, m); m.remove(); p.normalize(); }); }
  function wrap(p, s, e, m) {
    var ts = texts(p), n = 0;
    ts.forEach(function (t) {
      var a = n, b = n + t.length; n = b;
      if (b <= s || a >= e) return;
      var from = Math.max(0, s - a), to = Math.min(t.length, e - a), node = t;
      if (to < node.length) node.splitText(to);
      if (from > 0) node = node.splitText(from);
      var mk = document.createElement('mark'); mk.className = 'kjtb-pm kjtb-pm--' + m.k; mk.dataset.id = m.id;
      node.parentNode.insertBefore(mk, node); mk.appendChild(node);
    });
  }
  function paint() {
    unwrap(); var t = tr(), b = book();
    marks.forEach(function (m) { if (m.d || m.tr !== t || m.b !== b) return; var p = reader.querySelector('p[data-c="' + m.c + '"][data-v="' + m.v + '"]'); if (p) wrap(p, m.s, m.e, m); });
  }
  /* ---------- the small bar ---------- */
  var bar = document.createElement('div'); bar.className = 'kjtb-pmbar'; bar.hidden = true; bar.setAttribute('role', 'toolbar'); root.appendChild(bar);
  var pending = null;
  function showBar(kind, data) {
    bar.innerHTML = ''; pending = data;
    var b = function (cls, label, fn) { var x = document.createElement('button'); x.type = 'button'; x.className = cls; x.setAttribute('aria-label', label); x.title = label; x.addEventListener('mousedown', function (e) { e.preventDefault(); }); x.addEventListener('click', fn); bar.appendChild(x); return x; };
    if (kind === 'new') {
      bar.appendChild(Object.assign(document.createElement('span'), { className: 'kjtb-pmbar__t', textContent: TT('Mark these words') }));
      ['yellow', 'green', 'blue', 'pink'].forEach(function (k) { b('kjtb-pmbar__c kjtb-pmbar__c--' + k, TT('Mark') + ': ' + TT(k[0].toUpperCase() + k.slice(1)), function () { add(k); }); });
      b('kjtb-pmbar__ul', TT('Underline'), function () { add('ul'); }).textContent = 'U';
    } else {
      bar.appendChild(Object.assign(document.createElement('span'), { className: 'kjtb-pmbar__t', textContent: '“' + (data.x || '').slice(0, 40) + ((data.x || '').length > 40 ? '…' : '') + '”' }));
      b('kjtb-pmbar__rm', TT('Remove this mark'), function () { remove(data.id); }).textContent = '🗑 ' + TT('Remove');
    }
    b('kjtb-pmbar__x', TT('Close'), hide).textContent = '✕';
    bar.hidden = false;
  }
  function hide() { bar.hidden = true; pending = null; }
  function uid() { return (Date.now().toString(36) + Math.random().toString(36).slice(2, 10)).slice(0, 20); }
  function add(k) {
    var d = pending; if (!d) return;
    var m = { id: uid(), tr: tr(), b: book(), c: d.c, v: d.v, s: d.s, e: d.e, k: k, u: Date.now(), x: d.x };
    marks.push(m); store(marks); try { window.getSelection().removeAllRanges(); } catch (e) {} hide(); paint(); sync();
    try { if (navigator.vibrate) navigator.vibrate(8); } catch (e) {}
  }
  function remove(id) { marks.forEach(function (m) { if (m.id === id) { m.d = 1; m.u = Date.now(); } }); store(marks); hide(); paint(); sync(); }
  /* choosing words */
  var timer = 0;
  document.addEventListener('selectionchange', function () {
    clearTimeout(timer); timer = setTimeout(function () {
      var s = window.getSelection(); if (!s || s.isCollapsed || !s.rangeCount) { if (pending && pending.s != null) hide(); return; }
      var r = s.getRangeAt(0), p1 = r.startContainer.parentElement && r.startContainer.parentElement.closest('p[data-v]'), p2 = r.endContainer.parentElement && r.endContainer.parentElement.closest('p[data-v]');
      if (r.startContainer.nodeType === 1) p1 = r.startContainer.closest('p[data-v]'); if (r.endContainer.nodeType === 1) p2 = r.endContainer.closest('p[data-v]');
      if (!p1 || p1 !== p2 || !reader.contains(p1) || !tr()) return;
      var a = offsetOf(p1, r.startContainer, r.startOffset), z = offsetOf(p1, r.endContainer, r.endOffset);
      if (a < 0 || z <= a) return;
      var full = texts(p1).map(function (t) { return t.data; }).join('');
      while (a < z && /\s/.test(full[a])) a++; while (z > a && /\s/.test(full[z - 1])) z--;
      if (z - a < 1) return;
      showBar('new', { c: +p1.dataset.c, v: +p1.dataset.v, s: a, e: z, x: full.slice(a, z) });
    }, 300);
  });
  reader.addEventListener('click', function (e) {
    var mk = e.target.closest && e.target.closest('mark.kjtb-pm'); if (!mk) return;
    var s = window.getSelection(); if (s && !s.isCollapsed) return;
    var m = marks.filter(function (x) { return x.id === mk.dataset.id; })[0]; if (!m) return;
    e.stopPropagation(); showBar('mark', m);
  }, true);
  /* ---------- keeping them on the account ---------- */
  var busy = false, again = false, st = 0;
  function sync() {
    clearTimeout(st); if (!R.signedIn || !R.ajax) return;
    st = setTimeout(function () {
      if (!navigator.onLine) return; if (busy) { again = true; return; } busy = true;
      var send = function (nonce) { return fetch(R.ajax, { method: 'POST', credentials: 'same-origin', body: new URLSearchParams({ action: 'kjtb_pmarks', nonce: nonce, data: JSON.stringify(load()) }) }).then(function (r) { return r.json(); }); };
      send(R.nonce).then(function (j) {
        if (j && j.success) return j;
        return fetch(R.ajax + '?action=kjtb_sync_nonce&clientUser=' + encodeURIComponent(R.userId || 0), { credentials: 'same-origin', cache: 'no-store' }).then(function (r) { return r.json(); }).then(function (n) { if (n && n.success) { R.nonce = n.data.nonce; return send(R.nonce); } });
      }).then(function (j) {
        if (j && j.success && Array.isArray(j.data && j.data.data)) {
          var server = {}; j.data.data.forEach(function (m) { server[m.id] = m; });
          var local = load(); local.forEach(function (m) { if (!server[m.id] || m.u > server[m.id].u) server[m.id] = m; });
          marks = Object.keys(server).map(function (k) { return server[k]; }); store(marks); paint();
        }
      }).catch(function () {}).then(function () { busy = false; if (again) { again = false; sync(); } });
    }, 1500);
  }
  window.addEventListener('online', sync);
  new MutationObserver(function () { setTimeout(paint, 30); }).observe(reader, { childList: true });
  ['kjtb-translation', 'kjtb-book', 'kjtb-chapter'].forEach(function (id) { var x = $(id); if (x) x.addEventListener('change', hide); });
  setTimeout(paint, 500); sync();
  window.KJTB_PMARKS = { all: function () { return marks.filter(function (m) { return !m.d; }); }, paint: paint };
})();
/* KJT Local Bible 4.48.0 · What the Holy Fathers say: under each chapter (opened when wanted), and for the chosen
   verse from the verse bar. Their words come from old public-domain translations (holy-fathers.php); they are
   kept on the device like the Bible, so they work offline once read. */
(function () {
  'use strict';
  var root = document.querySelector('.kjtb'), reader = document.getElementById('kjtb-reader');
  if (!root || !reader || !reader.parentNode) return;
  function TT(x) { return window.KJTB_T ? window.KJTB_T(x) : x; }
  function $(id) { return document.getElementById(id); }
  function el(tag, cls, text) { var n = document.createElement(tag); if (cls) n.className = cls; if (text != null) n.textContent = text; return n; }
  function ajax() { return (window.KJTB_OFFLINE_CONFIG && KJTB_OFFLINE_CONFIG.ajax) || (window.KJTB_READING && KJTB_READING.ajax) || '/wp-admin/admin-ajax.php'; }
  /* 4.49.0: the Fathers' portraits beside their words */
  var HFIMG = (function () { var sc = document.currentScript; return sc && sc.src ? sc.src.replace(/highlights\.js(\?.*)?$/, 'img/fathers/') : ''; })();
  var HFFACE = {}; 'clement-rome ignatius polycarp justin irenaeus athenagoras theophilus hippolytus cyprian thaumaturgus dionysius-alex methodius athanasius ephrem aphrahat basil cyril-jer nazianzen nyssa macarius hilary ambrose chrysostom augustine cassian cyril-alex leo vincent gregory-dialogist isaac damascene'.split(' ').forEach(function (k) { HFFACE[k] = 1; });
  var memo = {};
  function load(tr, b, c) {
    var k = tr + '|' + b + '|' + c; if (memo[k]) return memo[k];
    var u = new URL(ajax(), location.href); u.search = new URLSearchParams({ action: 'kjtb_data', op: 'fathers', tr: tr, book: b, ch: String(c), v: '1' });
    return (memo[k] = fetch(u.href, { credentials: 'omit' }).then(function (r) { return r.json(); }).then(function (j) { if (!j || !j.success) throw 0; return j.data; }).catch(function (e) { delete memo[k]; throw e; }));
  }
  function quote(it, names) {
    var q = el('div', 'kjtb-hf__q'), txt = String(it.q || ''), long = txt.length > 700;
    var body = el('div'); var show = function (all) { body.innerHTML = ''; (all ? txt : txt.slice(0, 600) + '…').split(/\n{2,}/).forEach(function (p) { body.appendChild(el('p', '', p.replace(/\n/g, ' '))); }); };
    show(!long); q.appendChild(body);
    if (long) { var m = el('button', 'kjtb-hf__more', TT('Read more')); m.type = 'button'; m.addEventListener('click', function () { show(true); m.remove(); }); q.appendChild(m); }
    var who = el('span', 'kjtb-hf__who'), av = HFIMG && HFFACE[it.a] ? el('img', 'kjtb-hf__av') : null;
    if (av) { av.src = HFIMG + it.a + '.webp?v=1'; av.alt = ''; av.loading = 'lazy'; av.width = 34; av.height = 34; who.appendChild(av); }
    var wn = el('span', '', '— ' + (names[it.a] || it.a)); if (it.s) wn.appendChild(el('small', '', ' · ' + it.s)); who.appendChild(wn); q.appendChild(who);
    q.setAttribute('lang', 'en'); q.setAttribute('dir', 'ltr'); q.setAttribute('data-kjt-notr', '');
    return q;
  }
  function render(box, d, only) {
    box.innerHTML = '';
    var items = (d.items || []).filter(function (it) { return !only || (only >= it.v && only <= Math.max(it.v, it.v2)); });
    if (!items.length) { box.appendChild(el('p', 'kjtb-hf__note', only ? TT('The Fathers say nothing on this verse in the writings we have.') : TT('Nothing from the Fathers on this chapter in the writings we have.'))); return; }
    if (only) items.forEach(function (it) { box.appendChild(quote(it, d.names || {})); });
    else {
      /* one fold for each verse (some chapters have hundreds of sayings): opened when wanted */
      var groups = {}, order = [];
      items.forEach(function (it) { var k = it.v + '-' + Math.max(it.v, it.v2); if (!groups[k]) { groups[k] = []; order.push(k); } groups[k].push(it); });
      order.forEach(function (k) {
        var g = groups[k], it = g[0], who = {}; g.forEach(function (x) { who[(d.names || {})[x.a] || x.a] = 1; });
        var dt = el('details', 'kjtb-hf__grp'), sm = el('summary');
        sm.appendChild(el('span', 'kjtb-hf__v', it.v ? TT('Verse') + ' ' + it.v + (it.v2 > it.v ? '–' + it.v2 : '') : TT('The whole chapter')));
        sm.appendChild(el('span', 'kjtb-hf__who2', Object.keys(who).slice(0, 3).join(', ') + (Object.keys(who).length > 3 ? '…' : '') + ' (' + g.length + ')'));
        dt.appendChild(sm);
        dt.addEventListener('toggle', function () { if (dt.open && !dt.dataset.made) { dt.dataset.made = '1'; g.forEach(function (x) { dt.appendChild(quote(x, d.names || {})); }); } });
        box.appendChild(dt);
      });
    }
    box.appendChild(el('p', 'kjtb-hf__note', TT('In English, from the Ante-Nicene and Nicene and Post-Nicene Fathers and the Catena Aurea (public domain).')));
  }
  /* under the chapter */
  var sec = el('details', 'kjtb-hf'); sec.appendChild(el('summary', '', '☦ ' + TT('What the Holy Fathers say on this chapter')));
  var inner = el('div', 'kjtb-hf__in'); sec.appendChild(inner);
  reader.parentNode.insertBefore(sec, reader.nextSibling);
  var where = '';
  function here() { return { tr: ($('kjtb-translation') || {}).value || '', b: ($('kjtb-book') || {}).value || '', c: +(($('kjtb-chapter') || {}).value || 0) }; }
  function check() {
    var h = here(), k = h.tr + '|' + h.b + '|' + h.c; if (k === where) return; where = k;
    sec.open = false; inner.innerHTML = ''; sec.hidden = !h.b || !h.c || reader.classList.contains('is-comparing');
  }
  sec.addEventListener('toggle', function () {
    if (!sec.open || inner.dataset.k === where) return; var h = here(); inner.dataset.k = where; inner.innerHTML = '<p class="kjtb-hf__note">' + TT('Loading…') + '</p>';
    load(h.tr, h.b, h.c).then(function (d) { render(inner, d, 0); }, function () { delete inner.dataset.k; inner.innerHTML = '<p class="kjtb-hf__note">' + TT('Open this once with internet: it is then kept on this device.') + '</p>'; });
  });
  new MutationObserver(function () { setTimeout(check, 20); }).observe(reader, { childList: true });
  check();
  /* ---------- 4.48.0: the original words (Greek or Hebrew) and the places of a verse ---------- */
  var memo2 = {};
  function load2(op, c) {
    var h = here(), k = op + '|' + h.tr + '|' + h.b + '|' + c; if (memo2[k]) return memo2[k];
    var u = new URL(ajax(), location.href); u.search = new URLSearchParams({ action: 'kjtb_data', op: op, tr: h.tr, book: h.b, ch: String(c), v: '1' });
    return (memo2[k] = fetch(u.href, { credentials: 'omit' }).then(function (r) { return r.json(); }).then(function (j) { if (!j || !j.success) throw 0; return j.data; }).catch(function (e) { delete memo2[k]; throw e; }));
  }
  var placesNow = {};
  function prefetchPlaces() { var h = here(); if (!h.b || !h.c) return; load2('places', h.c).then(function (d) { placesNow = { k: h.tr + h.b + h.c, d: d || {} }; }, function () {}); }
  new MutationObserver(function () { setTimeout(prefetchPlaces, 300); }).observe(reader, { childList: true });
  window.KJTB_HAS_PLACES = function (c, v) { var h = here(); return placesNow.k === h.tr + h.b + c && !!(placesNow.d[v] && placesNow.d[v].length); };
  window.KJTB_VERSE_WORDS = function (box, c, v) {
    box.textContent = TT('Loading…');
    load2('words', c).then(function (d) {
      var ws = (d.w || {})[v] || [], lex = d.lex || {}; box.innerHTML = '';
      if (!ws.length) { box.appendChild(el('p', 'kjtb-hf__note', TT('No original words for this verse.'))); return; }
      var heb = /^H/.test((ws[0] || [])[3] || '');
      var row = el('div', 'kjtb-ow'); row.setAttribute('dir', heb ? 'rtl' : 'ltr'); row.setAttribute('data-kjt-notr', '');
      var info = el('div', 'kjtb-ow__info'); info.setAttribute('data-kjt-notr', ''); info.setAttribute('dir', 'ltr');
      ws.forEach(function (w) {
        var b = el('button', 'kjtb-ow__w'); b.type = 'button';
        b.appendChild(el('span', 'kjtb-ow__o', w[0])); b.appendChild(el('span', 'kjtb-ow__t', w[1])); b.appendChild(el('span', 'kjtb-ow__g', w[2]));
        b.addEventListener('click', function () {
          [].forEach.call(row.children, function (x) { x.classList.remove('on'); }); b.classList.add('on');
          var L = lex[w[3]]; info.innerHTML = '';
          if (!L) { info.appendChild(el('p', 'kjtb-hf__note', w[3] || '')); return; }
          var hd = el('p', 'kjtb-ow__h'); hd.appendChild(el('strong', 'kjtb-ow__lemma', L[0])); hd.appendChild(document.createTextNode(' ' + L[1] + ' · ' + L[2] + ' · ')); hd.appendChild(el('small', '', w[3])); info.appendChild(hd);
          if (L[3]) info.appendChild(el('p', 'kjtb-ow__def', L[3]));
        });
        row.appendChild(b);
      });
      box.appendChild(row); box.appendChild(info);
      box.appendChild(el('p', 'kjtb-hf__note', TT('Tap a word for its meaning.') + ' ' + (heb ? TT('Hebrew text and lexicon: STEPBible.org (CC BY).') : TT('Greek text (Byzantine) and lexicon: STEPBible.org (CC BY).'))));
    }, function () { box.textContent = TT('Open this once with internet: it is then kept on this device.'); });
  };
  window.KJTB_VERSE_PLACES = function (box, c, v) {
    box.textContent = TT('Loading…');
    load2('places', c).then(function (d) {
      var ps = (d || {})[v] || []; box.innerHTML = '';
      if (!ps.length) { box.appendChild(el('p', 'kjtb-hf__note', TT('No places in this verse.'))); return; }
      var map = el('iframe', 'kjtb-pl__map'); map.setAttribute('loading', 'lazy'); map.title = TT('Map');
      function show(p) { var la = p[2], lo = p[3], dz = p[1] === 'region' ? 0.6 : 0.12; map.src = 'https://www.openstreetmap.org/export/embed.html?bbox=' + (lo - dz) + ',' + (la - dz * .8) + ',' + (lo + dz) + ',' + (la + dz * .8) + '&layer=mapnik&marker=' + la + ',' + lo; }
      var list = el('div', 'kjtb-pl');
      ps.forEach(function (p, i) {
        var it = el('div', 'kjtb-pl__it'); var b = el('button', 'kjtb-pl__n'); b.type = 'button';
        b.appendChild(el('strong', '', p[0])); b.appendChild(el('small', '', ' · ' + p[1] + (p[5] ? ' · ' + TT('today') + ': ' + p[5] : '') + (p[4] < 300 ? ' · ' + TT('place uncertain') : '')));
        b.addEventListener('click', function () { show(p); });
        var a = el('a', 'kjtb-pl__go', '🗺 ' + TT('Open in maps')); a.href = 'geo:' + p[2] + ',' + p[3] + '?q=' + p[2] + ',' + p[3] + '(' + encodeURIComponent(p[0]) + ')'; a.rel = 'noopener';
        if (!document.documentElement.classList.contains('kjt-native')) { a.href = 'https://www.openstreetmap.org/?mlat=' + p[2] + '&mlon=' + p[3] + '#map=12/' + p[2] + '/' + p[3]; a.target = '_blank'; }
        it.appendChild(b); it.appendChild(a); list.appendChild(it);
      });
      box.appendChild(list);
      if (navigator.onLine) { box.appendChild(map); show(ps[0]); }
      box.appendChild(el('p', 'kjtb-hf__note', TT('Places: OpenBible.info (CC BY). Map: © OpenStreetMap contributors.')));
    }, function () { box.textContent = TT('Open this once with internet: it is then kept on this device.'); });
  };
  /* for the chosen verse (the verse bar) */
  window.KJTB_FATHERS_VERSE = function (box, c, v) {
    var h = here(); box.textContent = TT('Loading…');
    load(h.tr, h.b, c).then(function (d) { render(box, d, v); }, function () { box.textContent = TT('Open this once with internet: it is then kept on this device.'); });
  };
})();
