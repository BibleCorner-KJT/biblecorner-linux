# Copyright (C) 2026-2027 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""KJT Bible Corner on a Mac: the same app as on Linux. Only what a Mac does in another way is here:
 - updates: a new version is fetched, checked (SHA-256 and our signature) and opens the next time the app starts
 - where am I (only when asked), staying awake during a download, the shortcuts with ⌘
Nothing here is loaded on Linux."""
import base64, ctypes, hashlib, json, os, plistlib, shutil, subprocess, sys, tempfile, threading, time, urllib.request

import objc
from gi.repository import Gdk, Gio, GLib, GObject, Gtk

APP_ID = 'today.knowingjesus.KJT'
CHANNEL = 'https://raw.githubusercontent.com/BibleCorner-KJT/biblecorner-linux/mac-release/latest.json'
RELEASES = 'https://github.com/BibleCorner-KJT/biblecorner-linux/releases/download/'


# ------------------------------------------------------------------------------------------------ small things
_awake = None


def stay_awake(on):
    """no sleep in the middle of a download"""
    global _awake
    import Foundation as F
    pi = F.NSProcessInfo.processInfo()
    if on and _awake is None:
        _awake = pi.beginActivityWithOptions_reason_(F.NSActivityUserInitiated | F.NSActivityIdleSystemSleepDisabled, 'Downloading')
    elif not on and _awake is not None:
        pi.endActivity_(_awake); _awake = None


_loc = None


def locate(done, timeout=25):
    """Churches near me: the Mac asks you first"""
    global _loc
    state = {'over': False}

    def finish(v):
        if not state['over']:
            state['over'] = True
            try:
                _loc[0].stopUpdatingLocation()
            except Exception:
                pass
            done(v)
        return False
    try:
        import CoreLocation as CL
        if _loc is None:
            import AppKit

            class KJTLocation(AppKit.NSObject):
                def locationManager_didUpdateLocations_(self, m, places):
                    c = places[-1].coordinate(); self.cb((float(c.latitude), float(c.longitude)))

                def locationManager_didFailWithError_(self, m, e):
                    if e.code() == 1:   # not allowed
                        self.cb(None)
            m = CL.CLLocationManager.alloc().init(); d = KJTLocation.alloc().init(); m.setDelegate_(d); _loc = (m, d)
        _loc[1].cb = finish
        _loc[0].requestWhenInUseAuthorization(); _loc[0].startUpdatingLocation()
    except Exception:
        finish(None); return
    GLib.timeout_add_seconds(timeout, finish, None)


_room = None


def window_buttons():
    """the window's three buttons stand on the left on a Mac; in Arabic, Persian and Urdu the page's own buttons make room there"""
    global _room
    from .i18n import rtl
    d = Gdk.Display.get_default()
    if _room is None:
        _room = Gtk.CssProvider(); _room.load_from_string('.content-pane headerbar box.end { margin-left: 78px; }')
    (Gtk.StyleContext.add_provider_for_display(d, _room, 900) if rtl() else Gtk.StyleContext.remove_provider_for_display(d, _room))


def look(settings):
    """the Mac's own letter, in the size the app has on Linux"""
    settings.set_property('gtk-xft-dpi', 96 * 1024); settings.set_property('gtk-font-name', 'System Font 10.5')
    window_buttons()


def keys(text):
    """the shortcuts as they are on a Mac"""
    return text.replace('<Control>', '<Meta>').replace('<Ctrl>', '<Meta>').replace('Ctrl+', '⌘').replace('Ctrl', '⌘')


# ------------------------------------------------------------------------------------------------ updates
def bundle():
    """…/KJT Bible Corner.app, '' when the app runs from its files"""
    p = os.environ.get('KJT_BUNDLE', '')
    return p if p.endswith('.app') and os.path.isdir(p) else ''


def _stage():
    return os.path.join(GLib.get_user_cache_dir(), 'kjt-update')


def version_of(app):
    try:
        with open(os.path.join(app, 'Contents', 'Info.plist'), 'rb') as f:
            d = plistlib.load(f)
        return d['CFBundleShortVersionString'] if d.get('CFBundleIdentifier') == APP_ID else ''
    except Exception:
        return ''


# Ed25519, only the checking of a signature (RFC 8032); nothing secret is in the app
_p = 2 ** 255 - 19
_q = 2 ** 252 + 27742317777372353535851937790883648493
_d = -121665 * pow(121666, _p - 2, _p) % _p


def _add(P, Q):
    A, B = (P[1] - P[0]) * (Q[1] - Q[0]) % _p, (P[1] + P[0]) * (Q[1] + Q[0]) % _p
    C, D = 2 * P[3] * Q[3] * _d % _p, 2 * P[2] * Q[2] % _p
    E, F, G, H = B - A, D - C, D + C, B + A
    return E * F % _p, G * H % _p, F * G % _p, E * H % _p


def _mul(s, P):
    Q = (0, 1, 1, 0)
    while s:
        if s & 1:
            Q = _add(Q, P)
        P = _add(P, P); s >>= 1
    return Q


def _point(b):
    y = int.from_bytes(b, 'little'); sign = y >> 255; y &= (1 << 255) - 1
    if y >= _p:
        return None
    x2 = (y * y - 1) * pow(_d * y * y + 1, _p - 2, _p) % _p
    if x2 == 0:
        return None if sign else (0, y, 1, 0)
    x = pow(x2, (_p + 3) // 8, _p)
    if (x * x - x2) % _p:
        x = x * pow(2, (_p - 1) // 4, _p) % _p
    if (x * x - x2) % _p:
        return None
    if x & 1 != sign:
        x = _p - x
    return x, y, 1, x * y % _p


def signed(key, msg, sig):
    if len(key) != 32 or len(sig) != 64:
        return False
    A, R = _point(key), _point(sig[:32]); s = int.from_bytes(sig[32:], 'little')
    if A is None or R is None or s >= _q:
        return False
    h = int.from_bytes(hashlib.sha512(sig[:32] + key + msg).digest(), 'little') % _q
    gy = 4 * pow(5, _p - 2, _p) % _p
    a, b = _mul(s, _point(gy.to_bytes(32, 'little'))), _add(R, _mul(h, A))
    return (a[0] * b[2] - b[0] * a[2]) % _p == 0 and (a[1] * b[2] - b[1] * a[2]) % _p == 0


def public_key():
    try:
        with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mac-update.pub')) as f:
            return base64.b64decode(f.read().strip())
    except Exception:
        return b''


def message(version, size, sha):
    return ('KJT-MAC-1\n%s\n%d\n%s\n' % (version, size, sha)).encode()


def latest():
    with urllib.request.urlopen(urllib.request.Request(CHANNEL, headers={'Cache-Control': 'no-cache'}), timeout=20) as f:
        m = json.loads(f.read(16384))['mac']
    v, u, n, sha = str(m['version']), str(m['url']), int(m['size']), str(m['sha256']).lower()
    if not u.startswith(RELEASES) or not signed(public_key(), message(v, n, sha), base64.b64decode(m['sig'])):
        raise RuntimeError('the signature is not ours')
    return v, u, n, sha


def staged():
    """a new version, checked and ready to take this one's place"""
    a = os.path.join(_stage(), 'KJT Bible Corner.app')
    return a if os.path.exists(os.path.join(_stage(), 'ready')) and version_of(a) else ''


def installed_version():
    return version_of(staged()) or version_of(bundle())


def fetch_update():
    """'installed' (it opens the next time), 'none', or an error"""
    from .update import newer
    b = bundle()
    if not b:
        return 'none'
    v, url, size, sha = latest()
    if not newer(v, version_of(b)):
        return 'none'
    if staged() and version_of(staged()) == v:
        return 'installed'
    if b.startswith('/Volumes/') or '/AppTranslocation/' in b or not os.access(os.path.dirname(b), os.W_OK) or not os.access(b, os.W_OK):
        raise RuntimeError('drag the app to Applications first')
    d = _stage(); shutil.rmtree(d, ignore_errors=True); os.makedirs(d)
    dmg = os.path.join(d, 'new.dmg'); h = hashlib.sha256(); got = 0
    with urllib.request.urlopen(url, timeout=60) as r, open(dmg, 'wb') as f:
        while True:
            part = r.read(1 << 18)
            if not part:
                break
            got += len(part)
            if got > size:
                raise RuntimeError('wrong size')
            h.update(part); f.write(part)
    if got != size or h.hexdigest() != sha:
        raise RuntimeError('the file is not complete')
    mnt = tempfile.mkdtemp(prefix='kjt-')
    subprocess.run(['/usr/bin/hdiutil', 'attach', '-nobrowse', '-readonly', '-noautoopen', '-mountpoint', mnt, dmg], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    try:
        src = os.path.join(mnt, 'KJT Bible Corner.app')
        if version_of(src) != v:
            raise RuntimeError('wrong version')
        subprocess.run(['/usr/bin/ditto', src, os.path.join(d, 'KJT Bible Corner.app')], check=True)
    finally:
        subprocess.run(['/usr/bin/hdiutil', 'detach', '-force', mnt], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    os.remove(dmg)
    subprocess.run(['/usr/bin/codesign', '--verify', '--strict', os.path.join(d, 'KJT Bible Corner.app')], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    with open(os.path.join(d, 'ready'), 'w') as f:
        f.write(v)
    return 'installed'


reopen = False


def put_in_place():
    """when the app closes (or before its window opens): the new version takes the old one's place, whole or not at all"""
    new, b = staged(), bundle()
    if not new or not b:
        return False
    from .update import newer
    if not newer(version_of(new), version_of(b)):
        shutil.rmtree(_stage(), ignore_errors=True); return False
    near, old = b + '.new', b + '.old'
    try:
        for p in (near, old):
            shutil.rmtree(p, ignore_errors=True)
        subprocess.run(['/usr/bin/ditto', new, near], check=True)
        os.rename(b, old)
        try:
            os.rename(near, b)
        except OSError:
            os.rename(old, b); raise
        shutil.rmtree(old, ignore_errors=True); shutil.rmtree(_stage(), ignore_errors=True)
        return True
    except Exception as e:
        shutil.rmtree(near, ignore_errors=True)
        from .core import log_problem
        log_problem('update: ' + str(e)[:200])
        return False


def open_again():
    subprocess.Popen(['/bin/sh', '-c', 'sleep 1; exec /usr/bin/open "$0"', bundle()], start_new_session=True)


def restart_latest():
    global reopen
    reopen = True
