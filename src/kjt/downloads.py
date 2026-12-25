# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""Fetching what the app keeps on this computer: a queue of downloads, two at a time, each with its own progress."""
import json, os, threading, time
from concurrent.futures import ThreadPoolExecutor
from gi.repository import GLib
from .core import STORE, NET, LANGS, DEFAULT_BIBLES, FILES, info, write_file, read_file, lang, file_path, OT, NT

PARALLEL = 4   # files fetched at the same time, within one download
WORKERS = 2    # downloads running at the same time; the others wait their turn
MAP_FILES = ['base.json', 'places.json', 'stories.json', 'words.json', 'chapters.json', 'ident.json', 'world.json', 'atlas.json', 'countries.json']


def good(name, data):
    """4.26: is what came a whole file of its kind? (else ValueError, and the file here is kept)"""
    import gzip as _gz
    if not data or len(data) < 4:
        raise ValueError('empty')
    n = name.lower()
    if n.endswith('.json.gz'):
        json.loads(_gz.decompress(data).decode('utf-8'))
    elif n.endswith('.json'):
        json.loads(data.decode('utf-8'))
    elif n.endswith(('.jpg', '.jpeg')):
        if data[:2] != b'\xff\xd8':
            raise ValueError('not a picture')
    elif n.endswith('.png'):
        if data[:4] != b'\x89PNG':
            raise ValueError('not a picture')
    elif n.endswith('.mp3'):
        if not (data[:3] == b'ID3' or data[0] == 0xFF) or len(data) < 1024:
            raise ValueError('not a recording')
    elif data.lstrip()[:15].lower().startswith((b'<!doctype', b'<html')):
        raise ValueError('a web page, not the file')
    return True


class Stopped(Exception):
    pass


def keep(job, fn, tries=5):
    """4.50: one file or answer: waits while there is no internet, and tries again (after 2, 4, 8 and 16 seconds) when it fails"""
    import urllib.error
    n = 0
    while True:
        while not job.cancel and not NET.online():
            job.offline = True; DL.tell(); time.sleep(2)
        job.offline = False
        if job.cancel:
            raise Stopped()
        try:
            return fn()
        except urllib.error.HTTPError as e:
            if e.code < 500 and e.code not in (408, 429):
                raise
            n += 1; last = e
        except LookupError:
            raise
        except Exception as e:
            last = e
            if NET.reach():        # one connection broke, the website is there: no need to wait
                NET.down_until = 0; n += 1
        if n >= tries:
            raise last
        t = time.time() + min(16, 2 ** max(1, n))
        while time.time() < t and not job.cancel:
            time.sleep(0.4)


class Job:
    """one download: a Bible, the dictionary, the maps, the Church Fathers ..."""
    def __init__(self, kind, arg, title):
        self.kind, self.arg, self.title = kind, arg, title
        self.done = self.total = self.errors = 0
        self.state = 'waiting'        # waiting · running · done · failed · cancelled
        self.what = ''
        self.cancel = False
        self.offline = False          # 4.50: waiting for the internet
        self.fresh = False            # 2.27: fetch again what is already here (else a stopped download goes on from where it stopped)
        self.lock = threading.Lock()

    @property
    def key(self):
        return (self.kind, json.dumps(self.arg, sort_keys=True))

    def fraction(self):
        return 1.0 if self.state == 'done' else (self.done / self.total if self.total else 0.0)


class Downloader:
    def __init__(self):
        self.listeners = []
        self.jobs = []
        self.lock = threading.Lock()
        self.running = 0
        self.last_tell = 0

    # --- what the rest of the app reads ---
    @property
    def busy(self):
        return any(j.state in ('waiting', 'running') for j in self.jobs)

    @property
    def errors(self):
        return sum(j.errors for j in self.jobs if j.state != 'cancelled')

    @property
    def stop(self):
        return False

    @stop.setter
    def stop(self, v):
        if v:
            self.cancel_all()

    @property
    def done(self):
        return sum(j.done for j in self.jobs)

    @property
    def total(self):
        return sum(max(j.total, 1) for j in self.jobs)

    @property
    def what(self):
        r = [j for j in self.jobs if j.state == 'running']
        return ' · '.join(j.title for j in r)

    def listen(self, fn):
        self.listeners.append(fn)

    def tell(self, force=False):
        now = time.time()
        if not force and now - self.last_tell < 0.15:
            return
        self.last_tell = now
        for fn in list(self.listeners):
            GLib.idle_add(lambda fn=fn: (fn(self), False)[1])

    # --- adding to the queue ---
    def start(self, plan):
        """plan: {'bibles': [tr, ...], 'dict': [lang, ...], 'maps': bool, 'library': bool, 'commentary': bool, 'study': bool, 'today': [lang, ...]}
        each part becomes its own download in the queue (a part already waiting or running is not added twice)"""
        jobs = []
        for tr in plan.get('bibles', []):
            jobs.append(Job('bible', tr, 'The Holy Bible · ' + tr))
        if plan.get('dict'):
            jobs.append(Job('dict', sorted(set(plan['dict'])), 'Bible Dictionary'))
        if plan.get('maps'):
            jobs.append(Job('maps', sorted(set(plan.get('dict') or [lang()])), 'Bible Maps'))
        if plan.get('library'):
            jobs.append(Job('library', sorted(set(plan.get('dict') or [lang()])), 'The Church Fathers: their writings'))
        if plan.get('commentary'):
            jobs.append(Job('commentary', None, 'The Church Fathers on the Bible'))
        if plan.get('study', plan.get('commentary')):
            jobs.append(Job('study', None, 'For the reader: cross-references, Greek and Hebrew'))
        for lg in plan.get('today', []):
            jobs.append(Job('today', lg, 'Today with God · ' + lg))
        # 2.27: the Library's Audio Bibles (a recording, all or some books), one writing of the Church Fathers, the games
        for a in plan.get('audio', []):
            jobs.append(Job('audio', a, 'Audio Bible · ' + (a.get('name') or a['tr']) + (' · ' + a['label'] if a.get('label') else '')
                            + (' · ' + a['bname'] if a.get('bname') else '')))
        for w in plan.get('works', []):
            jobs.append(Job('work', w['id'], 'The Church Fathers · ' + (w.get('name') or w['id'])))
        if plan.get('games'):
            jobs.append(Job('games', None, 'Good Fun games'))
        for c in plan.get('sword', []):
            jobs.append(Job('sword', {k: v for k, v in c.items() if not k.startswith('_') or k in ('_name', '_source', '_kind')}, 'Library · ' + (c.get('Description') or c['_name'])))
        with self.lock:
            busy = {j.key for j in self.jobs if j.state in ('waiting', 'running')}
            # finished downloads leave the list when new ones come
            self.jobs = [j for j in self.jobs if j.state in ('waiting', 'running')]
            for j in jobs:
                j.fresh = bool(plan.get('refresh'))
                if j.key not in busy:
                    self.jobs.append(j)
        self.save(); self.tell(True)
        self.pump()

    # 4.50: what is waiting or running is written down: if the app or the computer is closed, it goes on the next time
    def save(self):
        try:
            STORE.set_kv('dl_queue', [[j.kind, j.arg, j.title, j.fresh] for j in self.jobs if j.state in ('waiting', 'running')])
        except Exception as e:
            print('download queue', e)

    def resume(self):
        with self.lock:
            busy = {j.key for j in self.jobs if j.state in ('waiting', 'running')}
            for q in STORE.kv('dl_queue') or []:
                try:
                    j = Job(q[0], q[1], q[2]); j.fresh = bool(q[3])
                    if hasattr(self, 'get_' + j.kind) and j.key not in busy:
                        self.jobs.append(j)
                except Exception:
                    pass
        if self.busy:
            self.tell(True); self.pump()

    def pump(self):
        with self.lock:
            while self.running < WORKERS:
                j = next((x for x in self.jobs if x.state == 'waiting'), None)
                if not j:
                    break
                j.state = 'running'; self.running += 1
                threading.Thread(target=self.run, args=(j,), daemon=True).start()

    def run(self, job):
        try:
            if job.kind in ('commentary', 'study'):
                job.arg = info(refresh=False).get('commentary') or []
            getattr(self, 'get_' + job.kind)(job, job.arg)
            # 4.26: a download where some parts came and some did not is "partial" (shown with a Try again), not "done"
            job.state = 'cancelled' if job.cancel else ('done' if job.errors == 0 else ('partial' if job.done > job.errors else 'failed'))
        except Exception as e:
            print('download', job.kind, job.arg, e)
            job.errors += 1; job.state = 'cancelled' if job.cancel else 'failed'
        finally:
            with self.lock:
                self.running -= 1
            self.save()
            STORE.set_kv('downloaded', (STORE.kv('downloaded', 0) or 0) + 1)
            self.tell(True)
            self.pump()

    def cancel(self, job):
        job.cancel = True
        if job.state == 'waiting':
            job.state = 'cancelled'
        self.save(); self.tell(True)

    def cancel_all(self):
        for j in self.jobs:
            if j.state in ('waiting', 'running'):
                self.cancel(j)

    def retry(self, job):
        with self.lock:
            j = Job(job.kind, job.arg, job.title); j.fresh = job.fresh
            self.jobs = [x for x in self.jobs if x is not job]
            self.jobs.append(j)
        self.save(); self.tell(True); self.pump()

    def clear_finished(self):
        with self.lock:
            self.jobs = [j for j in self.jobs if j.state in ('waiting', 'running')]
        self.tell(True)

    # --- helpers for each kind ---
    def step(self, job, what=''):
        with job.lock:
            job.done += 1
            if what:
                job.what = what
        self.tell()

    def files(self, job, rels, label, dest=lambda f: f, quiet=False):
        job.total += len(rels); self.tell()
        def one(f):
            if job.cancel:
                return
            if not job.fresh and os.path.exists(os.path.join(FILES, dest(f))):   # 2.27: kept already: goes on from where it stopped
                self.step(job, label); return
            try:
                def one_file():
                    data = NET.file(f)
                    good(f, data)   # 4.26: a broken or empty file never takes the place of a good one
                    return data
                write_file(dest(f), keep(job, one_file))
            except Stopped:
                return
            except Exception:
                if not quiet:
                    job.errors += 1
            self.step(job, label)
        with ThreadPoolExecutor(PARALLEL) as ex:
            list(ex.map(one, rels))

    # --- each kind ---
    def get_bible(self, job, tr):
        r = keep(job, lambda: NET.ajax('kjtb_data', op='books', tr=tr))
        books = (r.get('data') or []) if r.get('success') else []
        if not books:
            job.errors += 1; return
        job.total += len(books); self.tell()
        def one(nb):
            n, b = nb
            if job.cancel:
                return
            code = b['book_code']
            if not job.fresh and STORE.chapters(tr, code):   # 2.27: kept already
                self.step(job, b.get('book') or code); return
            try:
                rr = keep(job, lambda: NET.ajax('kjtb_data', op='offline_book', tr=tr, book=code))
            except Stopped:
                return
            except Exception:
                rr = {}
            if rr.get('success') and isinstance(rr.get('data'), list) and rr['data']:   # 4.26: an empty answer keeps the book that is here
                STORE.put_book(tr, code, b.get('book') or code, n, rr['data'])
            else:
                job.errors += 1
            self.step(job, b.get('book') or code)
        with ThreadPoolExecutor(PARALLEL) as ex:
            list(ex.map(one, enumerate(books)))

    def get_dict(self, job, langs):
        ls = sorted(set(['en'] + list(langs)))
        self.files(job, ['dictionary/%s.json' % lg for lg in ls] + ['dictionary/people.json', 'dictionary/names.json'] + ['dictionary/names-%s.json' % lg for lg in ls if lg != 'en'], 'Bible Dictionary')

    def get_maps(self, job, langs):
        files = MAP_FILES + ['names-%s.json' % l for l in set(langs) if l != 'en'] + ['relief/overview.jpg'] + ['relief/t%d-%d.jpg' % (r, c) for r in range(3) for c in range(6)]
        self.files(job, ['maps/' + f for f in files], 'Bible Maps')

    def get_library(self, job, langs):
        idx = json.loads(keep(job, lambda: NET.file('library/index.json')).decode('utf-8'))
        # 2.10: books in another language (the Russian Philokalia and Lives of the Saints) only for that language
        langs = set(langs or [lang()])
        idx = [f for f in idx if not f.get('lang') or f['lang'] in langs]
        write_file('library/index.json', json.dumps(idx).encode())
        try:   # the topics, eras and colours of the Church Fathers page (the same as on the website)
            write_file('library/topics.json', NET.file('library/topics.json'))
        except Exception:
            pass
        self.files(job, ['library/%s.json.gz' % f['id'] for f in idx], 'The Church Fathers')

    def get_commentary(self, job, books):
        self.files(job, ['fathers/%s.json.gz' % b for b in books], 'The Church Fathers on the Bible')

    def get_study(self, job, _):
        """for the reader: the cross-references of every verse, the Greek and Hebrew words, and the words of Christ in red"""
        en = (STORE.kv('info') or {}).get('books', {}).get('en', {})
        files = ['xref/%s.json' % b for b in OT + NT] + ['words/%s.json.gz' % b for b in OT + NT] + ['words/lexicon.json.gz', 'words/morph.json.gz']
        files += ['../assets/red-letters/%s.json' % en[b] for b in NT if b in en]
        self.files(job, files, 'For the reader', dest=lambda f: f.replace('../assets/', ''), quiet=True)  # not every book has every kind

    def get_sword(self, job, c):
        """one book of the free libraries (CrossWire, AndBible); a Bible is also made one of the app's Bibles"""
        from . import sword
        job.total = 1; self.tell()
        def step(what):
            if job.total == 1:
                job.total = 1 + 90
            self.step(job, what)
        keep(job, lambda: sword.install(c, step, lambda: job.cancel))
        self.step(job, 'done'); job.done = job.total
        self.tell(True)
        GLib.idle_add(lambda: (self.after_sword(), False)[1])

    def after_sword(self):
        for fn in self.sword_listeners:
            fn()

    sword_listeners = []

    # ---------- 2.27
    def get_audio(self, job, a):
        """a recording of a Bible, chapter by chapter (a chapter already here is not fetched again)"""
        from .audio import atr
        tr, track = a['tr'], a.get('track') or ''
        books = a.get('books') or {}
        folder = tr + ('_' + track if track else '')
        todo = [(b, int(c)) for b in books for c in books[b]]
        job.total = len(todo); self.tell()
        def one(bc):
            b, c = bc
            if job.cancel:
                return
            dest = os.path.join(FILES, 'audio', folder, b, '%d.mp3' % c)
            if os.path.exists(dest) and not job.fresh:
                self.step(job, '%s %d' % (b, c)); return
            try:
                def one_chapter():
                    r = NET.ajax('kjtb_audio', tr=atr(tr), book=b, ch=c, track=track)
                    d = r.get('data') if r.get('success') else None
                    if not d or not d.get('url'):
                        raise LookupError('none')
                    data = NET.get(d['url'], timeout=60, strict=True)
                    good('x.mp3', data)
                    return d, data
                d, data = keep(job, one_chapter)
                p = file_path('audio/%s/%s/%d.mp3' % (folder, b, c))
                # 4.26: the recording and its timing (which verse is heard when) are kept together, or neither
                with open(p[:-4] + '.json.part', 'w') as f:
                    json.dump({'v': d.get('v') or []}, f)
                with open(p + '.part', 'wb') as f:
                    f.write(data)
                os.replace(p[:-4] + '.json.part', p[:-4] + '.json')
                os.replace(p + '.part', p)
            except Stopped:
                return
            except Exception:
                job.errors += 1
            self.step(job, '%s %d' % (a.get('bnames', {}).get(b, b), c))
        with ThreadPoolExecutor(2) as ex:
            list(ex.map(one, todo))

    _idx_lock = threading.Lock()

    def get_work(self, job, wid):
        """one Father (all his writings); his entry is added to the list kept here"""
        try:
            srv = json.loads(NET.file('library/index.json').decode('utf-8'))
            with self._idx_lock:
                try:
                    local = json.loads(read_file('library/index.json', as_json=False) or b'[]')
                except Exception:
                    local = []
                have = {x['id'] for x in local}
                local += [x for x in srv if x['id'] == wid and wid not in have]
                write_file('library/index.json', json.dumps(local).encode())
                if not os.path.exists(os.path.join(FILES, 'library', 'topics.json')):
                    write_file('library/topics.json', NET.file('library/topics.json'))
        except Exception:
            pass
        self.files(job, ['library/%s.json.gz' % wid], 'The Church Fathers')

    def get_games(self, job, _):
        from . import sitecache
        def prog(i, n):
            job.total = n; job.done = i; self.tell()
            return False
        n = sitecache.keep_games(prog, cancel=lambda: job.cancel, fresh=job.fresh)
        if not n:
            job.errors += 1
        job.done = job.total = max(job.total, 1)
        cb = getattr(sitecache, 'ON_DONE', None)   # 2.41: says whether anything new was downloaded
        if cb and n and not job.cancel:
            sitecache.ON_DONE = None
            GLib.idle_add(lambda: (cb(sitecache.LAST['new']), False)[1])

    def get_today(self, job, lg):
        job.total = 1
        r = keep(job, lambda: NET.ajax('kjtb_desk', op='today', lang=lg, days=62))
        if r.get('success'):
            STORE.set_kv('today_' + lg, r['data'])
        else:
            job.errors += 1
        self.step(job, 'Today with God')


DL = Downloader()


def default_plan(langs, everything=True):
    return {'bibles': [DEFAULT_BIBLES[l] for l in langs if l in DEFAULT_BIBLES], 'dict': langs, 'maps': True,
            'library': everything, 'commentary': everything, 'today': langs}


def have_data():
    return bool(STORE.bibles())
