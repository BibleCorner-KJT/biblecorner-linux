/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Local Bible - Study Pads (3.9.4)
   As in AndBible, a Study Pad belongs to a tag: one page that mixes your own
   text entries with the passages that have that tag, in your order, each with
   an indent level. Shown as "Study Pads" in My Bible study.
   - Open a pad to read it as one document: headings and notes, passages with
     their verse text and notes. Tap a passage to open it in the reader.
   - Add or edit text (simple formatting: **bold**, *italic*, # heading,
     - list), add passages (gives them the tag), move items up and down,
     indent and outdent, remove items.
   - Signed in: saved to the account. Guests: saved on this device.
   Works the same on the Arabic page (translated and mirrored). */
(function () {
  'use strict';
  /* wait until My Bible study is ready (it sets up its connection after loading your bookmarks) */
  var tries = 0;
  (function wait() { if (window.KJTB_STUDY_API) start(); else if (tries++ < 150) setTimeout(wait, 100); })();
  function start() {
  var API = window.KJTB_STUDY_API; if (!API) return;
  var panel = API.panel || document.getElementById('kjtb-study'); if (!panel) return;
  var saved = panel.querySelector('#kjtb-saved'); if (!saved) return;
  var GUEST = !!API.guest, LKEY = 'kjtb_studypads_guest', pads = {}, openTag = null, records = API.records();
  function T(x) { try { return (window.KJTB_T && window.KJTB_T(x)) || x; } catch (e) { return x; } }

  /* ---------- storage ---------- */
  function ajax(op, data) {
    var body = new URLSearchParams(Object.assign({ action: 'kjtb_studypads', nonce: (window.KJTB_STUDY || {}).nonce || '', op: op }, data || {}));
    return fetch((window.KJTB_STUDY || {}).ajax, { method: 'POST', credentials: 'same-origin', headers: { 'Content-Type': 'application/x-www-form-urlencoded' }, body: body })
      .then(function (r) { return r.json(); }).then(function (j) { if (!j.success) throw new Error((j.data && j.data.message) || 'Could not save the Study Pad.'); return j.data; });
  }
  /* 3.9.5: exact colours (AndBible label colours come in unchanged); 3.9.4 colour names are converted */
  var PALETTE = ['#e53935', '#fb8c00', '#fdd835', '#c0ca33', '#43a047', '#00897b', '#00acc1', '#1e88e5', '#3949ab', '#8e24aa', '#d81b60', '#6d4c41'];
  var NAMED = { yellow: '#fdd835', green: '#43a047', blue: '#1e88e5', pink: '#d81b60', purple: '#8e24aa' };
  function hex(c) { c = String(c || '').toLowerCase(); if (NAMED[c]) return NAMED[c]; return /^#[0-9a-f]{6}$/.test(c) ? c : ''; }
  function fromList(list) { var o = {}; (list || []).forEach(function (p) { if (p && p.tag) { p.color = hex(p.color); o[p.tag] = p; } }); return o; }
  function changed() { try { window.dispatchEvent(new CustomEvent('kjtb-pads-changed')); } catch (e) {} }
  /* 4.34.0: signed in, Study Pads are also kept on the device: they open and can be changed without a
     connection; changes wait in a queue and are sent when the connection is back. A pad changed on
     another device in the meantime is combined with yours on the server, so no passage or text is lost. */
  var UID = +((window.KJTB_OFFLINE_CONFIG || {}).userId || 0), CKEY = 'kjtb_studypads_u' + UID, queue = [], flushing = null;
  function cacheRead() { try { var c = JSON.parse(localStorage.getItem(CKEY)); return c && typeof c === 'object' ? c : null; } catch (e) { return null; } }
  function cacheWrite() { if (GUEST || !UID) return; try { localStorage.setItem(CKEY, JSON.stringify({ pads: pads, queue: queue })); } catch (e) {} syncState(); }
  function syncState() { try { window.dispatchEvent(new CustomEvent('kjtb-sync-state', { detail: { pads: queue.length } })); } catch (e) {} }
  function offline(e) { return !navigator.onLine || (e && (e.name === 'TypeError' || e.net)); }
  function fromServer(list) {
    var o = fromList(list);
    /* passages added to a pad on this device but not sent yet stay in view */
    queue.forEach(function (q) { if (q.op === 'save' && q.pad) o[q.pad.tag] = q.pad; else if (q.op === 'delete') delete o[q.tag]; });
    Object.keys(o).forEach(function (t) { if (o[t].updated && !o[t].base) o[t].base = o[t].updated; });
    return o;
  }
  function flush() {
    if (GUEST || !queue.length || !navigator.onLine) return Promise.resolve();
    if (flushing) return flushing;
    var fresh = window.KJTB_OFFLINE && KJTB_OFFLINE.fresh ? Promise.resolve(KJTB_OFFLINE.fresh()).catch(function () {}) : Promise.resolve();
    flushing = fresh.then(function next() {
      if (!queue.length) return;
      var q = queue[0], req = q.op === 'delete' ? ajax('delete', { tag: q.tag }) : ajax('save', { pad: JSON.stringify(q.pad), merge: '1' });
      return req.then(function (d) { queue.shift(); pads = fromServer(d.pads); cacheWrite(); return next(); },
        function (e) { if (offline(e)) throw e; queue.shift(); cacheWrite(); say(e.message); return next(); });
    }).then(function () { flushing = null; draw(); changed(); if (API.tell) API.tell(); }, function () { flushing = null; });
    return flushing;
  }
  function enqueue(item) {
    var tag = item.op === 'delete' ? item.tag : item.pad.tag;
    queue = queue.filter(function (q) { return (q.op === 'delete' ? q.tag : q.pad.tag) !== tag; }); queue.push(item); cacheWrite();
  }
  function load() {
    if (GUEST) { try { pads = fromList(Object.values(JSON.parse(localStorage.getItem(LKEY)) || {})); } catch (e) { pads = {}; } loaded = true; draw(); changed(); upgrade(); return; }
    var c = cacheRead();
    if (c && !loaded) { queue = Array.isArray(c.queue) ? c.queue : []; pads = fromList(Object.values(c.pads || {})); loaded = true; draw(); changed(); syncState(); }
    if (!navigator.onLine) return;
    flush().then(function () { return ajax('get'); }).then(function (d) { pads = fromServer(d.pads); loaded = true; cacheWrite(); draw(); changed(); upgrade(); }).catch(function () { draw(); });
  }
  /* 4.32.0: hashtags are no more: every hashtag still on a bookmark becomes a Study Pad of the same name
     (with its passages), so nothing is lost. A child's picture stickers stay as they are. */
  var loaded = false, upgrading = false;
  function prettyName(tag) { var n = String(tag).replace(/[-_]+/g, ' ').trim(); return n.charAt(0).toUpperCase() + n.slice(1); }
  function upgrade() {
    if (!loaded || upgrading || (API.child && API.child())) return;
    var st = API.stickers || {}, todo = {}, recs = API.records();
    recs.forEach(function (r) { (r.tags || []).forEach(function (t) { if (t && !pads[t] && !st[t]) todo[t] = 1; }); });
    var list = Object.keys(todo).sort(); if (!list.length) return;
    upgrading = true;
    var i = 0, n = Object.keys(pads).length;
    (function next() {
      if (i >= list.length) { upgrading = false; draw(); return; }
      var t = list[i++], pad = { tag: t, items: [], color: PALETTE[(n++) % PALETTE.length] }, nm = prettyName(t); if (nm !== t) pad.name = nm;
      Promise.resolve(save(pad)).then(next, next);
    })();
  }
  function save(pad) {
    pad.updated = Math.floor(Date.now() / 1000); pad.color = hex(pad.color); pads[pad.tag] = pad; changed();
    if (GUEST) { try { localStorage.setItem(LKEY, JSON.stringify(pads)); } catch (e) {} return Promise.resolve(); }
    enqueue({ op: 'save', pad: pad });
    return flush().then(function () {
      if (queue.length) say(T('Saved on this device. It will sync when you are back online.'));
    });
  }
  function remove(tag) {
    delete pads[tag]; changed();
    if (GUEST) { try { localStorage.setItem(LKEY, JSON.stringify(pads)); } catch (e) {} return Promise.resolve(); }
    enqueue({ op: 'delete', tag: tag });
    return flush();
  }
  window.addEventListener('online', function () { flush(); });
  /* coming back to the app or the tab: bring in what changed on your other devices */
  var lastPull = Date.now();
  document.addEventListener('visibilitychange', function () { if (!document.hidden && !GUEST && navigator.onLine && Date.now() - lastPull > 20000) { lastPull = Date.now(); load(); } });

  /* ---------- safe text ---------- */
  var ALLOWED = { P: 1, BR: 1, B: 1, STRONG: 1, I: 1, EM: 1, U: 1, S: 1, UL: 1, OL: 1, LI: 1, H1: 1, H2: 1, H3: 1, H4: 1, BLOCKQUOTE: 1, A: 1 };
  function clean(html) {
    var doc = new DOMParser().parseFromString('<div>' + String(html || '') + '</div>', 'text/html'), root = doc.body.firstChild;
    (function walk(node) {
      [].slice.call(node.childNodes).forEach(function (c) {
        if (c.nodeType === 3) return;
        if (c.nodeType !== 1 || !ALLOWED[c.tagName]) { if (c.nodeType === 1 && !/^(SCRIPT|STYLE|IFRAME|OBJECT)$/.test(c.tagName)) { walk(c); while (c.firstChild) node.insertBefore(c.firstChild, c); } node.removeChild(c); return; }
        [].slice.call(c.attributes).forEach(function (a) { if (!(c.tagName === 'A' && a.name === 'href' && /^(https?:|mailto:)/i.test(a.value))) c.removeAttribute(a.name); });
        if (c.tagName === 'A') { c.setAttribute('target', '_blank'); c.setAttribute('rel', 'noopener'); }
        walk(c);
      });
    })(root);
    return root.innerHTML;
  }
  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); }
  function markdown(text) {
    var out = [];
    String(text || '').replace(/\r\n?/g, '\n').split(/\n{2,}/).forEach(function (block) {
      var items = [], para = [];
      block.trim().split('\n').forEach(function (line) {
        var l = esc(line.trim()).replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>').replace(/(^|[^*])\*(?!\s)(.+?)(?!\s)\*(?!\*)/g, '$1<em>$2</em>');
        var h = l.match(/^(#{1,3})\s+(.+)$/);
        if (h) { if (para.length) { out.push('<p>' + para.join('<br>') + '</p>'); para = []; } out.push('<h' + (h[1].length + 1) + '>' + h[2] + '</h' + (h[1].length + 1) + '>'); return; }
        var li = l.match(/^[-\u2022*]\s+(.+)$/); if (li) { items.push('<li>' + li[1] + '</li>'); return; }
        if (items.length) { out.push('<ul>' + items.join('') + '</ul>'); items = []; }
        if (l) para.push(l);
      });
      if (items.length) out.push('<ul>' + items.join('') + '</ul>');
      if (para.length) out.push('<p>' + para.join('<br>') + '</p>');
    });
    return out.join('');
  }
  function toMarkdown(html) {
    var d = document.createElement('div'); d.innerHTML = clean(html); var lines = [];
    (function walk(node) {
      [].slice.call(node.childNodes).forEach(function (c) {
        if (c.nodeType === 3) { if (c.nodeValue.trim()) lines.push(c.nodeValue.trim()); return; }
        var t = c.tagName, inner = function () { return c.innerHTML.replace(/<br\s*\/?>/gi, '\n').replace(/<\/?(strong|b)>/gi, '**').replace(/<\/?(em|i)>/gi, '*').replace(/<[^>]+>/g, '').replace(/&nbsp;/g, ' ').replace(/&amp;/g, '&').replace(/&lt;/g, '<').replace(/&gt;/g, '>'); };
        if (/^H[1-4]$/.test(t)) lines.push('#'.repeat(Math.max(1, +t[1] - 1)) + ' ' + inner(), '');
        else if (t === 'UL' || t === 'OL') { [].slice.call(c.children).forEach(function (li) { var x = document.createElement('div'); x.innerHTML = li.innerHTML; lines.push('- ' + x.textContent.trim()); }); lines.push(''); }
        else if (t === 'P' || t === 'BLOCKQUOTE') lines.push(inner(), '');
        else lines.push(inner());
      });
    })(d);
    return lines.join('\n').replace(/\n{3,}/g, '\n\n').trim();
  }

  /* ---------- helpers ---------- */
  function ref(r) { return [r.translation, String(r.book || '').toUpperCase(), +r.chapter, +r.verse || 0].join('|'); }
  function tagged(tag) { return records.filter(function (r) { return (r.tags || []).indexOf(tag) >= 0; }); }
  function padOf(tag) { return pads[tag] || { tag: tag, items: [] }; }
  /* the pad's items, in order: its own items (passages still tagged), then tagged passages not placed yet */
  function items(tag) {
    var pad = padOf(tag), have = {}, byRef = {}, out = [];
    tagged(tag).forEach(function (r) { byRef[ref(r)] = r; });
    (pad.items || []).forEach(function (it) { if (it.t === 'text') out.push(it); else if (byRef[it.ref] && !have[it.ref]) { have[it.ref] = 1; out.push({ t: 'bm', ref: it.ref, indent: it.indent || 0 }); } });
    Object.keys(byRef).forEach(function (k) { if (!have[k]) out.push({ t: 'bm', ref: k, indent: 0 }); });
    return { list: out, byRef: byRef };
  }
  function el(tag, cls, text) { var n = document.createElement(tag); if (cls) n.className = cls; if (text != null) n.textContent = text; return n; }
  function btn(cls, text, title, fn) { var b = el('button', cls, text); b.type = 'button'; if (title) { b.title = title; b.setAttribute('aria-label', title); } b.addEventListener('click', fn); return b; }
  var msg = el('p', 'kjtb-pads__msg', ''); msg.setAttribute('role', 'status');
  function say(t) { msg.textContent = t || ''; }
  function newId() { return 'n' + Date.now().toString(36) + Math.random().toString(36).slice(2, 7); }
  function cleanTag(s) { var t = String(s || '').trim().replace(/^#/, '').replace(/[^\p{L}\p{N}_-]+/gu, '-').replace(/^-+|-+$/g, '').slice(0, 30).toLowerCase(); return t; }

  /* ---------- the section ---------- */
  var box = el('details', 'kjtb-pads'); box.id = 'kjtb-pads';
  var sum = el('summary', 'kjtb-pads__summary');var nbi = el('span', 'kjtb-svgic kjtb-nb kjtb-pads__nb'); nbi.setAttribute('aria-hidden', 'true'); nbi.innerHTML = '<svg viewBox="0 0 24 24" focusable="false"><rect x="5.5" y="2" width="14.5" height="20" rx="2.2" fill="currentColor"/><path d="M3.5 6h4M3.5 10h4M3.5 14h4M3.5 18h4" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/><path d="M10.5 7.5h6.5M10.5 11h6.5" stroke="#fff" stroke-width="1.5" stroke-linecap="round" opacity=".85"/></svg>'; sum.appendChild(nbi); sum.appendChild(el('span', '', 'Study Pads')); var count = el('span', 'kjtb-pads__count', ''); sum.appendChild(count);
  var body = el('div', 'kjtb-pads__body');
  box.appendChild(sum); box.appendChild(body); saved.parentNode.insertBefore(box, saved);
  /* 4.32.0: open unless you closed it (Study Pads are now the way to gather passages) */
  try { box.open = localStorage.getItem('kjtb_pads_open') !== '0'; } catch (e) { box.open = true; }
  box.addEventListener('toggle', function () { try { localStorage.setItem('kjtb_pads_open', box.open ? '1' : '0'); } catch (e) {} });

  /* 4.9.11: rename a hashtag everywhere (every bookmark that has it, and its Study Pad), or remove it.
     Uses the same saving as editing one bookmark's tags, so it works signed in, offline and as a guest. */
  function retag(oldTag, newTag, progress) {
    var list = API.records().filter(function (r) { return (r.tags || []).indexOf(oldTag) >= 0; }), i = 0;
    function next() {
      if (i >= list.length) return Promise.resolve(list.length);
      var r = list[i++], tags = (r.tags || []).map(function (t) { return t === oldTag ? newTag : t; }).filter(function (t, k, a) { return t && a.indexOf(t) === k; });
      if (progress) progress(i, list.length);
      return API.tags(r.id, tags).then(next);
    }
    return next().then(function (n) {
      records = API.records();
      if (!pads[oldTag]) return n;
      var pad = JSON.parse(JSON.stringify(pads[oldTag]));
      if (!newTag) return remove(oldTag).then(function () { return n; });
      if (pads[newTag]) { var into = JSON.parse(JSON.stringify(pads[newTag])), have = {}; (into.items || []).forEach(function (it) { have[it.t === 'text' ? 't' + it.id : 'b' + it.ref] = 1; }); (pad.items || []).forEach(function (it) { if (!have[it.t === 'text' ? 't' + it.id : 'b' + it.ref]) into.items.push(it); }); pad = into; }
      pad.tag = newTag;
      return save(pad).then(function () { return remove(oldTag); }).then(function () { return n; });
    });
  }
  function nameOf(tag) { return (pads[tag] && pads[tag].name) || tag; }
  function allTags() { return Object.keys(pads).sort(function (a, b) { return nameOf(a).localeCompare(nameOf(b)); }); }
  function plainTags() { var t = {}; records.forEach(function (r) { (r.tags || []).forEach(function (x) { if (!pads[x]) t[x] = 1; }); }); return Object.keys(t).sort(); }
  /* the colour palette (+ a custom colour) */
  function palette(current, onPick) {
    var row = el('div', 'kjtb-palette'); row.setAttribute('role', 'group'); row.setAttribute('aria-label', 'Study Pad colour');
    PALETTE.forEach(function (c) { var b = btn('kjtb-palette__c' + (c === current ? ' on' : ''), '', 'Colour ' + c, function () { onPick(c); }); b.style.background = c; row.appendChild(b); });
    var custom = document.createElement('input'); custom.type = 'color'; custom.className = 'kjtb-palette__custom'; custom.value = current || '#c9a227'; custom.title = 'Choose any colour'; custom.setAttribute('aria-label', 'Choose any colour');
    custom.addEventListener('change', function () { onPick(custom.value.toLowerCase()); }); row.appendChild(custom);
    return row;
  }
  /* a new Study Pad: name (or an existing tag) and colour */
  /* 4.33.0: a new Study Pad gets a colour no other Study Pad has yet (when there is one) */
  function freeColour() { var used = {}; Object.keys(pads).forEach(function (t) { used[hex(pads[t].color)] = 1; }); for (var i = 0; i < PALETTE.length; i++) if (!used[PALETTE[i]]) return PALETTE[i]; return PALETTE[Object.keys(pads).length % PALETTE.length]; }
  function newPadForm(onDone, host) {
    var f = el('div', 'kjtb-newpad'), name = document.createElement('input'), colour = freeColour();
    name.type = 'text'; name.maxLength = 60; name.placeholder = T('Name of the Study Pad (e.g. Prayer)'); name.setAttribute('aria-label', T('Name of the Study Pad (e.g. Prayer)'));
    name.addEventListener('keydown', function (e) { if (e.key === 'Enter') { e.preventDefault(); createB.click(); } });
    var pal = el('div', ''); function drawPal() { pal.innerHTML = ''; pal.appendChild(palette(colour, function (c) { colour = c; drawPal(); })); } drawPal();
    var bar = el('div', 'kjtb-newpad__bar');
    var createB = btn('kjtb-btn-primary', T('Create'), null, function () {
      var nm = name.value.trim().slice(0, 60), tag = cleanTag(nm); if (!tag) { say(T('Use letters or numbers for the name.')); name.focus(); return; }
      var pad = pads[tag] || { tag: tag, items: [] }; pad.color = pad.color || colour; if (!pads[tag] && nm !== tag) pad.name = nm;
      save(pad).then(function () { f.remove(); onDone && onDone(tag); });
    }); bar.appendChild(createB);
    bar.appendChild(btn('kjtb-newpad__cancel', 'Cancel', null, function () { f.remove(); onDone && onDone(null); }));
    f.appendChild(el('strong', '', T('New Study Pad'))); f.appendChild(name); f.appendChild(pal); f.appendChild(bar);
    if (host) host.appendChild(f);
    setTimeout(function () { name.focus({ preventScroll: true }); }, 30);
    return f;
  }
  function draw() { records = API.records(); if (openTag) drawPad(openTag); else drawList(); }
  function drawList() {
    var tags = allTags(); count.textContent = '(' + tags.length + ')';
    body.innerHTML = ''; body.appendChild(el('p', 'kjtb-pads__intro', 'A Study Pad gathers passages under one name and colour, with your own notes between them, in your order. Its passages are highlighted in its colour.'));
    var grid = el('div', 'kjtb-pads__grid');
    tags.forEach(function (tag) {
      var x = items(tag), texts = x.list.filter(function (i) { return i.t === 'text'; }).length, passages = x.list.length - texts;
      var card = btn('kjtb-pads__card', '', T('Open the Study Pad') + ': ' + nameOf(tag), function () { openTag = tag; drawPad(tag); });
      var pc = (pads[tag] && pads[tag].color) || '#c9a227', ini = (pads[tag] && pads[tag].icon) || (nameOf(tag).trim().charAt(0) || '·').toUpperCase();
      /* 4.78.0 (as in the Linux app): each Study Pad a card in its own colour, with its icon or first letter */
      card.style.setProperty('--pc', pc); card.classList.add('kjtb-pads__card--col');
      var dot = el('span', 'kjtb-pads__dot has-icon', ini); dot.style.background = pc;
      card.appendChild(dot); card.appendChild(el('strong', '', nameOf(tag)));
      card.appendChild(el('small', '', passages + ' ' + (passages === 1 ? 'passage' : 'passages') + ' \u00b7 ' + texts + ' ' + (texts === 1 ? 'note' : 'notes')));
      grid.appendChild(card);
    });
    if (!tags.length) grid.appendChild(el('p', 'kjtb-pads__empty', 'No Study Pads yet. Create one below, or import them from AndBible.'));
    body.appendChild(grid);
    var nb = btn('kjtb-pads__new', '\uFF0B New Study Pad', null, function () { nb.hidden = true; newPadForm(function (tag) { nb.hidden = false; if (tag) { openTag = tag; drawPad(tag); } }, slot); });
    var slot = el('div', ''); body.appendChild(nb); body.appendChild(slot);
    body.appendChild(msg);
  }

  var verseCache = {};
  function drawPad(tag) {
    var x = items(tag), list = x.list;
    body.innerHTML = '';
    var head = el('div', 'kjtb-pad__head');
    head.appendChild(btn('kjtb-pad__back', '\u2190 All Study Pads', null, function () { openTag = null; drawList(); }));
    /* 4.38.0: Edit Study Pad - its name, icon, colour and a short description, in one window */
    var badge = el('span', 'kjtb-pad__badge', (pads[tag] && pads[tag].icon) || ''); badge.style.background = (pads[tag] && pads[tag].color) || '#ddd'; badge.setAttribute('aria-hidden', 'true'); head.appendChild(badge);
    head.appendChild(el('h4', 'kjtb-pad__title', nameOf(tag)));
    head.appendChild(btn('kjtb-pad__rename', '✏️ ' + T('Edit Study Pad'), T('Edit Study Pad'), function () { renRow.hidden = !renRow.hidden; if (!renRow.hidden) nameIn.focus(); }));
    var renRow = el('form', 'kjtb-pad__renform kjtb-pad__edit'); renRow.hidden = true;
    var cur = padOf(tag), pick = { color: hex((pads[tag] && pads[tag].color) || '') || freeColour(), icon: (pads[tag] && pads[tag].icon) || '' };
    var nameIn = document.createElement('input'); nameIn.type = 'text'; nameIn.maxLength = 60; nameIn.value = nameOf(tag); nameIn.setAttribute('aria-label', T('Study Pad name'));
    var l1 = el('label', 'kjtb-pad__field', T('Name')); l1.appendChild(nameIn); renRow.appendChild(l1);
    var preview = el('span', 'kjtb-pad__badge kjtb-pad__badge--big'); var showPick = function () { preview.textContent = pick.icon; preview.style.background = pick.color; };
    var iconRow = el('div', 'kjtb-pad__icons'); iconRow.setAttribute('role', 'group'); iconRow.setAttribute('aria-label', T('Icon'));
    ['', '☦', '✝️', '📖', '🙏', '🕊️', '🕯️', '⛪', '🔥', '❤️', '⭐', '👑', '🐑', '🌿', '🍇', '🍞', '💧', '⚓', '🗝️', '🛡️', '⚔️', '📜', '✨', '🌅', '⛰️', '🌍', '👨‍👩‍👧', '⚖️', '🎵', '💡'].forEach(function (ic) {
      var b = btn('kjtb-pad__icon' + (ic === pick.icon ? ' on' : ''), ic || '∅', ic ? T('Icon') + ' ' + ic : T('No icon'), function () { pick.icon = ic; [].forEach.call(iconRow.children, function (x) { x.classList.toggle('on', x === b); }); showPick(); });
      iconRow.appendChild(b);
    });
    var own = document.createElement('input'); own.type = 'text'; own.maxLength = 4; own.className = 'kjtb-pad__iconown'; own.placeholder = T('Other'); own.setAttribute('aria-label', T('Another emoji'));
    own.addEventListener('input', function () { var v = own.value.trim(); if (v) { pick.icon = Array.from(v).slice(0, 2).join(''); [].forEach.call(iconRow.children, function (x) { x.classList.remove('on'); }); showPick(); } }); iconRow.appendChild(own);
    var l2 = el('div', 'kjtb-pad__field'); var l2h = el('span', 'kjtb-pad__lab', T('Icon')); l2h.appendChild(preview); l2.appendChild(l2h); l2.appendChild(iconRow); renRow.appendChild(l2);
    var l3 = el('div', 'kjtb-pad__field'); l3.appendChild(el('span', 'kjtb-pad__lab', T('Colour'))); var palHost = el('div', '');
    var drawPal = function () { palHost.innerHTML = ''; palHost.appendChild(palette(pick.color, function (c) { pick.color = c; drawPal(); showPick(); })); }; drawPal(); l3.appendChild(palHost); renRow.appendChild(l3);
    var descIn = document.createElement('textarea'); descIn.maxLength = 300; descIn.rows = 2; descIn.value = (pads[tag] && pads[tag].desc) || ''; descIn.placeholder = T('What this Study Pad is about (optional)');
    var l4 = el('label', 'kjtb-pad__field', T('Description')); l4.appendChild(descIn); renRow.appendChild(l4);
    showPick();
    var bar2 = el('div', 'kjtb-newpad__bar'); var okB = el('button', 'kjtb-btn-primary', T('Save')); okB.type = 'submit'; bar2.appendChild(okB);
    bar2.appendChild(btn('kjtb-pad__cancel', T('Cancel'), null, function () { renRow.hidden = true; })); renRow.appendChild(bar2);
    renRow.addEventListener('submit', function (e) {
      e.preventDefault();
      var nm = nameIn.value.trim().slice(0, 60); if (!nm) { say(T('Give the Study Pad a name.')); nameIn.focus(); return; }
      var pad = JSON.parse(JSON.stringify(padOf(tag))); pad.tag = tag; if (nm !== tag) pad.name = nm; else delete pad.name;
      pad.color = pick.color; if (pick.icon) pad.icon = pick.icon; else delete pad.icon;
      var d = descIn.value.trim().slice(0, 300); if (d) pad.desc = d; else delete pad.desc;
      okB.disabled = true;
      save(pad).then(function () { say('✓ ' + T('Saved.')); drawPad(tag); }).catch(function (er) { okB.disabled = false; say((er && er.message) || 'Could not save. Please try again.'); });
    });
    if (pads[tag]) head.appendChild(btn('kjtb-pad__delete', 'Delete Study Pad', 'Delete Study Pad', function () {
      if (!window.confirm(T('Delete this Study Pad and its own notes? Its passages stay in your saved passages.'))) return;
      /* 4.32.0: the passages leave the pad as well, so it does not come back on its own */
      retag(tag, '', function (i, n) { say(T('Deleting\u2026') + ' ' + i + ' / ' + n); }).then(function () { say(''); openTag = null; drawList(); });
    }));
    body.appendChild(head); body.appendChild(renRow);
    if (pads[tag] && pads[tag].desc) body.appendChild(el('p', 'kjtb-pad__desc', pads[tag].desc));
    var ol = el('ol', 'kjtb-pad__items'), need = [];
    if (!list.length) ol.appendChild(el('li', 'kjtb-pad__empty', 'This Study Pad is empty. Add text or passages below.'));
    list.forEach(function (it, i) {
      var li = el('li', 'kjtb-pad__item kjtb-pad__item--' + it.t); li.style.marginInlineStart = (Math.min(4, it.indent || 0) * 1.6) + 'rem';
      if (it.t === 'text') { var t = el('div', 'kjtb-pad__text'); t.innerHTML = clean(it.html); li.appendChild(t); }
      else {
        var r = x.byRef[it.ref];
        var open = btn('kjtb-pad__ref', API.label(r), 'Open in the reader', function () { if (API.open) { API.open(r); return; } var c2 = +(r.chapter_end || 0), e = r.verse_end && +r.verse_end ? '-' + (c2 && c2 !== +r.chapter ? c2 + ':' : '') + r.verse_end : ''; location.hash = '#/read/' + [r.translation, r.book, r.chapter].map(encodeURIComponent).join('/') + '/' + ((r.verse || 0) + e); });
        li.appendChild(open);
        var v = el('p', 'kjtb-pad__verse', verseCache[r.id] || 'Loading verse text\u2026'); li.appendChild(v); if (!verseCache[r.id]) need.push([r.id, v]);
        if ((r.note || '').trim()) li.appendChild(el('p', 'kjtb-pad__note', '\u270E ' + r.note.trim()));
        fathersOn(r, li, tag, list, i);
      }
      var tools = el('div', 'kjtb-pad__tools');
      tools.appendChild(btn('kjtb-ic', '\u25B2', 'Move up', function () { move(tag, list, i, -1); }));
      tools.appendChild(btn('kjtb-ic', '\u25BC', 'Move down', function () { move(tag, list, i, 1); }));
      tools.appendChild(btn('kjtb-ic', '\u21E4', 'Outdent', function () { indent(tag, list, i, -1); }));
      tools.appendChild(btn('kjtb-ic', '\u21E5', 'Indent', function () { indent(tag, list, i, 1); }));
      if (it.t === 'text') tools.appendChild(btn('kjtb-ic', '\u270E', 'Edit text', function () { editor(tag, list, i, li); }));
      tools.appendChild(btn('kjtb-ic kjtb-ic--del', '\u2715', it.t === 'text' ? 'Delete text' : 'Remove from this Study Pad', function () { drop(tag, list, i); }));
      li.appendChild(tools); ol.appendChild(li);
    });
    body.appendChild(ol);
    var add = el('div', 'kjtb-pad__add');
    add.appendChild(btn('kjtb-btn-primary', '\uFF0B Add text', null, function () { editor(tag, list, -1, null); }));
    var others = records.filter(function (r) { return (r.tags || []).indexOf(tag) < 0; });
    if (others.length) {
      var selp = el('select', 'kjtb-pad__pick'); selp.setAttribute('aria-label', 'Add a passage');
      selp.appendChild(new Option('\uFF0B Add a passage\u2026', ''));
      others.slice().sort(function (a, b) { return API.label(a).localeCompare(API.label(b)); }).forEach(function (r) { selp.appendChild(new Option(API.label(r), r.id)); });
      selp.addEventListener('change', function () {
        var r = records.find(function (y) { return y.id === selp.value; }); if (!r) return;
        API.tags(r.id, (r.tags || []).concat([tag]).slice(0, 12)).then(function (recs) { records = recs; var pad = padOf(tag); pad.items = items(tag).list.map(strip); return save(pad); }).then(function () { drawPad(tag); });
      });
      add.appendChild(selp);
    }
    body.appendChild(add); body.appendChild(msg);
    if (need.length) API.texts(need.map(function (n) { return n[0]; })).then(function (t) { need.forEach(function (n) { verseCache[n[0]] = t[n[0]] || 'Verse text is not installed for this passage.'; n[1].textContent = verseCache[n[0]]; }); }).catch(function () {});
  }
  /* 4.133.0: what the Church Fathers say on a verse of the pad: folded under it; one tap puts a word of theirs into
     the pad, right under the verse (as a text of the pad, with a link to where it comes from) */
  var hfCache = {};
  function fathersOn(r, li, tag, list, i) {
    if (!r || !r.book || !+r.chapter) return;
    var det = el('details', 'kjtb-pad__hf'), sum = el('summary', '', '☦ ' + T('The Church Fathers on this verse')); det.appendChild(sum); li.appendChild(det);
    det.addEventListener('toggle', function () {
      if (!det.open || det.dataset.done) return; det.dataset.done = '1';
      var wait = el('p', 'kjtb-pad__hfwait', T('Loading…')); det.appendChild(wait);
      var key = (r.translation || 'eng-kjv') + '|' + r.book + '|' + r.chapter, ajaxu = (window.KJTB && KJTB.ajax) || ((window.KJTB_STUDY || {}).ajax);
      var p = hfCache[key] || (hfCache[key] = fetch(ajaxu + '?action=kjtb_data&op=fathers&tr=' + encodeURIComponent(r.translation || 'eng-kjv') + '&book=' + encodeURIComponent(r.book) + '&ch=' + (+r.chapter), { credentials: 'omit' }).then(function (x) { return x.json(); }).then(function (j) { return j && j.success ? j.data : null; }).catch(function () { return null; }));
      p.then(function (d) {
        wait.remove();
        var v = +r.verse || 0, ve = Math.max(v, +r.verse_end || 0);
        var its = ((d && d.items) || []).filter(function (x) { var a = +x.v || 0, b = Math.max(a, +x.v2 || 0); return !v || !a || (a <= ve && b >= v); });
        if (!its.length) { det.appendChild(el('p', 'kjtb-pad__hfwait', T('The Fathers in our library do not comment on this verse.'))); return; }
        its.slice(0, 12).forEach(function (x) {
          var who = (d.names && d.names[x.a]) || x.a, box = el('div', 'kjtb-pad__hfi');
          var q = String(x.q || '').replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim();
          var bq = el('blockquote', '', q.length > 700 ? q.slice(0, 690).replace(/\s+\S*$/, '') + ' …' : q); bq.setAttribute('lang', 'en'); box.appendChild(bq);
          if (q.length > 700) { var more = btn('kjtb-pad__hfmore', T('Read all'), null, function () { bq.textContent = q; more.remove(); }); box.appendChild(more); }
          box.appendChild(el('p', 'kjtb-pad__hfwho', '— ' + who + (x.s ? ', ' + x.s : '')));
          box.appendChild(btn('kjtb-pad__hfadd', '＋ ' + T('Add to this Study Pad'), null, function () {
            var html = window.KJTB_PAD_HTML ? window.KJTB_PAD_HTML({ quote: q, who: who, cite: x.s || '' }) : '<blockquote>' + q + '</blockquote><p>☦ <b>' + who + '</b></p>';
            list.splice(i + 1, 0, { t: 'text', id: newId(), html: clean(html), indent: Math.min(4, (list[i].indent || 0) + 1) });
            commit(tag, list);
          }));
          det.appendChild(box);
        });
        if (its.length > 12) det.appendChild(el('p', 'kjtb-pad__hfwait', '+ ' + (its.length - 12) + ' ' + T('more in the reader (Church Fathers)')));
      });
    });
  }
  function strip(it) { return it.t === 'text' ? { t: 'text', id: it.id, html: it.html, indent: it.indent || 0 } : { t: 'bm', ref: it.ref, indent: it.indent || 0 }; }
  function commit(tag, list) { var pad = padOf(tag); pad.tag = tag; pad.items = list.map(strip); return save(pad).then(function () { drawPad(tag); }); }
  function move(tag, list, i, d) { var j = i + d; if (j < 0 || j >= list.length) return; var t = list[i]; list[i] = list[j]; list[j] = t; commit(tag, list); }
  function indent(tag, list, i, d) { list[i].indent = Math.max(0, Math.min(4, (list[i].indent || 0) + d)); commit(tag, list); }
  function drop(tag, list, i) {
    var it = list[i];
    if (it.t === 'text') { if (!window.confirm('Delete this text entry?')) return; list.splice(i, 1); commit(tag, list); return; }
    var r = items(tag).byRef[it.ref]; if (!r) return;
    if (!window.confirm(T('Remove this passage from the Study Pad? It stays in your saved passages.'))) return;
    list.splice(i, 1);
    API.tags(r.id, (r.tags || []).filter(function (x) { return x !== tag; })).then(function (recs) { records = recs; commit(tag, list); });
  }
  function editor(tag, list, i, li) {
    var it = i >= 0 ? list[i] : null, wrap = el('div', 'kjtb-pad__editor');
    var ta = document.createElement('textarea'); ta.rows = 5; ta.value = it ? toMarkdown(it.html) : ''; ta.setAttribute('aria-label', 'Study Pad text'); ta.placeholder = 'Write here\u2026';
    wrap.appendChild(ta); wrap.appendChild(el('small', 'kjtb-pad__hint', 'Simple formatting: **bold**, *italic*, # heading, - list. A blank line starts a new paragraph.'));
    var bar = el('div', 'kjtb-pad__editbar');
    bar.appendChild(btn('kjtb-btn-primary', 'Save', null, function () {
      var html = markdown(ta.value); if (!html) { if (it) { list.splice(i, 1); commit(tag, list); } else drawPad(tag); return; }
      if (it) it.html = html; else list.push({ t: 'text', id: newId(), html: html, indent: 0 });
      commit(tag, list);
    }));
    bar.appendChild(btn('kjtb-pad__cancel', 'Cancel', null, function () { drawPad(tag); }));
    wrap.appendChild(bar);
    if (li) { li.innerHTML = ''; li.appendChild(wrap); } else { var add = body.querySelector('.kjtb-pad__add'); add.parentNode.insertBefore(wrap, add); }
    ta.focus({ preventScroll: true });
  }

  window.addEventListener('kjtb-study-records', function (e) { records = (e.detail && e.detail.records) || []; if (!body.querySelector('.kjtb-pad__editor')) draw(); upgrade(); });
  /* 4.132.0: #pad=<name> (from the site search: one of your Study Pads) opens that pad */
  function padFromHash() {
    var m = /^#pad=(.+)$/.exec(location.hash || ''); if (!m || !loaded) return;
    var tag = ''; try { tag = decodeURIComponent(m[1]); } catch (e) { return; }
    if (!pads[tag]) return;
    var st = document.getElementById('kjtb-study'); if (st && st.tagName === 'DETAILS') st.open = true;
    setTimeout(function () { box.open = true; openTag = tag; drawPad(tag); try { box.scrollIntoView({ behavior: 'smooth', block: 'start' }); } catch (e) {} }, 250);
  }
  window.addEventListener('hashchange', padFromHash); window.addEventListener('kjtb-pads-changed', function once() { window.removeEventListener('kjtb-pads-changed', once); padFromHash(); });
  window.KJTB_PADS = {
    all: function () { return Object.keys(pads).map(function (k) { return pads[k]; }); },
    isPad: function (tag) { return !!pads[tag]; },
    colorOf: function (tag) { return (pads[tag] && pads[tag].color) || ''; },
    /* 4.13.1: a colour for any hashtag (from the hashtag bar in My Bible study) */
    setColor: function (tag, c) { var pad = padOf(tag); pad.tag = tag; pad.color = c; return save(pad); },
    nameOf: nameOf,
    retag: retag,
    /* 4.19.0: a bookmark moved to another verse keeps its place in the pads (on this device; accounts do it on the server) */
    renameRef: function (oldRef, newRef) { Object.keys(pads).forEach(function (t) { var p = pads[t], hit = false; (p.items || []).forEach(function (it) { if (it.t === 'bm' && it.ref === oldRef) { it.ref = newRef; hit = true; } }); if (hit) save(p); }); },
    reload: function () { load(); },
    pending: function () { return queue.length; },
    flush: function () { return flush(); },
    names: function () { return allTags(); },
    palette: palette, newPadForm: newPadForm, hex: hex,
    /* 4.33.0: for the verse bar: are the pads loaded, and make one (or find it) by name and colour */
    ready: function () { return loaded; },
    /* 4.133.0: for the Church Fathers (assets/pad-add.js): every pad, and a text added to one (a new pad when needed) */
    all: function () { return Object.keys(pads).map(function (t) { return pads[t]; }); },
    addText: function (tag, html, name, colour) {
      var pad = padOf(tag); pad.tag = tag; if (!pad.name && name) pad.name = String(name).slice(0, 60); if (!pad.color && colour) pad.color = hex(colour);
      pad.items = items(tag).list.map(strip).concat([{ t: 'text', id: newId(), html: clean(html), indent: 0 }]);
      return save(pad).then(function () { draw(); changed(); return tag; });
    },
    create: function (name, colour) { var nm = String(name || '').trim().slice(0, 60), tag = cleanTag(nm); if (!tag) return Promise.resolve(''); if (pads[tag]) return Promise.resolve(tag); var pad = { tag: tag, items: [], color: hex(colour) || freeColour() }; if (nm !== tag) pad.name = nm; return Promise.resolve(save(pad)).then(function () { return tag; }); },
    open: function (tag) { box.open = true; openTag = tag; drawPad(tag); box.scrollIntoView({ behavior: 'smooth', block: 'start' }); },
    importPads: function (list) {
      (list || []).forEach(function (p) {
        if (!p || !p.tag) return; var tag = cleanTag(p.tag); if (!tag) return;
        var cur = padOf(tag), have = {}; (cur.items || []).forEach(function (it) { have[it.t === 'text' ? 't' + it.id : 'b' + it.ref] = 1; });
        (p.items || []).forEach(function (it) { if (!it) return; var k = it.t === 'text' ? 't' + it.id : 'b' + it.ref; if (have[k]) return; if (it.t === 'text') cur.items.push({ t: 'text', id: String(it.id || newId()), html: clean(it.html), indent: +it.indent || 0 }); else if (it.t === 'bm' && it.ref) cur.items.push({ t: 'bm', ref: String(it.ref), indent: +it.indent || 0 }); });
        if (p.color && !cur.color) cur.color = p.color; save(Object.assign(cur, { tag: tag }));
      });
      draw();
    }
  };
  load();
  }
})();
