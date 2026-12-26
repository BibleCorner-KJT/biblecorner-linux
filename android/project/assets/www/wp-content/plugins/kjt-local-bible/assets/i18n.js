/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* KJT Local Bible - Arabic interface for the Holy Bible page (3.9.0)
   - A \u0639\u0631\u0628\u064a / English switch in the banner (remembered on this device; ?lang=ar or
     ?lang=en in the address also works).
   - In Arabic: the whole page reads right-to-left, every label and message is
     shown in Arabic (from the word list in i18n-ar.json), book names are in
     Arabic, and the Bible opens in Smith & Van Dyck (arb-vd) by default.
   - Scripture text, your notes and your tags are never translated. Verses
     quoted by the Reading Journey are fetched from the installed Arabic Bible.
   Loaded in the page head so the reader starts in the right language. */
(function () {
  'use strict';
  /* 3.9.7: the page languages; each opens the Bible in its own translation (4.13.0: Greek and Russian) */
  var LANGS = {"en":{"name":"English","bibleLang":"English","bible":"eng-kjv","dir":"ltr","locale":"en","holy":"Holy Bible"},"ar":{"name":"العربية","bibleLang":"Arabic","bible":"arb-vd","dir":"rtl","locale":"ar-LB-u-nu-latn","holy":"الكتاب المقدس"},"el":{"name":"Ελληνικά","bibleLang":"Greek","bible":"grcorth","dir":"ltr","locale":"el","holy":"Αγία Γραφή","vers":"lxx"},"ru":{"name":"Русский","bibleLang":"Russian","bible":"russyn","dir":"ltr","locale":"ru","holy":"Библия","vers":"synodal"},"zh":{"name":"中文","bibleLang":"Chinese","bible":"cmn-cu89s","dir":"ltr","locale":"zh-CN","holy":"圣经"},"fr":{"name":"Français","bibleLang":"French","bible":"fraLSG","dir":"ltr","locale":"fr","holy":"La Sainte Bible"},"hi":{"name":"हिन्दी","bibleLang":"Hindi","bible":"hin2017","dir":"ltr","locale":"hi-IN-u-nu-latn","holy":"पवित्र बाइबिल"},"es":{"name":"Español","bibleLang":"Spanish","bible":"spaRV1909","dir":"ltr","locale":"es","holy":"La Santa Biblia"},"tl":{"name":"Tagalog","bibleLang":"Filipino","bible":"tglulb","dir":"ltr","locale":"fil-PH","holy":"Banal na Bibliya"},"de":{"name":"Deutsch","bibleLang":"German","bible":"deu1912","dir":"ltr","locale":"de","holy":"Die Heilige Schrift"}, "pt": { "name": "Português", "bibleLang": "Portuguese", "bible": "porbrbsl", "dir": "ltr", "locale": "pt-BR", "holy": "Bíblia Sagrada" }, "nl": { "name": "Nederlands", "bibleLang": "Dutch", "bible": "nldsv", "dir": "ltr", "locale": "nl-NL", "holy": "Heilige Bijbel", "vers": "nldsv" }, "pl": { "name": "Polski", "bibleLang": "Polish", "bible": "polgdanska", "dir": "ltr", "locale": "pl-PL", "holy": "Pismo Święte", "vers": "polgdanska" }};
  var KEY = 'kjtb_ui_lang', lang = 'en';
  /* 4.9.6: switching language keeps you where you were on the page (the same section, at the
     same height), instead of jumping. Saved for this tab only, for a few seconds. */
  var PLACE = 'kjtb_lang_place';
  function keepPlace() {
    try {
      var y = window.scrollY || 0, id = '', off = 0;
      if (y > 40) {
        var el = document.elementFromPoint(Math.round(window.innerWidth / 2), 8), box = el && el.closest('[id]');
        while (box && (box === document.body || box.id === 'main' || box.id === 'page')) box = box.parentElement && box.parentElement.closest('[id]');
        if (box) { id = box.id; off = Math.round(box.getBoundingClientRect().top); }
      }
      sessionStorage.setItem(PLACE, JSON.stringify({ t: Date.now(), y: y, id: id, off: off }));
    } catch (e) {}
  }
  (function restorePlace() {
    var p = null; try { p = JSON.parse(sessionStorage.getItem(PLACE) || 'null'); sessionStorage.removeItem(PLACE); } catch (e) {}
    if (!p || Date.now() - p.t > 15000) return;
    try { if ('scrollRestoration' in history) history.scrollRestoration = 'manual'; } catch (e) {}
    var moved = false, stop = function () { moved = true; };
    ['wheel', 'touchstart', 'keydown', 'mousedown'].forEach(function (ev) { window.addEventListener(ev, stop, { passive: true, once: true }); });
    var go = function () {
      if (moved) return;
      var el = p.id && document.getElementById(p.id);
      var y = p.y <= 40 ? 0 : (el ? el.getBoundingClientRect().top + window.scrollY - p.off : p.y);
      window.scrollTo({ top: Math.max(0, Math.round(y)), behavior: 'instant' });
    };
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', go, { once: true }); else go();
    window.addEventListener('load', function () { go(); [300, 900, 1800].forEach(function (t) { setTimeout(go, t); }); }, { once: true });
  })();

  /* 3.9.2: ?lang=ar / ?lang=en on the Holy Bible page decides (and is remembered);
     otherwise the remembered choice. This script never redirects. */
  try {
    var p = new URLSearchParams(location.search).get('lang');
    if (window.KJTB_FORCE_LANG && LANGS[window.KJTB_FORCE_LANG]) { lang = window.KJTB_FORCE_LANG; localStorage.setItem(KEY, lang); } /* 4.18.1: biblecorner.com/ar/… */
    else if (LANGS[p]) { lang = p; localStorage.setItem(KEY, p); }
    else { var st = localStorage.getItem(KEY); lang = LANGS[st] ? st : 'en'; }
  } catch (e) {}
  window.KJTB_UI_LANG = lang;
  window.KJTB_AR_BOOKS = {"LJE":"رسالة إرميا","GEN": "\u0627\u0644\u062a\u0643\u0648\u064a\u0646", "EXO": "\u0627\u0644\u062e\u0631\u0648\u062c", "LEV": "\u0627\u0644\u0644\u0627\u0648\u064a\u064a\u0646", "NUM": "\u0627\u0644\u0639\u062f\u062f", "DEU": "\u0627\u0644\u062a\u062b\u0646\u064a\u0629", "JOS": "\u064a\u0634\u0648\u0639", "JDG": "\u0627\u0644\u0642\u0636\u0627\u0629", "RUT": "\u0631\u0627\u0639\u0648\u062b", "1SA": "\u0635\u0645\u0648\u0626\u064a\u0644 \u0627\u0644\u0623\u0648\u0644", "2SA": "\u0635\u0645\u0648\u0626\u064a\u0644 \u0627\u0644\u062b\u0627\u0646\u064a", "1KI": "\u0627\u0644\u0645\u0644\u0648\u0643 \u0627\u0644\u0623\u0648\u0644", "2KI": "\u0627\u0644\u0645\u0644\u0648\u0643 \u0627\u0644\u062b\u0627\u0646\u064a", "1CH": "\u0623\u062e\u0628\u0627\u0631 \u0627\u0644\u0623\u064a\u0627\u0645 \u0627\u0644\u0623\u0648\u0644", "2CH": "\u0623\u062e\u0628\u0627\u0631 \u0627\u0644\u0623\u064a\u0627\u0645 \u0627\u0644\u062b\u0627\u0646\u064a", "EZR": "\u0639\u0632\u0631\u0627", "NEH": "\u0646\u062d\u0645\u064a\u0627", "EST": "\u0623\u0633\u062a\u064a\u0631", "JOB": "\u0623\u064a\u0648\u0628", "PSA": "\u0627\u0644\u0645\u0632\u0627\u0645\u064a\u0631", "PRO": "\u0627\u0644\u0623\u0645\u062b\u0627\u0644", "ECC": "\u0627\u0644\u062c\u0627\u0645\u0639\u0629", "SNG": "\u0646\u0634\u064a\u062f \u0627\u0644\u0623\u0646\u0634\u0627\u062f", "ISA": "\u0625\u0634\u0639\u064a\u0627\u0621", "JER": "\u0625\u0631\u0645\u064a\u0627", "LAM": "\u0645\u0631\u0627\u062b\u064a \u0625\u0631\u0645\u064a\u0627", "EZK": "\u062d\u0632\u0642\u064a\u0627\u0644", "DAN": "\u062f\u0627\u0646\u064a\u0627\u0644", "HOS": "\u0647\u0648\u0634\u0639", "JOL": "\u064a\u0648\u0626\u064a\u0644", "AMO": "\u0639\u0627\u0645\u0648\u0633", "OBA": "\u0639\u0648\u0628\u062f\u064a\u0627", "JON": "\u064a\u0648\u0646\u0627\u0646", "MIC": "\u0645\u064a\u062e\u0627", "NAM": "\u0646\u0627\u062d\u0648\u0645", "HAB": "\u062d\u0628\u0642\u0648\u0642", "ZEP": "\u0635\u0641\u0646\u064a\u0627", "HAG": "\u062d\u062c\u064a", "ZEC": "\u0632\u0643\u0631\u064a\u0627", "MAL": "\u0645\u0644\u0627\u062e\u064a", "1ES": "\u0625\u0633\u062f\u0631\u0627\u0633 \u0627\u0644\u0623\u0648\u0644", "2ES": "\u0625\u0633\u062f\u0631\u0627\u0633 \u0627\u0644\u062b\u0627\u0646\u064a", "TOB": "\u0637\u0648\u0628\u064a\u0627", "JDT": "\u064a\u0647\u0648\u062f\u064a\u062a", "ESG": "\u0623\u0633\u062a\u064a\u0631 (\u0627\u0644\u064a\u0648\u0646\u0627\u0646\u064a\u0629)", "WIS": "\u0627\u0644\u062d\u0643\u0645\u0629", "SIR": "\u064a\u0634\u0648\u0639 \u0628\u0646 \u0633\u064a\u0631\u0627\u062e", "BAR": "\u0628\u0627\u0631\u0648\u062e", "PRA": "\u0635\u0644\u0627\u0629 \u0639\u0632\u0631\u064a\u0627", "SUS": "\u0633\u0648\u0633\u0646\u0629", "BEL": "\u0628\u0627\u0644 \u0648\u0627\u0644\u062a\u0646\u064a\u0646", "PRM": "\u0635\u0644\u0627\u0629 \u0645\u0646\u0633\u0649", "1MA": "\u0627\u0644\u0645\u0643\u0627\u0628\u064a\u064a\u0646 \u0627\u0644\u0623\u0648\u0644", "2MA": "\u0627\u0644\u0645\u0643\u0627\u0628\u064a\u064a\u0646 \u0627\u0644\u062b\u0627\u0646\u064a", "MAT": "\u0645\u062a\u0649", "MRK": "\u0645\u0631\u0642\u0633", "LUK": "\u0644\u0648\u0642\u0627", "JHN": "\u064a\u0648\u062d\u0646\u0627", "ACT": "\u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0631\u0633\u0644", "ROM": "\u0631\u0648\u0645\u064a\u0629", "1CO": "\u0643\u0648\u0631\u0646\u062b\u0648\u0633 \u0627\u0644\u0623\u0648\u0644\u0649", "2CO": "\u0643\u0648\u0631\u0646\u062b\u0648\u0633 \u0627\u0644\u062b\u0627\u0646\u064a\u0629", "GAL": "\u063a\u0644\u0627\u0637\u064a\u0629", "EPH": "\u0623\u0641\u0633\u0633", "PHP": "\u0641\u064a\u0644\u0628\u064a", "COL": "\u0643\u0648\u0644\u0648\u0633\u064a", "1TH": "\u062a\u0633\u0627\u0644\u0648\u0646\u064a\u0643\u064a \u0627\u0644\u0623\u0648\u0644\u0649", "2TH": "\u062a\u0633\u0627\u0644\u0648\u0646\u064a\u0643\u064a \u0627\u0644\u062b\u0627\u0646\u064a\u0629", "1TI": "\u062a\u064a\u0645\u0648\u062b\u0627\u0648\u0633 \u0627\u0644\u0623\u0648\u0644\u0649", "2TI": "\u062a\u064a\u0645\u0648\u062b\u0627\u0648\u0633 \u0627\u0644\u062b\u0627\u0646\u064a\u0629", "TIT": "\u062a\u064a\u0637\u0633", "PHM": "\u0641\u0644\u064a\u0645\u0648\u0646", "HEB": "\u0627\u0644\u0639\u0628\u0631\u0627\u0646\u064a\u064a\u0646", "JAS": "\u064a\u0639\u0642\u0648\u0628", "1PE": "\u0628\u0637\u0631\u0633 \u0627\u0644\u0623\u0648\u0644\u0649", "2PE": "\u0628\u0637\u0631\u0633 \u0627\u0644\u062b\u0627\u0646\u064a\u0629", "1JN": "\u064a\u0648\u062d\u0646\u0627 \u0627\u0644\u0623\u0648\u0644\u0649", "2JN": "\u064a\u0648\u062d\u0646\u0627 \u0627\u0644\u062b\u0627\u0646\u064a\u0629", "3JN": "\u064a\u0648\u062d\u0646\u0627 \u0627\u0644\u062b\u0627\u0644\u062b\u0629", "JUD": "\u064a\u0647\u0648\u0630\u0627", "REV": "\u0631\u0624\u064a\u0627 \u064a\u0648\u062d\u0646\u0627"};
  var AR = lang === 'ar', ON = lang !== 'en', META = LANGS[lang];
  window.KJTB_UI = META;
  var BOOKS_I18N = {"fr":{"GEN":"Genèse","EXO":"Exode","LEV":"Lévitique","NUM":"Nombres","DEU":"Deutéronome","JOS":"Josué","JDG":"Juges","RUT":"Ruth","1SA":"1 Samuel","2SA":"2 Samuel","1KI":"1 Rois","2KI":"2 Rois","1CH":"1 Chroniques","2CH":"2 Chroniques","EZR":"Esdras","NEH":"Néhémie","EST":"Esther","JOB":"Job","PSA":"Psaumes","PRO":"Proverbes","ECC":"Ecclésiaste","SNG":"Cantique des cantiques","ISA":"Ésaïe","JER":"Jérémie","LAM":"Lamentations","EZK":"Ézéchiel","DAN":"Daniel","HOS":"Osée","JOL":"Joël","AMO":"Amos","OBA":"Abdias","JON":"Jonas","MIC":"Michée","NAM":"Nahum","HAB":"Habacuc","ZEP":"Sophonie","HAG":"Aggée","ZEC":"Zacharie","MAL":"Malachie","1ES":"1 Esdras","2ES":"2 Esdras","TOB":"Tobie","JDT":"Judith","ESG":"Esther (grec)","WIS":"Sagesse","SIR":"Siracide","BAR":"Baruch","PRA":"Prière d’Azarias","SUS":"Suzanne","BEL":"Bel et le dragon","PRM":"Prière de Manassé","1MA":"1 Maccabées","2MA":"2 Maccabées","MAT":"Matthieu","MRK":"Marc","LUK":"Luc","JHN":"Jean","ACT":"Actes","ROM":"Romains","1CO":"1 Corinthiens","2CO":"2 Corinthiens","GAL":"Galates","EPH":"Éphésiens","PHP":"Philippiens","COL":"Colossiens","1TH":"1 Thessaloniciens","2TH":"2 Thessaloniciens","1TI":"1 Timothée","2TI":"2 Timothée","TIT":"Tite","PHM":"Philémon","HEB":"Hébreux","JAS":"Jacques","1PE":"1 Pierre","2PE":"2 Pierre","1JN":"1 Jean","2JN":"2 Jean","3JN":"3 Jean","JUD":"Jude","REV":"Apocalypse"},"es":{"GEN":"Génesis","EXO":"Éxodo","LEV":"Levítico","NUM":"Números","DEU":"Deuteronomio","JOS":"Josué","JDG":"Jueces","RUT":"Rut","1SA":"1 Samuel","2SA":"2 Samuel","1KI":"1 Reyes","2KI":"2 Reyes","1CH":"1 Crónicas","2CH":"2 Crónicas","EZR":"Esdras","NEH":"Nehemías","EST":"Ester","JOB":"Job","PSA":"Salmos","PRO":"Proverbios","ECC":"Eclesiastés","SNG":"Cantares","ISA":"Isaías","JER":"Jeremías","LAM":"Lamentaciones","EZK":"Ezequiel","DAN":"Daniel","HOS":"Oseas","JOL":"Joel","AMO":"Amós","OBA":"Abdías","JON":"Jonás","MIC":"Miqueas","NAM":"Nahúm","HAB":"Habacuc","ZEP":"Sofonías","HAG":"Hageo","ZEC":"Zacarías","MAL":"Malaquías","1ES":"1 Esdras","2ES":"2 Esdras","TOB":"Tobías","JDT":"Judit","ESG":"Ester (griego)","WIS":"Sabiduría","SIR":"Eclesiástico","BAR":"Baruc","PRA":"Oración de Azarías","SUS":"Susana","BEL":"Bel y el dragón","PRM":"Oración de Manasés","1MA":"1 Macabeos","2MA":"2 Macabeos","MAT":"Mateo","MRK":"Marcos","LUK":"Lucas","JHN":"Juan","ACT":"Hechos","ROM":"Romanos","1CO":"1 Corintios","2CO":"2 Corintios","GAL":"Gálatas","EPH":"Efesios","PHP":"Filipenses","COL":"Colosenses","1TH":"1 Tesalonicenses","2TH":"2 Tesalonicenses","1TI":"1 Timoteo","2TI":"2 Timoteo","TIT":"Tito","PHM":"Filemón","HEB":"Hebreos","JAS":"Santiago","1PE":"1 Pedro","2PE":"2 Pedro","1JN":"1 Juan","2JN":"2 Juan","3JN":"3 Juan","JUD":"Judas","REV":"Apocalipsis"},"zh":{"GEN":"创世记","EXO":"出埃及记","LEV":"利未记","NUM":"民数记","DEU":"申命记","JOS":"约书亚记","JDG":"士师记","RUT":"路得记","1SA":"撒母耳记上","2SA":"撒母耳记下","1KI":"列王纪上","2KI":"列王纪下","1CH":"历代志上","2CH":"历代志下","EZR":"以斯拉记","NEH":"尼希米记","EST":"以斯帖记","JOB":"约伯记","PSA":"诗篇","PRO":"箴言","ECC":"传道书","SNG":"雅歌","ISA":"以赛亚书","JER":"耶利米书","LAM":"耶利米哀歌","EZK":"以西结书","DAN":"但以理书","HOS":"何西阿书","JOL":"约珥书","AMO":"阿摩司书","OBA":"俄巴底亚书","JON":"约拿书","MIC":"弥迦书","NAM":"那鸿书","HAB":"哈巴谷书","ZEP":"西番雅书","HAG":"哈该书","ZEC":"撒迦利亚书","MAL":"玛拉基书","1ES":"以斯德拉一书","2ES":"以斯德拉二书","TOB":"多俾亚传","JDT":"友弟德传","ESG":"以斯帖补编","WIS":"智慧篇","SIR":"德训篇","BAR":"巴路克","PRA":"亚撒利雅祷词","SUS":"苏撒拿传","BEL":"彼勒与大龙","PRM":"玛拿西祷词","1MA":"马加伯上","2MA":"马加伯下","MAT":"马太福音","MRK":"马可福音","LUK":"路加福音","JHN":"约翰福音","ACT":"使徒行传","ROM":"罗马书","1CO":"哥林多前书","2CO":"哥林多后书","GAL":"加拉太书","EPH":"以弗所书","PHP":"腓立比书","COL":"歌罗西书","1TH":"帖撒罗尼迦前书","2TH":"帖撒罗尼迦后书","1TI":"提摩太前书","2TI":"提摩太后书","TIT":"提多书","PHM":"腓利门书","HEB":"希伯来书","JAS":"雅各书","1PE":"彼得前书","2PE":"彼得后书","1JN":"约翰一书","2JN":"约翰二书","3JN":"约翰三书","JUD":"犹大书","REV":"启示录"},"hi":{"GEN":"उत्पत्ति","EXO":"निर्गमन","LEV":"लैव्यव्यवस्था","NUM":"गिनती","DEU":"व्यवस्थाविवरण","JOS":"यहोशू","JDG":"न्यायियों","RUT":"रूत","1SA":"1 शमूएल","2SA":"2 शमूएल","1KI":"1 राजाओं","2KI":"2 राजाओं","1CH":"1 इतिहास","2CH":"2 इतिहास","EZR":"एज्रा","NEH":"नहेम्याह","EST":"एस्तेर","JOB":"अय्यूब","PSA":"भजन संहिता","PRO":"नीतिवचन","ECC":"सभोपदेशक","SNG":"श्रेष्ठगीत","ISA":"यशायाह","JER":"यिर्मयाह","LAM":"विलापगीत","EZK":"यहेजकेल","DAN":"दानिय्येल","HOS":"होशे","JOL":"योएल","AMO":"आमोस","OBA":"ओबद्याह","JON":"योना","MIC":"मीका","NAM":"नहूम","HAB":"हबक्कूक","ZEP":"सपन्याह","HAG":"हाग्गै","ZEC":"जकर्याह","MAL":"मलाकी","1ES":"1 एस्द्रास","2ES":"2 एस्द्रास","TOB":"तोबीत","JDT":"यहूदीत","ESG":"एस्तेर (यूनानी)","WIS":"प्रज्ञा","SIR":"सिराख","BAR":"बारूक","PRA":"अजर्याह की प्रार्थना","SUS":"सूसन्ना","BEL":"बेल और अजगर","PRM":"मनश्शे की प्रार्थना","1MA":"1 मक्काबी","2MA":"2 मक्काबी","MAT":"मत्ती","MRK":"मरकुस","LUK":"लूका","JHN":"यूहन्ना","ACT":"प्रेरितों के काम","ROM":"रोमियों","1CO":"1 कुरिन्थियों","2CO":"2 कुरिन्थियों","GAL":"गलातियों","EPH":"इफिसियों","PHP":"फिलिप्पियों","COL":"कुलुस्सियों","1TH":"1 थिस्सलुनीकियों","2TH":"2 थिस्सलुनीकियों","1TI":"1 तीमुथियुस","2TI":"2 तीमुथियुस","TIT":"तीतुस","PHM":"फिलेमोन","HEB":"इब्रानियों","JAS":"याकूब","1PE":"1 पतरस","2PE":"2 पतरस","1JN":"1 यूहन्ना","2JN":"2 यूहन्ना","3JN":"3 यूहन्ना","JUD":"यहूदा","REV":"प्रकाशितवाक्य"},"tl":{"GEN":"Genesis","EXO":"Exodo","LEV":"Levitico","NUM":"Mga Bilang","DEU":"Deuteronomio","JOS":"Josue","JDG":"Mga Hukom","RUT":"Ruth","1SA":"1 Samuel","2SA":"2 Samuel","1KI":"1 Mga Hari","2KI":"2 Mga Hari","1CH":"1 Mga Cronica","2CH":"2 Mga Cronica","EZR":"Ezra","NEH":"Nehemias","EST":"Ester","JOB":"Job","PSA":"Mga Awit","PRO":"Mga Kawikaan","ECC":"Mangangaral","SNG":"Awit ni Solomon","ISA":"Isaias","JER":"Jeremias","LAM":"Mga Panaghoy","EZK":"Ezekiel","DAN":"Daniel","HOS":"Oseas","JOL":"Joel","AMO":"Amos","OBA":"Obadias","JON":"Jonas","MIC":"Mikas","NAM":"Nahum","HAB":"Habakuk","ZEP":"Zefanias","HAG":"Hagai","ZEC":"Zacarias","MAL":"Malakias","1ES":"1 Esdras","2ES":"2 Esdras","TOB":"Tobit","JDT":"Judit","ESG":"Ester (Griego)","WIS":"Karunungan","SIR":"Sirac","BAR":"Baruc","PRA":"Panalangin ni Azarias","SUS":"Susana","BEL":"Bel at ang Dragon","PRM":"Panalangin ni Manases","1MA":"1 Macabeo","2MA":"2 Macabeo","MAT":"Mateo","MRK":"Marcos","LUK":"Lucas","JHN":"Juan","ACT":"Mga Gawa","ROM":"Roma","1CO":"1 Corinto","2CO":"2 Corinto","GAL":"Galacia","EPH":"Efeso","PHP":"Filipos","COL":"Colosas","1TH":"1 Tesalonica","2TH":"2 Tesalonica","1TI":"1 Timoteo","2TI":"2 Timoteo","TIT":"Tito","PHM":"Filemon","HEB":"Hebreo","JAS":"Santiago","1PE":"1 Pedro","2PE":"2 Pedro","1JN":"1 Juan","2JN":"2 Juan","3JN":"3 Juan","JUD":"Judas","REV":"Pahayag"},"ru":{"GEN":"Бытие","EXO":"Исход","LEV":"Левит","NUM":"Числа","DEU":"Второзаконие","JOS":"Иисус Навин","JDG":"Судьи","RUT":"Руфь","1SA":"1 Царств","2SA":"2 Царств","1KI":"3 Царств","2KI":"4 Царств","1CH":"1 Паралипоменон","2CH":"2 Паралипоменон","EZR":"Ездра","NEH":"Неемия","EST":"Есфирь","JOB":"Иов","PSA":"Псалтирь","PRO":"Притчи","ECC":"Екклесиаст","SNG":"Песнь песней","ISA":"Исаия","JER":"Иеремия","LAM":"Плач Иеремии","EZK":"Иезекииль","DAN":"Даниил","HOS":"Осия","JOL":"Иоиль","AMO":"Амос","OBA":"Авдий","JON":"Иона","MIC":"Михей","NAM":"Наум","HAB":"Аввакум","ZEP":"Софония","HAG":"Аггей","ZEC":"Захария","MAL":"Малахия","1ES":"2 Ездры","2ES":"3 Ездры","TOB":"Товит","JDT":"Иудифь","ESG":"Есфирь (греческий текст)","WIS":"Премудрость Соломона","SIR":"Премудрость Иисуса, сына Сирахова","BAR":"Варух","PRA":"Молитва Азарии","SUS":"Сусанна","BEL":"Вил и дракон","PRM":"Молитва Манассии","1MA":"1 Маккавейская","2MA":"2 Маккавейская","MAT":"От Матфея","MRK":"От Марка","LUK":"От Луки","JHN":"От Иоанна","ACT":"Деяния","ROM":"Римлянам","1CO":"1 Коринфянам","2CO":"2 Коринфянам","GAL":"Галатам","EPH":"Ефесянам","PHP":"Филиппийцам","COL":"Колоссянам","1TH":"1 Фессалоникийцам","2TH":"2 Фессалоникийцам","1TI":"1 Тимофею","2TI":"2 Тимофею","TIT":"Титу","PHM":"Филимону","HEB":"Евреям","JAS":"Иакова","1PE":"1 Петра","2PE":"2 Петра","1JN":"1 Иоанна","2JN":"2 Иоанна","3JN":"3 Иоанна","JUD":"Иуды","REV":"Откровение"},"el":{"GEN":"Γένεσις","EXO":"Έξοδος","LEV":"Λευιτικόν","NUM":"Αριθμοί","DEU":"Δευτερονόμιον","JOS":"Ιησούς του Ναυή","JDG":"Κριταί","RUT":"Ρουθ","1SA":"Α΄ Βασιλειών","2SA":"Β΄ Βασιλειών","1KI":"Γ΄ Βασιλειών","2KI":"Δ΄ Βασιλειών","1CH":"Α΄ Παραλειπομένων","2CH":"Β΄ Παραλειπομένων","EZR":"Έσδρας","NEH":"Νεεμίας","EST":"Εσθήρ","JOB":"Ιώβ","PSA":"Ψαλμοί","PRO":"Παροιμίαι","ECC":"Εκκλησιαστής","SNG":"Άσμα Ασμάτων","ISA":"Ησαΐας","JER":"Ιερεμίας","LAM":"Θρήνοι","EZK":"Ιεζεκιήλ","DAN":"Δανιήλ","HOS":"Ωσηέ","JOL":"Ιωήλ","AMO":"Αμώς","OBA":"Αβδιού","JON":"Ιωνάς","MIC":"Μιχαίας","NAM":"Ναούμ","HAB":"Αββακούμ","ZEP":"Σοφονίας","HAG":"Αγγαίος","ZEC":"Ζαχαρίας","MAL":"Μαλαχίας","1ES":"Α΄ Έσδρας","2ES":"Δ΄ Έσδρας","TOB":"Τωβίτ","JDT":"Ιουδίθ","ESG":"Εσθήρ (ελληνικό κείμενο)","WIS":"Σοφία Σολομώντος","SIR":"Σοφία Σειράχ","BAR":"Βαρούχ","PRA":"Προσευχή Αζαρίου","SUS":"Σουσάννα","BEL":"Βηλ και Δράκων","PRM":"Προσευχή Μανασσή","1MA":"Α΄ Μακκαβαίων","2MA":"Β΄ Μακκαβαίων","MAT":"Κατά Ματθαίον","MRK":"Κατά Μάρκον","LUK":"Κατά Λουκάν","JHN":"Κατά Ιωάννην","ACT":"Πράξεις","ROM":"Προς Ρωμαίους","1CO":"Α΄ Προς Κορινθίους","2CO":"Β΄ Προς Κορινθίους","GAL":"Προς Γαλάτας","EPH":"Προς Εφεσίους","PHP":"Προς Φιλιππησίους","COL":"Προς Κολοσσαείς","1TH":"Α΄ Προς Θεσσαλονικείς","2TH":"Β΄ Προς Θεσσαλονικείς","1TI":"Α΄ Προς Τιμόθεον","2TI":"Β΄ Προς Τιμόθεον","TIT":"Προς Τίτον","PHM":"Προς Φιλήμονα","HEB":"Προς Εβραίους","JAS":"Ιακώβου","1PE":"Α΄ Πέτρου","2PE":"Β΄ Πέτρου","1JN":"Α΄ Ιωάννου","2JN":"Β΄ Ιωάννου","3JN":"Γ΄ Ιωάννου","JUD":"Ιούδα","REV":"Αποκάλυψη"},"de":{"GEN":"Genesis","EXO":"Exodus","LEV":"Levitikus","NUM":"Numeri","DEU":"Deuteronomium","JOS":"Josua","JDG":"Richter","RUT":"Rut","1SA":"1. Samuel","2SA":"2. Samuel","1KI":"1. Könige","2KI":"2. Könige","1CH":"1. Chronik","2CH":"2. Chronik","EZR":"Esra","NEH":"Nehemia","EST":"Ester","JOB":"Hiob","PSA":"Psalmen","PRO":"Sprüche","ECC":"Prediger","SNG":"Hoheslied","ISA":"Jesaja","JER":"Jeremia","LAM":"Klagelieder","EZK":"Hesekiel","DAN":"Daniel","HOS":"Hosea","JOL":"Joel","AMO":"Amos","OBA":"Obadja","JON":"Jona","MIC":"Micha","NAM":"Nahum","HAB":"Habakuk","ZEP":"Zefanja","HAG":"Haggai","ZEC":"Sacharja","MAL":"Maleachi","1ES":"1. Esra","2ES":"2. Esra","TOB":"Tobit","JDT":"Judit","ESG":"Ester (griechisch)","WIS":"Weisheit","SIR":"Jesus Sirach","BAR":"Baruch","PRA":"Gebet des Asarja","SUS":"Susanna","BEL":"Bel und der Drache","PRM":"Gebet Manasses","1MA":"1. Makkabäer","2MA":"2. Makkabäer","MAT":"Matthäus","MRK":"Markus","LUK":"Lukas","JHN":"Johannes","ACT":"Apostelgeschichte","ROM":"Römer","1CO":"1. Korinther","2CO":"2. Korinther","GAL":"Galater","EPH":"Epheser","PHP":"Philipper","COL":"Kolosser","1TH":"1. Thessalonicher","2TH":"2. Thessalonicher","1TI":"1. Timotheus","2TI":"2. Timotheus","TIT":"Titus","PHM":"Philemon","HEB":"Hebräer","JAS":"Jakobus","1PE":"1. Petrus","2PE":"2. Petrus","1JN":"1. Johannes","2JN":"2. Johannes","3JN":"3. Johannes","JUD":"Judas","REV":"Offenbarung"}, "pt": { "GEN": "Gênesis", "EXO": "Êxodo", "LEV": "Levítico", "NUM": "Números", "DEU": "Deuteronômio", "JOS": "Josué", "JDG": "Juízes", "RUT": "Rute", "1SA": "1 Samuel", "2SA": "2 Samuel", "1KI": "1 Reis", "2KI": "2 Reis", "1CH": "1 Crônicas", "2CH": "2 Crônicas", "EZR": "Esdras", "NEH": "Neemias", "EST": "Ester", "JOB": "Jó", "PSA": "Salmos", "PRO": "Provérbios", "ECC": "Eclesiastes", "SNG": "Cântico dos Cânticos", "ISA": "Isaías", "JER": "Jeremias", "LAM": "Lamentações", "EZK": "Ezequiel", "DAN": "Daniel", "HOS": "Oseias", "JOL": "Joel", "AMO": "Amós", "OBA": "Obadias", "JON": "Jonas", "MIC": "Miqueias", "NAM": "Naum", "HAB": "Habacuque", "ZEP": "Sofonias", "HAG": "Ageu", "ZEC": "Zacarias", "MAL": "Malaquias", "1ES": "1 Esdras", "2ES": "2 Esdras", "TOB": "Tobias", "JDT": "Judite", "ESG": "Ester (grego)", "WIS": "Sabedoria", "SIR": "Sirácida", "BAR": "Baruque", "PRA": "Oração de Azarias", "SUS": "Susana", "BEL": "Bel e o Dragão", "PRM": "Oração de Manassés", "1MA": "1 Macabeus", "2MA": "2 Macabeus", "MAT": "Mateus", "MRK": "Marcos", "LUK": "Lucas", "JHN": "João", "ACT": "Atos", "ROM": "Romanos", "1CO": "1 Coríntios", "2CO": "2 Coríntios", "GAL": "Gálatas", "EPH": "Efésios", "PHP": "Filipenses", "COL": "Colossenses", "1TH": "1 Tessalonicenses", "2TH": "2 Tessalonicenses", "1TI": "1 Timóteo", "2TI": "2 Timóteo", "TIT": "Tito", "PHM": "Filemom", "HEB": "Hebreus", "JAS": "Tiago", "1PE": "1 Pedro", "2PE": "2 Pedro", "1JN": "1 João", "2JN": "2 João", "3JN": "3 João", "JUD": "Judas", "REV": "Apocalipse" }, "nl": {"GEN": "Genesis", "EXO": "Exodus", "LEV": "Leviticus", "NUM": "Numeri", "DEU": "Deuteronomium", "JOS": "Jozua", "JDG": "Richteren", "RUT": "Ruth", "1SA": "1 Samuel", "2SA": "2 Samuel", "1KI": "1 Koningen", "2KI": "2 Koningen", "1CH": "1 Kronieken", "2CH": "2 Kronieken", "EZR": "Ezra", "NEH": "Nehemia", "EST": "Esther", "JOB": "Job", "PSA": "Psalmen", "PRO": "Spreuken", "ECC": "Prediker", "SNG": "Hooglied", "ISA": "Jesaja", "JER": "Jeremia", "LAM": "Klaagliederen", "EZK": "Ezechiël", "DAN": "Daniël", "HOS": "Hosea", "JOL": "Joël", "AMO": "Amos", "OBA": "Obadja", "JON": "Jona", "MIC": "Micha", "NAM": "Nahum", "HAB": "Habakuk", "ZEP": "Zefanja", "HAG": "Haggaï", "ZEC": "Zacharia", "MAL": "Maleachi", "1ES": "1 Ezra (Grieks)", "2ES": "2 Ezra", "TOB": "Tobit", "JDT": "Judith", "ESG": "Esther (Grieks)", "WIS": "Wijsheid", "SIR": "Jezus Sirach", "BAR": "Baruch", "PRA": "Gebed van Azarja", "SUS": "Susanna", "BEL": "Bel en de draak", "PRM": "Gebed van Manasse", "1MA": "1 Makkabeeën", "2MA": "2 Makkabeeën", "MAT": "Mattheüs", "MRK": "Markus", "LUK": "Lukas", "JHN": "Johannes", "ACT": "Handelingen", "ROM": "Romeinen", "1CO": "1 Korinthe", "2CO": "2 Korinthe", "GAL": "Galaten", "EPH": "Efeze", "PHP": "Filippenzen", "COL": "Kolossenzen", "1TH": "1 Thessalonicenzen", "2TH": "2 Thessalonicenzen", "1TI": "1 Timotheüs", "2TI": "2 Timotheüs", "TIT": "Titus", "PHM": "Filemon", "HEB": "Hebreeën", "JAS": "Jakobus", "1PE": "1 Petrus", "2PE": "2 Petrus", "1JN": "1 Johannes", "2JN": "2 Johannes", "3JN": "3 Johannes", "JUD": "Judas", "REV": "Openbaring"}, "pl": {"GEN": "Księga Rodzaju", "EXO": "Księga Wyjścia", "LEV": "Księga Kapłańska", "NUM": "Księga Liczb", "DEU": "Księga Powtórzonego Prawa", "JOS": "Księga Jozuego", "JDG": "Księga Sędziów", "RUT": "Księga Rut", "1SA": "1 Samuela", "2SA": "2 Samuela", "1KI": "1 Królewska", "2KI": "2 Królewska", "1CH": "1 Kronik", "2CH": "2 Kronik", "EZR": "Ezdrasza", "NEH": "Nehemiasza", "EST": "Estery", "JOB": "Hioba", "PSA": "Psalmy", "PRO": "Przypowieści", "ECC": "Kaznodziei", "SNG": "Pieśń nad Pieśniami", "ISA": "Izajasza", "JER": "Jeremiasza", "LAM": "Lamentacje", "EZK": "Ezechiela", "DAN": "Daniela", "HOS": "Ozeasza", "JOL": "Joela", "AMO": "Amosa", "OBA": "Abdiasza", "JON": "Jonasza", "MIC": "Micheasza", "NAM": "Nahuma", "HAB": "Habakuka", "ZEP": "Sofoniasza", "HAG": "Aggeusza", "ZEC": "Zachariasza", "MAL": "Malachiasza", "1ES": "1 Ezdrasza (grecka)", "2ES": "2 Ezdrasza", "TOB": "Tobiasza", "JDT": "Judyty", "ESG": "Estera (grecka)", "WIS": "Mądrości", "SIR": "Mądrość Syracha", "BAR": "Barucha", "PRA": "Modlitwa Azariasza", "SUS": "Zuzanna", "BEL": "Bel i smok", "PRM": "Modlitwa Manassesa", "1MA": "1 Machabejska", "2MA": "2 Machabejska", "MAT": "Mateusza", "MRK": "Marka", "LUK": "Łukasza", "JHN": "Jana", "ACT": "Dzieje Apostolskie", "ROM": "Rzymian", "1CO": "1 Koryntian", "2CO": "2 Koryntian", "GAL": "Galacjan", "EPH": "Efezjan", "PHP": "Filipian", "COL": "Kolosan", "1TH": "1 Tesaloniczan", "2TH": "2 Tesaloniczan", "1TI": "1 Tymoteusza", "2TI": "2 Tymoteusza", "TIT": "Tytusa", "PHM": "Filemona", "HEB": "Hebrajczyków", "JAS": "Jakuba", "1PE": "1 Piotra", "2PE": "2 Piotra", "1JN": "1 Jana", "2JN": "2 Jana", "3JN": "3 Jana", "JUD": "Judy", "REV": "Objawienie"}};
  window.KJTB_UI_BOOKS = AR ? window.KJTB_AR_BOOKS : (BOOKS_I18N[lang] || null);
  /* 4.153.0: German writes a reference as "1. Könige 14,25": chapter and verse with a comma */
  window.KJTB_CV = lang === 'de' ? ',' : ':';
  var D = (AR ? window.KJTB_I18N_AR : (window.KJTB_I18N && window.KJTB_I18N[lang])) || null, TPL = {};
  if (D && D.__patterns) TPL = D.__patterns;
  var VERSES = {"All scripture is God-breathed and is profitable for teaching, for reproof, for correction, and for training in righteousness that the man of God may be complete, equipped for every good work.":["2TI",3,16,17],"Thy word is a lamp unto my feet, and a light unto my path.": ["PSA", 119, 105, 105], "But his delight is in the law of the LORD; and in his law doth he meditate day and night.": ["PSA", 1, 2, 2], "How sweet are thy words unto my taste! yea, sweeter than honey to my mouth!": ["PSA", 119, 103, 103], "Thy word have I hid in mine heart, that I might not sin against thee.": ["PSA", 119, 11, 11], "The law of the LORD is perfect, converting the soul.": ["PSA", 19, 7, 7], "For whatsoever things were written aforetime were written for our learning.": ["ROM", 15, 4, 4], "Let every thing that hath breath praise the LORD.": ["PSA", 150, 6, 6], "The fear of the LORD is the beginning of wisdom.": ["PRO", 9, 10, 10], "Surely the Lord GOD will do nothing, but he revealeth his secret unto his servants the prophets.": ["AMO", 3, 7, 7], "For she is the brightness of the everlasting light, the unspotted mirror of the power of God, and the image of his goodness.": ["WIS", 7, 26, 26], "But these are written, that ye might believe that Jesus is the Christ, the Son of God.": ["JHN", 20, 31, 31], "But ye shall receive power, after that the Holy Ghost is come upon you.": ["ACT", 1, 8, 8], "I have fought a good fight, I have finished my course, I have kept the faith.": ["2TI", 4, 7, 7], "Beloved, let us love one another: for love is of God.": ["1JN", 4, 7, 7], "Even so, come, Lord Jesus.": ["REV", 22, 20, 20], "The grass withereth, the flower fadeth: but the word of our God shall stand for ever.": ["ISA", 40, 8, 8], "His compassions fail not. They are new every morning.": ["LAM", 3, 22, 23], "Man shall not live by bread alone, but by every word that proceedeth out of the mouth of God.": ["MAT", 4, 4, 4], "I press toward the mark for the prize of the high calling of God in Christ Jesus.": ["PHP", 3, 14, 14], "And beginning at Moses and all the prophets, he expounded unto them in all the scriptures the things concerning himself.": ["LUK", 24, 27, 27], "For the word of God is quick, and powerful, and sharper than any twoedged sword.": ["HEB", 4, 12, 12]};

  /* ---------- translating one piece of text ---------- */
  var PRE = /^((?:[\u2190-\u21FF\u2300-\u23FF\u2460-\u27BF\u2B00-\u2BFF\uFE0F\u200D\u2713\u2714\u2716\u2715]|\uD83C[\uDC00-\uDFFF]|\uD83D[\uDC00-\uDFFF]|\uD83E[\uDC00-\uDFFF]|\s)*)/;
  var SUF = /(\s*[\u2192\u2190\u2197])$/;
  function flip(s) { return s.replace(/\u2192/g, '\u0001').replace(/\u2190/g, '\u2192').replace(/\u0001/g, '\u2190'); }
  function plural(n, one, many) { return +n === 1 ? one : many; }
  var PATTERNS = [
    /* 3.9.4: Study Pads (before the general "Open ..." pattern) */
    [/^Open the Study Pad (.+)$/, '\u0627\u0641\u062a\u062d \u062f\u0641\u062a\u0631 \u0627\u0644\u062f\u0631\u0627\u0633\u0629 $1'],
    [/^(\d+) passages? \u00b7 (\d+) notes?$/, '\u0627\u0644\u0645\u0642\u0627\u0637\u0639: $1 \u00b7 \u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a: $2'],
    [/^Remove this passage from the Study Pad\? \(Its tag (.+) is removed; the bookmark stays\.\)$/, '\u0623\u062a\u0632\u064a\u0644 \u0647\u0630\u0627 \u0627\u0644\u0645\u0642\u0637\u0639 \u0645\u0646 \u062f\u0641\u062a\u0631 \u0627\u0644\u062f\u0631\u0627\u0633\u0629\u061f (\u064a\u064f\u0632\u0627\u0644 \u0648\u0633\u0645\u0647 $1\u061b \u0648\u062a\u0628\u0642\u0649 \u0627\u0644\u0639\u0644\u0627\u0645\u0629.)'],
    [/^(\d+) Study Pads with (\d+) text entries, (\d+) bookmarks with label colours\.$/, '$1 \u0645\u0646 \u062f\u0641\u0627\u062a\u0631 \u0627\u0644\u062f\u0631\u0627\u0633\u0629 \u0641\u064a\u0647\u0627 $2 \u0645\u0646 \u0627\u0644\u0646\u0635\u0648\u0635\u060c \u0648$3 \u0645\u0646 \u0627\u0644\u0639\u0644\u0627\u0645\u0627\u062a \u0628\u0623\u0644\u0648\u0627\u0646 \u0627\u0644\u062a\u0635\u0646\u064a\u0641\u0627\u062a.'],
    [/^(\d+) new bookmarks, (\d+) existing bookmarks gain tags, (\d+) unchanged, (\d+) unsupported\. (\d+) label names found\.$/, '$1 \u0639\u0644\u0627\u0645\u0629 \u062c\u062f\u064a\u062f\u0629\u060c \u0648$2 \u0639\u0644\u0627\u0645\u0629 \u0645\u0648\u062c\u0648\u062f\u0629 \u062a\u0643\u062a\u0633\u0628 \u0648\u0633\u0648\u0645\u064b\u0627\u060c \u0648$3 \u062f\u0648\u0646 \u062a\u063a\u064a\u064a\u0631\u060c \u0648$4 \u063a\u064a\u0631 \u0645\u062f\u0639\u0648\u0645\u0629. \u0648\u064f\u062c\u062f $5 \u0645\u0646 \u0623\u0633\u0645\u0627\u0621 \u0627\u0644\u062a\u0635\u0646\u064a\u0641\u0627\u062a.'],
    [/^(\d+) selected$/, function (m) { return m[1] + ' \u0645\u062d\u062f\u0651\u062f'; }],
    [/^(<1|\d+)% of the Holy Bible \u00b7 (\d+) of (\d+) chapters(?: \u00b7 \uD83D\uDD25 (\d+)-day streak)?$/, function (m) { return (m[1] === '<1' ? '\u0623\u0642\u0644 \u0645\u0646 1' : m[1]) + '% \u0645\u0646 \u0627\u0644\u0643\u062a\u0627\u0628 \u0627\u0644\u0645\u0642\u062f\u0633 \u00b7 ' + m[2] + ' \u0645\u0646 ' + m[3] + ' \u0623\u0635\u062d\u0627\u062d\u064b\u0627' + (m[4] ? ' \u00b7 \uD83D\uDD25 ' + m[4] + ' ' + plural(m[4], '\u064a\u0648\u0645 \u0645\u062a\u062a\u0627\u0644\u064d', '\u0623\u064a\u0627\u0645 \u0645\u062a\u062a\u0627\u0644\u064a\u0629') : ''); }],
    [/^(\d+) days \u00b7 (\d+) chapters(?: \u00b7 (\d+) already read)?$/, function (m) { return m[1] + ' \u064a\u0648\u0645\u064b\u0627 \u00b7 ' + m[2] + ' \u0623\u0635\u062d\u0627\u062d\u064b\u0627' + (m[3] ? ' \u00b7 ' + m[3] + ' \u0645\u0642\u0631\u0648\u0621\u0629 \u0645\u0633\u0628\u0642\u064b\u0627' : ''); }],
    [/^Verse (\d+)$/, '\u0627\u0644\u0622\u064a\u0629 $1'],
    [/^Chapter (\d+)$/, '\u0627\u0644\u0623\u0635\u062d\u0627\u062d $1'],
    [/^(.+) \u00b7 Chapter (\d+) of (\d+)$/, '$1 \u00b7 \u0627\u0644\u0623\u0635\u062d\u0627\u062d $2 \u0645\u0646 $3'],
    [/^Showing verses (\d+)\u2013(\d+)$/, '\u0639\u0631\u0636 \u0627\u0644\u0622\u064a\u0627\u062a $1\u2013$2'],
    [/^Showing (\d+):(\d+) to (\d+):(\d+)$/, '\u0639\u0631\u0636 \u0645\u0646 $1:$2 \u0625\u0644\u0649 $3:$4'],
    [/^Show chapter (\d+)$/, '\u0627\u0639\u0631\u0636 \u0627\u0644\u0623\u0635\u062d\u0627\u062d $1'],
    [/^Continue with (.+)$/, '\u062a\u0627\u0628\u0639 \u0645\u0639 $1'],
    [/^Next in my plan: (.+)$/, '\u0627\u0644\u062a\u0627\u0644\u064a \u0641\u064a \u062e\u0637\u062a\u064a: $1'],
    [/^Mark (.+) as read$/, '\u062d\u062f\u0651\u062f $1 \u0643\u0645\u0642\u0631\u0648\u0621'],
    [/^(.+) read(?: (\d+) times)? \u00b7 (.+)$/, function (m) { return m[1] + ' \u00b7 \u0642\u064f\u0631\u0626' + (m[2] ? ' ' + m[2] + ' \u0645\u0631\u0627\u062a' : '') + ' \u00b7 ' + m[3]; }],
    [/^(.+) \u00b7 day (\d+) of (\d+)$/, function (m) { return t(m[1]) + ' \u00b7 \u0627\u0644\u064a\u0648\u0645 ' + m[2] + ' \u0645\u0646 ' + m[3]; }],
    [/^(.+) \u00b7 (<1|\d+)%$/, function (m) { return t(m[1]) + ' \u00b7 ' + m[2] + '%'; }],
    [/^\((\d+) of (\d+)\)$/, '($1 \u0645\u0646 $2)'],
    [/^Show more \((\d+) remaining\)$/, '\u0627\u0639\u0631\u0636 \u0627\u0644\u0645\u0632\u064a\u062f ($1 \u0645\u062a\u0628\u0642\u064a\u0629)'],
    [/^Added (.+) \u00b7 Edited (.+)$/, '\u0623\u064f\u0636\u064a\u0641 $1 \u00b7 \u0639\u064f\u062f\u0651\u0644 $2'],
    [/^Open (.+)$/, '\u0627\u0641\u062a\u062d $1'], [/^Remove (.+)$/, '\u0623\u0632\u0644 $1'], [/^Select (.+)$/, '\u062d\u062f\u0651\u062f $1'], [/^Share (.+)$/, '\u0634\u0627\u0631\u0643 $1'],
    [/^Reached on (.+)$/, '\u0628\u0644\u063a\u062a\u0647\u0627 \u0641\u064a $1'],
    [/^(\d+) earlier chapters? still to read\. No worries: take them at your own pace\. God is patient with us\.$/, '$1 \u0645\u0646 \u0627\u0644\u0623\u0635\u062d\u0627\u062d\u0627\u062a \u0627\u0644\u0633\u0627\u0628\u0642\u0629 \u0644\u0645 \u062a\u064f\u0642\u0631\u0623 \u0628\u0639\u062f. \u0644\u0627 \u062a\u0642\u0644\u0642: \u0627\u0642\u0631\u0623\u0647\u0627 \u0639\u0644\u0649 \u0645\u0647\u0644\u0643. \u0627\u0644\u0644\u0647 \u0637\u0648\u064a\u0644 \u0627\u0644\u0623\u0646\u0627\u0629.'],
    [/^Begin: (.+)$/, function (m) { return '\u0627\u0628\u062f\u0623: ' + t(m[1]); }],
    [/^Chapter (\d+) is not available in this translation\.$/, '\u0627\u0644\u0623\u0635\u062d\u0627\u062d $1 \u063a\u064a\u0631 \u0645\u062a\u0648\u0641\u0631 \u0641\u064a \u0647\u0630\u0647 \u0627\u0644\u062a\u0631\u062c\u0645\u0629.'],
    [/^Verse (\d+) is not available in this chapter\.$/, '\u0627\u0644\u0622\u064a\u0629 $1 \u063a\u064a\u0631 \u0645\u062a\u0648\u0641\u0631\u0629 \u0641\u064a \u0647\u0630\u0627 \u0627\u0644\u0623\u0635\u062d\u0627\u062d.'],
    [/^Remove the bookmark for (.+)\?$/, '\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0639\u0644\u0627\u0645\u0629 \u0639\u0646 $1\u061f'],
    [/^Add the (\d+) chapters read on this device before you signed in to your reading journey\?$/, '\u0625\u0636\u0627\u0641\u0629 $1 \u0623\u0635\u062d\u0627\u062d\u064b\u0627 \u0642\u0631\u0623\u062a\u0647\u0627 \u0639\u0644\u0649 \u0647\u0630\u0627 \u0627\u0644\u062c\u0647\u0627\u0632 \u0642\u0628\u0644 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062f\u062e\u0648\u0644 \u0625\u0644\u0649 \u0631\u062d\u0644\u062a\u0643 \u0641\u064a \u0627\u0644\u0642\u0631\u0627\u0621\u0629\u061f'],
    [/^(.+): (\d+) chapters?$/, function (m) { return m[1] + ': ' + m[2] + ' ' + plural(m[2], '\u0623\u0635\u062d\u0627\u062d', '\u0623\u0635\u062d\u0627\u062d\u0627\u062a'); }],
    [/^AndBible import: (\d+) passages added, (\d+) existing bookmarks gained tags, (\d+) unchanged, (\d+) unsupported\.(?: (\d+) Study Pads imported\.)?$/, function (m) { return '\u0627\u0633\u062a\u064a\u0631\u0627\u062f AndBible: \u0623\u064f\u0636\u064a\u0641 ' + m[1] + ' \u0645\u0642\u0637\u0639\u060c \u0648\u0627\u0643\u062a\u0633\u0628\u062a ' + m[2] + ' \u0639\u0644\u0627\u0645\u0629 \u0645\u0648\u062c\u0648\u062f\u0629 \u0648\u0633\u0648\u0645\u064b\u0627\u060c \u0648' + m[3] + ' \u062f\u0648\u0646 \u062a\u063a\u064a\u064a\u0631\u060c \u0648' + m[4] + ' \u063a\u064a\u0631 \u0645\u062f\u0639\u0648\u0645\u0629.' + (m[5] ? ' \u0627\u0633\u062a\u064f\u0648\u0631\u062f ' + m[5] + ' \u062f\u0641\u062a\u0631 \u062f\u0631\u0627\u0633\u0629.' : ''); }],
    [/^KJT study import: (\d+) added, (\d+) updated, (\d+) unchanged, (\d+) unsupported\.(?: (\d+) Study Pads restored\.)?$/, function (m) { return '\u0627\u0633\u062a\u0639\u0627\u062f\u0629 \u062f\u0631\u0627\u0633\u0629 KJT: \u0623\u064f\u0636\u064a\u0641 ' + m[1] + '\u060c \u0648\u0639\u064f\u062f\u0651\u0650\u0644 ' + m[2] + '\u060c \u0648' + m[3] + ' \u062f\u0648\u0646 \u062a\u063a\u064a\u064a\u0631\u060c \u0648' + m[4] + ' \u063a\u064a\u0631 \u0645\u062f\u0639\u0648\u0645\u0629.' + (m[5] ? ' \u0627\u0633\u062a\u064f\u0639\u064a\u062f ' + m[5] + ' \u062f\u0641\u062a\u0631 \u062f\u0631\u0627\u0633\u0629.' : ''); }],
    [/^(\d+) new bookmarks, (\d+) existing bookmarks gain tags, (\d+) unchanged, (\d+) unsupported\. (\d+) label names found\.$/, function (m) { return m[1] + ' \u0639\u0644\u0627\u0645\u0629 \u062c\u062f\u064a\u062f\u0629\u060c \u0648' + m[2] + ' \u0639\u0644\u0627\u0645\u0629 \u0645\u0648\u062c\u0648\u062f\u0629 \u062a\u0643\u062a\u0633\u0628 \u0648\u0633\u0648\u0645\u064b\u0627\u060c \u0648' + m[3] + ' \u062f\u0648\u0646 \u062a\u063a\u064a\u064a\u0631\u060c \u0648' + m[4] + ' \u063a\u064a\u0631 \u0645\u062f\u0639\u0648\u0645\u0629. \u0648\u064f\u062c\u062f ' + m[5] + ' \u0627\u0633\u0645 \u062a\u0635\u0646\u064a\u0641.'; }],
    [/^(\d+) Study Pads with (\d+) text entries, (\d+) bookmarks with label colours\.$/, function (m) { return m[1] + ' \u062f\u0641\u062a\u0631 \u062f\u0631\u0627\u0633\u0629 \u0641\u064a\u0647\u0627 ' + m[2] + ' \u0645\u062f\u062e\u0644\u064b\u0627 \u0646\u0635\u064a\u064b\u0651\u0627\u060c \u0648' + m[3] + ' \u0639\u0644\u0627\u0645\u0629 \u0628\u0623\u0644\u0648\u0627\u0646 \u0627\u0644\u062a\u0635\u0646\u064a\u0641\u0627\u062a.'; }],
    [/^(\d+) passages imported to this device(?:, (\d+) skipped)?\.$/, function (m) { return '\u0627\u0633\u062a\u064f\u0648\u0631\u062f ' + m[1] + ' \u0645\u0642\u0637\u0639 \u0625\u0644\u0649 \u0647\u0630\u0627 \u0627\u0644\u062c\u0647\u0627\u0632' + (m[2] ? '\u060c \u0648\u062a\u064f\u062e\u0637\u0651\u064a ' + m[2] : '') + '.'; }],
    [/^Colour (#[0-9a-f]{6})$/, '\u0627\u0644\u0644\u0648\u0646 $1'],
    [/^Open the Study Pad #(.+)$/, '\u0627\u0641\u062a\u062d \u062f\u0641\u062a\u0631 \u0627\u0644\u062f\u0631\u0627\u0633\u0629 #$1'],
    [/^We sent a link and a 6-digit code to (.+)\. It can take up to 3 minutes to arrive\.$/, function (m) { return '\u0623\u0631\u0633\u0644\u0646\u0627 \u0631\u0627\u0628\u0637\u064b\u0627 \u0648\u0631\u0645\u0632\u064b\u0627 \u0645\u0646 6 \u0623\u0631\u0642\u0627\u0645 \u0625\u0644\u0649 ' + m[1] + '\u002e \u0642\u062f \u064a\u0633\u062a\u063a\u0631\u0642 \u0648\u0635\u0648\u0644\u0647 \u062d\u062a\u0649 3 \u062f\u0642\u0627\u0626\u0642.'; }],
    [/^Your email is now (.+)\.$/, function (m) { return '\u0628\u0631\u064a\u062f\u0643 \u0627\u0644\u0625\u0644\u0643\u062a\u0631\u0648\u0646\u064a \u0627\u0644\u0622\u0646 ' + m[1] + '.'; }],
    [/^Done! (\d+) chapters, (\d+) reading days and (\d+) bookmarks were added to your study\.$/, function (m) { return '\u062a\u0645! \u0623\u064f\u0636\u064a\u0641 \u0625\u0644\u0649 \u062f\u0631\u0627\u0633\u062a\u0643 ' + m[1] + ' \u0623\u0635\u062d\u0627\u062d \u0648' + m[2] + ' \u064a\u0648\u0645 \u0642\u0631\u0627\u0621\u0629 \u0648' + m[3] + ' \u0639\u0644\u0627\u0645\u0629.'; }],
    [/^Note for (.+)$/, '\u0645\u0644\u0627\u062d\u0638\u0629 \u0644\u0640 $1']
  ];
  function t(s) {
    if (!ON || !D || s == null) return s;
    var str = String(s); if (!/[A-Za-z]/.test(str)) return str;
    if (D[str]) return D[str];
    var lead = (str.match(/^\s*/) || [''])[0], trail = (str.match(/\s*$/) || [''])[0], core = str.trim();
    if (D[core]) return lead + D[core] + trail;
    var pre = (core.match(PRE) || ['', ''])[1], rest = core.slice(pre.length), sm = rest.match(SUF), suf = sm ? sm[1] : '';
    if (suf) rest = rest.slice(0, -suf.length);
    var out = translateCore(rest);
    if (out == null) { var sub = substitute(str); return sub; }
    return lead + (AR ? flip(pre) : pre) + out + (AR ? flip(suf) : suf) + trail;
  }
  /* translation names inside longer labels (e.g. "Genesis 2 \u00b7 SVD \u00b7 Arabic") */
  var SUBS = [['Ketab El Hayat (NAV) \u00b7 Arabic', '\u0643\u062a\u0627\u0628 \u0627\u0644\u062d\u064a\u0627\u0629'], ['SVD \u00b7 Arabic', '\u0633\u0645\u064a\u062b \u0648\u0641\u0627\u0646\u062f\u0627\u064a\u0643']];
  /* 3.9.7: language names after a translation's name ("CUV Simplified \u00b7 Chinese") in the page language, from the browser's own list */
  var LCODES = {English:'en',Arabic:'ar',French:'fr',Spanish:'es',Chinese:'zh',Hindi:'hi',Urdu:'ur',Korean:'ko',Farsi:'fa',Italian:'it',Russian:'ru',Japanese:'ja',Thai:'th',Filipino:'fil',Vietnamese:'vi',German:'de',Dutch:'nl',Portuguese:'pt',Romanian:'ro',Ukrainian:'uk',Czech:'cs',Croatian:'hr',Serbian:'sr',Swahili:'sw',Hebrew:'he',Greek:'el',Bengali:'bn',Nepali:'ne',Tamil:'ta',Kannada:'kn',Indonesian:'id',Turkish:'tr',Polish:'pl',Amharic:'am',Hausa:'ha'};
  var DN = null; try { DN = new Intl.DisplayNames([META.locale || lang], { type: 'language' }); } catch (e) {}
  function langName(en) { var c = LCODES[en]; if (!c || !DN) return en; try { return DN.of(c) || en; } catch (e) { return en; } }
  function substitute(str) {
    if (AR) SUBS.forEach(function (p) { if (str.indexOf(p[0]) >= 0) str = str.split(p[0]).join(p[1]); });
    return str.replace(/ \u00b7 (English|Arabic|French|Spanish|Chinese|Hindi|Urdu|Korean|Farsi|Italian|Russian|Japanese|Thai|Filipino|Vietnamese|German|Dutch|Portuguese|Romanian|Ukrainian|Czech|Croatian|Serbian|Swahili|Hebrew|Greek|Bengali|Nepali|Tamil|Kannada|Indonesian|Turkish|Polish|Amharic|Hausa)(?= |$|\))/g, function (m, en) { return ' \u00b7 ' + langName(en); });
  }
  /* 3.9.7: shared message shapes for French, Spanish, Chinese and Hindi */
  var SHAPES = [[/^Done! (\d+) chapters, (\d+) reading days and (\d+) bookmarks were added to your study\.$/,"pil_done"],[/^We sent a link and a 6-digit code to (.+)\. It can take up to 3 minutes to arrive\.$/,"echg_sent"],[/^Your email is now (.+)\.$/,"echg_done"],[/^Open the Study Pad #?(.+)$/,"open_pad"],[/^(\d+) passages? \u00b7 (\d+) notes?$/,"pad_counts"],[/^Remove this passage from the Study Pad\? \(Its tag (.+) is removed; the bookmark stays\.\)$/,"pad_remove_q"],[/^(\d+) Study Pads with (\d+) text entries, (\d+) bookmarks with label colours\.$/,"pads_found"],[/^(\d+) new bookmarks, (\d+) existing bookmarks gain tags, (\d+) unchanged, (\d+) unsupported\. (\d+) label names found\.$/,"ab_preview"],[/^(\d+) selected$/,"selected"],[/^(<1|\d+)% of the Holy Bible \u00b7 (\d+) of (\d+) chapters(?: \u00b7 \ud83d\udd25 (\d+)-day streak)?$/,"progress"],[/^(\d+) days \u00b7 (\d+) chapters(?: \u00b7 (\d+) already read)?$/,"plan_len"],[/^Verse (\d+)$/,"verse_n"],[/^Chapter (\d+)$/,"chapter_n"],[/^(.+) \u00b7 Chapter (\d+) of (\d+)$/,"chap_of"],[/^Showing verses (\d+)\u2013(\d+)$/,"showing_verses"],[/^Showing (\d+):(\d+) to (\d+):(\d+)$/,"showing_range"],[/^Show chapter (\d+)$/,"show_chapter"],[/^Continue with (.+)$/,"continue_with"],[/^Next in my plan: (.+)$/,"next_in_plan"],[/^Mark (.+) as read$/,"mark_read"],[/^(.+) read(?: (\d+) times)? \u00b7 (.+)$/,"read_times"],[/^(.+) \u00b7 day (\d+) of (\d+)$/,"day_of"],[/^(.+) \u00b7 (<1|\d+)%$/,"pct"],[/^\((\d+) of (\d+)\)$/,"n_of"],[/^Show more \((\d+) remaining\)$/,"show_more"],[/^Added (.+) \u00b7 Edited (.+)$/,"added_edited"],[/^Reached on (.+)$/,"reached"],[/^(\d+) earlier chapters? still to read\. No worries: take them at your own pace\. God is patient with us\.$/,"earlier"],[/^Begin: (.+)$/,"begin"],[/^Chapter (\d+) is not available in this translation\.$/,"chap_unavail"],[/^Verse (\d+) is not available in this chapter\.$/,"verse_unavail"],[/^Remove the bookmark for (.+)\?$/,"remove_bm_q"],[/^Add the (\d+) chapters read on this device before you signed in to your reading journey\?$/,"guest_chapters_q"],[/^AndBible import: (\d+) passages added, (\d+) existing bookmarks gained tags, (\d+) unchanged, (\d+) unsupported\.(?: (\d+) Study Pads imported\.)?$/,"ab_result"],[/^KJT study import: (\d+) added, (\d+) updated, (\d+) unchanged, (\d+) unsupported\.(?: (\d+) Study Pads restored\.)?$/,"json_result"],[/^(\d+) passages imported to this device(?:, (\d+) skipped)?\.$/,"guest_restore"],[/^Colour (#[0-9a-f]{6})$/,"colour"],[/^Note for (.+)$/,"note_for"],[/^Open (.+)$/,"open"],[/^Remove (.+)$/,"remove"],[/^Select (.+)$/,"select"],[/^Share (.+)$/,"share"],[/^(.+): (\d+) chapters?$/,"cal_title"]];
  function fill(tpl, m) {
    tpl = tpl.replace(/\[([^\[\]]*)\]/g, function (all, inner) { var need = inner.match(/\{t?(\d)\}/g) || []; for (var i = 0; i < need.length; i++) { var g = +need[i].replace(/\D/g, ''); if (!m[g]) return ''; } return inner; });
    return tpl.replace(/\{t(\d)\}/g, function (a, g) { return t(m[+g] || ''); }).replace(/\{(\d)\}/g, function (a, g) { return m[+g] == null ? '' : (m[+g] === '<1' ? (TPL.lt1 || '<1') : m[+g]); });
  }
  function translateCore(s) {
    if (!AR) {
      if (D[s]) return D[s];
      if (/ \u00b7 [A-Z][a-z]+(?: |$|\))/.test(s)) { var sb = substitute(s); if (sb !== s) return sb; }
      var qq = s.match(/^\u201c(.+)\u201d$/); if (qq && D[qq[1]]) return '\u201c' + D[qq[1]] + '\u201d';
      for (var k = 0; k < SHAPES.length; k++) { var mm = s.match(SHAPES[k][0]); if (mm && TPL[SHAPES[k][1]]) return fill(TPL[SHAPES[k][1]], mm); }
      return null;
    }
    if (D[s]) return D[s];
    var q = s.match(/^\u201c(.+)\u201d$/); if (q && D[q[1]]) return '\u00ab' + D[q[1]] + '\u00bb';
    for (var i = 0; i < PATTERNS.length; i++) {
      var m = s.match(PATTERNS[i][0]); if (!m) continue;
      var r = PATTERNS[i][1]; return typeof r === 'function' ? r(m) : s.replace(PATTERNS[i][0], r);
    }
    return null;
  }
  window.KJTB_T = t;

  /* ---------- verses quoted by the Reading Journey, from the Arabic Bible ---------- */
  var verseCache = {};
  /* 4.13.0: the Greek and Russian Bibles number the Psalms (and a few chapters) as the Septuagint does;
     the site's references are King James numbers, so they are turned into that Bible's own numbers. */
  var VMURL = ((document.currentScript && document.currentScript.src) || '').replace(/assets\/i18n\.js.*$/, 'data/versification.json'), VMP = null, VMT = null;
  function vmTable() { if (!META || !META.vers || !VMURL) return Promise.resolve(null); return VMP || (VMP = fetch(VMURL).then(function (r) { return r.json(); }).then(function (j) { return (VMT = j[META.vers] || null); }).catch(function () { return null; })); }
  function mapv(code, c, v) { if (VMT) for (var i = 0; i < VMT.length; i++) { var r = VMT[i]; if (r[0] === code && r[1] === c && v >= r[2] && v <= r[3]) return [r[4], r[5] + v - r[2]]; } return [c, v]; }
  function arabicRef(v) {
    var a = mapv(v[0], v[1], v[2]), z = mapv(v[0], v[1], v[3]);
    return ((window.KJTB_UI_BOOKS || {})[v[0]] || v[0]) + ' ' + a[0] + (window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':')) + a[1] + (v[3] > v[2] ? '\u2013' + (z[0] !== a[0] ? z[0] + (window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':')) : '') + z[1] : '');
  }
  function arabicVerse(v) {
    var k = v.join('|'); if (verseCache[k]) return verseCache[k];
    var ajax = (window.KJTB && KJTB.ajax) || (window.KJTB_READING && KJTB_READING.ajax); if (!ajax) return Promise.resolve(null);
    return (verseCache[k] = vmTable().then(function () {
      var a = mapv(v[0], v[1], v[2]), z = mapv(v[0], v[1], v[3]);
      var u = new URL(ajax); u.search = new URLSearchParams({ action: 'kjtb_data', op: 'chapter', tr: META.bible, book: v[0], chapter: a[0] });
      return fetch(u, { credentials: 'same-origin' }).then(function (r) { return r.json(); }).then(function (j) {
        var last = z[0] === a[0] ? z[1] : 999;
        var rows = (j && j.data) || [], text = rows.filter(function (r) { return +r.verse >= a[1] && +r.verse <= last; }).map(function (r) { return String(r.text).trim(); }).join(' ');
        return text || null;
      });
    }).catch(function () { return null; }));
  }
  var QO = (lang === 'zh' || lang === 'hi' || lang === 'tl') ? '\u201c' : '\u00ab', QC = (lang === 'zh' || lang === 'hi' || lang === 'tl') ? '\u201d' : '\u00bb';
  function verseNode(node, english, ref) {
    var v = VERSES[english]; if (!v) return false;
    node.nodeValue = QO + '\u2026' + QC + ' ' + arabicRef(v);
    arabicVerse(v).then(function (text) { node.nodeValue = QO + (text || english) + QC + ' ' + arabicRef(v); });
    return true;
  }


  /* English book names -> codes (for links such as #/p/kjva/2%20Timothy/3/16-17) */
  var EN_CODES = {"genesis": "GEN", "exodus": "EXO", "leviticus": "LEV", "numbers": "NUM", "deuteronomy": "DEU", "joshua": "JOS", "judges": "JDG", "ruth": "RUT", "1samuel": "1SA", "2samuel": "2SA", "1kings": "1KI", "2kings": "2KI", "1chronicles": "1CH", "2chronicles": "2CH", "ezra": "EZR", "nehemiah": "NEH", "esther": "EST", "job": "JOB", "psalms": "PSA", "proverbs": "PRO", "ecclesiastes": "ECC", "songofsolomon": "SNG", "isaiah": "ISA", "jeremiah": "JER", "lamentations": "LAM", "ezekiel": "EZK", "daniel": "DAN", "hosea": "HOS", "joel": "JOL", "amos": "AMO", "obadiah": "OBA", "jonah": "JON", "micah": "MIC", "nahum": "NAM", "habakkuk": "HAB", "zephaniah": "ZEP", "haggai": "HAG", "zechariah": "ZEC", "malachi": "MAL", "1esdras": "1ES", "tobit": "TOB", "judith": "JDT", "esther(greek)": "ESG", "wisdomofsolomon": "WIS", "wisdomofsirach": "SIR", "baruch": "BAR", "prayerofazariah": "PRA", "susanna": "SUS", "belandthedragon": "BEL", "prayerofmanasseh": "PRM", "1maccabees": "1MA", "2maccabees": "2MA", "2esdras": "2ES", "matthew": "MAT", "mark": "MRK", "luke": "LUK", "john": "JHN", "acts": "ACT", "romans": "ROM", "1corinthians": "1CO", "2corinthians": "2CO", "galatians": "GAL", "ephesians": "EPH", "philippians": "PHP", "colossians": "COL", "1thessalonians": "1TH", "2thessalonians": "2TH", "1timothy": "1TI", "2timothy": "2TI", "titus": "TIT", "philemon": "PHM", "hebrews": "HEB", "james": "JAS", "1peter": "1PE", "2peter": "2PE", "1john": "1JN", "2john": "2JN", "3john": "3JN", "jude": "JUD", "revelation": "REV", "psalm": "PSA", "songofsongs": "SNG", "revelations": "REV", "wisdom": "WIS", "sirach": "SIR", "ecclesiasticus": "SIR"};
  function codeOf(name) { var k = String(name || '').toLowerCase().replace(/\s+/g, ''); return EN_CODES[k] || ((window.KJTB_UI_BOOKS || window.KJTB_AR_BOOKS || {})[String(name).toUpperCase()] ? String(name).toUpperCase() : null); }
  function parseLink(href) {
    var m = String(href || '').match(/#\/(?:p|read)\/[^/]+\/([^/]+)\/(\d+)(?:\/(\d+)(?:[-\u2013](?:(\d+):)?(\d+))?)?/); if (!m) return null;
    var code = codeOf(decodeURIComponent(m[1])); if (!code) return null;
    var c = +m[2], v1 = +(m[3] || 1), v2 = m[5] ? +m[5] : v1; if (m[4] && +m[4] !== c) v2 = v1;
    return [code, c, v1, Math.max(v1, v2)];
  }
  /* A verse quotation in the hero is identified by its passage link and shown from the Arabic Bible. */
  var OPEN_IN_READER = { fr: 'Ouvrir %s dans le lecteur biblique', de: '%s im Bibelleser \u00f6ffnen', pt: 'Abrir %s no leitor da Bíblia', nl: 'Open %s in de Bijbellezer', pl: 'Otwórz %s w czytniku Biblii', es: 'Abrir %s en el lector b\u00edblico', ar: '\u0627\u0641\u062a\u062d %s \u0641\u064a \u0642\u0627\u0631\u0626 \u0627\u0644\u0643\u062a\u0627\u0628 \u0627\u0644\u0645\u0642\u062f\u0633', zh: '\u5728\u5723\u7ecf\u9605\u8bfb\u5668\u4e2d\u6253\u5f00 %s', hi: '%s \u0915\u094b \u092c\u093e\u0907\u092c\u093f\u0932 \u0930\u0940\u0921\u0930 \u092e\u0947\u0902 \u0916\u094b\u0932\u0947\u0902', tl: 'Buksan ang %s sa Bible reader', ru: 'Открыть %s в режиме чтения Библии', el: 'Άνοιγμα του χωρίου %s στον αναγνώστη της Αγίας Γραφής' };
  function heroVerses(hero) {
    [].slice.call(hero.querySelectorAll('a[href*="#/p/"],a[href*="#/read/"]')).forEach(function (a) {
      var v = parseLink(a.getAttribute('href')); if (!v) return;
      var ref = arabicRef(v), w = document.createTreeWalker(a, NodeFilter.SHOW_TEXT), n, done = false;
      while ((n = w.nextNode())) { if (!done && /[A-Za-z0-9]/.test(n.nodeValue)) { n.nodeValue = ref; done = true; } else if (/[A-Za-z]/.test(n.nodeValue)) n.nodeValue = ''; }
      a.setAttribute('title', (OPEN_IN_READER[lang] || 'Open %s in the Bible reader').replace('%s', ref)); /* 4.9.16: in the page's language (was Arabic on every page) */
      /* the quotation: the nearest text before the link that is wrapped in quotation marks */
      var box = a.parentElement, quote = null;
      for (var k = 0; k < 3 && box && !quote; k++, box = box.parentElement) {
        var tw = document.createTreeWalker(box, NodeFilter.SHOW_TEXT), t;
        while ((t = tw.nextNode())) { var x = t.nodeValue.trim(); if (/^[\u201c"\u00ab]/.test(x) && x.length > 25 && !a.contains(t)) { quote = t; break; } }
      }
      if (quote) { quote.nodeValue = QO + '\u2026' + QC; arabicVerse(v).then(function (text) { if (text) quote.nodeValue = QO + text + QC; }); }
    });
  }
  /* For administrators: list any wording still in English on the Arabic page (visitors never see this). */
  var BRAND = /^(KJT|KJV|AndBible|JSON|CSV|Markdown|SVD|Knowing Jesus Today|KJT Study Companion:|KJT-[A-Z0-9-]+|A[\u2212+]|@?[A-Z]{2,4} \d+(:\d+)?.*)$/;
  function report(root, hero) {
    var keep = '#kjtb-reader p:not(.kjtb-range-note),#kjtb-results button,.kjtb-verse-preview,.kjtb-study-verse,.kjtb-study-note,.kjtb-note-line,.kjtb-chip,textarea,.kjtb-study-open,.kjtb-lang,script,style,code,option';
    var found = {};
    [root, hero, document.querySelector('nav[lang]')].forEach(function (zone) {
      if (!zone) return; var w = document.createTreeWalker(zone, NodeFilter.SHOW_TEXT), n;
      while ((n = w.nextNode())) { var x = n.nodeValue.trim(), bare = x.replace(/\b(KJT|KJV|AndBible|JSON|CSV|Markdown|SVD|Knowing Jesus Today)\b/g, ''); if (!x || !/[A-Za-z]{3}/.test(bare) || BRAND.test(x)) continue; var el = n.parentElement; if (!el || el.closest(keep) || el.offsetParent === null) continue; found[x] = 1; }
    });
    var list = Object.keys(found);
    try { localStorage.setItem('kjtb_i18n_missing', JSON.stringify(list)); } catch (e) {}
    if (!window.KJTB_I18N_ADMIN || !list.length) return;
    var box = document.createElement('div'); box.className = 'kjtb-i18n-report'; box.setAttribute('dir', 'ltr');
    box.innerHTML = '<strong>' + META.name + ' page: ' + list.length + ' text(s) still in English</strong><small>Only administrators see this. Copy the list and send it to have them translated.</small>';
    var ta = document.createElement('textarea'); ta.readOnly = true; ta.value = list.join('\n'); box.appendChild(ta);
    var close = document.createElement('button'); close.type = 'button'; close.textContent = 'Close'; close.onclick = function () { box.remove(); }; box.appendChild(close);
    document.body.appendChild(box);
  }

  /* ---------- the page ---------- */
  var SKIP = '.kjtb-langmenu,.kjtb-native-names,.kjtb-lect,#kjtb-reader p:not(.kjtb-range-note),#kjtb-results button,.kjtb-verse-preview,.kjtb-study-verse,.kjtb-study-note,.kjtb-note-line,.kjtb-chip,textarea,input,.kjtb-study-open,.kjtb-lang,script,style,code';
  /* 3.9.3: keep chapter:verse references (e.g. 2:22-24) as one left-to-right unit in Arabic,
     so they never read backwards. Scripture text and notes are left alone. */
  var ISO_SKIP = '#kjtb-reader p:not(.kjtb-range-note),.kjtb-verse-preview,.kjtb-study-verse,.kjtb-study-note,.kjtb-note-line,textarea,input,script,style';
  var REF = /\d+:\d+(?:\s*[\u2013\-]\s*\d+(?::\d+)?)?/g;
  function isolate(n) {
    var v = n.nodeValue; if (!AR || !v || v.indexOf('\u2066') >= 0 || !/\d:\d/.test(v)) return;
    var el = n.parentElement; if (!el || el.closest(ISO_SKIP)) return;
    var w = v.replace(REF, function (m) { return '\u2066' + m + '\u2069'; }); if (w !== v) n.nodeValue = w;
  }
  function translateText(n) {
    if (n.parentElement && n.parentElement.closest('[data-kjt-notr]')) return; /* 4.11.0: already in the page's language (biblecorner.com) */
    isolate(n);
    var v = n.nodeValue; var LT = AR ? '\u0623\u0642\u0644 \u0645\u0646 1%' : ((TPL.lt1 || '<1') + '%');
    if (ON && D && v && v.indexOf('<1%') >= 0 && !/[A-Za-z]/.test(v) && !(n.parentElement && n.parentElement.closest(SKIP))) { n.nodeValue = v.split('<1%').join(LT); return; }
    if (!v || !/[A-Za-z]/.test(v)) return;
    var el = n.parentElement; if (!el || el.closest(SKIP)) return;
    var q = v.trim().match(/^\u201c(.+)\u201d (.+)$/); if (q && verseNode(n, q[1], q[2])) return;
    var q2 = v.trim().match(/^\u201c(.+)\u201d$/); if (q2 && VERSES[q2[1]]) { var vv = VERSES[q2[1]]; n.nodeValue = QO + '\u2026' + QC; arabicVerse(vv).then(function (text) { n.nodeValue = QO + (text || q2[1]) + QC; }); return; }
    var out = t(v); if (out.indexOf('<1%') >= 0) out = out.split('<1%').join(LT); if (out !== v) { n.nodeValue = out; isolate(n); }
  }
  function translateAttrs(el) {
    if (!el.getAttribute || el.closest(SKIP.replace('textarea,', '').replace('input,', ''))) return;
    ['placeholder', 'title', 'aria-label'].forEach(function (a) { var v = el.getAttribute(a); if (v && /[A-Za-z]/.test(v)) { var o = t(v); if (o !== v) el.setAttribute(a, o); } });
  }
  function translateTree(node) {
    if (!node) return;
    if (node.nodeType === 3) return translateText(node);
    if (node.nodeType !== 1) return;
    translateAttrs(node);
    var w = document.createTreeWalker(node, NodeFilter.SHOW_TEXT), n; while ((n = w.nextNode())) translateText(n);
    node.querySelectorAll('[placeholder],[title],[aria-label]').forEach(translateAttrs);
  }
  function wrapDialogs() {
    var c = window.confirm, p = window.prompt, a = window.alert;
    window.confirm = function (m) { return c.call(window, t(m)); };
    window.prompt = function (m, d) { return p.call(window, t(m), d); };
    window.alert = function (m) { return a.call(window, t(m)); };
  }
  /* 3.9.7: the language menu (floats in the banner; the banner keeps its size) */
  function switcher(root) {
    /* 4.9.16: the Bible page's own language button is gone: the gold button in the site header (on every page)
       is the one to use. It still asks this page for the address, so the reader's chapter opens in the new language's Bible. */
    window.KJTB_LANG_URL = function (code) { var u = new URL(location.href); if (code === 'en' && !window.KJTB_FORCE_LANG) u.searchParams.delete('lang'); else u.searchParams.set('lang', code); /* 4.18.1: on biblecorner.com the server sends ?lang= to that language's address */ if (/^#\//.test(u.hash)) { if (LANGS[code]) u.hash = u.hash.replace(/^#\/read\/[^/]+\//, '#/read/' + LANGS[code].bible + '/'); } else u.hash = ''; return u.href; };
    window.KJTB_KEEP_PLACE = keepPlace; window.KJTB_PLACE_LANG = function () {};
    var old = root.querySelector('.kjtb-langmenu'); if (old) old.remove();
    return;
    var head = root.querySelector('.kjtb-head'); if (!head || head.querySelector('.kjtb-lang')) return;
    var wrap = document.createElement('div'); wrap.className = 'kjtb-langmenu';
    var b = document.createElement('button'); b.type = 'button'; b.className = 'kjtb-lang'; b.setAttribute('aria-haspopup', 'true'); b.setAttribute('aria-expanded', 'false');
    b.textContent = META.name + ' \u25BE'; b.setAttribute('lang', lang); b.setAttribute('aria-label', 'Language: ' + META.name);
    /* 4.9.6: the address for another language. The reader's place (#/read/...) is kept and opens
       in that language's Bible; a page shortcut such as #today-with-god is not kept, or the new page
       would jump to it. */
    function langUrl(code) {
      var u = new URL(location.href);
      if (code === 'en') u.searchParams.delete('lang'); else u.searchParams.set('lang', code);
      if (/^#\//.test(u.hash)) u.hash = u.hash.replace(/^#\/read\/[^/]+\//, '#/read/' + LANGS[code].bible + '/'); else u.hash = '';
      return u.href;
    }
    var list = document.createElement('ul'); list.className = 'kjtb-langmenu__list'; list.hidden = true; list.setAttribute('role', 'menu');
    Object.keys(LANGS).forEach(function (code) {
      var li = document.createElement('li'), a = document.createElement('a');
      a.href = langUrl(code); a.textContent = LANGS[code].name; a.setAttribute('lang', code); a.setAttribute('role', 'menuitem'); if (code === lang) a.setAttribute('aria-current', 'true');
      a.addEventListener('click', function () { try { localStorage.setItem(KEY, code); } catch (e) {} keepPlace(); });
      li.appendChild(a); list.appendChild(li);
    });
    b.addEventListener('click', function (e) { [].slice.call(list.querySelectorAll('a')).forEach(function (x) { x.href = langUrl(x.getAttribute('lang')); }); e.stopPropagation(); list.hidden = !list.hidden; b.setAttribute('aria-expanded', list.hidden ? 'false' : 'true'); });
    document.addEventListener('click', function () { if (!list.hidden) { list.hidden = true; b.setAttribute('aria-expanded', 'false'); } });
    document.addEventListener('keydown', function (e) { if (e.key === 'Escape' && !list.hidden) { list.hidden = true; b.setAttribute('aria-expanded', 'false'); b.focus(); } });
    wrap.appendChild(b); wrap.appendChild(list); head.appendChild(wrap);
    /* sit just beside the AndBible block, whatever its width in this language */
    function place() {
      var ab = head.querySelector('.kjtb-andbible'); wrap.style.left = ''; wrap.style.right = '';
      if (!ab || window.innerWidth <= 700) return;
      var hr = head.getBoundingClientRect(), ar = ab.getBoundingClientRect(); if (!ar.width) return;
      if (root.getAttribute('dir') === 'rtl') { wrap.style.left = Math.round(ar.right - hr.left + 14) + 'px'; wrap.style.right = 'auto'; }
      else wrap.style.right = Math.round(hr.right - ar.left + 14) + 'px';
    }
    window.KJTB_PLACE_LANG = place; place(); window.addEventListener('resize', place);
    if (window.ResizeObserver) { var ab0 = head.querySelector('.kjtb-andbible'); if (ab0) new ResizeObserver(place).observe(ab0); }
  }
  /* the word list: already in the page, or fetched once (cached by the browser) */
  function withDictionary(done) {
    if (!ON || D) return done();
    var base = window.KJTB_I18N_BASE || ''; if (!base) return done();
    document.documentElement.classList.add('kjtb-i18n-wait');
    var give = setTimeout(function () { document.documentElement.classList.remove('kjtb-i18n-wait'); }, 2500);
    fetch(base + 'i18n-' + lang + '.json?v=' + encodeURIComponent(window.KJTB_I18N_VER || ''), { credentials: 'same-origin' }).then(function (r) { return r.json(); }).then(function (d) {
      D = d || {}; TPL = D.__patterns || {}; done();
    }).catch(function () { done(); }).then(function () { clearTimeout(give); document.documentElement.classList.remove('kjtb-i18n-wait'); });
  }
  function boot() {
    var root = document.querySelector('.kjtb'); if (!root) return;
    switcher(root);
    if (!ON) return;
    root.setAttribute('lang', lang); root.classList.add('kjtb-i18n', 'kjtb-lang-' + lang);
    if (AR) { root.setAttribute('dir', 'rtl'); root.classList.add('kjtb-ar'); }
    withDictionary(function () { if (D) start(root); });
  }
  function start(root) {
    wrapDialogs();
    translateTree(root); if (window.KJTB_PLACE_LANG) window.KJTB_PLACE_LANG();
    /* the page hero, translated by role; right-to-left in Arabic (picture and text swap sides) */
    var h1 = [].slice.call(document.querySelectorAll('h1')).filter(function (h) { return !h.closest('.kjtb') && !h.closest('header'); })[0], hero = h1 && h1.closest('section');
    if (hero && !hero.contains(root)) {
      hero.setAttribute('lang', lang); if (AR) { hero.setAttribute('dir', 'rtl'); hero.classList.add('kjtb-ar-hero'); }
      /* 4.9.6: the banner title is translated from the word list (as edited in Site Core), the page name only if it has no translation */ if (!h1.hasAttribute('data-kjt-notr')) { if (!h1.hasAttribute('data-kjtb-en')) h1.setAttribute('data-kjtb-en', (h1.textContent || '').trim()); h1.textContent = (D && D[h1.getAttribute('data-kjtb-en')]) || META.holy; }
      heroVerses(hero); translateTree(hero);
    }
    [].slice.call(document.querySelectorAll('nav:is([aria-label="Holy Bible sections"],[data-kjt-en-label="Holy Bible sections"])')).forEach(function (n) { var sec = n.closest('section') || n; if (sec.contains(root)) sec = n; sec.setAttribute('lang', lang); if (AR) sec.setAttribute('dir', 'rtl'); translateTree(sec); });
    setTimeout(function () { report(root, hero); }, 3500);
    /* keep translating whatever the page adds or changes later */
    new MutationObserver(function (list) {
      list.forEach(function (m) {
        try {
          if (m.type === 'characterData') return translateText(m.target);
          if (m.type === 'attributes') return translateAttrs(m.target);
          m.addedNodes.forEach(translateTree);
        } catch (e) {}
      });
    }).observe(root, { childList: true, subtree: true, characterData: true, attributes: true, attributeFilter: ['placeholder', 'title', 'aria-label'] });
    /* pop-ups the Reading Journey adds to the page */
    new MutationObserver(function (list) { list.forEach(function (m) { m.addedNodes.forEach(function (n) { if (n.nodeType === 1 && n.classList.contains('kr-toast')) translateTree(n); }); }); }).observe(document.body, { childList: true });
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', boot); else boot();
})();
