/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
'use strict';
// node test.js [pack folder] – checks the references and the replies against the offline pack, without SimpleX
process.env.PACK_DIR = process.argv[2] || process.env.PACK_DIR || require('path').join(__dirname, '..', 'src', 'kjt', 'pack');
const { Pack, parseRef } = require('./bible');
const { passageMsg, dayMsg } = require('./bot');
const pack = new Pack(process.env.PACK_DIR);
let bad = 0;
const want = {
  'John 3:16': ['JHN', 3, 16, 3, 16], 'Jn 3:16-18': ['JHN', 3, 16, 3, 18], 'Psalm 23': ['PSA', 23, 0, 23, 0],
  '1 Cor 13:4-8': ['1CO', 13, 4, 13, 8], 'Mt 5:3-12': ['MAT', 5, 3, 5, 12], 'Gen 1:31-2:3': ['GEN', 1, 31, 2, 3],
  'Иоанн 3:16': ['JHN', 3, 16, 3, 16], 'يوحنا 3:16': ['JHN', 3, 16, 3, 16], 'Ιωάννης 3:16': ['JHN', 3, 16, 3, 16],
  'Juan 3:16': ['JHN', 3, 16, 3, 16], 'Jean 3：16': ['JHN', 3, 16, 3, 16], 'hello there': null, 'Romans 8': ['ROM', 8, 0, 8, 0]
};
for (const [t, w] of Object.entries(want)) {
  const r = parseRef(pack, t), got = r && [r.code, r.c1, r.v1 || 0, r.c2, r.v2 || 0];
  const ok = JSON.stringify(got) === JSON.stringify(w);
  if (!ok) bad++;
  console.log((ok ? 'ok  ' : 'BAD ') + t + ' → ' + JSON.stringify(got) + (r ? ' ' + r.lang : ''));
}
console.log('\n' + passageMsg('en', parseRef(pack, 'John 3:16-17')));
console.log('\n' + passageMsg('ru', parseRef(pack, 'Иоанн 3:16')));
console.log('\n' + passageMsg('en', parseRef(pack, 'Psalm 119')).slice(-260));
const d = Object.keys(pack).length && '2026-12-15';
for (const l of ['en', 'el', 'zh']) console.log('\n' + dayMsg(l, d));
console.log(bad ? '\n' + bad + ' failed' : '\nAll good');
process.exit(bad ? 1 : 0);
