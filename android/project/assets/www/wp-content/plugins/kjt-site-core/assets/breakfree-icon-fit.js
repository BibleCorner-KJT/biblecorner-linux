/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Break Free · make every software icon look about the same size (Site Core 7.42.0)
   Many logos arrive with wide empty margins, or as thin wordmarks, so they
   look tiny next to the others in the same 52px frame. For each icon this
   measures the visible drawing (ignoring transparent/white margins) and, when
   it is clearly smaller than a typical icon, enlarges and centres it, never
   beyond its tile. Icons given a size by hand in the dashboard (scale above 1)
   are left as they are.
   7.42.0: the pictures are measured from a copy loaded from this same site.
   Icon addresses can point to the site's other domain (biblecorner.com or
   knowingjesus.today), and a browser does not let a page measure a picture
   from another domain, so before 7.42.0 no icon was ever enlarged. */
(function () {
  'use strict';
  var SIZE = 52;                         /* the icon frame, see kjt-393-icons.css */
  var TARGET_AREA = 0.80 * SIZE * SIZE;  /* a typical full icon fills about 80% of its frame */
  var SMALL_AREA = 0.62 * SIZE * SIZE;   /* below this counts as "small" */
  var MIN_SIDE = 0.62 * SIZE;            /* a drawing thinner than this also counts as small */
  var MIN_HEIGHT = 0.62 * SIZE;          /* wide wordmarks are made at least this tall, room allowing */
  var MAX_SCALE = 4;
  var boxes = {};                         /* measured drawings by picture address */

  /* The same picture from this site's own address, so it can be measured. */
  function sameSite(src) {
    try { var u = new URL(src, location.href); return u.origin === location.origin ? u.href : location.origin + u.pathname + u.search; }
    catch (e) { return src; }
  }
  function measure(src, done) {
    if (boxes[src] !== undefined) { if (boxes[src] && boxes[src].then) boxes[src].then.push(done); else done(boxes[src]); return; }
    var wait = { then: [done] }; boxes[src] = wait;
    var finish = function (b) { boxes[src] = b; wait.then.forEach(function (f) { f(b); }); };
    var tries = [sameSite(src), src], k = 0;
    (function next() {
      if (k >= tries.length) return finish(null);
      var p = new Image(), url = tries[k++];
      p.crossOrigin = 'anonymous'; p.decoding = 'async';
      p.onload = function () { var b = inkBox(p); if (b) finish(b); else next(); };
      p.onerror = next;
      p.src = url;
    })();
  }
  function inkBox(img) {
    var nw = img.naturalWidth, nh = img.naturalHeight;
    if (!nw || !nh) return null;
    var k = Math.min(1, 200 / Math.max(nw, nh)), w = Math.max(1, Math.round(nw * k)), h = Math.max(1, Math.round(nh * k));
    var c = document.createElement('canvas'); c.width = w; c.height = h;
    var g = c.getContext('2d', { willReadFrequently: true }), d;
    try { g.drawImage(img, 0, 0, w, h); d = g.getImageData(0, 0, w, h).data; } catch (e) { return null; }
    var minX = w, minY = h, maxX = -1, maxY = -1;
    for (var y = 0; y < h; y++) for (var x = 0; x < w; x++) {
      var i = (y * w + x) * 4;
      if (d[i + 3] > 28 && !(d[i] > 238 && d[i + 1] > 238 && d[i + 2] > 238)) {
        if (x < minX) minX = x; if (x > maxX) maxX = x; if (y < minY) minY = y; if (y > maxY) maxY = y;
      }
    }
    if (maxX < 0) return null;
    var corner = function (x, y) { var i = (y * w + x) * 4; return d[i + 3] > 200 && d[i] > 238 && d[i + 1] > 238 && d[i + 2] > 238; };
    return { nw: nw, nh: nh, x: minX / w, y: minY / h, w: (maxX - minX + 1) / w, h: (maxY - minY + 1) / h,
             whiteBg: corner(0, 0) && corner(w - 1, 0) && corner(0, h - 1) && corner(w - 1, h - 1) };
  }

  /* The size another script or the dashboard gave the icon, before any fitting. */
  function manualScale(img) {
    if (img.dataset.kjtBase === undefined) img.dataset.kjtBase = img.style.transform || '';
    var m = /scale\(([\d.]+)\)/.exec(img.dataset.kjtBase);
    return m ? Number(m[1]) : 1;
  }

  function apply(img, box) {
    if (!box || img.dataset.kjtFitSrc !== img.currentSrc + '|' + img.getAttribute('src')) return;
    var slot = img.closest('[data-kjt-icon-slot], .bg-teal-soft') || img.parentElement;
    var bw = img.offsetWidth, bh = img.offsetHeight;
    if (!bw || !bh) { img.dataset.kjtFitDone = ''; return; } /* hidden for now: try again later */
    var f = Math.min(bw / box.nw, bh / box.nh), rw = box.nw * f, rh = box.nh * f;
    var cw = box.w * rw, ch = box.h * rh, area = cw * ch;
    if (area >= SMALL_AREA && Math.min(cw, ch) >= MIN_SIDE) return; /* already a good size */
    var roomW = Math.max(bw, (slot ? slot.clientWidth : bw) - 24), roomH = Math.max(bh, (slot ? slot.clientHeight : bh) - 12);
    var s = Math.min(Math.max(Math.sqrt(TARGET_AREA / Math.max(area, 1)), MIN_HEIGHT / Math.max(ch, 1)), roomW / cw, roomH / ch, MAX_SCALE);
    if (s < 1.08) return;
    /* Centre the drawing itself (logos are often off-centre in their file). */
    var ox = (box.x + box.w / 2) * rw + (bw - rw) / 2 - bw / 2;
    var oy = (box.y + box.h / 2) * rh + (bh - rh) / 2 - bh / 2;
    var t = 'scale(' + s.toFixed(3) + ') translate(' + (-ox).toFixed(1) + 'px,' + (-oy).toFixed(1) + 'px)';
    img.dataset.kjtFit = t;
    img.style.transformOrigin = 'center center';
    img.style.transform = t;
    if (box.whiteBg) img.style.mixBlendMode = 'multiply'; /* white box blends into the tile */
  }

  function fit(img) {
    var src = img.getAttribute('src');
    if (!src || img.dataset.kjtFitDone) return;
    if (manualScale(img) > 1.01) { img.dataset.kjtFitDone = 'manual'; return; }
    img.dataset.kjtFitDone = '1';
    img.dataset.kjtFitSrc = img.currentSrc + '|' + src;
    measure(img.currentSrc || img.src, function (box) { apply(img, box); });
  }

  function all() { return document.querySelectorAll(':is([aria-label="Scrollable tool list"],[data-kjt-en-label="Scrollable tool list"]) [data-kjt-icon-slot] img, :is([aria-label="Scrollable tool list"],[data-kjt-en-label="Scrollable tool list"]) .bg-teal-soft img'); }
  function run() {
    all().forEach(function (img) {
      if (!img.dataset.kjtFitBound) {
        img.dataset.kjtFitBound = '1';
        img.addEventListener('load', function () {
          if (img.dataset.kjtFitSrc === img.currentSrc + '|' + img.getAttribute('src')) return; /* same picture */
          if (img.dataset.kjtFit) { img.style.transform = img.dataset.kjtBase || ''; img.style.mixBlendMode = ''; }
          delete img.dataset.kjtFitDone; delete img.dataset.kjtFit; delete img.dataset.kjtBase; fit(img);
        });
      }
      fit(img);
    });
  }
  /* Other scripts may reset an icon's size later. */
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
