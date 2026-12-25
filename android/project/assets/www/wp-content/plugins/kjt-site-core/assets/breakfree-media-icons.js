/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Site Core - Break Free icons from the Media Library (7.8.0).
 * Fills each software card's icon tile with the Media Library picture whose
 * name matches the card heading (exactly, or as the start of the name, e.g.
 * "Brave" for "Brave Browser"). Icons chosen in KJT > Media & Icons are
 * applied afterwards by kjt-393-icons.js and take priority.
 * Was a snippet in the theme's site.js (and two copies in Site Core). */
(function () {
  'use strict';
  var SLOT = '[data-kjt-icon-slot], .bg-teal-soft'; /* the mark, or the tile's class on pages built before 7.8.0 */
  var map = window.KJT_THEME_ICON_MAP || {};
  var entries = Object.entries(map);
  if (!entries.length) return;
  var norm = function (x) { return (x || '').replace(/\s+/g, ' ').trim().toLowerCase(); };
  var cards = document.querySelectorAll(':is([aria-label="Scrollable tool list"],[data-kjt-en-label="Scrollable tool list"]) > div');
  var slots = 0;
  cards.forEach(function (card) {
    var h = card.querySelector('h3');
    var title = h && h.textContent ? h.textContent.trim() : '';
    if (!title) return;
    var t = norm(title);
    var hit = entries.find(function (e) { return norm(e[0]) === t; }) ||
      entries.find(function (e) { var n = norm(e[0]); return t.startsWith(n) || n.startsWith(t); });
    if (!hit || !hit[1] || !hit[1].url) return;
    var slot = card.querySelector(SLOT);
    if (!slot) return;
    slots++;
    var img = slot.querySelector('img');
    if (!img) { img = document.createElement('img'); slot.appendChild(img); }
    img.src = hit[1].url; img.alt = title; img.loading = 'lazy'; img.decoding = 'async';
    img.className = 'max-h-10 w-auto object-contain';
  });
  if (cards.length && !slots && window.console) console.warn('KJT Break Free icons: no icon tiles found on this page.');
})();
