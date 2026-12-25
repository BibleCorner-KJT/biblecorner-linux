# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""4.47: a Bible that is not on this computer is read all the same, natively: its list of books, then each book when it
is opened (from the website, once), kept here for the next time. Downloads still keeps a whole Bible."""
import threading
from gi.repository import GLib
from .core import STORE, NET, canon

_busy, _tried = set(), set()


def can(tr, book):
    try:
        on = NET.online()
    except Exception:
        on = False
    return on and (tr, book or '') not in _tried


def ensure(tr, book, done=None):
    key = (tr, book or '')
    if key in _busy or key in _tried:
        return
    _busy.add(key)

    def work():
        ok = changed = False
        try:
            if not STORE.web_books(tr):
                r = NET.ajax('kjtb_data', op='books', tr=tr)
                a = r.get('data') if isinstance(r, dict) and r.get('success') else None
                if a:
                    STORE.set_web_books(tr, [(b.get('book_code'), b.get('book') or b.get('book_code')) for b in a]); changed = True
            ok = bool(STORE.web_books(tr) or STORE.books(tr))
            if book and not STORE.has_book(tr, book):
                wb = STORE.web_books(tr); ordn, name = 0, book
                for i, (c, n) in enumerate(wb):
                    if canon(c) == canon(book):
                        ordn, name = i, n
                        break
                rr = NET.ajax('kjtb_data', op='offline_book', tr=tr, book=book)
                rows = rr.get('data') if isinstance(rr, dict) and rr.get('success') else None
                if rows:
                    STORE.put_book(tr, book, name, ordn, rows); ok = changed = True
                else:
                    ok = False
        except Exception:
            ok = False
        if not ok or not changed:
            _tried.add(key)   # nothing new: not asked again (no loop)
        _busy.discard(key)
        if done:
            GLib.idle_add(lambda: (done(), False)[1])
    threading.Thread(target=work, daemon=True).start()
