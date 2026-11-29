/* KJT Break Free · enlarge only the very small software icons (Site Core 5.2.1)
   Many logos arrive with wide empty margins, or as thin wordmarks, so they
   look tiny next to the others in the same 44px frame. For each icon this
   measures the visible drawing (ignoring transparent/white margins). Only
   when it is clearly small is it enlarged and centred, never beyond its slot.
   Icons that already look right, or that were given a size by hand in the
   dashboard (scale above 1), are left untouched. */
(function () {
  'use strict';
  var TARGET_AREA = 1500;   /* about a 39 x 39 px visible drawing, like a typical full icon */
  var SMALL_AREA = 1000;    /* below this (about 32 x 32 px) counts as "small" */
  var MAX_SCALE = 2.6;

  function inkBox(img) {
    var nw = img.naturalWidth, nh = img.naturalHeight;
    if (!nw || !nh) return null;
    var k = Math.min(1, 160 / Math.max(nw, nh)), w = Math.max(1, Math.round(nw * k)), h = Math.max(1, Math.round(nh * k));
    var c = document.createElement('canvas'); c.width = w; c.height = h;
    var g = c.getContext('2d', { willReadFrequently: true });
    try { g.drawImage(img, 0, 0, w, h); var d = g.getImageData(0, 0, w, h).data; } catch (e) { return null; } /* other-site images can't be measured */
    var minX = w, minY = h, maxX = -1, maxY = -1;
    for (var y = 0; y < h; y++) for (var x = 0; x < w; x++) {
      var i = (y * w + x) * 4, a = d[i + 3];
      if (a > 28 && !(d[i] > 238 && d[i + 1] > 238 && d[i + 2] > 238)) {
        if (x < minX) minX = x; if (x > maxX) maxX = x; if (y < minY) minY = y; if (y > maxY) maxY = y;
      }
    }
    if (maxX < 0) return null;
    var corner = function (x, y) { var i = (y * w + x) * 4; return d[i + 3] > 200 && d[i] > 238 && d[i + 1] > 238 && d[i + 2] > 238; };
    var whiteBg = corner(0, 0) && corner(w - 1, 0) && corner(0, h - 1) && corner(w - 1, h - 1);
    return { x: minX / w, y: minY / h, w: (maxX - minX + 1) / w, h: (maxY - minY + 1) / h, whiteBg: whiteBg };
  }

  /* The size another script or the dashboard gave the icon, before any fitting. */
  function manualScale(img) {
    if (img.dataset.kjtBase === undefined) img.dataset.kjtBase = img.style.transform || '';
    var m = /scale\(([\d.]+)\)/.exec(img.dataset.kjtBase);
    return m ? Number(m[1]) : 1;
  }

  function fit(img) {
    if (img.dataset.kjtFitDone || !img.complete || !img.naturalWidth) return;
    if (manualScale(img) > 1.01) { img.dataset.kjtFitDone = 'manual'; return; }
    var box = inkBox(img); img.dataset.kjtFitDone = '1';
    if (!box) return;
    var slot = img.closest('[data-kjt-icon-slot], .bg-teal-soft') || img.parentElement;
    var bw = img.offsetWidth, bh = img.offsetHeight;
    if (!bw || !bh) return;
    var f = Math.min(bw / img.naturalWidth, bh / img.naturalHeight), rw = img.naturalWidth * f, rh = img.naturalHeight * f;
    var cw = box.w * rw, ch = box.h * rh, area = cw * ch;
    if (area >= SMALL_AREA && Math.min(cw, ch) >= 24) return; /* already comfortable */
    var roomW = Math.max(bw, (slot ? slot.clientWidth : bw) - 18), roomH = Math.max(bh, (slot ? slot.clientHeight : bh) - 10);
    var s = Math.min(Math.sqrt(TARGET_AREA / Math.max(area, 1)), roomW / cw, roomH / ch, MAX_SCALE);
    if (s < 1.12) return;
    /* Centre the drawing itself (logos are often off-centre in their file). */
    var ox = (box.x + box.w / 2) * rw + (bw - rw) / 2 - bw / 2;
    var oy = (box.y + box.h / 2) * rh + (bh - rh) / 2 - bh / 2;
    var t = 'scale(' + s.toFixed(3) + ') translate(' + (-ox).toFixed(1) + 'px,' + (-oy).toFixed(1) + 'px)';
    img.dataset.kjtFit = t;
    img.style.transformOrigin = 'center center';
    img.style.transform = t;
    if (box.whiteBg) img.style.mixBlendMode = 'multiply'; /* white box blends into the tile */
  }

  function all() { return document.querySelectorAll(':is([aria-label="Scrollable tool list"],[data-kjt-en-label="Scrollable tool list"]) [data-kjt-icon-slot] img, :is([aria-label="Scrollable tool list"],[data-kjt-en-label="Scrollable tool list"]) .bg-teal-soft img'); }
  function run() {
    all().forEach(function (img) {
      if (img.dataset.kjtFitBound) { fit(img); return; }
      img.dataset.kjtFitBound = '1';
      img.addEventListener('load', function () {
        if (img.dataset.kjtFit) { img.style.transform = img.dataset.kjtBase || ''; img.style.mixBlendMode = ''; }
        delete img.dataset.kjtFitDone; delete img.dataset.kjtFit; fit(img);
      });
      fit(img);
    });
  }
  /* Other scripts may swap an icon's picture or reset its size later. */
  new MutationObserver(function (list) {
    list.forEach(function (m) {
      var img = m.target;
      if (img.tagName !== 'IMG' || !img.dataset.kjtFit) return;
      if (m.attributeName === 'style' && img.style.transform !== img.dataset.kjtFit && (img.style.transform === '' || img.style.transform === 'scale(1)')) img.style.transform = img.dataset.kjtFit;
    });
  }).observe(document.documentElement, { subtree: true, attributes: true, attributeFilter: ['style'] });

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', run); else run();
  window.addEventListener('load', run);
  setTimeout(run, 1500); setTimeout(run, 4000);
  document.addEventListener('scroll', function () { clearTimeout(run.t); run.t = setTimeout(run, 300); }, { passive: true, capture: true });
})();
