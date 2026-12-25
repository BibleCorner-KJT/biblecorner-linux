# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""4.27 · (4.32: in the reader's language) The Living Atlas of the Levant: five thousand years of the land of the Bible, scene by scene — the same
atlas as on the website's History & Meaning page, kept inside this app (kjt/atlas), so it works with no internet."""
import os
from gi.repository import Gtk, Adw, Gio
from .i18n import _

FILE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'atlas', 'levant-atlas.html')


class AtlasPage(Gtk.Box):
    def __init__(self, win):
        super().__init__(orientation=Gtk.Orientation.VERTICAL)
        self.win = win; self.wv = None
        tv = Adw.ToolbarView(); tv.set_vexpand(True); self.append(tv); self.tv = tv
        hb = Adw.HeaderBar(); tv.add_top_bar(hb); win.sidebar_button(hb)
        t = Gtk.Label(label=_('Living Atlas')); t.add_css_class('heading'); hb.set_title_widget(t)
        home = Gtk.Button(icon_name='kjt-home-symbolic', tooltip_text=_('Back to the first scene')); home.add_css_class('flat')
        home.connect('clicked', lambda *_a: self.wv and self.wv.load_uri(self.uri())); hb.pack_start(home)
        self.draw()

    def uri(self):
        from .i18n import lang
        l = lang()
        return Gio.File.new_for_path(FILE).get_uri() + ('#lang=' + l if l and l != 'en' else '')

    def draw(self):
        from . import webgame
        if webgame.WebKit and os.path.exists(FILE):
            wv = webgame.WebKit.WebView(vexpand=True, hexpand=True)
            from . import crossfont; crossfont.add_to(wv)
            def decide(v, dec, kind):   # the atlas's source links open in the browser, never inside the app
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
        st = Adw.StatusPage(icon_name='kjt-map-symbolic', title=_('Living Atlas'),
                            description=_('This computer cannot show the Living Atlas here. It is on the website: knowingjesus.today, History & Meaning.'))
        self.tv.set_content(st)

    def refresh(self):
        pass
