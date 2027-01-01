# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""Good Fun (4.81): all the Bible games, real games of this app: no web page, nothing to download; only playing with a
friend online needs the internet. The games themselves are in games/ (one program, the same in the Android app)."""
import os
from gi.repository import Gtk, Adw, Pango
from .core import STORE, SET, lang
from .i18n import _
from . import native

MEDAL = ('', '🥉', '🥈', '🥇')
GROUPS = (
    ('Bible puzzles', ('sudoku', 'seek', 'crossword', 'whoami', 'memory', 'books', 'timeline', 'verse')),
    ('With a friend or the computer', ('chess', 'checkers', 'c4', 'ttt', 'mancala', 'tavli', 'morris', 'words', 'journey', 'duel', 'hunt', 'sudokurace', 'xwrace', 'seekrace', 'verserace', 'whoami2')),
    ('Explore and play', ('sail', 'tower', 'paul', 'icons', 'manna', 'jonah', 'twobytwo', 'solitaire', 'puzzle', 'diff', 'measures')))


def lbl(text, *classes, wrap=True, xalign=0):
    l = Gtk.Label(label=text, wrap=wrap, xalign=xalign, wrap_mode=Pango.WrapMode.WORD_CHAR)
    for c in classes:
        l.add_css_class(c)
    return l


def art(gid, icon, size=58):
    p = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'gameart', gid + '.svg')
    if os.path.exists(p):
        try:
            pic = Gtk.Picture.new_for_filename(p); pic.set_size_request(size, size); pic.set_can_shrink(True)
            pic.set_content_fit(Gtk.ContentFit.CONTAIN); pic.set_valign(Gtk.Align.CENTER)
            return pic
        except Exception:
            pass
    return lbl(icon, 'kjt-you-emo', wrap=False)


def games():
    return {g.id: g for g in native.engine().kg_Games.all}


def medal(gid):
    v = STORE.kv('kg_trophy.' + gid)
    try:
        return max(0, min(3, int(v or 0)))
    except ValueError:
        return 0


class FunPage(Gtk.Box):
    def __init__(self, win):
        super().__init__(orientation=Gtk.Orientation.VERTICAL)
        self.win = win; self.full = False; self.game = None; self.lang = lang()
        native.take_over()
        tv = self.tv = Adw.ToolbarView(vexpand=True); self.append(tv)
        hb = Adw.HeaderBar(); tv.add_top_bar(hb); win.sidebar_button(hb); self.hb = hb
        self.title = Gtk.Label(label=_('Good Fun')); self.title.add_css_class('heading'); hb.set_title_widget(self.title)
        self.snd = Gtk.ToggleButton(tooltip_text=_('Sounds')); self.snd.add_css_class('flat'); self.snd.set_active(SET.get('fun_sound') is not False); self.sound_icon()
        self.snd.connect('toggled', self.sound); hb.pack_end(self.snd)
        self.box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=14, margin_top=16, margin_bottom=30, margin_start=14, margin_end=14)
        c = Adw.Clamp(maximum_size=980); c.set_child(self.box)
        self.sc = Gtk.ScrolledWindow(vexpand=True, hscrollbar_policy=Gtk.PolicyType.NEVER); self.sc.set_child(c)
        self.view = native.View(win, on_play=self.whole, on_close=self.closed)
        self.st = Gtk.Stack(vexpand=True, transition_type=Gtk.StackTransitionType.CROSSFADE); self.st.add_named(self.sc, 'hub'); self.st.add_named(self.view, 'game'); tv.set_content(self.st)
        self.connect('unmap', lambda *_a: self.leave())
        self.hub()

    def sound_icon(self):
        self.snd.set_icon_name('audio-volume-high-symbolic' if self.snd.get_active() else 'audio-volume-muted-symbolic')

    def sound(self, b):
        SET.set('fun_sound', b.get_active()); self.sound_icon()

    def refresh(self):
        if self.game is None and self.lang != lang():
            self.lang = lang(); self.title.set_label(_('Good Fun')); self.hub()

    def hub(self):
        while self.box.get_first_child():
            self.box.remove(self.box.get_first_child())
        G = games(); ids = [i for _t, l in GROUPS for i in l]; n = [sum(1 for i in ids if medal(i) == m) for m in range(4)]
        hero = Gtk.Box(orientation=Gtk.Orientation.VERTICAL); hero.add_css_class('kjt-you-hero')
        inner = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=6, margin_top=16, margin_bottom=16, margin_start=20, margin_end=20); hero.append(inner)
        inner.append(lbl('🎲 ' + _('For the whole family').upper(), 'kjt-you-kick')); inner.append(lbl(_('Bible games and puzzles'), 'kjt-you-big'))
        inner.append(lbl('🏆 ' + _('My trophies:') + '  🥇 %d  🥈 %d  🥉 %d' % (n[3], n[2], n[1]), 'kjt-you-sub')); self.box.append(hero)
        for title, l in GROUPS:
            self.box.append(lbl(_(title), 'kjt-you-big2'))
            fb = Gtk.FlowBox(selection_mode=Gtk.SelectionMode.NONE, homogeneous=True, min_children_per_line=1, max_children_per_line=3, column_spacing=10, row_spacing=10, valign=Gtk.Align.START)
            for gid in l:
                g = G.get(gid)
                name, blurb, icon = (g.name, g.blurb, g.icon) if g else ('How big? How long? How heavy?', 'Measures in the Bible: guess, then find out', '📏')
                if g and g.langs and lang() not in g.langs:
                    continue
                w = native.words(lang()); t = lambda s: w.get(s) or _(s)
                b = Gtk.Button(); b.add_css_class('kjt-you-feel')
                row = Gtk.Box(spacing=12, margin_top=8, margin_bottom=8, margin_start=6, margin_end=6); row.append(art(gid, icon))
                col = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2, hexpand=True)
                a = lbl(t(name) + ('  ' + MEDAL[medal(gid)] if medal(gid) else ''), 'kjt-you-ft'); a.set_max_width_chars(20); col.append(a)
                s = lbl(t(blurb), 'kjt-you-fs'); s.set_lines(2); s.set_ellipsize(Pango.EllipsizeMode.END); s.set_max_width_chars(24); col.append(s)
                row.append(col); b.set_child(row); b.connect('clicked', lambda _b, i=gid: self.play(i)); fb.append(b)
            self.box.append(fb)

    def play(self, gid):
        if gid == 'measures':
            self.win.show('measures-kids'); return
        self.game = gid; self.st.set_visible_child_name('game'); self.view.start(gid)

    def whole(self, on):
        """a game has the whole screen; its one button in the corner brings everything back"""
        self.full = on; self.tv.set_reveal_top_bars(not on)
        split = getattr(self.win, 'split', None)
        if on:
            if split is not None and split.get_show_sidebar() and not split.get_collapsed():
                self.hid = True; split.set_show_sidebar(False)
            if hasattr(self.win, 'bnav'):
                self.win.bnav.set_visible(False)
            self.win.fullscreen()
            from gi.repository import GLib   # a game opened while the window was still growing smaller: asked once more
            GLib.timeout_add(900, lambda: (self.win.fullscreen() if self.full and not self.win.is_fullscreen() else None, False)[1])
        else:
            if getattr(self, 'hid', False) and split is not None:
                split.set_show_sidebar(True)
            self.hid = False
            if hasattr(self.win, 'bnav'):
                self.win.bnav.set_visible(self.win.compact)
            if self.win.is_fullscreen():
                self.win.unfullscreen()

    def closed(self):
        self.game = None; self.st.set_visible_child_name('hub'); self.whole(False); y = self.sc.get_vadjustment().get_value(); self.hub()
        from gi.repository import GLib
        GLib.idle_add(lambda: (self.sc.get_vadjustment().set_value(y), False)[1])

    def leave(self):
        if self.game is not None:
            self.view.stop(); self.closed()
