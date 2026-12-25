/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Local Bible 3.7.0 · translation credit line under the reader.
   Shows the licence of the selected translation, and the full credit text
   when its licence requires one (window.KJTB_CREDITS, from study-panel.php). */
document.addEventListener('DOMContentLoaded', function () {
  var root = document.querySelector('.kjtb'), select = root && root.querySelector('#kjtb-translation');
  if (!root || !select || !window.KJTB) return;
  var credits = window.KJTB_CREDITS || {};
  var line = document.createElement('p');
  line.className = 'kjtb-credit';
  line.setAttribute('aria-live', 'polite');
  var anchor = root.querySelector('.kjtb-reading-grid') || root.querySelector('#kjtb-reader');
  if (!anchor) return;
  anchor.after(line);
  var last = null;
  function update() {
    var id = select.value;
    if (id === last) return;
    last = id;
    var v = (window.KJTB.versions || {})[id];
    line.textContent = credits[id] || (v ? v[1] + ' \u00b7 ' + v[3] : '');
    line.hidden = !line.textContent;
  }
  select.addEventListener('change', update);
  window.addEventListener('hashchange', function () { setTimeout(update, 400); });
  setInterval(update, 1500); /* the reader can change translation without a change event */
  update();
});
