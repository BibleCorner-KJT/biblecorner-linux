# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""4.37 · The alphabet of the Bible lands: the 22 Phoenician letters and the pictures they began as, the family of
alphabets, the letters of the Old Testament, why we say "Bible", the cross in the last letter, and "write your name
in Phoenician" — the same section as on the website's History & Meaning page, kept inside this app (kjt/alphabet),
so it works with no internet, in the reader's language."""
import os
from gi.repository import Gtk, Adw, Gio
from .i18n import _

FILE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'alphabet', 'alphabet.html')


class AlphabetPage(Gtk.Box):
    def __init__(self, win):
        super().__init__(orientation=Gtk.Orientation.VERTICAL)
        self.win = win; self.wv = None
        tv = Adw.ToolbarView(); tv.set_vexpand(True); self.append(tv); self.tv = tv
        hb = Adw.HeaderBar(); tv.add_top_bar(hb); win.sidebar_button(hb)
        t = Gtk.Label(label=_('The alphabet of the Bible lands'), ellipsize=3, justify=Gtk.Justification.CENTER); t.add_css_class('heading'); hb.set_title_widget(t)
        self.draw()

    def uri(self):
        from .i18n import lang
        l = lang() or 'en'
        try:
            dark = Adw.StyleManager.get_default().get_dark()
        except Exception:
            dark = False
        return Gio.File.new_for_path(FILE).get_uri() + '#lang=' + l + ('&dark=1' if dark else '')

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
        st = Adw.StatusPage(icon_name='kjt-dict-symbolic', title=_('The alphabet of the Bible lands'),
                            description=_('This computer cannot show this page here. It is on the website: knowingjesus.today, History & Meaning.'))
        self.tv.set_content(st)

    def refresh(self):
        pass
