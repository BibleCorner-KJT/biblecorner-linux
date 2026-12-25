/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Local Bible - the translations table on the admin page (4.6.1)
   - Install: your browser fetches the translation from the GitHub copy of eBible
     and sends it to the site in small batches, so nothing depends on the hosting
     server reaching the internet. Keep the page open until it says Complete.
   - Server import (the old way) still works, now with patient retries and the
     real reason shown when a request fails.
   - Delete removes an installed translation (readers' bookmarks and notes stay).
   - Cancel removes a stopped import completely, so it can be started again.
   - The whole table is refreshed with one request every few seconds (it used to
     send one request per translation, which busy hosts refuse). */
(function () {
  'use strict';
  var box = document.getElementById('kjtb-import-table'); if (!box) return;
  var AJAX = box.getAttribute('data-ajax'), NONCE = box.getAttribute('data-nonce');
  var rows = [].slice.call(document.querySelectorAll('tr[data-id]'));
  var ACTIVE = ['queued', 'downloading', 'extracting', 'importing', 'local_importing', 'corpus_importing'];
  var LABELS = { corpus_importing: 'Importing verses (GitHub mirror)', idle: 'Not installed', queued: 'Queued', downloading: 'Downloading source', extracting: 'Extracting archive', importing: 'Importing verses', local_importing: 'Importing local data pack', paused: 'Paused', interrupted: 'Stopped', incomplete: 'Needs verification', complete: 'Complete', failed: 'Failed', cancelled: 'Not installed', browser: 'Installing through your browser' };
  var GH = 'https://raw.githubusercontent.com/BibleNLP/ebible/main/';
  var busy = {}; /* translations this page is working on right now */
  var hold = {}; /* rows showing a failure from this page: kept until a button is pressed */
  var last = {};

  function rowOf(id) { return document.querySelector('tr[data-id="' + id + '"]'); }
  function q(row, sel) { return row.querySelector(sel); }
  function show(row, sel, on) { var b = q(row, sel); if (b) b.style.display = on ? '' : 'none'; }
  function human(n) { n = +n || 0; if (n < 1024) return n + ' B'; if (n < 1048576) return (n / 1024).toFixed(1) + ' KB'; return (n / 1048576).toFixed(1) + ' MB'; }
  function wait(ms) { return new Promise(function (r) { setTimeout(r, ms); }); }

  /* ---------- talking to the site ---------- */
  function readJson(r) {
    if (window.KJTB_IMPORT) return window.KJTB_IMPORT.readJson(r);
    return r.json();
  }
  function call(data, tries, onRetry) {
    tries = tries || 0;
    return fetch(AJAX, { method: 'POST', credentials: 'same-origin', headers: { 'Content-Type': 'application/x-www-form-urlencoded' }, body: new URLSearchParams(Object.assign({ _ajax_nonce: NONCE }, data)) })
      .then(readJson)
      .then(function (j) {
        if (j === 0 || j === -1 || j === '0' || j === '-1') { var e0 = new Error('The site did not recognise the request. Reload this page (your sign-in may have expired).'); e0.final = true; throw e0; }
        if (!j || !j.success) { var e = new Error((j && j.data && j.data.message) || 'The site refused the request.'); e.final = true; throw e; }
        return j.data;
      })
      .catch(function (err) {
        if (!err.final && tries < 5) { if (onRetry) onRetry(err, tries + 1); return wait([2, 5, 10, 20, 30][tries] * 1000).then(function () { return call(data, tries + 1, onRetry); }); }
        throw err;
      });
  }

  /* ---------- drawing a row ---------- */
  function render(row, s) {
    var id = row.dataset.id; last[id] = s;
    var phase = s.phase || 'idle', pct = +s.percent || 0, verses = +s.verses || 0, browser = !!s.browser;
    if (phase === 'cancelled') phase = 'idle';
    var active = ACTIVE.indexOf(phase) >= 0;
    q(row, '.kjtb-bar').style.width = Math.max(0, Math.min(100, pct)) + '%';
    q(row, '.kjtb-bar').style.background = phase === 'complete' ? '#00a32a' : (phase === 'failed' || phase === 'interrupted' ? '#d63638' : '#6d28d9');
    q(row, '.kjtb-state').textContent = (LABELS[phase] || phase) + (pct && phase !== 'idle' ? ' \u00B7 ' + pct + '%' : '');
    var d = s.message || '';
    if (phase === 'importing' || phase === 'local_importing' || phase === 'corpus_importing') d = (+s.imported || 0).toLocaleString() + ' verses processed' + (s.current_file ? ' \u00B7 ' + s.current_file : '') + (s.source_bytes ? ' \u00B7 ' + human(s.source_bytes) + ' of ' + human(s.source_total) : '');
    if (phase === 'complete') d = (verses || +s.imported || 0).toLocaleString() + ' verses installed' + (s.message && /\(/.test(s.message) ? ' \u00B7 ' + s.message.replace(/^.*?\(/, '').replace(/\)$/, '') : '');
    if (phase === 'interrupted' && browser) d = 'The install through your browser stopped (the page was closed or reloaded). Press Install to start it again.';
    if (s.updated_text && phase !== 'idle') d += (d ? ' \u00B7 ' : '') + 'Last activity ' + s.updated_text;
    q(row, '.kjtb-detail').textContent = d;
    var stopped = phase === 'paused' || phase === 'interrupted';
    show(row, '.kjtb-gh', !active && phase !== 'complete' && !busy[id]);
    show(row, '.kjtb-start', !row.dataset.pack && (phase === 'idle' || phase === 'failed') && !verses && !busy[id]);
    show(row, '.kjtb-pause', active && !browser && !!busy[id]);
    show(row, '.kjtb-resume', stopped && !browser && !busy[id]);
    show(row, '.kjtb-cancel', (active && !busy[id]) || stopped || (phase === 'failed' && verses > 0));
    show(row, '.kjtb-del', verses > 0 && !active && !stopped && !busy[id]);
    show(row, '.kjtb-zip', !row.dataset.pack && phase !== 'complete');
    show(row, '.kjtb-zipfile', !row.dataset.pack && !active && phase !== 'complete' && !busy[id]);
  }
  function note(row, phase, pct, msg) {
    var s = Object.assign({}, last[row.dataset.id] || {}, { phase: phase, percent: pct, message: msg, updated_text: '' });
    render(row, s); q(row, '.kjtb-detail').textContent = msg;
  }
  function overall() {
    var done = 0, act = 0;
    rows.forEach(function (r) { var s = last[r.dataset.id] || {}; if (s.phase === 'complete') done++; if (busy[r.dataset.id] || ACTIVE.indexOf(s.phase) >= 0) act++; });
    var o = document.getElementById('kjtb-overall'); if (o) o.textContent = 'Translations installed: ' + done + ' / ' + rows.length + (act ? ' \u00B7 ' + act + ' working now - keep this page open' : '');
  }
  function refresh() {
    if (document.hidden) return Promise.resolve();
    return call({ action: 'kjtb_import_status_all' }, 4).then(function (all) {
      rows.forEach(function (r) { var s = all[r.dataset.id]; if (s && !busy[r.dataset.id] && !hold[r.dataset.id]) render(r, s); else if (s) last[r.dataset.id] = Object.assign(last[r.dataset.id] || {}, { verses: s.verses }); });
      overall(); return all;
    }).catch(function () {});
  }

  /* ---------- one job at a time ---------- */
  var queue = Promise.resolve();
  function enqueue(id, job) {
    busy[id] = 'waiting'; var row = rowOf(id); if (row) note(row, 'queued', 0, 'Waiting for the translation before it to finish\u2026');
    queue = queue.then(function () { return job(); }).catch(function () {}).then(function () { delete busy[id]; return refresh(); });
  }

  /* ---------- Install: through the browser, from GitHub ---------- */
  var meta = null;
  function getMeta() {
    if (meta) return meta;
    meta = Promise.all([
      fetch(GH + 'metadata/translations.csv').then(function (r) { if (!r.ok) throw new Error('GitHub list: HTTP ' + r.status); return r.text(); }),
      fetch(GH + 'metadata/vref.txt').then(function (r) { if (!r.ok) throw new Error('GitHub verse list: HTTP ' + r.status); return r.text(); })
    ]).then(function (x) {
      var langs = {};
      x[0].replace(/^\uFEFF/, '').split(/\r?\n/).forEach(function (l) { var m = /^"([^"]*)","([^"]*)"/.exec(l); if (m) langs[m[2]] = m[1]; });
      return { langs: langs, vref: x[1].split(/\r?\n/) };
    });
    meta.catch(function () { meta = null; });
    return meta;
  }
  function fetchText(id, langs) {
    var u = id.replace(/-/g, '_'), lang = langs[id], three = (/^[a-z]{3}/i.exec(id) || [''])[0].toLowerCase(), names = [];
    if (lang) names.push(lang + '-' + u, lang + '-' + id);
    if (three) names.push(three + '-' + u, three + '-' + id);
    names = names.filter(function (n, i) { return names.indexOf(n) === i; });
    var i = 0;
    function next() {
      if (i >= names.length) { var e = new Error('This translation is not in the GitHub copy of eBible. Press "Download ZIP", then "Import ZIP\u2026" in this row and choose the file you downloaded.'); e.final = true; return Promise.reject(e); }
      var n = names[i++];
      return fetch(GH + 'corpus/' + encodeURIComponent(n) + '.txt').then(function (r) { if (r.status === 404) return next(); if (!r.ok) throw new Error('GitHub: HTTP ' + r.status); return r.text().then(function (t) { return { name: n, text: t }; }); });
    }
    return next();
  }
  /* 4.13.0: Bibles that come with the plugin (Russian Synodal, Greek Orthodox): read from the plugin's own files */
  function packRows(url) {
    /* 4.21.1: the file is compressed (gzip) and comes through admin-ajax.php; the browser unpacks it */
    return fetch(url, { credentials: 'same-origin' }).then(function (r) {
      var ct = r.headers.get('Content-Type') || '';
      if (!r.ok || ct.indexOf('json') !== -1) return r.json().catch(function () { return null; }).then(function (j) { var e = new Error((j && j.data && j.data.message) || ('The Bible file in the plugin could not be read (HTTP ' + r.status + ').')); e.final = true; throw e; });
      if (typeof DecompressionStream === 'undefined') { var e2 = new Error('This browser cannot unpack the Bible file. Please use a current Chrome, Edge, Firefox or Safari.'); e2.final = true; throw e2; }
      return new Response(r.body.pipeThrough(new DecompressionStream('gzip'))).text();
    }).then(function (t) {
      var out = [];
      t.split(/\r?\n/).forEach(function (l) { var m = /^([1-4]?[A-Z]{2,3}) (\d+):(\d+) (.+)$/.exec(l); if (m) out.push([m[1], +m[2], +m[3], m[4]]); });
      return out;
    });
  }
  function installGh(id) {
    var row = rowOf(id); busy[id] = 'gh';
    if (row.dataset.pack) {
      note(row, 'browser', 2, 'Reading the Bible that comes with the plugin\u2026');
      return packRows(row.dataset.pack).then(function (out) {
        if (!out.length) { var e = new Error('The Bible file in the plugin is empty.'); e.final = true; throw e; }
        note(row, 'browser', 5, out.length.toLocaleString() + ' verses read; sending them to your site\u2026');
        return window.KJTB_IMPORT.importRows(id, out, function (done, all) {
          note(row, 'browser', Math.max(5, Math.round(done / all * 100)), done.toLocaleString() + ' of ' + all.toLocaleString() + ' verses installed \u00B7 keep this page open');
        }, { src: 'the Bible that comes with KJT Local Bible', how: 'Installing the Bible that comes with the plugin', onRetry: function (err, n) { note(row, 'browser', +((last[id] || {}).percent) || 5, 'Your server is busy; trying again (' + n + ' of 5)\u2026 ' + err.message); } });
      }).then(function () {
        delete busy[id]; render(row, { phase: 'complete', percent: 100, verses: 0, imported: 0, message: '' }); return refresh();
      }).catch(function (err) {
        delete busy[id]; hold[id] = 1; note(row, 'failed', 0, '\u2716 ' + err.message);
        last[id].phase = 'failed'; show(row, '.kjtb-gh', true); show(row, '.kjtb-cancel', true);
      });
    }
    note(row, 'browser', 2, 'Fetching from GitHub\u2026');
    return getMeta().then(function (m) {
      return fetchText(id, m.langs).then(function (f) {
        var lines = f.text.split(/\r?\n/), out = [];
        for (var i = 0; i < lines.length && i < m.vref.length; i++) {
          var t = lines[i].trim(); if (!t || t === '<range>') continue;
          var r = /^([1-3]?[A-Z]{2,3})\s+(\d+):(\d+)/.exec(m.vref[i].trim()); if (!r) continue;
          out.push([r[1], +r[2], +r[3], t.replace(/<range>/g, '').trim()]);
        }
        if (!out.length) { var e = new Error('The GitHub copy has no text for this translation. Press "Download ZIP", then "Import ZIP\u2026" in this row and choose the file you downloaded.'); e.final = true; throw e; }
        note(row, 'browser', 5, out.length.toLocaleString() + ' verses fetched; sending them to your site\u2026');
        return window.KJTB_IMPORT.importRows(id, out, function (done, all) {
          note(row, 'browser', Math.max(5, Math.round(done / all * 100)), done.toLocaleString() + ' of ' + all.toLocaleString() + ' verses installed \u00B7 keep this page open');
        }, {
          src: 'GitHub copy of eBible, through your browser', how: 'Installing through your browser from GitHub',
          onRetry: function (err, n) { note(row, 'browser', +((last[id] || {}).percent) || 5, 'Your server is busy; trying again (' + n + ' of 5)\u2026 ' + err.message); }
        });
      });
    }).then(function () {
      delete busy[id]; render(row, { phase: 'complete', percent: 100, verses: 0, imported: 0, message: '' }); return refresh();
    }).catch(function (err) {
      delete busy[id]; hold[id] = 1; note(row, 'failed', 0, '\u2716 ' + err.message);
      last[id].phase = 'failed'; show(row, '.kjtb-gh', true); show(row, '.kjtb-cancel', true);
    });
  }

  /* ---------- Import ZIP: a CODE_vpl.zip downloaded from eBible, opened by the browser ---------- */
  function installZip(id, file) {
    var row = rowOf(id); busy[id] = 'zip';
    note(row, 'browser', 2, 'Opening ' + file.name + '\u2026');
    return window.KJTB_IMPORT.versesFromFile(file).then(function (out) {
      if (!out.length) { var e = new Error('No verses were found in ' + file.name + '. Is it the translation\u2019s _vpl.zip?'); e.final = true; throw e; }
      return window.KJTB_IMPORT.importRows(id, out, function (done, all) {
        note(row, 'browser', Math.max(5, Math.round(done / all * 100)), done.toLocaleString() + ' of ' + all.toLocaleString() + ' verses installed \u00b7 keep this page open');
      }, {
        src: 'eBible ZIP opened in your browser', how: 'Installing from an eBible ZIP opened in your browser',
        onRetry: function (err, n) { note(row, 'browser', +((last[id] || {}).percent) || 5, 'Your server is busy; trying again (' + n + ' of 5)\u2026 ' + err.message); }
      });
    }).then(function () {
      delete busy[id]; render(row, { phase: 'complete', percent: 100, verses: 0, imported: 0, message: '' }); return refresh();
    }).catch(function (err) {
      delete busy[id]; hold[id] = 1; note(row, 'failed', 0, '\u2716 ' + err.message);
      last[id].phase = 'failed'; show(row, '.kjtb-gh', true); show(row, '.kjtb-zipfile', !row.dataset.pack); show(row, '.kjtb-cancel', true);
    });
  }

  /* ---------- Server import (the hosting server downloads it itself) ---------- */
  function serverLoop(id) {
    var row = rowOf(id); busy[id] = 'server';
    function step() {
      if (busy[id] !== 'server') return Promise.resolve();
      return call({ action: 'kjtb_import_step', id: id }, 0, function (err, n) { q(row, '.kjtb-detail').textContent = 'Your server is busy; trying again (' + n + ' of 5)\u2026 ' + err.message; })
        .then(function (s) { render(row, s); if (ACTIVE.indexOf(s.phase) < 0) return; return wait(400).then(step); });
    }
    return step().then(function () { delete busy[id]; }).catch(function (err) {
      delete busy[id]; hold[id] = 1; var s = Object.assign({}, last[id] || {}, { phase: 'interrupted', message: 'Stopped: ' + err.message + ' Your progress is saved - press Resume, or Cancel and use Install instead.', updated_text: '' });
      render(row, s);
    });
  }

  /* ---------- the buttons ---------- */
  rows.forEach(function (row) {
    var id = row.dataset.id;
    row.querySelector('.kjtb-actions').addEventListener('click', function (e) { if (e.target.closest('button')) delete hold[id]; }, true);
    q(row, '.kjtb-gh').addEventListener('click', function () {
      var s = last[id] || {};
      var start = function () { enqueue(id, function () { return installGh(id); }); };
      if ((+s.verses || 0) > 0 || (s.phase && s.phase !== 'idle')) {
        if ((+s.verses || 0) > 0 && !confirm('Part of this translation is already on the site. Remove it and install it again from the start?')) return;
        call({ action: 'kjtb_import_control', id: id, cmd: 'cancel' }, 2).then(start, function (e) { alert(e.message); });
      } else start();
    });
    var pick = document.createElement('input'); pick.type = 'file'; pick.accept = '.zip,.txt'; pick.hidden = true; row.appendChild(pick);
    q(row, '.kjtb-zipfile').addEventListener('click', function () { pick.value = ''; pick.click(); });
    pick.addEventListener('change', function () {
      var f = pick.files && pick.files[0]; if (!f) return;
      var s = last[id] || {}, start = function () { enqueue(id, function () { return installZip(id, f); }); };
      if ((+s.verses || 0) > 0 || (s.phase && s.phase !== 'idle')) {
        if ((+s.verses || 0) > 0 && !confirm('Part of this translation is already on the site. Remove it and install it again from this file?')) return;
        call({ action: 'kjtb_import_control', id: id, cmd: 'cancel' }, 2).then(start, function (e) { alert(e.message); });
      } else start();
    });
    q(row, '.kjtb-start').addEventListener('click', function () {
      call({ action: 'kjtb_import_start', id: id }, 2).then(function (s) { render(row, s); enqueue(id, function () { return serverLoop(id); }); }, function (e) { note(row, 'failed', 0, '\u2716 ' + e.message); });
    });
    q(row, '.kjtb-resume').addEventListener('click', function () {
      call({ action: 'kjtb_import_control', id: id, cmd: 'resume' }, 2).then(function (s) { render(row, s); enqueue(id, function () { return serverLoop(id); }); }, function (e) { alert(e.message); });
    });
    q(row, '.kjtb-pause').addEventListener('click', function () {
      busy[id] = 'pausing';
      call({ action: 'kjtb_import_control', id: id, cmd: 'pause' }, 2).then(function (s) { delete busy[id]; render(row, s); }, function (e) { alert(e.message); });
    });
    q(row, '.kjtb-cancel').addEventListener('click', function () {
      if (!confirm('Cancel this import? Whatever was imported of it so far is removed, and you can start again.')) return;
      busy[id] = 'cancelling';
      call({ action: 'kjtb_import_control', id: id, cmd: 'cancel' }, 2).then(function (s) { delete busy[id]; render(row, s); overall(); }, function (e) { delete busy[id]; alert(e.message); });
    });
    var del = q(row, '.kjtb-del');
    del.addEventListener('click', function () {
      var name = del.getAttribute('data-name') || id, def = del.getAttribute('data-default');
      var msg = 'Delete "' + name + '" from this site?\n\nIts verses are removed from the Bible reader. Readers\u2019 bookmarks and notes are kept, and you can install it again at any time.';
      if (def) msg += '\n\nNote: this is the Bible the ' + def + ' page opens in. Until it is installed again, ' + def + ' readers will see another translation.';
      if (!confirm(msg)) return;
      busy[id] = 'deleting'; note(row, 'queued', 0, 'Deleting\u2026');
      call({ action: 'kjtb_translation_delete', id: id }, 2).then(function (s) { delete busy[id]; render(row, s); overall(); }, function (e) { delete busy[id]; hold[id] = 1; note(row, 'failed', 0, '\u2716 ' + e.message); });
    });
  });

  /* 4.79.0: the Bibles of CrossWire: install the recommended ones (or all of them) one after another */
  (function () {
    var cw = rows.filter(function (r) { return r.dataset.cw; }); if (!cw.length) return;
    var table = cw[0].closest('table'), box = document.createElement('div');
    box.style.cssText = 'margin:14px 0;padding:12px 14px;background:#f6f0ff;border:2px solid #6d28d9;border-radius:8px';
    var rec = cw.filter(function (r) { return r.dataset.rec; });
    box.innerHTML = '<p style="margin:0 0 8px"><strong>Bibles from CrossWire Bible Society</strong> (' + cw.length + ' Bibles in ' + new Set(cw.map(function (r) { return r.children[1].textContent; })).size + ' languages, free to publish). Each is installed by your browser: keep this page open until the rows say Complete.</p>';
    function go(list) {
      var n = 0;
      list.forEach(function (r) { var b = r.querySelector('.kjtb-gh'), s = last[r.dataset.id] || {}; if (s.phase === 'complete' || (+s.verses || 0) > 0 || busy[r.dataset.id]) return; n++; enqueue(r.dataset.id, function () { return installGh(r.dataset.id); }); });
      msg.textContent = n ? n + ' Bibles are waiting their turn below; the first is being installed now.' : 'They are all installed already.';
    }
    var b1 = document.createElement('button'); b1.type = 'button'; b1.className = 'button button-primary'; b1.textContent = 'Install the ' + rec.length + ' recommended for Bible Corner';
    var b2 = document.createElement('button'); b2.type = 'button'; b2.className = 'button'; b2.style.marginLeft = '8px'; b2.textContent = 'Install all ' + cw.length;
    var msg = document.createElement('p'); msg.style.margin = '8px 0 0';
    b1.addEventListener('click', function () { go(rec); }); b2.addEventListener('click', function () { if (confirm('Install all ' + cw.length + ' CrossWire Bibles? It takes a while (keep this page open), and adds about ' + Math.round(cw.length * 6) + ' MB to the database.')) go(cw); });
    box.appendChild(b1); box.appendChild(b2); box.appendChild(msg);
    table.parentNode.insertBefore(box, table);
  })();

  /* start: carry on with server imports that were running, then refresh now and then */
  refresh().then(function (all) {
    if (!all) return;
    rows.forEach(function (r) { var s = all[r.dataset.id]; if (s && ACTIVE.indexOf(s.phase) >= 0 && !s.browser) enqueue(r.dataset.id, function () { return serverLoop(r.dataset.id); }); });
  });
  setInterval(refresh, 8000);
  document.addEventListener('visibilitychange', function () { if (!document.hidden) refresh(); });
})();
