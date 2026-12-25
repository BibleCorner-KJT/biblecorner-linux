/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Site Core 7.14.0 - Find a Church: the import, done by the administrator's browser.
   7.14.0, a new way of reading:
   - QLever (University of Freiburg) keeps a copy of the whole of OpenStreetMap and answers a question about a
     whole country in seconds. It is asked first, one country (or US state) at a time.
   - A country too large for one question is split into its provinces (found on QLever too).
   - Only if QLever cannot be reached are the Overpass servers asked (slower, often busy), four of them in turn.
   - Every area is shown in a table while it happens (queued, reading, saving, done, not reached), with where
     it came from; the totals and a clock at the top; the Find a Church page is brought up to date after each
     area. Areas read this week are remembered in this browser and skipped. */
/* 7.18.3: QLever now writes a boundary's admin_level as a number (2), not as text ("2"): the question compared it
   with the text "2", found no country, and every country outside the USA, Canada and Mexico came back with
   nothing. It now compares the text of the value (STR), which works both ways. The areas read before this
   fix are no longer counted as "read this week" (they found nothing because of it). */
(function () {
  'use strict';
  var C = window.KJT_CH_IMP; if (!C) return;
  var QLEVER = ['https://qlever.cs.uni-freiburg.de/api/osm-planet', 'https://qlever.dev/api/osm-planet'];
  var OVERPASS = ['https://overpass-api.de/api/', 'https://overpass.private.coffee/api/', 'https://maps.mail.ru/osm/tools/overpass/api/', 'https://overpass.kumi.systems/api/'];
  var KEEP = ['name', 'name:en', 'official_name', 'operator', 'denomination', 'amenity', 'building', 'place_of_worship', 'religion',
    'addr:housenumber', 'addr:street', 'addr:city', 'addr:state', 'addr:postcode', 'addr:full', 'website', 'contact:website', 'url', 'phone', 'contact:phone', 'service_times',
    'email', 'contact:email', 'contact:facebook', 'facebook', 'int_name',
    'contact:vk', 'vk', 'contact:instagram', 'instagram', 'contact:youtube', 'contact:telegram']; /* 7.15.3: more contact pages */
  var NAMES_RE = 'orthodox|ortodox|أرثوذكس|ارثوذكس|ορθόδοξ|православ|правосл';
  var $ = function (id) { return document.getElementById(id); };
  var box = $('kc-prog'), bar = $('kc-bar'), now = $('kc-now'), log = $('kc-log'), rows = $('kc-rows'), banner = $('kc-banner'),
    retryBtn = $('kc-retry'), stopBtn = $('kc-stop'), again = $('kc-again');
  var busy = false, stop = false, failed = [], by = C.by || {}, qlDown = 0, ovTurn = 0, big = {};
  var tot = { done: 0, all: 0, found: 0, add: 0, upd: 0, fail: 0 }, t0 = 0, clock = 0;
  function say(t) { log.textContent += new Date().toLocaleTimeString() + '  ' + t + '\n'; log.scrollTop = log.scrollHeight; }
  function wait(ms) { return new Promise(function (r) { setTimeout(r, ms); }); }
  /* what was read when, and what it gave (this browser) */
  function done() { try { return JSON.parse(localStorage.getItem('kjt_ch_done2') || '{}'); } catch (e) { return {}; } }
  function mark(a, r) { try { var d = done(); d[a] = { t: Date.now(), f: r.f, a: r.a, u: r.u }; localStorage.setItem('kjt_ch_done2', JSON.stringify(d)); } catch (e) {} }
  function when(x) { return typeof x === 'number' ? x : x && x.t || 0; }

  /* ---------- the names of the areas ---------- */
  var SUB = {
    US: 'AL Alabama|AK Alaska|AZ Arizona|AR Arkansas|CA California|CO Colorado|CT Connecticut|DE Delaware|DC District of Columbia|FL Florida|GA Georgia|HI Hawaii|ID Idaho|IL Illinois|IN Indiana|IA Iowa|KS Kansas|KY Kentucky|LA Louisiana|ME Maine|MD Maryland|MA Massachusetts|MI Michigan|MN Minnesota|MS Mississippi|MO Missouri|MT Montana|NE Nebraska|NV Nevada|NH New Hampshire|NJ New Jersey|NM New Mexico|NY New York|NC North Carolina|ND North Dakota|OH Ohio|OK Oklahoma|OR Oregon|PA Pennsylvania|RI Rhode Island|SC South Carolina|SD South Dakota|TN Tennessee|TX Texas|UT Utah|VT Vermont|VA Virginia|WA Washington|WV West Virginia|WI Wisconsin|WY Wyoming',
    CA: 'AB Alberta|BC British Columbia|MB Manitoba|NB New Brunswick|NL Newfoundland and Labrador|NS Nova Scotia|NT Northwest Territories|NU Nunavut|ON Ontario|PE Prince Edward Island|QC Quebec|SK Saskatchewan|YT Yukon',
    MX: 'AGU Aguascalientes|BCN Baja California|BCS Baja California Sur|CAM Campeche|CHP Chiapas|CHH Chihuahua|CMX Mexico City|COA Coahuila|COL Colima|DUR Durango|GUA Guanajuato|GRO Guerrero|HID Hidalgo|JAL Jalisco|MEX State of Mexico|MIC Michoacán|MOR Morelos|NAY Nayarit|NLE Nuevo León|OAX Oaxaca|PUE Puebla|QUE Querétaro|ROO Quintana Roo|SLP San Luis Potosí|SIN Sinaloa|SON Sonora|TAB Tabasco|TAM Tamaulipas|TLA Tlaxcala|VER Veracruz|YUC Yucatán|ZAC Zacatecas'
  };
  var names = {}; Object.keys(SUB).forEach(function (c) { SUB[c].split('|').forEach(function (x) { var i = x.indexOf(' '); names[c + '-' + x.slice(0, i)] = x.slice(i + 1); }); });
  var region = null; try { region = new Intl.DisplayNames(['en'], { type: 'region' }); } catch (e) {}
  function label(a) { if (names[a]) return names[a] + (a.length > 2 ? ' (' + a.slice(0, 2) + ')' : ''); try { if (region && a.length === 2) return region.of(a) + ' (' + a + ')'; } catch (e) {} return a; }

  /* ---------- the screen ---------- */
  var row = {};
  function cell(tr, i, v) { tr.children[i].textContent = v; }
  function addRow(a, after) {
    var tr = document.createElement('tr'); tr.innerHTML = '<td></td><td></td><td></td><td class="num"></td><td class="num"></td><td class="num"></td><td class="num"></td>';
    cell(tr, 0, (after ? '↳ ' : '') + label(a)); cell(tr, 1, '⏳ Queued'); cell(tr, 6, by[a] != null ? String(by[a]) : '–');
    if (after) { tr.classList.add('kc-r--sub'); after.parentNode.insertBefore(tr, after.nextSibling); } else rows.appendChild(tr);
    row[a] = tr; return tr;
  }
  function status(a, text, kind) {
    var tr = row[a]; if (!tr) return;
    cell(tr, 1, (kind === 'ok' ? '✅ ' : kind === 'fail' ? '⚠️ ' : kind === 'skip' ? '⏭️ ' : '🔄 ') + text);
    var sub = tr.classList.contains('kc-r--sub');
    tr.className = (kind === 'ok' || kind === 'skip' ? 'kc-r--ok' : kind === 'fail' ? 'kc-r--fail' : 'kc-r--run') + (sub ? ' kc-r--sub' : '');
    if (!kind) now.textContent = '🔄 ' + label(a) + ': ' + text;
  }
  function from(a, t) { if (row[a]) cell(row[a], 2, t); }
  function nums(a, f, ad, up) { var tr = row[a]; if (!tr) return; cell(tr, 3, String(f)); cell(tr, 4, String(ad)); cell(tr, 5, String(up)); }
  function onPage(map) {
    if (map) by = map;
    Object.keys(row).forEach(function (a) { cell(row[a], 6, by[a] != null ? String(by[a]) : '0'); });
    var l = $('kc-cc-list'); if (!l || !map) return;
    var cc = Object.keys(by).filter(function (k) { return k.length === 2; }).sort(function (x, y) { return by[y] - by[x]; });
    l.innerHTML = ''; cc.forEach(function (c) { var s = document.createElement('span'); s.innerHTML = '<b></b> '; s.firstChild.textContent = c; s.appendChild(document.createTextNode(by[c])); l.appendChild(s); });
    if ($('kc-ncc')) $('kc-ncc').textContent = cc.length;
  }
  function sums() {
    $('kc-s-areas').textContent = tot.done + ' / ' + tot.all; $('kc-s-found').textContent = tot.found; $('kc-s-new').textContent = tot.add;
    $('kc-s-upd').textContent = tot.upd; $('kc-s-fail').textContent = tot.fail;
    bar.value = tot.all ? Math.round(tot.done / tot.all * 100) : 0;
  }
  function tick() { var s = Math.round((Date.now() - t0) / 1000); $('kc-s-time').textContent = Math.floor(s / 60) + ':' + ('0' + s % 60).slice(-2); }
  function setBanner(kind, html) { banner.className = 'kc-banner kc-banner--' + kind; banner.innerHTML = html; }
  function totalLine(total) { var el = $('kc-total'); if (el && total != null) el.textContent = total; }

  /* a fetch that gives up after ms */
  function get(url, opt, ms) {
    var ctl = window.AbortController ? new AbortController() : null, timer = ctl ? setTimeout(function () { ctl.abort(); }, ms) : 0;
    opt = opt || {}; if (ctl) opt.signal = ctl.signal;
    return fetch(url, opt).then(function (r) { clearTimeout(timer); return r; }, function (e) { clearTimeout(timer); throw e; });
  }

  /* ---------- QLever ---------- */
  var PFX = 'PREFIX k: <https://www.openstreetmap.org/wiki/Key:>\nPREFIX geo: <http://www.opengis.net/ont/geosparql#>\nPREFIX geof: <http://www.opengis.net/def/function/geosparql/>\nPREFIX ogc: <http://www.opengis.net/rdf#>\n';
  function within(area) {
    return area.indexOf('-') > 0 ? '?c k:ISO3166-2 "' + area + '" .\n' :
      '{ ?c k:ISO3166-1 "' + area + '" } UNION { ?c k:ISO3166-1:alpha2 "' + area + '" }\n?c k:admin_level ?lv0 .\nFILTER(STR(?lv0) = "2")\n';
  }
  function qlAsk(q, ms) {
    var host = QLEVER[qlDown % QLEVER.length];
    return get(host, { method: 'POST', headers: { 'Content-Type': 'application/x-www-form-urlencoded', 'Accept': 'application/sparql-results+json' }, body: 'query=' + encodeURIComponent(q) }, ms)
      .then(function (r) {
        if (r.ok) return r.json();
        return r.text().then(function (t) { var e = new Error('QLever: ' + (r.status === 429 ? 'too many requests' : 'HTTP ' + r.status) + ' ' + String(t).slice(0, 160)); e.answer = r.status; e.text = String(t); throw e; });
      });
  }
  /* 7.18.3: in three short questions instead of one long one (the long one now takes minutes and was stopped):
     1. the boundary of the area, 2. the Orthodox places inside it, 3. the details of those places, 300 at a time */
  function qlBounds(area) {
    /* a country: its boundary of level 2; a territory (Hong Kong, Macau, Puerto Rico, Guam, New Caledonia...) has
       its code on a boundary of level 3 or 4, and Palestine on a "disputed" one: taken when there is no level 2.
       Sea areas (maritime) are left out. */
    var q = area.indexOf('-') > 0
      ? PFX + 'SELECT DISTINCT ?c ?lv ?bd WHERE {\n?c k:ISO3166-2 "' + area + '" .\nOPTIONAL { ?c k:admin_level ?lv }\nOPTIONAL { ?c k:boundary ?bd }\nFILTER(STRSTARTS(STR(?c), "https://www.openstreetmap.org/relation/"))\n}'
      : PFX + 'SELECT DISTINCT ?c ?lv ?bd WHERE {\n{ ?c k:ISO3166-1 "' + area + '" } UNION { ?c k:ISO3166-1:alpha2 "' + area + '" }\nOPTIONAL { ?c k:admin_level ?lv }\nOPTIONAL { ?c k:boundary ?bd }\nFILTER(STRSTARTS(STR(?c), "https://www.openstreetmap.org/relation/"))\n}';
    return qlAsk(q, 90000).then(function (j) {
      var all = ((j && j.results && j.results.bindings) || []).map(function (b) { return { c: b.c && b.c.value, lv: b.lv ? String(b.lv.value) : '', bd: b.bd ? String(b.bd.value) : '' }; })
        .filter(function (x) { return x.c && x.bd !== 'maritime'; });
      var two = all.filter(function (x) { return x.lv === '2'; });
      var pick = area.indexOf('-') > 0 || !two.length ? all : two;
      return pick.map(function (x) { return x.c; }).filter(function (c, i, a) { return a.indexOf(c) === i; });
    });
  }
  function qlIds(bounds) {
    return qlAsk(PFX + 'SELECT DISTINCT ?p WHERE {\nVALUES ?c { ' + bounds.map(function (c) { return '<' + c + '>'; }).join(' ') + ' }\n?c ogc:sfContains ?p .\n' +
      '{ ?p k:amenity "place_of_worship" } UNION { ?p k:amenity "monastery" }\n' +
      '{ ?p k:denomination ?d . FILTER(REGEX(?d, "orthodox", "i")) } UNION { ?p k:name ?n0 . FILTER(REGEX(?n0, "' + NAMES_RE + '", "i")) }\n}', 150000).then(function (j) {
      return ((j && j.results && j.results.bindings) || []).map(function (b) { return b.p && b.p.value; }).filter(Boolean);
    });
  }
  function qlDetails(ids) {
    var vars = KEEP.map(function (k, i) { return '?t' + i; }).join(' ');
    var opts = KEEP.map(function (k, i) { return 'OPTIONAL { ?p k:' + k + ' ?t' + i + ' }'; }).join('\n');
    return qlAsk(PFX + 'SELECT ?p ?lat ?lon ' + vars + ' WHERE {\nVALUES ?p { ' + ids.map(function (p) { return '<' + p + '>'; }).join(' ') + ' }\n' +
      '?p geo:hasGeometry/geo:asWKT ?g .\nBIND(geof:centroid(?g) AS ?ct)\nBIND(geof:latitude(?ct) AS ?lat)\nBIND(geof:longitude(?ct) AS ?lon)\n' + opts + '\n}', 90000);
  }
  function qlRead(area) {
    return qlBounds(area).then(function (bounds) {
      if (!bounds.length) { say(area + ': QLever has no boundary for this area'); return []; }
      return qlIds(bounds).then(function (ids) {
        var seen = {}, out = [], i = 0;
        function part() {
          if (i >= ids.length) return Promise.resolve(out);
          var chunk = ids.slice(i, i + 300); i += 300;
          if (ids.length > 300) status(area, 'Reading the details: ' + Math.min(i, ids.length) + ' of ' + ids.length + '…');
          return qlDetails(chunk).then(function (j) {
            ((j && j.results && j.results.bindings) || []).forEach(function (b) {
              var iri = b.p && b.p.value || '', m = iri.match(/\/(node|way|relation)\/(\d+)$/); if (!m || seen[iri]) return; seen[iri] = 1;
              var lat = b.lat && parseFloat(b.lat.value), lon = b.lon && parseFloat(b.lon.value); if (!isFinite(lat) || !isFinite(lon)) return;
              var tags = {}; KEEP.forEach(function (k, n) { var v = b['t' + n]; if (v && v.value != null) tags[k] = String(v.value).slice(0, 300); });
              out.push({ type: m[1], id: +m[2], lat: lat, lon: lon, tags: tags });
            });
            return part();
          });
        }
        return part();
      });
    });
  }
  /* the provinces of a country, to read it in parts */
  function qlParts(cc) {
    var q = PFX + 'SELECT DISTINCT ?code ?name WHERE {\n?r k:ISO3166-2 ?code .\n?r k:admin_level ?lv .\nFILTER(STRSTARTS(?code, "' + cc + '-") && (STR(?lv) = "3" || STR(?lv) = "4"))\nOPTIONAL { ?r k:name:en ?name }\n} ORDER BY ?code';
    return qlAsk(q, 60000).then(function (j) {
      var list = [];
      ((j && j.results && j.results.bindings) || []).forEach(function (b) {
        var c = b.code && b.code.value; if (!/^[A-Z]{2}-[A-Z0-9]{1,3}$/.test(c || '') || list.indexOf(c) >= 0) return;
        list.push(c); if (b.name && b.name.value && !names[c]) names[c] = b.name.value;
      });
      return list;
    });
  }

  /* ---------- Overpass (when QLever cannot be reached) ---------- */
  function ovQuery(area) {
    var sel = area.indexOf('-') > 0 ? 'area["ISO3166-2"="' + area + '"]' : 'area["ISO3166-1"="' + area + '"]["admin_level"="2"]';
    return '[out:json][timeout:' + (big[area] ? 180 : 90) + '][maxsize:' + (big[area] ? 536870912 : 134217728) + '];' + sel + '->.a;(' +
      'nwr["amenity"="place_of_worship"]["denomination"~"orthodox",i](area.a);' +
      'nwr["amenity"="place_of_worship"]["name"~"' + NAMES_RE + '",i](area.a);' +
      'nwr["amenity"="monastery"]["denomination"~"orthodox",i](area.a);' +
      'nwr["amenity"="monastery"]["name"~"' + NAMES_RE + '",i](area.a););out center tags;';
  }
  function ovRead(area) {
    var tries = 0;
    function attempt() {
      if (stop) return Promise.reject(new Error('stopped'));
      var base = OVERPASS[ovTurn % OVERPASS.length], host = base.replace(/^https:\/\/|\/api\/$/g, '').replace(/\/.*$/, '');
      from(area, 'Overpass (' + host + ')');
      status(area, 'Reading from ' + host + (tries ? ' (try ' + (tries + 1) + ' of 6)' : '') + '…');
      return get(base + 'interpreter', { method: 'POST', body: 'data=' + encodeURIComponent(ovQuery(area)), headers: { 'Content-Type': 'application/x-www-form-urlencoded' } }, big[area] ? 210000 : 120000)
        .then(function (r) {
          if (r.status === 429) throw new Error(host + ' says: too many requests');
          if (r.status >= 500) throw new Error(host + ' is busy (' + r.status + ')');
          if (!r.ok) throw new Error(host + ': HTTP ' + r.status);
          return r.json();
        })
        .then(function (j) {
          if (!j || !j.elements) throw new Error(host + ' sent an empty answer');
          if (j.remark && /runtime error|timed out|out of memory|memory/i.test(j.remark)) { if (!big[area]) { big[area] = 1; throw new Error(area + ' is large: asking again with more room'); } throw new Error(host + ' ran out of time'); }
          return j.elements.map(function (e) { return { type: e.type, id: e.id, lat: e.lat != null ? e.lat : e.center && e.center.lat, lon: e.lon != null ? e.lon : e.center && e.center.lon, tags: e.tags || {} }; });
        })
        .catch(function (e) {
          tries++; ovTurn++;
          var msg = e && e.name === 'AbortError' ? host + ' did not answer in time' : (e && e.name === 'TypeError' ? host + ' turned the request away (busy)' : (e && e.message) || 'no answer');
          if (stop) throw e;
          if (tries >= 6) throw new Error(msg);
          var pause = Math.min(10000 * tries, 45000);
          say(area + ': ' + msg + ' – next server in ' + Math.round(pause / 1000) + ' s');
          status(area, msg + '. Trying the next server in ' + Math.round(pause / 1000) + ' s (try ' + (tries + 1) + ' of 6)');
          return wait(pause).then(attempt);
        });
    }
    return attempt();
  }

  /* ---------- one area: QLever first, then (if it cannot be reached) Overpass ---------- */
  var SPLIT = {};
  function read(area) {
    if (stop) return Promise.reject(new Error('stopped'));
    if (qlDown >= 2 * QLEVER.length) return ovRead(area);
    var host = QLEVER[qlDown % QLEVER.length].replace(/^https:\/\/|\/api\/.*$/g, '');
    from(area, 'QLever'); status(area, 'Asking QLever (' + host + ')…');
    var t = Date.now();
    return qlRead(area).then(function (els) { say(area + ': QLever answered in ' + ((Date.now() - t) / 1000).toFixed(1) + ' s, ' + els.length + ' places'); return els; }, function (e) {
      if (stop) throw e;
      var text = (e && (e.text || e.message)) || '';
      /* too big for one question: read it province by province */
      if (area.length === 2 && e && (e.name === 'AbortError' && !SPLIT[area] || e.answer && /time|memory|cancel|too large|limit/i.test(text))) { SPLIT[area] = 1; say(area + ': too large for one question (' + text.slice(0, 120) + ')'); return 'split'; }
      if (e && e.answer && e.answer < 500 && e.answer !== 429) { say(area + ': QLever did not understand the question: ' + text.slice(0, 200)); }
      qlDown++;
      say(area + ': ' + (e && e.name === 'AbortError' ? 'QLever did not answer in time' : e && e.name === 'TypeError' ? 'QLever could not be reached' : (e && e.message) || 'QLever failed') + (qlDown >= 2 * QLEVER.length ? ' – using Overpass from now on' : ' – trying again'));
      if (qlDown >= 2 * QLEVER.length) return ovRead(area);
      return wait(3000).then(function () { return read(area); });
    });
  }

  /* the places of an area to the website, 300 at a time */
  function send(area, els) {
    var seen = {}, list = [];
    els.forEach(function (e) {
      var lat = e.lat, lon = e.lon, t = e.tags || {};
      if (lat == null || lon == null || !isFinite(lat) || !isFinite(lon)) return;
      var key = (t.name || '') + '|' + (+lat).toFixed(3) + '|' + (+lon).toFixed(3);
      if (t.name && seen[key]) return; seen[key] = 1;
      var tags = {}; KEEP.forEach(function (k) { if (t[k] != null) tags[k] = String(t[k]).slice(0, 300); });
      list.push([e.type, e.id, +(+lat).toFixed(6), +(+lon).toFixed(6), tags]);
    });
    var res = { added: 0, updated: 0 }, i = 0, N = 300;
    function part() {
      if (i >= list.length) return Promise.resolve(res);
      if (list.length > N) status(area, 'Saving ' + Math.min(i + N, list.length) + ' of ' + list.length + '…');
      var chunk = list.slice(i, i + N), tries = 0;
      function post() {
        var b = new URLSearchParams({ action: 'kjt_ch_import', nonce: C.nonce, area: area, els: JSON.stringify(chunk) });
        return get(C.ajax, { method: 'POST', credentials: 'same-origin', body: b }, 90000).then(function (r) { if (!r.ok) throw new Error('website busy (' + r.status + ')'); return r.json(); })
          .then(function (j) { if (!j || !j.success) throw new Error((j && j.data && j.data.message) || 'not saved'); res.added += j.data.added; res.updated += j.data.updated; i += N; return part(); })
          .catch(function (e) { tries++; if (tries >= 5) throw e; status(area, 'Your website is busy, saving again in ' + (10 * tries) + ' s…'); return wait(10000 * tries).then(post); });
      }
      return post();
    }
    return part();
  }
  function rebuild() {
    var b = new URLSearchParams({ action: 'kjt_ch_import', nonce: C.nonce, area: 'REBUILD' });
    return get(C.ajax, { method: 'POST', credentials: 'same-origin', body: b }, 120000).then(function (r) { return r.json(); })
      .then(function (j) { if (j && j.success) { onPage(j.data.by); totalLine(j.data.total); return j.data.total; } return null; }).catch(function () { return null; });
  }

  /* 7.18.5: an area read completely (not a part that failed): the website can then list the churches of that area
     that are no longer on OpenStreetMap */
  function complete(a, since) {
    var b = new URLSearchParams({ action: 'kjt_ch_import', nonce: C.nonce, area: 'DONE', code: a, secs: String(Math.round((Date.now() - since) / 1000)) });
    return get(C.ajax, { method: 'POST', credentials: 'same-origin', body: b }, 30000).then(function (r) { return r.json(); }).then(function (j) { if (j && j.success && $('kc-gone')) $('kc-gone').textContent = j.data.gone; }).catch(function () {});
  }
  /* ---------- the run ---------- */
  function run(list) {
    if (busy) return; busy = true; stop = false; failed = []; qlDown = 0;
    box.hidden = false; retryBtn.hidden = true; stopBtn.hidden = false; rows.innerHTML = ''; row = {}; log.textContent = '';
    tot = { done: 0, all: list.length, found: 0, add: 0, upd: 0, fail: 0 }; t0 = Date.now(); clearInterval(clock); clock = setInterval(tick, 1000); tick();
    setBanner('run', '🔄 <b>Importing…</b> Keep this page open until it says Finished. Every area is shown below as it is read.');
    var d = done(), week = 7 * 864e5, todo = [];
    list.forEach(function (a) {
      addRow(a);
      var w = d[a];
      if (!again.checked && w && Date.now() - when(w) < week) {
        status(a, 'Already read on ' + new Date(when(w)).toLocaleDateString(), 'skip');
        if (typeof w === 'object' && w.f != null) nums(a, w.f, w.a, w.u);
        tot.done++;
      } else todo.push(a);
    });
    sums();
    if (todo.length < list.length) say((list.length - todo.length) + ' already read this week, skipped.');
    var n = 0;
    function one(a) {
      var since = Date.now();
      return read(a).then(function (els) {
        if (els === 'split') return splitUp(a, since);
        status(a, els.length ? 'Saving ' + els.length + ' places…' : 'Nothing found, noting it…');
        return send(a, els).then(function (t) {
          tot.found += els.length; tot.add += t.added; tot.upd += t.updated; nums(a, els.length, t.added, t.updated);
          mark(a, { f: els.length, a: t.added, u: t.updated });
          status(a, els.length ? 'Done' : 'Done: no Orthodox church mapped here yet', 'ok');
          say(a + ': ' + t.added + ' new, ' + t.updated + ' updated (' + els.length + ' found)');
          return complete(a, since).then(rebuild);
        });
      }).catch(function (e) {
        if (stop) { status(a, 'Stopped', 'skip'); return; }
        failed.push(a); tot.fail++; status(a, 'Not reached: ' + ((e && e.message) || 'no answer'), 'fail');
        say(a + ': not reached (' + ((e && e.message) || 'no answer') + ')');
      });
    }
    /* a large country: its provinces one after the other, shown under it */
    function splitUp(a, since) {
      status(a, 'Too large for one question: finding its provinces…');
      return qlParts(a).then(function (parts) {
        if (!parts.length) { status(a, 'No provinces found: asking Overpass for the whole country…'); return ovRead(a).then(function (els) { return send(a, els).then(function (t) { tot.found += els.length; tot.add += t.added; tot.upd += t.updated; nums(a, els.length, t.added, t.updated); mark(a, { f: els.length, a: t.added, u: t.updated }); status(a, 'Done', 'ok'); return complete(a, since).then(rebuild); }); }); }
        say(a + ': read in ' + parts.length + ' parts');
        tot.all += parts.length; sums();
        var last = row[a], f = 0, ad = 0, up = 0, bad = 0, i = 0;
        parts.forEach(function (p) { last = addRow(p, last); });
        function next() {
          if (stop || i >= parts.length) return;
          var p = parts[i++];
          return read(p).then(function (els) {
            if (els === 'split') els = [];
            status(p, 'Saving ' + els.length + ' places…');
            return send(p, els).then(function (t) {
              f += els.length; ad += t.added; up += t.updated; tot.found += els.length; tot.add += t.added; tot.upd += t.updated;
              nums(p, els.length, t.added, t.updated); nums(a, f, ad, up); status(p, 'Done', 'ok'); mark(p, { f: els.length, a: t.added, u: t.updated });
              status(a, 'Read in parts: ' + i + ' of ' + parts.length + ' done');
              return rebuild();
            });
          }).catch(function (e) { if (stop) return; bad++; failed.push(p); tot.fail++; status(p, 'Not reached: ' + ((e && e.message) || 'no answer'), 'fail'); })
            .then(function () { tot.done++; sums(); return wait(400).then(next); });
        }
        return next().then(function () {
          if (stop) return;
          if (!bad) { mark(a, { f: f, a: ad, u: up }); complete(a, since); }
          status(a, bad ? 'Done, but ' + bad + ' part' + (bad > 1 ? 's' : '') + ' not reached' : 'Done (in ' + parts.length + ' parts)', bad ? 'fail' : 'ok');
        });
      });
    }
    function next() {
      if (stop || n >= todo.length) return finish();
      var a = todo[n]; cur(a);
      return one(a).then(function () { tot.done++; sums(); n++; return wait(qlDown >= 2 * QLEVER.length ? 2500 : 400).then(next); });
    }
    function cur(a) { if (row[a]) row[a].scrollIntoView({ block: 'nearest' }); }
    function finish() {
      now.textContent = 'Updating the Find a Church page…';
      return rebuild().then(function (total) {
        busy = false; stopBtn.hidden = true; clearInterval(clock); tick(); sums(); now.textContent = '';
        var page = ' <a href="' + C.page + '" target="_blank" rel="noopener">See the page</a>';
        var on = total != null ? ' <b>' + total + '</b> churches and monasteries are on the Find a Church page.' : '';
        if (stop) setBanner('stop', '⏹️ <b>Stopped.</b> ' + tot.add + ' new, ' + tot.upd + ' updated so far.' + on + ' Press the same button later to go on: what was already read is skipped.' + page);
        else if (failed.length) { setBanner('warn', '⚠️ <b>Finished, but ' + failed.length + ' area' + (failed.length > 1 ? 's were' : ' was') + ' not reached.</b> ' + tot.add + ' new, ' + tot.upd + ' updated.' + on + ' Press "Try again the ones not reached", now or later.' + page); retryBtn.hidden = false; }
        else if (!todo.length) setBanner('ok', '✅ <b>Nothing new to read:</b> ' + (tot.all > 1 ? 'all ' + tot.all + ' areas were' : 'this area was') + ' read this week (shown below with what was found). Tick "Read again" to read again.' + on + page);
        else setBanner('ok', '✅ <b>Finished.</b> ' + tot.found + ' found, ' + tot.add + ' new, ' + tot.upd + ' updated.' + on + page);
      });
    }
    next();
  }
  document.querySelectorAll('[data-area]').forEach(function (b) {
    b.addEventListener('click', function () {
      var k = b.getAttribute('data-area');
      if (k === 'CC') {
        var c = ($('kc-cc').value || '').trim().toUpperCase(); if (!/^[A-Z]{2}$/.test(c)) { $('kc-cc').focus(); return; }
        run(C.sets[c] && /^(US|CA|MX)$/.test(c) ? C.sets[c] : [c]);
      } else if (C.sets[k]) run(C.sets[k]);
    });
  });
  retryBtn.addEventListener('click', function () { var f = failed.slice(); again.checked = true; run(f); again.checked = false; });
  stopBtn.addEventListener('click', function () { stop = true; now.textContent = '⏹️ Stopping after this area…'; });
  window.addEventListener('beforeunload', function (e) { if (busy) { e.preventDefault(); e.returnValue = ''; } });
})();
