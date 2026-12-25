# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""4.48: Download audio: this chapter, this book, a Testament or the whole Bible, each with its size before you choose.
From the player (the button with the arrow), Settings › Listening, and the Bible page's menu."""
import os
from gi.repository import Gtk, Adw, GLib
from .core import NET, STORE, run_bg, book_name, canon
from .i18n import _
from .downloads import DL

NT = set('MAT MRK LUK JHN ACT ROM 1CO 2CO GAL EPH PHP COL 1TH 2TH 1TI 2TI TIT PHM HEB JAS 1PE 2PE 1JN 2JN 3JN JUD REV'.split())


def mb(n):
    return ('%.1f GB' % (n / 1e9)) if n >= 1e9 else ('%d MB' % round(n / 1e6)) if n >= 1e6 else ('%d KB' % max(1, round(n / 1e3)))


def by_book(tr, track):
    """the recording's chapters by this Bible's own books, in its order: {code: ([chapters], bytes)}"""
    chs, sz, out = track.get('chapters') or {}, track.get('bytes') or {}, {}
    for b in [x[0] for x in STORE.books(tr)]:
        k = b if b in chs else canon(b)
        if chs.get(k):
            out[b] = (sorted(int(c) for c in chs[k]), int(sz.get(k) or 0))
    return out


def part(aud, tr, track, books, codes, only=None):
    """what is still to fetch of these books: ({book: [chapters]}, bytes, chapters here, chapters in all)"""
    want, size, here, total = {}, 0, 0, 0
    for b in codes:
        if b not in books:
            continue
        cs, by = books[b]; each = by / max(1, len(cs)); w = []
        for c in cs:
            if only and c != only:
                continue
            total += 1
            if os.path.exists(aud.local(tr, b, c, track=track.get('id') or '')):
                here += 1
            else:
                w.append(c); size += each
        if w:
            want[b] = w
    return want, size, here, total


def rows_for(aud, tr, track, book=None, ch=None):
    books = by_book(tr, track); out = []
    def add(name, codes, only=None):
        w, size, here, total = part(aud, tr, track, books, codes, only)
        if total:
            out.append((name, w, size, here, total))
    if book and ch:
        add('%s %d' % (book_name(book, tr=tr), int(ch)), [book], int(ch))
    if book:
        add(_('The whole book') + ': ' + book_name(book, tr=tr), [book])
    ot = [b for b in books if canon(b) not in NT]; nt = [b for b in books if canon(b) in NT]
    add(_('Old Testament'), ot); add(_('New Testament'), nt)
    if ot and nt:
        add(_('The whole Bible'), list(books))
    return out


def pick(win, tr, book=None, ch=None, track=None):
    aud = win.audio
    if not NET.online() and not aud.tracks.get(tr):
        win.toast(_('Downloading needs the internet')); return
    win.toast(_('Looking for the recordings…'))
    def work():
        if not aud.tracks.get(tr):
            from .audio import atr
            r = NET.ajax('kjtb_audio', tr=atr(tr))
            return ((r.get('data') or {}).get('tracks') or []) if r.get('success') else []
        return aud.tracks[tr]
    def got(ts):
        if isinstance(ts, Exception):
            win.toast(_('Downloading needs the internet')); return
        if not ts:
            win.toast(_('This Bible has no recordings yet')); return
        aud.tracks[tr] = ts
        show(win, tr, ts, book, ch, track)
    run_bg(work, got)


def show(win, tr, tracks, book, ch, track=None):
    from .bible import bible_name
    name = bible_name(tr).split(' · ')[0]; esc = GLib.markup_escape_text
    d = Adw.Dialog(title=_('Download audio'), content_width=460, content_height=560)
    tv = Adw.ToolbarView(); tv.add_top_bar(Adw.HeaderBar()); page = Adw.PreferencesPage(); tv.set_content(page); d.set_child(tv)
    order = sorted(tracks, key=lambda t: 0 if t.get('id') == track else 1)
    for t in order:
        title = name + (' · ' + _(t.get('label') or '') if len(tracks) > 1 and t.get('label') else '')
        g = Adw.PreferencesGroup(title=esc(title))
        for nm, want, size, here, total in rows_for(win.audio, tr, t, book, ch):
            sub = '✓ ' + _('Kept on this computer') if not want else mb(size) + (' · ✓ %d / %d' % (here, total) if here else '')
            r = Adw.ActionRow(title=esc(nm), subtitle=esc(sub))
            if want:
                b = Gtk.Button(icon_name='kjt-download-symbolic', tooltip_text=_('Download audio'), valign=Gtk.Align.CENTER); b.add_css_class('suggested-action'); b.add_css_class('circular')
                b.connect('clicked', lambda _b, t=t, want=want, nm=nm, size=size: go(win, d, tr, t, want, nm, name, size)); r.add_suffix(b); r.set_activatable_widget(b)
            g.add(r)
        page.add(g)
    d.present(win)
    return d


def go(win, d, tr, t, want, nm, name, size):
    try:
        import shutil
        from .core import FILES
        if shutil.disk_usage(FILES).free < size + 2e8:
            win.toast(_('There is not enough room on this computer')); return
    except OSError:
        pass
    DL.start({'audio': [{'tr': tr, 'track': t.get('id') or '', 'name': name, 'label': _(t.get('label') or '') if t.get('id') else '', 'books': want, 'bname': nm,
                         'bnames': {b: book_name(b, tr=tr) for b in want}}]})
    d.close(); win.toast(_('Downloading: see Downloads'))
