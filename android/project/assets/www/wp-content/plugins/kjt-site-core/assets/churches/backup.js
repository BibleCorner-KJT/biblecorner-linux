/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Site Core 7.15.0 - Find a Church: import a CSV file exported from KJT > Churches > Export / restore.
   The file is read here, in the browser, and sent to the website 300 rows at a time (no upload size limits). */
(function () {
  'use strict';
  var C = window.KJT_CH_BACKUP; if (!C) return;
  var $ = function (id) { return document.getElementById(id); };
  var file = $('kb-file'), go = $('kb-go'), say = $('kb-say'), bar = $('kb-bar');
  file.addEventListener('change', function () { go.disabled = !file.files.length; say.textContent = ''; });
  /* a CSV reader that understands quotes, commas and line breaks inside quotes; it also accepts ; or tab */
  function parse(text) {
    text = text.replace(/^﻿/, '');
    var first = text.split(/\r?\n/, 1)[0], sep = (first.match(/;/g) || []).length > (first.match(/,/g) || []).length ? ';' : (first.indexOf('\t') >= 0 && first.indexOf(',') < 0 ? '\t' : ',');
    var rows = [], row = [], cur = '', q = false, i, ch;
    for (i = 0; i < text.length; i++) {
      ch = text[i];
      if (q) { if (ch === '"') { if (text[i + 1] === '"') { cur += '"'; i++; } else q = false; } else cur += ch; }
      else if (ch === '"') q = true;
      else if (ch === sep) { row.push(cur); cur = ''; }
      else if (ch === '\n' || ch === '\r') { if (ch === '\r' && text[i + 1] === '\n') i++; row.push(cur); cur = ''; if (row.length > 1 || row[0] !== '') rows.push(row); row = []; }
      else cur += ch;
    }
    if (cur !== '' || row.length) { row.push(cur); rows.push(row); }
    return rows;
  }
  go.addEventListener('click', function () {
    var f = file.files[0]; if (!f) return;
    go.disabled = true; say.textContent = 'Reading the file…';
    var rd = new FileReader();
    rd.onload = function () {
      var rows = parse(String(rd.result)); if (rows.length < 2) { say.textContent = 'The file has no churches in it.'; go.disabled = false; return; }
      var head = rows[0].map(function (h) { return h.trim().toLowerCase(); });
      if (head.indexOf('name') < 0 || head.indexOf('lat') < 0 || head.indexOf('lon') < 0) { say.textContent = 'This file does not have the columns name, lat and lon in its first line. Use a file exported from this page.'; go.disabled = false; return; }
      var list = rows.slice(1).map(function (r, n) { var o = { _line: n + 2 }; head.forEach(function (h, k) { if (C.cols.indexOf(h) >= 0) o[h] = r[k] == null ? '' : r[k]; }); return o; });
      var tot = { added: 0, updated: 0, same: 0, bad: 0, errors: [] }, i = 0, N = 300;
      bar.hidden = false; bar.value = 0;
      function part() {
        if (i >= list.length) {
          say.textContent = 'Finished: ' + tot.added + ' added, ' + tot.updated + ' changed, ' + tot.same + ' unchanged or already there, ' + tot.bad + ' left out' + (tot.errors.length ? ' (lines ' + tot.errors.join(', ') + ': no name, or a wrong map position)' : '') + '. The Find a Church page is up to date.';
          bar.value = 100; go.disabled = false; return;
        }
        say.textContent = 'Importing… ' + Math.min(i + N, list.length) + ' of ' + list.length;
        var chunk = list.slice(i, i + N), tries = 0;
        (function post() {
          var b = new URLSearchParams({ action: 'kjt_ch_restore', nonce: C.nonce, rows: JSON.stringify(chunk) });
          fetch(C.ajax, { method: 'POST', credentials: 'same-origin', body: b }).then(function (r) { if (!r.ok) throw new Error('website busy (' + r.status + ')'); return r.json(); }).then(function (j) {
            if (!j || !j.success) throw new Error((j && j.data && j.data.message) || 'not saved');
            ['added', 'updated', 'same', 'bad'].forEach(function (k) { tot[k] += j.data[k]; }); tot.errors = tot.errors.concat(j.data.errors || []).slice(0, 30);
            i += N; bar.value = Math.round(i / list.length * 100); part();
          }).catch(function (e) {
            tries++; if (tries < 4) { say.textContent = 'The website is busy, trying again in ' + (5 * tries) + ' s…'; setTimeout(post, 5000 * tries); return; }
            say.textContent = 'Stopped at row ' + (i + 2) + ': ' + e.message + '. Press Import again: rows already imported are recognised and updated, not doubled.'; go.disabled = false;
          });
        })();
      }
      part();
    };
    rd.onerror = function () { say.textContent = 'The file could not be read.'; go.disabled = false; };
    rd.readAsText(f, 'utf-8');
  });
})();
