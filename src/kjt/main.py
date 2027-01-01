# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""Knowing Jesus Today for Linux: a whole app of its own, that works without the internet."""
import os, sys, re
import gi
gi.require_version('Gtk', '4.0'); gi.require_version('Adw', '1'); gi.require_version('PangoCairo', '1.0')
from . import zh as _zh; _zh.early()   # 4.80
from gi.repository import Gtk, Adw, Gio, GLib, Gdk, GObject, Pango

from .core import ref_fix, STORE, SET, NET, SITE, LANGS, LANG_NAMES, info, lang, canon, run_bg, DEFAULT_BIBLES
from .i18n import _
from .downloads import DL, default_plan, have_data
from .study import STUDY, COLORS
from .richtext import verse_link

APP_ID = 'today.knowingjesus.KJT'
VERSION = '4.84'
# 4.61: the full name with its trademark sign; the isolate marks keep the sign at the end of the name in Arabic too
NAME, NAME_TM = 'KJT Bible Corner', '\u2066KJT Bible Corner\u2122\u2069'

CSS = '''
.kjt-by { font-size: 0.72em; opacity: 0.75; }
.kjt-brand { font-family: Serif; font-weight: 800; color: #c99a1d; }
textview.kjt-bible, textview.kjt-text, textview.kjt-book { background: transparent; }
.kjt-card { background: alpha(#f3c548, 0.07); border-radius: 14px; }
.kjt-you-hero { border-radius: 22px; background: linear-gradient(135deg, #3e093f 0%, #5b1a5c 55%, #1f6f78 140%); color: white; }
.kjt-you-kick { font-weight: 800; font-size: 0.75em; letter-spacing: 2px; color: #f3c548; }
.kjt-you-big { font-family: Serif; font-weight: 700; font-size: 1.9em; }
.kjt-you-sub { opacity: 0.9; }
.kjt-you-quote { font-family: Serif; font-style: italic; font-size: 1.15em; color: #ffe9a6; margin-top: 6px; }
.kjt-you-hero .kjt-you-ref { color: #f3c548; font-weight: 700; padding-left: 0; }
.kjt-you-ref { font-weight: 700; color: #7a1f78; }
button.kjt-you-feel { border-radius: 16px; padding: 6px 8px; background: alpha(#f3c548, 0.09); border: 1px solid alpha(#7a1f78, 0.14); }
button.kjt-you-feel:hover { background: alpha(#f3c548, 0.2); }
button.kjt-you-comfort { background: alpha(#1f6f78, 0.14); }
.kjt-you-emo { font-size: 1.7em; }
.kjt-you-emo-big { font-size: 2.8em; }
.kjt-you-ft { font-family: Serif; font-weight: 700; font-size: 1.12em; }
.kjt-you-fs { font-size: 0.86em; opacity: 0.72; }
.kjt-you-big2 { font-family: Serif; font-weight: 700; font-size: 1.6em; }
.kjt-you-verse { font-family: Serif; font-size: 1.3em; line-height: 1.5; }
.kjt-pray-p { font-family: Serif; font-size: 1.3em; }
.kjt-pray-q { font-family: Serif; font-size: 1.25em; font-style: italic; border-left: 3px solid alpha(#c9a227, 0.7); padding-left: 10px; }
.kjt-pray-poem { font-family: Serif; font-size: 1.28em; font-style: italic; }
.kjt-pray-lab { font-weight: 800; font-size: 0.8em; letter-spacing: 1.5px; color: #7a1f78; }
.kjt-ch-ic { font-size: 1.5em; }
.kjt-mcal-day { min-width: 36px; min-height: 32px; padding: 0; } .kjt-mcal-feast { color: #b3261e; font-weight: 800; } .kjt-mcal-today { background: alpha(#7a1f78, 0.18); }
.kjt-avsym { font-size: 1.7em; min-width: 44px; min-height: 44px; }
.kjt-ch-star { font-size: 1.35em; color: #c9a227; min-width: 36px; padding: 2px 6px; }
.kjt-fun-info { font-size: 1.25em; }
.kjt-fun-clock { font-weight: 800; font-size: 1.3em; font-variant-numeric: tabular-nums; }
button.kjt-fun-lvl { padding: 10px 20px; font-weight: 700; }
button.kjt-sdk-cell { min-width: 58px; min-height: 58px; padding: 0; border-radius: 0; font-size: 1.6em; font-weight: 600; box-shadow: inset 0 0 0 1px alpha(currentColor, 0.18); background: alpha(#f3c548, 0.05); }
button.kjt-sdk-given { font-weight: 900; color: #3e093f; background: alpha(#7a1f78, 0.08); }
button.kjt-sdk-r { margin-right: 3px; }
button.kjt-sdk-b { margin-bottom: 3px; }
button.kjt-sdk-on { background: alpha(#c9a227, 0.45); }
button.kjt-sdk-same { background: alpha(#c9a227, 0.22); }
button.kjt-sdk-bad { color: #c62828; background: alpha(#c62828, 0.12); }
button.kjt-sdk-pad { min-width: 54px; min-height: 52px; font-size: 1.4em; font-weight: 700; }
.kjt-seek-w { font-weight: 700; letter-spacing: 1px; font-size: 1.25em; }
.kjt-seek-done { text-decoration: line-through; opacity: 0.45; }
entry.kjt-xw-cell { min-width: 42px; min-height: 42px; padding: 0; font-weight: 800; font-size: 1.4em; }
entry.kjt-xw-bad { color: #c62828; background: alpha(#c62828, 0.12); }
entry.kjt-xw-shown { color: #7a1f78; }
.kjt-xw-n { font-size: 0.6em; font-weight: 700; opacity: 0.7; }
.kjt-xw-clue { font-size: 1.1em; }
button.kjt-mem { font-size: 1.25em; font-weight: 700; background: linear-gradient(135deg, #3e093f, #5b1a5c); color: #f3c548; border-radius: 14px; }
button.kjt-mem:not(.kjt-mem-up) { font-size: 2.6em; }
button.kjt-mem-up { background: alpha(#f3c548, 0.18); color: inherit; }
button.kjt-mem-ok { background: alpha(#2e7d32, 0.22); color: inherit; }
button.kjt-tap { padding: 14px 20px; font-weight: 600; font-size: 1.2em; border-radius: 14px; }
button.kjt-tap-ok { background: alpha(#2e7d32, 0.25); }
button.kjt-tap-bad { background: alpha(#c62828, 0.3); }
.kjt-tap-done { font-size: 0.9em; padding: 2px 8px; border-radius: 8px; background: alpha(#2e7d32, 0.14); }
.kjt-vb-built { font-family: Serif; font-size: 1.6em; font-style: italic; min-height: 2em; }
.kjt-who-clue { font-family: Serif; font-size: 1.5em; }
.kjt-map-att { background: alpha(white, 0.85); color: #333; font-size: 0.75em; padding: 1px 5px; border-radius: 4px; }
.kjt-pray-reply { border-left: 3px solid alpha(#1f6f78, 0.5); padding: 4px 0 4px 10px; }
.kjt-card-title { font-family: Serif; font-weight: 700; font-size: 1.2em; color: #3e093f; }
.kjt-verse { font-family: Serif; font-size: 1.35em; font-style: italic; }
.kjt-reading { font-family: Serif; font-size: 1.28em; }
.kjt-feast { font-weight: 700; color: #8a1f2b; }
.kjt-fast { color: #4f6b2a; }
.kjt-ref { color: #2b6a8e; font-weight: 600; }
.kjt-map-credit { background: alpha(white, 0.78); border-radius: 6px; padding: 1px 6px; color: #5a5060; font-size: 0.8em; }
.kjt-audio { border-top: 1px solid alpha(currentColor, 0.1); background: alpha(#f3c548, 0.06); }
.kjt-step { border-radius: 12px; }
.kjt-sel-label { font-weight: 700; }
.kjt-chapinfo { background: alpha(#f3c548, 0.10); border-radius: 12px; padding: 10px 12px; }
.kjt-grip { background: alpha(currentColor, 0.06); } .kjt-grip:hover { background: alpha(@accent_color, 0.35); }
.kjt-tile { padding: 10px 14px; } .kjt-tile-icon { font-size: 1.6em; }
.kjt-padcard { padding: 10px 8px 10px 12px; border-left: 7px solid #999; }
.kjt-padcard.kjt-pad-on { box-shadow: inset 0 0 0 2px @accent_color; }
.kjt-padbadge { border-radius: 999px; min-width: 34px; min-height: 34px; font-size: 1.15em; font-weight: bold; }
.kjt-swatch { min-width: 26px; min-height: 26px; padding: 0; border-radius: 999px; }
.kjt-swatch.kjt-dot-on { box-shadow: 0 0 0 3px @accent_color; }
button.kjt-chip { min-height: 26px; padding: 2px 10px; border-radius: 999px; font-size: 0.92em; }
.kjt-pp-head { font-weight: 700; font-size: 1.05em; opacity: 0.85; margin-top: 4px; }
button.kjt-pp { min-height: 34px; padding: 4px 14px; border-radius: 999px; font-size: 1.08em; font-weight: 600; background: alpha(#7a1f78, 0.10); border: 1px solid alpha(#7a1f78, 0.22); }
button.kjt-pp:hover { background: alpha(#7a1f78, 0.2); }
button.kjt-chip-yellow { background: #f6d365; color: #1d1a1f; } button.kjt-chip-green { background: #9be3a4; color: #1d1a1f; }
button.kjt-chip-blue { background: #9cc9f5; color: #1d1a1f; } button.kjt-chip-pink { background: #f7a8c4; color: #1d1a1f; }
button.kjt-chip-purple { background: #c9a7f0; color: #1d1a1f; }

.kjt-selbar { border-top: 1px solid alpha(currentColor, 0.1); }
.kjt-sel-state { color: #7a1f6b; font-weight: 600; }
button.kjt-dot.kjt-dot-on { border: 3px solid #3e093f; }
.kjt-selbar flowboxchild { padding: 0; min-width: 0; }
.kjt-cmp-active { background: alpha(#b04ab0, 0.2); border-radius: 8px; box-shadow: inset 0 -2px #c9a227; }
.kjt-cmp-on { font-weight: 700; font-size: 0.86em; }
.kjt-mtable-head label { font-weight: 700; opacity: .7; font-size: .9em; }
.kjt-mtable row { padding: 6px 8px; }
button.kjt-dot-none { background: transparent; border: 2px dashed alpha(currentColor, 0.45); }
button.kjt-padchip { border-radius: 999px; padding: 2px 10px; }
button.kjt-padchip:checked { background: alpha(#7a1f78, 0.18); box-shadow: inset 0 0 0 2px alpha(#7a1f78, 0.55); }
.kjt-nav row { border-radius: 8px; }
.kjt-side { background-color: @sidebar_bg_color; }
.kjt-nav-icon { color: #7a1f6b; }
button.kjt-dot { min-width: 22px; min-height: 22px; padding: 0; border-radius: 999px; border: 2px solid alpha(black, 0.12); }
button.kjt-dot:hover { border-color: alpha(black, 0.35); }
''' + 'button.kjt-bk { border-left: 4px solid transparent; font-weight: 500; }\nbutton.kjt-bk-law { border-left-color: #dc2626; background: #fdeeee; color: #991b1b; }\nbutton.kjt-bk-hist { border-left-color: #64748b; background: #f1f5f9; color: #334155; }\nbutton.kjt-bk-wis { border-left-color: #f97316; background: #fff2e8; color: #9a3412; }\nbutton.kjt-bk-major { border-left-color: #2563eb; background: #edf3ff; color: #1e40af; }\nbutton.kjt-bk-minor { border-left-color: #ec4899; background: #fdeef6; color: #9d174d; }\nbutton.kjt-bk-dc { border-left-color: #0d9488; background: #e8f7f5; color: #115e59; }\nbutton.kjt-bk-gosp { border-left-color: #16a34a; background: #eaf7ee; color: #166534; }\nbutton.kjt-bk-acts { border-left-color: #9333ea; background: #f5edfd; color: #6b21a8; }\nbutton.kjt-bk-paul { border-left-color: #facc15; background: #fffbe2; color: #854d0e; }\nbutton.kjt-bk-gen { border-left-color: #92400e; background: #f6eee6; color: #78350f; }\nbutton.kjt-bk-rev { border-left-color: #c9a227; background: #fff6d8; color: #7a5a00; }\nbutton.kjt-bk-here { outline: 2px solid #3e093f; outline-offset: -2px; font-weight: 800; }\n' + ''.join('button.kjt-dot-%s { background: %s; }\n' % (c, h) for c, h in COLORS.items())

DARK = 'button.kjt-bk-law { background: alpha(#dc2626, 0.16); color: #f2eaf4; }\nbutton.kjt-bk-hist { background: alpha(#64748b, 0.22); color: #f2eaf4; }\nbutton.kjt-bk-wis { background: alpha(#f97316, 0.16); color: #f2eaf4; }\nbutton.kjt-bk-major { background: alpha(#2563eb, 0.16); color: #f2eaf4; }\nbutton.kjt-bk-minor { background: alpha(#ec4899, 0.16); color: #f2eaf4; }\nbutton.kjt-bk-dc { background: alpha(#0d9488, 0.16); color: #f2eaf4; }\nbutton.kjt-bk-gosp { background: alpha(#16a34a, 0.16); color: #f2eaf4; }\nbutton.kjt-bk-acts { background: alpha(#9333ea, 0.16); color: #f2eaf4; }\nbutton.kjt-bk-paul { background: alpha(#facc15, 0.16); color: #f2eaf4; }\nbutton.kjt-bk-gen { background: alpha(#92400e, 0.16); color: #f2eaf4; }\nbutton.kjt-bk-rev { background: alpha(#c9a227, 0.16); color: #f2eaf4; }\nbutton.kjt-bk-here { outline-color: #e9c8f0; }\n' + '''
.kjt-card-title { color: #e9c8f0; }
.kjt-you-ref { color: #e7c25a; }
.kjt-feast { color: #ff9a9a; }
.kjt-fast { color: #b5d68a; }
.kjt-ref { color: #8cc4e8; }
.kjt-nav-icon { color: #e0a8d8; }
.kjt-map-credit { background: alpha(black, 0.55); color: #ddd; }
.kjt-bnav { border-top: 1px solid alpha(currentColor, 0.12); padding: 2px 4px 4px; background: @headerbar_bg_color; }
.kjt-bnav button.kjt-bnav-b { padding: 4px 2px; color: alpha(currentColor, 0.6); min-height: 48px; }
.kjt-bnav button.kjt-bnav-on { color: @accent_color; }
.kjt-bnav button.kjt-bnav-logo { padding: 0; min-height: 52px; }
button.kjt-menu-tile { padding: 4px; min-height: 72px; }
.kjt-menu-tools { background: @card_bg_color; border-radius: 12px; padding: 4px; box-shadow: 0 0 0 1px alpha(currentColor, 0.08); }
.kjt-badge { background: alpha(@accent_color, 0.14); color: @accent_color; border-radius: 999px; }
'''

PAGES = [('today', 'Today with God', 'kjt-today-symbolic'), ('bible', 'The Holy Bible', 'kjt-bible-symbolic'),
         ('study', 'Study Journey', 'kjt-study-symbolic'), ('you', 'You Today', 'kjt-you-symbolic'),
         ('fathers', 'The Church Fathers', 'kjt-cross-symbolic'), ('dict', 'Bible Dictionary', 'kjt-dict-symbolic'),
         ('maps', 'Bible Maps', 'kjt-map-symbolic'), ('atlas', 'Living Atlas', 'kjt-map-symbolic'), ('alphabet', 'The alphabet', 'kjt-dict-symbolic'), ('measures', 'Measures and money', 'kjt-ruler-symbolic'), ('library', 'Library', 'kjt-library-symbolic'),
         ('pray', 'Prayer', 'kjt-pray-symbolic'), ('helps', 'Daily Helps', 'kjt-heart-symbolic'), ('fun', 'Good Fun', 'kjt-fun-symbolic'), ('church', 'Churches near me', 'kjt-church-symbolic'),
         ('settings', 'Settings', 'kjt-settings-symbolic')]   # 2.27: the Offline library is now in the Library ("On This Device")


def icon_button(icon, tip, fn=None, flat=True, toggle=False):
    b = (Gtk.ToggleButton if toggle else Gtk.Button)(icon_name=icon, tooltip_text=_(tip))
    if flat:
        b.add_css_class('flat')
    if fn:
        b.connect('toggled' if toggle else 'clicked', lambda *_: fn())
    return b


# 4.48: in Arabic, the texts to read in the app's own open letters, never slanted
AR_CSS = '''
.kjt-you-quote, .kjt-you-verse, .kjt-pray-p, .kjt-pray-q, .kjt-pray-poem, .kjt-verse, .kjt-reading, .kjj-father-text { font-family: "KJT Naskh"; font-style: normal; font-size: 1.45em; line-height: 1; }
.kjt-you-big, .kjt-you-ft, .kjt-you-big2, .kjt-card-title, .kjj-hero-title { font-family: "KJT Naskh"; letter-spacing: 0; }
.kjt-you-kick, .kjt-pray-lab { letter-spacing: 0; }
'''
_AR_P = None


def arabic_look():
    """the size of the letters (a fifth larger in Arabic) and the Arabic letters; again when the language changes"""
    global _AR_P
    from .i18n import rtl
    try:
        disp = Gdk.Display.get_default(); st = Gtk.Settings.get_default()
        if _AR_P is None:
            _AR_P = Gtk.CssProvider(); _AR_P.load_from_data(AR_CSS.encode(), -1); _AR_P.dpi = st.get_property('gtk-xft-dpi')
            if _AR_P.dpi <= 0:
                _AR_P.dpi = 96 * 1024
        Gtk.StyleContext.remove_provider_for_display(disp, _AR_P)
        if rtl():
            Gtk.StyleContext.add_provider_for_display(disp, _AR_P, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION + 2)
        st.set_property('gtk-xft-dpi', int(_AR_P.dpi * (1.2 if rtl() else 1)))
    except Exception as e:
        print('letters:', e)


MAC = sys.platform == 'darwin'
WIN = sys.platform == 'win32'


def ctrl(s):
    """the shortcuts are written with Ctrl; a Mac has ⌘"""
    if MAC:
        from .mac import keys
        return keys(s)
    return s


class Window(Adw.ApplicationWindow):
    def __init__(self, app):
        super().__init__(application=app, title='KJT Bible Corner')
        self.set_size_request(340, 420)  # fits the smallest screens
        self.set_default_size(SET.get('w', 1200), SET.get('h', 820))
        if SET.get('max'):
            self.maximize()
        self.compact = False
        self.pages = {}
        self.side_buttons = []
        self.toasts = Adw.ToastOverlay()
        self.split = Adw.OverlaySplitView(min_sidebar_width=220, max_sidebar_width=260, sidebar_width_unit=Adw.LengthUnit.PX)
        self.toasts.set_child(self.split)
        from .audio import Audio
        self.audio = Audio(self)

        # the sidebar
        st = Adw.ToolbarView(); sh = Adw.HeaderBar(); st.add_top_bar(sh); st.add_css_class('kjt-side')   # 2.57: an opaque menu
        brand = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, valign=Gtk.Align.CENTER, tooltip_text=NAME_TM)   # 4.61: the full name, and whose it is
        bl = Gtk.Label(label=NAME_TM); bl.add_css_class('kjt-brand'); brand.append(bl)
        by = Gtk.Label(label=_('by Knowing Jesus Today'), ellipsize=Pango.EllipsizeMode.END); by.add_css_class('kjt-by'); brand.append(by)
        sh.set_title_widget(brand)
        self.menu_btn = Gtk.MenuButton(icon_name='kjt-more-symbolic', menu_model=self.make_menu(), tooltip_text=_('Menu'))
        sh.pack_end(self.menu_btn)
        # 2.10: light or dark, one click (the menu also has "Follow the computer")
        self.dark_btn = Gtk.Button(); self.dark_btn.add_css_class('flat'); self.dark_btn.connect('clicked', lambda *_: app.set_style('light' if Adw.StyleManager.get_default().get_dark() else 'dark'))
        sh.pack_start(self.dark_btn); self.dark_icon()
        Adw.StyleManager.get_default().connect('notify::dark', lambda *_: self.dark_icon())
        self.nav = Gtk.ListBox(selection_mode=Gtk.SelectionMode.SINGLE); self.nav.add_css_class('navigation-sidebar'); self.nav.add_css_class('kjt-nav')
        for n, (key, title, icon) in enumerate(PAGES):
            row = Gtk.ListBoxRow(); row.key = key
            b = Gtk.Box(spacing=12, margin_top=7, margin_bottom=7, margin_start=4)
            im = Gtk.Image(icon_name=icon); im.add_css_class('kjt-nav-icon'); b.append(im)
            row.lab = Gtk.Label(label=_(title), xalign=0, hexpand=True); b.append(row.lab); row.set_child(b); row.title = title; row.n = n
            if key == 'library':   # 2.27: while something downloads, how far it is
                self.dl_lab = Gtk.Label(css_classes=['caption', 'kjt-dl-badge'], visible=False, margin_end=6); b.append(self.dl_lab)
            row.set_tooltip_text(ctrl('%s (Ctrl+%d)') % (_(title), n + 1) if n < 9 else _(title))
            self.nav.append(row)
        self.nav.connect('row-activated', lambda _l, row: self.show(row.key, from_nav=True))
        sc = Gtk.ScrolledWindow(vexpand=True, hscrollbar_policy=Gtk.PolicyType.NEVER); sc.set_child(self.nav); st.set_content(sc)
        from .ui import resizable
        self.split.set_sidebar(resizable(self.split, st, 'nav', lo=180, hi=420))

        # the pages (each made the first time it is opened, so the app starts at once)
        self.stack = Gtk.Stack(transition_type=Gtk.StackTransitionType.CROSSFADE, transition_duration=120, vexpand=True, hhomogeneous=False, vhomogeneous=False)
        content = Gtk.Box(orientation=Gtk.Orientation.VERTICAL)
        # 4.41: as KJT Finance: a slim bar at the top when a new version is installed, with Restart (no pop-up)
        self.upd = Adw.Banner(revealed=False); self.upd.connect('button-clicked', lambda *_a: app.updater.restart() if getattr(app, 'updater', None) else None)
        content.append(self.upd); content.append(self.stack); content.append(self.audio)
        # 4.28: on a phone, the bottom bar: four buttons of your choice, and the menu (the logo) in the middle
        self.bnav = Gtk.Box(homogeneous=True, visible=False); self.bnav.add_css_class('kjt-bnav'); content.append(self.bnav)
        self.build_bnav()
        # 2.57: the pages stay inside their own column (the Settings boxes slid over the menu when scrolling)
        content.set_overflow(Gtk.Overflow.HIDDEN); self.stack.set_overflow(Gtk.Overflow.HIDDEN)
        self.split.set_content(content)
        self.set_content(self.toasts)

        # smaller windows and screens
        bp = Adw.Breakpoint.new(Adw.BreakpointCondition.parse('max-width: 820sp'))
        bp.add_setter(self.split, 'collapsed', True)
        self.add_breakpoint(bp)
        bp2 = Adw.Breakpoint.new(Adw.BreakpointCondition.parse('max-width: 620sp'))
        bp2.add_setter(self.split, 'collapsed', True)
        self.add_breakpoint(bp2)
        # the small-screen layout follows the room the pages really have (the window less the sidebar)
        self.connect('notify::default-width', lambda *_: GLib.idle_add(self.fit_layout))
        self.split.connect('notify::collapsed', lambda *_: GLib.idle_add(self.fit_layout))
        self.split.connect('notify::collapsed', self.side_buttons_shown)
        self.split.connect('notify::show-sidebar', lambda *_: GLib.idle_add(self.fit_layout))
        GLib.timeout_add(300, self.fit_layout)

        k = Gtk.ShortcutController(scope=Gtk.ShortcutScope.GLOBAL)
        for n, (key, _t, _i) in enumerate(PAGES[:9]):
            k.add_shortcut(Gtk.Shortcut.new(Gtk.ShortcutTrigger.parse_string(ctrl('<Control>%d') % (n + 1)), Gtk.CallbackAction.new(lambda *_a, key=key: (self.show(key), True)[1])))
        self.add_controller(k)

        self.connect('close-request', self.on_close)
        DL.listen(self.on_download)
        self.show('bible')
        GLib.idle_add(self.first_run)
        GLib.timeout_add(600, self.offer_continue)
        GLib.timeout_add(3000, self.check_copy)

    # the pages
    def page(self, key):
        if key not in self.pages:
            if key == 'today':
                from .today import TodayPage as P
            elif key == 'bible':
                from .bible import BiblePage as P
            elif key == 'fathers':
                from .fathers import FathersPage as P
            elif key == 'dict':
                from .dictionary import DictPage as P
            elif key == 'maps':
                from .maps import MapsPage as P
            elif key == 'atlas':
                from .atlas import AtlasPage as P
            elif key == 'alphabet':
                from .alphabet import AlphabetPage as P
            elif key == 'measures':
                from .measures import MeasuresPage as P
            elif key == 'measures-kids':
                from .measures import MeasuresKidsPage as P
            elif key == 'study':
                from .mystudy import StudyPage as P
            elif key == 'library':
                from .libhub import LibHub as P
            elif key == 'you':
                from .you import YouPage as P
            elif key == 'pray':
                from .pray import PrayPage as P
            elif key == 'church':
                from .church import ChurchPage as P
            elif key == 'fun':
                from .fun import FunPage as P
            elif key == 'helps':
                from .helps import HelpsPage as P
            elif key == 'settings':
                from .settings import SettingsPage as P
            else:
                from .libhub import LibHub as P
            p = P(self); self.pages[key] = p; self.stack.add_named(p, key)
            p.fresh = True
            if hasattr(p, 'set_compact'):
                p.set_compact(self.compact)
        return self.pages[key]

    bible = property(lambda self: self.page('bible'))
    maps = property(lambda self: self.page('maps'))
    dict = property(lambda self: self.page('dict'))
    today = property(lambda self: self.page('today'))
    fathers = property(lambda self: self.page('fathers'))
    study = property(lambda self: self.page('study'))
    library = property(lambda self: self.page('library'))
    downloads = property(lambda self: self.page('downloads'))

    NARROW = 800   # below this much room the pages use their small-screen layout

    def fit_layout(self):
        w = self.get_width() or self.get_default_size()[0]
        if w <= 0:
            return False
        room = w - (self.split.get_max_sidebar_width() if (self.split.get_show_sidebar() and not self.split.get_collapsed()) else 0)
        c = room < self.NARROW
        if c != self.compact:
            self.set_compact(c)
        return False

    def do_size_allocate(self, width, height, baseline):
        Adw.ApplicationWindow.do_size_allocate(self, width, height, baseline)
        if getattr(self, '_last_w', None) != width:
            self._last_w = width
            GLib.idle_add(self.fit_layout)

    def set_compact(self, c):
        self.compact = c
        self.bnav.set_visible(c); self.side_buttons_shown()
        for p in self.pages.values():
            if hasattr(p, 'set_compact'):
                p.set_compact(c)
        self.audio.set_compact(c)

    # helpers the pages use
    def sidebar_button(self, hb):
        b = icon_button('kjt-sidebar-symbolic', 'Show the menu', lambda: self.split.set_show_sidebar(not self.split.get_show_sidebar()))
        # 4.28: on a phone the bottom bar (with the menu in the middle) takes its place
        self.side_buttons.append(b); b.set_visible(self.split.get_collapsed() and not self.compact)
        hb.pack_start(b)
        return b

    def side_buttons_shown(self, *_a):
        for b in self.side_buttons:
            b.set_visible(self.split.get_collapsed() and not self.compact)

    # ---------- 4.28: the bottom bar on a phone: four buttons of your choice around the menu ----------
    NAV_CHOICES = [('bible', 'Read', 'kjt-bible-symbolic'), ('listen', 'Listen', 'kjt-listen-symbolic'), ('today', 'Today', 'kjt-today-symbolic'),
                   ('study', 'Study', 'kjt-study-symbolic'), ('dict', 'Dictionary', 'kjt-dict-symbolic'), ('maps', 'Maps', 'kjt-map-symbolic'),
                   ('fathers', 'Church Fathers', 'kjt-cross-symbolic'), ('pray', 'Prayer', 'kjt-pray-symbolic'), ('library', 'Library', 'kjt-library-symbolic'),
                   ('atlas', 'Living Atlas', 'kjt-map-symbolic'), ('alphabet', 'The alphabet', 'kjt-dict-symbolic'), ('measures', 'Measures and money', 'kjt-ruler-symbolic'), ('fun', 'Good Fun', 'kjt-fun-symbolic'), ('you', 'You Today', 'kjt-you-symbolic'),
                   ('church', 'Churches', 'kjt-church-symbolic')]
    NAV_DEFAULT = ['bible', 'listen', 'today', 'study']

    def nav_order(self):
        o = SET.get('nav') or self.NAV_DEFAULT
        keys = [c[0] for c in self.NAV_CHOICES]
        o = [k if k in keys else self.NAV_DEFAULT[i] for i, k in enumerate((list(o) + self.NAV_DEFAULT)[:4])]
        return o

    def build_bnav(self):
        bar = self.bnav
        while (c := bar.get_first_child()) is not None:
            bar.remove(c)
        self.bnav_items = {}
        order = self.nav_order(); choice = {c[0]: c for c in self.NAV_CHOICES}
        for i in range(5):
            if i == 2:
                b = Gtk.Button(tooltip_text=_('Menu')); b.add_css_class('flat'); b.add_css_class('kjt-bnav-logo')
                path = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'appicons', 'purple.png')
                im = Gtk.Image.new_from_file(path) if os.path.exists(path) else Gtk.Image(icon_name='kjt-cross-symbolic')
                im.set_pixel_size(44); b.set_child(im)
                b.connect('clicked', lambda *_a: self.open_menu())
            else:
                key, title, icon = choice[order[i if i < 2 else i - 1]]
                b = Gtk.Button(); b.add_css_class('flat'); b.add_css_class('kjt-bnav-b')
                col = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=1)
                col.append(Gtk.Image(icon_name=icon)); lb = Gtk.Label(label=_(title), ellipsize=Pango.EllipsizeMode.END, justify=Gtk.Justification.CENTER); lb.add_css_class('caption'); col.append(lb)
                b.set_child(col); b.set_tooltip_text(_(title))
                b.connect('clicked', lambda _b, k=key: self.nav_go(k))
                self.bnav_items[key] = b
            lp = Gtk.GestureLongPress(); lp.connect('pressed', lambda *_a: self.arrange_nav()); b.add_controller(lp)
            bar.append(b)
        self.mark_bnav()

    def nav_go(self, key):
        if key == 'listen':
            self.bible.listen(); return
        self.show(key)

    def mark_bnav(self):
        cur = self.stack.get_visible_child_name() if hasattr(self, 'stack') else ''
        for k, b in getattr(self, 'bnav_items', {}).items():
            (b.add_css_class if k == cur else b.remove_css_class)('kjt-bnav-on')

    def arrange_nav(self):
        """choose the four buttons of the bottom bar (the menu in the middle always stays)"""
        d = Adw.Dialog(title=_('Bottom bar'), content_width=360)
        tv = Adw.ToolbarView(); tv.add_top_bar(Adw.HeaderBar()); d.set_child(tv)
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12, margin_top=12, margin_bottom=18, margin_start=18, margin_end=18)
        box.append(Gtk.Label(label=_('Choose its four buttons'), xalign=0, wrap=True, css_classes=['dim-label']))
        g = Adw.PreferencesGroup(); box.append(g)
        names = [_(c[1]) for c in self.NAV_CHOICES]; keys = [c[0] for c in self.NAV_CHOICES]
        order = self.nav_order(); rows = []
        for i, slot in enumerate(('First button', 'Second button', 'Fourth button', 'Fifth button')):
            r = Adw.ComboRow(title=_(slot), model=Gtk.StringList.new(names)); r.set_selected(keys.index(order[i])); g.add(r); rows.append(r)
        def changed(row, _p):
            i = rows.index(row); pick = keys[row.get_selected()]; o = self.nav_order()
            if pick == o[i]:
                return
            if pick in o:   # already in the bar: the two swap places
                j = o.index(pick); o[j] = o[i]; rows[j].handler_block(rows[j]._h); rows[j].set_selected(keys.index(o[j])); rows[j].handler_unblock(rows[j]._h)
            o[i] = pick; SET.set('nav', o); self.build_bnav()
        for r in rows:
            r._h = r.connect('notify::selected', changed)
        reset = Gtk.Button(label=_('As at first'), halign=Gtk.Align.START); reset.add_css_class('flat')
        def do_reset(*_a):
            SET.set('nav', list(self.NAV_DEFAULT)); self.build_bnav(); d.close()
        reset.connect('clicked', do_reset); box.append(reset)
        tv.set_content(box); d.present(self)

    def open_menu(self):
        """the menu (the logo in the middle of the bottom bar): the tools of the chapter you read, then every page"""
        d = Adw.Dialog(title=_('Menu'), content_width=420, content_height=620)
        tv = Adw.ToolbarView(); tv.add_top_bar(Adw.HeaderBar()); d.set_child(tv)
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12, margin_top=6, margin_bottom=18, margin_start=16, margin_end=16)
        def badge(icon, size=34):   # 4.41: the icon in a small round tinted badge
            im = Gtk.Image(icon_name=icon, pixel_size=int(size * 0.5), halign=Gtk.Align.CENTER, valign=Gtk.Align.CENTER); im.add_css_class('kjt-badge')
            im.set_size_request(size, size); return im
        def tile(icon, label, fn, close=True):
            b = Gtk.Button(); b.add_css_class('flat'); b.add_css_class('kjt-menu-tile')
            col = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=3, margin_top=4, margin_bottom=4)
            col.append(badge(icon)); lb = Gtk.Label(label=label, wrap=True, justify=Gtk.Justification.CENTER, lines=2, ellipsize=Pango.EllipsizeMode.END); lb.add_css_class('caption'); col.append(lb)
            b.set_child(col)
            b.connect('clicked', lambda *_a: ((d.close() if close else None), fn()))
            return b
        def head(t):
            h = Gtk.Label(label=t, xalign=0, margin_start=4, margin_top=4, ellipsize=Pango.EllipsizeMode.END); h.add_css_class('heading'); h.add_css_class('accent'); return h
        if self.stack.get_visible_child_name() == 'bible':
            bp = self.bible
            box.append(head(_('This chapter') + ' · ' + bp.where.get_label()))
            fb = Gtk.FlowBox(selection_mode=Gtk.SelectionMode.NONE, min_children_per_line=4, max_children_per_line=5, homogeneous=True, row_spacing=0, column_spacing=0)
            fb.add_css_class('kjt-menu-tools')
            for icon, label, fn in bp.chapter_tools():
                fb.append(tile(icon, label if label.startswith('A') and len(label) == 2 else _(label), fn, close=not label.startswith('A') or len(label) != 2))
            box.append(fb)
            sw = Adw.PreferencesGroup()
            for key, label, default in (('cont', 'Continuous reading', False), ('pics', 'Pictures beside the text', True), ('fathers_marks', 'Mark verses with commentary', True)):
                r = Adw.SwitchRow(title=_(label)); r.set_active(SET.get(key) is True if not default else SET.get(key) is not False)
                r.connect('notify::active', lambda row, _p, k=key: bp.set_option(k, row.get_active())); sw.add(r)
            box.append(sw)
        # 4.41: every page as compact rows (icon, title, ›) in a few groups, as in Settings, not a grid of boxes
        P = {k: (t, i) for k, t, i in PAGES}
        groups = (('Read and learn', ('bible', 'study', 'you', 'fathers', 'dict', 'maps', 'atlas', 'alphabet', 'measures', 'library')),
                  ('Pray and rest', ('today', 'pray', 'helps', 'fun', 'church')),
                  ('This app', ('settings', 'nav')))
        for gt, keys in groups:
            box.append(head(_(gt)))
            lb = Gtk.ListBox(selection_mode=Gtk.SelectionMode.NONE); lb.add_css_class('boxed-list')
            for k in keys:
                if k == 'nav':
                    t, i, fn = 'Bottom bar', 'kjt-settings-symbolic', self.arrange_nav
                elif k in P:
                    t, i = P[k]; fn = (lambda k=k: self.show(k))
                else:
                    continue
                r = Adw.ActionRow(title=_(t), activatable=True); r.add_prefix(badge(i, 32)); r.add_suffix(Gtk.Image(icon_name='go-next-symbolic'))
                r.connect('activated', lambda *_a, fn=fn: (d.close(), fn())); lb.append(r)
            box.append(lb)
        sc = Gtk.ScrolledWindow(vexpand=True, hscrollbar_policy=Gtk.PolicyType.NEVER); sc.set_child(box)
        tv.set_content(sc); d.present(self)

    def toast(self, text, undo=None):
        t = Adw.Toast(title=GLib.markup_escape_text(text), timeout=5 if undo else 3)
        if undo:
            t.set_button_label(_('Undo'))
            t.connect('button-clicked', lambda *_: undo())
        self.toasts.add_toast(t)

    def show(self, key, from_nav=False):
        if key == 'downloads':   # 2.27: what was the Offline library is the Library's "On This Device"
            self.show('library', from_nav)
            L = self.page('library'); L.nav.pop_to_tag('home'); L.open_device(); return
        # 2.32: a page that cannot open says why (before, nothing happened); the details go to Report a problem
        try:
            page = self.page(key)
            self.stack.set_visible_child_name(key)
            self.mark_bnav()
            SET.set('page', key)
            if key == 'settings':
                page.sec = None   # 4.40: Settings opens on its list of groups
            if getattr(page, 'fresh', False) or key in ('study', 'library', 'settings', 'today', 'you', 'pray', 'fun', 'church', 'helps'):
                page.fresh = False
                if hasattr(page, 'refresh'):
                    page.refresh()
                if key in ('today', 'bible'):
                    page.show()
        except Exception as e:
            import traceback
            from .core import log_problem
            log_problem('page %s: %s' % (key, traceback.format_exc()[-280:]))
            self.page_failed(key, e)
        if not from_nav:
            for row in self.nav:
                if getattr(row, 'key', None) == key:
                    self.nav.select_row(row); break
        if self.split.get_collapsed():
            self.split.set_show_sidebar(False)

    def page_failed(self, key, e):
        sp = self.stack.get_child_by_name('failed')
        if sp is None:
            sp = Adw.StatusPage(icon_name='dialog-warning-symbolic'); self.stack.add_named(sp, 'failed')
            bx = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12, halign=Gtk.Align.CENTER)
            b = Gtk.Button(label=_('Report a problem')); b.add_css_class('pill'); b.add_css_class('suggested-action')
            b.connect('clicked', lambda *_a: self.get_application().activate_action('report', None)); bx.append(b)
            sp.set_child(bx)
        sp.set_title(_('This page could not open'))
        sp.set_description(GLib.markup_escape_text('%s: %s' % (type(e).__name__, e))[:400])
        self.stack.set_visible_child_name('failed')
        self.pages.pop(key, None) if key in self.pages and self.stack.get_child_by_name(key) is None else None

    def code_for(self, name):
        """'Exodus', '1 Chronicles', 'JHN' or a name in any language -> book code"""
        n = re.sub(r'\s+', ' ', name or '').strip()
        if re.fullmatch(r'[1-4A-Z]{3}', n.upper()) and len(n) == 3:
            return canon(n)
        i = STORE.kv('info') or {}
        for lg, books in (i.get('books') or {}).items():
            for code, nm in books.items():
                if nm.casefold() == n.casefold():
                    return code
        for tr in STORE.bibles():
            for code, nm in STORE.books(tr):
                if nm.casefold() == n.casefold():
                    return canon(code)
        return canon(n)

    def open_passage(self, book, ch, v=0, tr=None, v2=0, kjv=False):
        """kjv (4.68): the numbers are those of the King James Bible, as in every link: Psalm 23 is Psalm 22 in the Russian Bible"""
        code = self.code_for(book)
        b = self.bible
        if tr and tr in STORE.bibles() and tr != b.tr:
            b.tr = tr; SET.set('tr', tr)
        self.show('bible')
        if not STORE.find_book(b.tr, code):
            other = next((t for t in STORE.bibles() if STORE.find_book(t, code)), None)
            if other:
                b.tr = other; SET.set('tr', other)
        ch, v, v2 = int(ch), int(v or 0), int(v2 or 0)
        if kjv:
            from .commentary import vmap
            c1, a = vmap(b.tr, code, ch, max(1, v)); c2, z = vmap(b.tr, code, ch, max(v, v2)) if v2 else (c1, 0)
            ch, v, v2 = c1, (a if v else 0), (z if c2 == c1 else 0)
        b.open_ref(code, ch, v, v2)

    def open_dict(self, i):
        self.show('dict')
        if not self.dict.open_id(i):
            self.toast(_('Not in the Bible Dictionary yet'))

    def show_on_map(self, pid):
        if pid:
            self.show('maps'); self.maps.show_place(pid)

    def map_chapter(self, book, ch):
        self.show('maps'); self.maps.show_chapter(book, ch)

    def open_link(self, href):
        if not href:
            return
        if href.startswith('library:'):
            self.show('library'); self.library.open_href(href); return
        if href.startswith('sword-ref:'):
            from .library import osis_ref
            r = osis_ref(href[10:])
            if r:
                self.open_passage(*r)
            return
        v = verse_link(href)
        if v:
            self.open_passage(v[0], v[1], v[2], kjv='/kjva/' in href); return
        m = re.search(r'#kd:([\w-]+)', href) or re.match(r'kd:([\w-]+)', href)
        if m:
            self.open_dict(m.group(1)); return
        m = re.search(r'bible-dictionary/?\?(?:.*&)?(?:kd|e|entry)=([\w-]+)', href)
        if m:
            self.open_dict(m.group(1)); return
        if href.startswith('#'):
            return
        url = href if re.match(r'https?://', href) else SITE + ('' if href.startswith('/') else '/') + href
        Gtk.UriLauncher.new(url).launch(self, None, None, None)

    def dark_icon(self):
        d = Adw.StyleManager.get_default().get_dark()
        self.dark_btn.set_icon_name('weather-clear-symbolic' if d else 'weather-clear-night-symbolic')
        self.dark_btn.set_tooltip_text(_('Light') if d else _('Dark'))
        # the Bible's colours are drawn for light or dark: draw it again
        b = getattr(self, 'pages', {}).get('bible')
        if b is not None and getattr(b, 'book', None):
            try:
                b.show(keep=True)
            except Exception:
                pass

    @staticmethod
    def make_menu():
        # 2.8: SimpleX first to talk to us; the Android app beside this one; the daily post for the website's administrators
        menu = Gio.Menu()
        talk = Gio.Menu(); talk.append(_('Talk to us on SimpleX'), 'app.simplex'); talk.append(_('The Android app (KJT Bible Corner)'), 'app.android'); menu.append_section(None, talk)
        look = Gio.Menu(); look.append(_('Follow the computer'), 'app.style::auto'); look.append(_('Light'), 'app.style::light'); look.append(_('Dark'), 'app.style::dark')
        menu.append_section(_('Appearance'), look)
        # 2.13: the pages of the site that the Android app has in its menu (opened on the website, in your browser)
        site = Gio.Menu()
        for key, title in (('kjt', 'KJT Website'),):
            site.append(_(title) + ' ↗', 'app.page::' + key)
        menu.append_section(_('On the website'), site)
        more = Gio.Menu(); (more.append(_('Close to the background'), 'app.hide') if SET.get('bg_keep') else None); more.append(_('Look for an update'), 'app.update'); more.append(_('Report a problem'), 'app.report'); more.append(_('Daily verse post (administrators)'), 'app.dpost'); more.append(_('Keyboard shortcuts'), 'app.keys'); more.append(_('About KJT Bible Corner'), 'app.about'); menu.append_section(None, more)
        return menu

    def language_changed(self):
        from .dictionary import forget
        forget()
        # 2.8: the menus in the new language at once (the pages: rebuild, below)
        self.menu_btn.set_menu_model(self.make_menu()); self.menu_btn.set_tooltip_text(_('Menu'))
        r = self.nav.get_first_child()
        while r:
            if hasattr(r, 'lab'):
                r.lab.set_label(_(r.title)); r.set_tooltip_text(ctrl('%s (Ctrl+%d)') % (_(r.title), r.n + 1))
            r = r.get_next_sibling()
        # 2.18: right to left for Arabic, at once; and every page in the new language with one press
        from .i18n import rtl
        Gtk.Widget.set_default_direction(Gtk.TextDirection.RTL if rtl() else Gtk.TextDirection.LTR); arabic_look()
        if MAC:
            from .mac import window_buttons; window_buttons()
        # 4.49: everything at once, with no restart: the bottom bar, the player and every page are made again
        GLib.timeout_add(120, self.rebuild)
        from .trans import first
        first(self)

    def rebuild(self):
        cur = self.stack.get_visible_child_name() or 'bible'
        sec = getattr(self.pages.get('settings'), 'sec', None)
        self.stack.set_transition_type(Gtk.StackTransitionType.NONE)
        old = list(self.pages.items()); self.pages = {}; self.side_buttons = []
        for k, p in old:
            try:
                p.set_visible(False)
            except Exception:
                pass
            if p.get_parent() is self.stack:
                self.stack.remove(p)
        sp = self.stack.get_child_by_name('failed')
        if sp is not None:
            self.stack.remove(sp)
        self.build_bnav(); self.audio.relabel()
        self.show(cur if cur != 'failed' else 'bible')
        if cur == 'settings' and sec:
            self.pages['settings'].open(sec)
        self.stack.set_transition_type(Gtk.StackTransitionType.CROSSFADE)
        self.side_buttons_shown(); self.mark_bnav()
        return False

    def restart(self):
        """opens the app again (same window size and place in the Bible: they are kept as always)"""
        if MAC or WIN:
            from .update import own
            own.reopen = True; self.get_application().really_quit(); return
        try:
            self.close()
        except Exception:
            pass
        os.execv(sys.executable, [sys.executable] + sys.argv)

    def check_copy(self):
        """2.28: a copy of the app that is not the one kept up to date (an old test build, branch "master") says so,
        with the one line that removes it (the data stays: it belongs to the app, not to the copy)"""
        try:
            br = ''
            for line in open('/.flatpak-info'):
                if line.startswith('branch='):
                    br = line.strip().split('=', 1)[1]
            if not br or br == 'stable':
                return False
        except Exception:
            return False
        cmd = 'flatpak uninstall --user -y today.knowingjesus.KJT//%s; flatpak make-current --user today.knowingjesus.KJT stable' % br
        d = Adw.AlertDialog(heading=_('This is an old copy of the app'),
                            body=_('This copy does not receive updates. Your bookmarks, notes and reading stay: they belong to the app, not to this copy. Close the app, paste this line in a terminal, then restart the computer:') + '\n\n' + cmd)
        d.add_response('copy', _('Copy the line')); d.add_response('ok', _('Later'))
        d.connect('response', lambda _d, r: r == 'copy' and self.get_clipboard().set(cmd))
        d.present(self)
        return False

    def offer_continue(self):
        """a small bubble: back to the very verse where you stopped reading"""
        p = SET.get('place')
        if not p or not have_data() or not STORE.find_book(p.get('tr', ''), p.get('book', '')):
            return False
        b = self.bible
        if p['book'] == b.book and p['ch'] == b.ch and p.get('v', 1) <= 2:
            return False
        # 2.33: the same chapter (the usual case): go straight back to the verse where you stopped, no question
        if p['book'] == b.book and p['ch'] == b.ch and p['tr'] == b.tr:
            b.scroll_to_verse(p.get('v', 1), tries=40, at=30)   # (where it is measured: it stays the same verse each time)
            return False
        t = Adw.Toast(title=GLib.markup_escape_text(_('Continue reading where you left off') + ref_fix(': %s %d:%d' % (b.code_name(p['book'], p['tr']), p['ch'], p.get('v', 1)), tr=p['tr'])), timeout=10, button_label=_('Continue'))
        def go(*_):
            if p['tr'] != b.tr:
                b.tr = p['tr']; SET.set('tr', p['tr'])
            self.show('bible'); b.go(p['book'], p['ch'], 0); b.scroll_to_verse(p.get('v', 1))
        t.connect('button-clicked', go)
        self.toasts.add_toast(t)
        return False

    # starting and stopping
    def first_run(self):
        # 2.48: the offline pack: the Bibles, the dictionary, the maps, the Church Fathers, Today with God and more are
        # inside the app, so nothing needs the internet, even now; the reader shows the Bible as soon as it is in
        from . import pack
        if pack.present():
            def ready():
                try:
                    if not self.bible.tr or not STORE.find_book(self.bible.tr, self.bible.book or 'JHN'):
                        self.bible.tr = DEFAULT_BIBLES.get(lang(), 'eng-kjv') if DEFAULT_BIBLES.get(lang(), 'eng-kjv') in STORE.bibles() else (STORE.bibles() or ['eng-kjv'])[0]
                    self.bible.go(self.bible.book or 'JHN', self.bible.ch or 1, 0)
                except Exception:
                    pass
            pack.start(lang(), ready)
            self.background()
            return False
        if have_data():
            self.background()
            return False
        d = Adw.AlertDialog(heading=_('Welcome to KJT Bible Corner').replace(NAME, NAME_TM),
                            body=_('The app keeps the Holy Bible, the Church Fathers, the Bible Dictionary and the Bible Maps on this computer, so you can read them without the internet. Choose your languages:'))
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=4)
        flow = Gtk.FlowBox(selection_mode=Gtk.SelectionMode.NONE, max_children_per_line=3, min_children_per_line=2, column_spacing=6)
        checks = {}
        from .settings import by_name, flag
        for l in by_name():   # 4.75: with the flags; the list scrolls
            cb = Gtk.CheckButton(active=(l == 'en')); bx = Gtk.Box(spacing=8, margin_top=4, margin_bottom=4); bx.append(flag(l)); bx.append(Gtk.Label(label=LANG_NAMES[l], xalign=0)); cb.set_child(bx); checks[l] = cb; flow.append(cb)
        sw = Gtk.ScrolledWindow(hscrollbar_policy=Gtk.PolicyType.NEVER, propagate_natural_height=True, max_content_height=300); sw.set_child(flow); box.append(sw)
        allr = Gtk.CheckButton(active=True, margin_top=8); allr.set_child(Gtk.Label(label=_('Also the Church Fathers\' writings and commentary (about 60 MB)'), wrap=True, xalign=0))   # 2.38: wraps on a phone
        allr.get_last_child().set_wrap(True) if isinstance(allr.get_last_child(), Gtk.Label) else None
        box.append(allr)
        d.set_extra_child(box)
        d.add_response('later', 'Later'); d.add_response('go', 'Download'); d.set_response_appearance('go', Adw.ResponseAppearance.SUGGESTED)
        def resp(_d, res):
            if res != 'go':
                return
            langs = list(dict.fromkeys(('zh' if l == 'zh-hant' else l) for l, cb in checks.items() if cb.get_active())) or ['en']
            if checks['zh-hant'].get_active() != checks['zh'].get_active():   # 4.80: which Chinese letters
                from . import zh
                zh.chosen('zh-hant' if checks['zh-hant'].get_active() else 'zh'); zh.refresh()
            # the app's language stays the computer's own; the other languages are only downloaded
            if not NET.online():
                self.toast(_('Downloading needs the internet. Choose Downloads when you are online.')); return
            DL.start(default_plan(langs, allr.get_active())); self.welcome_dl = True
            self.show('downloads')
        d.connect('response', resp); d.present(self)
        return False

    def on_download(self, dl):
        try:
            from .libhub import overall
            self.dl_lab.set_visible(dl.busy); self.dl_lab.set_label('⬇ %d%%' % int(100 * overall(dl)))
            self.dl_lab.set_tooltip_text(_('Downloading') + ': ' + dl.what)
            if dl.busy and all(j.offline for j in dl.jobs if j.state == 'running') and any(j.state == 'running' for j in dl.jobs):
                self.dl_lab.set_tooltip_text(_('Waiting for the internet…'))
        except Exception:
            pass
        # 4.50: the computer or Linux phone does not go to sleep in the middle of a download
        app = self.get_application()
        try:
            if app and dl.busy and not getattr(self, 'awake', 0):
                self.awake = app.inhibit(self, Gtk.ApplicationInhibitFlags.SUSPEND, _('Downloading')) if not (MAC or WIN) else __import__('kjt.update', fromlist=['x']).own.stay_awake(True) or 1
            elif app and not dl.busy and getattr(self, 'awake', 0):
                app.uninhibit(self.awake) if not (MAC or WIN) else __import__('kjt.update', fromlist=['x']).own.stay_awake(False); self.awake = 0
        except Exception:
            pass
        if dl.busy:
            return
        if app and getattr(app, 'dl_hidden', False):   # the window was closed meanwhile: it ends quietly
            app.dl_hidden = False
            if not self.get_visible():
                n = Gio.Notification.new('KJT Bible Corner')
                n.set_body(_('Everything is kept on this computer') if not dl.errors else _('Downloaded, with %d problems: try again later') % dl.errors)
                try:
                    app.send_notification('dl', n)
                except Exception:
                    pass
                if not SET.get('bg_keep'):
                    GLib.timeout_add(1500, lambda: (app.really_quit() if not self.get_visible() and not DL.busy else None, False)[1])
                return
        for k, p in self.pages.items():
            p.fresh = True
        cur = self.stack.get_visible_child_name()
        if cur and cur != 'library':
            self.show(cur)
        if not dl.stop:
            self.toast(_('Everything is kept on this computer') if not dl.errors else _('Downloaded, with %d problems: try again later') % dl.errors)
        if cur == 'library' and have_data() and getattr(self, 'welcome_dl', False) and not SET.get('welcomed'):
            SET.set('welcomed', 1); self.show('today')

    def background(self):
        GLib.timeout_add_seconds(3, lambda: (DL.resume(), False)[1])   # 4.50: what was cut off goes on
        """now and then: what the website offers, Today with God, and your study"""
        def tick():
            if NET.online():
                def fin(_):
                    if (STORE.kv('info') or {}).get('user'):
                        STUDY.sync()
                        from .journey import JOURNEY   # 2.28: the reading journey too (it was only when the Study Journey page opened)
                        JOURNEY.sync()
                        from .church import fav_sync   # 2.29: My churches too (it was only when Churches near me first opened)
                        fav_sync()
                    if 'today' in self.pages:
                        self.today.refresh()
                    self.fill_gaps()
                run_bg(lambda: info(refresh=True), fin)
                self.notices()
            return True
        GLib.timeout_add_seconds(2, lambda: (tick(), False)[1])
        GLib.timeout_add_seconds(600, tick)

    def fill_gaps(self):
        """2.47: once each time the app starts: the King James Version's deuterocanonical books (the Maccabees, Tobit, Wisdom…)
        when they are missing, and the Bible Dictionary and the maps (the people and places under each chapter)"""
        if getattr(self, 'gaps_done', False):
            return
        self.gaps_done = True
        from .downloads import DL
        from .core import read_file
        plan = {}
        if 'eng-kjv' in STORE.bibles() and not STORE.chapters('eng-kjv', '1MA'):
            plan['bibles'] = ['eng-kjv']
        if STORE.bibles() and (not read_file('maps/places.json') or not read_file('dictionary/people.json')):
            plan['dict'] = [lang()]; plan['maps'] = True
        elif STORE.bibles() and not read_file('dictionary/names.json'):
            plan['dict'] = [lang()]   # 4.38: the meanings of the names and the new people
        if plan:
            DL.start(plan)

    def notices(self):
        """2.40: as on Android: New Prayer Request and news from KJT Bible Corner, as notifications (about every half hour
        while the app runs, also in the background; Settings > Notifications turns them off). Nothing about you is sent."""
        import time
        if SET.get('n_news') is False or time.time() - float(SET.get('n_at') or 0) < 1500:
            return
        SET.set('n_at', time.time())
        since = SET.get('n_since'); first = since is None

        def done(r):
            if isinstance(r, Exception) or not isinstance(r, dict) or not r.get('success'):
                return
            d = r.get('data') or {}
            app = self.get_application()
            if not first and app:
                for o in (d.get('notices') or [])[:5]:
                    url = o.get('url') or ''
                    target = 'pray' if 'kjt_go=pray' in url else (url or 'today')
                    n = Gio.Notification.new(o.get('title') or 'KJT Bible Corner')
                    n.set_body(o.get('text') or '')
                    n.set_default_action_and_target('app.notice', GLib.Variant('s', target))
                    if target == 'pray':
                        n.add_button_with_target('🙏 ' + _('Pray'), 'app.notice', GLib.Variant('s', 'pray'))
                    try:
                        app.send_notification('notice-%s' % o.get('id', 0), n)
                    except Exception:
                        pass
            SET.set('n_since', max(int(d.get('last') or 0), 0))
        run_bg(lambda: NET.ajax('kjtb_app_notices', since=-1 if first else int(since), lang=lang()), done)

    def on_close(self, *_a):
        if not self.is_maximized():
            w, h = self.get_default_size(); SET.set('w', w); SET.set('h', h)
        SET.set('max', self.is_maximized())
        # 2.22: keep running in the background (Settings): the window hides; the tray icon or the app opens it again
        app = self.get_application()
        if SET.get('bg_keep') and app and not getattr(app, 'quitting', False):
            app.to_background(self); return True
        if DL.busy and app and not getattr(app, 'quitting', False):   # 4.50: closed in the middle of a download: it goes on, then the app ends
            try:
                self.audio.stop()
            except Exception:
                pass
            app.dl_hidden = True; self.set_visible(False)
            if not getattr(app, 'held', False):
                app.hold(); app.held = True
            n = Gio.Notification.new('KJT Bible Corner'); n.set_body(_('The downloads go on in the background'))
            try:
                app.send_notification('dl', n)
            except Exception:
                pass
            return True
        return False


SIMPLEX = 'https://smp17.simplex.im/g#AiHuYaIlklw4qpYJXYIUbpX4_foaHUezMaHI4vNyAlw'   # the KJT group (as on the website)


class App(Adw.Application):
    def __init__(self):
        super().__init__(application_id=APP_ID, flags=Gio.ApplicationFlags.HANDLES_OPEN)
        GLib.set_application_name('KJT Bible Corner')
        for name, fn, keys in (('about', self.about, None), ('keys', self.keys, ['<Ctrl>question']), ('quit', lambda *_: self.really_quit(), ['<Ctrl>q']), ('hide', lambda *_: self.to_background(), None),
                               ('simplex', lambda *_: self.open_uri(SIMPLEX), None), ('android', lambda *_: self.open_uri('https://biblecorner.com/app'), None),
                               ('dpost', lambda *_: __import__('kjt.dpost', fromlist=['open_post']).open_post(self.props.active_window), None)):
            a = Gio.SimpleAction.new(name, None); a.connect('activate', fn); self.add_action(a)
            if keys:
                self.set_accels_for_action('app.' + name, [ctrl(k) for k in keys])
        a = Gio.SimpleAction.new('page', GLib.VariantType.new('s')); a.connect('activate', lambda _a, v: self.open_page(v.get_string())); self.add_action(a)
        a = Gio.SimpleAction.new('report', None); a.connect('activate', lambda *_: self.report()); self.add_action(a)
        # 4.34: the app updates itself from inside (as KJT Finance does): quietly, then a Restart button
        from .update import Updater
        self.updater = Updater(self)
        a = Gio.SimpleAction.new('update', None); a.connect('activate', lambda *_: self.updater.look()); self.add_action(a)
        a = Gio.SimpleAction.new('notice', GLib.VariantType.new('s')); a.connect('activate', lambda _a, v: self.open_notice(v.get_string())); self.add_action(a)

    def open_notice(self, target):
        """2.40: a notification was clicked: the Prayer page (or the page it names) in the app, or its link"""
        if target.startswith('http'):
            self.open_uri(target); return
        self.activate()
        w = self.props.active_window or (self.get_windows()[0] if self.get_windows() else None)
        if w:
            w.set_visible(True); w.present()
            try:
                w.show(target)
            except Exception:
                pass

    def open_page(self, key):
        if key in ('you', 'pray', 'fun', 'church') and self.props.active_window:
            self.props.active_window.show(key); return       # 2.15: these are in the app now
        from .core import STORE
        pages = (STORE.kv('info') or {}).get('pages') or {}
        fallback = {'pray': 'https://knowingjesus.today/prayer/', 'you': 'https://knowingjesus.today/how-are-you-today/',
                    'fun': 'https://knowingjesus.today/fun-and-games/', 'church': 'https://knowingjesus.today/', 'kjt': 'https://knowingjesus.today/'}
        self.open_uri(pages.get(key) or fallback.get(key, 'https://knowingjesus.today/'))

    def report(self):
        """2.13: Report a problem, as in the Android app: only what you write and a few details (no name, no e-mail)"""
        import platform, threading
        from .core import NET, DATA, lang
        win = self.props.active_window
        try:
            osname = platform.freedesktop_os_release().get('PRETTY_NAME', '')
        except Exception:
            osname = platform.system()
        log = ''
        try:
            with open(os.path.join(DATA, 'problems.log'), errors='replace') as f:
                log = f.read()[-1500:]
        except Exception:
            pass
        info = '%s app %s · %s · %s: %s%s' % ('Mac' if MAC else 'Windows' if WIN else 'Linux', VERSION, 'macOS ' + platform.mac_ver()[0] + ' ' + platform.machine() if MAC else platform.platform() if WIN else osname, _('Language'), lang(), ('\n' + log) if log.strip() else '')
        d = Adw.AlertDialog(heading=_('Report a problem'), body=_('Tell us what went wrong, and what you were doing just before. No name, email or account is sent: only what you write and the details below.'))
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        tv = Gtk.TextView(wrap_mode=Gtk.WrapMode.WORD_CHAR, height_request=120, top_margin=6, left_margin=6, right_margin=6); tv.add_css_class('card')
        box.append(tv)
        ex = Gtk.Expander(label=_('Details sent with it')); ex.set_child(Gtk.Label(label=info, wrap=True, xalign=0, selectable=True, css_classes=['caption', 'dim-label'])); box.append(ex)
        d.set_extra_child(box)
        d.add_response('cancel', _('Cancel')); d.add_response('send', _('Send')); d.set_response_appearance('send', Adw.ResponseAppearance.SUGGESTED)
        def resp(_d, r):
            if r != 'send':
                return
            b = tv.get_buffer(); msg = b.get_text(b.get_start_iter(), b.get_end_iter(), False).strip()
            if not msg:
                win.toast(_('Please write a few words first.')); return
            def work():
                return NET.ajax('kjtb_app_report', {'msg': msg, 'info': info})
            def done(r):
                win.toast(('✓ ' + _('Thank you! Your report was sent.')) if isinstance(r, dict) and r.get('success') else _('Could not send. Please try again later.'))
            run_bg(work, done)
        d.connect('response', resp); d.present(win)

    def do_startup(self):
        Adw.Application.do_startup(self)
        # 2.42: the icon colour choice is gone on Linux: a chosen icon (a menu entry of the user's own, in
        # ~/.local/share/applications) is taken away, so the app shows its usual icon. Done while the app may still
        # write there; a later version no longer asks for that access.
        try:
            from .settings import set_icon
            if not SET.get('icon_cleaned'):
                set_icon('purple'); SET.set('icon_cleaned', 1)
        except Exception:
            pass
        # 2.18: Arabic reads from right to left: the whole app is laid out that way
        from .i18n import rtl, rtlcss
        Gtk.Widget.set_default_direction(Gtk.TextDirection.RTL if rtl() else Gtk.TextDirection.LTR); arabic_look()
        disp = Gdk.Display.get_default()
        # 4.62: GTK crashes right to left (Arabic) when the phone or computer asks for no window buttons with an empty text; ':' means the same
        gs = Gtk.Settings.get_for_display(disp)
        if gs.get_property('gtk-decoration-layout') == '':
            gs.set_property('gtk-decoration-layout', ':')
        if MAC:
            from .mac import look; look(gs)
        if WIN:
            from .win import look; look(gs)
        Gtk.IconTheme.get_for_display(disp).add_search_path(os.path.join(os.path.dirname(__file__), 'icons'))
        from .journey import CSS as JCSS, CSS_DARK as JDARK   # 2.11: Bible Study Journey
        p = Gtk.CssProvider(); p.load_from_data(rtlcss(CSS + JCSS).encode(), -1)
        Gtk.StyleContext.add_provider_for_display(disp, p, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION)
        dark = Gtk.CssProvider(); dark.load_from_data(rtlcss(DARK + JDARK).encode(), -1)
        sm = Adw.StyleManager.get_default()
        def scheme(*_):
            if sm.get_dark():
                Gtk.StyleContext.add_provider_for_display(disp, dark, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION + 1)
            else:
                Gtk.StyleContext.remove_provider_for_display(disp, dark)
        sm.connect('notify::dark', scheme); scheme()
        from . import paper; paper.apply()   # 2.18: the reading page
        # 2.10: Appearance: follow the computer, light or dark (kept)
        st = SET.get('style') or 'auto'
        a = Gio.SimpleAction.new_stateful('style', GLib.VariantType.new('s'), GLib.Variant('s', st))
        a.connect('change-state', lambda act, v: self.set_style(v.get_string()))
        self.add_action(a); self.style_action = a; self.set_style(st)

    def set_style(self, st):
        st = st if st in ('auto', 'light', 'dark') else 'auto'
        SET.set('style', st); self.style_action.set_state(GLib.Variant('s', st))
        Adw.StyleManager.get_default().set_color_scheme({'auto': Adw.ColorScheme.DEFAULT, 'light': Adw.ColorScheme.FORCE_LIGHT, 'dark': Adw.ColorScheme.FORCE_DARK}[st])

    def do_activate(self):
        ws = self.get_windows()
        if ws and not ws[0].get_visible():
            self.show_window(); return
        w = self.props.active_window or (ws[0] if ws else None) or Window(self)
        w.present()
        from .trans import first
        first(w)

    # 2.42: running in the background, asked of the desktop (the Background portal) instead of an icon in the tray
    def ask_background(self, done=None):
        """asks once whether the app may keep running without a window; done(True/False). Where the desktop has no such
        question (some phone shells), the app simply keeps running, as before."""
        done = done or (lambda ok: None)
        if SET.get('bg_allowed'):
            done(True); return
        try:
            bus = Gio.bus_get_sync(Gio.BusType.SESSION, None)
            sender = bus.get_unique_name()[1:].replace('.', '_')
        except Exception:
            done(True); return
        tok = 'kjtbg%d' % GLib.random_int_range(1, 1 << 30)
        path = '/org/freedesktop/portal/desktop/request/%s/%s' % (sender, tok)
        state = {'sub': 0, 'over': False}
        def finish(ok):
            if state['over']:
                return
            state['over'] = True
            if state['sub']:
                bus.signal_unsubscribe(state['sub'])
            if ok:
                SET.set('bg_allowed', 1)
            done(ok)
        def response(_c, _s, _p, _i, _n, params):
            code, res = params.unpack()
            finish(code == 0 and bool(res.get('background', True)))
        state['sub'] = bus.signal_subscribe('org.freedesktop.portal.Desktop', 'org.freedesktop.portal.Request', 'Response', path, None, Gio.DBusSignalFlags.NONE, response)
        opts = {'handle_token': GLib.Variant('s', tok), 'reason': GLib.Variant('s', _('To keep bringing notifications (like a new prayer request) after its window is closed.')),
                'autostart': GLib.Variant('b', False), 'dbus-activatable': GLib.Variant('b', False)}
        def called(b, res):
            try:
                b.call_finish(res)
            except Exception:
                finish(True)   # no Background portal here: keep running as before
        bus.call('org.freedesktop.portal.Desktop', '/org/freedesktop/portal/desktop', 'org.freedesktop.portal.Background', 'RequestBackground',
                 GLib.Variant('(sa{sv})', ('', opts)), None, Gio.DBusCallFlags.NONE, 60000, None, called)

    def to_background(self, w=None):
        w = w or self.props.active_window or (self.get_windows() or [None])[0]
        if not w:
            return
        if not SET.get('bg_keep'):
            w.close(); return
        if not SET.get('bg_allowed'):
            self.ask_background()
        w.set_visible(False)
        if not getattr(self, 'held', False):
            self.hold(); self.held = True
        if not SET.get('bg_told'):
            SET.set('bg_told', 1)
            n = Gio.Notification.new(_('KJT Bible Corner is still running'))
            n.set_body(ctrl(_('Open it again from your list of apps. To close it fully, choose Quit (Ctrl+Q).')))
            try:
                self.send_notification('bg', n)
            except Exception:
                pass

    def show_window(self):
        if getattr(self, 'updater', None) and self.updater.came_back():   # 4.66: a new version was installed meanwhile: that one opens
            return
        ws = self.get_windows()
        w = ws[0] if ws else Window(self)
        w.set_visible(True); w.present()
        if getattr(self, 'held', False):
            self.release(); self.held = False

    def really_quit(self):
        self.quitting = True
        for w in self.get_windows():
            try:
                w.on_close()
            except Exception:
                pass
        if getattr(self, 'held', False):
            self.release(); self.held = False
        self.quit()

    def do_open(self, files, n, hint):
        self.do_activate()

    def about(self, *_a):
        d = Adw.AboutDialog(application_name=NAME_TM, application_icon=APP_ID, version=VERSION, website='https://knowingjesus.today',
                            comments=_('The Holy Bible, the Church Fathers, the Bible Dictionary and the Bible Maps, kept on your computer: the Orthodox faith, to know Jesus today.')
                            + '\n\n' + _('The real app comes only from knowingjesus.today and github.com/BibleCorner-KJT.')
                            + '\n\n' + _('The code is free for everybody (GNU GPL). The KJT names, the name of the app and its icon belong to us: a changed copy must use its own name and icon.'),
                            copyright='© 2026 The KJT team, Knowing Jesus Today', license_type=Gtk.License.GPL_2_0)
        d.set_developer_name(_('by Knowing Jesus Today'))
        d.add_credit_section('Places', ['OpenBible.info Bible Geocoding Data (CC BY 4.0)'])
        d.add_credit_section('Maps', ['Natural Earth (public domain)'])
        d.add_link('Talk to us on SimpleX', SIMPLEX)
        d.add_link('The Android app (KJT Bible Corner)', 'https://biblecorner.com/app')
        try:   # 4.61: everyone whose work is in the app (NOTICE)
            for p in ('/app/share/licenses/today.knowingjesus.KJT/NOTICE', os.path.join(os.path.dirname(__file__), '..', '..', 'NOTICE'), os.path.join(os.path.dirname(__file__), '..', 'NOTICE')):
                if os.path.exists(p):
                    with open(p, encoding='utf-8') as f:
                        d.add_legal_section(_('Licence and credits'), None, Gtk.License.CUSTOM, GLib.markup_escape_text(f.read()))
                    break
        except Exception:
            pass
        d.add_link('Source code', 'https://github.com/BibleCorner-KJT/biblecorner-linux')
        d.add_credit_section('Library', ['CrossWire Bible Society https://crosswire.org', 'AndBible https://andbible.org', 'PySword versification tables (MIT)'])
        d.present(self.props.active_window)

    def open_uri(self, uri):
        Gtk.UriLauncher.new(uri).launch(self.props.active_window, None, None, None)

    def keys(self, *_a):
        d = Adw.AlertDialog(heading=_('Keyboard shortcuts'),
                            body=ctrl(_('Ctrl+1 … Ctrl+9   the pages\n↑ ↓  Page Up/Down  Space   scroll the chapter\n← →   previous and next chapter\nCtrl+F   search the Bible\nShift+click   choose several verses\nCtrl+click   add a verse to the choice\nEsc   clear the choice\nCtrl+Q   quit')))
        d.add_response('ok', 'OK'); d.present(self.props.active_window)


def main():
    # if the app ever freezes, where it was stuck is written here (to send it, so it can be put right)
    import faulthandler
    from .core import DATA
    try:
        log = open(os.path.join(DATA, 'problems.log'), 'a')
        faulthandler.enable(file=log)
        faulthandler.dump_traceback_later(60, repeat=False, file=log, exit=False)
        def alive():
            faulthandler.cancel_dump_traceback_later(); faulthandler.dump_traceback_later(60, repeat=False, file=log, exit=False)
            return True
        GLib.timeout_add_seconds(20, alive)
    except Exception:
        pass
    from . import crossfont   # 4.29: every ☦ drawn with our own, right cross
    crossfont.install()
    from . import zh   # 4.80: Traditional Chinese
    zh.install()
    # 4.34: opened again after an update: the old version first closes (else this one would only show its window)
    try:
        w = float(os.environ.pop('KJT_WAIT_START', '0') or 0)
        if w > 0:
            import time; time.sleep(min(w, 10))
    except Exception:
        pass
    if MAC or WIN:
        from .update import own as mac
        if mac.put_in_place():   # a version fetched last time, not yet in its place: that one opens
            if MAC:
                mac.open_again()
            return 0   # (on Windows the installer opens it)
        if WIN:
            mac.started()
        r = App().run(sys.argv)
        if not mac.put_in_place() and WIN and mac.reopen or MAC and mac.reopen:
            mac.open_again()
        return r
    return App().run(sys.argv)
