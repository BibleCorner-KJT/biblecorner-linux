/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT name filter for the browser (Site Core 7.8.5): the same check as kjt-name-filter.php,
   for names that never leave the device (Kids Corner Pilgrim Card names, the progress report).
   The word lists come from the server (window.KJT_NAME_FILTER), so there is one list to keep. */
(function () {
  'use strict';
  var L = window.KJT_NAME_FILTER || { any: [], word: [], message: 'Please choose a kind name.' };
  var LEET = { '0': 'o', '1': 'i', '!': 'i', '|': 'i', '3': 'e', '4': 'a', '@': 'a', '5': 's', '$': 's', '7': 't', '8': 'b', '+': 't', '€': 'e' };
  function norm(s) {
    s = String(s || '').toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g, '').replace(/ß/g, 'ss').replace(/[æ]/g, 'ae').replace(/[œ]/g, 'oe').replace(/ø/g, 'o');
    return s.replace(/[01!|3@4$57+8€]/g, function (c) { return LEET[c] || c; });
  }
  var NONWORD = /[^\p{L}\p{N}]+/gu;
  function squash(s) { return s.replace(/(.)\1+/gu, '$1'); }
  function ok(name) {
    var raw = String(name || '').trim(); if (!raw) return true;
    var low = raw.toLowerCase(), n = norm(raw), joined = n.replace(NONWORD, '');
    var variants = [low, n, joined, squash(joined), low.replace(NONWORD, '')].filter(Boolean);
    for (var i = 0; i < L.any.length; i++) {
      var b = norm(L.any[i]) || L.any[i].toLowerCase(), bj = b.replace(NONWORD, '');
      for (var j = 0; j < variants.length; j++) {
        var v = variants[j];
        if (v.indexOf(b) >= 0 || (bj && v.indexOf(bj) >= 0) || (bj && bj.length >= 4 && squash(v).indexOf(squash(bj)) >= 0)) return false;
      }
    }
    var words = n.split(NONWORD).filter(Boolean); words.push(joined, squash(joined));
    for (var k = 0; k < L.word.length; k++) {
      var w = norm(L.word[k]); if (!w) continue;
      for (var m = 0; m < words.length; m++) if (words[m] === w || (w.length >= 4 && squash(words[m]) === squash(w))) return false;
    }
    return true;
  }
  window.KJTNameFilter = { ok: ok, message: L.message };
})();
