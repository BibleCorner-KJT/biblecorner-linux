/* KJT Site Core 7.13.0 - Find a Church (includes/churches.php).
   Search, "Near me", filters and the list all work in the browser. Only a typed town goes to this site's
   server (to find where it is).
   7.14.0: the directory covers the world, so it is kept in squares of 2° (about 200 km). The page reads a
   small index (how many churches each square holds: the bubbles on the world map), then only the squares
   around the visitor's town, or the ones shown on the map once it is zoomed in. */
(function () {
  'use strict';
  /* 7.15.3: the name of the contact page's site */
  function site(u) { return /facebook\.com|fb\.com/i.test(u) ? 'Facebook' : /vk\.com/i.test(u) ? 'VK' : /instagram\.com/i.test(u) ? 'Instagram' : /youtube\.com|youtu\.be/i.test(u) ? 'YouTube' : /t\.me\/|telegram\.me/i.test(u) ? 'Telegram' : 'Contact'; }
  var C = window.KJT_CH, root = document.getElementById('kjt-churches');
  if (!C || !root) return;
  function T(s) { try { return window.KJT_LANG && KJT_LANG.lang && KJT_LANG.lang !== 'en' ? KJT_LANG.t(s) : s; } catch (e) { return s; } }
  function el(tag, cls, txt) { var n = document.createElement(tag); if (cls) n.className = cls; if (txt != null) n.textContent = txt; return n; }
  function norm(s) { return String(s || '').toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g, '').replace(/\bst\.?\s/g, 'saint ').replace(/\s+/g, ' ').trim(); }
  var $ = function (s) { return root.querySelector(s); };
  var form = $('.kjt-ch__search'), input = $('#kjt-ch-q'), near = $('#kjt-ch-near'), jurSel = $('#kjt-ch-jur'), status = $('#kjt-ch-status'), list = $('#kjt-ch-list'), mapBox = $('#kjt-ch-map');
  var fsc = null, auto = false, viewMode = false, full = false, all = [], byId = {}, kind = '', jur = '', center = null, centerLabel = '', shown = [], map = null, mapReady = false, popup = null;

  function say(t) { status.textContent = t; }
  function dist(a, b) { var R = 6371, r = Math.PI / 180, dLa = (b[0] - a[0]) * r, dLo = (b[1] - a[1]) * r, x = Math.sin(dLa / 2) * Math.sin(dLa / 2) + Math.cos(a[0] * r) * Math.cos(b[0] * r) * Math.sin(dLo / 2) * Math.sin(dLo / 2); return 2 * R * Math.asin(Math.sqrt(x)); }
  /* 7.19.2: always metric: metres under 1 km (to the nearest 10 m), then kilometres */
  function fmtDist(km) { var m = Math.max(10, Math.round(km * 100) * 10); return m < 1000 ? m + ' m' : (km < 10 ? km.toFixed(1) : Math.round(km)) + ' km'; }
  function passes(c) { return (!kind || (kind === 'monastery' ? c.kind === 'monastery' : c.kind !== 'monastery')) && (!jur || c.jur === jur); }

  /* ---------- the data ---------- */
  var idx = {}, size = 2, total = 0, countries = 0, loaded = {};
  function key(la, lo) { var b = Math.floor(lo / size), n = Math.round(360 / size); b = ((b + n / 2) % n + n) % n - n / 2; return Math.floor(la / size) + '_' + b; }
  function add(a) {
    if (byId[a[0]]) return;
    var c = { id: a[0], name: a[1] || T('Orthodox church'), kind: C.kinds[a[2]] || 'church', jur: a[3], addr: a[4], city: a[5], region: a[6], post: a[7], cc: a[8], lat: a[9], lon: a[10], web: a[11], phone: a[12], times: a[13], en: a[14] || '', mail: a[15] || '', contact: a[16] || '' };
    c.k = norm([c.name, c.en, c.city, c.region, c.post, c.addr].join(' '));
    if (c.lat || c.lon) { all.push(c); byId[c.id] = c; }
  }
  function load(keys) {
    var want = keys.filter(function (k) { return idx[k] && !loaded[k]; });
    want.forEach(function (k) {
      loaded[k] = fetch(C.data + 'c_' + k + '.json?v=' + (idx[k].v || 0), { credentials: 'omit' }).then(function (r) { if (!r.ok) throw 0; return r.json(); })
        .then(function (j) { (j.c || []).forEach(add); }).catch(function () { delete loaded[k]; });
    });
    return Promise.all(keys.map(function (k) { return loaded[k]; })).then(function () { if (want.length) toMap(); });
  }
  /* the squares around a point, ring r */
  function around(la, lo, r) {
    var a = Math.floor(la / size), b = Math.floor(lo / size), out = [];
    for (var i = -r; i <= r; i++) for (var j = -r; j <= r; j++) out.push(key((a + i + 0.5) * size, (b + j + 0.5) * size));
    return out;
  }
  /* how far the edge of the squares read so far is (km): nothing beyond it can be closer */
  function edge(la, lo, r) {
    var a = Math.floor(la / size), b = Math.floor(lo / size);
    var dLa = Math.min(la - (a - r) * size, (a + r + 1) * size - la), dLo = Math.min(lo - (b - r) * size, (b + r + 1) * size - lo);
    return Math.min(dLa * 111.2, dLo * 111.2 * Math.max(0.05, Math.cos(la * Math.PI / 180)));
  }
  function readNear(la, lo) {
    var r = 0;
    function step() {
      return load(around(la, lo, r)).then(function () {
        var d = all.filter(passes).map(function (c) { return dist([la, lo], [c.lat, c.lon]); }).sort(function (x, y) { return x - y; });
        if (d.length >= 40 && d[39] <= edge(la, lo, r) || d.length && r >= 2 || r >= 6) {
          if (all.length) return;
          /* far from any church: the three squares with churches closest to here */
          var near = Object.keys(idx).sort(function (x, y) { return dist([la, lo], [idx[x].lat, idx[x].lon]) - dist([la, lo], [idx[y].lat, idx[y].lon]); }).slice(0, 3);
          return load(near);
        }
        r++; return step();
      });
    }
    return step();
  }
  fetch(C.data + 'index.json', { credentials: 'omit', cache: 'no-cache' }).then(function (r) { if (!r.ok) throw 0; return r.json(); }).then(function (j) {
    size = j.size || 2; total = j.n || 0; countries = j.countries || 0;
    (j.cells || []).forEach(function (c) { idx[c[0]] = { n: c[1], lat: c[2], lon: c[3], v: c[4] }; });
    toIndex();
    var q = (input.value || '').trim();
    if (q) search(q); else idle();
    /* 7.19.0: "church near me" in the site search: the page starts with "Near me" (the browser asks first) */
    try { if (!q && new URLSearchParams(location.search).get('near') === '1') near.click(); } catch (e) {}
  }).catch(function () { say(T('The directory could not be loaded. Please try again later.')); });

  function idle() {
    list.innerHTML = '';
    if (!total) return say(T('The directory is being prepared. Please come back soon.'));
    say(countries > 1 ? T('{0} Orthodox churches and monasteries in {1} countries. Type your town or use “Near me”.').replace('{0}', total.toLocaleString()).replace('{1}', countries) : T('{0} Orthodox churches and monasteries in the directory. Type your town or use “Near me”.').replace('{0}', total.toLocaleString()));
  }

  /* ---------- the map ---------- */
  var DETAIL = 6; /* from this zoom on, each church; below it, a bubble per square */
  function geojson() {
    return { type: 'FeatureCollection', features: all.filter(passes).map(function (c) { return { type: 'Feature', id: c.id, properties: { id: c.id, m: c.kind === 'monastery' ? 1 : 0 }, geometry: { type: 'Point', coordinates: [c.lon, c.lat] } }; }) };
  }
  function squares() {
    return { type: 'FeatureCollection', features: Object.keys(idx).map(function (k) { var c = idx[k]; return { type: 'Feature', properties: { n: c.n, k: k }, geometry: { type: 'Point', coordinates: [c.lon, c.lat] } }; }) };
  }
  function noMap(why) { root.classList.add('kjt-ch--nomap'); mapBox.textContent = why || T('The map cannot be shown on this device, but the list works.'); }
  try {
    if (!window.maplibregl || (maplibregl.supported && !maplibregl.supported())) noMap();
    else {
      /* 7.14.1: Arabic, Hebrew and Persian names on the map are joined and written right to left
         (without this plugin MapLibre draws their letters apart and in the wrong order) */
      try { if (C.rtl && maplibregl.setRTLTextPlugin && (!maplibregl.getRTLTextPluginStatus || maplibregl.getRTLTextPluginStatus() === 'unavailable')) { var r = maplibregl.setRTLTextPlugin(C.rtl, true); if (r && r.catch) r.catch(function () {}); } } catch (e) {}
      map = new maplibregl.Map({ container: mapBox, style: C.style, center: [30, 25], zoom: 1.2, attributionControl: { compact: true }, cooperativeGestures: matchMedia('(pointer:coarse)').matches, locale: { 'FullscreenControl.Enter': T('Show the map full screen'), 'FullscreenControl.Exit': T('Leave full screen'), 'NavigationControl.ZoomIn': T('Zoom in'), 'NavigationControl.ZoomOut': T('Zoom out') } });
      map.addControl(new maplibregl.NavigationControl({ showCompass: false }), 'top-right');
      /* 7.18.4: full screen. MapLibre uses the browser's full screen, or (iPhone) fills the window instead */
      try {
        fsc = new maplibregl.FullscreenControl({ container: mapBox }); map.addControl(fsc, 'top-right');
        /* on a phone, one finger moves the map in full screen (on the page, two fingers, so the page still scrolls) */
        var coop = function (on) { try { if (map.cooperativeGestures) on ? map.cooperativeGestures.enable() : map.cooperativeGestures.disable(); } catch (e) {} };
        fsc.on('fullscreenstart', function () { full = true; root.classList.add('kjt-ch--full'); coop(false); });
        fsc.on('fullscreenend', function () { full = false; root.classList.remove('kjt-ch--full'); if (matchMedia('(pointer:coarse)').matches) coop(true); setTimeout(inView, 300); });
      } catch (e) {}
      map.on('error', function (e) { if (!mapReady && e && e.error && /style|Failed to fetch/i.test(String(e.error.message || ''))) noMap(T('The map could not be loaded right now, but the list works.')); });
      map.on('load', function () {
        mapReady = true;
        /* the world: a bubble per square, with its number of churches */
        map.addSource('sq', { type: 'geojson', data: squares(), cluster: true, clusterRadius: 50, clusterMaxZoom: DETAIL - 1, clusterProperties: { n: ['+', ['get', 'n']] } });
        map.addLayer({ id: 'sq', type: 'circle', source: 'sq', maxzoom: DETAIL, paint: { 'circle-color': '#3e093f', 'circle-opacity': 0.85, 'circle-radius': ['step', ['get', 'n'], 13, 20, 16, 100, 20, 500, 25, 2000, 31], 'circle-stroke-width': 2, 'circle-stroke-color': '#ffd166' } });
        try { map.addLayer({ id: 'sq-n', type: 'symbol', source: 'sq', maxzoom: DETAIL, layout: { 'text-field': ['case', ['>=', ['get', 'n'], 1000], ['concat', ['to-string', ['round', ['/', ['get', 'n'], 1000]]], 'k'], ['to-string', ['get', 'n']]], 'text-font': ['Noto Sans Bold'], 'text-size': 12 }, paint: { 'text-color': '#ffffff' } }); } catch (e) {}
        /* closer: each church (grouped while they are close together) */
        map.addSource('ch', { type: 'geojson', data: geojson(), cluster: true, clusterRadius: 42, clusterMaxZoom: 11 });
        map.addLayer({ id: 'cl', type: 'circle', source: 'ch', minzoom: DETAIL, filter: ['has', 'point_count'], paint: { 'circle-color': '#3e093f', 'circle-opacity': 0.88, 'circle-radius': ['step', ['get', 'point_count'], 15, 10, 19, 50, 24, 200, 30], 'circle-stroke-width': 2, 'circle-stroke-color': '#ffd166' } });
        try { map.addLayer({ id: 'cl-n', type: 'symbol', source: 'ch', minzoom: DETAIL, filter: ['has', 'point_count'], layout: { 'text-field': '{point_count_abbreviated}', 'text-font': ['Noto Sans Bold'], 'text-size': 12 }, paint: { 'text-color': '#ffffff' } }); } catch (e) {}
        map.addLayer({ id: 'pt', type: 'circle', source: 'ch', minzoom: DETAIL, filter: ['!', ['has', 'point_count']], paint: { 'circle-color': ['case', ['==', ['get', 'm'], 1], '#0b7778', '#7a1f6b'], 'circle-radius': ['interpolate', ['linear'], ['zoom'], 4, 5, 12, 8, 16, 11], 'circle-stroke-width': 2, 'circle-stroke-color': '#ffffff' } });
        map.on('click', 'sq', function (e) { var f = e.features && e.features[0]; if (f) map.easeTo({ center: f.geometry.coordinates, zoom: Math.max(map.getZoom() + 2.5, f.properties.cluster ? 0 : DETAIL + 1) }); });
        map.on('click', 'cl', function (e) {
          var f = map.queryRenderedFeatures(e.point, { layers: ['cl'] })[0]; if (!f) return;
          map.getSource('ch').getClusterExpansionZoom(f.properties.cluster_id).then(function (z) { map.easeTo({ center: f.geometry.coordinates, zoom: z + 0.5 }); }).catch(function () {});
        });
        map.on('click', 'pt', function (e) { var f = e.features && e.features[0]; if (f) select(byId[f.properties.id], false); });
        ['sq', 'cl', 'pt'].forEach(function (l) { map.on('mouseenter', l, function () { map.getCanvas().style.cursor = 'pointer'; }); map.on('mouseleave', l, function () { map.getCanvas().style.cursor = ''; }); });
        /* zoomed in: read the squares in view */
        map.on('moveend', function () {
          /* 7.18.5: the list follows the map when the visitor moves it (not when the page moves it to show a search) */
          var byVisitor = !auto; auto = false;
          if (map.getZoom() < DETAIL - 0.5) { if (byVisitor && viewMode) { viewMode = false; idle(); } return; }
          var b = map.getBounds(), keys = [];
          for (var la = Math.floor(b.getSouth() / size) * size; la < b.getNorth(); la += size) for (var lo = Math.floor(b.getWest() / size) * size; lo < b.getEast(); lo += size) keys.push(key(la + size / 2, lo + size / 2));
          if (keys.length <= 40) load(keys).then(function () { if (byVisitor) inView(); });
        });
        if (shown.length) fit(shown);
      });
    }
  } catch (e) { noMap(); }
  function toIndex() { if (mapReady && map.getSource('sq')) map.getSource('sq').setData(squares()); }
  function toMap() { if (mapReady && map.getSource('ch')) map.getSource('ch').setData(geojson()); }
  function fit(items) {
    if (!mapReady) return;
    var pts = items.slice(0, 12).map(function (c) { return [c.lon, c.lat]; }); if (center) pts.push([center[1], center[0]]);
    if (!pts.length) return;
    var b = new maplibregl.LngLatBounds(pts[0], pts[0]); pts.forEach(function (p) { b.extend(p); });
    var cam = null; try { cam = map.cameraForBounds(b, { padding: 50, maxZoom: 13 }); } catch (e) {}
    auto = true;
    if (cam) { cam.zoom = Math.max(cam.zoom, DETAIL + 0.5); cam.duration = 700; map.easeTo(cam); } else map.fitBounds(b, { padding: 50, maxZoom: 13, duration: 700 });
  }
  function pop(c) {
    if (!mapReady) return;
    if (popup) popup.remove();
    var box = el('div', 'kjt-ch__pop'); box.setAttribute('data-kjt-notr', '');
    box.appendChild(el('strong', '', c.name)); if (c.en) box.appendChild(el('em', '', c.en));
    var a = place(c); if (a) box.appendChild(el('span', '', a));
    if (C.jurNotes && C.jurNotes[c.jur]) { box.appendChild(el('span', 'kjt-ch__jur-p', T(C.jurs[c.jur]))); box.appendChild(el('span', 'kjt-ch__jnote', 'ⓘ ' + T(C.jurNotes[c.jur]))); }
    /* 7.14.1: the website, phone, email and contact page in the bubble too */
    var links = el('span', 'kjt-ch__poplinks');
    var go = el('a', '', '🧭 ' + T('Directions')); go.href = '#'; go.addEventListener('click', function (e) { e.preventDefault(); route.open(c); }); links.appendChild(go);
    if (c.web) { var w = el('a', '', '🌐 ' + T('Website')); w.href = c.web; w.target = '_blank'; w.rel = 'noopener nofollow'; links.appendChild(w); }
    if (c.phone) { var ph = el('a', '', '☎ ' + c.phone); ph.href = 'tel:' + c.phone.replace(/[^\d+]/g, ''); links.appendChild(ph); }
    if (c.mail) { var m = el('a', '', '✉ ' + T('Email')); m.href = 'mailto:' + c.mail; links.appendChild(m); }
    if (c.contact) { var ct = el('a', '', T(site(c.contact)) + ' ↗'); ct.href = c.contact; ct.target = '_blank'; ct.rel = 'noopener nofollow'; links.appendChild(ct); }
    box.appendChild(links);
    popup = new maplibregl.Popup({ offset: 12, maxWidth: '260px' }).setLngLat([c.lon, c.lat]).setDOMContent(box).addTo(map);
  }

  /* ---------- the list ---------- */
  function place(c) { return [c.addr, c.city, c.region, c.post].filter(Boolean).join(', '); }
  var clearBtn = $('#kjt-ch-clear');
  function draw(items, head, noFit) {
    shown = items; viewMode = !!noFit; list.innerHTML = ''; if (clearBtn) clearBtn.hidden = !items.length;
    items.forEach(function (c) {
      var li = el('li', 'kjt-ch__item kjt-ch__item--' + c.kind); li.setAttribute('data-id', c.id);
      var top = el('div', 'kjt-ch__itop');
      var nm = el('button', 'kjt-ch__name', c.name); nm.type = 'button'; nm.setAttribute('data-kjt-notr', ''); nm.addEventListener('click', function () { select(c, true); });
      /* 7.14.1: the name in English, under the name as the church writes it */
      var nw = el('div', 'kjt-ch__nmw'); nw.appendChild(nm);
      if (c.en) { var en = el('span', 'kjt-ch__en', c.en); en.setAttribute('data-kjt-notr', ''); en.setAttribute('lang', 'en'); nw.appendChild(en); }
      top.appendChild(nw);
      if (c.d != null) top.appendChild(el('span', 'kjt-ch__dist', fmtDist(c.d)));
      li.appendChild(top);
      li.appendChild(el('p', 'kjt-ch__meta', T(C.kindNames[C.kinds.indexOf(c.kind)] || 'Church') + ' · ' + T(C.jurs[c.jur] || C.jurs.other)));
      if (C.jurNotes && C.jurNotes[c.jur]) li.appendChild(el('p', 'kjt-ch__jnote', 'ⓘ ' + T(C.jurNotes[c.jur]))); /* 7.19.1 */
      var a = place(c); if (a) { var p = el('p', 'kjt-ch__addr', a); p.setAttribute('data-kjt-notr', ''); li.appendChild(p); }
      if (c.times) { var tm = el('p', 'kjt-ch__times', '🕯 ' + c.times); tm.setAttribute('data-kjt-notr', ''); li.appendChild(tm); }
      var acts = el('p', 'kjt-ch__acts');
      var d = el('button', 'kjt-ch__btn', '🧭 ' + T('Directions')); d.type = 'button'; d.addEventListener('click', function () { route.open(c); }); acts.appendChild(d);
      if (c.web) { var w = el('a', 'kjt-ch__btn kjt-ch__btn--line', T('Website')); w.href = c.web; w.target = '_blank'; w.rel = 'noopener nofollow'; acts.appendChild(w); }
      if (c.mail) { var m = el('a', 'kjt-ch__btn kjt-ch__btn--line', '✉ ' + T('Email')); m.href = 'mailto:' + c.mail; acts.appendChild(m); }
      if (c.contact) { var ct = el('a', 'kjt-ch__btn kjt-ch__btn--line', T(site(c.contact))); ct.href = c.contact; ct.target = '_blank'; ct.rel = 'noopener nofollow'; acts.appendChild(ct); }
      if (c.phone) { var ph = el('a', 'kjt-ch__btn kjt-ch__btn--line', '☎ ' + c.phone); ph.href = 'tel:' + c.phone.replace(/[^\d+]/g, ''); ph.setAttribute('data-kjt-notr', ''); acts.appendChild(ph); }
      var fix = el('button', 'kjt-ch__fix', T('Something wrong?')); fix.type = 'button'; fix.addEventListener('click', function () { correct(c); }); acts.appendChild(fix);
      li.appendChild(acts); list.appendChild(li);
    });
    say(head);
    if (!noFit) fit(items);
  }
  /* 7.18.5: zoomed in on a country or a region, the list shows the churches in view, the nearest to the
     centre of the map first (not in full screen: the list is hidden then; it is brought up to date on leaving) */
  function inView() {
    if (!mapReady || full || map.getZoom() < DETAIL - 0.5) return;
    var b = map.getBounds(), c0 = map.getCenter(), mid = [c0.lat, c0.lng];
    var inside = all.filter(function (c) { return passes(c) && b.contains([c.lon, c.lat]); });
    if (!inside.length) { viewMode = true; shown = []; list.innerHTML = ''; return say(T('No churches in this part of the map. Zoom out to see more.')); }
    inside.forEach(function (c) { c.d = null; c.m = dist(mid, [c.lat, c.lon]); });
    inside.sort(function (x, y) { return x.m - y.m; });
    var cap = innerWidth < 900 ? 20 : 50, items = inside.slice(0, cap);
    center = null;
    draw(items, T('In this part of the map: {0} churches and monasteries.').replace('{0}', inside.length.toLocaleString()) + ' ' + (inside.length > cap ? T('The {0} nearest the centre of the map are listed; zoom in to see the others.').replace('{0}', cap) : ''), true);
  }
  function select(c, fly) {
    if (!c) return;
    [].forEach.call(list.querySelectorAll('.is-on'), function (x) { x.classList.remove('is-on'); });
    var li = list.querySelector('[data-id="' + c.id + '"]');
    if (li) { li.classList.add('is-on'); if (!fly) li.scrollIntoView({ block: 'nearest', behavior: 'smooth' }); }
    if (mapReady) { if (fly) { auto = true; map.flyTo({ center: [c.lon, c.lat], zoom: Math.max(map.getZoom(), 14), duration: 800 }); } pop(c); if (fly && innerWidth < 900) mapBox.scrollIntoView({ block: 'center', behavior: 'smooth' }); }
  }
  function nearest(lat, lon, label, ready) {
    if (!ready) { say(T('Looking for the nearest churches…')); return readNear(lat, lon).then(function () { nearest(lat, lon, label, true); }); }
    center = [lat, lon]; centerLabel = label || '';
    var items = all.filter(passes).map(function (c) { c.d = dist(center, [c.lat, c.lon]); return c; }).sort(function (a, b) { return a.d - b.d; }).slice(0, 40);
    if (!items.length) { list.innerHTML = ''; say(T('No churches found with these filters.')); return; }
    draw(items, (label ? T('Nearest to {0}:').replace('{0}', label) : T('Nearest to you:')) + ' ' + T('{0} shown, the closest first.').replace('{0}', items.length));
  }

  /* ---------- search ---------- */
  var churchy = /\b(saint|holy|orthodox|church|cathedral|monastery|skete|chapel|mission|theotokos|annunciation|resurrection|transfiguration|trinity|nativity|dormition|protection|ascension)\b/;
  function search(q) {
    var nq = norm(q); if (!nq) return idle();
    try { var u = new URL(location.href); u.searchParams.set('q', q); history.replaceState(history.state, '', u); } catch (e) {}
    var any = nq.length >= 3 ? all.filter(function (c) { return c.k.indexOf(nq) >= 0; }) : [], hits = any.filter(passes);
    if (any.length && !hits.length && churchy.test(nq)) { list.innerHTML = ''; return say(T('No churches found with these filters.')); }
    if (hits.length && (churchy.test(nq) || hits.length <= 3 && hits.some(function (c) { return norm(c.name).indexOf(nq) >= 0; }))) {
      hits.forEach(function (c) { c.d = null; }); center = null;
      return draw(hits.slice(0, 60), T('Churches matching “{0}”:').replace('{0}', q) + ' ' + hits.length);
    }
    say(T('Looking for {0}…').replace('{0}', q));
    fetch(C.geo + (C.geo.indexOf('?') < 0 ? '?' : '&') + 'q=' + encodeURIComponent(q)).then(function (r) { return r.json(); }).then(function (j) {
      if (j && j.found) return nearest(j.lat, j.lon, q);
      if (hits.length) { hits.forEach(function (c) { c.d = null; }); center = null; return draw(hits.slice(0, 60), T('Churches matching “{0}”:').replace('{0}', q) + ' ' + hits.length); }
      list.innerHTML = ''; say(T('“{0}” was not found. Try the name of a town, or a postcode.').replace('{0}', q));
    }).catch(function () {
      if (hits.length) return draw(hits.slice(0, 60), T('Churches matching “{0}”:').replace('{0}', q) + ' ' + hits.length);
      say(T('The search could not be done right now. Please try again, or use “Near me”.'));
    });
  }
  form.addEventListener('submit', function (e) { e.preventDefault(); search(input.value.trim()); });
  /* 7.14.1: clear the search, the list and the map back to the start */
  if (clearBtn) clearBtn.addEventListener('click', function () {
    input.value = ''; center = null; centerLabel = ''; shown = []; clearBtn.hidden = true;
    try { var u = new URL(location.href); u.searchParams.delete('q'); history.replaceState(history.state, '', u); } catch (e) {}
    if (popup) { popup.remove(); popup = null; }
    idle(); if (mapReady) map.easeTo({ center: [30, 25], zoom: 1.2, duration: 600 });
    input.focus();
  });
  near.addEventListener('click', function () {
    if (!navigator.geolocation) return say(T('Your browser cannot share your location. Please type your town.'));
    say(T('Finding where you are… (your location stays on your device)'));
    navigator.geolocation.getCurrentPosition(function (p) { nearest(p.coords.latitude, p.coords.longitude, ''); }, function () { say(T('Your location could not be found. Please type your town.')); }, { enableHighAccuracy: false, timeout: 12000, maximumAge: 600000 });
  });
  /* 7.20.1: "Churches near me" in the Bible Corner app opens this page with ?near=1: look at once */
  try { if (new URL(location.href).searchParams.get('near') === '1') setTimeout(function () { near.click(); }, 400); } catch (e) {}
  function refilter() { toMap(); if (viewMode) inView(); else if (center) nearest(center[0], center[1], centerLabel, false); else if ((input.value || '').trim()) search(input.value.trim()); else idle(); }
  [].forEach.call(root.querySelectorAll('.kjt-ch__kinds button'), function (b) {
    b.addEventListener('click', function () { kind = b.getAttribute('data-kind'); [].forEach.call(root.querySelectorAll('.kjt-ch__kinds button'), function (x) { x.setAttribute('aria-pressed', x === b ? 'true' : 'false'); }); refilter(); });
  });
  jurSel.addEventListener('change', function () { jur = jurSel.value; refilter(); });

  /* ---------- 7.19.5: the way to a church, on this map (no other website) ----------
     "Directions" opens the map in full screen with a small panel: car, on foot or by bike; the start from the
     device's location or a point picked on the map. The way is found by OpenStreetMap's routing service (OSRM,
     run by FOSSGIS: only the two points are sent) and drawn here, with its distance, time and every turn, in the
     visitor's language. "Follow me" moves your position along it, shows the next turn and finds a new way if you
     leave it. */
  var route = (function () {
    var R = C.route || {}, panel = null, dest = null, start = null, mode = 'car', mk = {}, data = null, steps = [], watch = null, follow = false, stepAt = 0, lastRe = 0, picking = false, textLib = null;
    function km(m) { return m < 1000 ? Math.max(10, Math.round(m / 10) * 10) + ' m' : (m < 10000 ? (m / 1000).toFixed(1) : Math.round(m / 1000)) + ' km'; }
    function dur(s) { var mi = Math.max(1, Math.round(s / 60)); return mi < 60 ? mi + ' ' + T('min') : Math.floor(mi / 60) + ' ' + T('h') + ' ' + (mi % 60 ? (mi % 60) + ' ' + T('min') : ''); }
    function lib() {
      if (textLib) return textLib;
      textLib = new Promise(function (ok) { if (!R.text) return ok(null); var sc = document.createElement('script'); sc.src = R.text; sc.onload = function () { try { ok(window.OSRMTextInstructions('v5')); } catch (e) { ok(null); } }; sc.onerror = function () { ok(null); }; document.head.appendChild(sc); });
      return textLib;
    }
    function ilang() { var l = (window.KJT_LANG && KJT_LANG.lang) || 'en'; return { zh: 'zh-Hans', ar: 'ar', es: 'es', fr: 'fr', ru: 'ru' }[l] || 'en'; }
    function dot(cls, txt) { var d = el('div', 'kjt-ch__mk ' + cls, txt || ''); return d; }
    function marker(k, ll, cls, txt, drag) {
      if (mk[k]) { mk[k].setLngLat(ll); return mk[k]; }
      mk[k] = new maplibregl.Marker({ element: dot(cls, txt), draggable: !!drag }).setLngLat(ll).addTo(map);
      if (drag) mk[k].on('dragend', function () { var p = mk[k].getLngLat(); start = [p.lat, p.lng]; find(); });
      return mk[k];
    }
    function unmark(k) { if (mk[k]) { mk[k].remove(); delete mk[k]; } }
    function build() {
      panel = el('div', 'kjt-ch__route'); panel.setAttribute('data-kjt-notr', ''); /* its words are already in the visitor's language */
      panel.innerHTML = '<div class="kjt-ch__rhead"><strong class="kjt-ch__rto"></strong><button type="button" class="kjt-ch__rx" aria-label="' + T('Close') + '">✕</button></div>'
        + '<div class="kjt-ch__rmodes" role="group"><button type="button" data-m="car" aria-pressed="true">🚗 <span>' + T('By car') + '</span></button><button type="button" data-m="foot" aria-pressed="false">🚶 <span>' + T('On foot') + '</span></button><button type="button" data-m="bike" aria-pressed="false">🚲 <span>' + T('By bike') + '</span></button></div>'
        + '<div class="kjt-ch__rstart"><button type="button" class="kjt-ch__rgps">📍 ' + T('From my location') + '</button><button type="button" class="kjt-ch__rpick">👆 ' + T('Pick the start on the map') + '</button></div>'
        + '<p class="kjt-ch__rmsg" role="status" aria-live="polite"></p><div class="kjt-ch__rsum" hidden><b></b><button type="button" class="kjt-ch__rfollow">▶ ' + T('Follow me') + '</button></div>'
        + '<p class="kjt-ch__rnext" hidden></p><ol class="kjt-ch__rsteps"></ol>'
        + '<p class="kjt-ch__rnote">' + T('Only the start and the church are sent to the OpenStreetMap routing service (FOSSGIS) to find the way; this website keeps nothing.') + ' · Routes © <a href="https://www.openstreetmap.org/copyright" target="_blank" rel="noopener">OpenStreetMap</a>, OSRM</p>';
      mapBox.appendChild(panel);
      panel.querySelector('.kjt-ch__rx').onclick = close;
      [].forEach.call(panel.querySelectorAll('.kjt-ch__rmodes button'), function (b) { b.onclick = function () { mode = b.getAttribute('data-m'); [].forEach.call(panel.querySelectorAll('.kjt-ch__rmodes button'), function (x) { x.setAttribute('aria-pressed', x === b ? 'true' : 'false'); }); if (start) find(); }; });
      panel.querySelector('.kjt-ch__rgps').onclick = gps;
      panel.querySelector('.kjt-ch__rpick').onclick = function () { picking = true; msg(T('Tap the map where you start.')); map.getCanvas().style.cursor = 'crosshair'; };
      panel.querySelector('.kjt-ch__rfollow').onclick = function () { follow ? unfollow() : startFollow(); };
      map.on('click', function (e) {
        if (!picking || !panel || panel.hidden) return; picking = false; map.getCanvas().style.cursor = '';
        start = [e.lngLat.lat, e.lngLat.lng]; find();
      });
    }
    function msg(t) { if (panel) panel.querySelector('.kjt-ch__rmsg').textContent = t || ''; }
    function open(c) {
      if (!mapReady) return;
      if (popup) { popup.remove(); popup = null; }
      dest = c; if (!panel) build(); panel.hidden = false;
      panel.querySelector('.kjt-ch__rto').textContent = T('Route to {0}').replace('{0}', c.name);
      clearRoute(); msg(T('Where do you start?'));
      marker('dest', [c.lon, c.lat], 'kjt-ch__mk--dest', '⛪');
      if (!full && fsc && fsc._fullscreenButton) { try { fsc._fullscreenButton.click(); } catch (e) {} }
      else if (!full) { var b = mapBox.querySelector('.maplibregl-ctrl-fullscreen'); if (b) b.click(); }
      setTimeout(function () { map.resize(); map.easeTo({ center: [c.lon, c.lat], zoom: Math.max(map.getZoom(), 13), duration: 600 }); }, 250);
    }
    function close() { unfollow(); clearRoute(); unmark('dest'); unmark('start'); unmark('me'); picking = false; map.getCanvas().style.cursor = ''; if (panel) panel.hidden = true; start = null; }
    function clearRoute() {
      data = null; steps = []; stepAt = 0;
      if (map.getSource('kjt-route')) map.getSource('kjt-route').setData({ type: 'FeatureCollection', features: [] });
      if (panel) { panel.querySelector('.kjt-ch__rsteps').innerHTML = ''; panel.querySelector('.kjt-ch__rsum').hidden = true; panel.querySelector('.kjt-ch__rnext').hidden = true; }
    }
    function gps() {
      if (!navigator.geolocation) return msg(T('Your location could not be found.'));
      msg(T('Finding where you are… (your location stays on your device)'));
      navigator.geolocation.getCurrentPosition(function (p) { start = [p.coords.latitude, p.coords.longitude]; find(); }, function () { msg(T('Your location could not be found.')); }, { enableHighAccuracy: true, timeout: 15000, maximumAge: 30000 });
    }
    function find(quiet) {
      if (!start || !dest) return;
      marker('start', [start[1], start[0]], 'kjt-ch__mk--start', '', true);
      var base = R[mode]; if (!base) return;
      if (!quiet) msg(T('Finding the way…'));
      var url = base + start[1].toFixed(6) + ',' + start[0].toFixed(6) + ';' + (+dest.lon).toFixed(6) + ',' + (+dest.lat).toFixed(6) + '?overview=full&geometries=geojson&steps=true';
      var get = function (u) { return fetch(u, { credentials: 'omit' }).then(function (r) { if (!r.ok) throw 0; return r.json(); }); };
      /* by car, a second routing service if the first does not answer */
      var ask = get(url).catch(function () { if (mode !== 'car' || !R.car2) throw 0; return get(url.replace(base, R.car2)); });
      return Promise.all([ask, lib()]).then(function (x) {
        var j = x[0], tx = x[1];
        if (!j || j.code !== 'Ok' || !j.routes || !j.routes.length) throw 0;
        data = j.routes[0]; draw(data, !quiet);
        var lang = ilang(); steps = [];
        (data.legs || []).forEach(function (leg) { (leg.steps || []).forEach(function (st) { var t = ''; try { t = tx ? tx.compile(lang, st, {}) : ''; } catch (e) {} if (!t) t = (st.maneuver.type === 'arrive' ? T('You have arrived') : (st.name || st.maneuver.type)); steps.push({ t: t, d: st.distance, ll: st.maneuver.location }); }); });
        list(); msg('');
      }).catch(function () { if (!quiet) { clearRoute(); msg(T('The way could not be found. Try another start, or another way of travelling.')); } });
    }
    function draw(rt, fit) {
      var fc = { type: 'FeatureCollection', features: [{ type: 'Feature', properties: {}, geometry: rt.geometry }] };
      if (!map.getSource('kjt-route')) {
        map.addSource('kjt-route', { type: 'geojson', data: fc });
        map.addLayer({ id: 'kjt-route-case', type: 'line', source: 'kjt-route', layout: { 'line-cap': 'round', 'line-join': 'round' }, paint: { 'line-color': '#ffffff', 'line-width': 9 } });
        map.addLayer({ id: 'kjt-route', type: 'line', source: 'kjt-route', layout: { 'line-cap': 'round', 'line-join': 'round' }, paint: { 'line-color': '#6a2c8a', 'line-width': 5 } });
      } else map.getSource('kjt-route').setData(fc);
      var sum = panel.querySelector('.kjt-ch__rsum'); sum.hidden = false; sum.querySelector('b').textContent = km(rt.distance) + ' · ' + dur(rt.duration);
      if (fit) { var co = rt.geometry.coordinates, b = new maplibregl.LngLatBounds(co[0], co[0]); co.forEach(function (p) { b.extend(p); }); var wide = mapBox.clientWidth > 700; map.fitBounds(b, { padding: wide ? { top: 60, bottom: 60, left: 380, right: 60 } : { top: 60, bottom: Math.round(mapBox.clientHeight * 0.5), left: 30, right: 30 }, maxZoom: 16, duration: 700 }); }
    }
    function list() {
      var ol = panel.querySelector('.kjt-ch__rsteps'); ol.innerHTML = '';
      steps.forEach(function (st, i) {
        var li = el('li', i === stepAt ? 'is-on' : ''); li.appendChild(el('span', 'kjt-ch__rst', st.t)); if (st.d > 0) li.appendChild(el('span', 'kjt-ch__rsd', km(st.d)));
        li.onclick = function () { map.easeTo({ center: st.ll, zoom: 17, duration: 500 }); }; ol.appendChild(li);
      });
      next();
    }
    function next() {
      var n = panel.querySelector('.kjt-ch__rnext'), st = steps[stepAt]; if (!follow || !st) { n.hidden = true; return; }
      n.hidden = false; n.textContent = '➜ ' + st.t;
      [].forEach.call(panel.querySelectorAll('.kjt-ch__rsteps li'), function (li, i) { li.classList.toggle('is-on', i === stepAt); if (i === stepAt) li.scrollIntoView({ block: 'nearest' }); });
    }
    function d2(a, b) { return dist([a[1], a[0]], [b[1], b[0]]) * 1000; } /* metres between two [lon, lat] */
    function startFollow() {
      if (!navigator.geolocation || !data) return;
      follow = true; panel.querySelector('.kjt-ch__rfollow').textContent = '■ ' + T('Stop following'); stepAt = Math.min(1, steps.length - 1); next();
      watch = navigator.geolocation.watchPosition(function (p) {
        var me = [p.coords.longitude, p.coords.latitude]; marker('me', me, 'kjt-ch__mk--me', '');
        map.easeTo({ center: me, zoom: Math.max(map.getZoom(), 16), duration: 600 });
        /* the next turn: passed when you are close to it */
        while (stepAt < steps.length - 1 && d2(me, steps[stepAt].ll) < 25) stepAt++;
        next();
        if (dest && d2(me, [dest.lon, dest.lat]) < 30) { msg(T('You have arrived')); }
        /* off the way: a new way (at most every 20 seconds) */
        var co = data.geometry.coordinates, near = 1e9; for (var i = 0; i < co.length; i += 1) { var dd = d2(me, co[i]); if (dd < near) near = dd; }
        if (near > 70 && Date.now() - lastRe > 20000) { lastRe = Date.now(); start = [me[1], me[0]]; Promise.resolve(find(true)).then(function () { stepAt = Math.min(1, steps.length - 1); next(); }); }
      }, function () { msg(T('Your location could not be found.')); unfollow(); }, { enableHighAccuracy: true, maximumAge: 2000, timeout: 20000 });
    }
    function unfollow() { follow = false; if (watch !== null) { navigator.geolocation.clearWatch(watch); watch = null; } if (panel) { panel.querySelector('.kjt-ch__rfollow').textContent = '▶ ' + T('Follow me'); next(); } unmark('me'); }
    return { open: open, close: close };
  })();

  /* ---------- suggest a church, or a correction ---------- */
  var sug = $('#kjt-ch-suggest'), sf = sug.querySelector('form'), fst = sf.querySelector('.kjt-ch__fstatus'), about = sf.querySelector('.kjt-ch__about'), opened = Date.now();
  function correct(c) {
    sf.reset(); sf.church.value = c.id; sf.name.value = c.name; sf.addr.value = c.addr || ''; sf.city.value = c.city || ''; sf.country.value = c.cc || ''; sf.web.value = c.web || ''; sf.jur.value = c.jur || ''; if (sf.cmail) sf.cmail.value = c.mail || c.contact || ''; if (sf.name_en) sf.name_en.value = c.en || '';
    about.hidden = false; about.textContent = T('Correction for:') + ' ' + c.name;
    sug.open = true; sug.scrollIntoView({ behavior: 'smooth', block: 'start' }); setTimeout(function () { sf.note.focus(); }, 400);
  }
  sug.addEventListener('toggle', function () { if (!sug.open) { sf.church.value = ''; about.hidden = true; } });
  sf.addEventListener('submit', function (e) {
    e.preventDefault();
    if (!sf.name.value.trim() && !sf.note.value.trim()) { fst.textContent = T('Please write the name of the church, or what should be corrected.'); return; }
    if (Date.now() - opened < 3000) return;
    var btn = sf.querySelector('button[type=submit]'); btn.disabled = true; fst.textContent = T('Sending…');
    var data = {}; [].forEach.call(sf.elements, function (x) { if (x.name) data[x.name] = x.value; });
    fetch(C.suggest, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data) }).then(function (r) { return r.json(); }).then(function (j) {
      fst.textContent = T((j && j.message) || (j && j.ok ? 'Thank you! We will check it and add it to the directory.' : 'It could not be sent. Please try again.'));
      if (j && j.ok) { sf.reset(); sf.church.value = ''; about.hidden = true; }
    }).catch(function () { fst.textContent = T('It could not be sent. Please check your connection and try again.'); }).then(function () { btn.disabled = false; });
  });
})();
