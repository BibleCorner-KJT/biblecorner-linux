# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""4.64: which verses the Church Fathers speak of, in the numbering of the Bible being read (the Russian, Greek and Dutch
Bibles number some Psalms and verses in another way than the King James Version, whose numbers the commentary uses).
fathers_verses.json comes from the website's plugin (data/fathers-verses.json and data/versification.json)."""
import json, os

_D = None


def _data():
    global _D
    if _D is None:
        try:
            with open(os.path.join(os.path.dirname(__file__), 'fathers_verses.json'), encoding='utf-8') as f:
                _D = json.load(f)
        except Exception:
            _D = {'marks': {}, 'vers': {}, 'schemes': {}}
    return _D


def marked(tr, code, ch):
    """the verses of this chapter that have commentary"""
    d = _data(); m = d['marks']
    book = m.get(d['schemes'].get(tr, 'kjv'), {}).get(code) or m.get('kjv', {}).get(code) or {}
    out = set()
    for x in (book.get(str(ch)) or '').split(','):
        if x:
            a, _s, z = x.partition('-'); out.update(range(int(a), int(z or a) + 1))
    return out


def vmap(tr, code, c, v):
    """a King James chapter and verse in this Bible's own numbers"""
    d = _data()
    for r in d['vers'].get(d['schemes'].get(tr, ''), []):
        if r[0] == code and r[1] == c and r[2] <= v <= r[3]:
            return r[4], r[5] + v - r[2]
    return c, v


def vback(tr, code, c, v):
    """4.68: the other way: this Bible's chapter and verse in the King James numbers (the cross-references and the original words count so); verse 0: the title"""
    d = _data()
    for r in d['vers'].get(d['schemes'].get(tr, ''), []):
        if r[0] == code and r[4] == c and r[5] <= v <= r[5] + r[3] - r[2]:
            return r[1], r[2] + v - r[5]
    for r in d['vers'].get(d['schemes'].get(tr, ''), []):   # the title of a Psalm, counted as its first verses
        if r[0] == code and r[4] == c and r[2] == 1 and v < r[5]:
            return r[1], 0
    return c, v


def follow(old, new):
    """4.69: the language of the app was changed: when the Bible that is open is the one of the old language, the Bible of
    the new language opens at the same chapter and verse. A Bible the reader chose himself (another one) stays."""
    from .core import DEFAULT_BIBLES, SET, STORE, canon
    a, b = DEFAULT_BIBLES.get(old), DEFAULT_BIBLES.get(new)
    if not a or not b or a == b or (SET.get('tr') or a) != a or not STORE.find_book(b, 'JHN'):
        return
    p = SET.get('place') or {}
    book, ch = SET.get('book') or 'JHN', SET.get('ch', 1); code = canon(book)
    v = p.get('v', 1) if p.get('book') == book and p.get('ch') == ch else 1
    k = vback(a, code, ch, max(1, v)); n = vmap(b, code, k[0], max(1, k[1]))
    SET.set('tr', b)
    f = STORE.find_book(b, code)
    if f:
        SET.set('book', f); SET.set('ch', n[0]); SET.set('place', {'tr': b, 'book': f, 'ch': n[0], 'v': n[1]})


def sayings(d, tr, code, ch):
    """[(first verse, last verse, row)] of the commentary file d on this chapter of this Bible; verse 0: the whole chapter"""
    out = []
    other = tr in _data()['schemes']
    for kc in ((ch - 1, ch, ch + 1) if other else (ch,)):
        for r in d.get('e', {}).get(str(kc), []):
            v1 = int(r[0]); v2 = max(v1, int(r[1]))
            if other:
                c1, a = vmap(tr, code, kc, max(1, v1)); c2, z = vmap(tr, code, kc, max(1, v2))
                if c1 != ch:
                    continue
                v1, v2 = (a, z if c2 == c1 and z >= a else a) if v1 else (0, 0)
            out.append((v1, v2, r))
    return out
