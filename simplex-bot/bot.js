/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* Bible Corner – KJT on SimpleX (version 1.0)
   A SimpleX contact anyone can talk to:
     - send a Bible reference (John 3:16, Psalm 23, 1 Cor 13:4-8, Иоанн 3:16, يوحنا 3:16, 约翰福音3:16…) and get the passage
     - /today: the day in the Church (feast, saints, fast, readings) and the verse of the day
     - /morning: the same every morning (send again to stop)
     - /lang fr: the language and Bible of the replies
   In a group it answers only commands (/v John 3:16, /today), never plain messages.
   It reads the Bibles and the calendar from the apps' offline pack (see README.md). It keeps only, for each
   contact: the language chosen and whether the morning message is on (data/state.json). No message is stored. */
'use strict';
const fs = require('fs'), path = require('path');

const { Pack, parseRef, LANGS } = require('./bible');
const words = require('./words');

const HERE = __dirname;
const PACK_DIR = process.env.PACK_DIR || path.join(HERE, 'pack');
const DATA_DIR = process.env.DATA_DIR || path.join(HERE, 'data');
const MORNING = Math.min(23, Math.max(0, parseInt(process.env.MORNING_HOUR || '7', 10)));
const NAME = process.env.BOT_NAME || 'Bible Corner – KJT';
const SITE = 'https://biblecorner.com';
if (require.main === module) fs.mkdirSync(DATA_DIR, { recursive: true });

let pack = new Pack(PACK_DIR);
const MAIN = require.main === module;
if (MAIN && (!pack.info || !Object.keys(pack.books.en || {}).length)) { console.error('The offline pack was not found in ' + PACK_DIR + ' (see README.md).'); process.exit(1); }

/* ---------- what the bot keeps: the language and the morning message of each contact ---------- */
const STATE = path.join(DATA_DIR, 'state.json');
let state = { contacts: {} };
try { state = JSON.parse(fs.readFileSync(STATE, 'utf8')); } catch (e) {}
function save() { try { fs.writeFileSync(STATE + '.tmp', JSON.stringify(state)); fs.renameSync(STATE + '.tmp', STATE); } catch (e) { console.error('save', e.message); } }
function who(ci) {
  const i = ci.chatInfo;
  if (i.type === 'direct') return 'c' + i.contact.contactId;
  if (i.type === 'group') return 'g' + i.groupInfo.groupId;
  return '';
}
function prefs(key) { return state.contacts[key] || (state.contacts[key] = { lang: '', morning: false, last: '' }); }

/* ---------- the replies ---------- */
const BIB = { 'eng-kjv': 'KJV', 'arb-vd': 'Van Dyck', grcorth: 'Ελληνική Ορθόδοξη', russyn: 'Синодальный', 'cmn-cu89s': '和合本', fraLSG: 'Louis Segond', deu1912: 'Luther 1912', porbrbsl: 'Bíblia Portuguesa Mundial', nldsv: 'Statenvertaling', polgdanska: 'Biblia Gdańska', indayt: 'Alkitab Yang Terbuka', swe1917: 'Bibeln 1917', benirv: 'বাংলা বাইবেল (IRV)', urdgvu: 'اردو جیو ورژن', pesOPV: 'ترجمهٔ قدیم', swhonen: 'Biblia Takatifu (Neno)', ronbtf: 'Biblia Traducerea Fidela', ukroh1988: 'Біблія, переклад Івана Огієнка', malirv: 'മലയാളം ബൈബിൾ (IRV)', srpdke: 'Библија Даничић – Караџић', hin2017: 'हिन्दी', spaRV1909: 'Reina-Valera 1909', tglulb: 'Tagalog' };
function iso(d = new Date()) { const z = new Date(d.getTime() - d.getTimezoneOffset() * 60000); return z.toISOString().slice(0, 10); }
function reader(lang, tr, code, c, v) {
  return SITE + '/read/' + (lang && lang !== 'en' ? '?lang=' + lang : '') + '#/p/' + (tr === 'eng-kjv' ? 'kjva' : tr) + '/' + code + '/' + c + (v ? '/' + v : '');
}
function refText(lang, code, c1, v1, c2, v2) {
  const n = pack.name(lang, code), sp = lang === 'zh' ? '' : ' ';
  let r = n + sp + c1;
  if (v1) r += ':' + v1 + (c2 !== c1 ? '-' + c2 + ':' + v2 : (v2 && v2 !== v1 ? '-' + v2 : ''));
  else if (c2 !== c1) r += '-' + c2;
  return r;
}
function passageMsg(lang, ref) {
  const w = words(lang), tr = pack.defaults[lang] || 'eng-kjv';
  const vs = pack.passage(tr, ref.code, ref.c1, ref.v1, ref.c2, ref.v2, 40);
  if (!vs.length) return w.nobook;
  let body = '', cut = false, lastC = vs[0][0];
  for (const [c, v, t] of vs) {
    const line = (c !== lastC ? '\n*' + c + '*\n' : '') + '*' + v + '* ' + t + '\n';
    if (body.length + line.length > 3500) { cut = true; break; }
    body += line; lastC = c;
  }
  const head = '📖 *' + refText(lang, ref.code, ref.c1, ref.v1, ref.c2, ref.v2) + '* · ' + (BIB[tr] || tr);
  return head + '\n\n' + body.trim() + (cut || vs.length >= 40 ? '\n\n' + w.cut : '') + '\n\n' + w.more + ': ' + reader(lang, tr, ref.code, ref.c1, ref.v1);
}
function dayMsg(lang, date = iso()) {
  const w = words(lang), d = pack.day(lang, date) || pack.day('en', date), tr = pack.defaults[lang] || 'eng-kjv';
  if (!d) return w.noday;
  let when = date;
  try { when = new Intl.DateTimeFormat(lang === 'zh' ? 'zh-CN' : lang === 'tl' ? 'fil' : lang, { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).format(new Date(date + 'T12:00:00Z')); } catch (e) {}
  const L = ['☦ *' + when + '*'];
  if (d.title) L.push(d.title);
  if (d.feast) L.push('✝ ' + d.feast);
  if (d.saints) L.push(d.saints);
  if (d.fast) L.push('🌿 ' + d.fast);
  const main = (d.readings || []).filter(r => r.main); const list = main.length ? main : (d.readings || []).slice(0, 4);
  if (list.length) {
    L.push('', '*' + w.readings + '*');
    for (const r of list) {
      const refs = (r.refs || []).map(x => refText(lang, x[0], x[1], x[2], x[3], x[4])).join('; ');
      L.push((r.src ? r.src + ': ' : '') + refs + (r.desc ? ' (' + r.desc + ')' : ''));
    }
  }
  const v = d.votd;
  if (v && v.book) {
    const vs = pack.passage(tr, v.book, v.c, v.v1, v.c, v.v2 || v.v1, 6);
    const text = vs.length ? vs.map(x => x[2]).join(' ') : (lang === 'en' ? v.text : '');
    if (text) L.push('', '📖 *' + w.votd + '* · ' + refText(lang, v.book, v.c, v.v1, v.c, v.v2 || v.v1), '_“' + text + '”_');
  }
  L.push('', SITE + '/read/' + (lang !== 'en' ? '?lang=' + lang : ''));
  return L.join('\n');
}

/* ---------- the bot ---------- */
async function send(chat, ci, text) { try { await chat.apiSendTextReply(ci, text); } catch (e) { console.error('reply', e.message); } }
function langOf(key, guess) { const p = prefs(key); return p.lang || guess || 'en'; }

if (MAIN) (async () => {
  const { bot } = require('simplex-chat');
  const welcome = words('en').help;
  const [chat, user, address] = await bot.run({
    profile: { displayName: NAME, fullName: '', shortDescr: 'Bible passages, the day in the Church, the verse of the day' },
    dbOpts: { type: 'sqlite', filePrefix: path.join(DATA_DIR, 'bible_corner_bot') },
    options: {
      addressSettings: { autoAccept: true, welcomeMessage: welcome, businessAddress: false },
      commands: [
        { type: 'command', keyword: 'today', label: 'Today in the Church' },
        { type: 'command', keyword: 'morning', label: 'Morning message on / off' },
        { type: 'command', keyword: 'lang', label: 'Language and Bible' },
        { type: 'command', keyword: 'help', label: 'How to use' }
      ],
      useBotProfile: true, logContacts: true, logNetwork: false
    },
    onMessage: async (ci, content) => {
      if (ci.chatInfo.type !== 'direct') return;   /* in groups: commands only */
      const text = (content && content.text || '').trim(); if (!text) return;
      const key = who(ci), ref = parseRef(pack, text);
      if (ref) {
        const p = prefs(key); if (!p.lang && /^(ar|el|ru|hi|zh)$/.test(ref.lang)) { p.lang = ref.lang; save(); }   /* someone who writes Иоанн 3:16 reads Russian */
        return send(chat, ci, passageMsg(langOf(key), ref));
      }
      return send(chat, ci, words(langOf(key)).notref);
    },
    onCommands: {
      help: async (ci, cmd, c) => send(c, ci, words(langOf(who(ci))).help),
      start: async (ci, cmd, c) => send(c, ci, words(langOf(who(ci))).help),
      today: async (ci, cmd, c) => send(c, ci, dayMsg(langOf(who(ci)))),
      v: async (ci, cmd, c) => { const ref = parseRef(pack, cmd.params); return send(c, ci, ref ? passageMsg(langOf(who(ci), /^(ar|el|ru|hi|zh)$/.test(ref.lang) ? ref.lang : ''), ref) : words(langOf(who(ci))).notref); },
      verse: async (ci, cmd, c) => { const ref = parseRef(pack, cmd.params); return send(c, ci, ref ? passageMsg(langOf(who(ci), /^(ar|el|ru|hi|zh)$/.test(ref.lang) ? ref.lang : ''), ref) : words(langOf(who(ci))).notref); },
      lang: async (ci, cmd, c) => {
        const key = who(ci), want = String(cmd.params || '').trim().toLowerCase().slice(0, 2);
        if (LANGS.includes(want)) { prefs(key).lang = want; save(); return send(c, ci, words(want).lang); }
        return send(c, ci, LANGS.map(l => '/lang ' + l + ' – ' + words(l).name).join('\n'));
      },
      morning: async (ci, cmd, c) => {
        if (ci.chatInfo.type !== 'direct') return;
        const key = who(ci), p = prefs(key); p.morning = !p.morning; p.last = p.morning ? iso() : p.last; save();
        return send(c, ci, p.morning ? words(langOf(key)).morningOn : words(langOf(key)).morningOff);
      },
      '': async (ci, cmd, c) => { if (ci.chatInfo.type === 'direct') send(c, ci, words(langOf(who(ci))).notref); }
    },
    events: {
      contactDeletedByContact: ({ contact }) => { delete state.contacts['c' + contact.contactId]; save(); }
    }
  });

  /* the bot's address, for the website and for sharing */
  const links = JSON.stringify(address || {}).match(/(https:\/\/[^"\s]+#[^"\s]+|simplex:[^"\s]+)/g) || [];
  if (links.length) { fs.writeFileSync(path.join(DATA_DIR, 'address.txt'), links[links.length - 1] + '\n'); console.log('The bot\'s address: ' + links[links.length - 1]); }
  console.log(NAME + ' is ready (' + (user && user.profile && user.profile.displayName) + '). Morning message at ' + MORNING + ':00.');

  /* every minute: the morning message, once a day, to those who asked for it; the pack read again each week */
  let packDay = iso();
  setInterval(async () => {
    const now = new Date(), today = iso(now);
    if (today !== packDay && now.getDay() === 1) { packDay = today; try { const p = new Pack(PACK_DIR); if (Object.keys(p.books.en || {}).length) pack = p; } catch (e) {} }
    if (now.getHours() < MORNING) return;
    for (const [key, p] of Object.entries(state.contacts)) {
      if (!p.morning || p.last === today || key[0] !== 'c') continue;
      p.last = today; save();
      try { await chat.apiSendTextMessage(['direct', +key.slice(1)], dayMsg(p.lang || 'en', today)); }
      catch (e) { console.error('morning', key, e.message); }
    }
  }, 60 * 1000);
})().catch(e => { console.error(e && (e.message || e)); process.exit(1); });

module.exports = { passageMsg, dayMsg, iso };
