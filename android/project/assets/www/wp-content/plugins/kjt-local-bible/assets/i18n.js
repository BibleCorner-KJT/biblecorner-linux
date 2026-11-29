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
  var LANGS = {"en":{"name":"English","bibleLang":"English","bible":"eng-kjv","dir":"ltr","locale":"en","holy":"Holy Bible"},"ar":{"name":"\u0627\u0644\u0639\u0631\u0628\u064a\u0629","bibleLang":"Arabic","bible":"arb-vd","dir":"rtl","locale":"ar-LB-u-nu-latn","holy":"\u0627\u0644\u0643\u062a\u0627\u0628 \u0627\u0644\u0645\u0642\u062f\u0633"},"el":{"name":"\u0395\u03bb\u03bb\u03b7\u03bd\u03b9\u03ba\u03ac","bibleLang":"Greek","bible":"grcorth","dir":"ltr","locale":"el","holy":"\u0391\u03b3\u03af\u03b1 \u0393\u03c1\u03b1\u03c6\u03ae","vers":"lxx"},"ru":{"name":"\u0420\u0443\u0441\u0441\u043a\u0438\u0439","bibleLang":"Russian","bible":"russyn","dir":"ltr","locale":"ru","holy":"\u0411\u0438\u0431\u043b\u0438\u044f","vers":"synodal"},"zh":{"name":"\u4e2d\u6587","bibleLang":"Chinese","bible":"cmn-cu89s","dir":"ltr","locale":"zh-CN","holy":"\u5723\u7ecf"},"fr":{"name":"Fran\u00e7ais","bibleLang":"French","bible":"fraLSG","dir":"ltr","locale":"fr","holy":"La Sainte Bible"},"hi":{"name":"\u0939\u093f\u0928\u094d\u0926\u0940","bibleLang":"Hindi","bible":"hin2017","dir":"ltr","locale":"hi-IN-u-nu-latn","holy":"\u092a\u0935\u093f\u0924\u094d\u0930 \u092c\u093e\u0907\u092c\u093f\u0932"},"es":{"name":"Espa\u00f1ol","bibleLang":"Spanish","bible":"spaRV1909","dir":"ltr","locale":"es","holy":"La Santa Biblia"},"tl":{"name":"Tagalog","bibleLang":"Filipino","bible":"tglulb","dir":"ltr","locale":"fil-PH","holy":"Banal na Bibliya"}};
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
  window.KJTB_AR_BOOKS = {"GEN": "\u0627\u0644\u062a\u0643\u0648\u064a\u0646", "EXO": "\u0627\u0644\u062e\u0631\u0648\u062c", "LEV": "\u0627\u0644\u0644\u0627\u0648\u064a\u064a\u0646", "NUM": "\u0627\u0644\u0639\u062f\u062f", "DEU": "\u0627\u0644\u062a\u062b\u0646\u064a\u0629", "JOS": "\u064a\u0634\u0648\u0639", "JDG": "\u0627\u0644\u0642\u0636\u0627\u0629", "RUT": "\u0631\u0627\u0639\u0648\u062b", "1SA": "\u0635\u0645\u0648\u0626\u064a\u0644 \u0627\u0644\u0623\u0648\u0644", "2SA": "\u0635\u0645\u0648\u0626\u064a\u0644 \u0627\u0644\u062b\u0627\u0646\u064a", "1KI": "\u0627\u0644\u0645\u0644\u0648\u0643 \u0627\u0644\u0623\u0648\u0644", "2KI": "\u0627\u0644\u0645\u0644\u0648\u0643 \u0627\u0644\u062b\u0627\u0646\u064a", "1CH": "\u0623\u062e\u0628\u0627\u0631 \u0627\u0644\u0623\u064a\u0627\u0645 \u0627\u0644\u0623\u0648\u0644", "2CH": "\u0623\u062e\u0628\u0627\u0631 \u0627\u0644\u0623\u064a\u0627\u0645 \u0627\u0644\u062b\u0627\u0646\u064a", "EZR": "\u0639\u0632\u0631\u0627", "NEH": "\u0646\u062d\u0645\u064a\u0627", "EST": "\u0623\u0633\u062a\u064a\u0631", "JOB": "\u0623\u064a\u0648\u0628", "PSA": "\u0627\u0644\u0645\u0632\u0627\u0645\u064a\u0631", "PRO": "\u0627\u0644\u0623\u0645\u062b\u0627\u0644", "ECC": "\u0627\u0644\u062c\u0627\u0645\u0639\u0629", "SNG": "\u0646\u0634\u064a\u062f \u0627\u0644\u0623\u0646\u0634\u0627\u062f", "ISA": "\u0625\u0634\u0639\u064a\u0627\u0621", "JER": "\u0625\u0631\u0645\u064a\u0627", "LAM": "\u0645\u0631\u0627\u062b\u064a \u0625\u0631\u0645\u064a\u0627", "EZK": "\u062d\u0632\u0642\u064a\u0627\u0644", "DAN": "\u062f\u0627\u0646\u064a\u0627\u0644", "HOS": "\u0647\u0648\u0634\u0639", "JOL": "\u064a\u0648\u0626\u064a\u0644", "AMO": "\u0639\u0627\u0645\u0648\u0633", "OBA": "\u0639\u0648\u0628\u062f\u064a\u0627", "JON": "\u064a\u0648\u0646\u0627\u0646", "MIC": "\u0645\u064a\u062e\u0627", "NAM": "\u0646\u0627\u062d\u0648\u0645", "HAB": "\u062d\u0628\u0642\u0648\u0642", "ZEP": "\u0635\u0641\u0646\u064a\u0627", "HAG": "\u062d\u062c\u064a", "ZEC": "\u0632\u0643\u0631\u064a\u0627", "MAL": "\u0645\u0644\u0627\u062e\u064a", "1ES": "\u0625\u0633\u062f\u0631\u0627\u0633 \u0627\u0644\u0623\u0648\u0644", "2ES": "\u0625\u0633\u062f\u0631\u0627\u0633 \u0627\u0644\u062b\u0627\u0646\u064a", "TOB": "\u0637\u0648\u0628\u064a\u0627", "JDT": "\u064a\u0647\u0648\u062f\u064a\u062a", "ESG": "\u0623\u0633\u062a\u064a\u0631 (\u0627\u0644\u064a\u0648\u0646\u0627\u0646\u064a\u0629)", "WIS": "\u0627\u0644\u062d\u0643\u0645\u0629", "SIR": "\u064a\u0634\u0648\u0639 \u0628\u0646 \u0633\u064a\u0631\u0627\u062e", "BAR": "\u0628\u0627\u0631\u0648\u062e", "PRA": "\u0635\u0644\u0627\u0629 \u0639\u0632\u0631\u064a\u0627", "SUS": "\u0633\u0648\u0633\u0646\u0629", "BEL": "\u0628\u0627\u0644 \u0648\u0627\u0644\u062a\u0646\u064a\u0646", "PRM": "\u0635\u0644\u0627\u0629 \u0645\u0646\u0633\u0649", "1MA": "\u0627\u0644\u0645\u0643\u0627\u0628\u064a\u064a\u0646 \u0627\u0644\u0623\u0648\u0644", "2MA": "\u0627\u0644\u0645\u0643\u0627\u0628\u064a\u064a\u0646 \u0627\u0644\u062b\u0627\u0646\u064a", "MAT": "\u0645\u062a\u0649", "MRK": "\u0645\u0631\u0642\u0633", "LUK": "\u0644\u0648\u0642\u0627", "JHN": "\u064a\u0648\u062d\u0646\u0627", "ACT": "\u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0631\u0633\u0644", "ROM": "\u0631\u0648\u0645\u064a\u0629", "1CO": "\u0643\u0648\u0631\u0646\u062b\u0648\u0633 \u0627\u0644\u0623\u0648\u0644\u0649", "2CO": "\u0643\u0648\u0631\u0646\u062b\u0648\u0633 \u0627\u0644\u062b\u0627\u0646\u064a\u0629", "GAL": "\u063a\u0644\u0627\u0637\u064a\u0629", "EPH": "\u0623\u0641\u0633\u0633", "PHP": "\u0641\u064a\u0644\u0628\u064a", "COL": "\u0643\u0648\u0644\u0648\u0633\u064a", "1TH": "\u062a\u0633\u0627\u0644\u0648\u0646\u064a\u0643\u064a \u0627\u0644\u0623\u0648\u0644\u0649", "2TH": "\u062a\u0633\u0627\u0644\u0648\u0646\u064a\u0643\u064a \u0627\u0644\u062b\u0627\u0646\u064a\u0629", "1TI": "\u062a\u064a\u0645\u0648\u062b\u0627\u0648\u0633 \u0627\u0644\u0623\u0648\u0644\u0649", "2TI": "\u062a\u064a\u0645\u0648\u062b\u0627\u0648\u0633 \u0627\u0644\u062b\u0627\u0646\u064a\u0629", "TIT": "\u062a\u064a\u0637\u0633", "PHM": "\u0641\u0644\u064a\u0645\u0648\u0646", "HEB": "\u0627\u0644\u0639\u0628\u0631\u0627\u0646\u064a\u064a\u0646", "JAS": "\u064a\u0639\u0642\u0648\u0628", "1PE": "\u0628\u0637\u0631\u0633 \u0627\u0644\u0623\u0648\u0644\u0649", "2PE": "\u0628\u0637\u0631\u0633 \u0627\u0644\u062b\u0627\u0646\u064a\u0629", "1JN": "\u064a\u0648\u062d\u0646\u0627 \u0627\u0644\u0623\u0648\u0644\u0649", "2JN": "\u064a\u0648\u062d\u0646\u0627 \u0627\u0644\u062b\u0627\u0646\u064a\u0629", "3JN": "\u064a\u0648\u062d\u0646\u0627 \u0627\u0644\u062b\u0627\u0644\u062b\u0629", "JUD": "\u064a\u0647\u0648\u0630\u0627", "REV": "\u0631\u0624\u064a\u0627 \u064a\u0648\u062d\u0646\u0627"};
  var AR = lang === 'ar', ON = lang !== 'en', META = LANGS[lang];
  window.KJTB_UI = META;
  var BOOKS_I18N = {"fr":{"GEN":"Gen\u00e8se","EXO":"Exode","LEV":"L\u00e9vitique","NUM":"Nombres","DEU":"Deut\u00e9ronome","JOS":"Josu\u00e9","JDG":"Juges","RUT":"Ruth","1SA":"1 Samuel","2SA":"2 Samuel","1KI":"1 Rois","2KI":"2 Rois","1CH":"1 Chroniques","2CH":"2 Chroniques","EZR":"Esdras","NEH":"N\u00e9h\u00e9mie","EST":"Esther","JOB":"Job","PSA":"Psaumes","PRO":"Proverbes","ECC":"Eccl\u00e9siaste","SNG":"Cantique des cantiques","ISA":"\u00c9sa\u00efe","JER":"J\u00e9r\u00e9mie","LAM":"Lamentations","EZK":"\u00c9z\u00e9chiel","DAN":"Daniel","HOS":"Os\u00e9e","JOL":"Jo\u00ebl","AMO":"Amos","OBA":"Abdias","JON":"Jonas","MIC":"Mich\u00e9e","NAM":"Nahum","HAB":"Habacuc","ZEP":"Sophonie","HAG":"Agg\u00e9e","ZEC":"Zacharie","MAL":"Malachie","1ES":"1 Esdras","2ES":"2 Esdras","TOB":"Tobie","JDT":"Judith","ESG":"Esther (grec)","WIS":"Sagesse","SIR":"Siracide","BAR":"Baruch","PRA":"Pri\u00e8re d\u2019Azarias","SUS":"Suzanne","BEL":"Bel et le dragon","PRM":"Pri\u00e8re de Manass\u00e9","1MA":"1 Maccab\u00e9es","2MA":"2 Maccab\u00e9es","MAT":"Matthieu","MRK":"Marc","LUK":"Luc","JHN":"Jean","ACT":"Actes","ROM":"Romains","1CO":"1 Corinthiens","2CO":"2 Corinthiens","GAL":"Galates","EPH":"\u00c9ph\u00e9siens","PHP":"Philippiens","COL":"Colossiens","1TH":"1 Thessaloniciens","2TH":"2 Thessaloniciens","1TI":"1 Timoth\u00e9e","2TI":"2 Timoth\u00e9e","TIT":"Tite","PHM":"Phil\u00e9mon","HEB":"H\u00e9breux","JAS":"Jacques","1PE":"1 Pierre","2PE":"2 Pierre","1JN":"1 Jean","2JN":"2 Jean","3JN":"3 Jean","JUD":"Jude","REV":"Apocalypse"},"es":{"GEN":"G\u00e9nesis","EXO":"\u00c9xodo","LEV":"Lev\u00edtico","NUM":"N\u00fameros","DEU":"Deuteronomio","JOS":"Josu\u00e9","JDG":"Jueces","RUT":"Rut","1SA":"1 Samuel","2SA":"2 Samuel","1KI":"1 Reyes","2KI":"2 Reyes","1CH":"1 Cr\u00f3nicas","2CH":"2 Cr\u00f3nicas","EZR":"Esdras","NEH":"Nehem\u00edas","EST":"Ester","JOB":"Job","PSA":"Salmos","PRO":"Proverbios","ECC":"Eclesiast\u00e9s","SNG":"Cantares","ISA":"Isa\u00edas","JER":"Jerem\u00edas","LAM":"Lamentaciones","EZK":"Ezequiel","DAN":"Daniel","HOS":"Oseas","JOL":"Joel","AMO":"Am\u00f3s","OBA":"Abd\u00edas","JON":"Jon\u00e1s","MIC":"Miqueas","NAM":"Nah\u00fam","HAB":"Habacuc","ZEP":"Sofon\u00edas","HAG":"Hageo","ZEC":"Zacar\u00edas","MAL":"Malaqu\u00edas","1ES":"1 Esdras","2ES":"2 Esdras","TOB":"Tob\u00edas","JDT":"Judit","ESG":"Ester (griego)","WIS":"Sabidur\u00eda","SIR":"Eclesi\u00e1stico","BAR":"Baruc","PRA":"Oraci\u00f3n de Azar\u00edas","SUS":"Susana","BEL":"Bel y el drag\u00f3n","PRM":"Oraci\u00f3n de Manas\u00e9s","1MA":"1 Macabeos","2MA":"2 Macabeos","MAT":"Mateo","MRK":"Marcos","LUK":"Lucas","JHN":"Juan","ACT":"Hechos","ROM":"Romanos","1CO":"1 Corintios","2CO":"2 Corintios","GAL":"G\u00e1latas","EPH":"Efesios","PHP":"Filipenses","COL":"Colosenses","1TH":"1 Tesalonicenses","2TH":"2 Tesalonicenses","1TI":"1 Timoteo","2TI":"2 Timoteo","TIT":"Tito","PHM":"Filem\u00f3n","HEB":"Hebreos","JAS":"Santiago","1PE":"1 Pedro","2PE":"2 Pedro","1JN":"1 Juan","2JN":"2 Juan","3JN":"3 Juan","JUD":"Judas","REV":"Apocalipsis"},"zh":{"GEN":"\u521b\u4e16\u8bb0","EXO":"\u51fa\u57c3\u53ca\u8bb0","LEV":"\u5229\u672a\u8bb0","NUM":"\u6c11\u6570\u8bb0","DEU":"\u7533\u547d\u8bb0","JOS":"\u7ea6\u4e66\u4e9a\u8bb0","JDG":"\u58eb\u5e08\u8bb0","RUT":"\u8def\u5f97\u8bb0","1SA":"\u6492\u6bcd\u8033\u8bb0\u4e0a","2SA":"\u6492\u6bcd\u8033\u8bb0\u4e0b","1KI":"\u5217\u738b\u7eaa\u4e0a","2KI":"\u5217\u738b\u7eaa\u4e0b","1CH":"\u5386\u4ee3\u5fd7\u4e0a","2CH":"\u5386\u4ee3\u5fd7\u4e0b","EZR":"\u4ee5\u65af\u62c9\u8bb0","NEH":"\u5c3c\u5e0c\u7c73\u8bb0","EST":"\u4ee5\u65af\u5e16\u8bb0","JOB":"\u7ea6\u4f2f\u8bb0","PSA":"\u8bd7\u7bc7","PRO":"\u7bb4\u8a00","ECC":"\u4f20\u9053\u4e66","SNG":"\u96c5\u6b4c","ISA":"\u4ee5\u8d5b\u4e9a\u4e66","JER":"\u8036\u5229\u7c73\u4e66","LAM":"\u8036\u5229\u7c73\u54c0\u6b4c","EZK":"\u4ee5\u897f\u7ed3\u4e66","DAN":"\u4f46\u4ee5\u7406\u4e66","HOS":"\u4f55\u897f\u963f\u4e66","JOL":"\u7ea6\u73e5\u4e66","AMO":"\u963f\u6469\u53f8\u4e66","OBA":"\u4fc4\u5df4\u5e95\u4e9a\u4e66","JON":"\u7ea6\u62ff\u4e66","MIC":"\u5f25\u8fe6\u4e66","NAM":"\u90a3\u9e3f\u4e66","HAB":"\u54c8\u5df4\u8c37\u4e66","ZEP":"\u897f\u756a\u96c5\u4e66","HAG":"\u54c8\u8be5\u4e66","ZEC":"\u6492\u8fe6\u5229\u4e9a\u4e66","MAL":"\u739b\u62c9\u57fa\u4e66","1ES":"\u4ee5\u65af\u5fb7\u62c9\u4e00\u4e66","2ES":"\u4ee5\u65af\u5fb7\u62c9\u4e8c\u4e66","TOB":"\u591a\u4ffe\u4e9a\u4f20","JDT":"\u53cb\u5f1f\u5fb7\u4f20","ESG":"\u4ee5\u65af\u5e16\u8865\u7f16","WIS":"\u667a\u6167\u7bc7","SIR":"\u5fb7\u8bad\u7bc7","BAR":"\u5df4\u8def\u514b","PRA":"\u4e9a\u6492\u5229\u96c5\u7977\u8bcd","SUS":"\u82cf\u6492\u62ff\u4f20","BEL":"\u5f7c\u52d2\u4e0e\u5927\u9f99","PRM":"\u739b\u62ff\u897f\u7977\u8bcd","1MA":"\u9a6c\u52a0\u4f2f\u4e0a","2MA":"\u9a6c\u52a0\u4f2f\u4e0b","MAT":"\u9a6c\u592a\u798f\u97f3","MRK":"\u9a6c\u53ef\u798f\u97f3","LUK":"\u8def\u52a0\u798f\u97f3","JHN":"\u7ea6\u7ff0\u798f\u97f3","ACT":"\u4f7f\u5f92\u884c\u4f20","ROM":"\u7f57\u9a6c\u4e66","1CO":"\u54e5\u6797\u591a\u524d\u4e66","2CO":"\u54e5\u6797\u591a\u540e\u4e66","GAL":"\u52a0\u62c9\u592a\u4e66","EPH":"\u4ee5\u5f17\u6240\u4e66","PHP":"\u8153\u7acb\u6bd4\u4e66","COL":"\u6b4c\u7f57\u897f\u4e66","1TH":"\u5e16\u6492\u7f57\u5c3c\u8fe6\u524d\u4e66","2TH":"\u5e16\u6492\u7f57\u5c3c\u8fe6\u540e\u4e66","1TI":"\u63d0\u6469\u592a\u524d\u4e66","2TI":"\u63d0\u6469\u592a\u540e\u4e66","TIT":"\u63d0\u591a\u4e66","PHM":"\u8153\u5229\u95e8\u4e66","HEB":"\u5e0c\u4f2f\u6765\u4e66","JAS":"\u96c5\u5404\u4e66","1PE":"\u5f7c\u5f97\u524d\u4e66","2PE":"\u5f7c\u5f97\u540e\u4e66","1JN":"\u7ea6\u7ff0\u4e00\u4e66","2JN":"\u7ea6\u7ff0\u4e8c\u4e66","3JN":"\u7ea6\u7ff0\u4e09\u4e66","JUD":"\u72b9\u5927\u4e66","REV":"\u542f\u793a\u5f55"},"hi":{"GEN":"\u0909\u0924\u094d\u092a\u0924\u094d\u0924\u093f","EXO":"\u0928\u093f\u0930\u094d\u0917\u092e\u0928","LEV":"\u0932\u0948\u0935\u094d\u092f\u0935\u094d\u092f\u0935\u0938\u094d\u0925\u093e","NUM":"\u0917\u093f\u0928\u0924\u0940","DEU":"\u0935\u094d\u092f\u0935\u0938\u094d\u0925\u093e\u0935\u093f\u0935\u0930\u0923","JOS":"\u092f\u0939\u094b\u0936\u0942","JDG":"\u0928\u094d\u092f\u093e\u092f\u093f\u092f\u094b\u0902","RUT":"\u0930\u0942\u0924","1SA":"1 \u0936\u092e\u0942\u090f\u0932","2SA":"2 \u0936\u092e\u0942\u090f\u0932","1KI":"1 \u0930\u093e\u091c\u093e\u0913\u0902","2KI":"2 \u0930\u093e\u091c\u093e\u0913\u0902","1CH":"1 \u0907\u0924\u093f\u0939\u093e\u0938","2CH":"2 \u0907\u0924\u093f\u0939\u093e\u0938","EZR":"\u090f\u091c\u094d\u0930\u093e","NEH":"\u0928\u0939\u0947\u092e\u094d\u092f\u093e\u0939","EST":"\u090f\u0938\u094d\u0924\u0947\u0930","JOB":"\u0905\u092f\u094d\u092f\u0942\u092c","PSA":"\u092d\u091c\u0928 \u0938\u0902\u0939\u093f\u0924\u093e","PRO":"\u0928\u0940\u0924\u093f\u0935\u091a\u0928","ECC":"\u0938\u092d\u094b\u092a\u0926\u0947\u0936\u0915","SNG":"\u0936\u094d\u0930\u0947\u0937\u094d\u0920\u0917\u0940\u0924","ISA":"\u092f\u0936\u093e\u092f\u093e\u0939","JER":"\u092f\u093f\u0930\u094d\u092e\u092f\u093e\u0939","LAM":"\u0935\u093f\u0932\u093e\u092a\u0917\u0940\u0924","EZK":"\u092f\u0939\u0947\u091c\u0915\u0947\u0932","DAN":"\u0926\u093e\u0928\u093f\u092f\u094d\u092f\u0947\u0932","HOS":"\u0939\u094b\u0936\u0947","JOL":"\u092f\u094b\u090f\u0932","AMO":"\u0906\u092e\u094b\u0938","OBA":"\u0913\u092c\u0926\u094d\u092f\u093e\u0939","JON":"\u092f\u094b\u0928\u093e","MIC":"\u092e\u0940\u0915\u093e","NAM":"\u0928\u0939\u0942\u092e","HAB":"\u0939\u092c\u0915\u094d\u0915\u0942\u0915","ZEP":"\u0938\u092a\u0928\u094d\u092f\u093e\u0939","HAG":"\u0939\u093e\u0917\u094d\u0917\u0948","ZEC":"\u091c\u0915\u0930\u094d\u092f\u093e\u0939","MAL":"\u092e\u0932\u093e\u0915\u0940","1ES":"1 \u090f\u0938\u094d\u0926\u094d\u0930\u093e\u0938","2ES":"2 \u090f\u0938\u094d\u0926\u094d\u0930\u093e\u0938","TOB":"\u0924\u094b\u092c\u0940\u0924","JDT":"\u092f\u0939\u0942\u0926\u0940\u0924","ESG":"\u090f\u0938\u094d\u0924\u0947\u0930 (\u092f\u0942\u0928\u093e\u0928\u0940)","WIS":"\u092a\u094d\u0930\u091c\u094d\u091e\u093e","SIR":"\u0938\u093f\u0930\u093e\u0916","BAR":"\u092c\u093e\u0930\u0942\u0915","PRA":"\u0905\u091c\u0930\u094d\u092f\u093e\u0939 \u0915\u0940 \u092a\u094d\u0930\u093e\u0930\u094d\u0925\u0928\u093e","SUS":"\u0938\u0942\u0938\u0928\u094d\u0928\u093e","BEL":"\u092c\u0947\u0932 \u0914\u0930 \u0905\u091c\u0917\u0930","PRM":"\u092e\u0928\u0936\u094d\u0936\u0947 \u0915\u0940 \u092a\u094d\u0930\u093e\u0930\u094d\u0925\u0928\u093e","1MA":"1 \u092e\u0915\u094d\u0915\u093e\u092c\u0940","2MA":"2 \u092e\u0915\u094d\u0915\u093e\u092c\u0940","MAT":"\u092e\u0924\u094d\u0924\u0940","MRK":"\u092e\u0930\u0915\u0941\u0938","LUK":"\u0932\u0942\u0915\u093e","JHN":"\u092f\u0942\u0939\u0928\u094d\u0928\u093e","ACT":"\u092a\u094d\u0930\u0947\u0930\u093f\u0924\u094b\u0902 \u0915\u0947 \u0915\u093e\u092e","ROM":"\u0930\u094b\u092e\u093f\u092f\u094b\u0902","1CO":"1 \u0915\u0941\u0930\u093f\u0928\u094d\u0925\u093f\u092f\u094b\u0902","2CO":"2 \u0915\u0941\u0930\u093f\u0928\u094d\u0925\u093f\u092f\u094b\u0902","GAL":"\u0917\u0932\u093e\u0924\u093f\u092f\u094b\u0902","EPH":"\u0907\u092b\u093f\u0938\u093f\u092f\u094b\u0902","PHP":"\u092b\u093f\u0932\u093f\u092a\u094d\u092a\u093f\u092f\u094b\u0902","COL":"\u0915\u0941\u0932\u0941\u0938\u094d\u0938\u093f\u092f\u094b\u0902","1TH":"1 \u0925\u093f\u0938\u094d\u0938\u0932\u0941\u0928\u0940\u0915\u093f\u092f\u094b\u0902","2TH":"2 \u0925\u093f\u0938\u094d\u0938\u0932\u0941\u0928\u0940\u0915\u093f\u092f\u094b\u0902","1TI":"1 \u0924\u0940\u092e\u0941\u0925\u093f\u092f\u0941\u0938","2TI":"2 \u0924\u0940\u092e\u0941\u0925\u093f\u092f\u0941\u0938","TIT":"\u0924\u0940\u0924\u0941\u0938","PHM":"\u092b\u093f\u0932\u0947\u092e\u094b\u0928","HEB":"\u0907\u092c\u094d\u0930\u093e\u0928\u093f\u092f\u094b\u0902","JAS":"\u092f\u093e\u0915\u0942\u092c","1PE":"1 \u092a\u0924\u0930\u0938","2PE":"2 \u092a\u0924\u0930\u0938","1JN":"1 \u092f\u0942\u0939\u0928\u094d\u0928\u093e","2JN":"2 \u092f\u0942\u0939\u0928\u094d\u0928\u093e","3JN":"3 \u092f\u0942\u0939\u0928\u094d\u0928\u093e","JUD":"\u092f\u0939\u0942\u0926\u093e","REV":"\u092a\u094d\u0930\u0915\u093e\u0936\u093f\u0924\u0935\u093e\u0915\u094d\u092f"},"tl":{"GEN":"Genesis","EXO":"Exodo","LEV":"Levitico","NUM":"Mga Bilang","DEU":"Deuteronomio","JOS":"Josue","JDG":"Mga Hukom","RUT":"Ruth","1SA":"1 Samuel","2SA":"2 Samuel","1KI":"1 Mga Hari","2KI":"2 Mga Hari","1CH":"1 Mga Cronica","2CH":"2 Mga Cronica","EZR":"Ezra","NEH":"Nehemias","EST":"Ester","JOB":"Job","PSA":"Mga Awit","PRO":"Mga Kawikaan","ECC":"Mangangaral","SNG":"Awit ni Solomon","ISA":"Isaias","JER":"Jeremias","LAM":"Mga Panaghoy","EZK":"Ezekiel","DAN":"Daniel","HOS":"Oseas","JOL":"Joel","AMO":"Amos","OBA":"Obadias","JON":"Jonas","MIC":"Mikas","NAM":"Nahum","HAB":"Habakuk","ZEP":"Zefanias","HAG":"Hagai","ZEC":"Zacarias","MAL":"Malakias","1ES":"1 Esdras","2ES":"2 Esdras","TOB":"Tobit","JDT":"Judit","ESG":"Ester (Griego)","WIS":"Karunungan","SIR":"Sirac","BAR":"Baruc","PRA":"Panalangin ni Azarias","SUS":"Susana","BEL":"Bel at ang Dragon","PRM":"Panalangin ni Manases","1MA":"1 Macabeo","2MA":"2 Macabeo","MAT":"Mateo","MRK":"Marcos","LUK":"Lucas","JHN":"Juan","ACT":"Mga Gawa","ROM":"Roma","1CO":"1 Corinto","2CO":"2 Corinto","GAL":"Galacia","EPH":"Efeso","PHP":"Filipos","COL":"Colosas","1TH":"1 Tesalonica","2TH":"2 Tesalonica","1TI":"1 Timoteo","2TI":"2 Timoteo","TIT":"Tito","PHM":"Filemon","HEB":"Hebreo","JAS":"Santiago","1PE":"1 Pedro","2PE":"2 Pedro","1JN":"1 Juan","2JN":"2 Juan","3JN":"3 Juan","JUD":"Judas","REV":"Pahayag"},"ru":{"GEN":"\u0411\u044b\u0442\u0438\u0435","EXO":"\u0418\u0441\u0445\u043e\u0434","LEV":"\u041b\u0435\u0432\u0438\u0442","NUM":"\u0427\u0438\u0441\u043b\u0430","DEU":"\u0412\u0442\u043e\u0440\u043e\u0437\u0430\u043a\u043e\u043d\u0438\u0435","JOS":"\u0418\u0438\u0441\u0443\u0441 \u041d\u0430\u0432\u0438\u043d","JDG":"\u0421\u0443\u0434\u044c\u0438","RUT":"\u0420\u0443\u0444\u044c","1SA":"1 \u0426\u0430\u0440\u0441\u0442\u0432","2SA":"2 \u0426\u0430\u0440\u0441\u0442\u0432","1KI":"3 \u0426\u0430\u0440\u0441\u0442\u0432","2KI":"4 \u0426\u0430\u0440\u0441\u0442\u0432","1CH":"1 \u041f\u0430\u0440\u0430\u043b\u0438\u043f\u043e\u043c\u0435\u043d\u043e\u043d","2CH":"2 \u041f\u0430\u0440\u0430\u043b\u0438\u043f\u043e\u043c\u0435\u043d\u043e\u043d","EZR":"\u0415\u0437\u0434\u0440\u0430","NEH":"\u041d\u0435\u0435\u043c\u0438\u044f","EST":"\u0415\u0441\u0444\u0438\u0440\u044c","JOB":"\u0418\u043e\u0432","PSA":"\u041f\u0441\u0430\u043b\u0442\u0438\u0440\u044c","PRO":"\u041f\u0440\u0438\u0442\u0447\u0438","ECC":"\u0415\u043a\u043a\u043b\u0435\u0441\u0438\u0430\u0441\u0442","SNG":"\u041f\u0435\u0441\u043d\u044c \u043f\u0435\u0441\u043d\u0435\u0439","ISA":"\u0418\u0441\u0430\u0438\u044f","JER":"\u0418\u0435\u0440\u0435\u043c\u0438\u044f","LAM":"\u041f\u043b\u0430\u0447 \u0418\u0435\u0440\u0435\u043c\u0438\u0438","EZK":"\u0418\u0435\u0437\u0435\u043a\u0438\u0438\u043b\u044c","DAN":"\u0414\u0430\u043d\u0438\u0438\u043b","HOS":"\u041e\u0441\u0438\u044f","JOL":"\u0418\u043e\u0438\u043b\u044c","AMO":"\u0410\u043c\u043e\u0441","OBA":"\u0410\u0432\u0434\u0438\u0439","JON":"\u0418\u043e\u043d\u0430","MIC":"\u041c\u0438\u0445\u0435\u0439","NAM":"\u041d\u0430\u0443\u043c","HAB":"\u0410\u0432\u0432\u0430\u043a\u0443\u043c","ZEP":"\u0421\u043e\u0444\u043e\u043d\u0438\u044f","HAG":"\u0410\u0433\u0433\u0435\u0439","ZEC":"\u0417\u0430\u0445\u0430\u0440\u0438\u044f","MAL":"\u041c\u0430\u043b\u0430\u0445\u0438\u044f","1ES":"2 \u0415\u0437\u0434\u0440\u044b","2ES":"3 \u0415\u0437\u0434\u0440\u044b","TOB":"\u0422\u043e\u0432\u0438\u0442","JDT":"\u0418\u0443\u0434\u0438\u0444\u044c","ESG":"\u0415\u0441\u0444\u0438\u0440\u044c (\u0433\u0440\u0435\u0447\u0435\u0441\u043a\u0438\u0439 \u0442\u0435\u043a\u0441\u0442)","WIS":"\u041f\u0440\u0435\u043c\u0443\u0434\u0440\u043e\u0441\u0442\u044c \u0421\u043e\u043b\u043e\u043c\u043e\u043d\u0430","SIR":"\u041f\u0440\u0435\u043c\u0443\u0434\u0440\u043e\u0441\u0442\u044c \u0418\u0438\u0441\u0443\u0441\u0430, \u0441\u044b\u043d\u0430 \u0421\u0438\u0440\u0430\u0445\u043e\u0432\u0430","BAR":"\u0412\u0430\u0440\u0443\u0445","PRA":"\u041c\u043e\u043b\u0438\u0442\u0432\u0430 \u0410\u0437\u0430\u0440\u0438\u0438","SUS":"\u0421\u0443\u0441\u0430\u043d\u043d\u0430","BEL":"\u0412\u0438\u043b \u0438 \u0434\u0440\u0430\u043a\u043e\u043d","PRM":"\u041c\u043e\u043b\u0438\u0442\u0432\u0430 \u041c\u0430\u043d\u0430\u0441\u0441\u0438\u0438","1MA":"1 \u041c\u0430\u043a\u043a\u0430\u0432\u0435\u0439\u0441\u043a\u0430\u044f","2MA":"2 \u041c\u0430\u043a\u043a\u0430\u0432\u0435\u0439\u0441\u043a\u0430\u044f","MAT":"\u041e\u0442 \u041c\u0430\u0442\u0444\u0435\u044f","MRK":"\u041e\u0442 \u041c\u0430\u0440\u043a\u0430","LUK":"\u041e\u0442 \u041b\u0443\u043a\u0438","JHN":"\u041e\u0442 \u0418\u043e\u0430\u043d\u043d\u0430","ACT":"\u0414\u0435\u044f\u043d\u0438\u044f","ROM":"\u0420\u0438\u043c\u043b\u044f\u043d\u0430\u043c","1CO":"1 \u041a\u043e\u0440\u0438\u043d\u0444\u044f\u043d\u0430\u043c","2CO":"2 \u041a\u043e\u0440\u0438\u043d\u0444\u044f\u043d\u0430\u043c","GAL":"\u0413\u0430\u043b\u0430\u0442\u0430\u043c","EPH":"\u0415\u0444\u0435\u0441\u044f\u043d\u0430\u043c","PHP":"\u0424\u0438\u043b\u0438\u043f\u043f\u0438\u0439\u0446\u0430\u043c","COL":"\u041a\u043e\u043b\u043e\u0441\u0441\u044f\u043d\u0430\u043c","1TH":"1 \u0424\u0435\u0441\u0441\u0430\u043b\u043e\u043d\u0438\u043a\u0438\u0439\u0446\u0430\u043c","2TH":"2 \u0424\u0435\u0441\u0441\u0430\u043b\u043e\u043d\u0438\u043a\u0438\u0439\u0446\u0430\u043c","1TI":"1 \u0422\u0438\u043c\u043e\u0444\u0435\u044e","2TI":"2 \u0422\u0438\u043c\u043e\u0444\u0435\u044e","TIT":"\u0422\u0438\u0442\u0443","PHM":"\u0424\u0438\u043b\u0438\u043c\u043e\u043d\u0443","HEB":"\u0415\u0432\u0440\u0435\u044f\u043c","JAS":"\u0418\u0430\u043a\u043e\u0432\u0430","1PE":"1 \u041f\u0435\u0442\u0440\u0430","2PE":"2 \u041f\u0435\u0442\u0440\u0430","1JN":"1 \u0418\u043e\u0430\u043d\u043d\u0430","2JN":"2 \u0418\u043e\u0430\u043d\u043d\u0430","3JN":"3 \u0418\u043e\u0430\u043d\u043d\u0430","JUD":"\u0418\u0443\u0434\u044b","REV":"\u041e\u0442\u043a\u0440\u043e\u0432\u0435\u043d\u0438\u0435"},"el":{"GEN":"\u0393\u03ad\u03bd\u03b5\u03c3\u03b9\u03c2","EXO":"\u0388\u03be\u03bf\u03b4\u03bf\u03c2","LEV":"\u039b\u03b5\u03c5\u03b9\u03c4\u03b9\u03ba\u03cc\u03bd","NUM":"\u0391\u03c1\u03b9\u03b8\u03bc\u03bf\u03af","DEU":"\u0394\u03b5\u03c5\u03c4\u03b5\u03c1\u03bf\u03bd\u03cc\u03bc\u03b9\u03bf\u03bd","JOS":"\u0399\u03b7\u03c3\u03bf\u03cd\u03c2 \u03c4\u03bf\u03c5 \u039d\u03b1\u03c5\u03ae","JDG":"\u039a\u03c1\u03b9\u03c4\u03b1\u03af","RUT":"\u03a1\u03bf\u03c5\u03b8","1SA":"\u0391\u0384 \u0392\u03b1\u03c3\u03b9\u03bb\u03b5\u03b9\u03ce\u03bd","2SA":"\u0392\u0384 \u0392\u03b1\u03c3\u03b9\u03bb\u03b5\u03b9\u03ce\u03bd","1KI":"\u0393\u0384 \u0392\u03b1\u03c3\u03b9\u03bb\u03b5\u03b9\u03ce\u03bd","2KI":"\u0394\u0384 \u0392\u03b1\u03c3\u03b9\u03bb\u03b5\u03b9\u03ce\u03bd","1CH":"\u0391\u0384 \u03a0\u03b1\u03c1\u03b1\u03bb\u03b5\u03b9\u03c0\u03bf\u03bc\u03ad\u03bd\u03c9\u03bd","2CH":"\u0392\u0384 \u03a0\u03b1\u03c1\u03b1\u03bb\u03b5\u03b9\u03c0\u03bf\u03bc\u03ad\u03bd\u03c9\u03bd","EZR":"\u0388\u03c3\u03b4\u03c1\u03b1\u03c2","NEH":"\u039d\u03b5\u03b5\u03bc\u03af\u03b1\u03c2","EST":"\u0395\u03c3\u03b8\u03ae\u03c1","JOB":"\u0399\u03ce\u03b2","PSA":"\u03a8\u03b1\u03bb\u03bc\u03bf\u03af","PRO":"\u03a0\u03b1\u03c1\u03bf\u03b9\u03bc\u03af\u03b1\u03b9","ECC":"\u0395\u03ba\u03ba\u03bb\u03b7\u03c3\u03b9\u03b1\u03c3\u03c4\u03ae\u03c2","SNG":"\u0386\u03c3\u03bc\u03b1 \u0391\u03c3\u03bc\u03ac\u03c4\u03c9\u03bd","ISA":"\u0397\u03c3\u03b1\u0390\u03b1\u03c2","JER":"\u0399\u03b5\u03c1\u03b5\u03bc\u03af\u03b1\u03c2","LAM":"\u0398\u03c1\u03ae\u03bd\u03bf\u03b9","EZK":"\u0399\u03b5\u03b6\u03b5\u03ba\u03b9\u03ae\u03bb","DAN":"\u0394\u03b1\u03bd\u03b9\u03ae\u03bb","HOS":"\u03a9\u03c3\u03b7\u03ad","JOL":"\u0399\u03c9\u03ae\u03bb","AMO":"\u0391\u03bc\u03ce\u03c2","OBA":"\u0391\u03b2\u03b4\u03b9\u03bf\u03cd","JON":"\u0399\u03c9\u03bd\u03ac\u03c2","MIC":"\u039c\u03b9\u03c7\u03b1\u03af\u03b1\u03c2","NAM":"\u039d\u03b1\u03bf\u03cd\u03bc","HAB":"\u0391\u03b2\u03b2\u03b1\u03ba\u03bf\u03cd\u03bc","ZEP":"\u03a3\u03bf\u03c6\u03bf\u03bd\u03af\u03b1\u03c2","HAG":"\u0391\u03b3\u03b3\u03b1\u03af\u03bf\u03c2","ZEC":"\u0396\u03b1\u03c7\u03b1\u03c1\u03af\u03b1\u03c2","MAL":"\u039c\u03b1\u03bb\u03b1\u03c7\u03af\u03b1\u03c2","1ES":"\u0391\u0384 \u0388\u03c3\u03b4\u03c1\u03b1\u03c2","2ES":"\u0394\u0384 \u0388\u03c3\u03b4\u03c1\u03b1\u03c2","TOB":"\u03a4\u03c9\u03b2\u03af\u03c4","JDT":"\u0399\u03bf\u03c5\u03b4\u03af\u03b8","ESG":"\u0395\u03c3\u03b8\u03ae\u03c1 (\u03b5\u03bb\u03bb\u03b7\u03bd\u03b9\u03ba\u03cc \u03ba\u03b5\u03af\u03bc\u03b5\u03bd\u03bf)","WIS":"\u03a3\u03bf\u03c6\u03af\u03b1 \u03a3\u03bf\u03bb\u03bf\u03bc\u03ce\u03bd\u03c4\u03bf\u03c2","SIR":"\u03a3\u03bf\u03c6\u03af\u03b1 \u03a3\u03b5\u03b9\u03c1\u03ac\u03c7","BAR":"\u0392\u03b1\u03c1\u03bf\u03cd\u03c7","PRA":"\u03a0\u03c1\u03bf\u03c3\u03b5\u03c5\u03c7\u03ae \u0391\u03b6\u03b1\u03c1\u03af\u03bf\u03c5","SUS":"\u03a3\u03bf\u03c5\u03c3\u03ac\u03bd\u03bd\u03b1","BEL":"\u0392\u03b7\u03bb \u03ba\u03b1\u03b9 \u0394\u03c1\u03ac\u03ba\u03c9\u03bd","PRM":"\u03a0\u03c1\u03bf\u03c3\u03b5\u03c5\u03c7\u03ae \u039c\u03b1\u03bd\u03b1\u03c3\u03c3\u03ae","1MA":"\u0391\u0384 \u039c\u03b1\u03ba\u03ba\u03b1\u03b2\u03b1\u03af\u03c9\u03bd","2MA":"\u0392\u0384 \u039c\u03b1\u03ba\u03ba\u03b1\u03b2\u03b1\u03af\u03c9\u03bd","MAT":"\u039a\u03b1\u03c4\u03ac \u039c\u03b1\u03c4\u03b8\u03b1\u03af\u03bf\u03bd","MRK":"\u039a\u03b1\u03c4\u03ac \u039c\u03ac\u03c1\u03ba\u03bf\u03bd","LUK":"\u039a\u03b1\u03c4\u03ac \u039b\u03bf\u03c5\u03ba\u03ac\u03bd","JHN":"\u039a\u03b1\u03c4\u03ac \u0399\u03c9\u03ac\u03bd\u03bd\u03b7\u03bd","ACT":"\u03a0\u03c1\u03ac\u03be\u03b5\u03b9\u03c2","ROM":"\u03a0\u03c1\u03bf\u03c2 \u03a1\u03c9\u03bc\u03b1\u03af\u03bf\u03c5\u03c2","1CO":"\u0391\u0384 \u03a0\u03c1\u03bf\u03c2 \u039a\u03bf\u03c1\u03b9\u03bd\u03b8\u03af\u03bf\u03c5\u03c2","2CO":"\u0392\u0384 \u03a0\u03c1\u03bf\u03c2 \u039a\u03bf\u03c1\u03b9\u03bd\u03b8\u03af\u03bf\u03c5\u03c2","GAL":"\u03a0\u03c1\u03bf\u03c2 \u0393\u03b1\u03bb\u03ac\u03c4\u03b1\u03c2","EPH":"\u03a0\u03c1\u03bf\u03c2 \u0395\u03c6\u03b5\u03c3\u03af\u03bf\u03c5\u03c2","PHP":"\u03a0\u03c1\u03bf\u03c2 \u03a6\u03b9\u03bb\u03b9\u03c0\u03c0\u03b7\u03c3\u03af\u03bf\u03c5\u03c2","COL":"\u03a0\u03c1\u03bf\u03c2 \u039a\u03bf\u03bb\u03bf\u03c3\u03c3\u03b1\u03b5\u03af\u03c2","1TH":"\u0391\u0384 \u03a0\u03c1\u03bf\u03c2 \u0398\u03b5\u03c3\u03c3\u03b1\u03bb\u03bf\u03bd\u03b9\u03ba\u03b5\u03af\u03c2","2TH":"\u0392\u0384 \u03a0\u03c1\u03bf\u03c2 \u0398\u03b5\u03c3\u03c3\u03b1\u03bb\u03bf\u03bd\u03b9\u03ba\u03b5\u03af\u03c2","1TI":"\u0391\u0384 \u03a0\u03c1\u03bf\u03c2 \u03a4\u03b9\u03bc\u03cc\u03b8\u03b5\u03bf\u03bd","2TI":"\u0392\u0384 \u03a0\u03c1\u03bf\u03c2 \u03a4\u03b9\u03bc\u03cc\u03b8\u03b5\u03bf\u03bd","TIT":"\u03a0\u03c1\u03bf\u03c2 \u03a4\u03af\u03c4\u03bf\u03bd","PHM":"\u03a0\u03c1\u03bf\u03c2 \u03a6\u03b9\u03bb\u03ae\u03bc\u03bf\u03bd\u03b1","HEB":"\u03a0\u03c1\u03bf\u03c2 \u0395\u03b2\u03c1\u03b1\u03af\u03bf\u03c5\u03c2","JAS":"\u0399\u03b1\u03ba\u03ce\u03b2\u03bf\u03c5","1PE":"\u0391\u0384 \u03a0\u03ad\u03c4\u03c1\u03bf\u03c5","2PE":"\u0392\u0384 \u03a0\u03ad\u03c4\u03c1\u03bf\u03c5","1JN":"\u0391\u0384 \u0399\u03c9\u03ac\u03bd\u03bd\u03bf\u03c5","2JN":"\u0392\u0384 \u0399\u03c9\u03ac\u03bd\u03bd\u03bf\u03c5","3JN":"\u0393\u0384 \u0399\u03c9\u03ac\u03bd\u03bd\u03bf\u03c5","JUD":"\u0399\u03bf\u03cd\u03b4\u03b1","REV":"\u0391\u03c0\u03bf\u03ba\u03ac\u03bb\u03c5\u03c8\u03b7"}};
  window.KJTB_UI_BOOKS = AR ? window.KJTB_AR_BOOKS : (BOOKS_I18N[lang] || null);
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
    return ((window.KJTB_UI_BOOKS || {})[v[0]] || v[0]) + ' ' + a[0] + ':' + a[1] + (v[3] > v[2] ? '\u2013' + (z[0] !== a[0] ? z[0] + ':' : '') + z[1] : '');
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
  var OPEN_IN_READER = { fr: 'Ouvrir %s dans le lecteur biblique', es: 'Abrir %s en el lector b\u00edblico', ar: '\u0627\u0641\u062a\u062d %s \u0641\u064a \u0642\u0627\u0631\u0626 \u0627\u0644\u0643\u062a\u0627\u0628 \u0627\u0644\u0645\u0642\u062f\u0633', zh: '\u5728\u5723\u7ecf\u9605\u8bfb\u5668\u4e2d\u6253\u5f00 %s', hi: '%s \u0915\u094b \u092c\u093e\u0907\u092c\u093f\u0932 \u0930\u0940\u0921\u0930 \u092e\u0947\u0902 \u0916\u094b\u0932\u0947\u0902', tl: 'Buksan ang %s sa Bible reader', ru: 'Открыть %s в режиме чтения Библии', el: 'Άνοιγμα του χωρίου %s στον αναγνώστη της Αγίας Γραφής' };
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
