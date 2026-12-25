/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Site Core 7.14.0 - Find a Church: add churches from a list (KJT > Churches > Add a list).
   The rows are read here, in the browser; a row without a map position is looked up on OpenStreetMap's
   Nominatim (one a second, as its rules ask); then the rows go to the website, which leaves out the ones
   already in the directory. */
(function () {
  'use strict';
  var C = window.KJT_CH_LIST; if (!C) return;
  var $ = function (id) { return document.getElementById(id); };
  var go = $('kl-go'), sayEl = $('kl-say'), table = $('kl-table'), body = table.querySelector('tbody');
  function say(t) { sayEl.textContent = t; }
  function wait(ms) { return new Promise(function (r) { setTimeout(r, ms); }); }
  /* one line of a spreadsheet: tabs, or commas with "quotes" */
  function cells(line) {
    if (line.indexOf('\t') >= 0) return line.split('\t').map(function (x) { return x.trim(); });
    var out = [], cur = '', q = false;
    for (var i = 0; i < line.length; i++) {
      var ch = line[i];
      if (q) { if (ch === '"' && line[i + 1] === '"') { cur += '"'; i++; } else if (ch === '"') q = false; else cur += ch; }
      else if (ch === '"') q = true; else if (ch === ',') { out.push(cur.trim()); cur = ''; } else cur += ch;
    }
    out.push(cur.trim()); return out;
  }
  function td(tr, i, v) { tr.children[i].textContent = v; }
  function find(r) {
    var tries = [[r[1], r[2], r[3], r[4], r[5]], [r[0], r[2], r[3], r[5]]].map(function (a) { return a.filter(Boolean).join(', '); }).filter(function (q, i, all) { return q && all.indexOf(q) === i; });
    var i = 0;
    function next() {
      if (i >= tries.length) return Promise.resolve(null);
      var q = tries[i++];
      return fetch('https://nominatim.openstreetmap.org/search?format=jsonv2&limit=1&q=' + encodeURIComponent(q), { headers: { 'Accept-Language': 'en' } })
        .then(function (x) { return x.json(); }).then(function (j) {
          /* a street address, a building or a church is good; only a town is not (the church would be put in the middle of it) */
          if (j && j[0] && !/^(city|town|village|administrative|county|state|country|postcode|municipality|suburb|hamlet)$/.test(j[0].addresstype || j[0].type || '')) return [+j[0].lat, +j[0].lon];
          return wait(1100).then(next);
        }).catch(function () { return wait(1100).then(next); });
    }
    return next();
  }
  go.addEventListener('click', function () {
    var lines = ($('kl-text').value || '').split(/\r?\n/).map(function (l) { return l.replace(/\s+$/, ''); }).filter(function (l) { return l.trim(); });
    if (lines.length && /^\s*"?name/i.test(lines[0])) lines.shift();
    if (!lines.length) { say('Paste the rows first.'); return; }
    if (lines.length > 1000) { say('At most 1,000 rows at a time, please.'); return; }
    var cc = ($('kl-cc').value || '').trim().toUpperCase(), jur = $('kl-jur').value, kind = $('kl-kind').value;
    var rows = lines.map(function (l) { var c = cells(l); while (c.length < 12) c.push(''); if (!c[5] && cc) c[5] = cc; return c.slice(0, 12).concat([jur, kind]); });
    go.disabled = true; table.hidden = false; body.innerHTML = '';
    var trs = rows.map(function (r, i) {
      var tr = document.createElement('tr'); tr.innerHTML = '<td></td><td></td><td></td><td></td><td></td>';
      td(tr, 0, i + 1); td(tr, 1, r[0] || '(no name)'); td(tr, 2, [r[1], r[2], r[3], r[4], r[5]].filter(Boolean).join(', '));
      td(tr, 3, r[6] && r[7] ? r[6] + ', ' + r[7] : '⏳'); td(tr, 4, ''); body.appendChild(tr); return tr;
    });
    var i = 0, ready = [], idx = [], added = 0, same = 0, bad = 0;
    function look() {
      if (i >= rows.length) return Promise.resolve();
      var r = rows[i], tr = trs[i], k = i++;
      if (!r[0]) { td(tr, 3, '–'); td(tr, 4, '⚠️ No name: left out'); bad++; return look(); }
      if (parseFloat(r[6]) && parseFloat(r[7])) { ready.push(r); idx.push(k); return look(); }
      say('Finding the map position of ' + r[0] + ' (' + (k + 1) + ' of ' + rows.length + ')…');
      return find(r).then(function (p) {
        if (p) { r[6] = p[0].toFixed(6); r[7] = p[1].toFixed(6); td(tr, 3, r[6] + ', ' + r[7]); ready.push(r); idx.push(k); }
        else { td(tr, 3, 'not found'); td(tr, 4, '⚠️ Address not found: add it by hand, or give its latitude and longitude'); bad++; }
        return wait(1100).then(look);
      });
    }
    function send(from) {
      if (from >= ready.length) return Promise.resolve();
      var part = ready.slice(from, from + 50), ids = idx.slice(from, from + 50);
      say('Adding… ' + Math.min(from + 50, ready.length) + ' of ' + ready.length);
      var b = new URLSearchParams({ action: 'kjt_ch_addlist', nonce: C.nonce, rows: JSON.stringify(part) });
      return fetch(C.ajax, { method: 'POST', credentials: 'same-origin', body: b }).then(function (x) { return x.json(); }).then(function (j) {
        if (!j || !j.success) throw new Error((j && j.data && j.data.message) || 'not saved');
        (j.data.res || []).forEach(function (v, n) { td(trs[ids[n]], 4, v === 'added' ? '✅ Added' : v === 'same' ? '⏭️ Already in the directory' : '⚠️ Left out (no name or no position)'); });
        added += j.data.added; same += j.data.same; bad += j.data.bad;
        return send(from + 50);
      });
    }
    look().then(function () { return send(0); }).then(function () {
      say('Finished: ' + added + ' added, ' + same + ' already in the directory, ' + bad + ' left out. The Find a Church page is up to date.');
    }).catch(function (e) { say('Stopped: ' + ((e && e.message) || 'the website did not answer') + '. Press the button again: the ones already added are recognised and left out.'); })
      .then(function () { go.disabled = false; });
  });
})();
