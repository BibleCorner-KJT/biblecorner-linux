# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""Knowing Jesus Today for Linux: the data kept on this computer, and the website it comes from.

Everything the app shows lives in one folder of your own (~/.var/app/today.knowingjesus.KJT/data/kjt):
 - kjt.db       the Bibles (every verse, with a search index), your study, and small settings
 - files/       the dictionary, the maps, the Church Fathers' library and commentary, saved audio
The website is asked only to fetch these (once, and for updates), to sign in, and to keep your study in step
with My KJT.
"""
import gzip, hashlib, http.cookiejar, json, os, socket, sqlite3, sys, threading, time, urllib.error, urllib.parse, urllib.request

# 2.29: try the website's IPv4 address first. On a computer whose IPv6 is broken (it has an address, but nothing
# gets through), every request waited on IPv6 first and the app said it was offline; other computers were fine.
_gai = socket.getaddrinfo
def _gai4(*a, **k):
    r = _gai(*a, **k)
    return sorted(r, key=lambda x: 0 if x[0] == socket.AF_INET else 1)
socket.getaddrinfo = _gai4
from gi.repository import GLib, Gio

SITE = os.environ.get('KJT_SITE', 'https://knowingjesus.today').rstrip('/')
AJAX = SITE + '/wp-admin/admin-ajax.php'
UA = 'KnowingJesusToday-Linux/2.0 (+https://knowingjesus.today)'
LANGS = ['en', 'ar', 'el', 'ru', 'zh', 'fr', 'hi', 'es', 'tl', 'de', 'pt', 'nl', 'pl', 'id', 'sv', 'bn', 'ur', 'fa', 'sw', 'ro', 'uk', 'ml', 'sr', 'tr']
LANG_NAMES = {'en': 'English', 'ar': 'العربية', 'el': 'Ελληνικά', 'ru': 'Русский', 'zh': '简体中文', 'zh-hant': '繁體中文', 'fr': 'Français', 'hi': 'हिन्दी', 'es': 'Español', 'tl': 'Filipino', 'de': 'Deutsch', 'pt': 'Português', 'nl': 'Nederlands', 'pl': 'Polski', 'id': 'Bahasa Indonesia', 'sv': 'Svenska', 'bn': 'বাংলা', 'ur': 'اردو', 'fa': 'فارسی', 'sw': 'Kiswahili', 'ro': 'Română', 'uk': 'Українська', 'ml': 'മലയാളം', 'sr': 'Српски', 'tr': 'Türkçe'}
DEFAULT_BIBLES = {'en': 'eng-kjv', 'ar': 'arb-vd', 'el': 'grcorth', 'ru': 'russyn', 'zh': 'cmn-cu89s', 'fr': 'fraLSG', 'hi': 'hin2017', 'es': 'spaRV1909', 'tl': 'tglulb', 'de': 'deu1912', 'pt': 'porbrbsl', 'nl': 'nldsv', 'pl': 'polgdanska', 'id': 'indayt', 'sv': 'swe1917', 'bn': 'benirv', 'ur': 'urdgvu', 'fa': 'pesOPV', 'sw': 'swhonen', 'ro': 'ronbtf', 'uk': 'ukroh1988', 'ml': 'malirv', 'sr': 'srpdke', 'tr': 'eng-kjv'}
RTL = {'ar', 'he', 'fa', 'ur'}
OT = 'GEN EXO LEV NUM DEU JOS JDG RUT 1SA 2SA 1KI 2KI 1CH 2CH EZR NEH EST JOB PSA PRO ECC SNG ISA JER LAM EZK DAN HOS JOL AMO OBA JON MIC NAM HAB ZEP HAG ZEC MAL'.split()
NT = 'MAT MRK LUK JHN ACT ROM 1CO 2CO GAL EPH PHP COL 1TH 2TH 1TI 2TI TIT PHM HEB JAS 1PE 2PE 1JN 2JN 3JN JUD REV'.split()
ALIAS = {'MAR': 'MRK', 'JOH': 'JHN', 'JN': 'JHN', 'JAM': 'JAS', '1JO': '1JN', '2JO': '2JN', '3JO': '3JN', 'PHI': 'PHP', 'EZE': 'EZK', 'JOE': 'JOL', 'SOL': 'SNG', 'NAH': 'NAM', 'ZCH': 'ZEC', 'PS': 'PSA', 'PSM': 'PSA', 'JDE': 'JUD'}

DATA = os.path.join(GLib.get_user_data_dir(), 'kjt')
FILES = os.path.join(DATA, 'files')
CONF = os.path.join(GLib.get_user_config_dir(), 'kjt')
for d in (DATA, FILES, CONF):
    os.makedirs(d, exist_ok=True)


def canon(code):
    c = (code or '').upper().replace(' ', '').replace('.', '')
    return ALIAS.get(c, c)


# ------------------------------------------------------------------------------------------------
# settings
# ------------------------------------------------------------------------------------------------
class Settings:
    def __init__(self):
        self.path = os.path.join(CONF, 'settings.json')
        try:
            with open(self.path) as f:
                self.d = json.load(f)
        except Exception:
            self.d = {}

    def get(self, k, default=None):
        return self.d.get(k, default)

    def set(self, k, v):
        self.d[k] = v
        try:
            with open(self.path + '.part', 'w') as f:
                json.dump(self.d, f)
            os.replace(self.path + '.part', self.path)
        except Exception as e:
            # 4.26: a setting that could not be kept is written down (problems.log), not passed over in silence
            self.failed = str(e)[:120]
            log_problem('settings not saved (%s): %s' % (k, self.failed))


SET = Settings()


def system_lang():
    import locale
    l = (os.environ.get('LANG') or locale.getlocale()[0] or 'en')[:2].lower()
    return l if l in LANGS else 'en'


def lang():
    """the language of Today with God, the dictionary and the maps: the one chosen in Downloads, else the computer's own"""
    if SET.get('lang_chosen'):
        return SET.get('lang', 'en')
    return system_lang()


# ------------------------------------------------------------------------------------------------
# the store
# ------------------------------------------------------------------------------------------------
class Store:
    def __init__(self):
        self.lock = threading.RLock()
        self.memo = {}  # small settings read once
        self.bookmemo = {}
        self.smartmemo = {}; self.smartlock = threading.Lock()
        self.db = sqlite3.connect(os.path.join(DATA, 'kjt.db'), check_same_thread=False)
        self.db.execute('PRAGMA journal_mode=WAL')
        x = self.db.execute
        x('CREATE TABLE IF NOT EXISTS verse (tr TEXT, book TEXT, ch INTEGER, v INTEGER, text TEXT, PRIMARY KEY (tr, book, ch, v))')
        x('CREATE TABLE IF NOT EXISTS book (tr TEXT, code TEXT, name TEXT, ord INTEGER, PRIMARY KEY (tr, code))')
        x("CREATE VIRTUAL TABLE IF NOT EXISTS vsearch USING fts5(text, tr UNINDEXED, book UNINDEXED, ch UNINDEXED, v UNINDEXED, tokenize='unicode61 remove_diacritics 2')")
        x('CREATE TABLE IF NOT EXISTS kv (k TEXT PRIMARY KEY, v TEXT)')
        x('CREATE TABLE IF NOT EXISTS record (id TEXT PRIMARY KEY, j TEXT)')
        x('CREATE TABLE IF NOT EXISTS pad (tag TEXT PRIMARY KEY, j TEXT)')
        x('CREATE TABLE IF NOT EXISTS outbox (n INTEGER PRIMARY KEY AUTOINCREMENT, j TEXT)')
        self.db.commit()

    # 4.26: every change to the database is whole or not at all (a failure half-way puts everything back)
    def tx(self):
        store = self
        class _T:
            def __enter__(self):
                store.lock.acquire()
                return store.db
            def __exit__(self, et, ev, tb):
                try:
                    if et is None:
                        store.db.commit()
                    else:
                        store.db.rollback()
                        log_problem('database change put back: %s' % ev)
                finally:
                    store.lock.release()
                return False
        return _T()

    # small things
    def kv(self, k, default=None):
        if k in self.memo:
            return self.memo[k] if self.memo[k] is not None else default
        with self.lock:
            r = self.db.execute('SELECT v FROM kv WHERE k=?', (k,)).fetchone()
        v = json.loads(r[0]) if r else None
        self.memo[k] = v
        return v if v is not None else default

    def set_kv(self, k, v):
        with self.tx() as db:
            db.execute('INSERT OR REPLACE INTO kv VALUES (?,?)', (k, json.dumps(v)))
        self.memo[k] = v

    # the Bibles
    def put_book(self, tr, code, name, ord_, rows):
        with self.tx():
            self.db.execute('DELETE FROM verse WHERE tr=? AND book=?', (tr, code))
            self.db.execute('DELETE FROM vsearch WHERE tr=? AND book=?', (tr, code))
            vals = [(tr, code, int(r['chapter']), int(r['verse']), r['text']) for r in rows if str(r.get('chapter', '')).isdigit() and str(r.get('verse', '')).isdigit()]
            self.db.executemany('INSERT OR REPLACE INTO verse VALUES (?,?,?,?,?)', vals)
            self.db.executemany('INSERT INTO vsearch (text, tr, book, ch, v) VALUES (?,?,?,?,?)', [(strip_tags(v[4]), tr, code, v[2], v[3]) for v in vals])
            self.db.execute('INSERT OR REPLACE INTO book VALUES (?,?,?,?)', (tr, code, name, ord_))
        self.bookmemo.pop(tr, None); self.smartmemo.pop(tr, None)

    def has_book(self, tr, code):
        with self.lock:
            return self.db.execute('SELECT 1 FROM verse WHERE tr=? AND book=? LIMIT 1', (tr, code)).fetchone() is not None

    def bibles(self):
        with self.lock:
            return [r[0] for r in self.db.execute('SELECT DISTINCT tr FROM book')]

    def books(self, tr):
        if tr in self.bookmemo:
            return self.bookmemo[tr]
        r = self._books(tr)
        w = self.web_books(tr)   # 4.47: a Bible read from the website, not all kept yet: all its books
        if len(w) > len(r):
            r = w
        self.bookmemo[tr] = r
        return r

    def web_books(self, tr):
        return [tuple(x) for x in (self.kv('wbooks_' + tr) or [])]

    def set_web_books(self, tr, books):
        self.set_kv('wbooks_' + tr, [list(b) for b in books]); self.bookmemo.pop(tr, None)

    def _books(self, tr):
        with self.lock:
            rows = self.db.execute('SELECT code, name FROM book WHERE tr=? ORDER BY ord', (tr,)).fetchall()
        allb = OT + NT
        def pos(c):
            c = canon(c)
            return allb.index(c) if c in allb else 1000
        out, last = [], -1
        for i, (c, n) in enumerate(rows):
            p = pos(c)
            if p < 1000:
                last = p
            out.append((c, n, p if p < 1000 else last + 0.001 * (i + 1)))
        out.sort(key=lambda x: x[2])
        return [(c, n) for c, n, _ in out]

    def chapters(self, tr, book):
        with self.lock:
            return [r[0] for r in self.db.execute('SELECT DISTINCT ch FROM verse WHERE tr=? AND book=? ORDER BY ch', (tr, book))]

    def chapter(self, tr, book, ch):
        with self.lock:
            return self.db.execute('SELECT v, text FROM verse WHERE tr=? AND book=? AND ch=? ORDER BY v', (tr, book, ch)).fetchall()

    def find_book(self, tr, code):
        """the same book under another code in this Bible (JHN / JOH ...)"""
        c = canon(code)
        for b, _ in self.books(tr):
            if canon(b) == c:
                return b
        return None

    def passage(self, tr, book, c1, v1, c2=None, v2=None):
        b = self.find_book(tr, book)
        if not b:
            return []
        c2 = c2 or c1; v2 = v2 or v1
        with self.lock:
            rows = self.db.execute('SELECT ch, v, text FROM verse WHERE tr=? AND book=? AND ch BETWEEN ? AND ? ORDER BY ch, v', (tr, b, c1, c2)).fetchall()
        return [r for r in rows if (r[0], r[1]) >= (c1, v1) and (r[0], r[1]) <= (c2, v2 if v2 else 999)]

    def search(self, tr, q, limit=300, prefix=False):
        """2.55: prefix=True while typing, so 'lov' already finds love and loved"""
        q = q.strip()
        if not q:
            return []
        with self.lock:
            if any('一' <= ch <= '鿿' for ch in q):
                return self.db.execute('SELECT book, ch, v, text FROM verse WHERE tr=? AND text LIKE ? LIMIT ?', (tr, '%' + q + '%', limit)).fetchall()
            words = ['"' + w.replace('"', '') + '"' for w in q.split() if w]
            if prefix and words and len(words[-1]) > 3:
                words[-1] += '*'
            try:
                return self.db.execute('SELECT book, ch, v, text FROM vsearch WHERE vsearch MATCH ? AND tr=? LIMIT ?', (' '.join(words), tr, limit)).fetchall()
            except sqlite3.OperationalError:
                return []

    # 4.33: the smarter search (spelling forgiven, every form of a word, modern English finds the King James words, best first)
    def smart_index(self, tr, wait=True):
        """the Bible ready to search (about a second to make, once, then kept); wait=False: None while it is made in the background"""
        ix = self.smartmemo.get(tr)
        if ix is not None or not wait and not self.smartlock.acquire(blocking=False):
            return ix
        if wait:
            self.smartlock.acquire()
        try:
            ix = self.smartmemo.get(tr)
            if ix is None:
                from . import smartsearch
                with self.lock:
                    rows = self.db.execute('SELECT v.book, v.ch, v.v, v.text FROM verse v LEFT JOIN book b ON b.tr=v.tr AND b.code=v.book '
                                           'WHERE v.tr=? ORDER BY b.ord, v.ch, v.v', (tr,)).fetchall()
                if not rows:
                    return None
                ix = self.smartmemo[tr] = smartsearch.Index(rows, (bible_lang(tr) or ('en' if tr.startswith('eng') else '')) == 'en')
            return ix
        finally:
            self.smartlock.release()

    def smart_ready(self, tr):
        """make the search ready in the background (when the search opens), so the first search is quick"""
        if tr not in self.smartmemo:
            threading.Thread(target=self.smart_index, args=(tr,), daemon=True).start()

    def smart_search(self, tr, q, limit=300):
        """-> dict(rows, total, full, fixed, marks), or None when this Bible is not on this device"""
        ix = self.smart_index(tr)
        return ix.search(q, limit) if ix else None

    def bible_size(self):
        with self.lock:
            return self.db.execute('SELECT tr, COUNT(DISTINCT code) FROM book GROUP BY tr').fetchall()

    def delete_bible(self, tr):
        with self.tx():
            for t in ('verse', 'book', 'vsearch'):
                self.db.execute('DELETE FROM %s WHERE tr=?' % t, (tr,))
        self.set_kv('wbooks_' + tr, [])
        self.bookmemo.pop(tr, None); self.smartmemo.pop(tr, None)

    # your study
    def records(self):
        with self.lock:
            return [json.loads(r[0]) for r in self.db.execute('SELECT j FROM record')]

    def put_records(self, recs, replace=False):
        with self.tx():
            if replace:
                self.db.execute('DELETE FROM record')
            self.db.executemany('INSERT OR REPLACE INTO record VALUES (?,?)', [(r['id'], json.dumps(r)) for r in recs])

    def del_record(self, rid):
        with self.tx() as db:
            db.execute('DELETE FROM record WHERE id=?', (rid,))

    def pads(self):
        with self.lock:
            return [json.loads(r[0]) for r in self.db.execute('SELECT j FROM pad')]

    def put_pads(self, pads, replace=False):
        with self.tx():
            if replace:
                self.db.execute('DELETE FROM pad')
            self.db.executemany('INSERT OR REPLACE INTO pad VALUES (?,?)', [(p['tag'], json.dumps(p)) for p in pads])

    def del_pad(self, tag):
        with self.tx() as db:
            db.execute('DELETE FROM pad WHERE tag=?', (tag,))

    def queue(self, op):
        with self.tx() as db:
            db.execute('INSERT INTO outbox (j) VALUES (?)', (json.dumps(op),))

    def outbox(self):
        with self.lock:
            return [(n, json.loads(j)) for n, j in self.db.execute('SELECT n, j FROM outbox ORDER BY n')]

    def done(self, n):
        with self.tx() as db:
            db.execute('DELETE FROM outbox WHERE n=?', (n,))

    def update_job(self, n, op):
        """4.26: a change still waiting (how many times it was tried)"""
        with self.tx() as db:
            db.execute('UPDATE outbox SET j=? WHERE n=?', (json.dumps(op), n))


def strip_tags(s):
    import re
    return re.sub(r'<[^>]+>', '', s or '')


def file_path(rel):
    p = os.path.join(FILES, rel)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    return p


_FILE_MEMO = {}  # the last files read, kept while they are unchanged (the reader opens the same ones again and again)


def read_file(rel, as_json=True):
    p = os.path.join(FILES, rel)
    try:
        st = os.stat(p)
    except OSError:
        return None
    key = (rel, as_json)
    hit = _FILE_MEMO.get(key)
    if hit and hit[0] == st.st_mtime:
        return hit[1]
    with open(p, 'rb') as f:
        b = f.read()
    if rel.endswith('.gz'):
        b = gzip.decompress(b)
    v = json.loads(b.decode('utf-8')) if as_json else b
    if as_json and not rel.startswith('library/'):
        if len(_FILE_MEMO) > 24:
            _FILE_MEMO.pop(next(iter(_FILE_MEMO)))
        _FILE_MEMO[key] = (st.st_mtime, v)
    return v


def write_file(rel, data):
    p = file_path(rel)
    with open(p + '.part', 'wb') as f:
        f.write(data)
    os.replace(p + '.part', p)


# ------------------------------------------------------------------------------------------------
# the website
# ------------------------------------------------------------------------------------------------
class Net:
    def __init__(self):
        self.jar = http.cookiejar.LWPCookieJar(os.path.join(DATA, 'cookies.txt'))
        try:
            self.jar.load(ignore_discard=True)
        except Exception:
            pass
        self.op = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(self.jar))
        self.lock = threading.Lock()
        self.down_until = 0

    def online(self):
        """2.29: the computer's own network report is not trusted alone. On some computers (a VPN, a network
        NetworkManager does not know, an older portal) it says "no network" while the internet works: then the
        website itself is asked.
        2.31: that question is asked in the background, never while the window waits (it froze the window, for
        example when Churches near me opened). Until the answer comes, the app tries: a request that fails marks
        the website as unreachable for a moment by itself."""
        if time.time() < self.down_until:
            return False
        try:
            if Gio.NetworkMonitor.get_default().get_network_available():
                return True
        except Exception:
            return True
        now = time.time()
        if now - getattr(self, 'probe_at', 0) > 60 and not getattr(self, 'probing', False):
            self.probe_at = now; self.probing = True
            def ask():
                try:
                    self.probe_ok = self.reach()
                finally:
                    self.probing = False
            threading.Thread(target=ask, daemon=True).start()
        return getattr(self, 'probe_ok', True)

    def reach(self, timeout=6):
        """is the website really reachable? (the reason is kept in self.why when it is not)"""
        try:
            req = urllib.request.Request(SITE + '/wp-includes/images/blank.gif', headers={'User-Agent': UA}, method='HEAD')
            self.op.open(req, timeout=timeout).read()
            self.why = ''; return True
        except urllib.error.HTTPError:
            self.why = ''; return True          # the website answered: we are online
        except Exception as e:
            self.why = str(getattr(e, 'reason', e) or e)[:200]
            return False

    def retry(self):
        """"Try again": forget that the website failed a moment ago"""
        self.down_until = 0; self.probe_at = 0

    def get(self, url, data=None, timeout=40, strict=False, headers=None):
        if not url.startswith('http'):
            url = SITE + url
        body = urllib.parse.urlencode(data).encode() if isinstance(data, dict) else data
        req = urllib.request.Request(url, data=body, headers=dict({'User-Agent': UA, 'Accept-Encoding': 'identity'}, **(headers or {})))
        try:
            r = self.op.open(req, timeout=timeout)
            out = r.read()
        except urllib.error.HTTPError as e:
            out = e.read()
            if e.code >= 500 or strict:
                raise
        except Exception:
            # 2.20: only the website itself failing means "offline" (a map picture or a route service that
            # fails must not stop the rest, such as the church directory)
            if url.startswith(SITE) or url.startswith(AJAX):
                self.down_until = time.time() + 15
                try:
                    self.why = str(sys.exc_info()[1])[:200]
                except Exception:
                    pass
            raise
        with self.lock:
            try:
                self.jar.save(ignore_discard=True)
                os.chmod(self.jar.filename, 0o600)   # 2.14: the sign-in stays readable by you alone
            except Exception:
                pass
        return out

    def ajax(self, action, post=None, **q):
        url = AJAX + '?' + urllib.parse.urlencode(dict({'action': action}, **q))
        b = self.get(url, post)
        try:
            return json.loads(b.decode('utf-8'))
        except Exception:
            return {'success': False, 'data': {'message': 'The website answered something unexpected.'}}

    def file(self, rel_url):
        """a file under the plugin's data/ folder"""
        info = STORE.kv('info') or {}
        base = info.get('data') or (SITE + '/wp-content/plugins/kjt-local-bible/data/')
        if os.environ.get('KJT_SITE') and base.startswith('http') and not base.startswith(SITE):
            base = SITE + '/' + base.split('/', 3)[3]
        return self.get(base + rel_url, timeout=120, strict=True)

    def signed_out(self):
        self.jar.clear()
        try:
            self.jar.save(ignore_discard=True)
        except Exception:
            pass


STORE = Store()
NET = Net()


def info(refresh=False):
    """what the website offers (Bibles, names, ...); kept for offline use"""
    i = STORE.kv('info')
    if (refresh or not i) and NET.online():
        try:
            r = NET.ajax('kjtb_desk', op='info')
            if r.get('success'):
                i = r['data']; STORE.set_kv('info', i)
        except Exception:
            pass
    return i or {}


BIBLE_LANGS = {'English': 'en', 'Arabic': 'ar', 'Greek': 'el', 'Russian': 'ru', 'Chinese': 'zh', 'French': 'fr', 'Hindi': 'hi', 'Spanish': 'es', 'Tagalog': 'tl', 'Filipino': 'tl', 'German': 'de', 'Portuguese': 'pt', 'Dutch': 'nl', 'Polish': 'pl'}


def version(tr):
    """[language, name, direction] of a Bible: the website's, or one from the library (CrossWire, AndBible)"""
    v = ((STORE.kv('info') or {}).get('versions') or {}).get(tr)
    if v:
        return v
    r = (STORE.kv('sword_bibles') or {}).get(tr)
    return [r[0], '%s · %s' % (r[1], r[3]), r[2]] if r else None


def bible_lang(tr):
    """the language a Bible is written in (its book names follow it)"""
    v = version(tr)
    for code, t in DEFAULT_BIBLES.items():
        if t == tr:
            return code
    return BIBLE_LANGS.get(v[0]) if v else None


def name_lang(tr):
    """4.78: the language of the book names shown with a Bible: the app's own, when this is its Bible (Turkish reads the King James Version for now)"""
    return lang() if DEFAULT_BIBLES.get(lang()) == tr else bible_lang(tr)


def ref_fix(s, tr=None, lg=None):
    """4.47: German writes a reference as "1. Könige 14,25": chapter and verse with a comma"""
    if not lg and tr:
        lg = name_lang(tr)
    if (lg or lang()) == 'de':
        import re as _re
        return _re.sub(r'(\d+):(\d+)', r'\1,\2', s)
    if lang() in ("ar", "ur", "fa") and '\u2066' not in s:   # 4.63: right to left, "20:19–31" stays in its order
        import re as _re
        return _re.sub(r'\d+:\d+(?:–\d+(?::\d+)?)?', lambda m: '\u2066' + m[0] + '\u2069', s)
    return s


def book_name(code, lg=None, tr=None):
    n = book_name0(code, lg, tr)
    if not lg and tr:
        lg = name_lang(tr)
    if (lg or lang()) == 'de' and n:
        import re as _re
        n = _re.sub(r'^([1-4]) ', r'\1. ', n)
    return n


def book_name0(code, lg=None, tr=None):
    if not lg and tr:
        lg = name_lang(tr)
    lg = lg or lang()
    i = STORE.kv('info') or {}
    c = canon(code)
    n = (i.get('books', {}).get(lg) or {}).get(c) or (i.get('books', {}).get(lg) or {}).get(code)
    if n:
        return n
    if tr:
        for b, nm in STORE.books(tr):
            if b == code and not looks_abbreviated(nm, code):
                return nm
    return (i.get('books', {}).get('en') or {}).get(c) or (i.get('books', {}).get('en') or {}).get(code) or code


def looks_abbreviated(nm, code=''):
    """2.60: a book name that is only a code or an abbreviation ("SOL", "EZE", "Gen.", "1KGS") is never shown"""
    import re as _re
    nm = (nm or '').strip()
    return not nm or nm == (code or '') or nm.endswith('.') or bool(_re.match(r'^[1-4]?\s?[A-Z]{2,5}$', nm))


def run_bg(fn, done=None, *a):
    """fn in the background; done(result or Exception) on the window's thread"""
    def work():
        try:
            r = fn(*a)
        except Exception as e:
            r = e
        if done:
            GLib.idle_add(lambda: (done(r), False)[1])
    threading.Thread(target=work, daemon=True).start()


def log_problem(text):
    """2.18: a line in problems.log (sent with "Report a problem"), so a failure can be found later"""
    try:
        with open(os.path.join(DATA, 'problems.log'), 'a') as f:
            f.write(time.strftime('%Y-%m-%d %H:%M ') + str(text).replace('\n', ' ')[:300] + '\n')
    except Exception:
        pass
