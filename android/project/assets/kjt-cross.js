/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT: every Orthodox cross (☦) is drawn with our own font, so its slanted bar is always right:
   raised on the viewer's left (Christ's right, toward the penitent thief), whatever fonts the device has. */
(function () {
  if (window.__kjtCross) return; window.__kjtCross = 1;
  var F = 'data:font/ttf;base64,AAEAAAALAIAAAwAwRFNJRwAAAAEAAAQEAAAACE9TLzKrm2o4AAABOAAAAGBjbWFwAAwmeQAAAaAAAAA0Z2x5ZrbtLxYAAAHcAAAAQmhlYWQwIsI2AAAAvAAAADZoaGVhBaICFQAAAPQAAAAkaG10eASIAAAAAAGYAAAACGxvY2EAIQAAAAAB1AAAAAZtYXhwAAcAEgAAARgAAAAgbmFtZZh6R5QAAAIgAAABtnBvc3RzdXjWAAAD2AAAACwAAQAAAAEAAA9RwopfDzz1AAED6AAAAADnPL9mAAAAAOc8v2YAPP9qAlgDIAAAAAMAAgAAAAAAAAABAAADhP8GAAAClAAAAHgCHAABAAAAAAAAAAAAAAAAAAAAAgABAAAAAgAQAAQAAAAAAAIAAAAAAAAAAAAAAAAAAAAAAAMCRAGQAAUABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAAAAAAAAAAAAD8/Pz8AACYmJiYDhP8GAAADhAD6AAAAAAAAAAAAAAAAAAAAIAAAAfQAAAKUAAAAAAACAAAAAwAAABQAAwABAAAAFAAEACAAAAAEAAQAAQAAJib//wAAJib//9nbAAEAAAAAAAAAAAAhAAAABAA8/2oCWAMgAAMABwALAA8AAAURMxEDNTMVBTUhFQE1BRUBHFyr+v51Ahz+SAFUlgO2/EoDFkhIqlJS/tVYoFgAAAAAAA4ArgABAAAAAAAAACAAAAABAAAAAAABAAkAIAABAAAAAAACAAcAKQABAAAAAAADAA0AMAABAAAAAAAEAAkAIAABAAAAAAAFAAsAPQABAAAAAAAGABAASAADAAEECQAAAEAAWAADAAEECQABABIAmAADAAEECQACAA4AqgADAAEECQADABoAuAADAAEECQAEABIAmAADAAEECQAFABYA0gADAAEECQAGACAA6Etub3dpbmcgSmVzdXMgVG9kYXksIGZyZWUgdG8gdXNlS0pUIENyb3NzUmVndWxhcktKVCBDcm9zcyAxLjBWZXJzaW9uIDEuMEtKVENyb3NzLVJlZ3VsYXIASwBuAG8AdwBpAG4AZwAgAEoAZQBzAHUAcwAgAFQAbwBkAGEAeQAsACAAZgByAGUAZQAgAHQAbwAgAHUAcwBlAEsASgBUACAAQwByAG8AcwBzAFIAZQBnAHUAbABhAHIASwBKAFQAIABDAHIAbwBzAHMAIAAxAC4AMABWAGUAcgBzAGkAbwBuACAAMQAuADAASwBKAFQAQwByAG8AcwBzAC0AUgBlAGcAdQBsAGEAcgAAAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgAAAQIFY3Jvc3MAAAABAAAAAA==';
  var css = '@font-face{font-family:"KJT Cross";src:url(' + F + ') format("truetype");font-display:block}'
    + '.kjt-x{font-family:"KJT Cross"!important;font-style:normal!important;font-weight:400!important;font-variant-emoji:text}';
  var st = document.createElement('style'); st.id = 'kjt-cross-font'; st.textContent = css;
  (document.head || document.documentElement).appendChild(st);
  var RX = /☦️?/g, SKIP = /^(SCRIPT|STYLE|TEXTAREA|INPUT|SELECT|OPTION|NOSCRIPT|TITLE|svg|SVG)$/;
  function wrap(root) {
    if (!root || !document.body) return;
    var w = document.createTreeWalker(root, 4, { acceptNode: function (n) {
      if (n.nodeValue.indexOf('☦') < 0) return 2;
      for (var p = n.parentNode; p && p !== root.parentNode; p = p.parentNode) {
        if (p.nodeType !== 1) continue;
        if (SKIP.test(p.nodeName) || p.isContentEditable || (p.classList && p.classList.contains('kjt-x'))) return 2;
      }
      return 1; } });
    var list = [], n; while ((n = w.nextNode())) list.push(n);
    list.forEach(function (t) {
      var s = t.nodeValue, frag = document.createDocumentFragment(), last = 0; RX.lastIndex = 0; var m;
      while ((m = RX.exec(s))) {
        if (m.index > last) frag.appendChild(document.createTextNode(s.slice(last, m.index)));
        var sp = document.createElement('span'); sp.className = 'kjt-x'; sp.textContent = '☦'; frag.appendChild(sp);
        last = m.index + m[0].length;
      }
      if (last < s.length) frag.appendChild(document.createTextNode(s.slice(last)));
      if (t.parentNode) t.parentNode.replaceChild(frag, t);
    });
  }
  var q = [], pend = false;
  function soon(n) { q.push(n); if (pend) return; pend = true;
    (window.requestAnimationFrame || setTimeout)(function () { pend = false; var l = q; q = [];
      l.forEach(function (x) { if (x.isConnected === false) return; if (x.nodeType === 3) { if (x.parentNode) wrap(x.parentNode); } else if (x.nodeType === 1) wrap(x); }); }); }
  function start() {
    wrap(document.body);
    try { new MutationObserver(function (ms) { ms.forEach(function (m) {
      if (m.type === 'characterData') { if (m.target.nodeValue.indexOf('\u2626') >= 0) soon(m.target); return; }
      for (var i = 0; i < m.addedNodes.length; i++) { var a = m.addedNodes[i];
        if (a.nodeType === 1 && a.classList && a.classList.contains('kjt-x')) continue;
        if ((a.textContent || '').indexOf('\u2626') >= 0) soon(a); } }); })
      .observe(document.body, { childList: true, subtree: true, characterData: true }); } catch (e) {}
  }
  if (document.body) start(); else document.addEventListener('DOMContentLoaded', start);
})();
