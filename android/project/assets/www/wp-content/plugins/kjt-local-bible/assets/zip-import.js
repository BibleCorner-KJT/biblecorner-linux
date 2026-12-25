/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Local Bible - import eBible ZIPs in the browser (3.9.8; 4.6.1: clearer errors, patient retries)
   The browser opens each CODE_vpl.zip itself (no upload, so no host upload limit
   and no server unzipping), reads the verse file and sends the verses to the
   site in small batches. Any file name works ("fraLSG_vpl (1).zip" too); the
   translation is recognised from the name, or chosen from the list. */
(function () {
  'use strict';
  var box = document.getElementById('kjtb-zip-import'); if (!box) return;
  var VERSIONS = JSON.parse(box.getAttribute('data-versions') || '{}');
  var AJAX = box.getAttribute('data-ajax'), NONCE = box.getAttribute('data-nonce');
  var BATCH = 1500;

  function el(tag, attrs, kids) { var n = document.createElement(tag); Object.keys(attrs || {}).forEach(function (k) { if (k === 'text') n.textContent = attrs[k]; else n.setAttribute(k, attrs[k]); }); (kids || []).forEach(function (c) { if (c) n.appendChild(c); }); return n; }
  function guessId(name) {
    var base = String(name || '').replace(/\.zip$/i, '').replace(/\s*\(\d+\)\s*$/, '').replace(/[-_]vpl$/i, '').replace(/\s*\(\d+\)\s*$/, '').trim();
    if (VERSIONS[base]) return base;
    var lower = base.toLowerCase(); var hit = Object.keys(VERSIONS).filter(function (k) { return k.toLowerCase() === lower; })[0];
    return hit || '';
  }

  /* ---------- a small ZIP reader (stored and deflated entries) ---------- */
  function u16(v, o) { return v.getUint16(o, true); }
  function u32(v, o) { return v.getUint32(o, true); }
  function entries(buf) {
    var v = new DataView(buf), n = buf.byteLength, eocd = -1;
    for (var i = n - 22; i >= Math.max(0, n - 65558); i--) { if (u32(v, i) === 0x06054b50) { eocd = i; break; } }
    if (eocd < 0) throw new Error('This file is not a ZIP archive.');
    var count = u16(v, eocd + 10), off = u32(v, eocd + 16), out = [], dec = new TextDecoder('utf-8');
    for (var k = 0; k < count; k++) {
      if (u32(v, off) !== 0x02014b50) throw new Error('The ZIP archive is damaged.');
      var method = u16(v, off + 10), csize = u32(v, off + 20), usize = u32(v, off + 24), nlen = u16(v, off + 28), xlen = u16(v, off + 30), clen = u16(v, off + 32), local = u32(v, off + 42);
      var name = dec.decode(new Uint8Array(buf, off + 46, nlen));
      out.push({ name: name, method: method, csize: csize, usize: usize, local: local });
      off += 46 + nlen + xlen + clen;
    }
    return out;
  }
  function readEntry(buf, e) {
    var v = new DataView(buf); if (u32(v, e.local) !== 0x04034b50) return Promise.reject(new Error('The ZIP archive is damaged.'));
    var start = e.local + 30 + u16(v, e.local + 26) + u16(v, e.local + 28), data = new Uint8Array(buf, start, e.csize);
    if (e.method === 0) return Promise.resolve(data);
    if (e.method !== 8) return Promise.reject(new Error('This ZIP uses a compression the browser cannot open.'));
    if (typeof DecompressionStream === 'undefined') return Promise.reject(new Error('This browser is too old to open ZIP files. Please use a current Chrome, Edge, Firefox or Safari.'));
    return new Response(new Blob([data]).stream().pipeThrough(new DecompressionStream('deflate-raw'))).arrayBuffer().then(function (b) { return new Uint8Array(b); });
  }

  /* ---------- verse lines (same formats the server accepts) ---------- */
  var RE1 = /^([1-3]?[A-Z]{2,3})\s+(\d+):(\d+)\s+(.+)$/, RE2 = /^([1-3]?[A-Z]{2,3})(\d{3})(\d{3})\s+(.+)$/;
  function parse(text) {
    var rows = [], lines = text.replace(/^\uFEFF/, '').split(/\r?\n/);
    for (var i = 0; i < lines.length; i++) { var l = lines[i].trim(); if (!l) continue; var m = l.match(RE1) || l.match(RE2); if (m) rows.push([m[1], +m[2], +m[3], m[4]]); }
    return rows;
  }
  function pickText(list) {
    var txt = list.filter(function (e) { return /\.(txt|vpl)$/i.test(e.name) && e.usize > 0; });
    var best = txt.filter(function (e) { return /_vpl\.txt$/i.test(e.name); })[0];
    return best || txt.sort(function (a, b) { return b.usize - a.usize; })[0] || null;
  }
  function versesFromFile(file) {
    return file.arrayBuffer().then(function (buf) {
      if (/\.(txt|vpl)$/i.test(file.name)) return parse(new TextDecoder('utf-8').decode(buf));
      var e = pickText(entries(buf)); if (!e) throw new Error('No verse file (CODE_vpl.txt) was found in this ZIP.');
      return readEntry(buf, e).then(function (bytes) { return parse(new TextDecoder('utf-8').decode(bytes)); });
    });
  }

  /* ---------- sending to the site ---------- */
  /* 4.6.1: say what really went wrong (the host's error page, a time-out...) */
  function readJson(r) {
    return r.text().then(function (t) {
      try { return JSON.parse(t); } catch (e) {
        var txt = String(t || '').replace(/<style[\s\S]*?<\/style>|<script[\s\S]*?<\/script>/gi, ' ').replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim().slice(0, 160);
        throw new Error('The server answered ' + r.status + (r.statusText ? ' ' + r.statusText : '') + (txt ? ': ' + txt : ' with an empty page') + '.');
      }
    });
  }
  function post(data, tries) {
    tries = tries || 0;
    /* 4.21.2: sent as multipart (the letters go as they are; URL-encoding made Greek or Russian text three times bigger) */
    var body = new FormData(); body.append('_ajax_nonce', NONCE);
    Object.keys(data).forEach(function (k) { if (typeof data[k] !== 'function') body.append(k, data[k]); });
    return fetch(AJAX, { method: 'POST', credentials: 'same-origin', body: body })
      .then(function (r) { if (r.status === 413) { var e = new Error('The server says the batch is too large.'); e.tooBig = true; e.final = true; throw e; } return readJson(r); })
      .then(function (j) { if (!j || !j.success) { var e = new Error((j && j.data && j.data.message) || 'The site refused the verses.'); e.final = true; throw e; } return j.data; })
      .catch(function (err) {
        /* 4.6.1: busy hosts refuse quick requests now and then: wait longer each time */
        if (!err.final && tries < 5) { if (data.onRetry) data.onRetry(err, tries + 1); return new Promise(function (res) { setTimeout(res, [2, 5, 10, 20, 30][tries] * 1000); }).then(function () { return post(data, tries + 1); }); }
        throw err;
      });
  }
  /* 4.21.2: batches are measured in bytes (about 250 KB), not in verses, and get smaller by themselves
     when the server says a batch is too large (413) */
  var enc = window.TextEncoder ? new TextEncoder() : null;
  function bytes(s) { return enc ? enc.encode(s).length : s.length * 3; }
  function importRows(id, rows, progress, opts) {
    opts = opts || {};
    var i = 0, seq = 0, max = 250000, run = 'r' + Date.now().toString(36) + Math.random().toString(36).slice(2, 8);
    function take() {
      var n = 0, size = 2;
      while (i + n < rows.length && n < BATCH) { var b = bytes(JSON.stringify(rows[i + n])) + 1; if (n && size + b > max) break; size += b; n++; }
      return rows.slice(i, i + n);
    }
    function next() {
      if (i >= rows.length) return Promise.resolve();
      var chunk = take(), first = i === 0, last = i + chunk.length >= rows.length;
      return post({ action: 'kjtb_import_rows', id: id, rows: JSON.stringify(chunk), first: first ? '1' : '0', last: last ? '1' : '0', total: String(rows.length), run: run, seq: String(seq), src: opts.src || 'ZIP opened in the browser', how: opts.how || 'Importing from a ZIP opened in the browser', onRetry: opts.onRetry })
        .then(function () { seq++; i += chunk.length; progress(i, rows.length); return next(); }, function (err) {
          if (err.tooBig && max > 20000) { max = Math.floor(max / 2); if (opts.onRetry) opts.onRetry(new Error('Sending smaller batches.'), 1); return next(); }
          if (err.tooBig) err.message = 'Your server refuses even very small batches (413). Please ask your web host to raise the request size limit (LimitRequestBody or ModSecurity SecRequestBodyLimit).';
          throw err;
        });
    }
    return next();
  }

  window.KJTB_IMPORT = { importRows: importRows, post: post, readJson: readJson, versesFromFile: versesFromFile };

  /* ---------- the panel ---------- */
  var input = el('input', { type: 'file', accept: '.zip,.txt', multiple: 'multiple' });
  var list = el('div', { class: 'kjtb-zi-list' });
  var go = el('button', { type: 'button', class: 'button button-primary', text: 'Import selected files', disabled: 'disabled' });
  box.appendChild(el('p', {}, [input, document.createTextNode(' '), go]));
  box.appendChild(list);
  var jobs = [];
  input.addEventListener('change', function () {
    list.innerHTML = ''; jobs = [];
    [].slice.call(input.files).forEach(function (f) {
      var sel = el('select', { 'aria-label': 'Translation for ' + f.name }); sel.appendChild(el('option', { value: '', text: 'Choose the translation…' }));
      Object.keys(VERSIONS).forEach(function (k) { sel.appendChild(el('option', { value: k, text: VERSIONS[k] + ' (' + k + ')' })); });
      sel.value = guessId(f.name);
      var bar = el('div', { class: 'kjtb-zi-bar' }, [el('div', {})]), msg = el('small', { class: 'kjtb-zi-msg', text: sel.value ? 'Ready' : 'Choose which translation this file is.' });
      var row = el('div', { class: 'kjtb-zi-row' }, [el('strong', { text: f.name }), document.createTextNode(' '), sel, bar, msg]);
      list.appendChild(row); jobs.push({ file: f, sel: sel, bar: bar.firstChild, msg: msg, row: row });
      sel.addEventListener('change', function () { msg.textContent = sel.value ? 'Ready' : 'Choose which translation this file is.'; });
    });
    go.disabled = !jobs.length;
  });
  go.addEventListener('click', function () {
    go.disabled = true; input.disabled = true;
    var chain = Promise.resolve();
    jobs.forEach(function (j) {
      chain = chain.then(function () {
        var id = j.sel.value; if (!id) { j.msg.textContent = 'Skipped: no translation chosen.'; return; }
        j.sel.disabled = true; j.msg.textContent = 'Opening the ZIP…';
        return versesFromFile(j.file).then(function (rows) {
          if (!rows.length) throw new Error('No verses were found in this file.');
          j.count = rows.length;
          j.msg.textContent = rows.length.toLocaleString() + ' verses found; sending…';
          return importRows(id, rows, function (done, all) { j.bar.style.width = Math.round(done / all * 100) + '%'; j.msg.textContent = done.toLocaleString() + ' of ' + all.toLocaleString() + ' verses imported'; });
        }).then(function () {
          j.row.classList.add('done'); j.msg.textContent = '\u2713 ' + j.count.toLocaleString() + ' verses imported. Complete.';
          var tr = document.querySelector('tr[data-id="' + id + '"] .kjtb-state'); if (tr) tr.textContent = 'Complete \u00b7 100%';
        }).catch(function (err) { j.row.classList.add('failed'); j.msg.textContent = '\u2716 ' + err.message; });
      });
    });
    chain.then(function () { input.disabled = false; go.disabled = false; });
  });
})();
