/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Local Bible - the My KJT page (4.9.12)
   - The page in the nine languages (the same words as the header button).
   - "Write your own prayers": kept ONLY in this browser (localStorage "kjt_my_prayers").
     They are never sent to the website. Write, edit, pray again (a quiet full view),
     mark as answered ("Glory to God!"), delete, save a copy to a file, bring a copy back.
   - The new study key box: copy, save as a file, print. */
(function () {
  'use strict';
  var root = document.getElementById('kjt-my'); if (!root) return;
  var I = window.KJTB_MY_I18N || { lang: 'en', dict: function (f) { f(null); }, t: function (s) { return s; } };
  var T = function (s) { return I.t(s); };
  function el(tag, attrs, kids) {
    var n = document.createElement(tag);
    Object.keys(attrs || {}).forEach(function (k) { var v = attrs[k]; if (v == null || v === false) return; if (k === 'text') n.textContent = v; else if (k === 'class') n.className = v; else if (k.indexOf('on') === 0) n.addEventListener(k.slice(2), v); else n.setAttribute(k, v); });
    (kids || []).forEach(function (c) { if (c) n.appendChild(typeof c === 'string' ? document.createTextNode(c) : c); });
    return n;
  }

  /* ---------- the page in the reader's language ---------- */
  var RTL = I.lang === 'ar';
  function tr(s) {
    var core = s.trim(); if (!core || !/[A-Za-z]/.test(core)) return s;
    var lead = s.match(/^\s*/)[0], tail = s.match(/\s*$/)[0];
    var out = T(core);
    if (out === core) { /* emoji or arrows at the start ("📖 My Bible") */
      var m = core.match(/^([^A-Za-z]+)(.*)$/); if (m) { var o2 = T(m[2]); if (o2 !== m[2]) out = m[1] + o2; }
    }
    return out === core ? s : lead + out + tail;
  }
  function books(text) { var B = window.KJTB_MY_BOOKS; if (!B) return text; return text.replace(/^((?:\d )?[A-Z][A-Za-z ]+?) (\d)/, function (m, b, d) { return (B[b] || b) + ' ' + d; }); }
  function translate(node) {
    if (I.lang === 'en') return;
    var w = document.createTreeWalker(node, NodeFilter.SHOW_TEXT, { acceptNode: function (n) { var p = n.parentElement; if (!p || p.closest('[data-kjt-my-notr],script,style,textarea,input,code,.kjtb-key-value')) return NodeFilter.FILTER_REJECT; return NodeFilter.FILTER_ACCEPT; } }), list = [];
    while (w.nextNode()) list.push(w.currentNode);
    list.forEach(function (n) { var p = n.parentElement; var v = p && p.closest('[data-kjt-my-ref]') ? books(n.nodeValue) : tr(n.nodeValue); if (v !== n.nodeValue) n.nodeValue = v; });
    node.querySelectorAll('[placeholder],[aria-label],[title]').forEach(function (e) { ['placeholder', 'aria-label', 'title'].forEach(function (a) { var v = e.getAttribute(a); if (v && /[A-Za-z]{2}/.test(v) && !/^KJT-/.test(v)) { var o = tr(v); if (o !== v) e.setAttribute(a, o); } }); });
  }

  /* ---------- the new study key: copy, save, print ---------- */
  root.addEventListener('click', function (e) {
    var b = e.target.closest('[data-kjtb-key-copy],[data-kjtb-key-save],[data-kjtb-key-print]'); if (!b) return;
    var v = (root.querySelector('.kjtb-key-value') || {}).textContent || ''; if (!v) return;
    if (b.hasAttribute('data-kjtb-key-copy')) { if (navigator.clipboard) navigator.clipboard.writeText(v).then(function () { b.textContent = '✓ ' + T('Copied'); }); }
    else if (b.hasAttribute('data-kjtb-key-save')) { save('kjt-study-key.txt', 'Knowing Jesus Today · My KJT study key\n\n' + v + '\n\nKeep it private: anyone with this key can open your account.\n'); }
    else { var w = window.open('', '_blank'); if (w) { w.document.write('<title>My KJT study key</title><body style="font:20px system-ui;padding:2rem"><p>Knowing Jesus Today · My KJT study key</p><p style="font:700 28px monospace">' + v.replace(/[<>&]/g, '') + '</p><p>Keep it private.</p>'); w.document.close(); w.print(); } }
  });
  function save(name, text) { var a = el('a', { href: URL.createObjectURL(new Blob([text], { type: 'text/plain;charset=utf-8' })), download: name }); document.body.appendChild(a); a.click(); setTimeout(function () { URL.revokeObjectURL(a.href); a.remove(); }, 500); }

  /* ---------- Write your own prayers (this browser only) ---------- */
  var KEY = 'kjt_my_prayers';
  function load() { try { var d = JSON.parse(localStorage.getItem(KEY) || 'null'); if (d && Array.isArray(d.items)) return d; } catch (e) {} return { v: 1, items: [] }; }
  function store(d) { try { localStorage.setItem(KEY, JSON.stringify(d)); return true; } catch (e) { return false; } }
  function fmt(t) { try { return new Date(t).toLocaleDateString(I.lang === 'ar' ? 'ar-LB-u-nu-latn' : I.lang, { day: 'numeric', month: 'long', year: 'numeric' }); } catch (e) { return new Date(t).toDateString(); } }
  var STARTS = [
    ['Thanks', 'Thank You, Lord, for '],
    ['For my family', 'Lord, bless my family and keep them: '],
    ['For forgiveness', 'Lord Jesus Christ, Son of God, have mercy on me, a sinner. Forgive me for '],
    ['For someone who is sick', 'O Lord, the Physician of our souls and bodies, visit and heal '],
    ['For guidance', 'Lord, show me Your way. Help me to '],
    ['For my enemies', 'Lord, I forgive them as You forgave me. Bless '],
    ['For peace', 'O Lord, give Your peace to ']
  ];
  function prayers() {
    var box = root.querySelector('[data-kjt-my-prayers]'); if (!box) return;
    var ok = true; try { localStorage.setItem('kjt_my_t', '1'); localStorage.removeItem('kjt_my_t'); } catch (e) { ok = false; }
    box.innerHTML = '';
    if (!ok) { box.appendChild(el('p', { class: 'kjt-my__muted', text: T('This browser does not allow saving here (private browsing?). Your prayer can still be written, but it will not be kept.') })); }
    var editing = null;
    var title = el('input', { type: 'text', class: 'kjt-pr__title', maxlength: '80', placeholder: T('A title (optional): for example, For my mother') });
    var text = el('textarea', { class: 'kjt-pr__text', rows: '5', maxlength: '5000', placeholder: T('Write your prayer here…') });
    var starts = el('div', { class: 'kjt-pr__starts', 'aria-label': T('Ideas to begin') }, [el('span', { text: T('Ideas to begin:') })]);
    STARTS.forEach(function (s) { starts.appendChild(el('button', { type: 'button', class: 'kjt-pr__start', text: T(s[0]), onclick: function () { if (!text.value.trim()) text.value = T(s[1]); else text.value = text.value.replace(/\s*$/, '\n') + T(s[1]); text.focus(); text.setSelectionRange(text.value.length, text.value.length); } })); });
    var saveBtn = el('button', { type: 'button', class: 'kjt-my__btn', text: '💾 ' + T('Save my prayer') });
    var cancel = el('button', { type: 'button', class: 'kjt-my__btn kjt-my__btn--ghost', hidden: '', text: T('Cancel') });
    var msg = el('p', { class: 'kjt-pr__msg', role: 'status' });
    var form = el('div', { class: 'kjt-pr__form' }, [title, starts, text, el('div', { class: 'kjt-pr__row' }, [saveBtn, cancel]), msg]);
    var filter = el('div', { class: 'kjt-pr__tabs', role: 'tablist' });
    var list = el('ol', { class: 'kjt-pr__list' });
    var tools = el('div', { class: 'kjt-pr__tools' }, [
      el('button', { type: 'button', class: 'kjt-pr__tool', text: '⬇ ' + T('Save a copy to a file'), onclick: exportAll }),
      el('label', { class: 'kjt-pr__tool' }, ['⬆ ' + T('Bring back a copy'), el('input', { type: 'file', accept: '.json,application/json', hidden: '', onchange: importFile })])
    ]);
    box.appendChild(form); box.appendChild(filter); box.appendChild(list); box.appendChild(tools);
    var show = 'praying';
    function tabs(d) {
      filter.innerHTML = '';
      var a = d.items.filter(function (x) { return !x.answered; }).length, b = d.items.length - a;
      [['praying', '🙏 ' + T('Praying') + ' (' + a + ')'], ['answered', '✨ ' + T('Answered') + ' (' + b + ')']].forEach(function (t) {
        filter.appendChild(el('button', { type: 'button', role: 'tab', class: 'kjt-pr__tab' + (show === t[0] ? ' on' : ''), 'aria-selected': show === t[0] ? 'true' : 'false', text: t[1], onclick: function () { show = t[0]; draw(); } }));
      });
    }
    function draw() {
      var d = load(); tabs(d); list.innerHTML = '';
      var items = d.items.filter(function (x) { return show === 'answered' ? x.answered : !x.answered; }).sort(function (x, y) { return (y.updated || y.at) - (x.updated || x.at); });
      if (!items.length) list.appendChild(el('li', { class: 'kjt-pr__empty', text: show === 'answered' ? T('When God answers a prayer, mark it here and remember His goodness.') : T('No prayers yet. Write your first one above.') }));
      items.forEach(function (p) {
        var li = el('li', { class: 'kjt-pr__item' + (p.answered ? ' is-answered' : '') }, [
          el('div', { class: 'kjt-pr__head' }, [p.title ? el('strong', { text: p.title, 'data-kjt-my-notr': '' }) : null, el('small', { text: (p.answered ? '✨ ' + T('Answered') + ' · ' + fmt(p.answered) : fmt(p.at)) })]),
          el('p', { class: 'kjt-pr__body', text: p.text, 'data-kjt-my-notr': '' }),
          el('div', { class: 'kjt-pr__acts' }, [
            el('button', { type: 'button', text: '🕯️ ' + T('Pray now'), onclick: function () { pray(p); } }),
            el('button', { type: 'button', text: '✏️ ' + T('Edit'), onclick: function () { editing = p.id; title.value = p.title || ''; text.value = p.text; saveBtn.textContent = '💾 ' + T('Save changes'); cancel.hidden = false; text.focus(); form.scrollIntoView({ behavior: 'smooth', block: 'center' }); } }),
            el('button', { type: 'button', text: p.answered ? '↺ ' + T('Still praying') : '✨ ' + T('God answered'), onclick: function () { var d2 = load(), q = d2.items.filter(function (x) { return x.id === p.id; })[0]; if (!q) return; q.answered = q.answered ? 0 : Date.now(); q.updated = Date.now(); store(d2); if (q.answered) say('✨ ' + T('Glory to God for all things!')); draw(); } }),
            el('button', { type: 'button', class: 'kjt-pr__del', text: '🗑 ' + T('Delete'), onclick: function () { if (!window.confirm(T('Delete this prayer? It cannot be brought back.'))) return; var d2 = load(); d2.items = d2.items.filter(function (x) { return x.id !== p.id; }); store(d2); draw(); } })
          ])
        ]);
        list.appendChild(li);
      });
    }
    function say(t) { msg.textContent = t; clearTimeout(say.t); say.t = setTimeout(function () { msg.textContent = ''; }, 3500); }
    function reset() { editing = null; title.value = ''; text.value = ''; saveBtn.textContent = '💾 ' + T('Save my prayer'); cancel.hidden = true; }
    cancel.addEventListener('click', reset);
    saveBtn.addEventListener('click', function () {
      var t = text.value.trim(); if (!t) { say(T('Write your prayer first.')); text.focus(); return; }
      var d = load(), now = Date.now();
      if (editing) { var q = d.items.filter(function (x) { return x.id === editing; })[0]; if (q) { q.title = title.value.trim(); q.text = t; q.updated = now; } }
      else d.items.push({ id: now.toString(36) + Math.random().toString(36).slice(2, 7), title: title.value.trim(), text: t, at: now, updated: now, answered: 0 });
      if (d.items.length > 500) d.items = d.items.slice(-500);
      say(store(d) ? '✓ ' + T('Saved in this browser.') : T('This browser does not allow saving here (private browsing?). Your prayer can still be written, but it will not be kept.'));
      reset(); show = 'praying'; draw();
    });
    /* a quiet view to pray it again */
    function pray(p) {
      var ov = el('div', { class: 'kjt-pr__quiet', role: 'dialog', 'aria-modal': 'true', 'aria-label': T('Pray now') }, [
        el('div', { class: 'kjt-pr__quietin' }, [
          el('p', { class: 'kjt-pr__cross', 'aria-hidden': 'true', text: '☦' }),
          el('p', { class: 'kjt-pr__open', text: T('In the name of the Father, and of the Son, and of the Holy Spirit. Amen.') }),
          p.title ? el('h3', { text: p.title }) : null,
          el('p', { class: 'kjt-pr__quiettext', text: p.text }),
          el('p', { class: 'kjt-pr__open', text: T('Through the prayers of our holy fathers, Lord Jesus Christ our God, have mercy on us and save us. Amen.') }),
          el('button', { type: 'button', class: 'kjt-my__btn', text: T('Amen'), onclick: function () { ov.remove(); document.documentElement.classList.remove('kjt-pr-lock'); } })
        ])
      ]);
      if (RTL) ov.setAttribute('dir', 'rtl');
      document.body.appendChild(ov); document.documentElement.classList.add('kjt-pr-lock');
      ov.querySelector('button').focus();
      ov.addEventListener('keydown', function (e) { if (e.key === 'Escape') ov.querySelector('button').click(); });
    }
    function exportAll() {
      var d = load(); if (!d.items.length) { say(T('No prayers yet. Write your first one above.')); return; }
      var a = el('a', { href: URL.createObjectURL(new Blob([JSON.stringify({ kjt: 'my-prayers', v: 1, saved: new Date().toISOString(), items: d.items }, null, 1)], { type: 'application/json' })), download: 'my-prayers-' + new Date().toISOString().slice(0, 10) + '.json' });
      document.body.appendChild(a); a.click(); setTimeout(function () { URL.revokeObjectURL(a.href); a.remove(); }, 500);
      say('✓ ' + T('A copy was saved. Keep it somewhere safe and private.'));
    }
    function importFile(e) {
      var f = e.target.files && e.target.files[0]; if (!f) return;
      var r = new FileReader(); r.onload = function () {
        try {
          var j = JSON.parse(r.result); if (!j || j.kjt !== 'my-prayers' || !Array.isArray(j.items)) throw 0;
          var d = load(), have = {}, n = 0; d.items.forEach(function (x) { have[x.id] = 1; });
          j.items.forEach(function (x) { if (!x || !x.id || have[x.id] || typeof x.text !== 'string') return; d.items.push({ id: String(x.id).slice(0, 40), title: String(x.title || '').slice(0, 80), text: x.text.slice(0, 5000), at: +x.at || Date.now(), updated: +x.updated || Date.now(), answered: +x.answered || 0 }); n++; });
          store(d); draw(); say('✓ ' + T('Prayers brought back:') + ' ' + n);
        } catch (x) { say(T('That file is not a copy of your prayers.')); }
        e.target.value = '';
      }; r.readAsText(f);
    }
    draw();
    translate(box);
  }
  /* start once the words for the page language are here */
  I.dict(function (D) {
    if (D && D.__books) window.KJTB_MY_BOOKS = D.__books[I.lang] || null;
    if (I.lang !== 'en') { root.setAttribute('lang', I.lang); if (RTL) root.setAttribute('dir', 'rtl'); translate(root); }
    prayers();
    root.classList.add('kjt-my--ready');
  });
})();
