# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""Settings (language, appearance, app icon, reading, listening).
2.27: what was the Offline library here is in the Library: "On This Device" (libhub.py)."""
import json, os, shutil
from gi.repository import Gtk, Adw, GLib
from . import zh
from .core import STORE, SET, NET, LANGS, LANG_NAMES, DEFAULT_BIBLES, FILES, DATA, info, lang, read_file, run_bg
from .i18n import _
from .downloads import DL, default_plan


def size_of(path):
    t = 0
    for root, _, files in os.walk(path):
        for f in files:
            try:
                t += os.path.getsize(os.path.join(root, f))
            except OSError:
                pass
    return t


def mb(n):
    return '%.0f MB' % (n / 1e6) if n > 1e6 else '%.0f KB' % (n / 1e3)


def book_title(code, tr):
    try:
        from .core import book_name
        return book_name(code, tr=tr) or code
    except Exception:
        return code


def by_name():
    """Latin letters first (A to Z), then Greek, Cyrillic, Arabic and the others: the same order as on the website"""
    return sorted(LANGS + ['zh-hant'], key=lambda l: LANG_NAMES[l])   # 4.80: Chinese in both kinds of letters


def flag(l):
    p = Gtk.Picture.new_for_filename(os.path.join(os.path.dirname(__file__), 'flags', l + '.png'))
    p.set_can_shrink(True); p.set_size_request(30, 22); p.set_halign(Gtk.Align.CENTER); p.set_valign(Gtk.Align.CENTER)
    return p


def lang_grid(win, chosen):
    """4.75: every language with its flag, in a grid that scrolls"""
    dlg = Adw.Dialog(title=_('Language'), content_width=620, content_height=560)
    tv = Adw.ToolbarView(); tv.add_top_bar(Adw.HeaderBar())
    fb = Gtk.FlowBox(selection_mode=Gtk.SelectionMode.NONE, min_children_per_line=2, max_children_per_line=3, homogeneous=True, column_spacing=6, row_spacing=6, valign=Gtk.Align.START, margin_top=6, margin_bottom=18, margin_start=12, margin_end=12)
    for l in by_name():
        box = Gtk.Box(spacing=10, margin_top=6, margin_bottom=6); box.append(flag(l))
        box.append(Gtk.Label(label=LANG_NAMES[l], xalign=0, wrap=True, max_width_chars=12, halign=Gtk.Align.START))
        b = Gtk.Button(child=box)
        if l == zh.pick():
            b.add_css_class('suggested-action'); b.update_property([Gtk.AccessibleProperty.DESCRIPTION], [_('Language')])
        b.connect('clicked', lambda _b, l=l: (dlg.close(), chosen(l)))
        fb.append(b); fb.get_last_child().set_focusable(False)
    sc = Gtk.ScrolledWindow(vexpand=True, hscrollbar_policy=Gtk.PolicyType.NEVER); sc.set_child(fb)
    tv.set_content(sc); dlg.set_child(tv); dlg.present(win)


class SettingsPage(Gtk.Box):
    """2.18: every setting in one place"""
    def __init__(self, win):
        super().__init__(orientation=Gtk.Orientation.VERTICAL)
        self.win = win
        tv = Adw.ToolbarView(); tv.set_vexpand(True); self.append(tv)
        hb = Adw.HeaderBar(); tv.add_top_bar(hb); win.sidebar_button(hb)
        self.title = Adw.WindowTitle(title=_('Settings')); hb.set_title_widget(self.title)
        # 4.40: as KJT Finance: a short list of groups; each opens on its own page, Back returns to the list
        self.back_btn = Gtk.Button(icon_name='go-previous-symbolic', tooltip_text=_('Settings'), visible=False)
        self.back_btn.connect('clicked', lambda *_a: self.open(None)); hb.pack_start(self.back_btn)
        self.page = Adw.PreferencesPage(); self.page.set_overflow(Gtk.Overflow.HIDDEN); tv.set_content(self.page); self.set_overflow(Gtk.Overflow.HIDDEN)
        self.groups = []
        self.sec = None
        self._sec = None   # the group the next built PreferencesGroups belong to
        kc = Gtk.EventControllerKey(); kc.connect('key-pressed', lambda c, kv, code, st: kv == 0xff1b and self.back()); self.add_controller(kc)   # Escape

    GROUPS = [('language', 'preferences-desktop-locale-symbolic', 'Language', 'The language of the app; Bibles in any language'),
              ('account', 'avatar-default-symbolic', 'Account and sync', 'My account, my avatar and other accounts'),
              ('look', 'applications-graphics-symbolic', 'Appearance', 'Light or dark, the reading page'),
              ('reading', 'accessories-dictionary-symbolic', 'Reading', 'Study Pad colours, words of Christ in red, bottom bar'),
              ('listening', 'audio-headphones-symbolic', 'Listening', 'Keep listening, follow along'),
              ('notifications', 'preferences-system-notifications-symbolic', 'Notifications', 'Prayer requests, running in the background'),
              ('updates', 'software-update-available-symbolic', 'Updates', 'Version and updates'),
              ('help', 'help-browser-symbolic', 'Help', 'Report a problem, the connection, On This Device'),
              ('about', 'help-about-symbolic', 'About', 'About the app')]

    def open(self, sec):
        self.sec = sec
        self.refresh()
        try:
            self.page.scroll_to_top()
        except Exception:
            pass

    def back(self):
        """Back (Escape, the phone's back gesture): from a group to the list"""
        if self.sec:
            self.open(None); return True
        return False

    def add(self, g):
        if self.sec is None or self._sec != self.sec:
            return
        self.page.add(g); self.groups.append(g)

    def menu_list(self):
        g = Adw.PreferencesGroup()
        for key, icon, title, sub in self.GROUPS:
            if key == 'updates':
                sub = __import__('kjt.main', fromlist=['VERSION']).VERSION + '  ·  ' + status(self.win)
            r = Adw.ActionRow(title=_(title), subtitle=_(sub) if key != 'updates' else sub, activatable=True)
            r.add_prefix(Gtk.Image(icon_name=icon)); r.add_suffix(Gtk.Image(icon_name='go-next-symbolic'))
            r.connect('activated', lambda *_a, k=key: self.open(k)); g.add(r)
        self.page.add(g); self.groups.append(g)

    def switch(self, g, title, sub, key, default=True, after=None):
        row = Adw.SwitchRow(title=_(title), subtitle=_(sub) if sub else '')
        v = SET.get(key); row.set_active(default if v is None else bool(v))
        def ch(r, _p):
            SET.set(key, r.get_active())
            if after:
                after()
        row.connect('notify::active', ch); g.add(row)

    def refresh(self):
        for g in self.groups:
            self.page.remove(g)
        self.groups = []
        self.back_btn.set_visible(self.sec is not None)
        self.title.set_title(_('Settings') if self.sec is None else _(next((x[2] for x in self.GROUPS if x[0] == self.sec), 'Settings')))
        if self.sec is None:
            return self.menu_list()
        # 4.61: about: the icon with a small ™ beside it (never inside the icon), the name, and where the real app comes from
        self._sec = 'about'
        if self.sec == 'about':
            from .main import VERSION, NAME, NAME_TM
            g = Adw.PreferencesGroup()
            card = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10, margin_top=16, margin_bottom=16, margin_start=16, margin_end=16)
            top = Gtk.Box(spacing=3)
            pic = Gtk.Picture.new_for_filename(os.path.join(os.path.dirname(__file__), 'appicons', 'purple.png')); pic.set_size_request(64, 64); pic.set_can_shrink(True); pic.set_valign(Gtk.Align.START); pic.set_halign(Gtk.Align.START); top.append(pic)
            top.append(Gtk.Label(label='\u2122', valign=Gtk.Align.START, margin_end=10, css_classes=['caption', 'dim-label']))
            nm = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, valign=Gtk.Align.CENTER, hexpand=True)
            nm.append(Gtk.Label(label=NAME_TM, xalign=0, wrap=True, css_classes=['title-3'])); nm.append(Gtk.Label(label='\u2066' + VERSION + '\u2069', xalign=0, css_classes=['dim-label']))
            nm.append(Gtk.Label(label=_('by Knowing Jesus Today'), xalign=0, css_classes=['dim-label'])); top.append(nm); card.append(top)
            card.append(Gtk.Label(label=_('The real app comes only from knowingjesus.today and github.com/BibleCorner-KJT.'), xalign=0, wrap=True, selectable=True, can_focus=False))
            card.append(Gtk.Label(label=_('The code is free for everybody (GNU GPL). The KJT names, the name of the app and its icon belong to us: a changed copy must use its own name and icon.'), xalign=0, wrap=True, css_classes=['dim-label']))
            row = Adw.PreferencesRow(activatable=False); row.set_child(card); g.add(row)
            from . import trans
            for lab, fn in (*(((_('About this translation'), lambda *_a: trans.about(self.win)),) if trans.on() else ()), (_('Website') + ': knowingjesus.today', lambda *_a: Gtk.Application.get_default().open_uri('https://knowingjesus.today/')),
                            (_('Free and open source'), lambda *_a: Gtk.Application.get_default().open_uri('https://github.com/BibleCorner-KJT/biblecorner-linux')),
                            (_('Licence and credits'), lambda *_a: Gtk.Application.get_default().about())):
                r = Adw.ActionRow(title=lab, activatable=True); r.add_suffix(Gtk.Image(icon_name='go-next-symbolic')); r.connect('activated', fn); g.add(r)
            self.add(g)
        # language
        self._sec = 'language'
        g = Adw.PreferencesGroup(title=_('Language'), description=_('The language of the Bible Dictionary, the Bible Maps and Today with God. Your Bibles can be in any language.'))
        # 4.75: the languages as a grid with their flags
        dd = Adw.ActionRow(title=_('Language'), subtitle=LANG_NAMES.get(zh.pick(), 'English'), activatable=True)
        dd.add_prefix(flag(zh.pick())); dd.add_suffix(Gtk.Image(icon_name='go-next-symbolic'))
        def changed(l):
            if l == zh.pick():
                return
            same = l.startswith('zh') and lang() == 'zh'; l = zh.chosen(l)
            if same:   # 4.80: only the letters change
                zh.refresh(); SET.set('lang', 'zh'); SET.set('lang_chosen', 1); self.win.language_changed(); return
            from .commentary import follow
            follow(lang(), l)
            SET.set('lang', l); SET.set('lang_chosen', 1); zh.refresh()
            need = {'bibles': [] if STORE.find_book(DEFAULT_BIBLES.get(l, ''), 'JHN') else [DEFAULT_BIBLES[l]], 'dict': [l], 'maps': True, 'today': [l]}
            if NET.online():
                DL.start(need)
            self.win.language_changed()
        dd.connect('activated', lambda *_a: lang_grid(self.win, changed))
        g.add(dd)
        from . import trans
        if trans.on():   # 4.84
            r = Adw.ActionRow(title=_('About this translation'), activatable=True); r.add_prefix(Gtk.Image(icon_name='help-about-symbolic')); r.add_suffix(Gtk.Image(icon_name='go-next-symbolic')); r.connect('activated', lambda *_a: trans.about(self.win)); g.add(r)
        self.add(g)
        # 2.24: accounts and avatar (in Study Journey, where the account is)
        self._sec = 'account'
        g = Adw.PreferencesGroup(title=_('Accounts on this computer'))
        r = Adw.ActionRow(title=_('My account, my avatar and other accounts'), activatable=True); r.add_prefix(Gtk.Image(icon_name='avatar-default-symbolic')); r.add_suffix(Gtk.Image(icon_name='go-next-symbolic'))
        r.connect('activated', lambda *_a: self.win.show('study')); g.add(r); self.add(g)
        # appearance
        self._sec = 'look'
        g = Adw.PreferencesGroup(title=_('Appearance'))
        looks = [('auto', 'Follow the computer'), ('light', 'Light'), ('dark', 'Dark')]
        cur = SET.get('style') or 'auto'
        lr = Adw.ComboRow(title=_('Light or dark'), model=Gtk.StringList.new([_(x[1]) for x in looks]))
        lr.set_selected([x[0] for x in looks].index(cur) if cur in [x[0] for x in looks] else 0)
        lr.connect('notify::selected', lambda r, _p: self.win.get_application().set_style(looks[r.get_selected()][0]))
        g.add(lr); self.add(g)
        # 2.42: no icon colour choice on Linux any more: it needed write access to your files (GNOME Software showed
        # "Potentially unsafe" because of it). The app always has its usual purple icon; Android keeps the choice.
        # 2.18: the reading page: paper colours that are easy on the eyes
        from . import paper
        g = Adw.PreferencesGroup(title=_('Reading page'), description=_('Dark letters on a warm, paper-like page are the clearest and the easiest on the eyes for long reading. Candlelight is only for a dark room.'))
        first = None; cur = paper.current()
        def pick(btn, k):
            if not btn.get_active():
                return
            SET.set('paper', k); paper.apply()
            for key in ('bible', 'fathers'):
                pg = getattr(self.win, 'pages', {}).get(key)
                if pg is not None and hasattr(pg, 'repaint'):
                    pg.repaint()
        for k in paper.ORDER:
            r = Adw.ActionRow(title=_(paper.NAMES[k]), subtitle=_(paper.TIPS[k]))
            r.add_prefix(paper.swatch(k))
            ck = Gtk.CheckButton(valign=Gtk.Align.CENTER, active=(k == cur))
            if first is None:
                first = ck
            else:
                ck.set_group(first)
            ck.connect('toggled', pick, k); r.add_suffix(ck); r.set_activatable_widget(ck); g.add(r)
        self.add(g)
        # reading
        self._sec = 'reading'
        g = Adw.PreferencesGroup(title=_('Reading'))
        rd = lambda: self.win.page('bible').show(keep=True) if 'bible' in getattr(self.win, 'pages', {}) else None
        self.switch(g, 'Colour verses by their Study Pads', '', 'pad_colours', True, rd)
        self.switch(g, 'Vowel marks in Arabic', 'Show the vowel marks (tashkeel) in the Arabic Bible. Without them the text is lighter.', 'ar_marks', True, rd)   # 4.48
        self.switch(g, 'The words of Christ in red', 'In the King James Version', 'red', True, rd)
        self.switch(g, 'Continuous reading', 'The next chapter follows as you scroll', 'cont', False, rd)
        self.switch(g, 'Pictures beside the text', 'A small map of the places and the icons of the people of each chapter', 'pics', True, rd)
        self.switch(g, 'Mark verses with commentary', 'A small ☦ beside each verse the Church Fathers speak of. Tap it to read them.', 'fathers_marks', True, rd)   # 4.64
        # 4.28: the bottom bar on a phone screen
        r = Adw.ActionRow(title=_('Bottom bar'), subtitle=_('Choose its four buttons'), activatable=True)
        r.add_suffix(Gtk.Image(icon_name='go-next-symbolic')); r.connect('activated', lambda *_a: self.win.arrange_nav()); g.add(r)
        self.add(g)
        # listening
        self._sec = 'listening'
        g = Adw.PreferencesGroup(title=_('Listening'))
        au = lambda: (self.win.audio.follow_sw.set_active(SET.get('audio_follow') is not False), self.win.audio.keep_sw.set_active(SET.get('audio_keep') is not False)) if getattr(self.win, 'audio', None) else None
        self.switch(g, 'Follow along', 'The verse being read glows, and the chapter scrolls with it', 'audio_follow', True, au)
        r = Adw.ActionRow(title=_('Download audio Bibles'), subtitle=_('Listen without the internet'), activatable=True); r.add_prefix(Gtk.Image(icon_name='kjt-download-symbolic')); r.add_suffix(Gtk.Image(icon_name='go-next-symbolic'))
        r.connect('activated', lambda *_a: (self.win.show('library'), self.win.library.open_cat('audio', 'get'))); g.add(r)   # 4.48
        self.switch(g, 'Keep listening', 'Go on to the next chapter by itself', 'audio_keep', True, au)
        self.add(g)
        # 2.22: closing the window
        self._sec = 'notifications'
        g = Adw.PreferencesGroup(title=_('When the window is closed'))
        def bg():
            app = self.win.get_application()
            self.win.menu_btn.set_menu_model(self.win.make_menu())
            if SET.get('bg_keep'):
                # 2.42: the desktop is asked (once) to let the app run without a window: no tray icon any more
                def said(ok):
                    if not ok:
                        SET.set('bg_keep', False); self.win.menu_btn.set_menu_model(self.win.make_menu())
                        self.win.toast(_('Your computer did not allow KJT Bible Corner to run in the background.'))
                        self.refresh()
                app.ask_background(said)
        self.switch(g, 'Notifications', 'When someone asks for prayer (🙏 New Prayer Request), and now and then news from KJT Bible Corner. Checked about every half hour while the app runs.', 'n_news', True)
        self.switch(g, 'Keep running in the background', 'Closing the window hides it: the app keeps running, so notifications still come. Your computer asks you once to allow it. Open the app again from your list of apps; on GNOME it is also under Background Apps in the top-right menu. Quit closes it fully (Ctrl+Q).', 'bg_keep', False, bg)
        self.add(g)
        # 4.34: updates, from inside the app; 4.40: quietly, as KJT Finance: the new version opens next time
        self._sec = 'updates'
        g = Adw.PreferencesGroup()
        st = Adw.ActionRow(title=_('This version') + ': ' + __import__('kjt.main', fromlist=['VERSION']).VERSION, subtitle=GLib.markup_escape_text(status(self.win)))
        g.add(st)
        up = getattr(self.win.get_application(), 'updater', None)
        if up is not None and getattr(up, 'ready', False):
            rb = Gtk.Button(label=_('Restart now'), valign=Gtk.Align.CENTER, css_classes=['suggested-action', 'pill'])
            rb.connect('clicked', lambda *_a: up.restart()); st.add_suffix(rb)
        self.switch(g, 'Update the app by itself', 'A new version is installed quietly; it opens the next time you start the app. Your Bibles, notes and reading stay.', 'auto_update', True)
        r = Adw.ActionRow(title=_('Look for an update'), activatable=True)
        r.add_suffix(Gtk.Image(icon_name='view-refresh-symbolic'))
        r.connect('activated', lambda *_a: self.win.get_application().activate_action('update', None)); g.add(r)
        self.add(g)
        # the rest
        self._sec = 'help'
        g = Adw.PreferencesGroup(title=_('Help'))
        r = Adw.ActionRow(title=_('Report a problem'), activatable=True); r.add_suffix(Gtk.Image(icon_name='go-next-symbolic'))
        r.connect('activated', lambda *_a: self.win.get_application().activate_action('report', None)); g.add(r)
        # 2.29: when the app says it is offline but the internet works, this shows why
        cr = Adw.ActionRow(title=_('Check the connection to the website'), subtitle=_('If the app says you are offline while the internet works'), activatable=True)
        cr.add_suffix(Gtk.Image(icon_name='network-wireless-symbolic'))
        def check(*_a):
            cr.set_subtitle(_('Checking…'))
            def work():
                NET.retry(); return NET.reach(timeout=15), getattr(NET, 'why', '')
            def done(res):
                ok, why = res if isinstance(res, tuple) else (False, str(res))
                cr.set_subtitle(_('The website can be reached. Everything that needs the internet works again.') if ok
                                else _('The website could not be reached:') + ' ' + (why or '?'))
            run_bg(work, done)
        cr.connect('activated', check); g.add(cr)
        r = Adw.ActionRow(title=_('On This Device'), subtitle=_('Everything downloaded, in the Library'), activatable=True); r.add_suffix(Gtk.Image(icon_name='go-next-symbolic'))
        r.connect('activated', lambda *_a: self.win.show('downloads')); g.add(r)
        self.add(g)


def status(win):
    """4.40: where the updates are, in one short line"""
    up = getattr(win.get_application(), 'updater', None) if win else None
    if up is not None and getattr(up, 'ready', False):
        v = up.version
        return _('KJT Bible Corner %s is installed: it opens the next time you start the app') % (v or '')
    if up is not None and getattr(up, 'busy', False):
        return _('Looking for an update…')
    if up is not None and getattr(up, 'how', '') == 'failed':   # 4.66: said plainly, with the reason
        return _('The update could not be installed. Please try again later.') + (' (' + up.why + ')' if up.why else '')
    return _('Up to date') if getattr(up, 'how', '') == 'none' else ''


ICONS = [('purple', 'Purple'), ('navy', 'Navy blue'), ('black', 'Black'), ('green', 'Green'), ('wine', 'Wine red')]
APP_ID = 'today.knowingjesus.KJT'


def _apps_dir():
    return os.path.join(os.environ.get('XDG_DATA_HOME_HOST') or os.path.expanduser('~/.local/share'), 'applications')


def current_icon():
    p = os.path.join(_apps_dir(), APP_ID + '.desktop')
    try:
        for line in open(p, encoding='utf-8'):
            if line.startswith('Icon=') and 'kjt-icon-' in line:
                return line.strip().rsplit('kjt-icon-', 1)[1].split('.')[0]
    except OSError:
        pass
    return 'purple'


def set_icon(name):
    """the usual (purple) icon is the app's own; another one is a small menu entry of the user's own, in
    ~/.local/share/applications, that shows the chosen picture (taken away again for the usual one)"""
    d = _apps_dir(); desk = os.path.join(d, APP_ID + '.desktop')
    for f in os.listdir(d) if os.path.isdir(d) else []:
        if f.startswith('kjt-icon-') and f.endswith('.png'):
            try: os.remove(os.path.join(d, f))
            except OSError: pass
    if name == 'purple':
        try: os.remove(desk)
        except OSError: pass
        return True
    src = os.path.join(os.path.dirname(__file__), 'appicons', name + '.png')
    if not os.path.exists(src):
        return False
    os.makedirs(d, exist_ok=True)
    pic = os.path.join(d, 'kjt-icon-%s.png' % name)
    shutil.copyfile(src, pic)
    base = '/app/share/applications/%s.desktop' % APP_ID
    try:
        text = open(base, encoding='utf-8').read()
    except OSError:
        text = '[Desktop Entry]\nType=Application\nName=KJT Bible Corner\nExec=kjt\nIcon=x\nCategories=Education;Literature;\nStartupNotify=true\n'
    out = []
    for line in text.splitlines():
        if line.startswith('Exec='):
            line = 'Exec=flatpak run %s' % APP_ID
        elif line.startswith('Icon='):
            line = 'Icon=' + pic
        out.append(line)
    if not any(l.startswith('Icon=') for l in out):
        out.append('Icon=' + pic)
    out.append('X-Flatpak=' + APP_ID)
    with open(desk, 'w', encoding='utf-8') as f:
        f.write('\n'.join(out) + '\n')
    return True


def icon_group():
    g = Adw.PreferencesGroup(title=_('App icon'), description=_('The icon of the app in your list of apps and on the dock.'))
    flow = Gtk.FlowBox(selection_mode=Gtk.SelectionMode.NONE, max_children_per_line=5, min_children_per_line=2, column_spacing=8, row_spacing=8, homogeneous=True)
    note = Gtk.Label(xalign=0, wrap=True, css_classes=['caption', 'dim-label'], margin_top=6)
    cur = current_icon(); btns = []
    for key, label in ICONS:
        b = Gtk.ToggleButton(active=key == cur, group=btns[0] if btns else None); b.add_css_class('flat')
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=4, margin_top=4, margin_bottom=4)
        pic = Gtk.Picture.new_for_filename(os.path.join(os.path.dirname(__file__), 'appicons', key + '.png'))
        pic.set_size_request(64, 64); pic.set_can_shrink(True); box.append(pic)
        box.append(Gtk.Label(label=_(label) + (' · ' + _('usual') if key == 'purple' else ''), css_classes=['caption']))
        b.set_child(box); btns.append(b); flow.append(b)
        def chose(bt, key=key):
            if not bt.get_active():
                return
            try:
                ok = set_icon(key)
            except OSError:
                ok = False
            note.set_label(_('The new icon shows in a moment (open the list of apps again).') if ok else _('The icon could not be changed here.'))
        b.connect('toggled', chose)
    wrap = Gtk.Box(orientation=Gtk.Orientation.VERTICAL); wrap.append(flow); wrap.append(note)
    g.add(wrap)
    return g
