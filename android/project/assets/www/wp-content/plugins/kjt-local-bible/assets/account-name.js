/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Local Bible - a name for the study, and saving the key in the browser (4.9.1)
   - Your name (optional, private) can be added or changed any time under
     Sign in & backup > Study key. It is shown only to you.
   - The study key box on the sign-in form is a password box (with a Show button),
     so browsers and phones offer to save the key and fill it in next time.
   - "Save in my browser" beside a shown key stores the name and key in the
     browser's password manager where the browser allows it (Chrome, Edge,
     Android); other browsers offer to save it at the next sign-in. */
(function () {
  'use strict';
  var A = window.KJTB_ACCOUNT || {}, S = window.KJTB_STUDY || {};
  function T(s) { try { return (window.KJTB_T && window.KJTB_T(s)) || s; } catch (e) { return s; } }
  /* show / hide the key */
  document.addEventListener('click', function (e) {
    var b = e.target.closest && e.target.closest('[data-kjtb-key-eye]'); if (!b) return;
    var i = document.getElementById('kjtb-key-input'); if (!i) return;
    var show = i.type === 'password'; i.type = show ? 'text' : 'password';
    b.setAttribute('aria-pressed', show ? 'true' : 'false'); b.setAttribute('aria-label', T(show ? 'Hide the key' : 'Show the key'));
  });
  /* save the name */
  document.addEventListener('click', function (e) {
    var b = e.target.closest && e.target.closest('[data-kjtb-name-save]'); if (!b) return;
    var i = document.getElementById('kjtb-name-input'), st = document.querySelector('.kjtb-name-status'); if (!i || !S.ajax) return;
    b.disabled = true; if (st) st.textContent = T('Saving\u2026');
    var body = new URLSearchParams({ action: 'kjtb_name_set', nonce: S.nonce, name: i.value });
    fetch(S.ajax, { method: 'POST', credentials: 'same-origin', body: body }).then(function (r) { return r.json(); }).then(function (j) {
      if (!j || !j.success) throw new Error((j && j.data && j.data.message) || 'error');
      A.name = j.data.name; i.value = j.data.name;
      var who = document.querySelector('.kjtb-who strong'); if (who) who.textContent = A.name || T('My study');
      if (st) st.textContent = A.name ? '\u2713 ' + T('Name saved.') : '\u2713 ' + T('Name removed.');
    }).catch(function (err) { if (st) st.textContent = err && err.message && err.message !== 'error' && !/fetch|json/i.test(err.message) ? T(err.message) : T('The name could not be saved. Please try again.'); }).then(function () { b.disabled = false; });
  });
  /* "Save in my browser" beside a key that is shown */
  var KEYRE = /KJT-[A-Z0-9]{4}-[A-Z0-9]{4}-[A-Z0-9]{4}-[A-Z0-9]{4}/;
  function addSave(box) {
    if (!box || box.querySelector('[data-kjtb-key-store]')) return;
    var m = KEYRE.exec(box.textContent || ''); if (!m) return;
    var key = m[0], wrap = document.createElement('div'); wrap.className = 'kjtb-key-store';
    var b = document.createElement('button'); b.type = 'button'; b.setAttribute('data-kjtb-key-store', ''); b.textContent = '\uD83D\uDCBE ' + T('Save in my browser');
    var note = document.createElement('p'); note.className = 'kjtb-key-store__note'; note.setAttribute('role', 'status');
    b.addEventListener('click', function () {
      var nameIn = document.getElementById('kjtb-name-input') || document.getElementById('kjtb-new-name');
      var name = (A.name || (nameIn && nameIn.value) || '').trim() || 'Knowing Jesus Today';
      if (window.PasswordCredential && navigator.credentials && navigator.credentials.store) {
        try {
          navigator.credentials.store(new window.PasswordCredential({ id: name, password: key, name: name + ' \u00B7 Knowing Jesus Today' }))
            .then(function () { note.textContent = '\u2713 ' + T('If your browser asked, your key is now saved. Next time it can fill it in for you.'); })
            .catch(function () { note.textContent = T('Your browser did not save it. It will offer to save your key the next time you sign in with your name and key.'); });
          return;
        } catch (e) {}
      }
      note.textContent = T('This browser saves keys when you sign in: next time, type your name and key in \u201CAlready have a key?\u201D and accept its offer to save them.');
    });
    wrap.appendChild(b); wrap.appendChild(note); box.appendChild(wrap);
  }
  function scan() { document.querySelectorAll('.kjtb-key-box, #kjtb-key-shown').forEach(addSave); }
  scan();
  var shown = document.getElementById('kjtb-key-shown');
  if (shown && window.MutationObserver) new MutationObserver(function () { setTimeout(function () { addSave(shown); }, 30); }).observe(shown, { childList: true, subtree: true });
  /* the name typed at sign-in is remembered with the key by the browser; prefill it from the last time */
  var nm = document.getElementById('kjtb-key-name');
  if (nm) { try { if (!nm.value) nm.value = localStorage.getItem('kjtb_key_name') || ''; } catch (e) {}
    var f = nm.form; if (f) f.addEventListener('submit', function () { try { localStorage.setItem('kjtb_key_name', nm.value.trim()); } catch (e) {} }); }

  /* 4.9.8: the study-key forms: a name with bad language is not accepted (kjt-name-filter.php) */
  document.addEventListener('submit', function (e) {
    var f = e.target, n = f && f.querySelector && f.querySelector('input[name="kjtb_name"]');
    if (!n || !n.value.trim() || !window.KJTNameFilter || window.KJTNameFilter.ok(n.value)) return;
    e.preventDefault(); window.alert(T(window.KJTNameFilter.message)); n.focus();
  }, true);
})();
