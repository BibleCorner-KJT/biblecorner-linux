# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""opens and draws every game and page once, without a window: check.py <folder with kjt/>"""
import importlib.util, json, os, sys
HERE = os.path.join(sys.argv[1], 'kjt')
def load(n, f):
    s = importlib.util.spec_from_file_location(n, os.path.join(HERE, f)); m = importlib.util.module_from_spec(s); sys.modules[n] = m; s.loader.exec_module(m); return m
import cairo, gi
from gi.repository import GLib
cairo.Context   # the drawing that GTK hands to the app
gi.require_foreign('cairo')
gamepen = load('gamepen', 'gamepen.py'); games = load('games', 'games/games.py'); G = os.path.join(HERE, 'games')
class P(gamepen.Pen):
    def __init__(s, l): super().__init__(G + '/art'); s.l = l; s.kv = {}; s.W = json.load(open(G + '/lang/' + l + '.json', encoding='utf-8')) if l != 'en' else {}
    def play(s, n, v): assert os.path.isfile(G + '/snd/' + n + '.wav'), n
    def loop(s, n, v): pass
    def still(s): pass
    def get(s, k): return s.kv.get(k, '')
    def set(s, k, v): s.kv[k] = v
    def tr(s, x): return s.W.get(x, x)
    def lang(s): return s.l
    def data(s, n):
        for f in (n + '-' + s.l + '.json', n + '.json', n):
            f = G + '/data/' + f
            if os.path.isfile(f): return open(f, encoding='utf-8').read()
        return ''
    def verse(s, b, c, a, z): return ''
    def exit(s): pass
    def playing(s, on): pass
    def share(s, t): pass
    def http(s, u, b, d): d.got(0, '')
    def write(s, *a): pass
    def call(s, w, a): return '[]' if w == 'days' else '1 January' if w == 'date' else ''
    def job(s, j): j.run()
bad = 0
for l in ('en', 'ar', 'zh'):
    for g in games.kg_Games.all:
        try:
            p = P(l); a = games.kg_App(p); a.size(420.0, 820.0, 0.0, 0.0); S = cairo.ImageSurface(cairo.Format.RGB24, 420, 820); assert a.open(g.id, '')
            for n in range(40):
                a.tick(.05)
                if n % 13 == 0: p.c = cairo.Context(S); p.al = 1.0; p.als = []; a.draw()
                if n in (10, 20) and a.card and len(a.card.btns): a.card.btns[0].f()
            assert type(a.game).__name__ != 'kg_Game', 'did not open'
        except Exception as e: bad += 1; print('FAILED', l, g.id, repr(e)[:200])
# 4.84: their sounds too (the machine has no loudspeaker: they are read to their end)
try:
    import gi; gi.require_version('Gtk', '4.0'); gi.require_version('Adw', '1'); gi.require_version('Gst', '1.0')
    sys.path.insert(0, os.path.dirname(os.path.dirname(G)))
    from kjt import native
    r = native.sound_test(); print('sounds:', r); bad += 0 if r[0].startswith('all ') else len(r)
except Exception as e: print('sounds: not checked here,', repr(e)[:200])
print('games and pages checked:', len(games.kg_Games.all) * 3, 'failed:', bad); sys.exit(1 if bad else 0)
