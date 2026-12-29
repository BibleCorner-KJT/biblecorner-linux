# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""4.80: Chinese in Traditional letters (繁體). The texts are kept once, in Simplified, and shown in the letters the reader
chose. The same table as the website's (zh-hant.json); for the Bible it was checked against the printed Traditional Union Version."""
import os, json, functools

HERE = os.path.dirname(os.path.abspath(__file__))
_C = _B = _P = _L = None


def on():
    from .core import SET, lang
    if lang() != 'zh':
        return False
    z = SET.get('zh')
    if z:
        return z == 'hant'
    e = (os.environ.get('LC_ALL') or os.environ.get('LC_MESSAGES') or os.environ.get('LANG') or '')
    return e.startswith(('zh_TW', 'zh_HK', 'zh_MO'))


def pick():
    """the reader's choice in the list of languages: zh, zh-hant, or any other"""
    from .core import lang
    return 'zh-hant' if on() else lang()


def chosen(l):
    """a language from the list: kept as zh, and which letters"""
    from .core import SET
    if l == 'zh-hant':
        SET.set('zh', 'hant'); return 'zh'
    if l == 'zh':
        SET.set('zh', 'hans')
    return l


def _load():
    global _C, _B, _P, _L
    if _C is not None:
        return
    try:
        d = json.load(open(os.path.join(HERE, 'zh-hant.json'), encoding='utf-8'))
    except Exception:
        d = {'c': '', 'b': '', 'p': {}}
    c = dict(zip(d['c'][::2], d['c'][1::2])); c.update({'\u201c': '「', '\u201d': '」', '\u2018': '『', '\u2019': '』'})
    _B = str.maketrans(dict(zip(d['b'][::2], d['b'][1::2]))); _P = d['p']; _L = {}
    for k in _P:
        _L.setdefault(k[0], set()).add(len(k))
    _L = {k: sorted(v, reverse=True) for k, v in _L.items()}; _C = c


def han(s):
    return any('\u3400' <= x <= '\u9fff' for x in s)


@functools.lru_cache(maxsize=4000)
def _conv(s):
    _load(); o = []; i = 0; n = len(s)
    while i < n:
        ch = s[i]
        for k in _L.get(ch, ()):
            w = _P.get(s[i:i + k]) if i + k <= n else None
            if w is not None:
                o.append(w); i += k; break
        else:
            if ch == '\u2019' and 0 < i < n - 1 and s[i - 1].isascii() and s[i - 1].isalpha() and s[i + 1].isascii() and s[i + 1].isalpha():
                o.append(ch)
            else:
                o.append(_C.get(ch, ch))
            i += 1
    return ''.join(o)


def z(s):
    """in Traditional letters when they are chosen; else the text as it is"""
    return _conv(s) if isinstance(s, str) and s and ACTIVE and han(s) else s


def back(s):
    """a search typed in Traditional letters, in Simplified"""
    if not isinstance(s, str) or not han(s):
        return s
    _load(); return s.translate(_B)


ACTIVE = False


def refresh():
    global ACTIVE
    ACTIVE = on()


def early():
    """before GTK starts: which country's letters and commas the fonts give"""
    refresh()
    try:
        from .core import lang
        if lang() == 'zh':
            os.environ.setdefault('PANGO_LANGUAGE', 'zh-hk' if ACTIVE else 'zh-cn')   # the shape of the letters, and where the comma stands
            import locale
            if (os.environ.get('LC_ALL') or os.environ.get('LC_CTYPE') or os.environ.get('LANG') or '').startswith('zh'):   # a computer in the other kind of Chinese
                for n in (('zh_HK.UTF-8', 'zh_TW.UTF-8') if ACTIVE else ('zh_CN.UTF-8', 'zh_SG.UTF-8')):
                    try:
                        locale.setlocale(locale.LC_CTYPE, n)
                    except Exception:
                        continue
                    os.environ['LC_ALL' if os.environ.get('LC_ALL') else 'LC_CTYPE'] = n; break
    except Exception:
        pass


def install():
    """before any window: every text given to a widget passes through z()"""
    from gi.repository import Gtk, Adw, Pango
    def wrap(cls, name, at=0):
        old = getattr(cls, name, None)
        if old is None:
            return
        def new(self, *a, **k):
            if ACTIVE and len(a) > at and isinstance(a[at], str):
                a = a[:at] + (z(a[at]),) + a[at + 1:]
            return old(self, *a, **k)
        try:
            setattr(cls, name, new)
        except Exception:
            pass
    for cls, names in ((Gtk.Label, ('set_label', 'set_text', 'set_markup')), (Gtk.Button, ('set_label',)), (Gtk.MenuButton, ('set_label',)), (Gtk.CheckButton, ('set_label',)), (Gtk.Expander, ('set_label',)),
                       (Gtk.Widget, ('set_tooltip_text',)), (Gtk.Entry, ('set_placeholder_text',)), (Gtk.SearchEntry, ('set_placeholder_text',)), (Gtk.Window, ('set_title',)),
                       (Adw.WindowTitle, ('set_title', 'set_subtitle')), (Adw.PreferencesRow, ('set_title',)), (Adw.ActionRow, ('set_subtitle',)), (Adw.ExpanderRow, ('set_subtitle',)),
                       (Adw.PreferencesGroup, ('set_title', 'set_description')), (Adw.StatusPage, ('set_title', 'set_description')), (Adw.NavigationPage, ('set_title',)), (Adw.Dialog, ('set_title',)),
                       (Adw.AlertDialog, ('set_body', 'set_heading')), (Adw.Toast, ('set_title',)), (Adw.Banner, ('set_title',))):
        for n in names:
            wrap(cls, n)
    wrap(Gtk.TextBuffer, 'insert', 1); wrap(Gtk.TextBuffer, 'insert_with_tags_by_name', 1); wrap(Gtk.TextBuffer, 'insert_with_tags', 1); wrap(Gtk.TextBuffer, 'insert_markup', 1)
    wrap(Pango.Layout, 'set_text')
    KW = ('label', 'title', 'subtitle', 'description', 'tooltip_text', 'placeholder_text', 'heading', 'body')
    def ctor(cls):
        old = cls.__init__
        def new(self, *a, **k):
            if ACTIVE:
                for w in KW:
                    if isinstance(k.get(w), str):
                        k[w] = z(k[w])
            old(self, *a, **k)
        try:
            cls.__init__ = new
        except Exception:
            pass
    for cls in (Gtk.Label, Gtk.Button, Gtk.ToggleButton, Gtk.CheckButton, Gtk.MenuButton, Gtk.Expander, Gtk.Entry, Gtk.SearchEntry, Gtk.Window, Adw.WindowTitle, Adw.ActionRow, Adw.EntryRow,
                Adw.PasswordEntryRow, Adw.ExpanderRow, Adw.ComboRow, Adw.SwitchRow, Adw.PreferencesGroup, Adw.StatusPage, Adw.NavigationPage, Adw.Dialog, Adw.AlertDialog, Adw.Toast, Adw.Banner, getattr(Adw, 'ButtonRow', None)):
        if cls is not None:
            ctor(cls)
    # what is typed in a search box
    old = Gtk.SearchEntry.get_text
    Gtk.SearchEntry.get_text = lambda self: back(old(self))


def js():
    """for the web pages shown in the app"""
    if not ACTIVE:
        return ''
    try:
        return 'window.KJT_ZH_PAGE=1;window.KJT_ZH_FORCE=true;' + open(os.path.join(HERE, 'hant.js'), encoding='utf-8').read()
    except Exception:
        return ''
