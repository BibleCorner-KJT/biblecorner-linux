/* KJT Local Bible - stay on the same verse when you sign in or out (4.9.11)
   Signing in (email link, 6-digit code or Study Key), creating a Study Key or
   signing out reloads the page. The reader used to open again at Genesis 1.
   Now the book, chapter and verse you were reading (or the verses you had chosen
   with "from verse / to verse") are remembered on this device just before, and the
   reader opens there again afterwards. Nothing is sent anywhere. */
(function () {
  'use strict';
  var KEY = 'kjtb_place', FLAG = 'kjtb_place_back', LIFE = 30 * 60 * 1000;
  function get(k) { try { return JSON.parse(localStorage.getItem(k) || 'null'); } catch (e) { return null; } }
  function put(k, v) { try { if (v == null) localStorage.removeItem(k); else localStorage.setItem(k, JSON.stringify(v)); } catch (e) {} }
  function routeOf(p) {
    if (!p || !p.tr || !p.b || !p.c) return '';
    var v = p.v ? String(p.v) + (p.v2 && +p.v2 > +p.v ? '-' + p.v2 : '') : '';
    return '#/read/' + encodeURIComponent(p.tr) + '/' + encodeURIComponent(p.b) + '/' + (+p.c) + (v ? '/' + v : '');
  }

  /* ---------- on arrival: go back to the place, before the reader starts ---------- */
  (function back() {
    var q = location.search, flag = get(FLAG), place = get(KEY), now = Date.now();
    var st = (/[?&]kjtb_(?:email|key)_status=([a-z_]+)/.exec(q) || [])[1] || '';
    /* still signing in (the code form, a wrong code, a new Study Key to write down): stay at the
       account box, and come back to the verse once signed in */
    if (st && st !== 'signed_in') { if (flag && st !== 'created') put(FLAG, now); else put(FLAG, null); return; }
    var signing = st === 'signed_in' || /[?&]loggedout=/.test(q);
    var asked = flag && now - flag < LIFE;
    if (!(signing || asked)) return;
    put(FLAG, null);
    if (/^#\/(p|read)\//.test(location.hash)) return; /* a link to a verse wins */
    if (!place || now - (place.t || 0) > LIFE * 4) return;
    var r = routeOf(place); if (!r) return;
    try { history.replaceState(history.state, '', location.pathname + location.search + r); } catch (e) {}
    window.KJTB_PLACE_BACK = place;
  })();

  /* ---------- while reading: remember the place ---------- */
  function start() {
    var reader = document.getElementById('kjtb-reader'); if (!reader) return;
    function $(id) { return document.getElementById(id); }
    function topVerse() {
      var ps = reader.querySelectorAll('p[data-v],p[data-verse]');
      for (var i = 0; i < ps.length; i++) { var r = ps[i].getBoundingClientRect(); if (r.height && r.bottom > 90) return ps[i].getAttribute('data-v') || ps[i].getAttribute('data-verse'); }
      return '';
    }
    function save() {
      var tr = $('kjtb-translation'), b = $('kjtb-book'), c = $('kjtb-chapter'), v = $('kjtb-verse'), v2 = $('kjtb-verse-to');
      if (!tr || !b || !c || !b.value || !c.value) return;
      var picked = v && +v.value > 0 ? +v.value : 0, to = v2 && +v2.value > picked ? +v2.value : 0;
      var rr = reader.getBoundingClientRect(), seen = rr.top < innerHeight && rr.bottom > 0;
      put(KEY, { tr: tr.value, b: b.value, c: +c.value, v: picked || (seen ? +topVerse() || 0 : 0), v2: picked ? to : 0, t: Date.now() });
    }
    if (window.KJTB_PLACE_BACK) {
      var T = function (s) { try { return (window.KJTB_T && window.KJTB_T(s)) || s; } catch (e) { return s; } };
      var st = (/[?&]kjtb_email_status=([a-z_]+)/.exec(location.search) || [])[1] || (/[?&]kjtb_key_status=([a-z_]+)/.exec(location.search) || [])[1] || '';
      var msg = st === 'signed_in' ? '✅ ' + T('Signed in. You are back where you were reading.') : /loggedout/.test(location.search) ? T('Signed out. You are back where you were reading.') : '';
      if (msg) {
        var n = document.createElement('div'); n.className = 'kjtb-place-toast'; n.setAttribute('role', 'status'); n.textContent = msg;
        n.style.cssText = 'position:fixed;left:50%;bottom:1.2rem;transform:translateX(-50%);z-index:99999;max-width:calc(100vw - 2rem);padding:.75rem 1.1rem;border-radius:999px;background:#3e093f;color:#fff;font:700 .95rem/1.3 system-ui,sans-serif;box-shadow:0 12px 30px rgba(0,0,0,.3);transition:opacity .6s';
        document.body.appendChild(n); setTimeout(function () { n.style.opacity = '0'; setTimeout(function () { n.remove(); }, 700); }, 5000);
      }
    }
    var tm = 0; function later() { clearTimeout(tm); tm = setTimeout(save, 400); }
    document.addEventListener('change', function (e) { if (e.target && /^kjtb-(translation|book|chapter|verse|verse-to|language)$/.test(e.target.id)) later(); }, true);
    new MutationObserver(later).observe(reader, { childList: true });
    addEventListener('scroll', later, { passive: true });
    /* about to sign in, sign up or sign out: come back here afterwards */
    function leaving() { clearTimeout(tm); save(); put(FLAG, Date.now()); }
    document.addEventListener('submit', function (e) { var f = e.target; if (f && f.closest && f.closest('.kjtb') && /admin-post\.php|wp-login\.php/.test(f.getAttribute('action') || '')) leaving(); }, true);
    document.addEventListener('click', function (e) { var a = e.target.closest && e.target.closest('a[href*="action=logout"],a[href*="kjtb_signout"],[data-kjtb-signin]'); if (a) leaving(); }, true);
    addEventListener('pagehide', function () { clearTimeout(tm); save(); });
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', start); else start();
})();
