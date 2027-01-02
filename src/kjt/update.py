# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""4.34 · The app updates itself from inside, as KJT Finance does.

The app installed from its channel (https://biblecorner-kjt.github.io/biblecorner-linux/, what build.sh and the
.flatpak files set up) asks Flatpak's own update portal for the new version: a short while after it opens, and then
every few hours while it stays open. When there is one, it is installed quietly (no password, no extra permission:
only this app, only from its own signed channel), and a bar says "KJT Bible Corner X is installed" with a Restart button.
Your Bibles, notes, bookmarks and reading stay: they belong to the app, not to the version.
A copy built from the files (build.sh --local) or not in Flatpak cannot update itself: it is left alone.
"""
import os, sys, threading
from gi.repository import Gio, GLib

from .core import SET
from .i18n import _

PORTAL, BASE = 'org.freedesktop.portal.Flatpak', '/org/freedesktop/portal/Flatpak'
IN_FLATPAK = os.path.exists('/.flatpak-info')
MAC = sys.platform == 'darwin'   # on a Mac the app fetches its new version itself (mac.py)
WIN = sys.platform == 'win32'; OWN = MAC or WIN   # and on Windows too (win.py)
if MAC:
    from . import mac as own
elif WIN:
    from . import win as own
if OWN:
    IN_FLATPAK = bool(own.bundle())
EVERY = 6 * 3600   # while the app stays open: once every six hours


def auto():
    return SET.get('auto_update', True)


def portal_update(progress=None):
    """installs the new version through Flatpak's update portal; -> 'installed', 'none' (already the newest) or 'failed'"""
    if OWN:
        return own.fetch_update()
    bus = Gio.bus_get_sync(Gio.BusType.SESSION, None)
    portal = Gio.DBusProxy.new_sync(bus, Gio.DBusProxyFlags.NONE, None, PORTAL, BASE, PORTAL, None)
    path = portal.call_sync('CreateUpdateMonitor', GLib.Variant('(a{sv})', ({},)), Gio.DBusCallFlags.NONE, 20000, None).unpack()[0]
    done, result = threading.Event(), {'how': 'failed'}

    def on_progress(conn, sender, obj, iface, signal, params):
        info = params.unpack()[0]
        st = info.get('status', 0)
        if progress and st == 0:
            try:
                progress(info.get('progress', 0))
            except Exception:
                pass
        if st in (1, 2, 3):   # 1 nothing to do, 2 done, 3 failed
            result['why'] = str(info.get('error_message', '') or info.get('error', '') or '')
            result['how'] = {1: 'none', 2: 'installed', 3: 'failed'}[st]
            done.set()
    sub = bus.signal_subscribe(PORTAL, PORTAL + '.UpdateMonitor', 'Progress', path, None, Gio.DBusSignalFlags.NONE, on_progress)
    try:
        bus.call_sync(PORTAL, path, PORTAL + '.UpdateMonitor', 'Update', GLib.Variant('(sa{sv})', ('', {})), None, Gio.DBusCallFlags.NONE, 20000, None)
        done.wait(1800)
    finally:
        bus.signal_unsubscribe(sub)
        try:
            bus.call_sync(PORTAL, path, PORTAL + '.UpdateMonitor', 'Close', None, None, Gio.DBusCallFlags.NONE, 5000, None)
        except Exception:
            pass
    if result['how'] == 'failed':
        raise RuntimeError(result.get('why') or 'no answer')
    return result['how']


def restart_latest():
    """opens the newest installed version (the portal's own restart), then this one closes"""
    if OWN:
        return own.restart_latest()
    bus = Gio.bus_get_sync(Gio.BusType.SESSION, None)
    bus.call_sync(PORTAL, BASE, PORTAL, 'Spawn',
                  GLib.Variant('(ayaaya{uh}a{ss}ua{sv})', (b'/\x00', [b'kjt\x00'], {}, {'KJT_WAIT_START': '2'}, 2, {})),   # 2: the latest version
                  None, Gio.DBusCallFlags.NONE, 10000, None)


META = '/app/share/metainfo/today.knowingjesus.KJT.metainfo.xml'


def installed_version(timeout=20):
    """4.66: the version now installed on the computer, which can be newer than the one that is running (GNOME Software or
    the terminal updated it while the app was open or hidden). The app may not look at Flatpak's own folders, so the
    portal opens the newest copy for a moment, only to read its version. '' when it cannot be known.
    Not to be called from the window's own thread: it waits for the answer."""
    if OWN:
        return own.installed_version()
    import re, select
    r, w = os.pipe()
    try:
        bus = Gio.bus_get_sync(Gio.BusType.SESSION, None)
        fds = Gio.UnixFDList.new(); n = fds.append(w)
        os.close(w); w = -1
        bus.call_with_unix_fd_list_sync(PORTAL, BASE, PORTAL, 'Spawn',
                                        GLib.Variant('(ayaaya{uh}a{ss}ua{sv})', (b'/\x00', [b'cat\x00', META.encode() + b'\x00'], {1: n}, {}, 2, {})),   # 2: the latest version
                                        None, Gio.DBusCallFlags.NONE, 10000, fds, None)
        del fds
        out = b''
        while select.select([r], [], [], timeout)[0]:
            part = os.read(r, 65536)
            out += part
            m = re.search(rb'<release version="([\d.]+)"', out)
            if m:
                return m.group(1).decode()
            if not part:
                break
    except Exception:
        pass
    finally:
        os.close(r)
        if w >= 0:
            os.close(w)
    return ''


def channel_version():
    """the newest version on the app's own channel (a small public file); '' without the internet"""
    if OWN:
        try:
            return own.latest()[0]
        except Exception:
            return ''
    import json, urllib.request
    for name in ('kjt-bible-corner', 'biblecorner-linux'):   # 4.85: the project's new name first, then the old one
        try:
            with urllib.request.urlopen('https://biblecorner-kjt.github.io/' + name + '/linux.json', timeout=20) as f:
                v = str(json.loads(f.read(4096)).get('version', ''))
            if v:
                return v
        except Exception:
            pass
    return ''


def newer(a, b):
    try:
        return [int(x) for x in a.split('.')] > [int(x) for x in b.split('.')]
    except ValueError:
        return False


class Updater:
    """one per app: looks, installs, and shows the Restart bar in the window"""

    def __init__(self, app):
        self.app = app
        self.busy = False
        self.ready = False
        self.waiting = ''
        self.version = ''   # the new version, once installed
        self.how = ''       # what the last look found: 'installed', 'none' or 'failed'
        self.why = ''       # why it failed, in Flatpak's words
        if IN_FLATPAK:
            GLib.timeout_add_seconds(25, self.tick)
            GLib.timeout_add_seconds(EVERY, self.tick_again)

    def tick_again(self):
        self.tick()
        return True

    def tick(self):
        if auto() and not self.ready:
            self.look(quiet=True)
        return False

    def look(self, quiet=False):
        """quiet: nothing is said unless a new version was installed (Settings' "Look for an update" says what it found)"""
        if not IN_FLATPAK:
            if not quiet:
                self.say(_('This copy of the app cannot update itself. Install it from its channel (bash build.sh) to receive updates.'))
            return
        if self.ready:
            if not quiet:
                v = self.version
                self.say((_('KJT Bible Corner %s is installed: it opens the next time you start the app') % v) if v else _('A new version of KJT Bible Corner is installed'))
            return
        if self.busy:
            return
        self.busy = True
        if not quiet:
            self.say(_('Looking for an update…'))
        GLib.idle_add(lambda: self.refresh_settings() or False)

        def work():
            from .main import VERSION
            why, v = '', installed_version()
            if newer(v, VERSION):   # 4.66: already installed (by GNOME Software, say), only not opened yet
                how = 'installed'
            else:
                try:
                    how = portal_update()
                except Exception as e:
                    how, why = 'failed', str(getattr(e, 'message', '') or e).rsplit('Error.', 1)[-1].split(': ', 1)[-1]
                if how == 'installed':
                    v = installed_version()
                elif how == 'failed':
                    v = channel_version(); v = v if newer(v, VERSION) else ''
            GLib.idle_add(self.done, how, quiet, v, why)
        threading.Thread(target=work, daemon=True).start()

    def done(self, how, quiet, version='', why=''):
        self.busy = False
        self.how, self.why = how, why
        self.waiting = version if how == 'failed' else ''   # there is a newer one, but the app may not install it itself
        if how == 'installed':
            self.version = version
        if how == 'installed':
            self.ready = True
            # 4.40: as KJT Finance: nothing interrupts the reading; the new version opens the next time the app starts
            # (Settings › Updates says so, with "Restart now"). Asked for by hand, a short note says it.
            if not quiet:
                v = self.version
                self.say((_('KJT Bible Corner %s is installed: it opens the next time you start the app') % v) if v else _('A new version of KJT Bible Corner is installed'))
            self.refresh_settings(); self.show_bar()
        elif not quiet:
            self.say(_('This is the newest KJT Bible Corner') if how == 'none' else _('The update could not be installed. Please try again later.'))
        if how != 'installed':
            self.refresh_settings()
        if self.waiting:
            self.show_bar()
        return False

    def show_bar(self):
        """4.41: as KJT Finance: the bar at the top of the window: installed, Restart to use it"""
        for w in self.app.get_windows():
            b = getattr(w, 'upd', None)
            if b is None:
                continue
            v = self.version
            if not self.ready:   # 4.66: one tap opens the computer's own Software app at this app's page, with its Update button
                b.set_title(GLib.markup_escape_text(_('KJT Bible Corner %s is ready.') % self.waiting)); b.set_button_label(_('Update')); b.set_revealed(bool(self.waiting))
                continue
            b.set_title(GLib.markup_escape_text((_('KJT Bible Corner %s is installed. Restart to use it.') % v) if v else _('A new version of KJT Bible Corner is installed')))
            b.set_button_label(_('Restart')); b.set_revealed(self.ready)

    def refresh_settings(self):
        w = self.app.props.active_window
        try:
            pg = getattr(w, 'pages', {}).get('settings')
            if pg is not None:
                pg.refresh()
        except Exception:
            pass

    def offer_restart(self):
        from gi.repository import Adw
        w = self.app.props.active_window
        if not w or not hasattr(w, 'toasts'):
            return
        v = self.version
        t = Adw.Toast(title=GLib.markup_escape_text((_('KJT Bible Corner %s is installed') % v) if v else _('A new version of KJT Bible Corner is installed')),
                      timeout=0, button_label=_('Restart'))
        t.connect('button-clicked', lambda *_a: self.restart())
        w.toasts.add_toast(t)

    def came_back(self):
        """4.66: the hidden app is opened again: with a new version installed, the new one opens instead of the old"""
        from .downloads import DL
        if not self.ready or DL.busy:
            if IN_FLATPAK and auto() and not self.ready:
                self.look(quiet=True)
            return False
        try:
            if any(w.audio.playing() for w in self.app.get_windows() if hasattr(w, 'audio')):
                return False
            restart_latest()
        except Exception:
            return False
        GLib.timeout_add(300, lambda: self.app.really_quit() or False)
        return True

    def restart(self):
        """the new version opens (where you were reading: that is kept as always) and this one closes fully"""
        if not self.ready:
            self.app.open_uri('https://knowingjesus.today/apps/#bible-corner' if OWN else 'appstream://today.knowingjesus.KJT')
            return
        try:
            restart_latest()
        except Exception:
            w = self.app.props.active_window
            if w and hasattr(w, 'restart'):
                return w.restart()
        GLib.timeout_add(300, lambda: self.app.really_quit() or False)

    def say(self, text):
        w = self.app.props.active_window
        if w and hasattr(w, 'toast'):
            w.toast(text)
