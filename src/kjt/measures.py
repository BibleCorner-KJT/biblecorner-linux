"""4.43 · Measures and money in the Bible: the website's section (History & Meaning) with its converter, and the
children's "How big? How long? How heavy?", kept inside this app (kjt/measures), so they work with no internet, in
the reader's language. And in the Bible text: the words that name a measure, a weight or a coin ("cubits",
"ephah", "firkins", "two mites"…) have a faint dotted line; a click opens a small card (what it is today, a line
about it, its dictionary entry, the whole section). The words of each Bible's language, as on the website;
a word that can mean something else only where it is the measure (kjt/measures/data/<lang>.json)."""
import os, re, json
from gi.repository import Gtk, Adw, Gio, Pango
from .i18n import _

HERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'measures')
FILE = os.path.join(HERE, 'measures.html')


class MeasuresPage(Gtk.Box):
    KIDS = False

    def __init__(self, win):
        super().__init__(orientation=Gtk.Orientation.VERTICAL)
        self.win = win; self.wv = None; self.unit = ''
        tv = Adw.ToolbarView(); tv.set_vexpand(True); self.append(tv); self.tv = tv
        hb = Adw.HeaderBar(); tv.add_top_bar(hb); win.sidebar_button(hb)
        t = Gtk.Label(label=_('How big? How long? How heavy?') if self.KIDS else _('Measures and money in the Bible'), ellipsize=3); t.add_css_class('heading'); hb.set_title_widget(t)
        self.draw()

    def uri(self):
        from .i18n import lang
        l = lang() or 'en'
        try:
            dark = Adw.StyleManager.get_default().get_dark()
        except Exception:
            dark = False
        return Gio.File.new_for_path(FILE).get_uri() + ('#ms-' + self.unit + '&' if self.unit else '#') + 'lang=' + l + ('&kids=1' if self.KIDS else '') + ('&dark=1' if dark else '')

    def draw(self):
        from . import webgame
        if webgame.WebKit and os.path.exists(FILE):
            wv = webgame.WebKit.WebView(vexpand=True, hexpand=True)
            def decide(v, dec, kind):   # any web link opens in the browser, never inside the app
                try:
                    if kind in (webgame.WebKit.PolicyDecisionType.NAVIGATION_ACTION, webgame.WebKit.PolicyDecisionType.NEW_WINDOW_ACTION):
                        u = dec.get_navigation_action().get_request().get_uri()
                        if u.startswith('http'):
                            Gio.AppInfo.launch_default_for_uri(u, None); dec.ignore(); return True
                except Exception:
                    pass
                return False
            wv.connect('decide-policy', decide)
            wv.load_uri(self.uri()); self.wv = wv
            self.tv.set_content(wv); return
        st = Adw.StatusPage(icon_name='kjt-dict-symbolic', title=_('Measures and money in the Bible'),
                            description=_('This computer cannot show this page here. It is on the website: knowingjesus.today, History & Meaning.'))
        self.tv.set_content(st)

    def show_unit(self, uid):
        """open the section at one unit's card"""
        self.unit = uid or ''
        if self.wv:
            self.wv.load_uri(self.uri())

    def refresh(self):
        pass


class MeasuresKidsPage(MeasuresPage):
    KIDS = True


# ---------------------------------------------------------------- the words in the Bible text
_cards, _rules = {}, None


def card_data(l):
    if l not in _cards:
        try:
            _cards[l] = json.load(open(os.path.join(HERE, 'data', l + '.json'), encoding='utf-8'))
        except Exception:
            _cards[l] = None
    return _cards[l]


def rules():
    global _rules
    if _rules is None:
        _rules = []
        d = card_data('en')
        for w in (d or {}).get('words', []):
            core = '(?:' + w[2] + ')'
            try:
                rx = re.compile(core if w[1] == 'zh' else r'(?<![^\W_])' + core + r'(?![^\W_])', 0 if w[1] == 'de' else re.IGNORECASE)
            except re.error:
                continue
            _rules.append((w[0], w[1], rx, w[3], w[4]))
    return _rules


def applies(at, nt, bk, ch, v):
    here = (bk, '%s %d' % (bk, ch), '%s %d:%d' % (bk, ch, v))
    if nt and any(h in nt for h in here):
        return False
    return not at or any(h in at for h in here)


def find(plain, lang, bk, ch, v):
    """[(start, end, unit)] in one verse"""
    if not lang:
        return []
    out = []
    for uid, l, rx, at, nt in rules():
        if l != lang or not applies(at, nt, bk, ch, v):
            continue
        for m in rx.finditer(plain):
            a, b = m.span()
            if b > a and not any(a < y and x < b for x, y, _u in out):
                out.append((a, b, uid))
    return sorted(out)


def card(win, widget, x, y, uid):
    """the small card (a quiet dialog over the window, as the app's other small windows)"""
    from .i18n import lang
    d = card_data(lang() or 'en') or card_data('en')
    if not d or uid not in d['u']:
        return
    name, note = d['u'][uid]
    val = d['val'].get(uid, ['', ''])
    dlg = Adw.Dialog(title=d['t']['title'], content_width=420)
    tv = Adw.ToolbarView(); tv.add_top_bar(Adw.HeaderBar()); dlg.set_child(tv)
    box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8, margin_top=6, margin_bottom=18, margin_start=20, margin_end=20)
    t = Gtk.Label(label='📏 ' + name, xalign=0, wrap=True); t.add_css_class('title-2'); box.append(t)
    v = Gtk.Label(xalign=0, wrap=True); v.set_markup('<b>%s</b>%s' % (GLib_escape(val[0]), ('  ·  %s' % GLib_escape(val[1])) if val[1] else '')); v.add_css_class('accent'); box.append(v)
    n = Gtk.Label(label=note, xalign=0, wrap=True, max_width_chars=48, natural_wrap_mode=Gtk.NaturalWrapMode.WORD); box.append(n)
    row = Gtk.Box(spacing=10, margin_top=8)
    b1 = Gtk.Button(label='📚 ' + _('Bible Dictionary')); b1.add_css_class('suggested-action'); b1.add_css_class('pill')
    b1.connect('clicked', lambda *_a: (dlg.close(), win.open_dict('measure-' + uid)))
    b2 = Gtk.Button(label=_('Measures and money')); b2.add_css_class('pill')
    def more(*_a):
        dlg.close(); win.show('measures')
        try:
            win.page('measures').show_unit(uid)
        except Exception:
            pass
    b2.connect('clicked', more)
    row.append(b1); row.append(b2); box.append(row)
    tv.set_content(box)
    dlg.present(win)
    return dlg


def Gdk_rect(x, y):
    from gi.repository import Gdk
    r = Gdk.Rectangle(); r.x, r.y, r.width, r.height = int(x), int(y), 1, 1
    return r


def GLib_escape(s):
    from gi.repository import GLib
    return GLib.markup_escape_text(s or '')


def GLib_idle(f):
    from gi.repository import GLib
    GLib.idle_add(lambda: (f(), False)[1])
