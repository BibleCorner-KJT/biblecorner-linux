/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Local Bible - Pilgrim Keys on the Holy Bible page (4.0.0)
   - Signed out: "Sign in" offers the Pilgrim Key from Kids Corner (one tap if
     this device already has it; or words + number; or four pictures + number).
   - Signed in with a Pilgrim Key: a child's view (My Pilgrim Bible, a link to
     their stars in Kids Corner, the adult tools hidden). */
(function () {
  'use strict';
  var C = window.KJTB_PILGRIM_LINK; if (!C) return;
  var root = document.querySelector('.kjtb'), panel = document.getElementById('kjtb-account-zone') || document.getElementById('kjtb-study'); if (!root || !panel) return; /* 4.1.5: the account bar is in Sign in & backup */
  function el(tag, attrs, kids) { var n = document.createElement(tag); Object.keys(attrs || {}).forEach(function (k) { if (k === 'text') n.textContent = attrs[k]; else if (k === 'class') n.className = attrs[k]; else n.setAttribute(k, attrs[k]); }); (kids || []).forEach(function (c) { if (c) n.appendChild(typeof c === 'string' ? document.createTextNode(c) : c); }); return n; }
  function stored() { try { var m = JSON.parse(localStorage.getItem('kjt_pilgrim')); return m && m.key ? m.key : ''; } catch (e) { return ''; } }
  var PIC = {}; (C.pictures || []).forEach(function (p) { PIC[p[0]] = p[1]; });
  function display(norm) { if (!norm) return ''; if (norm.indexOf('P:') === 0) { var m = norm.split(':'); return m[1].split(',').map(function (p) { return PIC[p] || '?'; }).join(' ') + '  ' + m[2]; } return norm.slice(2).split('-').join(' \u00b7 '); }

  /* ---------- a child signed in ---------- */
  if (C.child) {
    root.classList.add('kjtb-child');
    var who = panel.querySelector('.kjtb-who');
    if (who) { who.innerHTML = ''; who.appendChild(document.createTextNode('\uD83E\uDDD2 ')); who.appendChild(el('strong', { text: 'My Pilgrim Bible' })); who.appendChild(el('small', { text: 'Every chapter you read earns stars in Kids Corner.' })); }
    var right = panel.querySelector('.kjtb-top-right');
    if (right && C.kids) right.insertBefore(el('a', { class: 'kjtb-top-btn kjtb-stars-link', href: C.kids, text: '\u2B50 My stars in Kids Corner' }), right.firstChild);
    try { window.dispatchEvent(new CustomEvent('kjtb-child-mode')); } catch (e) {}
    /* 4.1.0: one sign-out: logging out here also signs the child out of Kids Corner on this device */
    var out = panel.querySelector('.kjtb-logout');
    if (out) out.addEventListener('click', function () { ['kjt_pilgrim', 'kjt_achieve_v1', 'kjt_trail_v1', 'kjt_stories_v1', 'kjt_games_trophies', 'kjt_games_best', 'kjt_games_daily', 'kjt_kids_last', 'kjt_games_pauljourney', 'kjtb_bible_study', 'kjt_kids_reading'].forEach(function (k) { try { localStorage.removeItem(k); } catch (e) {} }); });
    return;
  }
  /* 4.1.0: children read in their own Bible in Kids Corner, so the Pilgrim Key no longer signs in here.
     Instead, a grown-up who used Kids Corner can bring that reading into their own study, once. */
  if (!C.ready || !(window.KJTB_STUDY && window.KJTB_STUDY.signedIn)) return;
  /* 4.1.5: its own panel and button ("Bring in Kids Corner reading") in Sign in & backup, no longer inside Backup & restore */
  var host = document.getElementById('kjtb-pilgrim-host'), backup = host || document.getElementById('kjtb-backup-panel'); if (!backup) return;
  var box = el('div', { class: 'kjtb-account-option kjtb-pilgrim-option kjtb-pilgrim-transfer', id: 'kjtb-pilgrim-transfer' });
  if (host) host.innerHTML = '';
  else box.appendChild(el('h4', { text: '\uD83E\uDDD2 Bring in my Kids Corner reading' }));
  box.appendChild(el('p', { text: 'Grew up with Kids Corner? Enter your Pilgrim Key once to bring every chapter you read, and your bookmarks and notes from My Little Bible, into your own study.' }));
  var msg = el('p', { class: 'kjtb-pilgrim-msg', role: 'status' });
  var retire = el('input', { type: 'checkbox', id: 'kjtb-pilgrim-retire' });
  var retireRow = el('label', { class: 'kjtb-delete-ok', for: 'kjtb-pilgrim-retire' }, [retire, ' ', el('span', { text: 'Retire the Pilgrim Key afterwards (its Kids Corner progress is deleted)' })]);
  function go(key) {
    msg.textContent = '\u2026';
    var body = new URLSearchParams({ action: 'kjtb_pilgrim_transfer', nonce: window.KJTB_STUDY.nonce, key: key, retire: retire.checked ? '1' : '0' });
    fetch(C.ajax, { method: 'POST', credentials: 'same-origin', body: body }).then(function (r) { return r.json(); }).then(function (j) {
      if (!j.success) { msg.textContent = (j.data && j.data.message) || 'Something went wrong. Please try again.'; return; }
      var d = j.data;
      var any = d.chapters || d.days || d.bookmarks;
      msg.textContent = any ? 'Done! ' + d.chapters + ' chapters, ' + d.days + ' reading days and ' + (d.bookmarks || 0) + ' bookmarks were added to your study.' : 'Nothing new to bring in: your study already has this reading.';
      if (d.retired) { try { var m = JSON.parse(localStorage.getItem('kjt_pilgrim')); if (m && m.key === key) localStorage.removeItem('kjt_pilgrim'); } catch (e) {} }
      if (any) setTimeout(function () { location.reload(); }, 2500);
    }).catch(function () { msg.textContent = 'Something went wrong. Please try again.'; });
  }
  var have = stored();
  if (have) {
    var b = el('button', { type: 'button', class: 'kjtb-btn-primary kjtb-pilgrim-continue' }, ['\u2B50 ', el('span', { text: 'Use the Pilgrim Key on this device' }), el('small', { text: display(have) })]);
    b.addEventListener('click', function () { go(have); }); box.appendChild(b);
  }
  /* words or pictures */
  var tabs = el('div', { class: 'kjtb-pilgrim-tabs', role: 'tablist' }), wordsBtn = el('button', { type: 'button', role: 'tab', 'aria-selected': 'true', text: 'Words' }), picsBtn = el('button', { type: 'button', role: 'tab', 'aria-selected': 'false', text: 'Pictures' });
  tabs.appendChild(wordsBtn); tabs.appendChild(picsBtn);
  var wordsPane = el('div', { class: 'kjtb-pilgrim-pane' }), picsPane = el('div', { class: 'kjtb-pilgrim-pane' }); picsPane.hidden = true;
  var wIn = el('input', { type: 'text', autocomplete: 'off', autocapitalize: 'characters', spellcheck: 'false', placeholder: 'LAMB STAR CEDAR 47', 'aria-label': 'Type your key words and number, like LAMB STAR CEDAR 47' });
  var wGo = el('button', { type: 'button', class: 'kjtb-btn-primary', text: 'Bring in my reading' });
  wordsPane.appendChild(el('label', { class: 'kjtb-pilgrim-label', text: 'Type your key words and number, like LAMB STAR CEDAR 47' })); wordsPane.appendChild(wIn); wordsPane.appendChild(wGo);
  wGo.addEventListener('click', function () {
    var parts = String(wIn.value || '').toUpperCase().split(/[^A-Z0-9]+/).filter(Boolean);
    if (parts.length !== 4 || !/^\d{2}$/.test(parts[3]) || parts.slice(0, 3).some(function (w) { return (C.words || []).indexOf(w) < 0; })) { msg.textContent = 'That is not a Pilgrim Key. Check it on your Pilgrim Card.'; return; }
    go('W:' + parts.slice(0, 3).join('-') + '-' + parts[3]);
  });
  wIn.addEventListener('keydown', function (e) { if (e.key === 'Enter') { e.preventDefault(); wGo.click(); } });
  var chosen = [], chosenRow = el('div', { class: 'kjtb-pilgrim-chosen', 'aria-live': 'polite' }), grid = el('div', { class: 'kjtb-pilgrim-pics' });
  function drawChosen() { chosenRow.innerHTML = ''; for (var i = 0; i < 4; i++) chosenRow.appendChild(el('span', { class: 'kjtb-pilgrim-slot' + (chosen[i] ? ' on' : ''), text: chosen[i] ? PIC[chosen[i]] : String(i + 1) })); }
  (C.pictures || []).forEach(function (p) { var pb = el('button', { type: 'button', title: p[0], 'aria-label': p[0], text: p[1] }); pb.addEventListener('click', function () { if (chosen.length < 4) { chosen.push(p[0]); drawChosen(); } }); grid.appendChild(pb); });
  var num = el('input', { type: 'text', inputmode: 'numeric', maxlength: '3', placeholder: '000', 'aria-label': 'Number' });
  var clear = el('button', { type: 'button', class: 'kjtb-pilgrim-clear', text: 'Clear' }); clear.addEventListener('click', function () { chosen = []; drawChosen(); });
  var pGo = el('button', { type: 'button', class: 'kjtb-btn-primary', text: 'Bring in my reading' });
  pGo.addEventListener('click', function () { if (chosen.length !== 4 || !/^\d{3}$/.test(num.value.trim())) { msg.textContent = 'Choose your 4 pictures in order, then the number'; return; } go('P:' + chosen.join(',').toUpperCase() + ':' + num.value.trim()); });
  picsPane.appendChild(el('p', { class: 'kjtb-pilgrim-label', text: 'Choose your 4 pictures in order, then the number' })); picsPane.appendChild(chosenRow); picsPane.appendChild(grid);
  picsPane.appendChild(el('div', { class: 'kjtb-pilgrim-numrow' }, [el('span', { text: 'Number' }), num, clear, pGo])); drawChosen();
  function show(words) { wordsPane.hidden = !words; picsPane.hidden = words; wordsBtn.setAttribute('aria-selected', words ? 'true' : 'false'); picsBtn.setAttribute('aria-selected', words ? 'false' : 'true'); }
  wordsBtn.addEventListener('click', function () { show(true); }); picsBtn.addEventListener('click', function () { show(false); });
  box.appendChild(tabs); box.appendChild(wordsPane); box.appendChild(picsPane); box.appendChild(retireRow); box.appendChild(msg);
  backup.appendChild(box);
})();
