/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Local Bible 4.40.0 - the Bible Corner app's own pages: You Today and Prayer.
 * Loaded only inside the app (assets/panels.js loads it). The words, verses and prayers come from the
 * website's own pages (You Today, Pray & Request Prayer, in the reader's language), so editing those pages
 * updates the app. A copy is kept on the device, so both pages work without internet; prayer requests and
 * replies written without internet wait on the device and are sent by themselves once it is back.
 */
(function () {
  'use strict';
  var C = window.KJTB_OFFLINE_CONFIG || {};
  var T = function (x) { try { return (window.KJTB_T && KJTB_T(x)) || x; } catch (e) { return x; } };
  var LS = {
    get: function (k, d) { try { var v = localStorage.getItem(k); return v ? JSON.parse(v) : d; } catch (e) { return d; } },
    set: function (k, v) { try { localStorage.setItem(k, JSON.stringify(v)); } catch (e) {} }
  };
  function lang() { var l = ''; try { l = (window.KJT_LANG && KJT_LANG.lang) || ''; } catch (e) {} return String(l || document.documentElement.lang || 'en').slice(0, 2).toLowerCase(); }
  function pageUrl(base, fresh) { var u = new URL(base, location.href); var l = lang(); if (l !== 'en') u.searchParams.set('lang', l); if (fresh) u.searchParams.set('kjt_t', String(Date.now())); return u.href; }
  function getDoc(base) {
    return fetch(pageUrl(base, true), { credentials: 'same-origin', cache: 'no-store' }).then(function (r) { if (!r.ok) throw Error('HTTP ' + r.status); return r.text(); })
      .then(function (h) { return new DOMParser().parseFromString(h, 'text/html'); });
  }
  var txt = function (el) { return el ? el.textContent.replace(/\s+/g, ' ').trim() : ''; };
  var keepLines = function (el) { return el ? el.textContent.replace(/[ \t]+/g, ' ').replace(/\n{3,}/g, '\n\n').trim() : ''; };
  function h(tag, cls, text) { var e = document.createElement(tag); if (cls) e.className = cls; if (text != null) e.textContent = text; return e; }
  function btn(cls, text, fn) { var b = h('button', cls, text); b.type = 'button'; if (fn) b.addEventListener('click', fn); return b; }
  function copyText(s, b) {
    var ok = function () { if (!b) return; var o = b.textContent; b.textContent = '✓ ' + T('Copied'); setTimeout(function () { b.textContent = o; }, 1600); };
    if (navigator.clipboard && navigator.clipboard.writeText) navigator.clipboard.writeText(s).then(ok, function () {});
    else { var t = document.createElement('textarea'); t.value = s; document.body.appendChild(t); t.select(); try { document.execCommand('copy'); ok(); } catch (e) {} t.remove(); }
  }
  function share(title, s, b) { if (navigator.share) navigator.share({ title: title, text: s }).catch(function () {}); else copyText(s, b); }
  function actions(title, getText) {
    var row = h('div', 'kap-acts');
    var c = btn('kap-act', '⎘ ' + T('Copy'), function () { copyText(getText(), c); });
    var s = btn('kap-act', '↗ ' + T('Share'), function () { share(title, getText(), s); });
    row.append(c, s); return row;
  }
  function refLink(api, ref, href) {
    var a = btn('kap-ref', ref, function () { api.openRef(href); }); a.title = T('Read the chapter'); return a;
  }

  /* ======================= You Today ======================= */
  var EMO = { thankful: '🙏', angry: '😠', anxious: '😟', betrayed: '💔', 'dealing-with-loss': '🕊️', discouraged: '😞', 'financial-issues': '🪙', hatred: '🔥', 'in-danger': '🛡️', jealous: '😒', 'lacking-faith': '🕯️', lazy: '💤', 'leaving-on-a-trip': '🧳', lonely: '🫂', 'need-courage': '🦁', 'need-direction': '🧭', prayerful: '📿', sad: '😢', scared: '😨', 'seeking-peace': '🌿', sinful: '🤲', tempted: '⚠️', weak: '🌱', comfort: '🤍' };
  function parseYou(doc) {
    var out = { feelings: [], comfort: null, quote: null };
    var q = doc.querySelector('#feelings .border-l-4') || doc.querySelector('#feelings [class*="border-yellow"]');
    if (q) { var qa = q.querySelector('a'); out.quote = { text: txt(q.querySelector('p')), ref: txt(qa), href: qa ? qa.getAttribute('href') : '' }; }
    [].forEach.call(doc.querySelectorAll('#feelings details[id]'), function (d) {
      var sm = d.querySelector('summary'), spans = sm ? sm.querySelectorAll('span span') : [];
      var f = { id: d.id, title: txt(spans[0]) || txt(sm), sub: txt(spans[1]), passages: [] };
      [].forEach.call(d.querySelectorAll('a[href*="#/p/"]'), function (a) {
        if (!/\d/.test(txt(a))) return; /* 4.84.0: "Read the whole chapter" is not a passage of its own */
        var block = a.parentElement, verses = [];
        [].forEach.call(block.querySelectorAll('p'), function (p) {
          if (p.contains(a)) return;
          var c = p.cloneNode(true); [].forEach.call(c.querySelectorAll('a'), function (x) { x.remove(); });
          var n = c.querySelector('span'), num = txt(n), all = txt(c); if (!all) return;
          verses.push([num, num && all.indexOf(num) === 0 ? all.slice(num.length).trim() : all]);
        });
        f.passages.push({ ref: txt(a), href: a.getAttribute('href'), verses: verses });
      });
      if (f.title) out.feelings.push(f);
    });
    var cm = doc.querySelector('#comfort');
    if (cm) {
      var c = { id: 'comfort', title: txt(cm.querySelector('h2')) || T('Comfort verses'), sub: txt(cm.querySelector('p')), passages: [] };
      [].forEach.call(cm.querySelectorAll('article'), function (ar) { var a = ar.querySelector('a'); var ps = ar.querySelectorAll('p'); c.passages.push({ ref: txt(a), href: a ? a.getAttribute('href') : '', verses: [['', txt(ps[ps.length - 1])]] }); });
      if (c.passages.length) out.comfort = c;
    }
    return out.feelings.length ? out : null;
  }
  function renderYou(body, api) {
    var KEY = 'kjt_app_you_' + lang(), data = LS.get(KEY, null), view = null;
    body.classList.add('kap'); body.replaceChildren();
    var wrap = h('div', 'kap-wrap'); body.appendChild(wrap);
    function list() {
      view = null; api.title(T('You Today')); wrap.replaceChildren();
      var hero = h('section', 'kap-hero');
      hero.append(h('p', 'kap-hero__k', '💬 ' + T('You Today')), h('h3', 'kap-hero__t', T('How are you today?')), h('p', 'kap-hero__p', T('Choose how you feel. God speaks to you in the Scriptures.')));
      if (data && data.quote && data.quote.text) { var qq = h('blockquote', 'kap-hero__q', '“' + data.quote.text + '”'); hero.appendChild(qq); if (data.quote.ref) hero.appendChild(refLink(api, data.quote.ref, data.quote.href)); }
      wrap.appendChild(hero);
      if (!data) { wrap.appendChild(h('p', 'kap-note', navigator.onLine ? T('Loading…') : T('Open this page once with internet: it is then kept on this device.'))); return; }
      var grid = h('div', 'kap-feel');
      data.feelings.concat(data.comfort ? [data.comfort] : []).forEach(function (f) {
        var b = btn('kap-feel__b' + (f.id === 'comfort' ? ' is-comfort' : ''), null, function () { detail(f, true); });
        b.append(h('span', 'kap-feel__e', EMO[f.id] || '✨'), h('span', 'kap-feel__t', f.title), h('span', 'kap-feel__s', f.sub));
        grid.appendChild(b);
      });
      wrap.appendChild(grid);
      body.scrollTop = 0;
    }
    function detail(f, push) {
      view = f.id; api.title(f.title); wrap.replaceChildren();
      var head = h('section', 'kap-dhead'); head.append(h('span', 'kap-dhead__e', EMO[f.id] || '✨'), h('h3', 'kap-dhead__t', f.title)); if (f.sub) head.appendChild(h('p', 'kap-dhead__s', f.sub));
      wrap.appendChild(head);
      f.passages.forEach(function (p) {
        var card = h('article', 'kap-pass');
        var top = h('div', 'kap-pass__top'); top.appendChild(refLink(api, p.ref, p.href)); card.appendChild(top);
        var t = h('div', 'kap-pass__t');
        p.verses.forEach(function (v) { var line = h('p'); if (v[0]) line.appendChild(h('sup', null, v[0])); line.appendChild(document.createTextNode(v[1])); t.appendChild(line); });
        card.appendChild(t);
        card.appendChild(actions(p.ref, function () { return p.ref + '\n' + p.verses.map(function (v) { return (v[0] ? v[0] + ' ' : '') + v[1]; }).join('\n'); }));
        wrap.appendChild(card);
      });
      var end = h('div', 'kap-end');
      end.append(btn('kap-btn', '🙏 ' + T('Pray about it'), function () { api.go('pray'); }), btn('kap-btn kap-btn--line', '← ' + T('All feelings'), function () { api.back(); }));
      wrap.appendChild(end);
      body.scrollTop = 0; if (push) api.sub();
    }
    api.onBack(function () { if (view) { list(); return true; } return false; });
    list();
    if (navigator.onLine && C.you) getDoc(C.you).then(function (doc) {
      var d = parseYou(doc); if (!d) return; var was = JSON.stringify(data); data = d; LS.set(KEY, d);
      if (!view && was !== JSON.stringify(d)) list();
    }).catch(function () { if (!data) list(); });
  }

  /* ======================= Prayer ======================= */
  function parsePray(doc) {
    var out = { prayers: [], board: [], quote: null };
    var bq = doc.querySelector('#pray-one-for-another blockquote');
    if (bq) { var a0 = bq.parentElement.querySelector('a'); out.quote = { text: txt(bq), ref: txt(a0), href: a0 ? a0.getAttribute('href') : '' }; }
    [].forEach.call(doc.querySelectorAll('#daily-prayers details'), function (d) {
      var p = { id: d.id || '', title: txt(d.querySelector('h3')) || txt(d.querySelector('summary')), blocks: [], ref: '', href: '', icon: '📿' };
      [].forEach.call(d.querySelectorAll('summary ~ * p'), function (el) {
        var a = el.querySelector('a[href*="#/p/"]');
        if (a && txt(el) === txt(a)) { p.ref = txt(a); p.href = a.getAttribute('href'); return; }
        p.blocks.push({ q: !!el.closest('blockquote'), t: keepLines(el) });
      });
      if (/lord.?s prayer|notre p|padre nuestro|отче|πάτερ|ابانا|أبانا|天父|हे हमारे|vater ?unser/i.test(p.title) || !out.prayers.length) p.icon = '✝️';
      if (p.blocks.length) out.prayers.push(p);
    });
    var cr = doc.querySelector('#creed details');
    if (cr) out.prayers.push({ id: 'creed', title: txt(cr.querySelector('h3')) || txt(doc.querySelector('#creed h2')), blocks: [].map.call(cr.querySelectorAll('p'), function (x) { return { t: keepLines(x) }; }), icon: '☦' });
    var po = doc.querySelector('#poem');
    if (po) { var art = po.querySelector('article'); if (art) out.prayers.push({ id: 'poem', title: txt(po.querySelector('h2')), by: txt(po.querySelector('h2 + p')), blocks: [].map.call(art.querySelectorAll('p'), function (x) { return { t: keepLines(x), poem: true }; }), icon: '🕊️' }); }
    [].forEach.call(doc.querySelectorAll('#shared-prayers article'), function (ar, i) {
      var head = ar.firstElementChild && ar.firstElementChild.tagName === 'DIV' ? ar.firstElementChild : null;
      var hps = head ? head.querySelectorAll('p') : ar.querySelectorAll(':scope > p');
      var it = { key: ar.id || ('legacy-' + (i + 1)), label: '', meta: '', text: [], replies: [], form: null };
      var direct = [].filter.call(ar.children, function (c) { return c.tagName === 'P'; });
      if (head) { it.label = txt(hps[0]); it.meta = txt(hps[1]); } else { it.label = txt(direct[0]); it.meta = txt(direct[1]); direct = direct.slice(2); }
      it.text = direct.map(function (p) { return keepLines(p); }).filter(Boolean);
      [].forEach.call(ar.children, function (c) {
        if (c.tagName !== 'DIV' || c === head) return;
        if (c.querySelector('form')) {
          [].forEach.call(c.querySelectorAll(':scope > div'), function (r) { var n = r.querySelector('strong'); if (n) it.replies.push({ name: txt(n), text: keepLines(r.querySelector('p')) }); });
          var f = c.querySelector('form'), v = function (n) { var x = f.querySelector('[name="' + n + '"]'); return x ? x.value : ''; };
          it.form = { prayer_id: v('prayer_id'), legacy: v('legacy') };
        } else { var ps = c.querySelectorAll('p'); if (ps.length >= 2) it.replies.push({ name: txt(ps[0]), text: keepLines(ps[ps.length - 1]) }); }
      });
      if (it.text.length) out.board.push(it);
    });
    return out.prayers.length || out.board.length ? out : null;
  }
  /* ---- sending: requests and replies wait on the device until they can be sent ---- */
  var QKEY = 'kjt_pray_queue', sending = null;
  function queue() { return LS.get(QKEY, []); }
  function enqueue(item) { var q = queue(); item.at = Date.now(); q.push(item); LS.set(QKEY, q); }
  function flush() {
    if (sending || !navigator.onLine || !C.pray) return sending || Promise.resolve();
    var q = queue(); if (!q.length) return Promise.resolve();
    sending = getDoc(C.pray).then(function (doc) {
      var reqForm = doc.querySelector('form[data-kjt-prayer]'), dest = function (f) { return new URL((f && f.getAttribute('action')) || 'wp-admin/admin-post.php', C.pray).href; }; /* (form.action is its 'action' field) */
      var chain = Promise.resolve(), left = [], done = [];
      q.forEach(function (it) {
        chain = chain.then(function () {
          var data = Object.assign({ kjt_json: '1' }, it.data), f = null;
          if (it.kind === 'request') { f = reqForm; data.action = 'kjt_submit_prayer'; if (f) data.kjt_prayer_nonce = (f.querySelector('[name="kjt_prayer_nonce"]') || {}).value || ''; }
          else {
            [].some.call(doc.querySelectorAll('form'), function (x) { var a = x.querySelector('[name="prayer_id"]'), b = x.querySelector('[name="legacy"]'); if (a && a.value === String(it.data.prayer_id) && (b ? b.value : '0') === String(it.data.legacy || '0')) { f = x; return true; } return false; });
            data.action = 'kjt_prayer_reply'; if (f) data.kjt_reply_nonce = (f.querySelector('[name="kjt_reply_nonce"]') || {}).value || '';
          }
          if (!f) { it.fail = 'gone'; done.push(it); return; }
          return fetch(dest(f), { method: 'POST', credentials: 'same-origin', body: new URLSearchParams(data) })
            .then(function (r) { return r.json(); }).then(function (j) { it.result = j && j.result; if (it.result === 'sent') done.push(it); else { it.fail = it.result || 'error'; done.push(it); } })
            .catch(function () { left.push(it); });
        });
      });
      return chain.then(function () { LS.set(QKEY, left); var log = LS.get('kjt_pray_sent', []); LS.set('kjt_pray_sent', log.concat(done.map(function (d) { return { kind: d.kind, ok: d.result === 'sent', fail: d.fail || '', at: Date.now() }; })).slice(-20)); try { window.dispatchEvent(new CustomEvent('kjt-pray-sent', { detail: done })); } catch (e) {} });
    }).catch(function () {}).then(function () { sending = null; });
    return sending;
  }
  window.addEventListener('online', function () { setTimeout(flush, 1500); });
  setTimeout(flush, 4000);

  function renderPray(body, api) {
    var KEY = 'kjt_app_pray_' + lang(), data = LS.get(KEY, null), tab = 'pray', view = null;
    body.classList.add('kap'); body.replaceChildren();
    var seg = h('div', 'kap-seg'), wrap = h('div', 'kap-wrap');
    [['pray', '🙏 ' + T('Pray')], ['ask', '✍️ ' + T('Ask for prayer')], ['board', '🤝 ' + T('Prayer board')]].forEach(function (s) {
      var b = btn('kap-seg__b', s[1], function () { tab = s[0]; draw(); }); b.dataset.s = s[0]; seg.appendChild(b);
    });
    body.append(seg, wrap);
    function note(t) { wrap.appendChild(h('p', 'kap-note', t)); }
    function draw() {
      view = null; api.title(T('Prayer'));
      [].forEach.call(seg.children, function (b) { b.classList.toggle('on', b.dataset.s === tab); b.setAttribute('aria-pressed', b.dataset.s === tab ? 'true' : 'false'); });
      seg.hidden = false; wrap.replaceChildren(); body.scrollTop = 0;
      if (tab === 'ask') return ask();
      if (!data) { note(navigator.onLine ? T('Loading…') : T('Open this page once with internet: it is then kept on this device.')); return; }
      if (tab === 'pray') {
        if (data.quote && data.quote.text) { var hq = h('section', 'kap-hero kap-hero--sm'); hq.append(h('blockquote', 'kap-hero__q', data.quote.text)); if (data.quote.ref) hq.appendChild(refLink(api, data.quote.ref, data.quote.href)); wrap.appendChild(hq); }
        data.prayers.forEach(function (p) {
          var b = btn('kap-pr', null, function () { read(p); });
          var first = (p.blocks[0] && p.blocks[0].t) || '';
          b.append(h('span', 'kap-pr__i', p.icon || '📿'), h('span', 'kap-pr__t', p.title), h('span', 'kap-pr__s', first.length > 90 ? first.slice(0, 88) + '…' : first));
          wrap.appendChild(b);
        });
      } else board();
    }
    function read(p) {
      view = p.id || p.title; api.title(p.title); seg.hidden = true; wrap.replaceChildren(); body.scrollTop = 0;
      var art = h('article', 'kap-read'); art.append(h('span', 'kap-read__i', p.icon || '📿'), h('h3', 'kap-read__t', p.title)); if (p.by) art.appendChild(h('p', 'kap-read__by', p.by));
      p.blocks.forEach(function (b) { art.appendChild(h(b.q ? 'blockquote' : 'p', 'kap-read__p' + (b.poem ? ' is-poem' : ''), b.t)); });
      if (p.ref) art.appendChild(refLink(api, p.ref, p.href));
      art.appendChild(actions(p.title, function () { return p.title + '\n\n' + p.blocks.map(function (b) { return b.t; }).join('\n\n') + (p.ref ? '\n— ' + p.ref : ''); }));
      wrap.appendChild(art);
      wrap.appendChild(btn('kap-btn kap-btn--line', '← ' + T('All prayers'), function () { api.back(); }));
      api.sub();
    }
    function field(label, el) { var l = h('label', 'kap-f'); l.append(h('span', null, label), el); return l; }
    function pending() {
      var q = queue(); if (!q.length) return;
      wrap.appendChild(h('p', 'kap-wait', '⏳ ' + T('Waiting to be sent (no internet):') + ' ' + q.length));
    }
    function ask() {
      var me = LS.get('kjt_pray_me', {});
      var f = h('form', 'kap-form');
      f.appendChild(h('p', 'kap-form__h', T('Share a prayer request')));
      f.appendChild(h('p', 'kap-form__p', T('Your prayer matters. Your name and email stay private: only the prayer is shown, after review.')));
      var name = h('input'); name.required = true; name.maxLength = 120; name.autocomplete = 'given-name'; name.value = me.name || '';
      var email = h('input'); email.type = 'email'; email.maxLength = 254; email.autocomplete = 'email'; email.inputMode = 'email'; email.value = me.email || '';
      var req = h('textarea'); req.required = true; req.rows = 6; req.maxLength = 6000;
      var cb = h('input'); cb.type = 'checkbox'; cb.checked = true; var cl = h('label', 'kap-check'); cl.append(cb, h('span', null, T('Email me when someone replies')));
      f.append(field(T('Your name'), name), field(T('Email (optional)'), email), field(T('Your prayer request'), req), cl);
      var go = h('button', 'kap-btn', '🙏 ' + T('Send my request')); go.type = 'submit'; f.appendChild(go);
      var msg = h('p', 'kap-msg'); msg.setAttribute('role', 'status'); f.appendChild(msg);
      f.addEventListener('submit', function (e) {
        e.preventDefault(); if (!name.value.trim() || !req.value.trim()) return;
        LS.set('kjt_pray_me', { name: name.value.trim(), email: email.value.trim() });
        enqueue({ kind: 'request', data: { name: name.value.trim(), email: email.value.trim(), request: req.value.trim(), reply_notifications: cb.checked ? '1' : '' } });
        req.value = ''; go.disabled = true;
        if (!navigator.onLine) { msg.textContent = '✓ ' + T('Saved on this device. It will be sent by itself when you are back online.'); go.disabled = false; return; }
        msg.textContent = T('Sending…');
        flush().then(function () {
          go.disabled = false; var last = LS.get('kjt_pray_sent', []).slice(-1)[0];
          if (queue().length) msg.textContent = '✓ ' + T('Saved on this device. It will be sent by itself when you are back online.');
          else if (last && last.ok) msg.textContent = '✓ ' + T('Thank you. Your prayer request was received. It will appear on the prayer board after review.');
          else msg.textContent = T('We could not receive your request. Please check every field and try again.');
        });
      });
      wrap.appendChild(f); pending();
    }
    function board() {
      var prayed = LS.get('kjt_prayed', {});
      if (!data.board.length) { note(T('No shared prayers yet.')); return; }
      wrap.appendChild(h('p', 'kap-note', T('Pray for one another. Tap 🙏 when you have prayed.')));
      data.board.forEach(function (it) {
        var c = h('article', 'kap-req');
        var top = h('div', 'kap-req__top'); top.append(h('span', 'kap-req__l', it.label), h('span', 'kap-req__m', it.meta)); c.appendChild(top);
        it.text.forEach(function (t) { c.appendChild(h('p', 'kap-req__t', t)); });
        if (it.replies.length) { var rs = h('div', 'kap-req__rs'); it.replies.forEach(function (r) { var x = h('div', 'kap-req__r'); x.append(h('strong', null, r.name), h('p', null, r.text)); rs.appendChild(x); }); c.appendChild(rs); }
        var row = h('div', 'kap-req__acts');
        var pb = btn('kap-act' + (prayed[it.key] ? ' is-on' : ''), prayed[it.key] ? '✓ ' + T('I prayed') : '🙏 ' + T('I prayed'), function () {
          var m = LS.get('kjt_prayed', {}); if (m[it.key]) delete m[it.key]; else m[it.key] = Date.now(); LS.set('kjt_prayed', m);
          pb.classList.toggle('is-on', !!m[it.key]); pb.textContent = (m[it.key] ? '✓ ' : '🙏 ') + T('I prayed');
        });
        row.appendChild(pb);
        if (it.form) row.appendChild(btn('kap-act', '💬 ' + T('Reply'), function () { replyForm(c, it); }));
        c.appendChild(row); wrap.appendChild(c);
      });
      pending();
    }
    function replyForm(card, it) {
      if (card.querySelector('.kap-form')) return;
      var me = LS.get('kjt_pray_me', {});
      var f = h('form', 'kap-form kap-form--in');
      var name = h('input'); name.required = true; name.maxLength = 120; name.value = me.name || '';
      var text = h('textarea'); text.required = true; text.rows = 3; text.maxLength = 3000;
      f.append(field(T('Your name'), name), field(T('Your reply'), text));
      var go = h('button', 'kap-btn', T('Send')); go.type = 'submit'; f.appendChild(go);
      var msg = h('p', 'kap-msg'); f.appendChild(msg);
      f.addEventListener('submit', function (e) {
        e.preventDefault(); if (!name.value.trim() || !text.value.trim()) return;
        enqueue({ kind: 'reply', data: { prayer_id: it.form.prayer_id, legacy: it.form.legacy || '0', reply_name: name.value.trim(), reply_email: me.email || '', reply_text: text.value.trim() } });
        text.value = ''; go.disabled = true;
        if (!navigator.onLine) { msg.textContent = '✓ ' + T('Saved on this device. It will be sent by itself when you are back online.'); return; }
        msg.textContent = T('Sending…');
        flush().then(function () { var last = LS.get('kjt_pray_sent', []).slice(-1)[0]; msg.textContent = queue().length ? '✓ ' + T('Saved on this device. It will be sent by itself when you are back online.') : last && last.ok ? '✓ ' + T('Thank you. Your reply is awaiting review.') : T('Your reply could not be saved. Check the fields and try again.'); });
      });
      card.appendChild(f); setTimeout(function () { text.focus(); }, 50);
    }
    api.onBack(function () { if (view) { draw(); return true; } return false; });
    draw();
    if (navigator.onLine && C.pray) getDoc(C.pray).then(function (doc) {
      var d = parsePray(doc); if (!d) return; var was = JSON.stringify(data); data = d; LS.set(KEY, d);
      if (!view && tab !== 'ask' && was !== JSON.stringify(d)) draw();
    }).catch(function () { if (!data) draw(); });
  }

  /* the copies are refreshed in the background when the app opens with internet, so both pages work offline
     even before they were first opened */
  function warm() {
    if (!navigator.onLine) return;
    [['you', C.you, parseYou], ['pray', C.pray, parsePray]].forEach(function (x) {
      if (!x[1]) return; var k = 'kjt_app_' + x[0] + '_' + lang(), t = LS.get(k + '_t', 0);
      if (Date.now() - t < 6 * 3600 * 1000 && LS.get(k, null)) return;
      getDoc(x[1]).then(function (doc) { var d = x[2](doc); if (d) { LS.set(k, d); LS.set(k + '_t', Date.now()); } }).catch(function () {});
    });
  }
  setTimeout(warm, 6000);
  window.KJT_APP_PAGES = { render: function (k, body, api) { if (k === 'you') renderYou(body, api); else if (k === 'pray') renderPray(body, api); }, flush: flush };
})();
