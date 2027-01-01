# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""The Holy Bible: reading, comparing, searching, listening, the Church Fathers beside each chapter, and your study."""
import bisect, json, math, os, re, time, unicodedata, sys
from gi.repository import Gtk, Adw, Gdk, GLib, Pango
from .core import STORE, SET, OT, NT, DEFAULT_BIBLES, canon, book_name, ref_fix, lang, read_file, version, NET, run_bg
from .i18n import _, _h, place, rtl as _rtl
from .study import STUDY, COLORS
from .richtext import html_into, make_view, setup_tags
from . import smartsearch


CATS = [('law', 'Law (Pentateuch)', 'GEN EXO LEV NUM DEU'), ('hist', 'History', 'JOS JDG RUT 1SA 2SA 1KI 2KI 1CH 2CH EZR NEH EST'),
        ('wis', 'Wisdom and Poetry', 'JOB PSA PRO ECC SNG'), ('major', 'Major Prophets', 'ISA JER LAM EZK DAN'),
        ('minor', 'Minor Prophets', 'HOS JOL AMO OBA JON MIC NAM HAB ZEP HAG ZEC MAL'), ('dc', 'Deuterocanonical books', ''),
        ('gosp', 'Gospels', 'MAT MRK LUK JHN'), ('acts', 'Church History', 'ACT'),
        ('paul', 'Epistles of St Paul', 'ROM 1CO 2CO GAL EPH PHP COL 1TH 2TH 1TI 2TI TIT PHM HEB'),
        ('gen', 'General Epistles', 'JAS 1PE 2PE 1JN 2JN 3JN JUD'), ('rev', 'Prophecy (Revelation)', 'REV')]
CAT = {b: c for c, _, bs in CATS for b in bs.split()}
CAT_COLORS = {'law': ('#dc2626', '#fdeeee', '#991b1b'), 'hist': ('#64748b', '#f1f5f9', '#334155'), 'wis': ('#f97316', '#fff2e8', '#9a3412'),
              'major': ('#2563eb', '#edf3ff', '#1e40af'), 'minor': ('#ec4899', '#fdeef6', '#9d174d'), 'dc': ('#0d9488', '#e8f7f5', '#115e59'),
              'gosp': ('#16a34a', '#eaf7ee', '#166534'), 'acts': ('#9333ea', '#f5edfd', '#6b21a8'), 'paul': ('#facc15', '#fffbe2', '#854d0e'),
              'gen': ('#92400e', '#f6eee6', '#78350f'), 'rev': ('#c9a227', '#fff6d8', '#7a5a00')}


def cat_of(code):
    return CAT.get(canon(code), 'dc')


def bible_name(tr):
    v = version(tr)
    if tr.startswith('cmn-cu89') and lang() == 'zh':
        return '和合本 · 中文'
    return v[1] if v else tr


def bible_dir(tr):
    v = version(tr)
    return (v[2] if v and len(v) > 2 else 'ltr') == 'rtl' or tr.startswith(('arb', 'urd', 'pes', 'heb'))


def fold(s):
    return ''.join(c for c in unicodedata.normalize('NFD', s or '') if unicodedata.category(c) != 'Mn').casefold().replace('ı', 'i')


def ib(icon, tip, fn=None, toggle=False):
    b = (Gtk.ToggleButton if toggle else Gtk.Button)(icon_name=icon, tooltip_text=_(tip))
    b.add_css_class('flat')
    if fn:
        b.connect('toggled' if toggle else 'clicked', lambda *_: fn())
    return b



PPW = {
    'en': ('person', 'people', 'place', 'places', ' & ', ' in this chapter'), 'fr': ('personne', 'personnes', 'lieu', 'lieux', ' et ', ' dans ce chapitre'),
    'es': ('persona', 'personas', 'lugar', 'lugares', ' y ', ' en este capítulo'),
    'de': ('Person', 'Personen', 'Ort', 'Orte', ' und ', ' in diesem Kapitel'),
    'pt': ('pessoa', 'pessoas', 'lugar', 'lugares', ' e ', ' neste capítulo'),
    'nl': ('persoon', 'personen', 'plaats', 'plaatsen', ' en ', ' in dit hoofdstuk'),
    'pl': ('osoba', 'osoby', 'miejsce', 'miejsca', ' i ', ' w tym rozdziale'),
    'id': ('orang', 'orang', 'tempat', 'tempat', ' dan ', ' dalam pasal ini'),
    'sv': ('person', 'personer', 'plats', 'platser', ' och ', ' i det här kapitlet'),
    'bn': ('মানুষ', 'মানুষ', 'স্থান', 'স্থান', ' ও ', ' এই অধ্যায়ে'),
    'ur': ('شخص', 'لوگ', 'جگہ', 'جگہیں', ' اور ', ' اِس باب میں'),
    'fa': ('شخص', 'شخص', 'مکان', 'مکان', ' و ', ' در این باب'),
    'sw': ('mtu', 'watu', 'mahali', 'mahali', ' na ', ' katika sura hii'),
    'ro': ('persoană', 'persoane', 'loc', 'locuri', ' și ', ' în acest capitol'),
    'uk': ('особа', 'осіб', 'місце', 'місць', ' і ', ' у цьому розділі'),
    'ml': ('വ്യക്തി', 'വ്യക്തികൾ', 'സ്ഥലം', 'സ്ഥലങ്ങൾ', ', ', ' ഈ അദ്ധ്യായത്തിൽ'),
    'sr': ('особа', 'особа', 'место', 'места', ' и ', ' у овој глави'),
    'tr': ('kişi', 'kişi', 'yer', 'yer', ' ve ', ' bu bölümde'),
    'ar': ('الأشخاص', 'الأماكن', 'في هذا الأصحاح'), 'el': ('Πρόσωπα', 'Τόποι', 'σε αυτό το κεφάλαιο'), 'ru': ('Люди', 'Места', 'в этой главе'),
    'hi': ('लोग', 'स्थान', 'इस अध्याय में'), 'tl': ('Mga tao', 'Mga lugar', 'sa kabanatang ito'), 'zh': ('人物', '地点', '本章中')}


def pp_title(np, nl, lg):
    """2.53: "👤 10 people & 📍 5 places in this chapter", the same words as the website and the Android app"""
    w = PPW.get(lg) or PPW['en']; a = []
    if len(w) == 6:
        if np: a.append('👤 %d %s' % (np, w[0] if np == 1 else w[1]))
        if nl: a.append('📍 %d %s' % (nl, w[2] if nl == 1 else w[3]))
        return w[4].join(a) + w[5]
    if np: a.append('👤 %s: %d' % (w[0], np))
    if nl: a.append('📍 %s: %d' % (w[1], nl))
    return ' · '.join(a) + ' — ' + w[2]

def hand_cursor(view, names=('cmv', 'note', 'notetext', 'link:', 'ms:')):
    """4.65: the hand over what can be clicked in the text (the cross of the Church Fathers, notes, links, measures)"""
    now = [None]

    def moved(_c, x, y):
        bx, by = view.window_to_buffer_coords(Gtk.TextWindowType.WIDGET, int(x), int(y))
        ok, it = view.get_iter_at_location(bx, by)
        hand = bool(ok) and any((t.get_property('name') or '').startswith(tuple(n for n in names if n.endswith(':')) or ('\0',))
                                or (t.get_property('name') or '') in names for t in it.get_tags())
        if hand != now[0]:
            now[0] = hand
            view.set_cursor_from_name('pointer' if hand else 'text')
    mo = Gtk.EventControllerMotion(); mo.connect('motion', moved); view.add_controller(mo)


CTRL = Gdk.ModifierType.META_MASK if sys.platform == 'darwin' else Gdk.ModifierType.CONTROL_MASK   # ⌘ on a Mac


class BiblePage(Gtk.Box):
    def __init__(self, win):
        super().__init__(orientation=Gtk.Orientation.VERTICAL)
        self.win = win
        self.tr = SET.get('tr') or DEFAULT_BIBLES.get(lang(), 'eng-kjv')
        if self.tr not in STORE.bibles() and STORE.bibles():
            self.tr = STORE.bibles()[0]
        # 2.15: several Bibles to compare (each under the verse, with its name)
        self.tr2s = [t for t in (SET.get('tr2s') if isinstance(SET.get('tr2s'), list) else ([SET.get('tr2')] if SET.get('tr2') else [])) if t][:4]
        self.book = SET.get('book') or 'JHN'
        self.ch = SET.get('ch', 1)
        self.sel = []
        self.size = SET.get('size', 1.0)
        self.vpos, self.vnum, self.vend = [], [], []
        self.syncing_toggles = False

        tv = Adw.ToolbarView(); self.append(tv); tv.set_vexpand(True)
        hb = Adw.HeaderBar(); tv.add_top_bar(hb); self.hb = hb
        self.side_btn = win.sidebar_button(hb)
        # 4.28: on a phone the top bar keeps only where you are and search (the rest is in the menu of the bottom bar)
        self.p_search = ib('kjt-search-symbolic', _('Search the Bible (Ctrl+F)'), toggle=True); self.p_search.set_visible(False); hb.pack_end(self.p_search)
        self.trbtn = Gtk.MenuButton(tooltip_text=_('Choose the Bible')); self.trbtn.set_popover(self.make_tr_menu(False)); hb.pack_start(self.trbtn)
        # a long Bible name is cut short (the whole name is in the tooltip and the list)
        self.trlabel = Gtk.Label(ellipsize=Pango.EllipsizeMode.END, max_width_chars=18, width_chars=4, justify=Gtk.Justification.CENTER); self.trbtn.set_child(self.trlabel)
        self.prev = ib('kjt-prev-symbolic', _('Previous chapter (←)'), lambda: self.step(-1))
        self.next = ib('kjt-next-symbolic', _('Next chapter (→)'), lambda: self.step(1))
        self.where = Gtk.MenuButton(always_show_arrow=True, tooltip_text=_('Choose a book and chapter')); self.where.add_css_class('flat')
        self.where.set_popover(self.make_picker())
        tb = Gtk.Box(spacing=2); tb.append(self.prev); tb.append(self.where); tb.append(self.next)
        hb.set_title_widget(tb)

        # tools (in the top bar on a big window; at the bottom on a small one)
        self.tools = Gtk.Box(spacing=2)
        self.search_btn = ib('kjt-search-symbolic', _('Search the Bible (Ctrl+F)'), toggle=True)
        self.hf_btn = ib('kjt-cross-symbolic', _('The Church Fathers on this chapter'), toggle=True)
        self.cmp_btn = Gtk.MenuButton(tooltip_text=_('Compare with another Bible')); self.cmp_btn.add_css_class('flat'); self.cmp_btn.set_popover(self.make_tr_menu(True))
        cb = Gtk.Box(spacing=5); cb.append(Gtk.Image(icon_name='kjt-compare-symbolic'))
        self.cmp_label = Gtk.Label(ellipsize=Pango.EllipsizeMode.END, max_width_chars=16); self.cmp_label.add_css_class('kjt-cmp-on'); cb.append(self.cmp_label)
        self.cmp_btn.set_child(cb); self.cmp_shown()
        for w in (self.search_btn, self.hf_btn, self.cmp_btn, ib('kjt-listen-symbolic', _('Listen'), self.listen), ib('kjt-map-symbolic', _('Map of this chapter'), self.map),
                  self.size_button()):
            self.tools.append(w)
        hb.pack_end(self.tools)
        self.p_search.bind_property('active', self.search_btn, 'active', 1 | 2)

        self.sbar = Gtk.SearchBar(); self.sentry = Gtk.SearchEntry(placeholder_text=_('Search words in this Bible'), hexpand=True)
        self.sbar.set_child(self.sentry); self.sbar.connect_entry(self.sentry); tv.add_top_bar(self.sbar)
        self.sentry.connect('activate', self.do_search)
        self.sentry.connect('search-changed', self.live_search)   # 2.55: results while you type
        try:
            self.sentry.set_search_delay(300)
        except Exception:
            pass
        self.search_btn.connect('toggled', lambda b: self.toggle_search(b.get_active()))
        self.hf_btn.connect('toggled', lambda b: self.toggle_fathers(b.get_active()))

        # the chapter, and beside it (or over it, on a small screen) the Church Fathers or what was found
        self.osv = Adw.OverlaySplitView(sidebar_position=Gtk.PackType.END, show_sidebar=False, min_sidebar_width=300, max_sidebar_width=440, sidebar_width_fraction=0.36, sidebar_width_unit=Adw.LengthUnit.PX)   # 2.36: px, so larger text on a phone does not widen the window
        self.view = Gtk.TextView(editable=False, cursor_visible=False, wrap_mode=Gtk.WrapMode.WORD_CHAR, left_margin=28, right_margin=28,
                                 top_margin=18, bottom_margin=40, pixels_below_lines=6, pixels_inside_wrap=5)
        self.view.add_css_class('kjt-bible')
        click = Gtk.GestureClick(); click.connect('pressed', self.on_press); click.connect('released', self.on_click); self.view.add_controller(click)
        # before the text itself sees the press: its hidden cursor goes where you click, so the first click
        # (which also gives the text the keyboard) neither jumps to the old cursor nor selects up to it
        first = Gtk.GestureClick(button=0); first.set_propagation_phase(Gtk.PropagationPhase.CAPTURE)
        first.connect('pressed', self.cursor_here); self.view.add_controller(first)
        self.press = (0, 0, 0)
        rclick = Gtk.GestureClick(button=3); rclick.connect('pressed', self.on_menu); self.view.add_controller(rclick)
        hand_cursor(self.view)
        lp = Gtk.GestureLongPress(); lp.connect('pressed', lambda g, x, y: self.on_menu(g, 1, x, y)); self.view.add_controller(lp)
        self.scroll = Gtk.ScrolledWindow(hexpand=True, vexpand=True, hscrollbar_policy=Gtk.PolicyType.NEVER); self.scroll.add_css_class('kjt-paper-scroll')   # 2.45: the chapter never scrolls sideways
        self.scroll.get_vadjustment().connect('value-changed', self.remember_place)
        inner = Gtk.Box(orientation=Gtk.Orientation.VERTICAL)
        self.info = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=6, margin_start=22, margin_end=22, margin_top=12)
        self.info.add_css_class('kjt-chapinfo')
        inner.append(self.info); inner.append(self.view)
        # 2.11: "Mark as read" under the chapter (Bible Study Journey)
        from .journey import MarkBar
        self.markbar = MarkBar(self); inner.append(self.markbar)
        self.scroll.get_vadjustment().connect('value-changed', lambda a: self.markbar.scrolled(a))
        # 4.24: continuous reading: the next chapters are added under this one as you read; nothing above is ever
        # replaced, so the page never jumps. Each added chapter has its own "Mark as read".
        self.cont_box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL); inner.append(self.cont_box)
        self.cont_items = []; self.cont_ok = False; self.cont_cur = None
        self.scroll.get_vadjustment().connect('value-changed', self.cont_scrolled)
        self.scroll.get_vadjustment().connect('notify::upper', lambda a, *_: self.cont_scrolled(a))
        # 2.13: the reader scrolling away from the verse being read (not the app following it)
        self.auto_scroll_until = 0
        sc = Gtk.EventControllerScroll(flags=Gtk.EventControllerScrollFlags.VERTICAL)
        sc.connect('scroll', lambda *_a: (self.win.audio.user_scrolled(), False)[1]); self.scroll.add_controller(sc)
        c = Adw.Clamp(maximum_size=860, tightening_threshold=600); c.set_child(inner); self.scroll.set_child(c)
        from .ui import steady; steady(self.scroll)
        self.osv.set_content(self.scroll)
        side = Gtk.Box(orientation=Gtk.Orientation.VERTICAL)
        sh = Gtk.Box(spacing=6, margin_start=12, margin_end=6, margin_top=6, margin_bottom=2)
        self.side_title = Gtk.Label(xalign=0, hexpand=True, ellipsize=Pango.EllipsizeMode.END); self.side_title.add_css_class('heading')
        sh.append(self.side_title); sh.append(ib('kjt-close-symbolic', 'Close', self.close_side)); side.append(sh)
        self.side = Gtk.Stack(vexpand=True, transition_type=Gtk.StackTransitionType.CROSSFADE)
        self.hf_view = make_view(self.on_link); hs = Gtk.ScrolledWindow(); hs.set_child(self.hf_view); self.side.add_named(hs, 'hf')
        self.results = Gtk.ListBox(selection_mode=Gtk.SelectionMode.NONE); self.results.add_css_class('navigation-sidebar')
        rs = Gtk.ScrolledWindow(); rs.set_child(self.results); self.side.add_named(rs, 'search')
        self.xref_view = make_view(self.on_link); xs = Gtk.ScrolledWindow(); xs.set_child(self.xref_view); self.side.add_named(xs, 'xref')
        self.words_view = make_view(self.on_link); ws = Gtk.ScrolledWindow(); ws.set_child(self.words_view); self.side.add_named(ws, 'words')
        side.append(self.side)
        from .ui import resizable
        self.osv.set_sidebar(resizable(self.osv, side, 'reader_side', end=True, lo=260, hi=900))
        self.osv.connect('notify::show-sidebar', self.side_closed)
        tv.set_content(self.osv)

        # the verses chosen: what to do with them
        self.bar = Gtk.Revealer(transition_type=Gtk.RevealerTransitionType.SLIDE_UP)
        barbox = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=4, margin_start=10, margin_end=10, margin_top=6, margin_bottom=6)
        barbox.add_css_class('kjt-selbar'); self.bar.set_child(barbox)
        # the reference and the colours share a line when there is room; on a narrower window the colours
        # go under it, so none of them is ever outside the window
        topflow = Gtk.FlowBox(selection_mode=Gtk.SelectionMode.NONE, min_children_per_line=1, max_children_per_line=2, homogeneous=False, column_spacing=8, row_spacing=4)
        barbox.append(topflow)
        top = Gtk.Box(spacing=8, hexpand=True); topflow.append(top)
        lbox = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, valign=Gtk.Align.CENTER)
        self.sel_label = Gtk.Label(xalign=0, ellipsize=Pango.EllipsizeMode.END); self.sel_label.add_css_class('kjt-sel-label'); lbox.append(self.sel_label)
        self.sel_state = Gtk.Label(xalign=0, ellipsize=Pango.EllipsizeMode.END, max_width_chars=40); self.sel_state.add_css_class('kjt-sel-state'); self.sel_state.add_css_class('caption'); lbox.append(self.sel_state)
        top.append(lbox)
        # right beside the reference: one more verse, or one less (only seen while verses are chosen)
        grow = Gtk.Box(valign=Gtk.Align.CENTER, hexpand=True, halign=Gtk.Align.START, margin_start=6); grow.add_css_class('linked')
        self.less_btn = Gtk.Button(label=_('− One less'), tooltip_text=_('Take the last verse away from the choice')); self.less_btn.connect('clicked', lambda *_: self.shrink())
        self.more_btn = Gtk.Button(label=_('+ Next verse'), tooltip_text=_('Add the next verse to the choice')); self.more_btn.add_css_class('suggested-action'); self.more_btn.connect('clicked', lambda *_: self.grow())
        grow.append(self.less_btn); grow.append(self.more_btn); top.append(grow)
        self.colors = Gtk.FlowBox(selection_mode=Gtk.SelectionMode.NONE, min_children_per_line=2, max_children_per_line=12, homogeneous=False, column_spacing=5, row_spacing=5, valign=Gtk.Align.CENTER, hexpand=True)
        # 2.15: a bookmark's colour is its Study Pads' colour (several pads: several colours); no colours of its own
        pads_sc = Gtk.ScrolledWindow(hscrollbar_policy=Gtk.PolicyType.NEVER, propagate_natural_height=True, max_content_height=96); pads_sc.set_child(self.colors)
        acts = Gtk.FlowBox(selection_mode=Gtk.SelectionMode.NONE, max_children_per_line=10, min_children_per_line=2, column_spacing=2, row_spacing=2, homogeneous=False)
        def labelled(icon, text, fn):
            b = Gtk.Button(tooltip_text=text); b.add_css_class('flat')
            row = Gtk.Box(spacing=5); row.append(Gtk.Image(icon_name=icon)); lb = Gtk.Label(label=text); lb.add_css_class('kjt-act-label'); row.append(lb); b.set_child(row)
            b.connect('clicked', lambda *_: fn()); self.act_labels.append(lb)
            b.label = lb
            return b
        self.act_labels = []
        for icon, tip, fn in (('kjt-route-symbolic', 'Cross-references', lambda: self.side_show('xref')), ('kjt-globe-symbolic', 'Greek and Hebrew words', lambda: self.side_show('words')),
                              ('kjt-copy-symbolic', 'Copy (Ctrl+C)', self.copy), ('kjt-share-symbolic', 'Share', self.share), ('kjt-picture-symbolic', 'Share as picture', self.share_picture),
                              ('kjt-study-symbolic', 'Bookmark', self.bookmark), ('kjt-edit-symbolic', 'Edit', self.edit), ('kjt-note-symbolic', 'Note', self.note),
                              ('kjt-tag-symbolic', 'Study Pads', self.pads), ('kjt-listen-symbolic', 'Listen from here', self.listen_here),
                              ('kjt-close-symbolic', 'Clear the choice (Esc)', self.unselect)):
            btn = labelled(icon, _(tip.split(' (')[0]), fn); acts.append(btn)
            if tip == 'Bookmark':
                self.bm_btn = btn
            elif tip == 'Note':
                self.note_btn = btn
            elif tip == 'Edit':
                self.edit_btn = btn
            elif tip == 'Listen from here':
                self.here_btn = btn
        self.del_btn = labelled('kjt-trash-symbolic', _('Remove bookmark'), lambda: self.remove()); acts.insert(self.del_btn, 2)
        barbox.append(pads_sc); barbox.append(acts)
        tv.add_bottom_bar(self.bar)

        # small screens: the tools at the bottom
        self.cbar = Gtk.ActionBar(); self.cbar.set_revealed(False)
        cb = Gtk.Box(spacing=0, homogeneous=True, hexpand=True)
        self.c_search = ib('kjt-search-symbolic', 'Search', toggle=True); self.c_hf = ib('kjt-cross-symbolic', 'The Church Fathers', toggle=True)
        self.c_search.bind_property('active', self.search_btn, 'active', 1 | 2); self.c_hf.bind_property('active', self.hf_btn, 'active', 1 | 2)
        more = Gtk.MenuButton(icon_name='kjt-more-symbolic', tooltip_text=_('More')); more.add_css_class('flat')
        mp = Gtk.Popover(); mb = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2, margin_top=6, margin_bottom=6, margin_start=6, margin_end=6)
        for lab, fn in (('Compare with another Bible…', lambda: (mp.popdown(), GLib.idle_add(lambda: (self.cmp_btn.popup(), False)[1]))),
                        ('Map of this chapter', lambda: (mp.popdown(), self.map())), ('Larger text', lambda: self.zoom(1.1)), ('Smaller text', lambda: self.zoom(1 / 1.1))):
            b = Gtk.Button(label=_(lab)); b.add_css_class('flat'); b.get_child().set_xalign(0); b.connect('clicked', lambda _b, fn=fn: fn()); mb.append(b)
        mb.append(self.colours_switch())
        mp.set_child(mb); more.set_popover(mp)
        for w in (ib('kjt-prev-symbolic', 'Previous chapter', lambda: self.step(-1)), self.c_search, self.c_hf, ib('kjt-listen-symbolic', 'Listen', self.listen), more,
                  ib('kjt-next-symbolic', 'Next chapter', lambda: self.step(1))):
            cb.append(w)
        self.cbar.set_center_widget(cb)
        tv.add_bottom_bar(self.cbar)

        k = Gtk.EventControllerKey(); k.set_propagation_phase(Gtk.PropagationPhase.CAPTURE); k.connect('key-pressed', self.on_key); self.add_controller(k)
        STUDY.listen(lambda: self.show(keep=True) if self.get_mapped() else None)

    def size_button(self):
        menu = Gtk.MenuButton(icon_name='kjt-textsize-symbolic', tooltip_text=_('Text size (Ctrl + and Ctrl −)')); menu.add_css_class('flat')
        pop = Gtk.Popover(); pb = Gtk.Box(spacing=6, margin_top=6, margin_bottom=6, margin_start=6, margin_end=6)
        for icon, f, tip in (('kjt-minus-symbolic', 1 / 1.1, 'Smaller'), ('kjt-textsize-symbolic', 0, 'Usual size'), ('kjt-plus-symbolic', 1.1, 'Larger')):
            b = Gtk.Button(icon_name=icon, tooltip_text=_(tip)); b.connect('clicked', lambda _b, f=f: self.zoom(f)); pb.append(b)
        col = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=6); col.append(pb); col.append(self.colours_switch())
        cc = Gtk.CheckButton(label=_('Continuous reading'), active=SET.get('cont') is True, margin_start=4, margin_end=4, tooltip_text=_('The next chapter follows as you scroll'))
        cc.connect('toggled', lambda c: (SET.set('cont', c.get_active()), self.show(keep=True)))
        col.append(cc)
        pop.set_child(col); menu.set_popover(pop)
        return menu

    def colours_switch(self):
        """2.15: verses coloured by their Study Pads, or no colours"""
        c = Gtk.CheckButton(label=_('Colour verses by their Study Pads'), active=SET.get('pad_colours') is not False, margin_start=4, margin_end=4)
        c.connect('toggled', lambda c: (SET.set('pad_colours', c.get_active()), self.show(keep=True)))
        return c

    def set_compact(self, c):
        self.compact = c
        self.tools.set_visible(not c)
        self.p_search.set_visible(c)
        self.cbar.set_revealed(False)   # 4.28: the chapter's tools are in the menu of the bottom bar
        self.osv.set_collapsed(c)
        for lb in getattr(self, 'act_labels', []):
            lb.set_visible(not c)
        m = 12 if c else 28
        self.view.set_left_margin(m); self.view.set_right_margin(m)
        for it in getattr(self, 'cont_items', []):
            it[2].set_left_margin(m); it[2].set_right_margin(m)
        self.trbtn.set_visible(not c)
        self.where_label()

    def where_label(self):
        """the book and chapter (on a phone with the Bible's short name: the Bible is chosen in the same place)"""
        try:
            name = book_name(self.book, tr=self.tr)
        except Exception:
            return
        self.where.set_label('%s %d' % (name, self.ch) + (' · ' + self.abbr(self.tr) if getattr(self, 'compact', False) else ''))

    # ---------- chapter tools, for the menu of the bottom bar (4.28) ----------
    def chapter_tools(self):
        return [('kjt-cross-symbolic', 'Church Fathers', lambda: self.hf_btn.set_active(True)),
                ('kjt-map-symbolic', 'Map', self.map),
                ('kjt-compare-symbolic', 'Compare', lambda: GLib.timeout_add(150, lambda: (self.cmp_btn.popup(), False)[1])),
                ('kjt-listen-symbolic', 'Listen', self.listen),
                ('kjt-minus-symbolic', 'A−', lambda: self.zoom(1 / 1.1)),
                ('kjt-plus-symbolic', 'A+', lambda: self.zoom(1.1))]

    def set_option(self, key, on):
        SET.set(key, on); self.show(keep=True)

    # ---------- choosing ----------
    def make_tr_menu(self, compare):
        pop = Gtk.Popover()
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, margin_top=6, margin_bottom=6, margin_start=6, margin_end=6, spacing=2)
        sc = Gtk.ScrolledWindow(propagate_natural_height=True, max_content_height=440, propagate_natural_width=True, hscrollbar_policy=Gtk.PolicyType.NEVER); sc.set_child(box)
        pop.set_child(sc)
        def fill(*_a):
            while box.get_first_child():
                box.remove(box.get_first_child())
            if compare:
                h = Gtk.Label(label=_('Compare with (up to 4):'), xalign=0, margin_start=6, margin_bottom=2); h.add_css_class('dim-label'); box.append(h)
                for t in STORE.bibles():
                    if t == self.tr:
                        continue
                    c = Gtk.CheckButton(label=bible_name(t), active=t in self.tr2s)
                    c.get_last_child().set_ellipsize(Pango.EllipsizeMode.END) if isinstance(c.get_last_child(), Gtk.Label) else None
                    c.connect('toggled', lambda c, t=t: self.toggle_tr2(t, c.get_active(), c)); box.append(c)
                b = Gtk.Button(label=_('No comparison')); b.add_css_class('flat'); b.set_margin_top(4)
                b.connect('clicked', lambda *_: (pop.popdown(), self.set_tr2s([]))); box.append(b)
                return
            for t in STORE.bibles():
                b = Gtk.Button(); b.add_css_class('flat')
                lb = Gtk.Label(label=bible_name(t), xalign=0, max_width_chars=34, ellipsize=Pango.EllipsizeMode.END); b.set_child(lb)
                if t == self.tr:
                    lb.add_css_class('heading')
                b.connect('clicked', lambda _b, t=t: (pop.popdown(), self.set_tr(t)))
                box.append(b)
            m = Gtk.Button(label='🌐 ' + _('More Bibles…')); m.add_css_class('flat'); m.set_margin_top(4)   # 4.47: every Bible of the website
            m.connect('clicked', lambda *_: (pop.popdown(), self.more_bibles())); box.append(m)
        pop.connect('show', fill)
        return pop

    def make_picker(self):
        pop = Gtk.Popover()
        self.pstack = Gtk.Stack(transition_type=Gtk.StackTransitionType.SLIDE_LEFT_RIGHT, transition_duration=150)
        pop.set_child(self.pstack)
        def show(*_):
            w, h = self.win.get_width(), self.win.get_height()
            pop.set_size_request(min(580, max(300, w - 24)), min(480, max(260, h - 110)))
            self.fill_picker()
        pop.connect('show', show)
        return pop

    def fill_picker(self):
        for c in list(self.pstack):
            self.pstack.remove(c)
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8, margin_top=8, margin_bottom=8, margin_start=8, margin_end=8)
        q = Gtk.SearchEntry(placeholder_text=_('Type a book…')); box.append(q)
        # 4.28: which Bible, at the top of the chooser
        bb = Gtk.MenuButton(always_show_arrow=True, tooltip_text=_('Choose the Bible')); bb.add_css_class('flat')
        bb.set_child(Gtk.Label(label=_('Bible') + ': ' + bible_name(self.tr).split(' · ')[0], xalign=0, ellipsize=Pango.EllipsizeMode.END))
        bb.set_popover(self.make_tr_menu(False)); box.append(bb)
        books = STORE.books(self.tr)
        legend = Gtk.FlowBox(selection_mode=Gtk.SelectionMode.NONE, max_children_per_line=6, min_children_per_line=1, column_spacing=10, row_spacing=2)
        present = {cat_of(c) for c, _ in books}
        for key, label, _bs in CATS:
            if key not in present:
                continue
            lb = Gtk.Label(xalign=0); lb.set_markup('<span foreground="%s">■</span> <small>%s</small>' % (CAT_COLORS[key][0], GLib.markup_escape_text(_(label)))); legend.append(lb)
        box.append(legend)
        buttons = []
        for title, part in (('Old Testament', lambda c: canon(c) not in NT), ('New Testament', lambda c: canon(c) in NT)):
            fb = Gtk.FlowBox(selection_mode=Gtk.SelectionMode.NONE, max_children_per_line=6, min_children_per_line=3, homogeneous=True, row_spacing=4, column_spacing=4)
            n = 0
            for code, nm in books:
                if not part(code):
                    continue
                n += 1
                name = book_name(code, tr=self.tr)   # 2.60: always the full name (some Bibles keep only codes: SOL, EZE…)
                b = Gtk.Button(label=name, tooltip_text=name); b.get_child().set_ellipsize(Pango.EllipsizeMode.END)
                b.add_css_class('kjt-bk'); b.add_css_class('kjt-bk-' + cat_of(code))
                if code == self.book:
                    b.add_css_class('kjt-bk-here')
                b.connect('clicked', lambda _b, code=code: self.pick_chapter(code))
                fb.append(b); buttons.append((fold(name + ' ' + (nm or '') + ' ' + code), b, code))
            if n:
                box.append(Gtk.Label(label=_(title), xalign=0, css_classes=['heading'])); box.append(fb)
        if not books:   # 4.47: its books from the website
            from . import online
            if online.can(self.tr, ''):
                box.append(Gtk.Label(label=_('Opening this Bible from the website…'), wrap=True))
                online.ensure(self.tr, '', lambda: self.fill_picker())
            else:
                box.append(Gtk.Label(label=_('This Bible is not on this computer yet. With the internet it opens from the website; or open Downloads to keep it.'), wrap=True))
        def filt(*_):
            t = fold(q.get_text().strip())
            for s, b, _c in buttons:
                b.get_parent().set_visible(not t or t in s)
        q.connect('search-changed', filt)
        q.connect('activate', lambda *_: next((self.pick_chapter(c) for s, b, c in buttons if b.get_parent().get_visible()), None))
        sc = Gtk.ScrolledWindow(vexpand=True, hscrollbar_policy=Gtk.PolicyType.NEVER); sc.set_child(box)
        self.pstack.add_named(sc, 'books'); self.pstack.set_visible_child_name('books')
        GLib.idle_add(lambda: (q.grab_focus(), False)[1])

    def pick_chapter(self, code):
        chs = STORE.chapters(self.tr, code)
        if not chs:   # 4.47: the book from the website, then its chapters
            from . import online
            if online.can(self.tr, code):
                online.ensure(self.tr, code, lambda: self.pick_chapter(code) if STORE.chapters(self.tr, code) else None)
                return
        if len(chs) == 1:
            self.pick_verse(code, chs[0], back='books'); return
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8, margin_top=8, margin_bottom=8, margin_start=8, margin_end=8)
        hb = Gtk.Box(spacing=8)
        hb.append(ib('kjt-prev-symbolic', 'The books', lambda: self.pstack.set_visible_child_name('books')))
        hb.append(Gtk.Label(label=book_name(code, tr=self.tr), css_classes=['title-4'])); box.append(hb)
        fb = Gtk.FlowBox(selection_mode=Gtk.SelectionMode.NONE, max_children_per_line=10, min_children_per_line=5, homogeneous=True, row_spacing=4, column_spacing=4)
        for c in chs:
            b = Gtk.Button(label=str(c))
            if code == self.book and c == self.ch:
                b.add_css_class('suggested-action')
            b.connect('clicked', lambda _b, c=c: self.pick_verse(code, c)); fb.append(b)
        box.append(fb)
        self.picker_page(box, 'chapters')

    def picker_page(self, box, name):
        sc = Gtk.ScrolledWindow(vexpand=True, hscrollbar_policy=Gtk.PolicyType.NEVER); sc.set_child(box)
        old = self.pstack.get_child_by_name(name)
        if old:
            self.pstack.remove(old)
        self.pstack.add_named(sc, name); self.pstack.set_visible_child_name(name)

    def pick_verse(self, code, ch, back='chapters'):
        """the third step, as on the website: the verse (or the whole chapter)"""
        rows = STORE.chapter(self.tr, code, ch)
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8, margin_top=8, margin_bottom=8, margin_start=8, margin_end=8)
        hb = Gtk.Box(spacing=8)
        hb.append(ib('kjt-prev-symbolic', 'The chapters', lambda: self.pstack.set_visible_child_name(back)))
        hb.append(Gtk.Label(label='%s %d' % (book_name(code, tr=self.tr), ch), css_classes=['title-4'], hexpand=True, xalign=0))
        whole = Gtk.Button(label=_('The whole chapter')); whole.add_css_class('suggested-action')
        whole.connect('clicked', lambda *_: (self.where.popdown(), self.go(code, ch))); hb.append(whole)
        box.append(hb)
        box.append(Gtk.Label(label=_('Or go to a verse:'), xalign=0, css_classes=['dim-label']))
        fb = Gtk.FlowBox(selection_mode=Gtk.SelectionMode.NONE, max_children_per_line=10, min_children_per_line=5, homogeneous=True, row_spacing=4, column_spacing=4)
        for v, _t in rows:
            b = Gtk.Button(label=str(v)); b.connect('clicked', lambda _b, v=v: self.pick_to(code, ch, v)); fb.append(b)
        box.append(fb)
        self.picker_page(box, 'verses')

    def pick_to(self, code, ch, v1):
        """the fourth step, as on the website: to which verse (for a range to bookmark or note)"""
        rows = [v for v, _t in STORE.chapter(self.tr, code, ch) if v > v1]
        if not rows:
            self.where.popdown(); self.go(code, ch, v1); return
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8, margin_top=8, margin_bottom=8, margin_start=8, margin_end=8)
        hb = Gtk.Box(spacing=8)
        hb.append(ib('kjt-prev-symbolic', 'The verses', lambda: self.pstack.set_visible_child_name('verses')))
        hb.append(Gtk.Label(label=ref_fix('%s %d:%d' % (book_name(code, tr=self.tr), ch, v1), tr=self.tr), css_classes=['title-4'], hexpand=True, xalign=0))
        only = Gtk.Button(label=_('Only verse %d') % v1); only.add_css_class('suggested-action')
        only.connect('clicked', lambda *_: (self.where.popdown(), self.go(code, ch, v1))); hb.append(only)
        box.append(hb)
        box.append(Gtk.Label(label=_('Or to verse:'), xalign=0, css_classes=['dim-label']))
        fb = Gtk.FlowBox(selection_mode=Gtk.SelectionMode.NONE, max_children_per_line=10, min_children_per_line=5, homogeneous=True, row_spacing=4, column_spacing=4)
        for v in rows:
            b = Gtk.Button(label=str(v))
            b.connect('clicked', lambda _b, v=v: (self.where.popdown(), self.go(code, ch, v1), self.choose_range(v1, v)))
            fb.append(b)
        box.append(fb)
        self.picker_page(box, 'to')

    def more_bibles(self):
        """4.47: all the Bibles of the website, by language (this Bible's language first); one is read from the website book by
        book, natively, and each book opened stays on this computer. Downloads keeps a whole Bible."""
        from .core import info as _info, bible_lang
        v = (_info() or {}).get('versions') or {}
        if not v:
            self.win.toast(_('The list of Bibles comes with the internet.')) if hasattr(self.win, 'toast') else None
            return
        mine = bible_lang(self.tr)
        keys = sorted(v, key=lambda k: (bible_lang(k) != mine, v[k][0], v[k][1]))
        dlg = Adw.Dialog(title=_('More Bibles…'), content_width=460, content_height=560)
        tv = Adw.ToolbarView(); tv.add_top_bar(Adw.HeaderBar())
        outer = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=6, margin_top=6, margin_bottom=6, margin_start=10, margin_end=10)
        q = Gtk.SearchEntry(placeholder_text=_('Search')); outer.append(q)
        lb = Gtk.ListBox(selection_mode=Gtk.SelectionMode.NONE); lb.add_css_class('boxed-list')
        rows = []
        for k in keys:
            r = Adw.ActionRow(title=GLib.markup_escape_text(v[k][1].split(' · ')[0]), subtitle=GLib.markup_escape_text(_(v[k][0])), activatable=True)
            if k in STORE.bibles():
                r.add_suffix(Gtk.Image(icon_name='emblem-ok-symbolic'))
            r.connect('activated', lambda _r, k=k: (dlg.close(), self.set_tr(k)))
            lb.append(r); rows.append((fold(v[k][0] + ' ' + _(v[k][0]) + ' ' + v[k][1] + ' ' + k), r))
        q.connect('search-changed', lambda *_: [r.set_visible(not q.get_text().strip() or fold(q.get_text().strip()) in t) for t, r in rows])
        sc = Gtk.ScrolledWindow(vexpand=True, hscrollbar_policy=Gtk.PolicyType.NEVER); sc.set_child(lb); outer.append(sc)
        tv.set_content(outer); dlg.set_child(tv); dlg.present(self.win)

    def set_tr(self, t):
        b = STORE.find_book(t, self.book) or (STORE.books(t)[0][0] if STORE.books(t) else self.book)
        self.tr = t; SET.set('tr', t); self.go(b, self.ch)

    def set_tr2(self, t):
        self.set_tr2s([t] if t else [])

    def set_tr2s(self, ts):
        self.tr2s = [t for t in ts if t][:4]; SET.set('tr2s', self.tr2s); SET.set('tr2', self.tr2s[0] if self.tr2s else '')
        self.cmp_shown(); self.show(keep=True)

    def toggle_tr2(self, t, on, check=None):
        ts = [x for x in self.tr2s if x != t] + ([t] if on else [])
        if len(ts) > 4:
            if check:
                check.set_active(False)
            return
        self.set_tr2s(ts)

    def abbr(self, t):
        """4.28: a Bible's short name for the top bar (KJV, NKJV…)"""
        t = str(t or '')
        return t.upper() if len(t) <= 6 else self.short_name(t)[:12]

    def short_name(self, t):
        return bible_name(t).split(' · ')[0]

    def cmp_shown(self):
        """the Bibles being compared, shown on the button (the indicator)"""
        on = [t for t in self.tr2s if t != getattr(self, 'tr', '')]
        self.cmp_label.set_label(' · '.join(self.short_name(t) for t in on)); self.cmp_label.set_visible(bool(on))
        self.cmp_btn.set_tooltip_text((_('Comparing with') + ': ' + ', '.join(bible_name(t) for t in on)) if on else _('Compare with another Bible'))
        if on:
            self.cmp_btn.add_css_class('kjt-cmp-active')
        else:
            self.cmp_btn.remove_css_class('kjt-cmp-active')

    def go(self, book, ch, verse=0, verse_end=0):
        self.book, self.ch = book, int(ch)
        SET.set('book', book); SET.set('ch', self.ch)
        # 2.21: a bookmark of several verses opens with all of them chosen (its bar shows the whole passage)
        self.sel = list(range(verse, verse_end + 1)) if verse and verse_end > verse else ([verse] if verse else [])
        self.show(scroll_to=verse)
        if len(self.sel) > 1:
            self.sel = [x for x in self.sel if x in self.vnum] or self.sel[:1]
            GLib.idle_add(lambda: (self.mark_selection(), self.update_bar(), False)[1])
        if STUDY.user():
            STUDY.send({'op': 'position', 'translation': self.tr, 'book': book, 'chapter': self.ch, 'verse': verse or 1})

    def code_name(self, code, tr):
        return book_name(code, tr=tr)

    def open_ref(self, book, ch, v=0, v2=0):
        self.go(STORE.find_book(self.tr, book) or book, ch, v, v2)

    def step(self, d):
        if getattr(self, 'cont_cur', None) and self.cont_cur != (self.book, self.ch):
            self.book, self.ch = self.cont_cur   # continuous reading: from the chapter being read
        chs = STORE.chapters(self.tr, self.book)
        if self.ch + d in chs:
            self.go(self.book, self.ch + d); return
        books = [b for b, _ in STORE.books(self.tr)]
        if self.book in books:
            i = books.index(self.book) + d
            if 0 <= i < len(books):
                c = STORE.chapters(self.tr, books[i])
                if c:
                    self.go(books[i], c[0] if d > 0 else c[-1])

    def zoom(self, f):
        self.size = 1.0 if f == 0 else max(0.7, min(2.4, self.size * f)); SET.set('size', self.size); self.show(keep=True)

    def listen(self):
        a = self.win.audio
        if a.cur and a.cur[1:] == (self.book, int(self.ch)):
            a.toggle(); a.set_reveal_child(True); return
        a.play_chapter(self.tr, self.book, self.ch)

    def map(self):
        self.win.map_chapter(self.book, self.ch)

    # ---------- the chapter ----------
    def repaint(self):
        """2.18: the reading page's colours changed"""
        try:
            self.show(keep=True)
        except Exception:
            pass

    def show(self, keep=False, scroll_to=0, hold=False):
        buf = self.view.get_buffer()
        adj = self.scroll.get_vadjustment(); y = adj.get_value()
        buf.set_text('')
        setup_tags(buf, self.size, True)
        t = buf.get_tag_table()
        def tag(name, **p):
            o = t.lookup(name)
            if o:
                t.remove(o)
            return buf.create_tag(name, **p)
        # 4.48: larger letters to read; Arabic in its own open letters, larger still, never slanted
        from .i18n import ui
        from .richtext import NASKH, arabic, bare, bare_at
        from .core import bible_lang as _bl0
        ar = (_bl0(self.tr) or '') in ('ar', 'ur', 'fa') or self.tr.startswith(('arb', 'sw-ar', 'sw-Ar', 'urd', 'pes'))
        serif = NASKH if ar else 'Serif'
        fs = 1.36 * self.size * (1.2 if ar else 1.0) / ui()
        self.view.set_pixels_inside_wrap(2 if ar else 7)
        from . import paper
        dark = paper.is_dark()
        tag('title', family=serif, weight=Pango.Weight.BOLD, scale=1.45 * fs, pixels_below_lines=16, foreground=paper.colour('title', '#e9c8f0', '#3e093f'))
        tag('vn', rise=5 * Pango.SCALE, scale=0.62 * fs, foreground=paper.colour('vn', '#5fc4b5', '#2b8a7e'), weight=Pango.Weight.BOLD)
        tag('vt', family=serif, scale=fs)
        tag('cm', rise=4 * Pango.SCALE, scale=0.76 * fs, foreground='#a58a4a' if dark else '#c0a35c'); tag('cmv')   # 4.64: the pale cross of a verse with commentary
        tag('cmpar', family=NASKH, scale=(1.0 if ar else 1.2) * fs, style=Pango.Style.NORMAL, foreground=paper.colour('soft', '#b9a9c2', '#6d5f74'))
        tag('cmp', family='Serif', scale=(0.8 if ar else 0.95) * fs, foreground=paper.colour('soft', '#b9a9c2', '#6d5f74'), style=Pango.Style.ITALIC)
        tag('note', scale=0.8 * fs, foreground='#e0b040' if dark else '#9c6b00')
        for c, hx in COLORS.items():
            tag('hl-' + c, background=hx, background_full_height=False, **({'foreground': '#1d1a1f'} if dark else {}))
        tag('sel', background='#6b4d78' if dark else '#e9d8f3')
        tag('red', foreground=paper.colour('red', '#ff8a80', '#b3261e'))
        tag('ms', underline=Pango.Underline.SINGLE, underline_rgba=Gdk.RGBA(red=0.88 if dark else 0.48, green=0.66 if dark else 0.12, blue=0.85 if dark else 0.42, alpha=0.5))   # 4.43: a measure in the text
        tag('notetext', scale=0.78 * fs, style=Pango.Style.NORMAL if ar else Pango.Style.ITALIC, foreground='#e0b040' if dark else '#8a5a00', **{'right_margin' if bible_dir(self.tr) else 'left_margin': 36}, pixels_above_lines=2, pixels_below_lines=6)
        tag('names', scale=0.75 * fs, foreground=paper.colour('soft', '#b9a9c2', '#6d5f74'), pixels_above_lines=18)
        red = self.red_letters()
        rtl = bible_dir(self.tr)
        self.view.set_direction(Gtk.TextDirection.RTL if rtl else Gtk.TextDirection.LTR)
        rows = STORE.chapter(self.tr, self.book, self.ch)
        if not rows:   # 4.47: this Bible's own code (JOH / JHN)
            fb = STORE.find_book(self.tr, self.book)
            if fb and fb != self.book:
                self.book = fb; rows = STORE.chapter(self.tr, self.book, self.ch)
        name = book_name(self.book, tr=self.tr)
        self.where_label()
        full = bible_name(self.tr); self.trlabel.set_label(full.split(' · ')[0]); self.trbtn.set_tooltip_text(_('Choose the Bible') + ' · ' + full)
        end = buf.get_end_iter
        buf.insert_with_tags_by_name(end(), '%s %d\n' % (name, self.ch), 'title')
        if not rows:
            if STORE.books(self.tr) and not STORE.find_book(self.tr, self.book):
                buf.insert_with_tags_by_name(end(), _('%s does not have this book. Choose another Bible at the top left.') % bible_name(self.tr).split(' · ')[0] + '\n', 'vt')
            else:   # 4.47: read from the website, natively, and kept on this computer
                from . import online
                if online.can(self.tr, self.book):
                    buf.insert_with_tags_by_name(end(), _('Opening this book from the website…') + '\n', 'vt')
                    t0, b0, c0 = self.tr, self.book, self.ch
                    online.ensure(self.tr, self.book, lambda: self.show(keep=True) if (self.tr, self.book, self.ch) == (t0, b0, c0) else None)
                else:
                    buf.insert_with_tags_by_name(end(), _('This chapter is not on this computer yet. With the internet it opens from the website; or open Downloads to keep this Bible.') + '\n', 'vt')
        others = []
        for t2 in self.tr2s:
            if t2 != self.tr:
                b2 = STORE.find_book(t2, self.book)
                rows2 = dict(STORE.chapter(t2, b2, self.ch)) if b2 else {}
                others.append((self.short_name(t2), rows2))
        other = any(o for _n, o in others)
        if True:
            tag('cmpname', weight=700, scale=0.72 * fs, foreground=paper.colour('title', '#c9a227', '#7a1f78'), style=Pango.Style.NORMAL)
        self.cmp_shown()
        marks = STUDY.in_chapter(self.tr, self.book, self.ch)
        from .measures import find as measures_find
        from .core import bible_lang as _bl, canon as _canon
        ms_lang, ms_book = (_bl(self.tr) or '') if SET.get('measure_words') is not False else '', _canon(self.book)
        self.vpos, self.vnum, self.vend = [], [], []
        from .commentary import marked
        cm = marked(self.tr, _canon(self.book), self.ch) if SET.get('fathers_marks') is not False else ()
        for v, text in rows:
            start = buf.get_char_count()
            buf.insert_with_tags_by_name(end(), ' %d' % v if v in cm else ' %d ' % v, 'vn')
            if v in cm:   # 4.64: the Church Fathers speak of this verse: a tap on the cross opens it
                buf.insert_with_tags_by_name(end(), ' ☦ ', 'cm'); buf.apply_tag_by_name('cmv', buf.get_iter_at_offset(start + 1), end())
            s2 = buf.get_char_count()
            whole = re.sub(r'<[^>]+>', '', text).strip(); plain = bare(whole) if ar else whole
            buf.insert_with_tags_by_name(end(), plain, 'vt')
            # 4.43: measures, weights and coins open a small card
            for ma, mb, mu in measures_find(plain, ms_lang, ms_book, self.ch, v):
                mt = t.lookup('ms:' + mu) or buf.create_tag('ms:' + mu)
                buf.apply_tag(mt, buf.get_iter_at_offset(s2 + ma), buf.get_iter_at_offset(s2 + mb)); buf.apply_tag_by_name('ms', buf.get_iter_at_offset(s2 + ma), buf.get_iter_at_offset(s2 + mb))
            rr = red.get(str(v))
            if rr and rr[0].strip() == whole:
                for a, z in rr[1]:
                    buf.apply_tag_by_name('red', buf.get_iter_at_offset(s2 + (bare_at(whole, a) if ar else a)), buf.get_iter_at_offset(min(s2 + (bare_at(whole, z) if ar else z), s2 + len(plain))))
            r = marks.get(v)
            if r:
                # 2.15: the colour of a bookmark is the colour of its Study Pads (several pads: the verse in several colours)
                cols = [STUDY.pad_color(x) for x in (r.get('tags') or [])] if SET.get('pad_colours') is not False else []
                cols = [c.lstrip('#') for c in cols if c and len(c.lstrip('#')) == 6][:6]
                e0 = buf.get_char_count()
                if cols:
                    n = len(cols); span = max(1, e0 - s2)
                    for i, hx in enumerate(cols):
                        nm = 'pad-' + hx + ('d' if dark else '')
                        if not t.lookup(nm):
                            rgb_ = tuple(int(hx[k:k + 2], 16) for k in (0, 2, 4))
                            buf.create_tag(nm, background='rgba(%d,%d,%d,%.2f)' % (rgb_ + ((0.55,) if dark else (0.33,))))
                        a0 = s2 + span * i // n; b0 = e0 if i == n - 1 else s2 + span * (i + 1) // n
                        buf.apply_tag_by_name(nm, buf.get_iter_at_offset(a0), buf.get_iter_at_offset(b0))
                else:
                    if not t.lookup('bm'):
                        buf.create_tag('bm', underline=Pango.Underline.SINGLE, underline_rgba=Gdk.RGBA(red=0.79, green=0.64, blue=0.15, alpha=0.9))
                    buf.apply_tag_by_name('bm', buf.get_iter_at_offset(s2), end())
                if r.get('note') and int(r.get('verse', 0)) == v:
                    buf.insert_with_tags_by_name(end(), ' ✎', 'note')
                    first = r['note'].strip().split('\n')[0]
                    buf.insert_with_tags_by_name(end(), '\n✎ ' + (first[:70] + '…' if len(first) > 70 or '\n' in r['note'].strip() else first) + '\n', 'notetext')
            for nm2, o2 in others:
                if v in o2:
                    buf.insert(end(), '\n')
                    buf.insert_with_tags_by_name(end(), nm2 + '  ', 'cmp', 'cmpname')
                    ot = re.sub(r'<[^>]+>', '', o2[v]).strip(); oa = arabic(ot)
                    buf.insert_with_tags_by_name(end(), bare(ot) if oa else ot, 'cmpar' if oa else 'cmp')
            self.vpos.append(start); self.vnum.append(v); self.vend.append(buf.get_char_count())
            buf.insert(end(), '\n' if other else ' ')
        buf.place_cursor(buf.get_start_iter())
        self.markbar.chapter_shown()
        self.cont_reset(bool(rows) and not [t2 for t2 in self.tr2s if t2 != self.tr])
        self.win.audio.reapply()
        self.mark_selection()
        self.fill_info(marks)
        if self.osv.get_show_sidebar():
            self.refresh_side()
        if hold:
            pass   # continuous reading places the page itself
        elif keep:
            GLib.idle_add(lambda: (adj.set_value(y), False)[1])
        elif scroll_to and scroll_to in self.vnum:
            at = getattr(self, 'keep_at', None); self.keep_at = None
            self.scroll_to_verse(scroll_to, at=70 if at is None else at)
        else:
            GLib.idle_add(lambda: (adj.set_value(0), False)[1])
        for ms in (250, 900, 2500):
            GLib.timeout_add(ms, self.whole_chapter)

    def whole_chapter(self):
        """the page is as long as its chapter: GTK sometimes measured only the first lines of a new chapter (seen on a Mac)"""
        v = self.view; b = v.get_buffer()
        if v.get_mapped() and v.get_width() > 50 and b.get_line_count() * 10 + b.get_char_count() * 60 / v.get_width() > v.get_height():
            n = v.get_pixels_below_lines()
            v.set_pixels_below_lines(n + 1); v.set_pixels_below_lines(n); v.queue_resize()
        return False

    # ---------- 4.24: continuous reading (Text size › Continuous reading, or Settings › Reading) ----------
    def top_y(self, w):
        """where a widget starts, inside the scrolled page (None while it has no place yet)"""
        top = self.scroll.get_child()
        if isinstance(top, Gtk.Viewport):
            top = top.get_child()
        p = w.translate_coordinates(top, 0, 0)
        if p and len(p) == 3:
            p = p[1:] if p[0] else None
        return p[1] if p else None

    def cont_reset(self, ok):
        """a chapter was opened: start again from it"""
        ok = bool(ok) and SET.get('cont') is True
        # the same chapter drawn again (a verse chosen, a note synced…): the chapters added below stay as they are
        key = (self.tr, self.book, self.ch, self.size, self.view.get_left_margin()) if ok else None
        if key == getattr(self, 'cont_key', None) and self.cont_items:
            self.cont_cur = None   # the title at the top is set again from where you are
            GLib.idle_add(lambda: (self.cont_scrolled(self.scroll.get_vadjustment()), False)[1])
            return
        self.cont_key = key
        for it in self.cont_items:
            self.cont_box.remove(it[4])
        self.cont_items = []; self.cont_cur = None
        self.cont_ok = ok
        if self.cont_ok:
            GLib.idle_add(lambda: (self.cont_add(), False)[1])

    def cont_after(self, b, c):
        chs = STORE.chapters(self.tr, b)
        if c + 1 in chs:
            return b, c + 1
        books = [x for x, _ in STORE.books(self.tr)]
        if b in books and books.index(b) + 1 < len(books):
            b2 = books[books.index(b) + 1]; c2 = STORE.chapters(self.tr, b2)
            if c2:
                return b2, c2[0]
        return None

    def cont_add(self):
        if not self.cont_ok or len(self.cont_items) >= 150:
            return
        last = (self.cont_items[-1][0], self.cont_items[-1][1]) if self.cont_items else (self.book, self.ch)
        nx = self.cont_after(*last)
        rows = STORE.chapter(self.tr, nx[0], nx[1]) if nx else []
        if not rows:
            return
        b, c = nx
        tv = Gtk.TextView(editable=False, cursor_visible=False, can_focus=False, wrap_mode=Gtk.WrapMode.WORD_CHAR,
                          left_margin=self.view.get_left_margin(), right_margin=self.view.get_right_margin(),
                          top_margin=24, bottom_margin=10, pixels_below_lines=6, pixels_inside_wrap=self.view.get_pixels_inside_wrap())
        tv.add_css_class('kjt-bible')
        tv.set_direction(Gtk.TextDirection.RTL if bible_dir(self.tr) else Gtk.TextDirection.LTR)
        buf = tv.get_buffer(); vt = self.view.get_buffer().get_tag_table()
        for nm in ('title', 'vn', 'vt', 'cm', 'cmv'):
            src = vt.lookup(nm)
            if src is None:
                continue
            n = buf.create_tag(nm)
            for prop in ('family', 'weight', 'scale', 'rise', 'foreground-rgba', 'pixels-below-lines', 'size-points'):
                try:
                    if src.get_property(prop.replace('-rgba', '') + '-set' if prop != 'size-points' else 'size-set') or prop in ('family', 'scale', 'weight'):
                        n.set_property(prop, src.get_property(prop))
                except Exception:
                    pass
        end = buf.get_end_iter
        buf.insert_with_tags_by_name(end(), '%s %d\n' % (book_name(b, tr=self.tr), c), 'title')
        starts = []
        marks = STUDY.in_chapter(self.tr, b, c)
        from .commentary import marked
        from .core import canon as _canon
        cm = marked(self.tr, _canon(b), c) if SET.get('fathers_marks') is not False else ()
        for v, txt in rows:
            starts.append((end().get_offset(), v))
            buf.insert_with_tags_by_name(end(), ' %d' % v if v in cm else ' %d ' % v, 'vn')
            if v in cm:
                buf.insert_with_tags_by_name(end(), ' ☦ ', 'cm'); buf.apply_tag_by_name('cmv', buf.get_iter_at_offset(starts[-1][0] + 1), end())
            t0 = end().get_offset()
            from .richtext import bare as _bare, NASKH as _NK
            pt = re.sub(r'<[^>]+>', '', txt).strip()
            buf.insert_with_tags_by_name(end(), (_bare(pt) if vt.lookup('vt') is not None and vt.lookup('vt').get_property('family') == _NK else pt) + ' ', 'vt')
            rec = marks.get(v)   # 4.29: its bookmarks in their Study Pads' colour, as in the chapter above
            if rec:
                from . import paper
                cols = [STUDY.pad_color(x) for x in (rec.get('tags') or [])] if SET.get('pad_colours') is not False else []
                cols = [k.lstrip('#') for k in cols if k and len(k.lstrip('#')) == 6]
                if cols:
                    hx = cols[0]; dk = paper.is_dark(); nm = 'pad-' + hx + ('d' if dk else '')
                    tg = buf.get_tag_table().lookup(nm)
                    if not tg:
                        rgb_ = tuple(int(hx[k:k + 2], 16) for k in (0, 2, 4))
                        tg = buf.create_tag(nm, background='rgba(%d,%d,%d,%.2f)' % (rgb_ + ((0.55,) if dk else (0.33,))))
                else:
                    tg = buf.get_tag_table().lookup('bm') or buf.create_tag('bm', underline=Pango.Underline.SINGLE, underline_rgba=Gdk.RGBA(red=0.79, green=0.64, blue=0.15, alpha=0.9))
                buf.apply_tag(tg, buf.get_iter_at_offset(t0), end())
        # 4.29: a click on a verse chooses it, as in the chapter above: this chapter becomes the one in full, with the
        # verse at the same place on the screen (nothing jumps)
        def clicked(g, n, x, y, tv=tv, starts=starts, b=b, c=c):
            if n != 1 or tv.get_buffer().get_has_selection():
                return
            bx, by = tv.window_to_buffer_coords(Gtk.TextWindowType.WIDGET, int(x), int(y))
            ok, it = tv.get_iter_at_location(bx, by)
            if not ok:
                return
            off = it.get_offset(); v = 0; so = 0
            for o, vv in starts:
                if o <= off:
                    v, so = vv, o
            if not v:
                return
            if any(t.get_property('name') == 'cmv' for t in it.get_tags()):   # 4.64
                self.open_verse_fathers(b, c, v); return
            try:
                r = tv.get_iter_location(tv.get_buffer().get_iter_at_offset(so))
                wx, wy = tv.buffer_to_window_coords(Gtk.TextWindowType.WIDGET, r.x, r.y)
                p = tv.translate_coordinates(self.scroll, wx, wy)
                yy = (p[2] if len(p) == 3 else p[1]) if p else None
                self.keep_at = max(0, int(yy)) if yy is not None else None
            except Exception:
                self.keep_at = None
            self.go(b, c, v)
        gc = Gtk.GestureClick(); gc.connect('released', clicked); tv.add_controller(gc)
        hand_cursor(tv, ('cmv',))
        open_btn = Gtk.Button(label='↗ %s %d' % (book_name(b, tr=self.tr), c), tooltip_text=_('Open this chapter (to listen, mark verses, compare)'), halign=Gtk.Align.START, margin_start=24)
        open_btn.add_css_class('flat')
        open_btn.connect('clicked', lambda *_: self.go(b, c))
        from .journey import MarkBar
        host = self
        class _P:  # what the "Mark as read" bar needs, for this added chapter
            book, ch = b, c
            win = host.win
            open_ref = host.open_ref
        bar = MarkBar(_P()); bar.chapter_shown()
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL); box.add_css_class('kjt-cont')
        box.append(tv); box.append(bar); box.append(open_btn)
        self.cont_box.append(box)
        self.cont_items.append((b, c, tv, bar, box))

    def cont_scrolled(self, adj):
        if not self.cont_ok:
            return
        val, page, up = adj.get_value(), adj.get_page_size(), adj.get_upper()
        # near the end: add the next chapter (one at a time, while you read; nothing moves)
        if up - (val + page) < page * 2.5 and not getattr(self, 'cont_pending', 0):
            def later():
                self.cont_pending = 0; self.cont_add(); return False
            self.cont_pending = GLib.idle_add(later)
        # which chapter is being read: shown at the top, and kept for the next time the app opens
        cur = (self.book, self.ch)
        for b, c, tv, bar, box in self.cont_items:
            y = self.top_y(box)
            if y is None or box.get_height() <= 0:
                break   # just added, not placed yet
            if y <= val + page * 0.4:
                cur = (b, c)
            else:
                break
        if cur != self.cont_cur:
            self.cont_cur = cur
            self.where.set_label('%s %d' % (book_name(cur[0], tr=self.tr), cur[1]) + (' · ' + self.abbr(self.tr) if self.compact else ''))
            SET.set('book', cur[0]); SET.set('ch', cur[1])

    def content_y(self, it):
        """2.15: the place of a piece of text in the scrolled page, counting what is above the text"""
        r = self.view.get_iter_location(it)
        wx, wy = self.view.buffer_to_window_coords(Gtk.TextWindowType.WIDGET, r.x, r.y)
        top = self.scroll.get_child().get_child() if isinstance(self.scroll.get_child(), Gtk.Viewport) else self.scroll.get_child()
        p = self.view.translate_coordinates(top, wx, wy)
        if p and len(p) == 3:
            p = p[1:] if p[0] else None
        return (p[1] if p else wy), r.height

    def scroll_to_verse(self, v, tries=12, at=70):
        if v not in self.vnum:
            return
        def go():
            it = self.view.get_buffer().get_iter_at_offset(self.vpos[self.vnum.index(v)])
            y, _h = self.content_y(it)
            adj = self.scroll.get_vadjustment()
            if adj.get_upper() - adj.get_page_size() < y - 60 and go.n > 0:
                go.n -= 1; return True          # not laid out yet: try again in a moment
            adj.set_value(max(0, min(y - at, adj.get_upper() - adj.get_page_size())))
            self.view.get_buffer().place_cursor(it)      # the hidden cursor stays where you read
            return False
        go.n = tries
        GLib.timeout_add(40, go)

    def audio_verse(self, v, follow=True):
        """2.13: the verse being read glows, and the page follows it (as on the website and the phone)"""
        buf = self.view.get_buffer(); t = buf.get_tag_table()
        if not t.lookup('now'):
            from .paper import is_dark
            dark = is_dark()
            buf.create_tag('now', background='rgba(243,197,72,%s)' % ('0.30' if dark else '0.38'))
        buf.remove_tag_by_name('now', buf.get_start_iter(), buf.get_end_iter())
        if not v or v not in self.vnum:
            return
        i = self.vnum.index(v)
        a, b = buf.get_iter_at_offset(self.vpos[i] + 1), buf.get_iter_at_offset(self.vend[i])
        buf.apply_tag_by_name('now', a, b)
        if follow:
            y1, _h = self.content_y(a); y2, h2 = self.content_y(b)
            adj = self.scroll.get_vadjustment(); top = adj.get_value(); page = adj.get_page_size()
            if y1 < top + 40 or y2 + h2 > top + page - 60:
                self.auto_scroll_until = time.time() + 1
                adj.set_value(max(0, min(y1 - page / 4, adj.get_upper() - page)))

    def listen_here(self):
        """2.13: Listen from here (the first chosen verse)"""
        if self.sel:
            self.win.audio.from_verse(self.tr, self.book, self.ch, min(self.sel))

    def top_verse(self):
        """the verse at the top of the screen (kept, to continue reading there)"""
        if not self.vpos:
            return 0
        # 2.15: from the page's place to the text's own place (the chapter's heading box is above the text)
        top = self.scroll.get_child().get_child() if isinstance(self.scroll.get_child(), Gtk.Viewport) else self.scroll.get_child()
        p = self.view.translate_coordinates(top, 0, 0)
        if p and len(p) == 3:
            p = p[1:] if p[0] else None
        off = p[1] if p else 0
        wy = int(self.scroll.get_vadjustment().get_value()) + 40 - off
        if wy < 0:
            return self.vnum[0] if self.vnum else 0
        bx, by = self.view.window_to_buffer_coords(Gtk.TextWindowType.WIDGET, self.view.get_left_margin() + 6, wy)
        ok, it = self.view.get_iter_at_location(bx, by)     # (the nearest place, even between words)
        i = bisect.bisect_right(self.vpos, it.get_offset()) - 1
        return self.vnum[i] if i >= 0 else 0

    def remember_place(self, *_):
        if getattr(self, 'place_timer', 0):
            GLib.source_remove(self.place_timer)
        def keep():
            self.place_timer = 0
            v = self.top_verse()
            if v:
                SET.set('place', {'tr': self.tr, 'book': self.book, 'ch': self.ch, 'v': v})
            return False
        self.place_timer = GLib.timeout_add(700, keep)

    def mark_selection(self):
        """only the 'chosen' colour changes: the chapter is not drawn again"""
        buf = self.view.get_buffer()
        buf.remove_tag_by_name('sel', buf.get_start_iter(), buf.get_end_iter())
        for i, v in enumerate(self.vnum):
            if v in self.sel:
                buf.apply_tag_by_name('sel', buf.get_iter_at_offset(self.vpos[i] + 1), buf.get_iter_at_offset(self.vend[i]))
        # GTK sometimes keeps the old look of the line beside its hidden cursor: have every line drawn afresh
        GLib.idle_add(self.redraw_text)
        self.update_bar()

    def redraw_text(self):
        buf = self.view.get_buffer()
        if self.sel and self.sel[0] in self.vnum and not buf.get_has_selection():
            buf.place_cursor(buf.get_iter_at_offset(self.vpos[self.vnum.index(self.sel[0])]))   # the hidden cursor rests at the first chosen verse
        self.view.queue_draw()
        return False

    def verse_at(self, x, y):
        bx, by = self.view.window_to_buffer_coords(Gtk.TextWindowType.WIDGET, int(x), int(y))
        ok, it = self.view.get_iter_at_location(bx, by)
        if not ok or not self.vpos:
            return 0
        i = bisect.bisect_right(self.vpos, it.get_offset()) - 1
        return self.vnum[i] if i >= 0 else 0

    def cursor_here(self, g, n, x, y):
        if g.get_current_event_state() & Gdk.ModifierType.SHIFT_MASK:
            return
        bx, by = self.view.window_to_buffer_coords(Gtk.TextWindowType.WIDGET, int(x), int(y))
        ok, it = self.view.get_iter_at_location(bx, by)
        if ok:
            self.view.get_buffer().place_cursor(it)

    def on_press(self, g, n, x, y):
        self.press = (x, y, GLib.get_monotonic_time())

    def drop_text_selection(self):
        buf = self.view.get_buffer()
        if buf.get_has_selection():
            it = buf.get_iter_at_mark(buf.get_insert()); buf.select_range(it, it)
        return False

    def on_click(self, g, n, x, y):
        """a click (even a shaky one, or a double click) chooses a verse; only a real drag selects words to copy"""
        px, py, t0 = self.press
        moved = math.hypot(x - px, y - py)
        quick = (GLib.get_monotonic_time() - t0) < 350000
        if self.view.get_buffer().get_has_selection() and n == 1 and moved > 14 and not quick:
            return                                   # a real drag: keep the words chosen, for Ctrl+C
        self.drop_text_selection(); GLib.idle_add(self.drop_text_selection); GLib.timeout_add(120, self.drop_text_selection)
        x, y = (px, py) if moved > 0 else (x, y)
        bx, by = self.view.window_to_buffer_coords(Gtk.TextWindowType.WIDGET, int(x), int(y))
        ok, it = self.view.get_iter_at_location(bx, by)
        if ok:
            for t in it.get_tags():
                nm = t.get_property('name') or ''
                if nm.startswith('link:'):
                    self.win.open_link(nm[5:]); return
                if nm.startswith('ms:'):
                    from . import measures
                    measures.card(self.win, self.view, x, y, nm[3:]); return
                if nm == 'cmv':
                    v = self.verse_at(x, y)
                    if v:
                        self.open_verse_fathers(self.book, self.ch, v); return
                if nm in ('note', 'notetext'):
                    v = self.verse_at(x, y)
                    if v:
                        self.sel = [v]; self.mark_selection(); self.note(); return
        v = self.verse_at(x, y)
        if not v:
            return
        self.tap(v, g.get_current_event_state() if g else 0)

    def open_verse_fathers(self, b, c, v):
        """4.64: what the Church Fathers say on one verse, without choosing the verse"""
        self.cm_at = (b, c, v)
        if self.hf_btn.get_active() and self.osv.get_show_sidebar() and self.side.get_visible_child_name() == 'hf':
            self.show_fathers()
        elif self.hf_btn.get_active():
            self.side_show('hf')
        else:
            self.hf_btn.set_active(True)

    def tap(self, v, st=0):
        """as on the website: click the first verse, then the last one, and everything between is chosen.
        Click the chosen verse again to let it go; another verse after a range makes the range reach it.
        Shift+click: from the first chosen verse to this one. Ctrl+click: add or take away one verse."""
        self.cm_at = None
        anchor = getattr(self, 'anchor', 0)
        if st & Gdk.ModifierType.SHIFT_MASK and self.sel and anchor:
            a, b = min(anchor, v), max(anchor, v)
            self.sel = list(range(a, b + 1))
        elif st & CTRL:
            self.sel = sorted(set(self.sel) ^ {v}); self.anchor = v
        elif not self.sel:
            self.sel = [v]; self.anchor = v
        elif v in self.sel:
            # 4.29: the chosen verse again: let it go; the first or last of several: it is left out;
            # one in the middle: only that one stays chosen
            if self.sel == [v]:
                self.sel = []
            elif v in (min(self.sel), max(self.sel)):
                self.sel = [x for x in self.sel if x != v]
            else:
                self.sel = [v]; self.anchor = v
        else:
            # 4.29: verses chosen and another one clicked: everything between (even when the first has scrolled out of
            # sight). To start afresh: ✕ on the bar of the chosen verses
            a, b = min(min(self.sel), v), max(max(self.sel), v)
            self.anchor = min(self.sel) if v > min(self.sel) else max(self.sel); self.sel = list(range(a, b + 1))
        self.mark_selection()
        if self.osv.get_show_sidebar():
            self.refresh_side()

    def current(self):
        """the bookmark the chosen verse already has (or None)"""
        return STUDY.in_chapter(self.tr, self.book, self.ch).get(min(self.sel)) if self.sel else None

    def update_bar(self):
        if not self.sel:
            self.bar.set_reveal_child(False); return
        a, b = min(self.sel), max(self.sel)
        self.sel_label.set_label(ref_fix('%s %d:%d%s' % (book_name(self.book, tr=self.tr), self.ch, a, '–%d' % b if b > a else ''), tr=self.tr))
        self.less_btn.set_visible(len(self.sel) > 1); self.more_btn.set_sensitive(b < (max(self.vnum) if self.vnum else b))
        r = self.current()
        self.fill_pads(r)
        if r:
            bits = [_('Bookmarked')] + ([_('note') + ': ' + r['note'].strip()[:60]] if r.get('note') else []) + [STUDY.pad_label(t) for t in (r.get('tags') or [])]
            self.sel_state.set_label(' · '.join(bits))
        else:
            self.sel_state.set_label(_('Not bookmarked yet') + (' · ' + _('for more verses, click the last one') if len(self.sel) == 1 else ''))
        self.bm_btn.get_parent().set_visible(not r); self.del_btn.get_parent().set_visible(bool(r)); self.edit_btn.get_parent().set_visible(bool(r))
        self.note_btn.label.set_label(_('Edit note') if r and r.get('note') else _('Note'))
        self.here_btn.get_parent().set_visible(self.win.audio.has_audio(self.tr, self.book, self.ch))
        self.bar.set_reveal_child(True)

    def unselect(self):
        self.sel = []; self.mark_selection()

    def selected_text(self):
        rows = dict(STORE.chapter(self.tr, self.book, self.ch))
        a, b = min(self.sel), max(self.sel)
        txt = ' '.join(re.sub(r'<[^>]+>', '', rows.get(v, '')).strip() for v in range(a, b + 1) if v in rows)
        return '“%s”\n— %s (%s)' % (txt, self.sel_label.get_label(), bible_name(self.tr).split(' · ')[0])

    def copy(self):
        Gdk.Display.get_default().get_clipboard().set(self.selected_text()); self.win.toast(_('Copied'))

    def bookmark(self, color=None):
        a, b = min(self.sel), max(self.sel)
        old = self.current()
        r = STUDY.save(self.tr, self.book, self.ch, a, b if b > a else 0, color=color)
        if old is None:
            self.win.toast(('Highlighted: ' if color else 'Bookmarked: ') + self.sel_label.get_label(), undo=lambda: STUDY.delete(r))
        elif color and color != old.get('color'):
            prev = old.get('color')
            self.win.toast(_('Colour changed'), undo=lambda: STUDY.set_color(r, prev))
        GLib.idle_add(lambda: (self.update_bar(), False)[1])
        return r

    def fill_pads(self, r):
        """the Study Pads beside the chosen verses: click one to put the verses in it (or take them out)"""
        while self.colors.get_first_child():
            self.colors.remove(self.colors.get_first_child())
        on = set((r or {}).get('tags') or [])
        for p in STUDY.pads():
            t = p['tag']; hx = STUDY.pad_color(t) or '#c9a227'
            b = Gtk.ToggleButton(active=t in on, valign=Gtk.Align.CENTER, tooltip_text=(_('Take out of the Study Pad') if t in on else _('Highlight in the Study Pad')) + ': ' + STUDY.pad_name(t))
            b.add_css_class('kjt-padchip')
            row = Gtk.Box(spacing=6); dot = Gtk.DrawingArea(content_width=12, content_height=12, valign=Gtk.Align.CENTER)
            rgb = Gdk.RGBA(); rgb.parse(hx)
            dot.set_draw_func(lambda _a, cr, w, h, rgb=rgb: (cr.set_source_rgba(rgb.red, rgb.green, rgb.blue, 1), cr.arc(w / 2, h / 2, min(w, h) / 2, 0, 6.2832), cr.fill()))
            row.append(dot); lb = Gtk.Label(label=STUDY.pad_label(t), max_width_chars=18, ellipsize=Pango.EllipsizeMode.END); row.append(lb); b.set_child(row)
            b.connect('toggled', lambda b, t=t: self.toggle_pad(t, b.get_active()))
            self.colors.append(b)
        nb = Gtk.Button(label='＋ ' + _('New Study Pad'), valign=Gtk.Align.CENTER); nb.add_css_class('flat'); nb.connect('clicked', lambda *_a: self.pads())
        self.colors.append(nb)

    def toggle_pad(self, t, on):
        r = self.current()
        if r is None:
            if not on:
                return
            a, b = min(self.sel), max(self.sel)
            r = STUDY.save(self.tr, self.book, self.ch, a, b if b > a else 0)
        tags = [x for x in (r.get('tags') or []) if x != t] + ([t] if on else [])
        STUDY.set_tags(r, tags)
        GLib.idle_add(lambda: (self.update_bar(), False)[1])

    def uncolor(self):
        r = self.current()
        if r and r.get('color'):
            prev = r['color']; STUDY.set_color(r, None)
            self.win.toast(_('Colour removed (the bookmark stays)'), undo=lambda: STUDY.set_color(r, prev))

    def remove(self):
        """remove the bookmark (and its colour, note and Study Pads), with Undo"""
        r = self.current()
        if not r:
            return
        keep = dict(r)
        STUDY.delete(r)
        def undo():
            n = STUDY.save(keep['translation'], keep['book'], int(keep['chapter']), int(keep.get('verse') or 1), int(keep.get('verse_end') or 0), color=keep.get('color'))
            if keep.get('note'):
                STUDY.set_note(n, keep['note'])
            if keep.get('tags'):
                STUDY.set_tags(dict(n, note=keep.get('note', '')), keep['tags'])
        self.win.toast(_('Bookmark removed:') + ' ' + self.sel_label.get_label(), undo=undo)

    def record(self):
        return STUDY.in_chapter(self.tr, self.book, self.ch).get(min(self.sel)) or self.bookmark()

    def note(self):
        r = self.record()
        d = Adw.AlertDialog(heading=_('Note'), body=self.sel_label.get_label())
        tvw = Gtk.TextView(wrap_mode=Gtk.WrapMode.WORD_CHAR, top_margin=8, bottom_margin=8, left_margin=8, right_margin=8)
        tvw.get_buffer().set_text(r.get('note') or '')
        sc = Gtk.ScrolledWindow(min_content_height=150, min_content_width=260); sc.set_child(tvw); sc.add_css_class('card')
        d.set_extra_child(sc)
        d.add_response('cancel', 'Cancel')
        if r.get('note'):
            d.add_response('delete', _('Delete note')); d.set_response_appearance('delete', Adw.ResponseAppearance.DESTRUCTIVE)
        d.add_response('save', 'Save'); d.set_response_appearance('save', Adw.ResponseAppearance.SUGGESTED)
        def resp(dlg, res):
            if res == 'save':
                b = tvw.get_buffer(); STUDY.set_note(r, b.get_text(b.get_start_iter(), b.get_end_iter(), False).strip()[:5000])
            elif res == 'delete':
                old = r.get('note', ''); STUDY.set_note(r, '')
                self.win.toast(_('Note deleted'), undo=lambda: STUDY.set_note(r, old))
        d.connect('response', resp); d.present(self.win)
        GLib.idle_add(lambda: (tvw.grab_focus(), False)[1])

    def pads(self):
        r = self.record()
        d = Adw.AlertDialog(heading=_('Study Pads'), body=self.sel_label.get_label())
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=6)
        checks = {}
        for p in STUDY.pads():
            cb = Gtk.CheckButton(label=STUDY.pad_label(p['tag'])); cb.set_active(p['tag'] in (r.get('tags') or [])); box.append(cb); checks[p['tag']] = cb
        new = Gtk.Entry(placeholder_text=_('A new Study Pad: type its name')); box.append(new)
        d.set_extra_child(box)
        d.add_response('cancel', 'Cancel'); d.add_response('save', 'Save'); d.set_response_appearance('save', Adw.ResponseAppearance.SUGGESTED)
        def resp(dlg, res):
            if res != 'save':
                return
            tags = [t for t, cb in checks.items() if cb.get_active()]
            if new.get_text().strip():
                tags.append(STUDY.new_pad(new.get_text()))
            STUDY.set_tags(r, tags)
        d.connect('response', resp); d.present(self.win)

    def on_key(self, c, keyval, code, state):
        if isinstance(self.get_root().get_focus(), (Gtk.Text, Gtk.Entry, Gtk.SearchEntry, Gtk.TextView)) and self.get_root().get_focus() is not self.view:
            return False
        ctrl = state & CTRL
        shift = state & Gdk.ModifierType.SHIFT_MASK
        plain = not (state & (CTRL | Gdk.ModifierType.ALT_MASK | Gdk.ModifierType.SHIFT_MASK))
        if isinstance(self.get_root().get_focus(), (Gtk.Button, Gtk.CheckButton, Gtk.Switch, Gtk.DropDown)) and keyval in (Gdk.KEY_Up, Gdk.KEY_Down, Gdk.KEY_space):
            return False                      # moving between buttons with the keyboard
        if keyval in (Gdk.KEY_Left,) and plain:
            self.step(1 if _rtl() else -1); return True   # 4.49: Arabic turns its pages the other way
        if keyval in (Gdk.KEY_Right,) and plain:
            self.step(-1 if _rtl() else 1); return True
        # 2.15: the arrows, Page Up/Down, Space, Home and End scroll the text
        adj = self.scroll.get_vadjustment(); page = adj.get_page_size(); top = adj.get_value(); bottom = adj.get_upper() - page
        move = {Gdk.KEY_Down: 56, Gdk.KEY_Up: -56, Gdk.KEY_KP_Down: 56, Gdk.KEY_KP_Up: -56,
                Gdk.KEY_Page_Down: page * 0.9, Gdk.KEY_Page_Up: -page * 0.9, Gdk.KEY_space: (-page if shift else page) * 0.9}.get(keyval)
        if move is not None and (plain or keyval == Gdk.KEY_space):
            if move > 0 and top >= bottom - 1 and keyval in (Gdk.KEY_Page_Down, Gdk.KEY_space):
                self.step(1); return True    # at the end of the chapter: the next one
            if move < 0 and top <= 0 and keyval == Gdk.KEY_Page_Up:
                self.step(-1); return True
            adj.set_value(max(0, min(bottom, top + move))); self.win.audio.user_scrolled(); return True
        if keyval in (Gdk.KEY_Home, Gdk.KEY_End) and (plain or ctrl):
            adj.set_value(0 if keyval == Gdk.KEY_Home else bottom); return True
        if keyval == Gdk.KEY_f and ctrl:
            self.search_btn.set_active(True); self.sentry.grab_focus(); return True
        if keyval == Gdk.KEY_c and ctrl and self.sel and not self.view.get_buffer().get_has_selection():
            self.copy(); return True
        if keyval in (Gdk.KEY_plus, Gdk.KEY_equal, Gdk.KEY_KP_Add) and ctrl:
            self.zoom(1.1); return True
        if keyval in (Gdk.KEY_minus, Gdk.KEY_KP_Subtract) and ctrl:
            self.zoom(1 / 1.1); return True
        if keyval == Gdk.KEY_0 and ctrl:
            self.zoom(0); return True
        if keyval == Gdk.KEY_Escape and self.sel:
            self.unselect(); return True
        return False

    # ---------- right click (or a long press): what to do with the verse ----------
    def on_menu(self, g, n, x, y):
        v = self.verse_at(x, y)
        if not v:
            return
        if v not in self.sel:
            self.sel = [v]; self.mark_selection()
        return

    def old_menu(self, x, y):
        pop = Gtk.Popover(has_arrow=True); pop.set_parent(self.view)
        r = Gdk.Rectangle(); r.x, r.y, r.width, r.height = int(x), int(y), 1, 1; pop.set_pointing_to(r)
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2, margin_top=6, margin_bottom=6, margin_start=6, margin_end=6)
        box.append(Gtk.Label(label=self.sel_label.get_label(), xalign=0, css_classes=['heading'], margin_start=6, margin_bottom=4))
        for icon, label, fn in (('kjt-copy-symbolic', 'Copy', self.copy), ('kjt-study-symbolic', 'Bookmark', self.bookmark), ('kjt-note-symbolic', 'Write a note', self.note),
                                ('kjt-tag-symbolic', 'Put in a Study Pad', self.pads), (None, None, None),
                                ('kjt-cross-symbolic', 'The Church Fathers on it', lambda: self.side_show('hf')), ('kjt-route-symbolic', 'Cross-references', lambda: self.side_show('xref')),
                                ('kjt-globe-symbolic', 'Greek and Hebrew words', lambda: self.side_show('words')), ('kjt-compare-symbolic', 'Compare with another Bible', lambda: self.cmp_btn.popup()),
                                ('kjt-listen-symbolic', 'Listen to this chapter', self.listen), ('kjt-map-symbolic', 'Places on the map', self.map)):
            if icon is None:
                box.append(Gtk.Separator(margin_top=3, margin_bottom=3)); continue
            b = Gtk.Button(); b.add_css_class('flat')
            row = Gtk.Box(spacing=10); row.append(Gtk.Image(icon_name=icon)); row.append(Gtk.Label(label=_(label), xalign=0)); b.set_child(row)
            b.connect('clicked', lambda _b, fn=fn: (pop.popdown(), fn())); box.append(b)
        pop.set_child(box)
        pop.connect('closed', lambda p: GLib.idle_add(lambda: (p.unparent(), False)[1]))
        pop.popup()

    def refresh_side(self):
        what = self.side.get_visible_child_name()
        if what == 'hf':
            self.show_fathers()
        elif what == 'xref':
            self.show_xref()
        elif what == 'words':
            self.show_words()

    # ---------- the people and places of the chapter ----------
    def fill_info(self, marks):
        """above the chapter, as on the website: your bookmarks and notes here, the people and places, the Church Fathers"""
        while self.info.get_first_child():
            self.info.remove(self.info.get_first_child())
        recs = {}
        for v, r in marks.items():
            recs.setdefault(r['id'], (int(r.get('verse') or v), r))
        mine = sorted(recs.values(), key=lambda x: x[0])
        if mine:
            notes = sum(1 for _, r in mine if r.get('note'))
            row = Gtk.Box(spacing=8)
            row.append(Gtk.Label(label=('📝 ' if notes else '🔖 ') + _('Your notes and bookmarks in this chapter: %d') % len(mine), xalign=0, hexpand=True, wrap=True, wrap_mode=Pango.WrapMode.WORD_CHAR))
            nb = Gtk.Button(label=_('Next ↓'), tooltip_text=_('Go to the next one')); nb.add_css_class('flat')
            nb.connect('clicked', lambda *_: self.next_mark(mine)); row.append(nb)
            self.info.append(row)
            fb = Gtk.FlowBox(selection_mode=Gtk.SelectionMode.NONE, max_children_per_line=8, min_children_per_line=1, column_spacing=4, row_spacing=4)
            for v, r in mine:
                ve = int(r.get('verse_end') or 0)
                lab = '%d%s' % (v, '–%d' % ve if ve > v else '') + (' ✎' if r.get('note') else '') + ''.join('  ' + STUDY.pad_label(t) for t in (r.get('tags') or [])[:2])
                b = Gtk.Button(label=lab, tooltip_text=(r.get('note') or '').strip()[:300] or 'Bookmark')
                b.get_child().set_ellipsize(Pango.EllipsizeMode.END); b.get_child().set_max_width_chars(28)
                b.add_css_class('kjt-chip'); b.add_css_class('kjt-chip-none')
                pc = STUDY.pad_color((r.get('tags') or [''])[0]) if r.get('tags') and SET.get('pad_colours') is not False else ''
                if pc:
                    from .ui import tint
                    tint(b, pc)
                b.connect('clicked', lambda _b, v=v, ve=ve: self.choose_range(v, ve))
                rc = Gtk.GestureClick(button=3); rc.connect('pressed', lambda *_a, v=v, ve=ve: (self.choose_range(v, ve), self.edit())); b.add_controller(rc)
                b.set_tooltip_text(((r.get('note') or '').strip()[:300] + '\n' if r.get('note') else '') + _('Click to choose it · right-click to edit'))
                fb.append(b)
            self.info.append(fb)
        names = self.chapter_names()
        missing = not read_file('maps/places.json') or not read_file('dictionary/people.json')
        if names or missing:
            # 2.53: one folded line, the same on the website and in the Android app: "👤 10 people & 📍 5 places in this
            # chapter ▸"; opened, a button for each name. Folded or open is remembered.
            np = sum(1 for n in names if n[2] == 'person'); nl = len(names) - np
            ex = Gtk.Expander(label=pp_title(np, nl, lang()) if names else _('People and places in this chapter'), expanded=bool(SET.get('pp_open')))
            ex.add_css_class('kjt-pp-head'); ex.get_label_widget().set_wrap(True); ex.get_label_widget().set_xalign(0)
            box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=6, margin_top=6)
            if names:
                fb = Gtk.FlowBox(selection_mode=Gtk.SelectionMode.NONE, max_children_per_line=12, min_children_per_line=1, column_spacing=6, row_spacing=6)
                for i, n, kind in names:
                    b = Gtk.Button(label=('📍 ' if kind == 'place' else '👤 ') + n, tooltip_text=_('Open in the Bible Dictionary')); b.add_css_class('kjt-pp'); b.get_child().set_ellipsize(Pango.EllipsizeMode.END)
                    b.connect('clicked', lambda _b, i=i: self.win.open_dict(i)); fb.append(b)
                box.append(fb)
            if missing:
                # 2.47: without the dictionary and the maps only the best-known people are known: keep the rest with one click
                b = Gtk.Button(label='📚 ' + _('Show the people and places of each chapter'), halign=Gtk.Align.START, tooltip_text=_('Keeps the Bible Dictionary and the maps on this device'))
                b.add_css_class('pill'); b.get_child().set_wrap(True); b.get_child().set_wrap_mode(Pango.WrapMode.WORD_CHAR)   # fits a phone
                def keep(*_a):
                    from .downloads import DL
                    DL.start({'dict': [lang()], 'maps': True}); self.win.toast(_('Downloading…'))
                b.connect('clicked', keep); box.append(b)
            ex.set_child(box)
            ex.connect('notify::expanded', lambda e, _p: SET.set('pp_open', e.get_expanded()))
            self.info.append(ex)
        strip = self.pictures_strip()
        if strip:
            self.info.append(strip)
        d = read_file('fathers/%s.json.gz' % canon(self.book))
        from .commentary import sayings
        n = len(sayings(d, self.tr, canon(self.book), self.ch)) if d else 0
        if n:
            b = Gtk.Button(label='☦ ' + _('The Church Fathers on this chapter: %d') % n, halign=Gtk.Align.START); b.add_css_class('flat')
            b.get_child().set_wrap(True); b.get_child().set_xalign(0)   # 2.36: wraps on a phone instead of widening the page
            b.connect('clicked', lambda *_: (setattr(self, 'sel', []), setattr(self, 'cm_at', None), self.mark_selection(), self.hf_btn.set_active(True), self.side_show('hf')))
            self.info.append(b)
        self.info.set_visible(bool(self.info.get_first_child()))

    # ---------- 4.25: pictures beside the text: a small map of the chapter's places and the icons of its people ----------
    def pictures_strip(self):
        if SET.get('pics') is False:
            return None
        import os
        from .chapter_people import PEOPLE
        key = '%s.%d' % (canon(self.book), self.ch)
        sdir = os.path.join(os.path.dirname(__file__), 'saints')
        people = [(r[0], _(r[1])) for r in PEOPLE if (' ' + r[2] + ' ').find(' ' + key + ' ') >= 0 and os.path.exists(os.path.join(sdir, r[0] + '.jpg'))]
        from .maps import M
        if not M.ok:
            try:
                M.load()
            except Exception:
                pass
        places = [p for p in getattr(M, 'P', []) if any(v.startswith(key + '.') for v in p['v'])] if M.ok else []
        if not people and not places:
            return None
        row = Gtk.Box(spacing=12, margin_top=4)
        if places:
            row.append(self.mini_map(places))
        if people:
            names = {}
            try:
                idx = read_file('dictionary/%s-index.json' % lang()) or {}
                names = {e['id']: e['t'] for e in idx.get('entries', [])}
            except Exception:
                pass
            for pid, nm in people[:8]:
                row.append(self.face(os.path.join(sdir, pid + '.jpg'), (names.get(pid) or nm).split(' (')[0], pid))
        sw = Gtk.ScrolledWindow(vscrollbar_policy=Gtk.PolicyType.NEVER, hscrollbar_policy=Gtk.PolicyType.AUTOMATIC, propagate_natural_height=True)
        sw.set_child(row)
        return sw

    def mini_map(self, places):
        from .maps import M
        import cairo
        xs = [p['x'] for p in places]; ys = [p['y'] for p in places]
        x0, x1, y0, y1 = min(xs), max(xs), min(ys), max(ys)
        span = max(x1 - x0, (y1 - y0) * 1.4, 60); pad = span * 0.18
        w = span + 2 * pad; h = w / 1.4; vx = (x0 + x1) / 2 - w / 2; vy = (y0 + y1) / 2 - h / 2
        da = Gtk.DrawingArea(content_width=168, content_height=120, tooltip_text=_('Open the map of this chapter'))
        def draw(_a, cr, W, H):
            k = W / w
            cr.save(); cr.rectangle(0, 0, W, H); cr.clip()
            cr.set_source_rgb(0.84, 0.90, 0.94); cr.paint()
            cr.scale(k, k); cr.translate(-vx, -vy)
            def poly(parts, close):
                for pts, closed in parts:
                    cr.move_to(*pts[0])
                    for q in pts[1:]:
                        cr.line_to(*q)
                    if closed or close:
                        cr.close_path()
            poly(M.land, True); cr.set_source_rgb(0.945, 0.918, 0.847); cr.fill_preserve(); cr.set_source_rgb(0.73, 0.68, 0.56); cr.set_line_width(0.6 / k); cr.stroke()
            poly(M.lakes, True); cr.set_source_rgb(0.84, 0.90, 0.94); cr.fill()
            poly(M.rivers, False); cr.set_source_rgb(0.5, 0.65, 0.77); cr.set_line_width(0.9 / k); cr.stroke()
            # 4.26: places at the same spot are one mark; names never lie on top of each other (a name that finds no
            # free place beside its mark is left out)
            marks = []
            for p in places:
                if not any(abs(p['x'] - q['x']) * k < 4 and abs(p['y'] - q['y']) * k < 4 for q in marks):
                    marks.append(p)
            for p in marks:
                cr.arc(p['x'], p['y'], 3.2 / k, 0, 6.2832); cr.set_source_rgb(0.70, 0.15, 0.12); cr.fill_preserve(); cr.set_source_rgb(1, 1, 1); cr.set_line_width(0.8 / k); cr.stroke()
            if len(marks) <= 5:
                cr.select_font_face('Sans', cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); cr.set_font_size(9.5 / k)
                taken = [((p['x'] - vx) * k - 4, (p['y'] - vy) * k - 4, 8, 8) for p in marks]
                for p in marks:
                    t = M.nm(p) if hasattr(M, 'nm') else p['en']
                    ex = cr.text_extents(t); tw = ex.x_advance * k; th = 10
                    sx, sy = (p['x'] - vx) * k, (p['y'] - vy) * k
                    for cx, cy in ((sx + 5, sy - th / 2), (sx - 5 - tw, sy - th / 2), (sx - tw / 2, sy - 6 - th), (sx - tw / 2, sy + 6)):
                        box = (cx - 1, cy - 1, tw + 2, th + 2)
                        if cx < 1 or cy < 1 or cx + tw > W - 1 or cy + th > H - 1:
                            continue
                        if any(box[0] < o[0] + o[2] and o[0] < box[0] + box[2] and box[1] < o[1] + o[3] and o[1] < box[1] + box[3] for o in taken):
                            continue
                        taken.append(box)
                        bx, by = vx + cx / k, vy + (cy + th - 2) / k
                        cr.move_to(bx, by); cr.text_path(t); cr.set_source_rgb(1, 1, 1); cr.set_line_width(2.4 / k); cr.stroke()
                        cr.move_to(bx, by); cr.set_source_rgb(0.16, 0.13, 0.21); cr.show_text(t)
                        break
            cr.restore()
            cr.rectangle(0.5, 0.5, W - 1, H - 1); cr.set_source_rgb(0.85, 0.80, 0.71); cr.set_line_width(1); cr.stroke()
        da.set_draw_func(draw)
        g = Gtk.GestureClick(); g.connect('released', lambda *_a: self.win.map_chapter(self.book, self.ch)); da.add_controller(g)
        da.set_cursor(Gdk.Cursor.new_from_name('pointer', None))
        return da

    def face(self, path, name, pid):
        from gi.repository import GdkPixbuf
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=4, tooltip_text=name)
        try:
            pb = GdkPixbuf.Pixbuf.new_from_file_at_scale(path, 112, 112, True)
        except Exception:
            pb = None
        da = Gtk.DrawingArea(content_width=56, content_height=56, halign=Gtk.Align.CENTER)
        def draw(_a, cr, W, H):
            if pb is None:
                return
            r = min(W, H) / 2
            cr.save(); cr.arc(W / 2, H / 2, r - 1.5, 0, 6.2832); cr.clip()
            sc = (2 * r) / pb.get_width(); cr.scale(sc, sc)
            Gdk.cairo_set_source_pixbuf(cr, pb, 0, 0); cr.paint(); cr.restore()
            cr.arc(W / 2, H / 2, r - 1.5, 0, 6.2832); cr.set_source_rgb(0.79, 0.64, 0.15); cr.set_line_width(2); cr.stroke()
        da.set_draw_func(draw)
        box.append(da)
        lb = Gtk.Label(label=name, wrap=True, justify=Gtk.Justification.CENTER, max_width_chars=10, lines=2, ellipsize=Pango.EllipsizeMode.END)
        lb.add_css_class('caption'); box.append(lb)
        g = Gtk.GestureClick(); g.connect('released', lambda *_a: self.win.open_dict(pid)); box.add_controller(g)
        box.set_cursor(Gdk.Cursor.new_from_name('pointer', None))
        return box

    def choose_range(self, v, ve=0):
        self.anchor = v
        self.sel = list(range(v, max(v, ve) + 1)); self.mark_selection(); self.scroll_to_verse(v)

    def shrink(self):
        """take the last verse away from the choice"""
        if len(self.sel) > 1:
            self.sel = self.sel[:-1]; self.mark_selection()

    def grow(self):
        """add the next verse to the choice"""
        if not self.sel:
            return
        last = max(self.vnum) if getattr(self, 'vnum', None) else 999
        b = max(self.sel)
        if b < last:
            self.anchor = min(self.sel); self.sel = list(range(min(self.sel), b + 2)); self.mark_selection()

    def share(self):
        """2.46: copy, a picture, email or a text message"""
        from . import share
        rows = dict(STORE.chapter(self.tr, self.book, self.ch))
        a, b = min(self.sel), max(self.sel)
        txt = ' '.join(re.sub(r'<[^>]+>', '', rows.get(v, '')).strip() for v in range(a, b + 1) if v in rows)
        ref = '%s (%s)' % (self.sel_label.get_label(), bible_name(self.tr).split(' · ')[0])
        share.menu(self.win, '“%s”\n— %s\n\nbiblecorner.com' % (txt, ref), txt, ref)

    def share_picture(self):
        from . import picture
        rows = dict(STORE.chapter(self.tr, self.book, self.ch))
        a, b = min(self.sel), max(self.sel)
        txt = ' '.join(re.sub(r'<[^>]+>', '', rows.get(v, '')).strip() for v in range(a, b + 1) if v in rows)
        picture.share(self.win, txt, '%s (%s)' % (self.sel_label.get_label(), bible_name(self.tr).split(' · ')[0]))

    def edit(self):
        from .mystudy import edit
        edit(self.win, self.record())

    def next_mark(self, mine):
        top = self.top_verse()
        nxt = next((v for v, _ in mine if v > top + 1), mine[0][0])
        self.choose_range(nxt)

    def chapter_names(self):
        """2.53: the people first (with the best-known ones, who have a full dictionary entry), then the places; as on the website"""
        from .chapter_people import PEOPLE
        key = '%s.%d.' % (canon(self.book), self.ch)
        found = []
        for r in PEOPLE:
            if (' ' + r[2] + ' ').find(' ' + key[:-1] + ' ') >= 0:
                found.append((r[0], _(r[1]), 'person'))
        pe = read_file('dictionary/people.json') or {}
        for r in pe.get('p', []):
            if (' ' + r[5]).find(' ' + key) >= 0:
                found.append((r[0], r[2] or r[1], 'person'))
        pl = read_file('maps/places.json') or {}
        nm = (read_file('maps/names-%s.json' % lang()) or {}) if lang() != 'en' else {}
        for r in pl.get('p', []):
            if (' ' + r[6]).find(' ' + key) >= 0:
                found.append((r[7] or 'p-' + r[0], nm.get(r[0]) or place(r[1]), 'place'))
        seen, items = set(), []
        for i, n, kind in found:
            if i not in seen:
                seen.add(i); items.append((i, n, kind))
        return items

    # ---------- the words of Christ in red (the King James text) ----------
    def red_letters(self):
        if not SET.get('red', True) or not self.tr.startswith('eng-kjv'):
            return {}
        en = (STORE.kv('info') or {}).get('books', {}).get('en', {})
        d = read_file('red-letters/%s.json' % en.get(canon(self.book), '')) if en.get(canon(self.book)) else None
        return (d or {}).get(str(self.ch), {})

    # ---------- cross-references ----------
    def ref_text(self, ref):
        m = re.match(r'([1-4A-Z]{3}) (\d+):(\d+)(?:-(\d+))?', ref)
        if not m:
            return ref, '', None
        b, c, v1 = m.group(1), int(m.group(2)), int(m.group(3)); v2 = int(m.group(4) or v1)
        tr = self.tr if STORE.find_book(self.tr, b) else next((t for t in STORE.bibles() if STORE.find_book(t, b)), None)
        from .commentary import vmap
        k, k1 = c, v1; (c, v1), (c2, v2) = vmap(tr or self.tr, b, c, v1), vmap(tr or self.tr, b, c, v2)   # 4.68: in this Bible's own numbers
        rows = STORE.passage(tr, b, c, v1, c2, v2) if tr else []
        v2 = v2 if c2 == c else v1
        label = ref_fix('%s %d:%d%s' % (book_name(b, tr=tr or self.tr), c, v1, '–%d' % v2 if v2 > v1 else ''), tr=tr or self.tr)
        return label, ' '.join(re.sub(r'<[^>]+>', '', r[2]).strip() for r in rows), '#/p/kjva/%s/%d/%d' % (b, k, k1)

    def show_xref(self):
        from .commentary import vback
        kv = lambda v: '%d:%d' % vback(self.tr, canon(self.book), int(self.ch), v)
        d = read_file('xref/%s.json' % canon(self.book))
        h = ['<h2>%s %d</h2>' % (esc(book_name(self.book, tr=self.tr)), self.ch)]
        if d is None:
            h.append(_h('<p>The cross-references are not on this computer yet. Open Downloads and bring everything up to date.</p>'))
        else:
            verses = sorted(self.sel) if self.sel else [v for v in self.vnum if kv(v) in d]
            if not self.sel:
                h.append(_h('<p><small>The whole chapter. Choose a verse to see only its own.</small></p>'))
            for v in verses:
                refs = d.get(kv(v)) or []
                h.append('<h3>v. %d</h3>' % v)
                if not refs:
                    h.append(_h('<p><small>None.</small></p>'))
                for ref in refs:
                    label, text, href = self.ref_text(ref)
                    h.append('<p><a href="%s">%s</a> <small>%s</small></p>' % (esc(href or ''), esc(label), esc(text[:240] + ('…' if len(text) > 240 else ''))))
        html_into(self.xref_view, ''.join(h), self.on_link, 0.95)

    # ---------- the Greek and Hebrew words ----------
    def show_words(self):
        d = read_file('words/%s.json.gz' % canon(self.book))
        h = []
        if d is None:
            h.append(_h('<p>The words of the original are not on this computer yet. Open Downloads and bring everything up to date.</p>'))
        elif not self.sel:
            h.append(_h('<p>Choose a verse (click it) to see its words in the original language.</p>'))
        else:
            for v in sorted(self.sel)[:6]:
                from .commentary import vback
                kc, k1 = vback(self.tr, canon(self.book), int(self.ch), v)
                ws = (d.get(str(kc)) or {}).get(str(k1)) or []
                h.append(ref_fix('<h3>%s %d:%d</h3>' % (esc(book_name(self.book, tr=self.tr)), self.ch, v), tr=self.tr))
                if not ws:
                    h.append(_h('<p><small>Not available for this verse.</small></p>'))
                gram = read_file('words/morph.json.gz') or {}   # 2.10: the grammar of each word (STEPBible)
                for w in ws:
                    orig, tl, gloss, num, mo = (list(w) + ['', '', '', '', ''])[:5]
                    g = gram.get(mo) if mo else ''
                    h.append('<p><b>%s</b>  <i>%s</i> — %s  <a href="strong:%s"><small>%s</small></a>%s</p>' % (esc(orig), esc(tl), esc(gloss), esc(num), esc(num), ('<br><small>📐 %s</small>' % esc(g)) if g else ''))
            h.append(_h('<p><small>The Greek (Byzantine text) and Hebrew words, with their meanings and Strong\'s numbers: STEPBible.org (CC BY 4.0).</small></p>'))
        html_into(self.words_view, ''.join(h), self.on_link, 0.95)

    # ---------- the side: the Church Fathers, or what was found ----------
    def toggle_search(self, on):
        self.sbar.set_search_mode(on)
        if on:
            STORE.smart_ready(self.tr)   # 4.33: the search made ready while the words are typed
            self.sentry.grab_focus()
            if self.results.get_first_child():
                self.side_show('search')
        elif self.side.get_visible_child_name() == 'search':
            self.close_side()

    def toggle_fathers(self, on):
        if on:
            self.side_show('hf')
        elif self.side.get_visible_child_name() == 'hf':
            self.close_side()

    def side_show(self, what):
        self.side.set_visible_child_name(what)
        self.side_title.set_label(_({'hf': 'The Church Fathers', 'search': 'Found in this Bible', 'xref': 'Cross-references', 'words': 'The words of the original'}[what]))
        self.osv.set_show_sidebar(True)
        if what == 'hf':
            self.show_fathers()
        elif what == 'xref':
            self.show_xref()
        elif what == 'words':
            self.show_words()

    def close_side(self):
        self.osv.set_show_sidebar(False)

    def side_closed(self, *_):
        if not self.osv.get_show_sidebar():
            self.cm_at = None
        if not self.osv.get_show_sidebar() and self.hf_btn.get_active():
            self.hf_btn.set_active(False)

    def show_fathers(self):
        from .commentary import sayings
        bk, ch, only = getattr(self, 'cm_at', None) or (self.book, self.ch, 0)   # 4.64: one verse, from its cross
        code = canon(bk)
        d = read_file('fathers/%s.json.gz' % code)
        names = (STORE.kv('info') or {}).get('fathers', {})
        h = ['<h2>%s %d%s</h2>' % (book_name(bk, tr=self.tr), ch, ((',' if lang() == 'de' else ':') + str(only)) if only else '')]
        if d is None:
            h.append(_h('<p>The Church Fathers\' commentary is not on this computer yet. Open Downloads to keep it.</p>'))
        else:
            want = {only} if only else set(self.sel)
            rows = []
            for v1, v2, r in sayings(d, self.tr, code, ch):
                if want and not any(v1 <= w <= v2 or (v1 == 0 and not only) for w in want):
                    continue
                a = d['a'][r[2]] if r[2] < len(d['a']) else ''
                rows.append((v1, v2, (names.get(a) or [a, '', 9999])[2], a, d['s'][r[3]] if r[3] < len(d['s']) else '', r[4]))
            rows.sort(key=lambda x: (x[0], x[1], x[2]))
            if not rows:
                h.append(_h('<p>The Fathers say nothing on this verse in the writings we have.</p>' if want else '<p>Nothing from the Fathers on this chapter in the writings we have.</p>'))
            elif want and not only:
                h.append(_h('<p><small>On the verses you chose. Clear the choice to see the whole chapter.</small></p>'))
            for v1, v2, _o, a, src, q in rows:
                nm, yrs, _y = names.get(a) or [a, '', 9999]
                vv = ('v. %d' % v1 + ('–%d' % v2 if v2 > v1 else '')) if v1 else _('the chapter')
                if 'Catena Aurea' in src:
                    src = _('from the Catena Aurea')
                q = re.sub(r'^\(in loco\.?\)\s*', '', q)
                h.append('<h3>%s</h3><p><small>%s%s</small></p><blockquote>%s</blockquote><p><small>%s</small></p>' % (esc(_(nm)), (esc(yrs) + ' · ') if yrs else '', vv, esc(q), esc(src)))
        try:
            from .library import commentaries_html
            h.append(commentaries_html(bk, ch, [only] if only else sorted(set(self.sel))))
        except Exception as e:
            print('library side', e)
        html_into(self.hf_view, ''.join(h), self.on_link, 0.95)

    # 2.55: the search answers while you type. A reference ("John 3:16", "Ps 23", "Jean 3") shows "Go to …" at once;
    # words show the verses (the words marked) after the entry's short pause; Enter lists everything, or opens the reference.
    def ref_of(self, s):
        m = re.match(r'^([1-4]?\s*[^\W\d_][\w\s.]*?)\.?\s+(\d{1,3})(?:\s*[:.,]\s*(\d{1,3})(?:\s*[-\u2013\u2014]\s*(\d{1,3}))?)?$', s.strip())
        if not m:
            return None
        n = re.sub(r'[\W_]', '', fold(m.group(1)))
        if len(n) < 2:
            return None
        best, bl = None, 999
        for code, name in STORE.books(self.tr):
            for lab in (book_name(code, tr=self.tr), name, code):
                x = re.sub(r'[\W_]', '', fold(lab or ''))
                if not x:
                    continue
                if x == n:
                    best, bl = code, 0
                elif bl and x.startswith(n) and len(x) < bl:
                    best, bl = code, len(x)
        if not best:
            return None
        c, v = int(m.group(2)), int(m.group(3) or 0)
        if c not in STORE.chapters(self.tr, best):
            return None
        return best, c, v

    def live_search(self, *_):
        q = self.sentry.get_text().strip()
        if not q:
            while self.results.get_first_child():
                self.results.remove(self.results.get_first_child())
            return
        r = self.ref_of(q)
        cjk = any('\u3400' <= ch <= '\u9fff' or '\u3040' <= ch <= '\u30ff' or '\uac00' <= ch <= '\ud7af' for ch in q)
        if r or len(q) >= 3 or cjk:
            self.do_search(live=True)

    def do_search(self, *args, live=False):   # 4.30: not *_ (that hid the translations, and every search stopped)
        q = self.sentry.get_text().strip()
        if not live:
            r = self.ref_of(q)
            if r:
                self.go(r[0], r[1], r[2]); self.compact and self.close_side(); return
        while self.results.get_first_child():
            self.results.remove(self.results.get_first_child())
        if not q:
            return
        r = self.ref_of(q)
        if r:
            row = Gtk.Button(); row.add_css_class('flat')
            row.set_child(Gtk.Label(label='📖 %s %s %d%s' % (_('Go to'), book_name(r[0], tr=self.tr), r[1], (':%d' % r[2]) if r[2] else ''), xalign=0, css_classes=['heading']))
            row.connect('clicked', lambda _b, r=r: (self.go(*r), self.compact and self.close_side()))
            self.results.append(row)
            self.side_show('search')
            return
        limit = 60 if live else 300
        try:   # 4.45: a measure, a weight or a coin ("denarius"): its card first; no spelling "fix" to another word (Darius)
            from . import measures as _ms
            from .core import bible_lang as _bl
            ms_hits = _ms.search(q, _bl(self.tr) or '')
        except Exception:
            ms_hits = []
        sm = STORE.smart_search(self.tr, q, limit)   # 4.33: spelling forgiven, every form of a word, best first
        if sm is not None and ms_hits and (sm['fixed'] or not sm['rows']):
            # "denarius": the word this Bible uses for it ("penny" in the King James), never a look-alike ("Darius")
            sm = dict(sm, rows=[], every=[], total=0, fixed=[])
            for w in ms_hits[0][4]:
                if ' ' in w.strip():
                    continue
                s2 = STORE.smart_search(self.tr, w, limit)
                if s2 is not None and s2['rows'] and not s2['fixed']:
                    sm = dict(s2, fixed=[(smartsearch.norm(q.split()[0]), w)] if len(q.split()) == 1 else [])
                    break
        if sm is None:
            res = STORE.search(self.tr, q, limit, prefix=live); every = [True] * len(res); total = len(res)
            words = [fold(w) for w in q.split() if len(w) > 1]; mk = lambda t: marked(re.sub(r'<[^>]+>', '', t), words)
        else:
            res, every, total = sm['rows'], sm['every'], sm['total']
            mk = lambda t, m=sm['marks']: smartsearch.mark(t, m)
            if sm['fixed']:
                self.results.append(Gtk.Label(label='%s: %s' % (_('Showing results for'), ' '.join(dict(sm['fixed']).get(w, w) for w in q.split() for w in [smartsearch.norm(w)])),
                                              xalign=0, css_classes=['heading'], margin_start=12, margin_top=8, wrap=True))
        topic = topic_of(q)   # 2.59: chosen verses on a topic first, as on the website
        if topic:
            self.add_topic(topic)
        try:   # 4.45: a measure, a weight or a coin: its card, and the word this Bible uses for it
            for i, (uid, nm, val, note, say) in enumerate(ms_hits):
                if not i:
                    self._head('📏 ' + _('Measures & money'))
                self._row('📏 %s · %s' % (nm, val), note, go=lambda u=uid: _ms.card(self.win, self.view, 0, 0, u))
                for w in say:
                    self._row('🔎 ' + w, _('Search'), go=lambda w=w: (self.sentry.set_text(w), self.do_search()))
        except Exception:
            pass
        cnt = ('%d%s %s' % (total, '+' if total > len(res) or len(res) >= limit and sm is None else '', _('found'))) if res else _('Nothing found')
        if live and len(res) >= limit:
            cnt += ' · ' + _('Press Enter for all the results')
        self.results.append(Gtk.Label(label=cnt, xalign=0, css_classes=['dim-label'], margin_start=12, margin_top=8, margin_bottom=4, wrap=True))
        names = {}; most = False
        for (b, c, v, t), e in zip(res, every):
            if not e and not most:
                most = True; self._head(_('Verses with most of the words'))
            nm = names.get(b) or names.setdefault(b, book_name(b, tr=self.tr))
            row = Gtk.Button(); row.add_css_class('flat')
            bx = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2)
            bx.append(Gtk.Label(label=ref_fix('%s %d:%d' % (nm, c, v), tr=self.tr), xalign=0, css_classes=['heading']))
            bx.append(Gtk.Label(label=mk(t), use_markup=True, xalign=0, wrap=True, lines=3, ellipsize=Pango.EllipsizeMode.END, max_width_chars=40))
            row.set_child(bx)
            row.connect('clicked', lambda _b, b=b, c=c, v=v: (self.go(b, c, v), self.compact and self.close_side()))
            self.results.append(row)
        self.add_fathers(q)   # 2.59: what the Church Fathers said
        self.side_show('search')

    # 2.59: a smarter search, as on the website: chosen verses on a topic, and the Church Fathers
    def _row(self, title, text, markup=False, go=None):
        row = Gtk.Button(); row.add_css_class('flat')
        bx = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2)
        bx.append(Gtk.Label(label=title, xalign=0, css_classes=['heading'], wrap=True))
        lb = Gtk.Label(xalign=0, wrap=True, lines=3, ellipsize=Pango.EllipsizeMode.END, max_width_chars=40)
        (lb.set_markup if markup else lb.set_label)(text); bx.append(lb)
        row.set_child(bx)
        if go:
            row.connect('clicked', lambda *_: go())
        self.results.append(row)

    def _head(self, text):
        self.results.append(Gtk.Label(label=text, xalign=0, css_classes=['heading', 'accent'], margin_start=12, margin_top=12, margin_bottom=2, wrap=True))

    def add_topic(self, t):
        nm = (t.get('n') or {}).get(lang()) or (t.get('n') or {}).get('en') or t.get('id', '')
        self._head('📖 %s: %s' % (_('Chosen verses'), nm))
        shown = 0
        for ref in t.get('r') or []:
            m = re.match(r'^([0-9A-Z]{3}) (\d+):(\d+)(?:-(\d+))?$', ref)
            if not m or shown >= 4:
                continue
            c, v1 = int(m.group(2)), int(m.group(3)); v2 = int(m.group(4) or v1)
            book = STORE.find_book(self.tr, m.group(1))
            if not book:
                continue
            tx = ' '.join(re.sub(r'<[^>]+>', '', x[2]).strip() for x in STORE.passage(self.tr, book, c, v1, c, v2))
            if not tx:
                continue
            shown += 1
            self._row(ref_fix('%s %d:%d%s' % (book_name(book, tr=self.tr), c, v1, ('–%d' % v2) if v2 > v1 else ''), tr=self.tr), tx, go=lambda b=book, c=c, v=v1: (self.go(b, c, v), self.compact and self.close_side()))

    def open_father(self, f, w, n):
        if read_file('library/%s.json.gz' % f) is not None:
            self.win.open_page('fathers'); GLib.idle_add(lambda: (self.win.fathers.open_part(f, w, int(n or 0)), False)[1])
        else:
            from .core import SITE
            self.win.open_link('%s/know-the-faith/church-fathers/#/%s/%s/%d' % (SITE, f, w, int(n or 0)))

    def add_fathers(self, q):
        if len(q.strip()) < 3:
            return
        ws = [fold(w) for w in q.split() if len(w) > 1]
        names = (STORE.kv('info') or {}).get('fathers', {})
        state = {'head': False}
        def head():
            if not state['head']:
                state['head'] = True; self._head('☦ ' + _('Church Fathers'))
        try:
            sayings = json.load(open(os.path.join(os.path.dirname(__file__), 'sayings.json'), encoding='utf-8'))
        except Exception:
            sayings = {}
        found = 0
        for f, sv in sayings.items():
            who = (names.get(f) or [f])[0]
            for th in sv.get('themes') or []:
                for x in th.get('s') or []:
                    if found >= 3:
                        break
                    if all(w in fold(x['q']) for w in ws):
                        found += 1; head()
                        self._row('❝ %s · %s' % (who, x['c']), x['q'], go=(lambda f=f, x=x: self.open_father(f, x['w'], x.get('n'))) if x.get('w') else None)
        if not NET.online():
            return
        gen = self._fgen = getattr(self, '_fgen', 0) + 1
        def fin(r):
            if isinstance(r, Exception) or gen != self._fgen or self.sentry.get_text().strip() != q:
                return
            rows = ((r or {}).get('data') or {}).get('rows') or []
            if not rows:
                return
            head()
            for x in rows[:5]:
                snip = re.sub(r'</?mark>', lambda m: '<b>' if m.group(0) == '<mark>' else '</b>', x.get('snip') or '')
                self._row('📜 %s · %s' % (x.get('name', ''), x.get('wt', '')), snip, markup=True, go=lambda x=x: self.open_father(x['f'], x['w'], x.get('n')))
        run_bg(lambda: NET.ajax('kjtb_data', op='lib_find', q=q), fin)

    def on_link(self, href):
        if href.startswith('strong:'):
            self.show_lexicon(href[7:]); return
        self.win.open_link(href)

    def show_lexicon(self, num):
        """what a Greek or Hebrew word means (STEPBible's brief lexicons)"""
        lex = read_file('words/lexicon.json.gz') or {}
        e = lex.get(num) or lex.get(num[0] + num[1:].zfill(4))
        h = ['<p><a href="words:back">' + ('→ ' if _rtl() else '← ') + _('Back to the verse') + '</a></p>']
        if not e:
            h.append(_h('<p>%s is not in the lexicon on this computer.</p>') % esc(num))
        else:
            lemma, tl, gloss, defin = (list(e) + ['', '', '', ''])[:4]
            h.append('<h2>%s</h2><p><i>%s</i> — <b>%s</b>  <small>%s</small></p><p>%s</p>' % (esc(lemma), esc(tl), esc(gloss), esc(num), esc(defin).replace('; ', '<br>')))
            h.append(_h('<p><small>STEPBible.org brief lexicons (CC BY 4.0).</small></p>'))
        html_into(self.words_view, ''.join(h), lambda href: self.show_words() if href == 'words:back' else self.on_link(href), 0.95)

    compact = False


def marked(t, words):
    """the verse with the searched words marked (Pango markup); 2.55"""
    f = fold(t)
    if len(f) != len(t):
        return esc(t)
    spans = []
    for w in words:
        i = f.find(w)
        while i >= 0:
            spans.append((i, i + len(w))); i = f.find(w, i + len(w))
    out, at = [], 0
    for a, b in sorted(spans):
        if a < at:
            continue
        out.append(esc(t[at:a])); out.append('<span background="#ffe9a8" foreground="#2a2135">%s</span>' % esc(t[a:b])); at = b
    out.append(esc(t[at:]))
    return ''.join(out)

_TOPICS = None


def topic_of(q):
    """2.59: chosen verses on a topic (search_topics.json, as on the website): "worry", "тревога", "القلق"…"""
    global _TOPICS
    if _TOPICS is None:
        try:
            _TOPICS = json.load(open(os.path.join(os.path.dirname(__file__), 'search_topics.json'), encoding='utf-8'))
        except Exception:
            _TOPICS = []
    nq = ' '.join(re.sub(r'[^\w\s-]+', ' ', fold(q)).split())
    if not nq or nq.count(' ') > 4:
        return None
    qw = nq.split(' ')
    best, bs = None, 0
    for t in _TOPICS:
        for l in (lang(), 'en'):
            for k in (t.get('k') or {}).get(l) or []:
                k = fold(k).strip()
                if not k:
                    continue
                sc = 0
                if k == nq:
                    sc = 3
                elif ' ' in k and (' %s ' % k) in (' %s ' % nq):
                    sc = 2
                elif ' ' not in k and (k in qw or (len(k) >= 5 and len(qw) <= 2 and any(len(w) >= 4 and (w.startswith(k) or k.startswith(w)) for w in qw))):
                    sc = 1
                if sc > bs:
                    bs, best = sc, t
    return best

def esc(s):
    return (s or '').replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')
