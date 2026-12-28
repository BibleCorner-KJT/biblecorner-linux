# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""The Bible Dictionary: places, names, the Apostles, the Fathers, peoples and words of the faith; and every place on the Bible Maps."""
import json, os, re, html, unicodedata
from gi.repository import Gtk, Adw, GLib, Pango
from .core import DEFAULT_BIBLES, STORE, SET, lang, read_file, book_name, ref_fix, strip_tags, info
from .i18n import _
from .richtext import html_into, make_view

PW = json.load(open(os.path.join(os.path.dirname(__file__), 'place_words.json'), encoding='utf-8'))
HW = json.load(open(os.path.join(os.path.dirname(__file__), 'people_words.json'), encoding='utf-8'))
KINDS = [('', 'All'), ('place', '🏛️ Places'), ('name', '👤 Names'), ('apostle', '🕊️ Apostles'), ('father', '📖 Fathers'), ('people', '🏕️ Peoples'), ('faith', '✝️ The faith'), ('measure', '📏 Measures & money')]
_cache = {}


def fold(s):
    return ''.join(c for c in unicodedata.normalize('NFD', s or '') if unicodedata.category(c) != 'Mn').casefold().replace('ı', 'i')


def fmt(s, *a):
    s = str(s)
    for i, x in enumerate(a):
        s = s.replace('{%d}' % i, str(x))
    return s


def place_entries(l):
    """the places of the Bible Maps, written as dictionary entries (as the website does)"""
    pl = read_file('maps/places.json')
    if not pl or not pl.get('p'):
        return []
    ident = read_file('maps/ident.json') or {}
    names = (read_file('maps/names-%s.json' % l) or {}) if l != 'en' else {}
    W = PW.get(l) or PW['en']
    en = ((STORE.kv('info') or {}).get('books') or {}).get('en') or {}
    def ref(v):
        p = v.split('.'); return ref_fix('%s %s:%s' % (book_name(p[0], l), p[1], p[2]), lg=l)
    def link(v):
        p = v.split('.'); return '<a href="#/p/kjva/%s/%s/%s">%s</a>' % (en.get(p[0], p[0]), p[1], p[2], html.escape(ref(v)))
    def where(x):
        t, a1 = x[0], x[1]; y = x[2] if len(x) > 3 else ''
        return fmt(W.get(t) or '{0}', a1, y) if t else a1
    out, seen = [], set()
    for r in pl['p']:
        if r[7]:
            continue  # it has its own full entry
        name = names.get(r[0]) or r[1]
        vs = r[6].split(' ') if r[6] else []
        kind = W['k'].get(r[2]) or W['k']['o']
        h = '<p>' + html.escape(fmt(W['one'] if len(vs) == 1 else W['intro'], name, kind, len(vs))) + (' ' + fmt(W['first'], link(vs[0])) if vs else '') + '</p>'
        ids = ident.get(r[0]) or []
        if ids:
            x0 = ids[0]
            h += '<h3>%s</h3><p>%s <small>(%s)</small></p>' % (html.escape(W['where']), html.escape(where(x0)), html.escape(W['c%d' % x0[-1]]))
            if len(ids) > 1:
                h += '<p>%s %s</p>' % (html.escape(W['also']), '; '.join('%s <small>(%s)</small>' % (html.escape(where(x)), html.escape(W['c%d' % x[-1]])) for x in ids[1:]))
        if vs:
            h += '<h3>%s</h3>' % html.escape(W['verses'])
            for v in vs[:4]:
                p = v.split('.')
                h += '<blockquote><span class="kd-v" data-v="%s.%s.%s.%s.%s"></span> — %s</blockquote>' % (p[0], p[1], p[2], p[2], p[1], link(v))
            if len(vs) > 4:
                h += '<p>%s: %s%s</p>' % (html.escape(W['more']), ', '.join(link(v) for v in vs[4:40]), ' …' if len(vs) > 40 else '')
        key = name + '|' + r[2]
        t = name + ((' (%s)' % (ref(vs[0]) if vs else r[0])) if key in seen else '')
        seen.add(key)
        out.append({'id': 'p-' + r[0], 't': t, 'g': 'place', 'k': [name], 'h': h, 'map': r[0],
                    'x': fmt(W['one'] if len(vs) == 1 else W['intro'], name, kind, len(vs)),
                    'c': [['openbible', '', 'https://www.openbible.info/geo/ancient/%s/%s' % (r[0], r[10])]]})
    return out


def people_entries(l, base):
    """the people of the Bible (Theographic Bible Metadata, with Orthodox corrections), as the website makes them"""
    d = read_file('dictionary/people.json')
    if not d or not d.get('p'):
        return []
    W = HW.get(l) or HW['en']
    en = ((STORE.kv('info') or {}).get('books') or {}).get('en') or {}
    title = {e['id']: e['t'] for e in base}
    cnt = {}
    for r in d['p']:
        cnt[r[2] or r[1]] = cnt.get(r[2] or r[1], 0) + 1
    for r in d['p']:
        t = r[2] or r[1]
        if cnt[t] > 1 and r[5]:
            p = r[5].split(' ')[0].split('.'); t += ref_fix(' (%s %s:%s)' % (book_name(p[0], l), p[1], p[2]), lg=l)
        title[r[0]] = t
    def ref(v):
        p = v.split('.'); return ref_fix('%s %s:%s' % (book_name(p[0], l), p[1], p[2]), lg=l)
    def link(v):
        p = v.split('.'); return '<a href="#/p/kjva/%s/%s/%s">%s</a>' % (en.get(p[0], p[0]), p[1], p[2], html.escape(ref(v)))
    def who(ids):
        return ', '.join('<a href="#kd:%s">%s</a>' % (i, html.escape(title[i])) for i in ids if i in title)
    def make(r, x):
        vs = r[5].split(' ') if r[5] else []
        n, g = r[6], r[3] or 'n'
        h = '<p>' + html.escape(x) + (' ' + fmt(W['first'], link(vs[0])) if vs else '') + (' ' + html.escape(fmt(W['also'], r[4])) if r[4] else '') + '</p>'
        fam = [(W['father'], r[7]), (W['mother'], r[8]), (W['wife'] if g == 'm' else W['husband'] if g == 'f' else W['spouse'], r[9]), (W['children'], r[10]), (W['siblings'], r[11])]
        fam = [(a, b) for a, b in fam if who(b)]
        if fam:
            h += '<h3>%s</h3><ul>%s</ul>' % (html.escape(W['fam']), ''.join('<li><b>%s:</b> %s</li>' % (html.escape(a), who(b)) for a, b in fam))
        if vs:
            h += '<h3>%s</h3>' % html.escape(W['verses'])
            for v in vs[:4]:
                p = v.split('.')
                h += '<blockquote><span class="kd-v" data-v="%s.%s.%s.%s.%s"></span> — %s</blockquote>' % (p[0], p[1], p[2], p[2], p[1], link(v))
            if len(vs) > 4:
                h += '<p>%s: %s%s</p>' % (html.escape(W['more']), ', '.join(link(v) for v in vs[4:40]), ' …' if n > 40 else '')
        return h
    out = []
    for r in d['p']:
        n, g = r[6], r[3] or 'n'
        x = fmt(W[g + '1'] if n == 1 else W[g], r[1], n)
        out.append({'id': r[0], 't': title[r[0]], 'g': 'name', 'k': [r[1]] + (r[4].split(',') if r[4] else []) + list(r[12] if len(r) > 12 else []), 'x': x, 'make': (lambda r=r, x=x: make(r, x)),
                    'c': [['step', '', 'https://github.com/STEPBible/STEPBible-Data']] if r[0].startswith('k-') else [['theographic', '', 'https://github.com/robertrouse/theographic-bible-metadata']]})
    return out


# 4.38: the meaning of every name, first in the entry (dictionary/names.json; names-<l>.json in that language)
NMW = {
    'en': ('Meaning of the name', 'uncertain', 'The meaning of this name is not known for certain.', {'he': 'Hebrew', 'ar': 'Aramaic', 'gr': 'Greek', 'la': 'Latin', 'pe': 'Persian', 'eg': 'Egyptian', 'ak': 'Akkadian'}, {'s': "Strong's · STEPBible", 'h': "Hitchcock's Bible Names (1869)"}),
    'ar': ('معنى الاسم', 'غير مؤكد', 'معنى هذا الاسم غير معروف على وجه اليقين.', {'he': 'العبرية', 'ar': 'الآرامية', 'gr': 'اليونانية', 'la': 'اللاتينية', 'pe': 'الفارسية', 'eg': 'المصرية', 'ak': 'الأكادية'}, {'s': 'قاموس سترونغ · STEPBible', 'h': 'قاموس هيتشكوك لأسماء الكتاب المقدس (1869)'}),
    'el': ('Σημασία του ονόματος', 'αβέβαιο', 'Η σημασία αυτού του ονόματος δεν είναι γνωστή με βεβαιότητα.', {'he': 'Εβραϊκά', 'ar': 'Αραμαϊκά', 'gr': 'Ελληνικά', 'la': 'Λατινικά', 'pe': 'Περσικά', 'eg': 'Αιγυπτιακά', 'ak': 'Ακκαδικά'}, {'s': 'Λεξικό Strong · STEPBible', 'h': 'Λεξικό βιβλικών ονομάτων Hitchcock (1869)'}),
    'ru': ('Значение имени', 'не установлено', 'Значение этого имени точно не известно.', {'he': 'еврейский', 'ar': 'арамейский', 'gr': 'греческий', 'la': 'латынь', 'pe': 'персидский', 'eg': 'египетский', 'ak': 'аккадский'}, {'s': 'Словарь Стронга · STEPBible', 'h': 'Словарь библейских имён Хичкока (1869)'}),
    'zh': ('名字的含义', '不确定', '这个名字的含义无法确定。', {'he': '希伯来文', 'ar': '亚兰文', 'gr': '希腊文', 'la': '拉丁文', 'pe': '波斯文', 'eg': '埃及文', 'ak': '阿卡德文'}, {'s': '斯特朗词典 · STEPBible', 'h': '希区柯克圣经人名词典（1869）'}),
    'fr': ('Sens du nom', 'incertain', 'Le sens de ce nom n’est pas connu avec certitude.', {'he': 'hébreu', 'ar': 'araméen', 'gr': 'grec', 'la': 'latin', 'pe': 'perse', 'eg': 'égyptien', 'ak': 'akkadien'}, {'s': 'Dictionnaire de Strong · STEPBible', 'h': 'Dictionnaire des noms bibliques de Hitchcock (1869)'}),
    'hi': ('नाम का अर्थ', 'अनिश्चित', 'इस नाम का अर्थ निश्चित रूप से ज्ञात नहीं है।', {'he': 'इब्रानी', 'ar': 'अरामी', 'gr': 'यूनानी', 'la': 'लातीनी', 'pe': 'फ़ारसी', 'eg': 'मिस्री', 'ak': 'अक्कादी'}, {'s': 'स्ट्रॉन्ग शब्दकोश · STEPBible', 'h': 'हिचकॉक बाइबल नाम शब्दकोश (1869)'}),
    'es': ('Significado del nombre', 'incierto', 'El significado de este nombre no se conoce con certeza.', {'he': 'hebreo', 'ar': 'arameo', 'gr': 'griego', 'la': 'latín', 'pe': 'persa', 'eg': 'egipcio', 'ak': 'acadio'}, {'s': 'Diccionario de Strong · STEPBible', 'h': 'Diccionario de nombres bíblicos de Hitchcock (1869)'}),
    'tl': ('Kahulugan ng pangalan', 'hindi tiyak', 'Hindi tiyak na alam ang kahulugan ng pangalang ito.', {'he': 'Hebreo', 'ar': 'Arameo', 'gr': 'Griyego', 'la': 'Latin', 'pe': 'Persiano', 'eg': 'Ehipsiyo', 'ak': 'Akkadiano'}, {'s': 'Diksiyunaryo ni Strong · STEPBible', 'h': 'Diksiyunaryo ng mga Pangalan sa Biblia ni Hitchcock (1869)'}),
    'de': ('Bedeutung des Namens', 'unsicher', 'Die Bedeutung dieses Namens ist nicht sicher bekannt.', {'he': 'Hebräisch', 'ar': 'Aramäisch', 'gr': 'Griechisch', 'la': 'Latein', 'pe': 'Persisch', 'eg': 'Ägyptisch', 'ak': 'Akkadisch'}, {'s': 'Strongs Wörterbuch · STEPBible', 'h': 'Hitchcocks Wörterbuch der biblischen Namen (1869)'}),
    'pt': ('Significado do nome', 'incerto', 'O significado deste nome não é conhecido com certeza.', {'he': 'hebraico', 'ar': 'aramaico', 'gr': 'grego', 'la': 'latim', 'pe': 'persa', 'eg': 'egípcio', 'ak': 'acádio'}, {'s': 'Dicionário de Strong · STEPBible', 'h': 'Nomes bíblicos de Hitchcock (1869)'}),
    'nl': ('Betekenis van de naam', 'onzeker', 'De betekenis van deze naam is niet met zekerheid bekend.', {'he': 'Hebreeuws', 'ar': 'Aramees', 'gr': 'Grieks', 'la': 'Latijn', 'pe': 'Perzisch', 'eg': 'Egyptisch', 'ak': 'Akkadisch'}, {'s': 'Woordenboek van Strong · STEPBible', 'h': 'Bijbelse namen van Hitchcock (1869)'}),
    'pl': ('Znaczenie imienia', 'niepewne', 'Znaczenie tego imienia nie jest znane na pewno.', {'he': 'hebrajski', 'ar': 'aramejski', 'gr': 'grecki', 'la': 'łacina', 'pe': 'perski', 'eg': 'egipski', 'ak': 'akadyjski'}, {'s': 'Słownik Stronga · STEPBible', 'h': 'Imiona biblijne Hitchcocka (1869)'}),
    'id': ('Arti nama', 'tidak pasti', 'Arti nama ini tidak diketahui dengan pasti.', {'he': 'Ibrani', 'ar': 'Aram', 'gr': 'Yunani', 'la': 'Latin', 'pe': 'Persia', 'eg': 'Mesir', 'ak': 'Akkadia'}, {'s': 'Kamus Strong · STEPBible', 'h': 'Nama-Nama Alkitab Hitchcock (1869)'}),
    'sv': ('Namnets betydelse', 'osäkert', 'Namnets betydelse är inte känd med säkerhet.', {'he': 'Hebreiska', 'ar': 'Arameiska', 'gr': 'Grekiska', 'la': 'Latin', 'pe': 'Persiska', 'eg': 'Egyptiska', 'ak': 'Akkadiska'}, {'s': 'Strongs lexikon · STEPBible', 'h': 'Hitchcocks bibliska namn (1869)'}),
    'bn': ('নামের অর্থ', 'অনিশ্চিত', 'এই নামের অর্থ নিশ্চিতভাবে জানা যায় না।', {'he': 'হিব্রু', 'ar': 'আরামীয়', 'gr': 'গ্রীক', 'la': 'লাতিন', 'pe': 'ফারসি', 'eg': 'মিশরীয়', 'ak': 'আক্কাদীয়'}, {'s': 'স্ট্রং-এর অভিধান · STEPBible', 'h': 'হিচককের বাইবেলের নাম (1869)'}),
    'ur': ('نام کا مطلب', 'یقینی نہیں', 'اِس نام کا مطلب یقین سے معلوم نہیں۔', {'he': 'عبرانی', 'ar': 'اَرامی', 'gr': 'یونانی', 'la': 'لاطینی', 'pe': 'فارسی', 'eg': 'مصری', 'ak': 'اکادی'}, {'s': 'اسٹرانگ کی لغت · STEPBible', 'h': 'ہچکاک کے بائبلی نام (1869)'}),
    'fa': ('معنای نام', 'نامعلوم', 'معنای این نام به‌یقین دانسته نیست.', {'he': 'عبری', 'ar': 'ارامی', 'gr': 'یونانی', 'la': 'لاتین', 'pe': 'فارسی', 'eg': 'مصری', 'ak': 'اکدی'}, {'s': 'فرهنگ استرانگ · STEPBible', 'h': 'نام‌های کتاب مقدسی هیچکاک (1869)'}),
    'sw': ('Maana ya jina', 'si hakika', 'Maana ya jina hili haijulikani kwa hakika.', {'he': 'Kiebrania', 'ar': 'Kiaramu', 'gr': 'Kiyunani', 'la': 'Kilatini', 'pe': 'Kiajemi', 'eg': 'Kimisri', 'ak': 'Kiakadi'}, {'s': 'Kamusi ya Strong · STEPBible', 'h': 'Majina ya Biblia ya Hitchcock (1869)'}),
    'ro': ('Înțelesul numelui', 'nesigur', 'Înțelesul acestui nume nu este cunoscut cu siguranță.', {'he': 'Ebraică', 'ar': 'Aramaică', 'gr': 'Greacă', 'la': 'Latină', 'pe': 'Persană', 'eg': 'Egipteană', 'ak': 'Acadiană'}, {'s': 'Dicționarul lui Strong · STEPBible', 'h': 'Numele biblice ale lui Hitchcock (1869)'}),
    'uk': ('Значення імені', 'непевно', 'Значення цього імені напевно не відоме.', {'he': 'Єврейська', 'ar': 'Арамейська', 'gr': 'Грецька', 'la': 'Латинська', 'pe': 'Перська', 'eg': 'Єгипетська', 'ak': 'Аккадська'}, {'s': 'Словник Стронґа · STEPBible', 'h': 'Біблійні імена Гічкока (1869)'}),
    'ml': ('പേരിന്റെ അർത്ഥം', 'അനിശ്ചിതം', 'ഈ പേരിന്റെ അർത്ഥം ഉറപ്പായി അറിയില്ല.', {'he': 'എബ്രായ', 'ar': 'അരാമ്യ', 'gr': 'ഗ്രീക്ക്', 'la': 'ലത്തീൻ', 'pe': 'പേർഷ്യൻ', 'eg': 'ഈജിപ്ഷ്യൻ', 'ak': 'അക്കാദ്യൻ'}, {'s': 'സ്ട്രോങ് നിഘണ്ടു · STEPBible', 'h': 'ഹിച്ച്കോക്കിന്റെ ബൈബിൾനാമങ്ങൾ (1869)'}),
    'sr': ('Значење имена', 'несигурно', 'Значење овог имена није сигурно познато.', {'he': 'јеврејски', 'ar': 'арамејски', 'gr': 'грчки', 'la': 'латински', 'pe': 'персијски', 'eg': 'египатски', 'ak': 'акадски'}, {'s': 'Стронгов речник · STEPBible', 'h': 'Хичкокова библијска имена (1869)'}),
    'tr': ('Adın anlamı', 'kesin değil', 'Bu adın anlamı kesin olarak bilinmiyor.', {'he': 'İbranice', 'ar': 'Aramice', 'gr': 'Yunanca', 'la': 'Latince', 'pe': 'Farsça', 'eg': 'Mısırca', 'ak': 'Akadca'}, {'s': 'Strong Sözlüğü · STEPBible', 'h': 'Hitchcock\'un Kutsal Kitap Adları (1869)'}),
}
QUOTE = {'sr': ('„', '“'), 'uk': ('«', '»'), 'ro': ('„', '”'), 'fa': ('«', '»'), 'ur': ('”', '“'), 'sv': ('”', '”'), 'de': ('„', '“'), 'pl': ('„', '”'), 'fr': ('« ', ' »'), 'ru': ('«', '»'), 'el': ('«', '»'), 'es': ('«', '»'), 'ar': ('«', '»')}
_names = {}


def name_html(eid, l=None):
    l = l or lang()
    if l not in _names:
        d = read_file('dictionary/names.json') or {}
        tr = read_file('dictionary/names-%s.json' % l) if l != 'en' else None
        S = tr if isinstance(tr, list) and len(tr) == len(d.get('s') or []) else (d.get('s') or [])
        _names[l] = (d.get('e') or {}, d.get('m') or [], S)
    E, M, S = _names[l]
    if eid not in E:
        return ''
    r = M[E[eid]]
    W = NMW.get(l, NMW['en'])
    m = S[r[0]] if r[0] >= 0 and r[0] < len(S) else ''
    q = QUOTE.get(l, ('“', '”'))
    h = '<blockquote><small><b>%s</b></small><br>' % html.escape(W[0].upper() if l not in ('ar', 'zh', 'hi') else W[0])
    if m:
        h += html.escape(m if (':' in m or '：' in m) else q[0] + m + q[1]) + ('' if r[5] else ' <small><i>(%s)</i></small>' % html.escape(W[1]))
    else:
        h += html.escape(W[2])
    if r[2]:
        h += '<br><small>%s%s%s</small>' % (html.escape(W[3][r[1]] + ': ') if r[1] in W[3] else '', html.escape(r[2]), (' (%s)' % html.escape(r[3])) if r[3] else '')
    if m and r[4] in W[4]:
        h += '<br><small><i>%s</i></small>' % html.escape(W[4][r[4]])
    return h + '</blockquote>'


def entries(l=None):
    l = l or lang()
    if l in _cache:
        return _cache[l]
    d = read_file('dictionary/%s.json' % l) or read_file('dictionary/en.json') or {}
    E = list(d.get('entries') or [])
    have = {e['id'] for e in E}
    E += [e for e in place_entries(l) if e['id'] not in have]
    E += [e for e in people_entries(l, E) if e['id'] not in have]
    for e in E:
        e['_s'] = fold(e['t'] + ' ' + ' '.join(e.get('k') or []))
    # 4.70: in a language with its own script, the names in that script come first
    own = sum(e['t'][:1] > '\u0250' for e in (d.get('entries') or [])[:60]) > 30
    E.sort(key=lambda e: (own and e['t'][:1] < '\u0250', e['t'].casefold()))
    _cache[l] = E
    return E


def forget():
    _cache.clear()
    _names.clear()


class DictPage(Gtk.Box):
    def __init__(self, win):
        super().__init__(orientation=Gtk.Orientation.VERTICAL)
        self.win = win
        self.kind = ''
        self.cur = None
        self.split = Adw.NavigationSplitView(sidebar_width_unit=Adw.LengthUnit.PX); self.split.set_vexpand(True); self.append(self.split)
        # the list
        lt = Adw.ToolbarView(); lh = Adw.HeaderBar(); lt.add_top_bar(lh); win.sidebar_button(lh)
        lh.set_title_widget(Adw.WindowTitle(title=_('Bible Dictionary')))
        top = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=6, margin_start=8, margin_end=8, margin_top=6, margin_bottom=6)
        self.q = Gtk.SearchEntry(placeholder_text=_('Find a word, a name or a place')); self.q.connect('search-changed', lambda *_: self.later())
        top.append(self.q)
        self.kinds = Gtk.DropDown.new_from_strings([_(k[1]) for k in KINDS]); self.kinds.connect('notify::selected', lambda *_: self.fill())
        top.append(self.kinds)
        lt.add_top_bar(top)
        self.list = Gtk.ListBox(selection_mode=Gtk.SelectionMode.SINGLE); self.list.add_css_class('navigation-sidebar')
        self.list.connect('row-activated', lambda _l, row: self.open(row.entry))
        sc = Gtk.ScrolledWindow(vexpand=True, hscrollbar_policy=Gtk.PolicyType.NEVER); sc.set_child(self.list); lt.set_content(sc)
        self.count = Gtk.Label(css_classes=['dim-label', 'caption'], margin_bottom=4); lt.add_bottom_bar(self.count)
        from .ui import resizable
        self.split.set_sidebar(Adw.NavigationPage(title=_('Bible Dictionary'), child=resizable(self.split, lt, 'dict_side', lo=220, hi=700)))
        # the article
        at = Adw.ToolbarView(); self.ah = Adw.HeaderBar(); at.add_top_bar(self.ah)
        self.map_btn = Gtk.Button(icon_name='kjt-map-symbolic', tooltip_text=_('Show on the Bible Maps')); self.map_btn.add_css_class('flat'); self.map_btn.connect('clicked', lambda *_: self.win.show_on_map(self.cur.get('map')))
        self.ah.pack_end(self.map_btn)
        self.view = make_view(self.on_link)
        c = Adw.Clamp(maximum_size=780); c.set_child(self.view)
        asc = Gtk.ScrolledWindow(vexpand=True, hscrollbar_policy=Gtk.PolicyType.NEVER); asc.set_child(c); __import__("kjt.ui", fromlist=["steady"]).steady(asc); at.set_content(asc)
        self.article = Adw.NavigationPage(title='', child=at)
        self.split.set_content(self.article)
        if not SET.get('w_dict_side'):
            self.split.set_min_sidebar_width(260); self.split.set_max_sidebar_width(360)

    def set_compact(self, c):
        self.split.set_collapsed(c)

    def refresh(self):
        forget(); self.fill()
        if not self.cur:
            E = entries()
            if E:
                self.open(E[0], select=False)
            else:
                html_into(self.view, '<p>' + _('The Bible Dictionary is not on this computer yet. Choose Downloads in the sidebar.') + '</p>')

    def later(self):
        """wait for a pause in the typing"""
        if getattr(self, 'timer', 0):
            GLib.source_remove(self.timer)
        self.timer = GLib.timeout_add(140, lambda: (setattr(self, 'timer', 0), self.fill(), False)[2])

    def fill(self):
        q = fold(self.q.get_text().strip())
        k = KINDS[self.kinds.get_selected()][0]
        while self.list.get_first_child():
            self.list.remove(self.list.get_first_child())
        found = [e for e in entries() if (not k or e['g'] == k) and (not q or q in e['_s'])]
        if q:
            found.sort(key=lambda e: (not fold(e['t']).startswith(q), e['t'].casefold()))
        for e in found[:400]:
            row = Gtk.ListBoxRow(); row.entry = e
            b = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=1, margin_top=4, margin_bottom=4)
            b.append(Gtk.Label(label=e['t'], xalign=0, ellipsize=Pango.EllipsizeMode.END))
            if e.get('x'):
                b.append(Gtk.Label(label=strip_tags(e['x']), xalign=0, ellipsize=Pango.EllipsizeMode.END, css_classes=['dim-label', 'caption']))
            row.set_child(b); self.list.append(row)
        self.count.set_label(_('Found: %s') % len(found) + (' ' + _('(the first 400 shown)') if len(found) > 400 else ''))

    def open(self, e, select=True):
        self.cur = e
        self.article.set_title(e['t'])
        src = ''.join('<li><a href="%s">%s</a></li>' % (html.escape(c[2]), html.escape(c[0].title())) for c in (e.get('c') or []) if len(c) > 2 and c[2])
        if 'h' not in e and e.get('make'):
            e['h'] = e['make']()
        spots = html_into(self.view, '<h1>%s</h1>%s%s%s' % (html.escape(e['t']), name_html(e['id']), e.get('h', ''), ('<h3>%s</h3><ul>%s</ul>' % (_('Sources'), src)) if src else ''), self.on_link)
        self.fill_verses(spots)
        self.map_btn.set_visible(bool(e.get('map')) or (e['g'] == 'place' and bool(self.place_for(e))))
        if e.get('map') is None and e['g'] == 'place':
            e['map'] = self.place_for(e)
        self.split.set_show_content(True)

    def place_for(self, e):
        pl = read_file('maps/places.json') or {}
        for r in pl.get('p', []):
            if r[7] == e['id']:
                return r[0]
        return None

    def fill_verses(self, spots):
        buf = self.view.get_buffer()
        tr = SET.get('tr') or DEFAULT_BIBLES.get(lang(), 'eng-kjv')   # 4.68: nobody chose a Bible yet: the one of the language
        for mark, dv in spots:
            p = dv.split('.')
            try:
                b, c, v1, v2 = p[0], int(p[1]), int(p[2]), int(p[3])
            except Exception:
                continue
            t = tr if tr and STORE.find_book(tr, b) else next((x for x in STORE.bibles() if STORE.find_book(x, b)), None)
            from .commentary import vmap
            rows = STORE.passage(t, b, *vmap(t, b, c, v1), *vmap(t, b, c, v2)) if t else []   # 4.68: in this Bible's own numbers
            txt = ' '.join(strip_tags(r[2]).strip() for r in rows) or '📖 %d:%d' % (c, v1)
            buf.insert_with_tags_by_name(buf.get_iter_at_mark(mark), '“%s”' % txt if rows else txt, 'quote')

    def open_id(self, i):
        e = next((x for x in entries() if x['id'] == i), None)
        if e:
            self.open(e)
        return bool(e)

    def on_link(self, href):
        self.win.open_link(href)
