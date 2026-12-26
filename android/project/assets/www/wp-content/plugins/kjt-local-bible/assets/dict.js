/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Local Bible 4.17.0 - the Bible Dictionary (dictionary.php); 4.18.0: also open on its own page ([kjt_bible_dictionary])
   - The "Bible Dictionary" card opens full screen (panels.js): search, four kinds of entries,
     a card for each, and the entry itself, in the page's language.
   - While reading: a slim line under the chapter title names the entries found in that chapter;
     a tap shows a short card, "Read the full entry" opens it.
   - Scripture quoted in an entry, in another language, comes from that language's Bible. */
(function () {
  'use strict';
  var C = window.KJTB_DICT; if (!C) return;
  var root = document.querySelector('.kjtb'); if (!root) return;
  var box = root.querySelector('[data-kjtb-dict]'), panel = document.getElementById('kjtb-dict');
  function lang() { var l = C.lang || window.KJTB_UI_LANG || 'en'; return C.langs.indexOf(l) >= 0 ? l : 'en'; }
  function T(k, a) { var s = C.words[k] || k; s = (window.KJTB_T ? window.KJTB_T(s) : s) || s; if (a) s = s.replace('{0}', a); return s; }
  function el(tag, cls, txt) { var n = document.createElement(tag); if (cls) n.className = cls; if (txt != null) n.textContent = txt; return n; }
  function norm(s) { return String(s || '').toLowerCase().normalize('NFD').replace(/[̀-ًͯ-ْ]/g, ''); }
  /* 4.18.0: the dictionary open on its own page of the main website ([kjt_bible_dictionary]) */
  function pageGo(id) {
    if (!C.page) return;
    try { var u = new URL(location.href); if (id) u.searchParams.set('kjtb_dict', id); else u.searchParams.delete('kjtb_dict'); history.replaceState(history.state, '', u.pathname + u.search + u.hash); } catch (e) {}
    if (box) { var r = box.getBoundingClientRect(); if (r.top < 0 || r.top > innerHeight * 0.6) box.scrollIntoView({ block: 'start' }); }
  }
  var ICON = { place: '🏛️', name: '👤', apostle: '🕊️', father: '📖', people: '🏕️', faith: '✝️', measure: '📏' };

  /* ---------- the data (a small index first; every entry when the dictionary is opened) ---------- */
  var idx = {}, full = {};
  function get(url) { return fetch(url, { credentials: 'same-origin' }).then(function (r) { if (!r.ok) throw 0; return r.json(); }); }
  function index(l) { return idx[l] || (idx[l] = get(C.base + l + '-index.json?ver=' + C.ver).then(function (j) { return j.entries || []; }).catch(function () { delete idx[l]; return []; })); }
  function entries(l) { return full[l] || (full[l] = Promise.all([get(C.base + l + '.json?ver=' + C.ver).then(function (j) { return j.entries || []; }), places(l), names(l)]).then(function (a) { return people(l, a[0]).then(function (h) { var all = a[0].concat(a[1], h), N = a[2]; if (N) all.forEach(function (e) { var i = N.e[e.id]; if (i != null) e.nm = N.m[i]; }); return all; }); }).catch(function () { delete full[l]; return []; })); }

  /* ---------- 4.150.0: the meaning of every name ----------
     data/dictionary/names.json: for each person and place, the meaning of the name, the language and the word it
     comes from (STEPBible's lexicons and Strong's first, Hitchcock's Bible Names Dictionary for the rest, our own
     lines for the Church Fathers and the names that matter most); names-<l>.json: the meanings in that language.
     Shown first in the entry, above who the person is. */
  var NMW = {
    en: { t: 'Meaning of the name', u: 'uncertain', none: 'The meaning of this name is not known for certain.', he: 'Hebrew', ar: 'Aramaic', gr: 'Greek', la: 'Latin', pe: 'Persian', eg: 'Egyptian', ak: 'Akkadian', s: "Strong's · STEPBible", h: "Hitchcock's Bible Names (1869)" },
    ar: { t: 'معنى الاسم', u: 'غير مؤكد', none: 'معنى هذا الاسم غير معروف على وجه اليقين.', he: 'العبرية', ar: 'الآرامية', gr: 'اليونانية', la: 'اللاتينية', pe: 'الفارسية', eg: 'المصرية', ak: 'الأكادية', s: 'قاموس سترونغ · STEPBible', h: 'قاموس هيتشكوك لأسماء الكتاب المقدس (1869)' },
    el: { t: 'Σημασία του ονόματος', u: 'αβέβαιο', none: 'Η σημασία αυτού του ονόματος δεν είναι γνωστή με βεβαιότητα.', he: 'Εβραϊκά', ar: 'Αραμαϊκά', gr: 'Ελληνικά', la: 'Λατινικά', pe: 'Περσικά', eg: 'Αιγυπτιακά', ak: 'Ακκαδικά', s: 'Λεξικό Strong · STEPBible', h: 'Λεξικό βιβλικών ονομάτων Hitchcock (1869)' },
    ru: { t: 'Значение имени', u: 'не установлено', none: 'Значение этого имени точно не известно.', he: 'еврейский', ar: 'арамейский', gr: 'греческий', la: 'латынь', pe: 'персидский', eg: 'египетский', ak: 'аккадский', s: 'Словарь Стронга · STEPBible', h: 'Словарь библейских имён Хичкока (1869)' },
    zh: { t: '名字的含义', u: '不确定', none: '这个名字的含义无法确定。', he: '希伯来文', ar: '亚兰文', gr: '希腊文', la: '拉丁文', pe: '波斯文', eg: '埃及文', ak: '阿卡德文', s: '斯特朗词典 · STEPBible', h: '希区柯克圣经人名词典（1869）' },
    fr: { t: 'Sens du nom', u: 'incertain', none: 'Le sens de ce nom n’est pas connu avec certitude.', he: 'hébreu', ar: 'araméen', gr: 'grec', la: 'latin', pe: 'perse', eg: 'égyptien', ak: 'akkadien', s: 'Dictionnaire de Strong · STEPBible', h: 'Dictionnaire des noms bibliques de Hitchcock (1869)' },
    hi: { t: 'नाम का अर्थ', u: 'अनिश्चित', none: 'इस नाम का अर्थ निश्चित रूप से ज्ञात नहीं है।', he: 'इब्रानी', ar: 'अरामी', gr: 'यूनानी', la: 'लातीनी', pe: 'फ़ारसी', eg: 'मिस्री', ak: 'अक्कादी', s: 'स्ट्रॉन्ग शब्दकोश · STEPBible', h: 'हिचकॉक बाइबल नाम शब्दकोश (1869)' },
    es: { t: 'Significado del nombre', u: 'incierto', none: 'El significado de este nombre no se conoce con certeza.', he: 'hebreo', ar: 'arameo', gr: 'griego', la: 'latín', pe: 'persa', eg: 'egipcio', ak: 'acadio', s: 'Diccionario de Strong · STEPBible', h: 'Diccionario de nombres bíblicos de Hitchcock (1869)' },
    tl: { t: 'Kahulugan ng pangalan', u: 'hindi tiyak', none: 'Hindi tiyak na alam ang kahulugan ng pangalang ito.', he: 'Hebreo', ar: 'Arameo', gr: 'Griyego', la: 'Latin', pe: 'Persiano', eg: 'Ehipsiyo', ak: 'Akkadiano', s: 'Diksiyunaryo ni Strong · STEPBible', h: 'Diksiyunaryo ng mga Pangalan sa Biblia ni Hitchcock (1869)' },
    de: { t: 'Bedeutung des Namens', u: 'unsicher', none: 'Die Bedeutung dieses Namens ist nicht sicher bekannt.', he: 'Hebräisch', ar: 'Aramäisch', gr: 'Griechisch', la: 'Latein', pe: 'Persisch', eg: 'Ägyptisch', ak: 'Akkadisch', s: 'Strongs Wörterbuch · STEPBible', h: 'Hitchcocks Wörterbuch der biblischen Namen (1869)' }, pt: { t: 'Significado do nome', u: 'incerto', none: 'O significado deste nome não é conhecido com certeza.', he: 'Hebraico', ar: 'Aramaico', gr: 'Grego', la: 'Latim', pe: 'persa', eg: 'egípcio', ak: 'acádio', s: 'Dicionário de Strong · STEPBible', h: 'Nomes bíblicos de Hitchcock (1869)' }, nl: { t: 'Betekenis van de naam', u: 'onzeker', none: 'De betekenis van deze naam is niet met zekerheid bekend.', he: 'Hebreeuws', ar: 'Aramees', gr: 'Grieks', la: 'Latijn', pe: 'Perzisch', eg: 'Egyptisch', ak: 'Akkadisch', s: 'Woordenboek van Strong · STEPBible', h: 'Bijbelse namen van Hitchcock (1869)' }, pl: { t: 'Znaczenie imienia', u: 'niepewne', none: 'Znaczenie tego imienia nie jest znane na pewno.', he: 'hebrajski', ar: 'aramejski', gr: 'grecki', la: 'łacina', pe: 'perski', eg: 'egipski', ak: 'akadyjski', s: 'Słownik Stronga · STEPBible', h: 'Imiona biblijne Hitchcocka (1869)' }
  };
  var NMP = {};
  function names(l) {
    if (NMP[l]) return NMP[l];
    return (NMP[l] = Promise.all([get(C.base + 'names.json?ver=' + C.ver), l === 'en' ? Promise.resolve(null) : get(C.base + 'names-' + l + '.json?ver=' + C.ver).catch(function () { return null; })]).then(function (a) {
      var d = a[0], tr = a[1];
      if (!d || !d.m) return null;
      if (tr && tr.length === d.s.length) d.s = tr;   /* English stays where a translation is missing */
      d.m = d.m.map(function (r) { return [r[0] >= 0 ? d.s[r[0]] : ''].concat(r.slice(1)); });
      return d;
    }).catch(function () { delete NMP[l]; return null; }));
  }
  function nameBox(e) {
    var r = e.nm; if (!r) return null;
    var W = NMW[lang()] || NMW.en, box = el('div', 'kd-name');
    box.appendChild(el('p', 'kd-name__lbl', W.t));
    if (r[0]) {
      var Q = { de: ['„', '“'], pt: ['“', '”'], nl: ['“', '”'], pl: ['„', '”'], fr: ['« ', ' »'], ru: ['«', '»'], el: ['«', '»'], es: ['«', '»'], ar: ['«', '»'] }[lang()] || ['“', '”'];
      var q = el('p', 'kd-name__m', /[:：]/.test(r[0]) ? r[0] : Q[0] + r[0] + Q[1]);
      if (!r[5]) q.appendChild(el('small', 'kd-name__u', ' (' + W.u + ')'));
      box.appendChild(q);
    } else box.appendChild(el('p', 'kd-name__m kd-name__m--none', W.none));
    if (r[2]) {
      var o = el('p', 'kd-name__o');
      if (W[r[1]]) o.appendChild(document.createTextNode(W[r[1]] + ': '));
      String(r[2]).split(' · ').forEach(function (part, i) { if (i) o.appendChild(document.createTextNode(' · ')); o.appendChild(el('bdi', 'kd-name__w', part)); });
      if (r[3]) o.appendChild(document.createTextNode(' (' + r[3] + ')'));
      box.appendChild(o);
    }
    if (r[0] && W[r[4]] && r[4] !== 'k') box.appendChild(el('p', 'kd-name__s', W[r[4]]));
    return box;
  }

  /* ---------- 4.70.0: the people of the Bible ----------
     From Theographic Bible Metadata (CC BY-SA 4.0): each person's family and the verses that name them, made here
     when the dictionary is opened. People with a full entry of their own keep it. Orthodox corrections were made
     when the data was prepared (data/dictionary/people.json): no one is named as kin of the Holy Family there. */
  var HW = {
    en: { m: '{0} is a man of the Bible, named in {1} verses.', f: '{0} is a woman of the Bible, named in {1} verses.', n: '{0} is a person of the Bible, named in {1} verses.', m1: '{0} is a man of the Bible, named in one verse.', f1: '{0} is a woman of the Bible, named in one verse.', n1: '{0} is a person of the Bible, named in one verse.', first: 'First named in {0}.', also: 'Also called {0}.', fam: 'Family', father: 'Father', mother: 'Mother', husband: 'Husband', wife: 'Wife', spouse: 'Married to', children: 'Children', siblings: 'Brothers and sisters', verses: 'In the Bible', more: 'Also in', src: 'People and family: Theographic Bible Metadata' },
    fr: { m: '{0} est un homme de la Bible, nommé dans {1} versets.', f: '{0} est une femme de la Bible, nommée dans {1} versets.', n: '{0} est un personnage de la Bible, nommé dans {1} versets.', m1: '{0} est un homme de la Bible, nommé dans un seul verset.', f1: '{0} est une femme de la Bible, nommée dans un seul verset.', n1: '{0} est un personnage de la Bible, nommé dans un seul verset.', first: 'Première mention : {0}.', also: 'Aussi appelé {0}.', fam: 'Famille', father: 'Père', mother: 'Mère', husband: 'Mari', wife: 'Épouse', spouse: 'Conjoint', children: 'Enfants', siblings: 'Frères et sœurs', verses: 'Dans la Bible', more: 'Aussi en', src: 'Personnes et familles : Theographic Bible Metadata' },
    de: { m: '{0} ist ein Mann der Bibel, genannt in {1} Versen.', f: '{0} ist eine Frau der Bibel, genannt in {1} Versen.', n: '{0} ist eine Person der Bibel, genannt in {1} Versen.', m1: '{0} ist ein Mann der Bibel, genannt in einem Vers.', f1: '{0} ist eine Frau der Bibel, genannt in einem Vers.', n1: '{0} ist eine Person der Bibel, genannt in einem Vers.', first: 'Zuerst genannt in {0}.', also: 'Auch {0} genannt.', fam: 'Familie', father: 'Vater', mother: 'Mutter', husband: 'Ehemann', wife: 'Ehefrau', spouse: 'Verheiratet mit', children: 'Kinder', siblings: 'Geschwister', verses: 'In der Bibel', more: 'Auch in', src: 'Personen und Familien: Theographic Bible Metadata' }, pt: { m: '{0} é um homem da Bíblia, citado em {1} versículos.', f: '{0} é uma mulher da Bíblia, citada em {1} versículos.', n: '{0} é um personagem da Bíblia, citado em {1} versículos.', m1: '{0} é um homem da Bíblia, citado em um só versículo.', f1: '{0} é uma mulher da Bíblia, citada em um só versículo.', n1: '{0} é um personagem da Bíblia, citado em um só versículo.', first: 'Primeira menção: {0}.', also: 'Também chamado {0}.', fam: 'Família', father: 'Padre', mother: 'Mãe', husband: 'Marido', wife: 'Esposa', spouse: 'Cônjuge', children: 'Crianças', siblings: 'Irmãos e irmãs', verses: 'Na Bíblia', more: 'Também em', src: 'Pessoas e famílias: Theographic Bible Metadata' }, nl: { m: '{0} is een man uit de Bijbel, genoemd in {1} verzen.', f: '{0} is een vrouw uit de Bijbel, genoemd in {1} verzen.', n: '{0} is een persoon uit de Bijbel, genoemd in {1} verzen.', m1: '{0} is een man uit de Bijbel, genoemd in één vers.', f1: '{0} is een vrouw uit de Bijbel, genoemd in één vers.', n1: '{0} is een persoon uit de Bijbel, genoemd in één vers.', first: 'Eerste vermelding: {0}.', also: 'Ook {0} genoemd.', fam: 'Familie', father: 'Vader', mother: 'Moeder', husband: 'Man', wife: 'Vrouw', spouse: 'Echtgenoot', children: 'Kinderen', siblings: 'Broers en zussen', verses: 'In de Bijbel', more: 'Ook in', src: 'Personen en families: Theographic Bible Metadata' }, pl: { m: '{0} to mężczyzna z Biblii. Liczba wersetów: {1}.', f: '{0} to kobieta z Biblii. Liczba wersetów: {1}.', n: '{0} to osoba z Biblii. Liczba wersetów: {1}.', m1: '{0} to mężczyzna z Biblii, wspomniany w jednym wersecie.', f1: '{0} to kobieta z Biblii, wspomniana w jednym wersecie.', n1: '{0} to osoba z Biblii, wspomniana w jednym wersecie.', first: 'Pierwsza wzmianka: {0}.', also: 'Inne imię: {0}.', fam: 'Rodzina', father: 'Ojciec', mother: 'Matka', husband: 'Mąż', wife: 'Żona', spouse: 'Małżonek', children: 'Dzieci', siblings: 'Rodzeństwo', verses: 'W Biblii', more: 'Także w', src: 'Osoby i rodziny: Theographic Bible Metadata' },
    es: { m: '{0} es un hombre de la Biblia, nombrado en {1} versículos.', f: '{0} es una mujer de la Biblia, nombrada en {1} versículos.', n: '{0} es un personaje de la Biblia, nombrado en {1} versículos.', m1: '{0} es un hombre de la Biblia, nombrado en un solo versículo.', f1: '{0} es una mujer de la Biblia, nombrada en un solo versículo.', n1: '{0} es un personaje de la Biblia, nombrado en un solo versículo.', first: 'Primera mención: {0}.', also: 'También llamado {0}.', fam: 'Familia', father: 'Padre', mother: 'Madre', husband: 'Esposo', wife: 'Esposa', spouse: 'Cónyuge', children: 'Hijos', siblings: 'Hermanos y hermanas', verses: 'En la Biblia', more: 'También en', src: 'Personas y familias: Theographic Bible Metadata' },
    tl: { m: 'Si {0} ay isang lalaki sa Biblia, na binanggit sa {1} talata.', f: 'Si {0} ay isang babae sa Biblia, na binanggit sa {1} talata.', n: 'Si {0} ay isang tao sa Biblia, na binanggit sa {1} talata.', m1: 'Si {0} ay isang lalaki sa Biblia, na binanggit sa isang talata.', f1: 'Si {0} ay isang babae sa Biblia, na binanggit sa isang talata.', n1: 'Si {0} ay isang tao sa Biblia, na binanggit sa isang talata.', first: 'Unang binanggit sa {0}.', also: 'Tinatawag ding {0}.', fam: 'Pamilya', father: 'Ama', mother: 'Ina', husband: 'Asawang lalaki', wife: 'Asawang babae', spouse: 'Asawa', children: 'Mga anak', siblings: 'Mga kapatid', verses: 'Sa Biblia', more: 'Gayundin sa', src: 'Mga tao at pamilya: Theographic Bible Metadata' },
    ar: { m: '{0} رجل من الكتاب المقدس، ورد ذكره في {1} آية.', f: '{0} امرأة من الكتاب المقدس، ورد ذكرها في {1} آية.', n: '{0} من شخصيات الكتاب المقدس، ورد ذكره في {1} آية.', m1: '{0} رجل من الكتاب المقدس، ورد ذكره في آية واحدة.', f1: '{0} امرأة من الكتاب المقدس، ورد ذكرها في آية واحدة.', n1: '{0} من شخصيات الكتاب المقدس، ورد ذكره في آية واحدة.', first: 'أول ذكر: {0}.', also: 'ويُدعى أيضاً {0}.', fam: 'العائلة', father: 'الأب', mother: 'الأم', husband: 'الزوج', wife: 'الزوجة', spouse: 'القرين', children: 'الأبناء', siblings: 'الإخوة والأخوات', verses: 'في الكتاب المقدس', more: 'وأيضاً في', src: 'الأشخاص والعائلات: Theographic Bible Metadata' },
    el: { m: '{0}: άνδρας της Αγίας Γραφής, που αναφέρεται σε {1} εδάφια.', f: '{0}: γυναίκα της Αγίας Γραφής, που αναφέρεται σε {1} εδάφια.', n: '{0}: πρόσωπο της Αγίας Γραφής, που αναφέρεται σε {1} εδάφια.', m1: '{0}: άνδρας της Αγίας Γραφής, που αναφέρεται σε ένα εδάφιο.', f1: '{0}: γυναίκα της Αγίας Γραφής, που αναφέρεται σε ένα εδάφιο.', n1: '{0}: πρόσωπο της Αγίας Γραφής, που αναφέρεται σε ένα εδάφιο.', first: 'Πρώτη αναφορά: {0}.', also: 'Λέγεται και {0}.', fam: 'Οικογένεια', father: 'Πατέρας', mother: 'Μητέρα', husband: 'Σύζυγος', wife: 'Σύζυγος', spouse: 'Σύζυγος', children: 'Παιδιά', siblings: 'Αδέλφια', verses: 'Στην Αγία Γραφή', more: 'Επίσης σε', src: 'Πρόσωπα και οικογένειες: Theographic Bible Metadata' },
    ru: { m: '{0} — библейский персонаж (мужчина). Упоминаний в Библии: {1}.', f: '{0} — библейский персонаж (женщина). Упоминаний в Библии: {1}.', n: '{0} — библейский персонаж. Упоминаний в Библии: {1}.', m1: '{0} — библейский персонаж (мужчина), упоминается в одном стихе.', f1: '{0} — библейский персонаж (женщина), упоминается в одном стихе.', n1: '{0} — библейский персонаж, упоминается в одном стихе.', first: 'Впервые упоминается: {0}.', also: 'Также называется: {0}.', fam: 'Семья', father: 'Отец', mother: 'Мать', husband: 'Муж', wife: 'Жена', spouse: 'Супруг(а)', children: 'Дети', siblings: 'Братья и сёстры', verses: 'В Библии', more: 'Также', src: 'Люди и семьи: Theographic Bible Metadata' },
    hi: { m: '{0} बाइबल का एक पुरुष है, जिसका नाम {1} पदों में आता है।', f: '{0} बाइबल की एक स्त्री है, जिसका नाम {1} पदों में आता है।', n: '{0} बाइबल का एक व्यक्ति है, जिसका नाम {1} पदों में आता है।', m1: '{0} बाइबल का एक पुरुष है, जिसका नाम केवल एक पद में आता है।', f1: '{0} बाइबल की एक स्त्री है, जिसका नाम केवल एक पद में आता है।', n1: '{0} बाइबल का एक व्यक्ति है, जिसका नाम केवल एक पद में आता है।', first: 'पहला उल्लेख: {0}।', also: 'अन्य नाम: {0}।', fam: 'परिवार', father: 'पिता', mother: 'माता', husband: 'पति', wife: 'पत्नी', spouse: 'जीवनसाथी', children: 'संतान', siblings: 'भाई-बहन', verses: 'बाइबल में', more: 'और भी', src: 'व्यक्ति और परिवार: Theographic Bible Metadata' },
    zh: { m: '{0}是圣经中的人物（男），共有{1}节经文提到。', f: '{0}是圣经中的人物（女），共有{1}节经文提到。', n: '{0}是圣经中的人物，共有{1}节经文提到。', m1: '{0}是圣经中的人物（男），只有一节经文提到。', f1: '{0}是圣经中的人物（女），只有一节经文提到。', n1: '{0}是圣经中的人物，只有一节经文提到。', first: '首次出现于{0}。', also: '又名{0}。', fam: '家人', father: '父亲', mother: '母亲', husband: '丈夫', wife: '妻子', spouse: '配偶', children: '儿女', siblings: '兄弟姐妹', verses: '圣经中', more: '另见', src: '人物与家族：Theographic Bible Metadata' }
  };
  var PP = {};
  function people(l, base) {
    if (!C.people) return Promise.resolve([]);
    if (PP[l]) return PP[l];
    return (PP[l] = fetch(C.people + '?ver=' + C.ver).then(function (r) { return r.ok ? r.json() : null; }).catch(function () { return null; }).then(function (d) {
      if (!d || !d.p) return [];
      var W = HW[l] || HW.en, BK = C.books || {}, out = [], title = {};
      var f = function (s, x, y) { return String(s).replace('{0}', x).replace('{1}', y); };
      var esc = function (s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); };
      (base || []).forEach(function (e) { title[e.id] = e.t; });
      var cnt = {};
      d.p.forEach(function (r) { var t = r[2] || r[1]; cnt[t] = (cnt[t] || 0) + 1; });
      var name = function (r) { var t = r[2] || r[1]; if (cnt[t] > 1 && r[5]) { var p = r[5].split(' ')[0].split('.'); t += ' (' + (BK[p[0]] || p[0]) + ' ' + p[1] + (window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':')) + p[2] + ')'; } return t; };
      d.p.forEach(function (r) { title[r[0]] = name(r); });
      var ref = function (v) { var p = v.split('.'); return (BK[p[0]] || p[0]) + ' ' + p[1] + (window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':')) + p[2]; };
      var link = function (v) { var p = v.split('.'); return '<a href="/bible-corner/#/p/kjva/' + encodeURIComponent((C.en || {})[p[0]] || p[0]) + '/' + p[1] + '/' + p[2] + '">' + esc(ref(v)) + '</a>'; };
      var who = function (ids) { return ids.filter(function (i) { return title[i]; }).map(function (i) { return '<a href="#kd:' + i + '">' + esc(title[i]) + '</a>'; }).join(', '); };
      d.p.forEach(function (r) {
        var vs = r[5] ? r[5].split(' ') : [], n = r[6], g = r[3] || 'n';
        var x = f(n === 1 ? W[g + '1'] : W[g], r[1], n);
        var h = '<p>' + esc(x) + (vs.length ? ' ' + f(W.first, link(vs[0])) : '') + (r[4] ? ' ' + esc(f(W.also, r[4])) : '') + '</p>';
        var fam = [];
        if (r[7].length) fam.push([W.father, r[7]]);
        if (r[8].length) fam.push([W.mother, r[8]]);
        if (r[9].length) fam.push([g === 'm' ? W.wife : g === 'f' ? W.husband : W.spouse, r[9]]);
        if (r[10].length) fam.push([W.children, r[10]]);
        if (r[11].length) fam.push([W.siblings, r[11]]);
        fam = fam.filter(function (a) { return who(a[1]); });
        if (fam.length) h += '<h3>' + esc(W.fam) + '</h3><ul>' + fam.map(function (a) { return '<li><b>' + esc(a[0]) + ':</b> ' + who(a[1]) + '</li>'; }).join('') + '</ul>';
        if (vs.length) {
          h += '<h3>' + esc(W.verses) + '</h3>';
          vs.slice(0, 4).forEach(function (v) { var p = v.split('.'); h += '<blockquote><span class="kd-v" data-v="' + p[0] + '.' + p[1] + '.' + p[2] + '.' + p[2] + '.' + p[1] + '"></span> — ' + link(v) + '</blockquote>'; });
          if (vs.length > 4) h += '<p>' + esc(W.more) + ': ' + vs.slice(4, 40).map(link).join(', ') + (n > 40 ? ' …' : '') + '</p>';
        }
        out.push({ id: r[0], t: title[r[0]], g: 'name', k: [r[1]].concat(r[4] ? r[4].split(',') : [], r[12] || []), s: r[0].indexOf('k-') === 0 ? 'step' : 'theographic', c: r[0].indexOf('k-') === 0 ? [['step', '', 'https://github.com/STEPBible/STEPBible-Data']] : [['theographic', '', 'https://github.com/robertrouse/theographic-bible-metadata']], x: x, h: h, gen: 1 });
      });
      return out;
    }));
  }

  /* ---------- 4.68.0: every place of the Bible Maps is in the dictionary too ----------
     Made here from the maps' own data (data/maps/: places, their names in each language's Bible, where
     they were), only when the dictionary is opened; places that have a full entry keep it. */
  var PW = {
    en: { k: { s: 'town or city', r: 'land or region', m: 'mountain or hill', w: 'river, sea, spring or well', i: 'island', v: 'valley', c: 'camping place of Israel in the wilderness', o: 'place' }, intro: '{0} is a {1} of the Bible, named in {2} verses.', one: '{0} is a {1} of the Bible, named in one verse.', first: 'It is first named in {0}.', where: 'Where it was', c2: 'well established', c1: 'likely', c0: 'uncertain', also: 'Other places proposed:', alias: 'another name for {0}', near: 'near {0}', in: 'in {0}', around: 'within {0} of {1}', along: 'along {0}', on: 'on {0}', region: 'the region of {0}', verses: 'In the Bible', more: 'Also in', alts: 'Scholars propose {0} possible places.' },
    fr: { k: { s: 'ville', r: 'pays ou région', m: 'montagne ou colline', w: 'fleuve, mer, source ou puits', i: 'île', v: 'vallée', c: 'campement d’Israël au désert', o: 'lieu' }, intro: '{0} est un lieu de la Bible ({1}), nommé dans {2} versets.', one: '{0} est un lieu de la Bible ({1}), nommé dans un seul verset.', first: 'Il est nommé pour la première fois en {0}.', where: 'Où il se trouvait', c2: 'bien établi', c1: 'probable', c0: 'incertain', also: 'Autres lieux proposés :', alias: 'autre nom de {0}', near: 'près de {0}', in: 'dans {0}', around: 'à moins de {0} de {1}', along: 'le long de {0}', on: 'sur {0}', region: 'la région de {0}', verses: 'Dans la Bible', more: 'Aussi en', alts: 'Les spécialistes proposent {0} lieux possibles.' },
    de: { k: { s: 'Stadt', r: 'Land oder Gegend', m: 'Berg oder Hügel', w: 'Fluss, Meer, Quelle oder Brunnen', i: 'Insel', v: 'Tal', c: 'Lagerplatz Israels in der Wüste', o: 'Ort' }, intro: '{0} ist ein Ort der Bibel ({1}), genannt in {2} Versen.', one: '{0} ist ein Ort der Bibel ({1}), genannt in einem Vers.', first: 'Zuerst genannt in {0}.', where: 'Wo er lag', c2: 'gut gesichert', c1: 'wahrscheinlich', c0: 'unsicher', also: 'Andere vorgeschlagene Orte:', alias: 'anderer Name für {0}', near: 'in der Nähe von {0}', in: 'in {0}', around: 'im Umkreis von {0} um {1}', along: 'entlang von {0}', on: 'auf {0}', region: 'die Gegend von {0}', verses: 'In der Bibel', more: 'Auch in', alts: 'Fachleute schlagen {0} mögliche Orte vor.' }, pt: { k: { s: 'cidade', r: 'terra ou região', m: 'monte ou colina', w: 'rio, mar, fonte ou poço', i: 'ilha', v: 'vale', c: 'acampamento de Israel no deserto', o: 'lugar' }, intro: '{0} é um lugar da Bíblia ({1}), citado em {2} versículos.', one: '{0} é um lugar da Bíblia ({1}), citado em um só versículo.', first: 'É citado pela primeira vez em {0}.', where: 'Onde ficava', c2: 'bem estabelecido', c1: 'provável', c0: 'incerto', also: 'Outros lugares propostos:', alias: 'outro nome de {0}', near: 'perto de {0}', in: 'em {0}', around: 'a menos de {0} de {1}', along: 'ao longo de {0}', on: 'sobre {0}', region: 'a região de {0}', verses: 'Na Bíblia', more: 'Também em', alts: 'Os estudiosos propõem {0} lugares possíveis.' }, nl: { k: { s: 'stad', r: 'land of streek', m: 'berg of heuvel', w: 'rivier, zee, bron of put', i: 'eiland', v: 'dal', c: 'legerplaats van Israël in de woestijn', o: 'plaats' }, intro: '{0} is een plaats in de Bijbel ({1}), genoemd in {2} verzen.', one: '{0} is een plaats in de Bijbel ({1}), genoemd in één vers.', first: 'Voor het eerst genoemd in {0}.', where: 'Waar het lag', c2: 'goed vastgesteld', c1: 'waarschijnlijk', c0: 'onzeker', also: 'Andere voorgestelde plekken:', alias: 'een andere naam voor {0}', near: 'bij {0}', in: 'in {0}', around: 'binnen {0} van {1}', along: 'langs {0}', on: 'op {0}', region: 'de streek van {0}', verses: 'In de Bijbel', more: 'Ook in', alts: 'Geleerden noemen {0} mogelijke plekken.' }, pl: { k: { s: 'miasto', r: 'kraj lub kraina', m: 'góra lub wzgórze', w: 'rzeka, morze, źródło lub studnia', i: 'wyspa', v: 'dolina', c: 'obóz Izraela na pustyni', o: 'miejsce' }, intro: '{0} to miejsce w Biblii ({1}). Liczba wersetów: {2}.', one: '{0} to miejsce w Biblii ({1}), wspomniane w jednym wersecie.', first: 'Pierwsza wzmianka: {0}.', where: 'Gdzie leżało', c2: 'dobrze ustalone', c1: 'prawdopodobne', c0: 'niepewne', also: 'Inne proponowane miejsca:', alias: 'inna nazwa: {0}', near: 'blisko: {0}', in: 'w okolicy: {0}', around: 'do {0} od: {1}', along: 'wzdłuż: {0}', on: 'na: {0}', region: 'kraina: {0}', verses: 'W Biblii', more: 'Także w', alts: 'Uczeni wymieniają możliwe miejsca: {0}.' },
    es: { k: { s: 'ciudad', r: 'tierra o región', m: 'monte o colina', w: 'río, mar, fuente o pozo', i: 'isla', v: 'valle', c: 'campamento de Israel en el desierto', o: 'lugar' }, intro: '{0} es un lugar de la Biblia ({1}), nombrado en {2} versículos.', one: '{0} es un lugar de la Biblia ({1}), nombrado en un solo versículo.', first: 'Se nombra por primera vez en {0}.', where: 'Dónde estaba', c2: 'bien establecido', c1: 'probable', c0: 'incierto', also: 'Otros lugares propuestos:', alias: 'otro nombre de {0}', near: 'cerca de {0}', in: 'en {0}', around: 'a menos de {0} de {1}', along: 'a lo largo de {0}', on: 'sobre {0}', region: 'la región de {0}', verses: 'En la Biblia', more: 'También en', alts: 'Los estudiosos proponen {0} lugares posibles.' },
    tl: { k: { s: 'bayan o lungsod', r: 'lupain o rehiyon', m: 'bundok o burol', w: 'ilog, dagat, bukal o balon', i: 'pulo', v: 'lambak', c: 'himpilan ng Israel sa ilang', o: 'lugar' }, intro: 'Ang {0} ay isang lugar sa Biblia ({1}), na binanggit sa {2} talata.', one: 'Ang {0} ay isang lugar sa Biblia ({1}), na binanggit sa iisang talata.', first: 'Una itong binanggit sa {0}.', where: 'Kung saan ito naroon', c2: 'tiyak', c1: 'malamang', c0: 'hindi tiyak', also: 'Iba pang iminungkahing lugar:', alias: 'ibang pangalan ng {0}', near: 'malapit sa {0}', in: 'sa {0}', around: 'sa loob ng {0} mula sa {1}', along: 'sa tabi ng {0}', on: 'sa ibabaw ng {0}', region: 'ang rehiyon ng {0}', verses: 'Sa Biblia', more: 'Gayundin sa', alts: '{0} posibleng lugar ang iminumungkahi ng mga iskolar.' },
    ar: { k: { s: 'مدينة أو قرية', r: 'أرض أو منطقة', m: 'جبل أو تلّ', w: 'نهر أو بحر أو ينبوع أو بئر', i: 'جزيرة', v: 'وادٍ', c: 'محلّة لإسرائيل في البرية', o: 'مكان' }, intro: '{0} مكان في الكتاب المقدس ({1})، يُذكر في {2} آية.', one: '{0} مكان في الكتاب المقدس ({1})، يُذكر في آية واحدة.', first: 'يُذكر أولًا في {0}.', where: 'أين كان', c2: 'ثابت', c1: 'مرجَّح', c0: 'غير مؤكد', also: 'أماكن أخرى مقترحة:', alias: 'اسم آخر لـ{0}', near: 'قرب {0}', in: 'في {0}', around: 'على بعد {0} من {1}', along: 'على طول {0}', on: 'على {0}', region: 'منطقة {0}', verses: 'في الكتاب المقدس', more: 'وأيضًا في', alts: 'يقترح العلماء {0} أماكن ممكنة.' },
    el: { k: { s: 'πόλη', r: 'χώρα ή περιοχή', m: 'όρος ή λόφος', w: 'ποταμός, θάλασσα, πηγή ή πηγάδι', i: 'νησί', v: 'κοιλάδα', c: 'σταθμός του Ισραήλ στην έρημο', o: 'τόπος' }, intro: '{0}: τόπος της Αγίας Γραφής ({1}), που αναφέρεται σε {2} στίχους.', one: '{0}: τόπος της Αγίας Γραφής ({1}), που αναφέρεται σε έναν στίχο.', first: 'Αναφέρεται πρώτη φορά στο {0}.', where: 'Πού βρισκόταν', c2: 'βέβαιο', c1: 'πιθανό', c0: 'αβέβαιο', also: 'Άλλοι προτεινόμενοι τόποι:', alias: 'άλλο όνομα του {0}', near: 'κοντά σε {0}', in: 'σε {0}', around: 'σε απόσταση έως {0} από {1}', along: 'κατά μήκος του {0}', on: 'πάνω σε {0}', region: 'η περιοχή {0}', verses: 'Στην Αγία Γραφή', more: 'Επίσης στο', alts: 'Οι ερευνητές προτείνουν {0} πιθανούς τόπους.' },
    ru: { k: { s: 'город', r: 'земля или область', m: 'гора или холм', w: 'река, море, источник или колодец', i: 'остров', v: 'долина', c: 'стан Израиля в пустыне', o: 'место' }, intro: '{0} — место в Библии ({1}); упоминается в стихах: {2}.', one: '{0} — место в Библии ({1}); упоминается в одном стихе.', first: 'Впервые упоминается: {0}.', where: 'Где находилось', c2: 'установлено', c1: 'вероятно', c0: 'не установлено', also: 'Другие предполагаемые места:', alias: 'другое название: {0}', near: 'близ {0}', in: 'в {0}', around: 'в пределах {0} от {1}', along: 'вдоль {0}', on: 'на {0}', region: 'область {0}', verses: 'В Библии', more: 'Также', alts: 'Исследователи предлагают мест: {0}.' },
    hi: { k: { s: 'नगर', r: 'देश या क्षेत्र', m: 'पहाड़ या टीला', w: 'नदी, समुद्र, सोता या कुआँ', i: 'द्वीप', v: 'घाटी', c: 'जंगल में इस्राएल का पड़ाव', o: 'स्थान' }, intro: '{0} बाइबल का एक स्थान है ({1}), जो {2} पदों में आता है।', one: '{0} बाइबल का एक स्थान है ({1}), जो एक पद में आता है।', first: 'इसका पहला उल्लेख {0} में है।', where: 'यह कहाँ था', c2: 'निश्चित', c1: 'संभावित', c0: 'अनिश्चित', also: 'अन्य सुझाए गए स्थान:', alias: '{0} का दूसरा नाम', near: '{0} के पास', in: '{0} में', around: '{1} से {0} के भीतर', along: '{0} के किनारे', on: '{0} पर', region: '{0} का क्षेत्र', verses: 'बाइबल में', more: 'और भी', alts: 'विद्वान {0} संभावित स्थान बताते हैं।' },
    zh: { k: { s: '城镇', r: '地区', m: '山或冈', w: '河、海、泉或井', i: '海岛', v: '谷', c: '以色列人在旷野的安营处', o: '地方' }, intro: '{0}是圣经中的地方（{1}），共有{2}节经文提到。', one: '{0}是圣经中的地方（{1}），只有一节经文提到。', first: '首次出现在{0}。', where: '位置', c2: '确定', c1: '很可能', c0: '不确定', also: '其他推测的位置：', alias: '{0}的别名', near: '{0}附近', in: '在{0}', around: '距{1}{0}以内', along: '沿{0}', on: '在{0}上', region: '{0}地区', verses: '圣经中', more: '另见', alts: '学者提出了{0}个可能的位置。' }
  };
  var PL = {};
  function places(l) {
    if (!C.maps) return Promise.resolve([]);
    if (PL[l]) return PL[l];
    var g = function (f) { return fetch(C.maps + f + '?ver=' + C.ver).then(function (r) { return r.ok ? r.json() : null; }).catch(function () { return null; }); };
    return (PL[l] = Promise.all([g('places.json'), g('ident.json'), l !== 'en' ? g('names-' + l + '.json') : Promise.resolve({})]).then(function (a) {
      if (!a[0] || !a[0].p) return [];
      var W = PW[l] || PW.en, id = a[1] || {}, nm = a[2] || {}, out = [], seen = {}, BK = C.books || {};
      var f = function (s, x, y, z) { return String(s).replace('{0}', x).replace('{1}', y).replace('{2}', z); };
      var esc = function (s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); };
      var ref = function (v) { var p = v.split('.'); return (BK[p[0]] || p[0]) + ' ' + p[1] + (window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':')) + p[2]; };
      var link = function (v) { var p = v.split('.'); return '<a href="/bible-corner/#/p/kjva/' + encodeURIComponent((C.en || {})[p[0]] || p[0]) + '/' + p[1] + '/' + p[2] + '">' + esc(ref(v)) + '</a>'; };
      var place = function (x) {
        var t = x[0], y = x.length > 3 ? x[2] : '', a1 = x[1];
        return t ? f(W[t] || '{0}', t === 'around' ? a1 : a1, y, '') : a1;
      };
      a[0].p.forEach(function (r) {
        if (r[7]) return; /* it has its own full entry */
        var name = nm[r[0]] || r[1], key = name + '|' + r[2];
        var vs = r[6] ? r[6].split(' ') : [], kind = W.k[r[2]] || W.k.o;
        var h = '<p>' + esc(f(vs.length === 1 ? W.one : W.intro, name, kind, vs.length)) + (vs.length ? ' ' + f(W.first, link(vs[0])) : '') + '</p>';
        var ids = id[r[0]] || [];
        if (ids.length) {
          var x0 = ids[0];
          h += '<h3>' + esc(W.where) + '</h3><p>' + esc(place(x0)) + ' <small>(' + esc(W['c' + x0[x0.length - 1]]) + ')</small></p>';
          if (ids.length > 1) h += '<p>' + esc(W.also) + ' ' + ids.slice(1).map(function (x) { return esc(place(x)) + ' <small>(' + esc(W['c' + x[x.length - 1]]) + ')</small>'; }).join('; ') + '</p>';
        }
        if (vs.length) {
          h += '<h3>' + esc(W.verses) + '</h3>';
          vs.slice(0, 4).forEach(function (v) { var p = v.split('.'); h += '<blockquote><span class="kd-v" data-v="' + p[0] + '.' + p[1] + '.' + p[2] + '.' + p[2] + '.' + p[1] + '"></span> — ' + link(v) + '</blockquote>'; });
          if (vs.length > 4) h += '<p>' + esc(W.more) + ': ' + vs.slice(4, 40).map(link).join(', ') + (vs.length > 40 ? ' …' : '') + '</p>';
        }
        var e = { id: 'p-' + r[0], t: name + (seen[key] ? ' (' + (vs.length ? ref(vs[0]) : r[0]) + ')' : ''), g: 'place', k: [name], s: 'openbible', c: [['openbible', '', 'https://www.openbible.info/geo/ancient/' + r[0] + '/' + r[10]]], x: f(vs.length === 1 ? W.one : W.intro, name, kind, vs.length), h: h, gen: 1 };
        seen[key] = 1; out.push(e);
      });
      return out;
    }));
  }

  /* ---------- the dictionary, full screen ---------- */
  var state = { q: '', g: '', open: '' }, drawn = '';
  function draw(force) {
    if (!box) return;
    var l = lang(); if (!force && drawn === l + '|' + state.open) return; drawn = l + '|' + state.open;
    box.setAttribute('data-kjt-notr', ''); box.setAttribute('lang', l); if (l === 'ar') box.setAttribute('dir', 'rtl'); else box.removeAttribute('dir');
    entries(l).then(function (list) {
      box.innerHTML = '';
      if (state.open) { var e = list.filter(function (x) { return x.id === state.open; })[0]; if (e) return article(e, list); state.open = ''; }
      browse(list);
    });
  }
  function browse(list) {
    var head = el('div', 'kd-head');
    var h = el('p', 'kd-kicker', '📜 ' + T('sub'));
    var form = el('div', 'kd-search');
    var inp = el('input'); inp.type = 'search'; inp.placeholder = T('search'); inp.value = state.q; inp.setAttribute('aria-label', T('search'));
    form.appendChild(inp); head.appendChild(h); head.appendChild(form);
    var chips = el('div', 'kd-chips'); chips.setAttribute('role', 'group');
    [['', T('all')], ['place', T('place')], ['name', T('name')], ['apostle', T('apostle')], ['father', T('father')], ['people', T('people')], ['faith', T('faith')], ['measure', T('measure')]].forEach(function (c) {
      var b = el('button', 'kd-chip', (c[0] ? ICON[c[0]] + ' ' : '') + c[1]); b.type = 'button'; b.setAttribute('aria-pressed', state.g === c[0] ? 'true' : 'false');
      b.addEventListener('click', function () { state.g = c[0]; fill(); [].forEach.call(chips.children, function (x) { x.setAttribute('aria-pressed', x === b ? 'true' : 'false'); }); });
      chips.appendChild(b);
    });
    head.appendChild(chips);
    var count = el('p', 'kd-count'); head.appendChild(count);
    var grid = el('ul', 'kd-grid');
    box.appendChild(head); box.appendChild(grid);
    function fill() {
      var q = norm(state.q.trim()), n = 0; grid.innerHTML = '';
      var hits = list.filter(function (e) { return !state.g || e.g === state.g; });
      if (q) {
        /* names that begin with the words first, then names that hold them, then the rest of the text */
        var rank = function (e) { var t = norm(e.t); return t.indexOf(q) === 0 ? 0 : t.indexOf(q) > 0 ? 1 : norm(e.x).indexOf(q) >= 0 ? 2 : 9; };
        hits = hits.map(function (e) { return [rank(e), e]; }).filter(function (r) { return r[0] < 9; }).sort(function (a, b) { return a[0] - b[0]; }).map(function (r) { return r[1]; });
      }
      hits.forEach(function (e) {
        n++;
        var li = el('li'), a = el('button', 'kd-card kd-card--' + e.g); a.type = 'button';
        var ini = el('span', 'kd-card__ini', (e.t.replace(/^[^\p{L}]+/u, '').charAt(0) || '·').toUpperCase()); ini.setAttribute('aria-hidden', 'true');
        var tx = el('span', 'kd-card__tx'); tx.appendChild(el('strong', '', e.t)); tx.appendChild(el('small', '', e.x));
        a.appendChild(ini); a.appendChild(tx); a.addEventListener('click', function () { show(e.id); });
        li.appendChild(a); grid.appendChild(li);
      });
      count.textContent = n ? T('count', n) : T('none');
    }
    var t; inp.addEventListener('input', function () { state.q = inp.value; clearTimeout(t); t = setTimeout(fill, 120); });
    fill();
  }
  function article(e, list) {
    var art = el('article', 'kd-art kd-art--' + e.g);
    var back = el('button', 'kd-back', (lang() === 'ar' ? '→ ' : '← ') + T('back')); back.type = 'button';
    back.addEventListener('click', function () { state.open = ''; draw(true); if (panel) panel.scrollTop = 0; pageGo(''); });
    art.appendChild(back);
    art.appendChild(el('p', 'kd-art__kind', ICON[e.g] + ' ' + T(e.g)));
    art.appendChild(el('h2', 'kd-art__title', e.t));
    var nb = nameBox(e); if (nb) art.appendChild(nb);
    var body = el('div', 'kd-art__body'); body.innerHTML = e.h; art.appendChild(body);
    art.appendChild(sources(e));
    /* "Find in the Bible": the name or word; none for words the Bible itself does not use */
    var word = /^(holy-trinity|theosis|apocrypha|i-n-r-i|eucharist|pascha|followers-of-the-way)$/.test(e.id) ? '' : (e.g === 'faith' && e.k && e.k[0]) || e.t.replace(/\s*\(.*$/, '');
    if (word && (C.find || document.getElementById('kjtb-q'))) {
      var acts = el('p', 'kd-art__acts');
      var find = el('button', 'kd-btn', '🔍 ' + T('find') + ': ' + word); find.type = 'button';
      find.addEventListener('click', function () { var q = document.getElementById('kjtb-q'), f = document.getElementById('kjtb-search'); if ((!q || !f) && C.find) { location.href = C.find + encodeURIComponent(word); return; } if (!q || !f) return; q.value = word; closePanel(); setTimeout(function () { if (f.requestSubmit) f.requestSubmit(); else f.dispatchEvent(new Event('submit', { cancelable: true })); }, 200); });
      acts.appendChild(find); art.appendChild(acts);
    }
    /* 4.67.0: a place of the Bible: "Show on map" (the Bible Maps page) */
    if (e.g === 'place' && C.map && !/^(eden|palestine)$/.test(e.id)) {
      var mu = C.map + (C.map.indexOf('?') < 0 ? '?' : '&') + 'kjtb_place=' + encodeURIComponent(e.id) + (lang() !== 'en' ? '&lang=' + lang() : '');
      var ma = el('a', 'kd-btn kd-btn--map', '📍 ' + (C.words.showmap ? T('showmap') : 'Show on map')); ma.href = mu;
      var acts2 = art.querySelector('.kd-art__acts') || el('p', 'kd-art__acts'); acts2.appendChild(ma); if (!acts2.parentNode) art.appendChild(acts2);
    }
    /* the other entries named in this one */
    var rel = list.filter(function (x) { return x.id !== e.id && x.k && x.k.some(function (k) { return k.length > 3 && new RegExp('(^|[^\\p{L}])' + k.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') + '([^\\p{L}]|$)', 'u').test(body.textContent); }); }).slice(0, 8);
    if (rel.length) {
      var rl = el('p', 'kd-art__rel'); rl.appendChild(el('span', '', T('in')));
      rel.forEach(function (x) { var b = el('button', 'kd-chip', x.t); b.type = 'button'; b.addEventListener('click', function () { show(x.id); }); rl.appendChild(b); });
      art.appendChild(rl);
    }
    /* 4.17.1: a second "Back to the dictionary" at the end of the entry */
    var back2 = el('button', 'kd-back kd-back--end', (lang() === 'ar' ? '→ ' : '← ') + T('back')); back2.type = 'button';
    back2.addEventListener('click', function () { state.open = ''; draw(true); if (panel) panel.scrollTop = 0; pageGo(''); });
    art.appendChild(back2);
    box.appendChild(art);
    verses(body);
    /* a link to another entry of the dictionary (#kd:holy-sepulchre) opens it here */
    [].forEach.call(body.querySelectorAll('a[href^="#kd:"]'), function (a) { a.addEventListener('click', function (ev) { ev.preventDefault(); show(a.getAttribute('href').slice(4)); }); });
    /* a Bible link opens the passage in the reader (and closes the dictionary) */
    [].forEach.call(body.querySelectorAll('a[href*="#/p/"]'), function (a) { var h = a.getAttribute('href'); a.setAttribute('href', h.slice(h.indexOf('#'))); });
  }
  /* where the entry comes from: each source named, and linked to the text it quotes (CCEL) */
  function sources(e) {
    var wrap = el('div', 'kd-art__src'), c = e.c || [], keys = e.s.split(',');
    wrap.appendChild(el('p', 'kd-src__h', T(c.length ? 'sources' : 'source')));
    var ul = el('ul', 'kd-src');
    keys.forEach(function (k) {
      var cs = c.filter(function (x) { return x[0] === k; }); if (!cs.length) cs = [[k, '', '']];
      cs.forEach(function (x) {
        var li = el('li'), name = T(x[0]), d = String(x[1] || '');
        var m = d.match(/^Q\. ?(\d+)$/); if (m) d = T('qn', m[1]);
        var lab = name + (d ? ({ ar: '، ', zh: '，' }[lang()] || ', ') + d : '');
        if (x[2]) { var a = el('a', '', lab); a.href = x[2]; a.target = '_blank'; a.rel = 'noopener'; li.appendChild(a); } else li.textContent = lab;
        ul.appendChild(li);
      });
    });
    wrap.appendChild(ul);
    return wrap;
  }
  function show(id) { state.open = id; draw(true); pageGo(id); if (panel) { if (!panel.open) openPanel(); panel.scrollTop = 0; } }
  function openPanel() { if (!panel) return; if (typeof window.KJTB_OPEN_PANEL === 'function') window.KJTB_OPEN_PANEL(panel); else panel.open = true; }
  function closePanel() { var x = document.querySelector('.kjtb-full-close'); if (x && panel && panel.classList.contains('kjtb-full')) x.click(); else if (panel) panel.open = false; }
  if (panel) { panel.addEventListener('toggle', function () { if (panel.open) draw(false); }); if (panel.open) setTimeout(function () { draw(false); }, 0); }

  /* Scripture in the entry, from the Bible of the page's language */
  function verses(body) {
    var spots = [].slice.call(body.querySelectorAll('.kd-v[data-v]')); if (!spots.length) return;
    var bible = (C.bibles || {})[lang()] || '';
    var fallback = function (s) { var p = s.getAttribute('data-v').split('.'); s.textContent = '📖 ' + p[1] + (window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':')) + p[2] + (p[3] !== p[2] ? '–' + p[3] : ''); s.className = 'kd-v kd-v--ref'; };
    if (!C.passages || !bible) { spots.forEach(fallback); return; }
    fetch(C.passages + (C.passages.indexOf('?') < 0 ? '?' : '&') + 'tr=' + encodeURIComponent(bible) + '&q=' + spots.map(function (s) { return s.getAttribute('data-v'); }).join(','))
      .then(function (r) { return r.ok ? r.json() : null; }).then(function (j) {
        spots.forEach(function (s, i) {
          var it = j && j.items && j.items[i];
          if (!it || !it.length) return fallback(s);
          s.textContent = it.map(function (x) { return String(x[2]).replace(/<[^>]+>/g, ''); }).join(' ');
        });
      }).catch(function () { fromSaved(bible, spots, fallback); });
  }
  /* 4.36.0: without internet, the verses come from the Bible saved on this device (Offline window), when it is there */
  function fromSaved(bible, spots, fallback) {
    var O = window.KJTB_OFFLINE_CONFIG; if (!O || !window.caches) { spots.forEach(fallback); return; }
    var books = {};
    caches.open('kjtb-public-verses-3.6.0').then(function (cache) {
      return Promise.all(spots.map(function (s) {
        var p = s.getAttribute('data-v').split('.'), code = p[0];
        if (!books[code]) { var u = new URL(O.ajax); u.search = new URLSearchParams({ action: 'kjtb_data', op: 'offline_book', tr: bible, book: code }); books[code] = cache.match(u.href).then(function (r) { return r ? r.json() : null; }).catch(function () { return null; }); }
        return books[code].then(function (j) {
          var vs = j && Array.isArray(j.data) ? j.data.filter(function (x) { return +x.chapter === +p[1] && +x.verse >= +p[2] && +x.verse <= +(p[3] || p[2]); }) : [];
          if (!vs.length) return fallback(s);
          s.textContent = vs.map(function (x) { return String(x.text).replace(/<[^>]+>/g, ''); }).join(' ');
        });
      }));
    }).catch(function () { spots.forEach(fallback); });
  }
  /* 4.36.0: in the app (and once a Bible is saved for offline reading) the dictionary of the page's language is kept
     on the device too, quietly, so it opens without internet */
  function keep() { try { if (!navigator.onLine) return; var l = lang(); index(l); entries(l); } catch (e) {} }
  if (document.documentElement.classList.contains('kjt-app')) setTimeout(function () { if (window.requestIdleCallback) requestIdleCallback(keep); else keep(); }, 4000);
  window.addEventListener('kjtb-offline-saved', keep);

  /* ---------- while reading: the entries of this chapter ---------- */
  var reader = document.getElementById('kjtb-reader'), quick = null;
  /* 4.125.0: "People and places in this chapter", the same on the website and in the apps: one folded line above
     the Bible text ("👤 10 people & 📍 5 places in this chapter ▸"); opened, a button for each name, which opens it
     in the Bible Dictionary. Folded or open is remembered. Found from the verses that name them (people:
     Theographic; places: OpenBible.info), not from the words of the text, so it is the same in every language. */
  var PPW = {
    en: ['person', 'people', 'place', 'places', ' & ', ' in this chapter'], fr: ['personne', 'personnes', 'lieu', 'lieux', ' et ', ' dans ce chapitre'], de: ['Person', 'Personen', 'Ort', 'Orte', ' und ', ' in diesem Kapitel'], pt: ['pessoa', 'pessoas', 'lugar', 'lugares', ' e ', ' neste capítulo'], nl: ['persoon', 'personen', 'plaats', 'plaatsen', ' en ', ' in dit hoofdstuk'], pl: ['osoba', 'osoby', 'miejsce', 'miejsca', ' i ', ' w tym rozdziale'],
    es: ['persona', 'personas', 'lugar', 'lugares', ' y ', ' en este capítulo'],
    ar: ['الأشخاص', 'الأماكن', 'في هذا الأصحاح'], el: ['Πρόσωπα', 'Τόποι', 'σε αυτό το κεφάλαιο'], ru: ['Люди', 'Места', 'в этой главе'],
    hi: ['लोग', 'स्थान', 'इस अध्याय में'], tl: ['Mga tao', 'Mga lugar', 'sa kabanatang ito'], zh: ['人物', '地点', '本章中']
  };
  function ppTitle(np, nl, l) {
    var w = PPW[l] || PPW.en, a = [];
    if (w.length === 6) {
      if (np) a.push('👤 ' + np + ' ' + w[np === 1 ? 0 : 1]);
      if (nl) a.push('📍 ' + nl + ' ' + w[nl === 1 ? 2 : 3]);
      return a.join(w[4]) + w[5];
    }
    if (np) a.push('👤 ' + w[0] + ': ' + np);
    if (nl) a.push('📍 ' + w[1] + ': ' + nl);
    return a.join(' · ') + ' — ' + w[2];
  }
  var CHN = {};
  function chapterNames(l) {
    if (CHN[l]) return CHN[l];
    var g = function (u) { return u ? fetch(u + (u.indexOf('?') < 0 ? '?' : '&') + 'ver=' + C.ver).then(function (r) { return r.ok ? r.json() : null; }).catch(function () { return null; }) : Promise.resolve(null); };
    return (CHN[l] = Promise.all([g(C.people), g(C.maps ? C.maps + 'places.json' : ''), l !== 'en' && C.maps ? g(C.maps + 'names-' + l + '.json') : Promise.resolve(null),
      g(C.people ? C.people.replace(/people\.json$/, 'chapter-people.json') : ''), index(l).catch(function () { return []; })]).then(function (a) {
      var by = {}, seen = {}, title = {};
      (a[4] || []).forEach(function (e) { title[e.id] = e.t; });
      var add = function (refs, item) { (refs || '').split(' ').forEach(function (v) { var p = v.split('.'); if (p.length < 2) return; var k = p[0] + '.' + p[1]; if (seen[k + '|' + item[0]]) return; seen[k + '|' + item[0]] = 1; (by[k] = by[k] || []).push(item); }); };
      /* the people with a full entry (Abraham, Moses, the Apostles …): their chapters, their name in the page's language */
      ((a[3] && a[3].p) || []).forEach(function (r) { add(r[2], [r[0], title[r[0]] || r[1], 'p']); });
      ((a[0] && a[0].p) || []).forEach(function (r) { add(r[5], [r[0], r[2] || r[1], 'p']); });
      var nm = a[2] || {};
      ((a[1] && a[1].p) || []).forEach(function (r) { add(r[6], [r[7] || 'p-' + r[0], nm[r[0]] || r[1], 'l']); });
      return by;
    }));
  }
  function ppOpen(v) { try { if (v === undefined) return localStorage.getItem('kjtb_pp_open') === '1'; localStorage.setItem('kjtb_pp_open', v ? '1' : '0'); } catch (e) {} return false; }
  function chapterLine() {
    if (!reader) return;
    var h2 = reader.querySelector('h2'), old = reader.querySelector('.kd-line');
    var bk = document.getElementById('kjtb-book'), ch = document.getElementById('kjtb-chapter');
    if (!h2 || !bk || !ch) { if (old) old.remove(); return; }
    var CN = window.KJTB_CANON || function (x) { return String(x || '').toUpperCase(); };
    var L = lang(), code = CN(bk.value) + '.' + (+ch.value), key = code + '|' + L;
    if (old && old.getAttribute('data-key') === key && old.previousElementSibling === h2) return;
    chapterNames(L).then(function (by) {
      var list = (by[code] || []).slice(), cur = reader.querySelector('.kd-line'); if (cur) cur.remove();
      if (!list.length || !reader.contains(h2)) return;
      var np = list.filter(function (x) { return x[2] === 'p'; }).length, nl = list.length - np;
      list.sort(function (a, b) { return a[2] === b[2] ? 0 : a[2] === 'p' ? -1 : 1; });
      var box = document.createElement('details'); box.className = 'kd-line kd-pp'; box.setAttribute('data-key', key); box.setAttribute('data-kjt-notr', '');
      if (L === 'ar') box.setAttribute('dir', 'rtl');
      var sm = el('summary', 'kd-pp__h', ppTitle(np, nl, L)); box.appendChild(sm);
      var wrap = el('div', 'kd-pp__list');
      var fill = function () {
        if (wrap.childNodes.length) return;
        list.forEach(function (x) { var b = el('button', 'kd-line__b', (x[2] === 'p' ? '👤 ' : '📍 ') + x[1]); b.type = 'button'; b.addEventListener('click', function (ev) { ev.preventDefault(); ev.stopPropagation(); show(x[0]); }); wrap.appendChild(b); });
      };
      box.appendChild(wrap);
      if (ppOpen()) { fill(); box.open = true; }
      box.addEventListener('toggle', function () { if (box.open) fill(); ppOpen(box.open); });
      h2.insertAdjacentElement('afterend', box);
    });
  }
  /* a name as a whole word; Russian, Greek and Hindi add endings (Вавилона), Arabic joins
     "and", "in", "to" to the front (وبابل), Chinese has no spaces between words */
  function kwRe(k, l) {
    k = plain(k, l);
    if (l === 'pl' && k.length > 4) k = k.replace(/(?:ie|[aeioy])$/, ''); /* 4.166.0: Polish adds endings too (Dawid, Dawida, Dawidowi) */
    if (/^(ru|el)$/.test(l) && k.length > 5) k = k.replace(/[\u0430\u044f\u043e\u0435\u0438\u044b\u0439\u044c\u03b1\u03b7\u03bf\u03c5\u03c2\u03b9]{1,2}$/, '');
    var w = k.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    if (l === 'zh') return new RegExp(w);
    var pre = l === 'ar' ? '(^|[^\\p{L}])(?:[\u0648\u0641\u0628\u0644\u0643]{1,2})?' : '(^|[^\\p{L}])';
    if (l === 'pl') return new RegExp('(^|[^\\p{L}])' + w + (k.length > 5 ? '\\p{L}{0,4}' : '(?:a|u|owi|em|ie|y|i|e|o|ow|om|ami|ach|ego|emu|ej|im|ym|ia|iu|iem|iowi)?') + '([^\\p{L}]|$)', /^[a-z]/.test(k) ? 'iu' : 'u');
    var post = /^(ru|el|hi)$/.test(l) ? '\\p{L}{0,4}([^\\p{L}]|$)' : '([^\\p{L}]|$)';
    return new RegExp(pre + w + post, /^[a-z]/.test(k) ? 'iu' : 'u');
  }
  /* without accents and vowel marks (the Arabic and Greek Bibles have them, the dictionary's names mostly not) */
  function plain(t, l) {
    t = String(t).normalize('NFD').replace(/\p{M}/gu, '');
    if (l === 'ar') t = t.replace(/[\u0623\u0625\u0622\u0671]/g, '\u0627').replace(/\u0640/g, '');
    return l === 'el' || l === 'ru' ? t.toLowerCase() : t;
  }
  function peek(e, near) {
    if (quick) quick.remove();
    quick = el('div', 'kd-peek'); quick.setAttribute('role', 'dialog'); quick.setAttribute('data-kjt-notr', ''); if (lang() === 'ar') quick.setAttribute('dir', 'rtl');
    var x = el('button', 'kd-peek__x', '✕'); x.type = 'button'; x.setAttribute('aria-label', T('close')); x.addEventListener('click', function () { quick.remove(); quick = null; });
    quick.appendChild(x);
    quick.appendChild(el('p', 'kd-art__kind', ICON[e.g] + ' ' + T(e.g)));
    quick.appendChild(el('h3', 'kd-peek__t', e.t));
    quick.appendChild(el('p', 'kd-peek__x2', e.x));
    var more = el('button', 'kd-btn', T('more') + (lang() === 'ar' ? ' ←' : ' →')); more.type = 'button';
    more.addEventListener('click', function () { quick.remove(); quick = null; show(e.id); });
    quick.appendChild(more);
    near.closest('.kd-line').insertAdjacentElement('afterend', quick);
  }
  document.addEventListener('click', function (ev) { if (quick && !quick.contains(ev.target)) { quick.remove(); quick = null; } });
  if (reader) {
    var tm; new MutationObserver(function (list) { for (var i = 0; i < list.length; i++) { var t = list[i].target; if (t.closest && t.closest('.kd-line,.kd-peek')) continue; clearTimeout(tm); tm = setTimeout(chapterLine, 250); return; } }).observe(reader, { childList: true, subtree: false });
    setTimeout(chapterLine, 800);
  }

  /* ---------- opened from another page: ?kjtb_open=dict&kjtb_dict=babylon ---------- */
  try {
    var u = new URL(location.href), want = u.searchParams.get('kjtb_dict');
    if (want) { state.open = want.replace(/[^a-z0-9-]/g, ''); if (!C.page) u.searchParams.delete('kjtb_dict'); history.replaceState(history.state, '', u.pathname + u.search + u.hash); }
  } catch (e) {}
  window.KJTB_DICT_SHOW = show;
  if (C.page && box && !panel) draw(true);
})();
