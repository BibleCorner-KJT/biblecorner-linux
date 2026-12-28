/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* Bible Corner – KJT, SimpleX bot: the Bibles, the references and the days of the Church year.
   Everything is read from the apps' offline pack (the branch "pack" of biblecorner-linux): nothing is asked of
   the website, and nothing about anyone is sent anywhere. */
'use strict';
const fs = require('fs'), path = require('path'), zlib = require('zlib');

const LANGS = ['en', 'ar', 'el', 'ru', 'es', 'fr', 'hi', 'tl', 'zh', 'de', 'pt', 'nl', 'pl', 'id', 'sv', 'bn', 'ur', 'fa', 'sw', 'ro', 'uk', 'ml', 'sr', 'tr'];
const ALT = { JOH: 'JHN', MAR: 'MRK', JAM: 'JAS', '1JO': '1JN', '2JO': '2JN', '3JO': '3JN', EZE: 'EZK', JOE: 'JOL', PHI: 'PHP', NAH: 'NAM', SON: 'SNG' };
const canon = c => ALT[c] || c;

/* English short names people type, besides the full names */
const EN_SHORT = {
  GEN: 'gen|ge|gn', EXO: 'ex|exo|exod', LEV: 'lev|lv', NUM: 'num|nm|nb', DEU: 'deut|dt|deu', JOS: 'josh|jos', JDG: 'judg|jdg|jg', RUT: 'ruth|rth|ru',
  '1SA': '1sam|1sa|1 sam|i samuel', '2SA': '2sam|2sa|2 sam|ii samuel', '1KI': '1kgs|1ki|1 kings|1kings|i kings', '2KI': '2kgs|2ki|2 kings|2kings|ii kings',
  '1CH': '1chr|1ch|1 chron', '2CH': '2chr|2ch|2 chron', EZR: 'ezra|ezr', NEH: 'neh|ne', EST: 'esth|est', JOB: 'job|jb', PSA: 'ps|psa|psalm|pss|psalms', PRO: 'prov|pr|prv',
  ECC: 'eccl|ecc|qoh', SNG: 'song|sos|song of songs|canticles', ISA: 'isa|is', JER: 'jer|je', LAM: 'lam|la', EZK: 'ezek|eze|ezk', DAN: 'dan|dn', HOS: 'hos|ho', JOL: 'joel|jl',
  AMO: 'amos|am', OBA: 'obad|ob', JON: 'jonah|jnh', MIC: 'mic|mi', NAM: 'nah|na', HAB: 'hab', ZEP: 'zeph|zep', HAG: 'hag|hg', ZEC: 'zech|zec', MAL: 'mal|ml',
  MAT: 'matt|mt|mat', MRK: 'mark|mk|mrk|mar', LUK: 'luke|lk|luk', JHN: 'john|jn|jhn|joh', ACT: 'acts|ac', ROM: 'rom|ro|rm', '1CO': '1cor|1co|1 cor|i corinthians', '2CO': '2cor|2co|2 cor|ii corinthians',
  GAL: 'gal|ga', EPH: 'eph|ephes', PHP: 'phil|php', COL: 'col', '1TH': '1thess|1th|1 thess', '2TH': '2thess|2th|2 thess', '1TI': '1tim|1ti|1 tim', '2TI': '2tim|2ti|2 tim',
  TIT: 'titus|tit', PHM: 'philem|phm|phlm', HEB: 'heb', JAS: 'jas|jm|jam|james', '1PE': '1pet|1pe|1 pet', '2PE': '2pet|2pe|2 pet', '1JN': '1jn|1jo|1 jn|1 john|i john',
  '2JN': '2jn|2jo|2 jn|2 john', '3JN': '3jn|3jo|3 jn|3 john', JUD: 'jude|jud', REV: 'rev|re|rv|apocalypse|revelation',
  TOB: 'tob|tobit', JDT: 'jdt|judith', WIS: 'wis|wisdom', SIR: 'sir|sirach|ecclesiasticus', BAR: 'bar|baruch', '1MA': '1macc|1ma|1 maccabees', '2MA': '2macc|2ma|2 maccabees'
};

/* the short names used in Russian and Greek */
const SHORT = {
  ru: { GEN: 'быт', EXO: 'исх', PSA: 'пс|псалом', ISA: 'ис', MAT: 'мф|матфей', MRK: 'мк|марк', LUK: 'лк|лука', JHN: 'ин|иоанн', ACT: 'деян', ROM: 'рим', '1CO': '1кор', '2CO': '2кор', GAL: 'гал', EPH: 'еф', PHP: 'флп', COL: 'кол', HEB: 'евр', REV: 'откр', JAS: 'иак' },
  tl: { PSA: 'awit|aw', SNG: 'awit ng mga awit' },
  es: { PSA: 'sal|salmo|salmos' }, fr: { PSA: 'psaume|psaumes' },
  pt: { GEN: 'gênesis|genesis|gn', EXO: 'êxodo|exodo|ex', LEV: 'levítico|levitico|lv', NUM: 'números|numeros|nm', DEU: 'deuteronômio|deuteronomio|dt', JOS: 'josué|josue|js', JDG: 'juízes|juizes|jz', RUT: 'rute|rt',
    '1SA': '1 sm|1sm', '2SA': '2 sm|2sm', '1KI': '1 reis|1 rs|1rs', '2KI': '2 reis|2 rs|2rs', '1CH': '1 crônicas|1 cronicas|1 cr|1cr', '2CH': '2 crônicas|2 cronicas|2 cr|2cr', EZR: 'esdras|ed', NEH: 'neemias|ne', EST: 'ester|et',
    JOB: 'jó|jb', PSA: 'salmo|salmos|sl', PRO: 'provérbios|proverbios|pv', ECC: 'eclesiastes|ec', SNG: 'cânticos|canticos|cantares|ct', ISA: 'isaías|isaias|is', JER: 'jeremias|jr', LAM: 'lamentações|lamentacoes|lm', EZK: 'ezequiel|ez',
    DAN: 'daniel|dn', HOS: 'oseias|os', JOL: 'joel|jl', AMO: 'amós|amos|am', OBA: 'obadias|ob', JON: 'jonas|jn', MIC: 'miqueias|mq', NAM: 'naum|na', HAB: 'habacuque|hc', ZEP: 'sofonias|sf', HAG: 'ageu|ag', ZEC: 'zacarias|zc', MAL: 'malaquias|ml',
    MAT: 'mateus|mt', MRK: 'marcos|mc', LUK: 'lucas|lc', JHN: 'joão|joao|jo', ACT: 'atos|at', ROM: 'romanos|rm', '1CO': '1 coríntios|1 corintios|1 co|1co', '2CO': '2 coríntios|2 corintios|2 co|2co', GAL: 'gálatas|galatas|gl', EPH: 'efésios|efesios|ef',
    PHP: 'filipenses|fp', COL: 'colossenses|cl', '1TH': '1 tessalonicenses|1 ts|1ts', '2TH': '2 tessalonicenses|2 ts|2ts', '1TI': '1 timóteo|1 timoteo|1 tm|1tm', '2TI': '2 timóteo|2 timoteo|2 tm|2tm', TIT: 'tito|tt', PHM: 'filemom|fm',
    HEB: 'hebreus|hb', JAS: 'tiago|tg', '1PE': '1 pedro|1 pe|1pe', '2PE': '2 pedro|2 pe|2pe', '1JN': '1 joão|1 joao|1 jo|1jo', '2JN': '2 joão|2 joao|2 jo|2jo', '3JN': '3 joão|3 joao|3 jo|3jo', JUD: 'judas|jd', REV: 'apocalipse|ap',
    TOB: 'tobias|tb', JDT: 'judite|jt', WIS: 'sabedoria|sb', SIR: 'sirácida|eclesiástico|eclo', BAR: 'baruque|br', '1MA': '1 macabeus|1 mc', '2MA': '2 macabeus|2 mc' },
  de: { GEN: 'genesis|gen|1mo|1 mose|1. mose', EXO: 'exodus|ex|2mo|2 mose|2. mose', LEV: 'levitikus|lev|3mo|3 mose|3. mose', NUM: 'numeri|num|4mo|4 mose|4. mose', DEU: 'deuteronomium|dtn|5mo|5 mose|5. mose',
    JOS: 'josua|jos', JDG: 'richter|ri', RUT: 'rut|ruth', '1SA': '1 samuel|1 sam', '2SA': '2 samuel|2 sam', '1KI': '1 könige|1 koenige|1 kön|1 koen|1 kön', '2KI': '2 könige|2 koenige|2 kön|2 koen',
    '1CH': '1 chronik|1 chr', '2CH': '2 chronik|2 chr', EZR: 'esra|esr', NEH: 'nehemia|neh', TOB: 'tobit|tobias|tob', JDT: 'judit|judith|jdt', EST: 'ester|esther|est',
    '1MA': '1 makkabäer|1 makkabaeer|1 makk', '2MA': '2 makkabäer|2 makkabaeer|2 makk', '3MA': '3 makkabäer|3 makkabaeer|3 makk', '4MA': '4 makkabäer|4 makkabaeer|4 makk',
    JOB: 'hiob|ijob|hi', PSA: 'psalmen|psalm|ps', PRO: 'sprüche|sprueche|spr', ECC: 'prediger|kohelet|pred|koh', SNG: 'hoheslied|hohelied|hld|hl', WIS: 'weisheit|weish', SIR: 'jesus sirach|sirach|sir',
    ISA: 'jesaja|jes', JER: 'jeremia|jer', LAM: 'klagelieder|klgl', BAR: 'baruch|bar', EZK: 'hesekiel|ezechiel|hes|ez', DAN: 'daniel|dan', HOS: 'hosea|hos', JOL: 'joel', AMO: 'amos|am',
    OBA: 'obadja|obd', JON: 'jona|jon', MIC: 'micha|mi', NAM: 'nahum|nah', HAB: 'habakuk|hab', ZEP: 'zefanja|zephanja|zef', HAG: 'haggai|hag', ZEC: 'sacharja|sach', MAL: 'maleachi|mal',
    MAT: 'matthäus|matthaeus|mt|mat', MRK: 'markus|mk', LUK: 'lukas|lk', JHN: 'johannes|joh', ACT: 'apostelgeschichte|apg', ROM: 'römer|roemer|röm|roem',
    '1CO': '1 korinther|1 kor', '2CO': '2 korinther|2 kor', GAL: 'galater|gal', EPH: 'epheser|eph', PHP: 'philipper|phil', COL: 'kolosser|kol',
    '1TH': '1 thessalonicher|1 thess', '2TH': '2 thessalonicher|2 thess', '1TI': '1 timotheus|1 tim', '2TI': '2 timotheus|2 tim', TIT: 'titus|tit', PHM: 'philemon|phlm',
    HEB: 'hebräer|hebraeer|hebr', JAS: 'jakobus|jak', '1PE': '1 petrus|1 petr', '2PE': '2 petrus|2 petr', '1JN': '1 johannes|1 joh', '2JN': '2 johannes|2 joh', '3JN': '3 johannes|3 joh',
    JUD: 'judas|jud', REV: 'offenbarung|offb|apokalypse' },
  el: { GEN: 'γεν', PSA: 'ψαλ|ψαλμος', MAT: 'μτ|ματθαιος', MRK: 'μκ|μαρκος', LUK: 'λκ|λουκας', JHN: 'ιω|ιωαννης', ACT: 'πραξ', ROM: 'ρωμ', '1CO': '1κορ', '2CO': '2κορ', HEB: 'εβρ', REV: 'αποκ' }
};

class Pack {
  constructor(dir) {
    this.dir = dir;
    this.info = this.json('info.json') || {};
    this.defaults = Object.assign({ en: 'eng-kjv', ar: 'arb-vd', el: 'grcorth', ru: 'russyn', zh: 'cmn-cu89s', fr: 'fraLSG', de: 'deu1912', pt: 'porbrbsl', nl: 'nldsv', pl: 'polgdanska', id: 'indayt', sv: 'swe1917', bn: 'benirv', ur: 'urdgvu', fa: 'pesOPV', sw: 'swhonen', ro: 'ronbtf', uk: 'ukroh1988', ml: 'malirv', sr: 'srpdke', tr: 'eng-kjv', hi: 'hin2017', es: 'spaRV1909', tl: 'tglulb' }, this.info.defaults || {});
    this.books = {};      /* lang -> {CODE: name} (the site's book names in each language) */
    this.cache = {};      /* "tr/CODE" -> {c: {v: text}} */
    this.days = {};       /* lang -> {date: day} */
    this.index = new Map(); /* normalised name -> [code, lang] */
    for (const l of LANGS) {
      let b = (this.info.books || {})[l];
      if (Array.isArray(b)) { const o = {}; b.forEach(x => { if (x && x.code) o[canon(x.code)] = x.name; }); b = o; }
      const own = {};
      const bk = this.json(`bibles/${this.defaults[l]}/books.json`) || [];
      bk.forEach(x => { own[canon(x.code)] = x.name; });
      this.books[l] = Object.assign({}, own, b || {});
      for (const [c, n] of Object.entries(this.books[l])) this.add(n, c, l);
      for (const [c, n] of Object.entries(own)) this.add(n, c, l);
    }
    for (const [c, s] of Object.entries(EN_SHORT)) { this.add(c, c, 'en'); s.split('|').forEach(n => this.add(n, c, 'en')); }
    for (const [l, m] of Object.entries(SHORT)) for (const [c, s] of Object.entries(m)) s.split('|').forEach(n => this.add(n, c, l));
    this.keys = [...this.index.keys()];
  }
  file(rel) { return path.join(this.dir, rel); }
  json(rel) {
    try {
      const f = this.file(rel); if (!fs.existsSync(f)) return null;
      const buf = fs.readFileSync(f); return JSON.parse((rel.endsWith('.gz') ? zlib.gunzipSync(buf) : buf).toString('utf8'));
    } catch (e) { return null; }
  }
  add(name, code, lang) {
    const k = norm(name); if (k.length < 2) return;
    if (!this.index.has(k)) this.index.set(k, [code, lang]);
    /* "От Иоанна" → "Иоанна", "Κατά Ιωάννην" → "Ιωάννην", "Προς Ρωμαίους" → "Ρωμαίους" */
    const bare = k.replace(/^(\d?)(от|кщ|κατα|προς|ευαγγελιο|посланиек|посланиеапостолаК|dasevangeliumnach|evangeliumnach|derbriefdespaulusandie|briefdespaulusandie|derbriefandie|briefandie|derbriefdes|briefdes|derbriefan|briefan|dieoffenbarungdes|buchder|buchdes|dasbuch|buch)/, '$1');
    if (bare !== k && bare.length >= 3 && !this.index.has(bare)) this.index.set(bare, [code, lang]);
  }
  /* the book of a name, exactly or by a beginning that only one book has */
  book(name) {
    const k = norm(name); if (!k) return null;
    if (this.index.has(k)) return this.index.get(k);
    if (k.length < 3) return null;
    const hits = new Map();
    for (const key of this.keys) if (key.startsWith(k)) { const v = this.index.get(key); hits.set(v[0], v); }
    if (hits.size === 1) return [...hits.values()][0];
    /* a name in another case (Ιωάννης / Ιωάννην, Иоанн / Иоанна): the same stem */
    if (!hits.size && k.length >= 5) for (let cut = 1; cut <= 2 && !hits.size; cut++) {
      const st = k.slice(0, -cut);
      for (const key of this.keys) if (key.startsWith(st) && key.length <= k.length + 2) { const v = this.index.get(key); hits.set(v[0], v); }
    }
    return hits.size === 1 ? [...hits.values()][0] : null;
  }
  chapter(tr, code, c) {
    const key = tr + '/' + code;
    if (!this.cache[key]) {
      let rows = this.json(`bibles/${tr}/${code}.json.gz`);
      if (!rows) { const old = Object.keys(ALT).find(k => ALT[k] === code); if (old) rows = this.json(`bibles/${tr}/${old}.json.gz`); }
      const m = {}; (rows || []).forEach(r => { (m[r[0]] = m[r[0]] || {})[r[1]] = clean(r[2]); });
      this.cache[key] = m;
      const ks = Object.keys(this.cache); if (ks.length > 60) delete this.cache[ks[0]];
    }
    return this.cache[key][c] || null;
  }
  /* the verses of a passage: [[c, v, text]…], at most `max` */
  passage(tr, code, c1, v1, c2, v2, max = 40) {
    const out = [];
    for (let c = c1; c <= c2 && out.length < max; c++) {
      const ch = this.chapter(tr, code, c); if (!ch) break;
      const vs = Object.keys(ch).map(Number).sort((a, b) => a - b);
      for (const v of vs) {
        if (c === c1 && v1 && v < v1) continue;
        if (c === c2 && v2 && v > v2) break;
        out.push([c, v, ch[v]]); if (out.length >= max) break;
      }
    }
    return out;
  }
  day(lang, iso) {
    if (!this.days[lang]) {
      const d = this.json(`today/${lang}.json.gz`) || this.json('today/en.json.gz') || {};
      this.days[lang] = {}; (d.days || []).forEach(x => { this.days[lang][x.date] = x; });
    }
    return this.days[lang][iso] || null;
  }
  name(lang, code) { return (this.books[lang] || {})[code] || this.books.en[code] || code; }
}

function norm(s) {
  return String(s || '').toLowerCase().trim().replace(/^([αβγ])[\u0374\u02b9\u0384\u00b4'΄]\s*/, (m, r) => ' αβγ'.indexOf(r) + ' ').normalize('NFKD').replace(/[̀-ͯ]/g, '')
    .replace(/[.\s ·]+/g, ' ').replace(/^(i{1,3})\s+(?=\D)/, (m, r) => r.length + ' ').replace(/\s+/g, '').trim();
}
function clean(t) { return String(t || '').replace(/<[^>]+>/g, '').replace(/\[([^\]]*)\]/g, '$1').replace(/\s+/g, ' ').trim(); }

/* "John 3:16", "Jn 3:16-18", "Psalm 23", "1 Cor 13", "Иоанн 3:16", "يوحنا 3:16", "约翰福音3:16", "Jean 3,16", "Mt 5:3-12; 6:1" (first part) */
function parseRef(pack, text) {
  let s = String(text || '').trim().replace(/[：]/g, ':').replace(/[–—]/g, '-').replace(/\s+/g, ' ');
  s = s.replace(/^\/(v|verse|bible)\s+/i, '');
  if (s.length > 60) return null;
  const m = s.match(/^(.+?)\s*(\d{1,3})(?:\s*[:.,]\s*(\d{1,3})(?:\s*-\s*(\d{1,3})(?:\s*[:.]\s*(\d{1,3}))?)?|\s*-\s*(\d{1,3}))?\s*$/u);
  if (!m) return null;
  const b = pack.book(m[1]); if (!b) return null;
  const c1 = +m[2]; let v1 = m[3] ? +m[3] : 0, c2 = c1, v2 = 0;
  if (m[3] && m[4] && m[5]) { c2 = +m[4]; v2 = +m[5]; }
  else if (m[3] && m[4]) v2 = +m[4];
  else if (m[3]) v2 = v1;
  else if (m[6]) c2 = +m[6];
  if (c2 < c1 || (c2 === c1 && v2 && v2 < v1)) return null;
  return { code: b[0], lang: b[1], c1, v1, c2: Math.min(c2, c1 + 2), v2 };
}

module.exports = { Pack, parseRef, LANGS, norm };
