# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""4.33 · A smarter Bible search, the same in the Linux app, the Android app (Search.java) and on the website (search.php).

- All the words, in any order; the whole phrase first.
- Every form of a word: love finds loved, loveth, lovest, loving; in the other languages a word finds the words it begins.
- Spelling mistakes forgiven: a word that is in no verse is matched to the nearest word of this Bible
  ("soldering" -> soldiers, "shepard" -> shepherd), and the page says so ("Showing results for ...").
- Modern English finds the King James words: you -> thee, thou, ye; has -> hath; does -> doth; tomorrow -> morrow.
- English words that mean the same (worry: careful, care, thought, troubled ...), counted a little less.
- When no verse has every word: the verses with most of them, best first (never "nothing" for a verse half remembered).
- Accents and marks never matter (Greek accents, Arabic vowel marks, ё / е).
Everything is worked out here, on this device, from the Bible kept here: no internet.
"""
import bisect, math, re, unicodedata

# ---------- the same letters whatever the accents and marks (as search.php kjtb_s_norm) ----------
_MAP = str.maketrans({'ٱ': 'ا', 'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ى': 'ي', 'ة': 'ه', 'ς': 'σ', 'ё': 'е', 'ſ': 's', 'ı': 'i', '’': "'", 'æ': 'ae', 'œ': 'oe'})


def norm(s):
    s = unicodedata.normalize('NFD', str(s or '').lower())
    s = ''.join(ch for ch in s if ch not in 'ـ\u200c\u200d' and (unicodedata.category(ch) != 'Mn' or '\u0900' <= ch <= '\u0dff'))   # Hindi keeps its vowel signs
    return s.translate(_MAP)


_WORD = re.compile(r"[^\W_][\w\u0900-\u0963\u0966-\u097f\u0980-\u09fe\u0d00-\u0d7f\u200c\u200d']*(?<!')")
_TAGS = re.compile(r'<[^>]+>')


_ELIDE = re.compile(r"^(?:qu|[ldjnsctm])'(?=\w\w)")   # French: l'eternel -> eternel, qu'il -> il


def words(text):
    return [_ELIDE.sub('', w) for w in _WORD.findall(norm(_TAGS.sub(' ', str(text or ''))))]


def cjk(s):
    return any('㐀' <= ch <= '鿿' or '぀' <= ch <= 'ヿ' or '가' <= ch <= '힯' for ch in s)


# ---------- word forms ----------
_IRR = {'saith': 'sa', 'said': 'sa', 'spake': 'spak', 'spoke': 'spok', 'gave': 'gav', 'given': 'giv', 'went': 'went', 'came': 'cam',
        'children': 'child', 'men': 'men', 'women': 'wom', 'brethren': 'breth', 'feet': 'feet', 'hath': 'ha', 'doth': 'do', 'dost': 'do'}
_SUF = ('fulness', 'fulnes', 'ness', 'ings', 'ing', 'eth', 'est', 'edst', 'ied', 'ies', 'ed', 'es', 'ly', 's', 'e', 'y')
_DOUBLE = ('ings', 'ing', 'eth', 'est', 'edst', 'ed')
_AR_BARE = re.compile(r'^(?:[وفبلك]{0,2}ال(?=..)|[وفبلك]{1,2}(?=...))')


def bare(w):
    """an Arabic word without the joined words in front (و ف ب ل ك and the article ال): والكلمة -> كلمه; other words as they are"""
    return _AR_BARE.sub('', w) if w[:1] and '\u0600' <= w[0] <= '\u06ff' else w


def stem(w, english):
    if len(w) <= 3:
        return w
    if english and re.fullmatch(r"[a-z']+", w):
        if w in _IRR:
            return _IRR[w]
        w = re.sub(r"'s$", '', w)
        cut = ''
        for suf in _SUF:
            if len(w) - len(suf) >= 3 and w.endswith(suf):
                w = w[:-len(suf)]; cut = suf
                break
        if cut in _DOUBLE and len(w) >= 4 and re.search(r'([bdgklmnprt])\1$', w):
            w = w[:-1]   # sinned -> sin (but worry stays worr, never wore)
        return w
    if re.match(r'[؀-ۿ]', w):
        w = _AR_BARE.sub('', w)
        if len(w) <= 3:
            return w
    return w[:len(w) - (2 if len(w) >= 7 else 1)]


# ---------- the words it knows: modern English -> the King James words (exact words, never beginnings),
# words that mean the same (counted a little less than the words typed), and the little words left out.
# One file for the Linux app, the Android app (assets/search-words.json) and the website (kjt-local-bible/assets/search-words.json).
import json as _json, os as _os
_D = _json.load(open(_os.path.join(_os.path.dirname(__file__), 'search_words.json'), encoding='utf-8'))
ARCHAIC = _D['archaic']
SYN = {}
for _g in _D['groups']:
    _ws = _g.split()
    for _w in _ws:
        SYN.setdefault(_w, set()).update(x for x in _ws if x != _w)
STOP = set(_D['stop'].split())


def lev(a, b, cap=3):
    """the number of letters to change, add or take away (stops counting above cap)"""
    if abs(len(a) - len(b)) > cap:
        return cap + 1
    prev = list(range(len(b) + 1))
    for i, ca in enumerate(a, 1):
        cur = [i] + [0] * len(b); best = i
        for j, cb in enumerate(b, 1):
            cur[j] = min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (ca != cb))
            if j > 1 and i > 1 and ca == b[j - 2] and a[i - 2] == cb:
                cur[j] = min(cur[j], prev2[j - 2] + 1)   # two letters swapped: one mistake
            best = min(best, cur[j])
        if best > cap:
            return cap + 1
        prev2, prev = prev, cur
    return prev[-1]


class Index:
    """one Bible, ready to search: verses is a list of (book, chapter, verse, text) in the Bible's order"""

    def __init__(self, verses, english):
        self.english = english
        self.verses = verses
        self.toks = []
        post = {}
        for i, (_b, _c, _v, t) in enumerate(verses):
            ws = words(t)
            self.toks.append(ws)
            for w in set(ws):
                post.setdefault(w, []).append(i)
        self.post = post
        self.vocab = sorted(post)
        self.keymap = {}   # Arabic: the words found by their bare form (العالم, والعالم -> عالم)
        for w in self.vocab:
            self.keymap.setdefault(bare(w), []).append(w)
        self.keys = sorted(self.keymap)
        self.freq = {w: len(p) for w, p in post.items()}
        self.stems = {}
        for w in self.vocab:
            self.stems.setdefault(stem(w, english), []).append(w)

    def begins(self, s, near=99):
        """the words of this Bible that begin with s (Arabic: without the joined words in front), at most near letters longer"""
        i = bisect.bisect_left(self.keys, s); out = []
        while i < len(self.keys) and self.keys[i].startswith(s):
            if len(self.keys[i]) - len(s) <= near:
                out.extend(self.keymap[self.keys[i]])
            i += 1
        return out

    def forms(self, w):
        """the forms of a word in this Bible: love -> love, loved, loveth, lovest, loving; son -> son, sons (never song)"""
        st = stem(w, self.english)
        if self.english:
            out = {x for x in self.begins(st) if len(x) - len(st) <= 4 and (len(st) >= 4 or stem(x, True) == st)} if len(st) >= 3 else set()
        elif len(bare(w)) <= 4:
            out = set(self.begins(bare(w), 1))   # doux -> doux (never douze)
        else:
            out = set(self.begins(st, 5))
        if w in self.post:
            out.add(w)
        return out

    def nearest(self, w):
        """a word typed wrongly: the nearest word of this Bible (the most used one when several are as near)"""
        st = stem(w, self.english); n = len(st)
        if n < 3:
            return None
        cap = 1 if n <= 4 else 2
        best = None
        for s2, ws in self.stems.items():
            if abs(len(s2) - n) > cap or len(s2) < 3:
                continue
            if s2[0] != st[0] and (n <= 4 or s2[1:2] != st[1:2]):
                continue   # a first letter wrong only in a long word, and then the second must be right
            d = lev(st, s2, cap)
            if d > cap:
                continue
            for x in ws:
                f = self.freq[x]
                key = (d, -f, x)
                if best is None or key < best[0]:
                    best = (key, x)
        return (best[1], best[0][0]) if best else (None, 9)

    def modern(self, w):
        """English: a modern word typed wrongly (tomorow -> tomorrow, which the King James Bible writes to morrow)"""
        n = len(w); cap = 1 if n <= 4 else 2; best = None
        if n < 4:
            return None, 9
        for k in list(ARCHAIC) + list(SYN):
            if k[0] != w[0] or abs(len(k) - n) > cap:
                continue
            d = lev(w, k, cap)
            if d <= cap and (best is None or (d, k) < best):
                best = (d, k)
        return (best[1], best[0]) if best else (None, 9)

    def search(self, q, limit=300):
        """-> {'rows': [(book, ch, v, text)], 'total', 'full' (verses with every word), 'fixed': [(typed, used)], 'marks': set of words to mark}"""
        q = ' '.join(str(q or '').split())
        out = {'rows': [], 'every': [], 'total': 0, 'full': 0, 'fixed': [], 'marks': set()}
        if not q:
            return out
        if cjk(q):   # Chinese: the letters as typed, anywhere in the verse
            nq = norm(q).replace(' ', '')
            if not hasattr(self, 'plain'):
                self.plain = [norm(_TAGS.sub('', t)).replace(' ', '') for (_b, _c, _v, t) in self.verses]
            hits = [i for i, t in enumerate(self.plain) if nq in t]
            out.update(rows=[self.verses[i] for i in hits[:limit]], every=[True] * min(limit, len(hits)), total=len(hits), full=len(hits)); out['marks'].add(nq)
            return out
        typed = words(q)
        keep = [w for w in typed if w not in STOP] if len(typed) > 1 else typed
        keep = list(dict.fromkeys(keep or typed))[:8]
        terms = []; fixed_to = {}
        for w in keep:
            fs = self.forms(w)
            if self.english:
                for a in ARCHAIC.get(w, ()):
                    if a in self.post:
                        fs.add(a)
            alts = set()
            if self.english and w in SYN:
                for s2 in SYN[w]:
                    alts |= self.forms(s2)
            if not fs and not alts:
                fix, d = self.nearest(w)
                if self.english:
                    m, dm = self.modern(w)
                    if m and dm <= d:
                        fix = m
                if fix:
                    out['fixed'].append((w, fix)); fixed_to[w] = fix; fs = self.forms(fix)
                    if self.english:
                        for a in ARCHAIC.get(fix, ()):
                            if a in self.post:
                                fs.add(a)
                        for s2 in SYN.get(fix, ()):
                            alts |= self.forms(s2)
            alts -= fs
            same = set(ARCHAIC.get(w, ())) if self.english else set()
            terms.append({'w': w, 'forms': fs, 'alts': alts, 'same': same | {fixed_to.get(w, w)}})
        terms = [t for t in terms if t['forms'] or t['alts']]
        if not terms:
            return out
        sets = []
        for t in terms:
            s = set()
            for f in t['forms'] | t['alts']:
                s.update(self.post.get(f, ()))
            sets.append(s)
        n = len(terms)
        every = set.intersection(*sets) if sets else set()
        cand = set(every)
        if n > 1 and len(every) < 20:   # few verses with every word: also those with most of them (at least half)
            cnt = {}
            for s in sets:
                for i in s:
                    cnt[i] = cnt.get(i, 0) + 1
            need = max(2, math.ceil(n / 2)) if n > 2 else 1
            cand |= {i for i, c in cnt.items() if c >= need}
        tw = {t['w']: t['forms'] | {t['w']} for t in terms}
        phrase = [tw.get(w) or (({w} | set(ARCHAIC.get(w, ()))) if self.english else {w}) for w in typed]
        scored = []
        for i in cand:
            ws = self.toks[i]; hit = exact = syn_only = 0; pos = {}
            for k, t in enumerate(terms):
                found = alt = False
                for j, x in enumerate(ws):
                    if x in t['forms']:
                        found = True; exact += x == t['w'] or x in t['same']; pos.setdefault(k, j)
                    elif x in t['alts']:
                        alt = True
                if found:
                    hit += 1
                elif alt:
                    hit += 1; syn_only += 1
            if not hit:
                continue
            every_word = hit == n
            sc = hit * 10 + exact * 3 - syn_only * 4 + (50 if every_word else 0)
            L = len(phrase)
            if L > 1 and any(all(ws[j + k] in phrase[k] for k in range(L)) for j in range(len(ws) - L + 1)):
                sc += 100   # the words as typed, one after the other (any of their forms)
            elif L == 1 and typed[0] in ws:
                sc += 6
            if len(pos) > 1:
                p = [pos[k] for k in sorted(pos)]
                if p == sorted(p):
                    sc += 5
                sc += max(0, 8 - (max(p) - min(p)))
            sc -= min(5, len(ws) // 40)
            scored.append((-sc, i, every_word))
        scored.sort()
        out['total'] = len(scored)
        out['full'] = sum(1 for s in scored if s[2])
        out['rows'] = [self.verses[i] for _s, i, _e in scored[:limit]]
        out['every'] = [e for _s, _i, e in scored[:limit]]
        for t in terms:
            out['marks'] |= t['forms'] | t['alts']
        return out


def mark(text, marks, tag='<span background="#ffe9a8" foreground="#2a2135">%s</span>'):
    """the verse as Pango markup with the words found marked (the words compared without accents or marks)"""
    from html import escape
    plain = _TAGS.sub('', str(text or '')); out = []; at = 0
    if cjk(plain):
        f = plain; spans = []
        for w in marks:
            i = f.find(w)
            while w and i >= 0:
                spans.append((i, i + len(w))); i = f.find(w, i + len(w))
        for a, b in sorted(spans):
            if a >= at:
                out.append(escape(plain[at:a])); out.append(tag % escape(plain[a:b])); at = b
        out.append(escape(plain[at:]))
        return ''.join(out)
    for m in re.finditer(r"[^\W_][\w\u0300-\u036f\u0591-\u05c7\u0610-\u061a\u064b-\u065f\u0670\u0900-\u0963\u0966-\u097f\u0980-\u09fe\u0d00-\u0d7f\u200c\u200d'’]*(?<!['’])", plain):
        w = norm(m.group(0)); a = m.start()
        e = _ELIDE.match(w)
        if e:
            w = w[e.end():]; a += e.end()
        if w in marks:
            out.append(escape(plain[at:a])); out.append(tag % escape(plain[a:m.end()])); at = m.end()
    out.append(escape(plain[at:]))
    return ''.join(out)
