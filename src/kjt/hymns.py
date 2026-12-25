# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""4.62: the hymns of Christmas and Pascha (hymns.json, the same as the website and the Android app): always among
the prayers, and on Today with God in their season (25 December to 5 January, 7 to 13 January for the old calendar,
and from Pascha to the eve of the Ascension)."""
import datetime, json, os
from .core import lang

_all = None


def hymns():
    global _all
    if _all is None:
        try:
            _all = json.load(open(os.path.join(os.path.dirname(__file__), 'hymns.json'), encoding='utf-8'))
        except Exception:
            _all = {}
    return _all


def say(h, part):
    return h[part].get(lang()) or h[part]['en']


def pascha(y):
    d = (19 * (y % 19) + 15) % 30
    e = (2 * (y % 4) + 4 * (y % 7) - d + 34) % 7
    x = d + e + 114
    return datetime.date(y, x // 31, x % 31 + 1) + datetime.timedelta(13)   # Julian to civil calendar (1900 to 2099)


def of_day(day):
    md = day.month * 100 + day.day
    if md >= 1225 or md <= 105 or 107 <= md <= 113:
        return hymns().get('christmas')
    d = datetime.date(day.year, day.month, day.day)
    return hymns().get('pascha') if 0 <= (d - pascha(day.year)).days <= 38 else None


def with_hymns(ps):
    """the prayers with the hymns (when the kept copy of the website's page is from before them)"""
    ps = list(ps or [])
    if any((p.get('id') or '').endswith('-hymn') for p in ps):
        return ps
    hy = [{'id': k + '-hymn', 'title': say(h, 'title'), 'by': say(h, 'by'), 'icon': '🎶', 'ref': '', 'href': '', 'blocks': [{'t': say(h, 'text')}]} for k, h in hymns().items()]
    i = next((n for n, p in enumerate(ps) if p.get('id') in ('creed', 'poem')), len(ps))
    return ps[:i] + hy + ps[i:]
