# Copyright (C) 2027 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""KJT Bible Corner on Windows: the same app as on Linux and the Mac. Only what Windows does in another way is here:
 - updates: a new version is fetched, checked (SHA-256 and our signature) and put in place when the app closes
 - where am I (only when asked), staying awake during a download
Nothing here is loaded on Linux or the Mac."""
import base64, ctypes, hashlib, json, os, shutil, subprocess, threading, urllib.request

from gi.repository import GLib

from .sign import signed

CHANNEL = 'https://raw.githubusercontent.com/BibleCorner-KJT/biblecorner-linux/win-release/latest.json'
RELEASES = 'https://github.com/BibleCorner-KJT/biblecorner-linux/releases/download/'
QUIET = 0x08000000   # no black window


def stay_awake(on):
    """no sleep in the middle of a download"""
    try:
        ctypes.windll.kernel32.SetThreadExecutionState(0x80000001 if on else 0x80000000)
    except Exception:
        pass


def locate(done, timeout=25):
    """Churches near me: Windows' own location service (Settings, Privacy, Location decides)"""
    PS = ("$ErrorActionPreference='Stop';Add-Type -AssemblyName System.Device;$w=New-Object System.Device.Location.GeoCoordinateWatcher;$w.Start();"
          "for($i=0;$i -lt %d -and $w.Status -ne 'Ready' -and $w.Permission -ne 'Denied';$i++){Start-Sleep -Milliseconds 250};Start-Sleep -Milliseconds 300;"
          "$l=$w.Position.Location;if(-not $l.IsUnknown){[string]::Format([Globalization.CultureInfo]::InvariantCulture,'{0} {1}',$l.Latitude,$l.Longitude)}" % (timeout * 4 - 8))

    def work():
        r = None
        try:
            exe = os.path.join(os.environ.get('SystemRoot', r'C:\Windows'), 'System32', 'WindowsPowerShell', 'v1.0', 'powershell.exe')
            o = subprocess.run([exe, '-NoProfile', '-NonInteractive', '-Command', PS], capture_output=True, text=True, timeout=timeout + 10, creationflags=QUIET).stdout.split()
            if len(o) == 2:
                r = (float(o[0]), float(o[1]))
        except Exception:
            pass
        GLib.idle_add(lambda: done(r) and False)
    threading.Thread(target=work, daemon=True).start()


def look(settings):
    """Windows' own letter, in the size the app has on Linux"""
    settings.set_property('gtk-xft-dpi', 96 * 1024); settings.set_property('gtk-font-name', 'Segoe UI 10.5')


# ------------------------------------------------------------------------------------------------ updates
def bundle():
    """the folder where the app was installed; '' when it runs from its files"""
    p = os.environ.get('KJT_BUNDLE', '')
    return p if p and os.path.isfile(os.path.join(p, 'unins000.exe')) and version_of(p) else ''


def version_of(app):
    try:
        with open(os.path.join(app, 'version.txt'), encoding='ascii') as f:
            return f.read(20).strip()
    except Exception:
        return ''


def _stage():
    return os.path.join(GLib.get_user_cache_dir(), 'kjt-update')


def public_key():
    try:
        with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'win-update.pub')) as f:
            return base64.b64decode(f.read().strip())
    except Exception:
        return b''


def message(version, size, sha):
    return ('KJT-WIN-1\n%s\n%d\n%s\n' % (version, size, sha)).encode()


def latest():
    with urllib.request.urlopen(urllib.request.Request(CHANNEL, headers={'Cache-Control': 'no-cache'}), timeout=20) as f:
        m = json.loads(f.read(16384))['windows']
    v, u, n, sha = str(m['version']), str(m['url']), int(m['size']), str(m['sha256']).lower()
    if not u.startswith(RELEASES) or not signed(public_key(), message(v, n, sha), base64.b64decode(m['sig'])):
        raise RuntimeError('the signature is not ours')
    return v, u, n, sha


def _sum(f):
    h = hashlib.sha256()
    with open(f, 'rb') as r:
        for part in iter(lambda: r.read(1 << 20), b''):
            h.update(part)
    return h.hexdigest()


def staged():
    """a new version, fetched and checked: {'version', 'sha', 'tries'}"""
    try:
        with open(os.path.join(_stage(), 'ready.json')) as f:
            d = json.load(f)
        return d if os.path.isfile(os.path.join(_stage(), 'setup.exe')) and d['tries'] < 2 else None
    except Exception:
        return None


def installed_version():
    s = staged()
    return s['version'] if s else version_of(bundle())


def fetch_update():
    """'installed' (it opens the next time), 'none', or an error"""
    from .update import newer
    b = bundle()
    if not b:
        return 'none'
    v, url, size, sha = latest()
    if not newer(v, version_of(b)):
        return 'none'
    s = staged()
    if s and s['version'] == v:
        return 'installed'
    d = _stage(); shutil.rmtree(d, ignore_errors=True); os.makedirs(d, exist_ok=True)
    f, got = os.path.join(d, 'new.part'), 0
    with urllib.request.urlopen(url, timeout=60) as r, open(f, 'wb') as o:
        while True:
            part = r.read(1 << 18)
            if not part:
                break
            got += len(part)
            if got > size:
                raise RuntimeError('wrong size')
            o.write(part)
    if got != size or _sum(f) != sha:
        raise RuntimeError('the file is not complete')
    os.replace(f, os.path.join(d, 'setup.exe'))
    with open(os.path.join(d, 'ready.json'), 'w') as o:
        json.dump({'version': v, 'sha': sha, 'tries': 0}, o)
    return 'installed'


reopen = False


def put_in_place():
    """when the app closes, or before its window opens: our installer puts the new version in place, without questions.
    True: it is at work, and opens the app itself when this was asked for"""
    global reopen
    s, b = staged(), bundle()
    from .update import newer
    if not s or not b or not _ran and os.environ.get('KJT_SECOND'):   # (the app is already open: this start only shows its window)
        return False
    if not newer(s['version'], version_of(b)):
        shutil.rmtree(_stage(), ignore_errors=True); return False
    exe = os.path.join(_stage(), 'setup.exe')
    try:
        if _sum(exe) != s['sha']:
            shutil.rmtree(_stage(), ignore_errors=True); return False
        s['tries'] += 1
        with open(os.path.join(_stage(), 'ready.json'), 'w') as o:
            json.dump(s, o)
        first = not _ran; open_it = reopen or first
        subprocess.Popen([exe, '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART', '/SP-', '/WAITPID=%d' % os.getpid()] + (['/REOPEN=1'] if open_it else []), close_fds=True, creationflags=0x00000208, cwd=os.path.dirname(exe), env=clean())
        reopen = False
        return True
    except Exception as e:
        from .core import log_problem
        log_problem('update: ' + str(e)[:200])
        return False


_ran = False


def started():
    """from here on the window is open: an update put in place later opens the app only when asked for"""
    global _ran
    _ran = True


def clean():
    """the installer and the next start of the app get Windows' own settings, not this one's"""
    e = dict(os.environ)
    for k in list(e):
        if k.startswith(('GST_', 'GTK_', 'GI_', 'GIO_', 'GDK_', 'GSK_', 'GSETTINGS', 'XDG_', 'PYTHON', 'KJT_', 'PANGO', 'FONTCONFIG', 'SSL_CERT')):
            del e[k]
    return e


def open_again():
    b = os.environ.get('KJT_BUNDLE', '')
    if b:
        subprocess.Popen([os.path.join(b, 'KJT Bible Corner.exe'), '--wait=%d' % os.getpid()], close_fds=True, creationflags=0x00000208, env=clean())


def restart_latest():
    global reopen
    reopen = True
