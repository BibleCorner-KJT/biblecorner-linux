# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""4.81: the games, the Daily Helps, the Living Atlas, the alphabet and the measures, drawn by the app itself: no web page
and no browser part. games/games.py is the same program as in the Android app (made from one source, tools/games)."""
import json, os, sys, threading, time
from gi.repository import Gtk, Adw, Gdk, GLib, Gio, Pango
from .core import STORE, NET, SET, SITE, lang, run_bg
from .i18n import _
from . import gamepen

HERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'games')
_mod = None
_words = {}
_books = {}


def engine():
    global _mod
    if _mod is None:
        sys.path.insert(0, HERE)
        try:
            import games
            _mod = games
        finally:
            sys.path.remove(HERE)
    return _mod


def words(l):
    if l not in _words:
        try:
            _words[l] = json.load(open(os.path.join(HERE, 'lang', l + '.json'), encoding='utf-8'))
        except Exception:
            _words[l] = {}
    return _words[l]


def read(name):
    l = lang()
    for f in (name + '-' + l + '.json', name + '.json', name):
        p = os.path.join(HERE, 'data', *f.split('/'))
        if os.path.isfile(p):
            with open(p, encoding='utf-8') as h:
                return h.read()
    return ''


# ---------------------------------------------------------------- sounds
class Sounds:
    def __init__(self):
        self.one, self.loops = [], {}

    def file(self, n):
        for e in ('.wav', '.mp3'):
            p = os.path.join(HERE, 'snd', n + e)
            if os.path.exists(p):
                return p
        return None

    def play(self, n, v):
        f = self.file(n)
        if not f or SET.get('fun_sound') is False:
            return
        try:
            m = Gtk.MediaFile.new_for_filename(f); m.set_volume(max(0.0, min(1.0, v))); m.play()
            self.one.append(m); del self.one[:-10]
        except Exception:
            pass

    def loop(self, n, v):
        m = self.loops.get(n); v = max(0.0, min(1.0, v))
        if SET.get('fun_sound') is False:
            v = 0
        if m is None:
            f = self.file(n)
            if v <= 0 or not f:
                return
            try:
                m = Gtk.MediaFile.new_for_filename(f); m.set_loop(True); m.set_volume(v); m.play(); m._v = v
            except Exception:
                return
            self.loops[n] = m; return
        if v <= 0:
            try:
                m.pause(); m.set_filename(None)
            except Exception:
                pass
            self.loops.pop(n, None); return
        if abs(m._v - v) > .03:
            m.set_volume(v); m._v = v

    def still(self):
        for n in list(self.loops):
            self.loop(n, 0)


# ---------------------------------------------------------------- what the games ask of this computer
class Pen(gamepen.Pen):
    def __init__(self, view):
        super().__init__(os.path.join(HERE, 'art'))
        self.view, self.snd = view, Sounds()
        from . import zh
        self.zh = zh.z if lang() == 'zh' and zh.on() else None

    def _layout(self, s, size, bold, w=0, al=0):
        return super()._layout(self.zh(s) if self.zh else s, size, bold, w, al)

    def play(self, n, v): self.snd.play(n, v)
    def loop(self, n, v): self.snd.loop(n, v)
    def still(self): self.snd.still()

    def get(self, k):
        if k == 'mute':
            return '1' if SET.get('fun_sound') is False else ''
        v = STORE.kv('kg_' + k)
        return v if isinstance(v, str) else ''

    def set(self, k, v):
        if k == 'mute':
            SET.set('fun_sound', v != '1'); return
        STORE.set_kv('kg_' + k, v)

    def tr(self, s):
        l = lang()
        return words(l).get(s) or _(s) if l != 'en' else s

    def lang(self): return lang()
    def data(self, n): return read(n)

    def verse(self, book, c, a, z):
        """from the Bible being read, in its own numbers"""
        try:
            from .core import DEFAULT_BIBLES, strip_tags, book_name
            from .today import own_numbers
            if not _books:
                from .core import OT, NT
                for code in OT + NT:
                    _books[book_name(code, 'en', 'eng-kjv')] = code; _books[book_name(code, 'en')] = code
                _books['Psalm'] = _books['Psalms'] = 'PSA'; _books['Acts'] = 'ACT'; _books['Song of Solomon'] = 'SNG'
            code = _books.get(book)
            if not code:
                return ''
            for t in (SET.get('tr'), DEFAULT_BIBLES.get(lang())):
                if not t or not (t.startswith('eng') if lang() == 'en' else True):
                    continue
                c1, v1, v2 = own_numbers(t, code, c, a, z); r = STORE.passage(t, code, c1, v1, c1, v2)
                if r:
                    return ' '.join(strip_tags(x[2]) for x in r).replace('¶', '').replace('[', '').replace(']', '').strip()
        except Exception:
            pass
        return ''

    def exit(self):
        a = self.view.app   # a slow computer: a game opened in the meantime is not closed by the one before it
        GLib.idle_add(lambda: (self.view.closed() if self.view.app is a else None, False)[1])
    def playing(self, on): self.view.playing(on)

    def share(self, s):
        self.view.get_clipboard().set(s); self.view.win.toast(_('Copied'))

    def http(self, url, body, done):
        def work():
            import urllib.error
            try:
                return 200, NET.get(url, body.encode() if body else None, timeout=20, strict=True).decode('utf-8', 'replace')
            except urllib.error.HTTPError as e:
                try:
                    return e.code, e.read().decode('utf-8', 'replace')
                except Exception:
                    return e.code, ''
            except Exception:
                return 0, ''
        def back(r):
            st, b = r if isinstance(r, tuple) else (0, '')
            if self.view.app:
                done.got(st, b); self.view.wake()
        run_bg(work, back)

    def job(self, j):
        threading.Thread(target=j.run, daemon=True).start()

    def write(self, title, was, most, multi, done):
        d = Adw.Dialog(title=title, content_width=440)
        tv = Adw.ToolbarView(); hb = Adw.HeaderBar(show_end_title_buttons=False, show_start_title_buttons=False); tv.add_top_bar(hb); d.set_child(tv)
        no = Gtk.Button(label=_('Cancel')); no.connect('clicked', lambda *_a: d.close()); hb.pack_start(no)
        ok = Gtk.Button(label=_('Save')); ok.add_css_class('suggested-action'); hb.pack_end(ok)
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, margin_top=12, margin_bottom=18, margin_start=18, margin_end=18); tv.set_content(box)
        t = Gtk.Label(label=title, wrap=True, xalign=0, margin_bottom=10); box.append(t)
        if multi:
            e = Gtk.TextView(wrap_mode=Gtk.WrapMode.WORD_CHAR, top_margin=10, bottom_margin=10, left_margin=10, right_margin=10); e.get_buffer().set_text(was)
            sc = Gtk.ScrolledWindow(min_content_height=150, hscrollbar_policy=Gtk.PolicyType.NEVER); sc.add_css_class('card'); sc.set_child(e); box.append(sc)
            def text():
                b = e.get_buffer(); return b.get_text(b.get_start_iter(), b.get_end_iter(), False)[:most]
        else:
            e = Gtk.Entry(text=was, max_length=most); box.append(e)
            text = e.get_text
        def save(*_a):
            s = text(); d.close()
            if self.view.app:
                done.got(1, s); self.view.wake()
        ok.connect('clicked', save)
        if not multi:
            e.connect('activate', save)
        d.present(self.view.win); e.grab_focus()

    def call(self, what, arg):
        v = self.view
        if what == 'dark':
            return '1' if Adw.StyleManager.get_default().get_dark() else ''
        if what == 'textsize':
            return '1.15' if lang() in ('ar', 'ur', 'fa') else ''
        if what == 'date':
            return day_words(*arg.split('|'))
        if what == 'days':
            try:
                from .today import days_for_helps
                f, n = arg.split('|'); return json.dumps([{k: x.get(k) or '' for k in ('date', 'feast', 'fast')} for x in days_for_helps(lang(), f, int(n))])
            except Exception:
                return '[]'
        if what == 'ref':
            try:
                b, r = arg.split(' '); c, vs = r.split(':'); a = vs.split('-')
                v.win.show('bible'); v.win.page('bible').open_ref(b, int(c), int(a[0]), int(a[-1]))
            except Exception:
                pass
        elif what == 'page':
            v.win.show(arg)
        elif what == 'web':
            Gtk.UriLauncher.new(arg).launch(v.win, None, None, None)
        elif what == 'print':
            paper(v.win, json.loads(arg))
        return ''


def day_words(s, how):
    import datetime
    from . import i18n
    try:
        d = datetime.date.fromisoformat(s)
    except ValueError:
        return s
    l = lang(); m = i18n._MONTHS[d.month - 1]
    if how == 'weekday':
        return _(i18n._DAYS[d.weekday()])
    if how == 'month':
        return _(m)
    if how == 'dmy':
        return i18n.fmt_date(d, weekday=False)
    full = i18n.fmt_date(d, weekday=how != 'dm'); y = str(d.year)
    for z in (' de ' + y, y + '年', ' ' + y):
        full = full.replace(z, '')
    return full.strip(' ,،')


def paper(win, j):
    """a page on paper: a title, a picture, some lines"""
    import cairo
    op = Gtk.PrintOperation(); op.set_n_pages(1); op.set_job_name(j.get('title') or 'KJT Bible Corner')
    def draw(_o, ctx, _n):
        c = ctx.get_cairo_context(); w = ctx.get_width(); k = w / 520; y = 0
        from gi.repository import PangoCairo
        def line(s, size, bold=False):
            nonlocal y
            l = ctx.create_pango_layout(); f = Pango.FontDescription.from_string('sans'); f.set_absolute_size(size * k * Pango.SCALE); f.set_weight(Pango.Weight.BOLD if bold else Pango.Weight.NORMAL)
            l.set_font_description(f); l.set_width(int(w * Pango.SCALE)); l.set_wrap(Pango.WrapMode.WORD_CHAR); l.set_text(s, -1); c.move_to(0, y); PangoCairo.show_layout(c, l); y += l.get_size()[1] / Pango.SCALE + size * k * .9
        line(j.get('title') or '', 22, True)
        if j.get('pic'):
            pen = gamepen.Pen(os.path.join(HERE, 'art')); pen.c = c; pw, ph = pen.imgW(j['pic']), pen.imgH(j['pic'])
            if pw:
                pen.img(j['pic'], 0, 0, pw, ph, 0, y, w, w * ph / pw); y += w * ph / pw + 16 * k
        for s in j.get('lines') or []:
            line(s, 15)
        line('biblecorner.com', 10)
    op.connect('draw-page', draw)
    try:
        op.run(Gtk.PrintOperationAction.PRINT_DIALOG, win)
    except GLib.Error as e:
        win.toast(str(e.message))


# ---------------------------------------------------------------- the place on the screen where it is drawn
KEYS = {Gdk.KEY_Left: 'ArrowLeft', Gdk.KEY_Right: 'ArrowRight', Gdk.KEY_Up: 'ArrowUp', Gdk.KEY_Down: 'ArrowDown', Gdk.KEY_Return: 'Enter', Gdk.KEY_KP_Enter: 'Enter',
        Gdk.KEY_BackSpace: 'Backspace', Gdk.KEY_Delete: 'Backspace', Gdk.KEY_space: ' ', Gdk.KEY_Page_Down: 'PageDown', Gdk.KEY_Page_Up: 'PageUp'}


class View(Gtk.DrawingArea):
    def __init__(self, win, on_play=None, on_close=None):
        super().__init__(vexpand=True, hexpand=True, focusable=True)
        self.win, self.on_play, self.on_close = win, on_play, on_close
        self.app = None; self.tick_id = 0; self.last = 0; self.size = None; self.pinch = 1.0; self.touching = False
        self.set_draw_func(self.draw); self.connect('resize', lambda *_a: self.fit())
        d = Gtk.GestureDrag(); d.set_button(1)
        d.connect('drag-begin', self.d0); d.connect('drag-update', self.d1); d.connect('drag-end', self.d2); d.connect('cancel', lambda *_a: self.cancel()); self.add_controller(d); self.drag = d
        z = Gtk.GestureZoom(); z.connect('begin', lambda *_a: setattr(self, 'pinch', 1.0)); z.connect('scale-changed', self.zoomed); self.add_controller(z); self.gz = z
        s = Gtk.EventControllerScroll(flags=Gtk.EventControllerScrollFlags.VERTICAL); s.connect('scroll', self.scrolled); self.add_controller(s)
        m = Gtk.EventControllerMotion(); m.connect('motion', lambda _c, x, y: setattr(self, 'at', (x, y))); self.add_controller(m); self.at = (0, 0)
        k = Gtk.EventControllerKey(); k.connect('key-pressed', self.key); self.add_controller(k)
        self.connect('unmap', lambda *_a: self.app and self.app.p.still()); self.connect('map', lambda *_a: self.wake())

    def start(self, gid, level=''):
        """a game or a page"""
        g = engine(); self.pen = Pen(self); self.app = g.kg_App(self.pen); self.size = None; self.fit()
        ok = self.app.open(gid, level); self.grab_focus(); self.wake(); return ok

    def stop(self):
        a, self.app = self.app, None
        if a:
            a.p.still()
            if a.game:
                a.game.leave()

    def closed(self):
        self.stop()
        if self.on_close:
            self.on_close()

    def playing(self, on):
        if self.on_play:
            self.on_play(on)

    def fit(self):
        w, h = self.get_width(), self.get_height()
        if self.app and w > 20 and h > 20 and self.size != (w, h):
            self.size = (w, h); self.pen.px = float(self.get_scale_factor()); self.app.size(float(w), float(h), 0.0, 0.0); self.queue_draw()

    def wake(self):
        if self.app and not self.tick_id and self.get_mapped():
            self.last = 0; self.tick_id = self.add_tick_callback(self.tick)

    def tick(self, _w, clock):
        if not self.app:
            self.tick_id = 0; return False
        t = clock.get_frame_time() / 1e6; dt = min(.1, t - self.last) if self.last else 1 / 60
        if self.last and dt < .028:   # thirty pictures a second are enough, and spare the battery
            return True
        self.last = t
        if self.app.tick(dt):
            self.queue_draw(); self.idle = 0
        else:
            self.idle = getattr(self, 'idle', 0) + 1
        return True

    def draw(self, _a, c, w, h):
        if not self.app:
            return
        if self.size != (w, h):
            self.size = (w, h); self.app.size(float(w), float(h), 0.0, 0.0)
        self.pen.c = c; self.pen.al = 1.0; self.pen.als = []; self.app.draw()

    # fingers and the mouse
    def d0(self, g, x, y):
        self.grab_focus(); self.x0, self.y0 = x, y; self.touching = True
        if self.app:
            self.app.down(x, y); self.wake()

    def d1(self, g, dx, dy):
        if self.app and self.touching:
            self.app.move(self.x0 + dx, self.y0 + dy); self.wake()

    def d2(self, g, dx, dy):
        if self.app and self.touching:
            self.app.up(self.x0 + dx, self.y0 + dy); self.wake()
        self.touching = False

    def cancel(self):
        if self.app and self.touching:
            self.app.move(-999.0, -999.0); self.app.up(-999.0, -999.0)
        self.touching = False

    def zoomed(self, g, s):
        ok, x, y = g.get_bounding_box_center()
        if self.app and ok and s > 0:
            self.touching = False; self.app.pinch(s / self.pinch, x, y); self.pinch = s; self.wake()

    def scrolled(self, c, dx, dy):
        if not self.app:
            return False
        st = c.get_current_event_state() if hasattr(c, 'get_current_event_state') else 0
        if st & Gdk.ModifierType.CONTROL_MASK:
            self.app.pinch(1.12 if dy < 0 else 1 / 1.12, *self.at)
        elif self.app.wants(*self.at):
            self.app.pinch(1.12 if dy < 0 else 1 / 1.12, *self.at)
        else:
            self.app.wheel(dy * 50.0)
        self.wake(); return True

    def key(self, _c, k, _n, st):
        if not self.app:
            return False
        if k == Gdk.KEY_Escape:
            r = self.app.back(); self.wake(); return r
        if st & (Gdk.ModifierType.CONTROL_MASK | Gdk.ModifierType.ALT_MASK):
            return False
        s = KEYS.get(k)
        if s is None:
            u = Gdk.keyval_to_unicode(k); s = chr(u) if u > 32 else None
        if s is None:
            return False
        r = self.app.key(s); self.wake(); return bool(r)


class Page(Gtk.Box):
    """a page of the app (the Daily Helps, the Living Atlas…): the app's own bar above, drawn below"""
    def __init__(self, win, gid, title):
        super().__init__(orientation=Gtk.Orientation.VERTICAL)
        self.win, self.gid, self.lang, self.arg = win, gid, None, ''
        tv = Adw.ToolbarView(vexpand=True); self.append(tv); self.tv = tv
        hb = Adw.HeaderBar(); tv.add_top_bar(hb); win.sidebar_button(hb); self.hb = hb
        t = Gtk.Label(label=_(title), ellipsize=3); t.add_css_class('heading'); hb.set_title_widget(t)
        self.view = View(win, on_close=self.home); tv.set_content(self.view); self.home()
        Adw.StyleManager.get_default().connect('notify::dark', lambda *_a: self.home())

    def home(self, arg=None):
        if arg is not None:
            self.arg = arg
        self.lang = lang(); self.view.stop(); self.view.start(self.gid, self.arg)

    def refresh(self):
        if self.lang != lang():
            self.home()


# ---------------------------------------------------------------- once: what was kept by the web pages of the app before
def take_over():
    """trophies, best scores, saved games and everything written in the Daily Helps, from the app's old web storage"""
    if STORE.kv('kg_moved') == 1:
        return
    old = {}
    try:
        import glob, sqlite3
        from .core import DATA
        dirs = [os.path.join(DATA, 'web', 'data')]
        if sys.platform == 'darwin':
            h = os.path.expanduser('~/Library'); dirs += glob.glob(h + '/WebKit/*iblecorner*') + glob.glob(h + '/WebKit/*ibleCorner*') + glob.glob(h + '/WebKit/*python*')
        for d in dirs:
            for root, _d, files in os.walk(d):
                for f in files:
                    if f != 'localstorage.sqlite3' and not f.endswith('.localstorage'):
                        continue
                    try:
                        db = sqlite3.connect('file:' + os.path.join(root, f).replace('?', '%3f').replace('#', '%23') + '?mode=ro', uri=True)
                        for k, v in db.execute('SELECT key, value FROM ItemTable'):
                            if str(k).startswith('kjt_'):
                                v = v.decode('utf-16-le', 'replace') if isinstance(v, bytes) else str(v)
                                if len(v) >= len(old.get(k, '')):
                                    old[k] = v
                        db.close()
                    except Exception:
                        pass
    except Exception:
        pass
    mine = {'trophies': {k: {'easy': 1, 'medium': 2, 'hard': 3}.get(v, 1) for k, v in (STORE.kv('fun_trophy') or {}).items()}, 'best': {k.replace('.', ':'): v for k, v in (STORE.kv('fun_best') or {}).items()}}
    def get(k): return STORE.kv('kg_' + k) or ''
    try:
        engine().kg_Old.take(json.dumps(old), json.dumps(mine), _Keep())
        STORE.set_kv('kg_moved', 1)
    except Exception as e:
        print('old games:', e)


class _Keep:
    def get(self, k):
        v = STORE.kv('kg_' + k); return v if isinstance(v, str) else ''

    def set(self, k, v): STORE.set_kv('kg_' + k, v)
