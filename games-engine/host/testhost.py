import sys, os, json, cairo
sys.path.insert(0, '/home/claude/games/host'); sys.path.insert(0, '/home/claude/games/out')
import gamepen, games
DATA = '/home/claude/games/data'
class Host(gamepen.Pen):
    def __init__(s, lang='en', k=2.0):
        super().__init__(DATA + '/art'); s.l = lang; s.px = k; s.kv = {}; s.snd = []; s.out = False; s.W = json.load(open(f'{DATA}/lang/{lang}.json')) if lang != 'en' else {}; s.missing = set()
    def play(s, n, v): s.snd.append(n)
    def loop(s, n, v): pass
    def still(s): pass
    def get(s, k): return s.kv.get(k, '')
    def set(s, k, v): s.kv[k] = v
    def tr(s, x):
        if x in s.W: return s.W[x]
        s.missing.add(x); return x
    def lang(s): return s.l
    def data(s, n):
        for f in (f'{DATA}/{n}-{s.l}.json', f'{DATA}/{n}.json', f'{DATA}/{n}'):
            if os.path.isfile(f): return open(f, encoding='utf8').read()
        return ''
    def verse(s, b, c, a, z): return f'[{b} {c}:{a}-{z}]'
    def exit(s): s.out = True
    def playing(s, on): pass
    def share(s, t): pass
    def http(s, u, b, d): d.got(0, '')
    def write(s, t, w, m, mu, d): s.asked = (t, w, mu); d.got(1, getattr(s, 'answer', w)) if getattr(s, 'answer', None) is not None else None
    def call(s, w, a):
        if w == 'date': d, h = a.split('|'); import datetime; x = datetime.date.fromisoformat(d); return x.strftime({'full': '%A %-d %B', 'short': '%a %-d %b', 'dm': '%-d %B', 'dmy': '%-d %b %Y', 'weekday': '%A', 'month': '%B'}[h])
        if w == 'days':
            import datetime; d = datetime.date.fromisoformat(a.split('|')[0]); return json.dumps([{'date': str(d + datetime.timedelta(i)), 'feast': 'Saint Basil the Great' if i == 0 else '', 'fast': ['', 'Fast', 'Fast: oil and wine'][i]} for i in range(3)])
        if w == 'dark': return '1' if getattr(s, 'dark', 0) else ''
        s.calls = getattr(s, 'calls', []) + [(w, a)]; return ''
class Run:
    def __init__(s, gid, lang='en', w=400, h=800, level='easy', k=2.0):
        s.p = Host(lang, k); s.w, s.h, s.k = w, h, k; s.a = games.kg_App(s.p); s.a.size(w, h, 0, 0); s.surf = cairo.ImageSurface(cairo.Format.RGB24, int(w * k), int(h * k)); assert s.a.open(gid, level); s.draw()
    def draw(s):
        s.p.c = cairo.Context(s.surf); s.p.c.scale(s.k, s.k); s.p.al = 1.0; s.p.als = []; s.a.draw()
    def run(s, t, dt=1 / 30):
        n = 0
        while n < t:
            s.a.tick(dt); n += dt
        s.draw()
    def tap(s, x, y): s.a.down(x, y); s.a.up(x, y); s.a.tick(.02); s.draw()
    def drag(s, *pts):
        s.a.down(*pts[0]); [s.a.move(*q) for q in pts[1:]]; s.a.up(*pts[-1]); s.a.tick(.02); s.draw()
    def btn(s, i): b = s.a.card.btns[i]; b.f(); s.a.tick(.02); s.run(.3)
    def shot(s, f): s.draw(); s.surf.write_to_png(f)
def _job(s, j):
    import threading; threading.Thread(target=j.run, daemon=True).start()
Host.job = _job
