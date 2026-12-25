/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Local Bible - safety copies and recently deleted (4.19.0)
   For a signed-in study (study-safety.php keeps them in the reader's own account):
   - Backup & restore gets "Safety copies": the copies kept before every big change
     and once a day, each with a "Bring back" button. The study as it is at that
     moment is kept as a copy first, so bringing one back can be undone too.
   - Saved passages gets "Recently deleted": bookmarks deleted in the last 30 days,
     each with a "Bring back" button.
   Text is in English here and translated on the page like the rest of the study. */
(function () {
  'use strict';
  var tries = 0;
  (function wait() { if (window.KJTB_STUDY_API) start(); else if (tries++ < 150) setTimeout(wait, 100); })();
  function start() {
    var API = window.KJTB_STUDY_API, S = window.KJTB_STUDY || {};
    if (!API || API.guest || !S.signedIn) return;
    var T = function (x) { return window.KJTB_T ? window.KJTB_T(x) : x; };
    var locale = window.KJTB_UI && window.KJTB_UI_LANG !== 'en' ? window.KJTB_UI.locale : undefined;
    function el(tag, cls, text) { var n = document.createElement(tag); if (cls) n.className = cls; if (text != null) n.textContent = text; return n; }
    function when(t) { var d = new Date(t * 1000); try { return d.toLocaleString(locale, { day: 'numeric', month: 'short', year: 'numeric', hour: '2-digit', minute: '2-digit' }); } catch (e) { return d.toLocaleString(); } }
    function post(op, data, again) {
      var body = new URLSearchParams(Object.assign({ action: 'kjtb_study_safety', nonce: S.nonce, op: op }, data || {}));
      return fetch(S.ajax, { method: 'POST', credentials: 'same-origin', cache: 'no-store', body: body }).then(function (r) {
        return r.json().catch(function () { return null; }).then(function (j) {
          if (j && j.success) return j.data;
          if (!again && (r.status === 403 || r.status === -1) && window.KJTB_OFFLINE && KJTB_OFFLINE.fresh) return KJTB_OFFLINE.fresh().then(function () { S = window.KJTB_STUDY || S; return post(op, data, true); });
          throw new Error((j && j.data && j.data.message) || T('Something went wrong. Please try again.'));
        });
      });
    }
    var WHY = { daily: 'Daily copy', big: 'Before a big change', 'import': 'Before an import', restore: 'Before a copy was brought back', pads: 'Before Study Pads were removed' };
    function counts(x) { return T('%n bookmarks').replace('%n', x.n) + ' · ' + T('%n Study Pads').replace('%n', x.p); }
    function afterRestore(d) {
      if (d.records && API.setRecords) API.setRecords(d.records); else if (API.reload) API.reload();
      if (window.KJTB_PADS && KJTB_PADS.reload) KJTB_PADS.reload();
      if (d.deleted) drawTrash(d.deleted);
    }

    /* ---------- safety copies (in Backup & restore) ---------- */
    var backup = document.getElementById('kjtb-backup-panel'), safe = null, copiesList = null, copiesMsg = null;
    if (backup) {
      safe = el('div', 'kjtb-safe'); safe.id = 'kjtb-safe';
      safe.append(el('p', 'kjtb-safe__t', 'Safety copies'), el('p', 'kjtb-box-text', 'Before every big change, and once a day, a copy of your bookmarks, notes and Study Pads is kept in your account. If something went wrong, bring one back. Your study as it is now is kept as a copy first, so this can be undone too.'));
      copiesMsg = el('p', 'kjtb-safe__msg', ''); copiesMsg.setAttribute('role', 'status');
      copiesList = el('ul', 'kjtb-safe__list'); safe.append(copiesList, copiesMsg); backup.append(safe);
      var loaded = false, load = function () { if (loaded) return; loaded = true; refresh(); };
      new MutationObserver(function () { if (!backup.hidden) load(); }).observe(backup, { attributes: true, attributeFilter: ['hidden'] });
      if (!backup.hidden) load();
    }
    function drawCopies(list) {
      if (!copiesList) return; copiesList.replaceChildren();
      if (!list.length) { copiesList.append(el('li', '', 'No safety copies yet. The first one is made with your next change.')); return; }
      list.forEach(function (x) {
        var li = el('li'), b = el('button', '', 'Bring back'); b.type = 'button';
        li.append(el('span', 'kjtb-safe__when', when(x.t)), el('span', 'kjtb-safe__what', T(WHY[x.why] || 'Safety copy') + ' · ' + counts(x)), b);
        b.addEventListener('click', function () {
          if (!confirm(T('Bring back this copy? Your study as it is now is kept as a safety copy first, so you can undo this.'))) return;
          b.disabled = true; copiesMsg.textContent = T('Bringing back your study…');
          post('restore_copy', { i: String(x.i), t: String(x.t) }).then(function (d) { afterRestore(d); drawCopies(d.copies || []); copiesMsg.textContent = T('Your study was brought back from the copy of %s.').replace('%s', when(x.t)); })
            .catch(function (e) { copiesMsg.textContent = e.message; b.disabled = false; });
        });
        copiesList.append(li);
      });
    }

    /* ---------- recently deleted (under Saved passages) ---------- */
    var saved = document.getElementById('kjtb-saved'), trash = null, trashCount = null, trashList = null, trashMsg = null, allBack = null;
    if (saved) {
      trash = el('details', 'kjtb-trash'); trash.id = 'kjtb-trash'; trash.hidden = true;
      var sum = el('summary'); sum.append(el('span', '', 'Recently deleted'), document.createTextNode(' '), trashCount = el('span', 'kjtb-trash__count', ''));
      var body = el('div', 'kjtb-trash__body');
      body.append(el('p', 'kjtb-box-text', 'Bookmarks you delete are kept here for 30 days.'));
      allBack = el('button', 'kjtb-btn-quiet', 'Bring them all back'); allBack.type = 'button';
      trashMsg = el('p', 'kjtb-safe__msg', ''); trashMsg.setAttribute('role', 'status');
      trashList = el('ul', 'kjtb-safe__list');
      body.append(allBack, trashList, trashMsg); trash.append(sum, body);
      saved.after(trash);
      allBack.addEventListener('click', function () { var ids = [].map.call(trashList.querySelectorAll('li[data-id]'), function (li) { return li.dataset.id; }); bring(ids, allBack); });
    }
    function bring(ids, btn) {
      if (!ids.length) return; if (btn) btn.disabled = true;
      post('restore_deleted', { ids: JSON.stringify(ids) }).then(function (d) {
        afterRestore({ records: d.records, deleted: d.deleted });
        trashMsg.textContent = T('%n bookmarks brought back.').replace('%n', d.restored + (d.kept || 0));
      }).catch(function (e) { trashMsg.textContent = e.message; }).then(function () { if (btn) btn.disabled = false; });
    }
    function drawTrash(list) {
      if (!trash) return;
      trash.hidden = !list.length; trashCount.textContent = '(' + list.length + ')';
      trashList.replaceChildren();
      list.slice(0, 300).forEach(function (x) {
        var li = el('li'); li.dataset.id = x.id;
        var b = el('button', '', 'Bring back'); b.type = 'button'; b.addEventListener('click', function () { bring([x.id], b); });
        var what = (x.note || '').trim(); what = what.length > 90 ? what.slice(0, 90) + '…' : what;
        li.append(el('span', 'kjtb-trash__ref', API.label ? API.label(x) : x.book + ' ' + x.chapter + (window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':')) + x.verse), el('span', 'kjtb-safe__what', (what ? what + ' · ' : '') + T('Deleted %s').replace('%s', when(x.deleted))), b);
        trashList.append(li);
      });
      allBack.hidden = list.length < 2;
    }
    function refresh() {
      return post('list').then(function (d) { drawCopies(d.copies || []); drawTrash(d.deleted || []); }).catch(function () {});
    }
    /* after a delete, the list of recently deleted is brought up to date */
    var lastN = -1, timer = 0;
    window.addEventListener('kjtb-study-records', function (e) {
      var n = ((e.detail && e.detail.records) || []).length;
      if (lastN >= 0 && n < lastN) { clearTimeout(timer); timer = setTimeout(refresh, 400); }
      lastN = n;
    });
    refresh();
  }
})();
