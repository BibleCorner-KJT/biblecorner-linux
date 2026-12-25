/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
/* 4.61.0: the Share screen (verse-picture.js) also where the reader's highlights.js is not loaded (the Church Fathers page) */
var FACE_DIR = (document.currentScript && document.currentScript.src || '').replace(/fathers\.js(\?.*)?$/, 'img/fathers/');
(function () { if (window.KJTB_SHARE) return; var src = (document.currentScript && document.currentScript.src || '').replace(/fathers\.js(\?.*)?$/, 'verse-picture.js$1'); if (!src) return;
  window.KJTB_SHARE = function (d) { if (window.KJTB_VERSE_PICTURE) { KJTB_VERSE_PICTURE(d); return; } var sc = document.createElement('script'); sc.src = src; sc.onload = function () { if (window.KJTB_VERSE_PICTURE) KJTB_VERSE_PICTURE(d); }; document.head.appendChild(sc); }; })();
/* KJT Local Bible 4.48.0 (4.50.0: also in the Bible reader, KJT_FATHERS.reader) · The Church Fathers: their writings to read (website page and the app).
   KJT_FATHERS.mount(element, options) shows the library in any element:
     - the page "The Church Fathers" (The Faith > Know): the address remembers where you are (#/basil/on-the-spirit/3);
     - the app's menu: the phone's Back steps back (options.sub / options.onBack).
   A Father's writings can be kept on the device (the offline copy keeps them), to read without internet.
   The last place read is remembered on this device. */
(function () {
  'use strict';
  var CFG = window.KJTB_HF || window.KJTB_OFFLINE_CONFIG || {};
  /* 4.49.0: the Fathers' portraits (assets/img/fathers/<id>.webp, and <id>-full.webp with the name) */
  /* 4.53.1: the library's version in its addresses, so that a new version of the plugin (new writings) is never hidden by a kept copy of the old list */
  var LIBV = (function () { var sc = document.currentScript, m = sc && sc.src && /[?&]ver=([^&#]+)/.exec(sc.src); return m ? decodeURIComponent(m[1]) : '1'; })();
  var IMG = (function () { var sc = document.currentScript; return sc && sc.src ? sc.src.replace(/fathers\.js(\?.*)?$/, 'img/fathers/') : ''; })();
  var PORTRAIT = { 'clement-rome': 1, ignatius: 1, polycarp: 1, justin: 1, irenaeus: 1, athenagoras: 1, theophilus: 1, hippolytus: 1, cyprian: 1, thaumaturgus: 1, 'dionysius-alex': 1, methodius: 1, athanasius: 1, ephrem: 1, aphrahat: 1, basil: 1, 'cyril-jer': 1, nazianzen: 1, nyssa: 1, macarius: 1, hilary: 1, ambrose: 1, chrysostom: 1, augustine: 1, cassian: 1, 'cyril-alex': 1, leo: 1, vincent: 1, 'gregory-dialogist': 1, isaac: 1, damascene: 1, 'cyril-phil': 1, 'abu-qurrah': 1, palamas: 1 };
  /* the early writings and the Councils have an emblem instead of a portrait */
  var EMBLEM = { didache: '📜', diognetus: '✉️', barnabas: '✉️', hermas: '🐑', councils: '☦' };
  function face(id, cls, full) {
    if (PORTRAIT[id] && IMG) { var im = el('img', cls); im.src = IMG + id + (full ? '-full' : '') + '.webp?v=1'; im.alt = ''; im.loading = 'lazy'; im.decoding = 'async'; im.width = full ? 640 : 240; im.height = full ? 640 : 240; return im; }
    var e = el('span', cls + ' kjt-hf__emblem', EMBLEM[id] || '☦'); e.setAttribute('aria-hidden', 'true'); return e;
  }
  /* 4.49.0: birth and repose (c. = about; the year of birth is unknown for a few) */
  var LIFE = { 'clement-rome': '† c. 99', ignatius: 'c. 35 – c. 108', polycarp: 'c. 69 – c. 155', justin: 'c. 100 – c. 165', irenaeus: 'c. 130 – c. 202', athenagoras: 'c. 133 – c. 190', theophilus: '† c. 183', hippolytus: 'c. 170 – c. 235', cyprian: 'c. 210 – 258', thaumaturgus: 'c. 213 – c. 270', 'dionysius-alex': 'c. 190 – 264', methodius: '† c. 311', athanasius: 'c. 296 – 373', ephrem: 'c. 306 – 373', aphrahat: 'c. 270 – c. 345', basil: 'c. 330 – 379', 'cyril-jer': 'c. 313 – 386', nazianzen: 'c. 329 – 390', nyssa: 'c. 335 – c. 395', macarius: 'c. 300 – 391', hilary: 'c. 310 – c. 367', ambrose: 'c. 339 – 397', chrysostom: 'c. 347 – 407', augustine: '354 – 430', cassian: 'c. 360 – c. 435', 'cyril-alex': 'c. 376 – 444', leo: 'c. 400 – 461', vincent: '† c. 445', 'gregory-dialogist': 'c. 540 – 604', isaac: 'c. 613 – c. 700', damascene: 'c. 675 – 749', 'cyril-phil': '827 – 869', 'abu-qurrah': 'c. 750 – c. 825', palamas: '1296 – 1359', didache: 'c. 70 – 120', diognetus: '2nd century', barnabas: 'c. 100 – 130', hermas: '2nd century', councils: '325 – 787', chesterton: '1874 – 1936' };
  function life(f) { return LIFE[f.id] || f.when; }
  /* 4.49.0: their lives in brief: born, where they lived, their repose, their feast (Orthodox calendar) */
  var BIO = {
    'clement-rome': ['In Rome', 'Rome; the third bishop after St Peter', 'By tradition exiled to the Crimea and martyred, thrown into the sea with an anchor (c. 99)', '25 November'],
    ignatius: ['In Syria', 'Antioch, as its bishop for some forty years', 'Martyred in Rome, given to the lions in the Colosseum (c. 108)', '20 December'],
    polycarp: ['In Asia Minor, c. 69', 'Smyrna (today İzmir, Turkey), as its bishop', 'Martyred in Smyrna at 86: the fire would not touch him, and he was pierced with a sword (c. 155)', '23 February'],
    justin: ['In Flavia Neapolis (Nablus), Samaria', 'Ephesus, then Rome, where he taught the faith', 'Beheaded in Rome with six disciples under Marcus Aurelius (c. 165)', '1 June'],
    irenaeus: ['In Smyrna, Asia Minor', 'Lyons in Gaul (France), as its bishop', 'By tradition martyred in Lyons (c. 202)', '23 August'],
    athenagoras: ['In Athens', 'Athens, as a Christian philosopher', 'His death is not recorded', ''],
    theophilus: ['Near the Euphrates; he came to the faith as an adult', 'Antioch, as its bishop', 'Reposed in peace in Antioch (c. 183)', ''],
    hippolytus: ['In the East, perhaps in Asia Minor', 'Rome, as a presbyter and teacher', 'Died in exile in the mines of Sardinia, reconciled to the Church (c. 235)', '30 January'],
    cyprian: ['In Carthage, North Africa (Tunisia), c. 210', 'Carthage, as its bishop', 'Beheaded at Carthage under Emperor Valerian (258)', '31 August'],
    thaumaturgus: ['In Neocaesarea in Pontus (Niksar, Turkey)', 'Neocaesarea, as its first bishop; he studied under Origen in Caesarea', 'Reposed in peace; at his death only seventeen pagans were left in the city (c. 270)', '17 November'],
    'dionysius-alex': ['In Alexandria, Egypt', 'Alexandria, as head of its school and then bishop', 'Reposed in peace after exile and persecution (264)', '5 October'],
    methodius: ['In Asia Minor', 'Olympus in Lycia (Turkey), as its bishop', 'Martyred, by tradition at Chalcis in Greece (c. 311)', '20 June'],
    athanasius: ['In Alexandria, Egypt, c. 296', 'Alexandria, as its archbishop; exiled five times for the faith of Nicaea', 'Reposed in peace in Alexandria (373)', '18 January and 2 May'],
    ephrem: ['In Nisibis, Mesopotamia (Nusaybin, Turkey), c. 306', 'Nisibis, then Edessa (Urfa, Turkey), as a deacon and teacher', 'Reposed in Edessa, after caring for the sick in a famine (373)', '28 January'],
    aphrahat: ['In the Persian Empire', 'Persia, as a monk and bishop, by tradition at Mar Mattai near Mosul', 'His death is not recorded (c. 345)', ''],
    basil: ['In Caesarea in Cappadocia (Kayseri, Turkey), c. 330', 'Caesarea, as its archbishop; monk in Pontus', 'Reposed in peace in Caesarea on 1 January 379, aged about 49', '1 January; 30 January (Three Hierarchs)'],
    'cyril-jer': ['In or near Jerusalem, c. 313', 'Jerusalem, as its archbishop; exiled three times', 'Reposed in peace in Jerusalem (386)', '18 March'],
    nazianzen: ['In Arianzus near Nazianzus, Cappadocia, c. 329', 'Cappadocia, then Constantinople as its archbishop (379–381)', 'Reposed in peace at Arianzus, where he spent his last years in prayer (390)', '25 January; 30 January (Three Hierarchs)'],
    nyssa: ['In Caesarea in Cappadocia, c. 335', 'Nyssa in Cappadocia, as its bishop', 'Reposed in peace (c. 395)', '10 January'],
    macarius: ['In a village of Egypt, c. 300', 'The desert of Scetis (Wadi Natrun), Egypt, as a monk for sixty years', 'Reposed in peace in Scetis, about ninety years old (391)', '19 January'],
    hilary: ['In Poitiers, Gaul (France), c. 310', 'Poitiers, as its bishop; exiled to Phrygia (Turkey)', 'Reposed in peace in Poitiers (c. 367)', '13 January'],
    ambrose: ['In Trier, Gaul (Germany), c. 339', 'Milan, as governor and then, chosen by the people, as its bishop (374)', 'Reposed in peace in Milan on Holy Saturday (397)', '7 December'],
    chrysostom: ['In Antioch, Syria, c. 347', 'Antioch, then Constantinople as its archbishop (398)', 'Died in exile at Comana in Pontus, worn out by a forced march; his last words: "Glory to God for all things" (407)', '13 November; 27 and 30 January'],
    augustine: ['In Thagaste, North Africa (Souk Ahras, Algeria), 354', 'Milan, where he was baptised by St Ambrose; then Hippo (Annaba, Algeria) as its bishop', 'Reposed in peace in Hippo while the Vandals besieged the city (430)', '15 June'],
    cassian: ['In Scythia Minor (Dobruja, Romania), c. 360', 'Bethlehem and the Egyptian desert as a monk; Constantinople; then Marseilles, where he founded monasteries', 'Reposed in peace in Marseilles (c. 435)', '29 February (28 February in other years)'],
    'cyril-alex': ['In Egypt, c. 376', 'Alexandria, as its archbishop', 'Reposed in peace in Alexandria (444)', '18 January and 9 June'],
    leo: ['In Italy, c. 400', 'Rome, as its bishop (440); he met Attila the Hun and spared the city', 'Reposed in peace in Rome (461)', '18 February'],
    vincent: ['In Gaul (France)', 'A soldier, then a monk on the island of Lérins, off Cannes', 'Reposed in peace at Lérins (c. 445)', '24 May'],
    'gregory-dialogist': ['In Rome, c. 540', 'Rome, as a monk and then its bishop (590); also in Constantinople as envoy', 'Reposed in peace in Rome (604)', '12 March'],
    isaac: ['In Beth Qatraye, by the Persian Gulf (Qatar), c. 613', 'Bishop of Nineveh for five months; then a hermit in the mountains of Khuzistan (Iran)', 'Reposed in peace, blind in old age, at the monastery of Rabban Shabur (c. 700)', '28 January'],
    'cyril-phil': ['In Thessalonica, 827', 'Constantinople, as a teacher of philosophy; sent to the Arabs at Samarra (c. 851) and to the Khazars; with his brother St Methodius in Great Moravia; Rome', 'Reposed in peace in Rome as the monk Cyril, 14 February 869; buried in the Basilica of St Clement', '11 May (with St Methodius); 14 February'],
    'abu-qurrah': ['In Edessa, Mesopotamia, c. 750', 'Probably a monk of the Monastery of St Sabbas; Bishop of Harran (c. 795 – c. 812); he travelled as far as Egypt and Armenia, and is said to have debated before the caliph al-Ma’mun', 'Reposed c. 825', 'Not in the calendar of saints; honoured as an Orthodox bishop and teacher'],
    palamas: ['In Constantinople, 1296', 'Mount Athos, as a monk and teacher of stillness (hesychasm); Thessalonica, as its Archbishop (from 1347); a captive of the Turks in Asia Minor (1354–1355)', 'Reposed in peace in Thessalonica, 14 November 1359', '14 November; the Second Sunday of Great Lent'],
    damascene: ['In Damascus, Syria, c. 675', 'Damascus, at the caliph\\u2019s court; then the monastery of St Sabbas (Mar Saba) near Jerusalem', 'Reposed in peace at Mar Saba (749)', '4 December'],
    didache: ['', 'Written in Syria or Palestine', '', ''],
    hermas: ['', 'Rome', '', '']
  };
  function bio(id, box) {
    var b = BIO[id]; if (!b) return;
    var dl = el('dl', 'kjt-hf__bio');
    [['Born', b[0]], ['Where he lived', b[1]], ['Repose', b[2]], ['Feast', b[3]]].forEach(function (r) {
      if (!r[1]) return; if (id === 'didache' && r[0] === 'Where he lived') r[0] = 'Where it was written'; if (id === 'hermas' && r[0] === 'Where he lived') r[0] = 'Where it was written';
      dl.appendChild(el('dt', '', T(r[0]))); dl.appendChild(el('dd', '', r[1]));
    });
    if (dl.children.length) box.appendChild(dl);
  }

  window.KJT_FATHER_FACE = function (id) { return PORTRAIT[id] && IMG ? IMG + id + '.webp?v=1' : ''; };
  function ajax() { return CFG.ajax || '/wp-admin/admin-ajax.php'; }
  function T(x) { try { return (window.KJTB_T && window.KJTB_T(x)) || x; } catch (e) { return x; } }
  function el(tag, cls, text) { var n = document.createElement(tag); if (cls) n.className = cls; if (text != null) n.textContent = text; return n; }
  function btn(cls, text, fn) { var b = el('button', cls, text); b.type = 'button'; b.addEventListener('click', fn); return b; }
  function store(k, v) { try { if (v === undefined) return JSON.parse(localStorage.getItem('kjt_hf_' + k) || 'null'); localStorage.setItem('kjt_hf_' + k, JSON.stringify(v)); } catch (e) { return null; } }
  function url(op, p) { var u = new URL(ajax(), location.href); u.search = new URLSearchParams(Object.assign({ action: 'kjtb_data', op: op, v: LIBV }, p || {})); return u.href; }
  function get(op, p) { return fetch(url(op, p), { credentials: 'omit' }).then(function (r) { return r.json(); }).then(function (j) { if (!j || !j.success) throw new Error((j && j.data && j.data.message) || 'error'); return j.data; }); }

  var ERAS = [
    ['The Apostolic Fathers', 'Disciples of the Apostles, and the first writings after the New Testament.', ['didache', 'clement-rome', 'ignatius', 'polycarp', 'diognetus', 'barnabas', 'hermas']],
    ['Before the Council of Nicaea', 'Martyrs and teachers of the second and third centuries.', ['justin', 'irenaeus', 'athenagoras', 'theophilus', 'hippolytus', 'cyprian', 'thaumaturgus', 'dionysius-alex', 'methodius']],
    ['The great Fathers of the fourth century', 'The age of the Creed: the Trinity and the Holy Spirit defended, and the desert in bloom.', ['athanasius', 'ephrem', 'aphrahat', 'basil', 'cyril-jer', 'nazianzen', 'nyssa', 'macarius', 'hilary', 'ambrose', 'chrysostom']],
    ['The fifth century and after', 'Christ, true God and true man; the monks; and the Orthodox faith set out.', ['augustine', 'cassian', 'cyril-alex', 'leo', 'vincent', 'gregory-dialogist', 'isaac', 'damascene']],
    ['Later Fathers', 'Witnesses of the faith among the Arabs, the Slavs and the Turks.', ['cyril-phil', 'abu-qurrah', 'palamas']],
    ['The Holy Councils', 'The Creed, the definitions and the canons of the Ecumenical and local Councils.', ['councils']],
    /* 4.67.0: free classics as in AndBible's library; not Fathers of the Church */
    ['Other Christian classics', 'Free books by later Christian writers, not Fathers of the Church: read them with discernment, in the light of the Fathers.', ['chesterton']]
  ];
  var ABOUT = {
    'didache': 'The Teaching of the Twelve Apostles: the oldest Christian handbook, on the two ways, Baptism and the Eucharist.',
    'clement-rome': 'Bishop of Rome after the Apostles; his letter calls the Corinthians back to peace and order.',
    'ignatius': 'Bishop of Antioch, disciple of St John; wrote seven letters on his way to martyrdom in Rome.',
    'polycarp': 'Bishop of Smyrna, disciple of St John, martyred by fire in old age.',
    'diognetus': 'A beautiful early defence of the Christian life: Christians are in the world as the soul is in the body.',
    'barnabas': 'An early letter reading the Old Testament in the light of Christ.',
    'hermas': 'Visions, commandments and parables on repentance, read in the early Church.',
    'justin': 'Philosopher who found Christ; defended the faith before the emperors and was martyred in Rome.',
    'irenaeus': 'Bishop of Lyons, disciple of St Polycarp; refuted the Gnostics and taught the apostolic faith.',
    'athenagoras': 'Athenian philosopher who defended the Christians and the resurrection of the body.',
    'theophilus': 'Bishop of Antioch; the first to use the word "Trinity".',
    'hippolytus': 'Teacher in Rome; wrote on Christ and the Antichrist and against the heresies.',
    'cyprian': 'Bishop of Carthage and martyr; on the unity of the Church and the Lord’s Prayer.',
    'thaumaturgus': 'Bishop of Neocaesarea, the Wonderworker; his Creed was given to him by the Mother of God and St John.',
    'dionysius-alex': 'Bishop of Alexandria, called "the Great", pastor in times of persecution and plague.',
    'methodius': 'Bishop and martyr; the Banquet of the Ten Virgins, in praise of purity.',
    'athanasius': 'Archbishop of Alexandria, the pillar of Orthodoxy against Arius; On the Incarnation.',
    'ephrem': 'Deacon of Edessa, the harp of the Spirit; hymns and homilies.',
    'aphrahat': 'The Persian Sage, the earliest Syriac Father whose writings we have.',
    'basil': 'Archbishop of Caesarea; On the Holy Spirit, the Six Days of Creation, the monastic Rules.',
    'cyril-jer': 'Archbishop of Jerusalem; his lectures prepared the newly baptised for the Mysteries.',
    'nazianzen': 'Archbishop of Constantinople, the Theologian; the Five Theological Orations.',
    'nyssa': 'Bishop of Nyssa, brother of St Basil; on the soul, the resurrection and the life of virtue.',
    'macarius': 'The Great, of Egypt: the Fifty Spiritual Homilies on prayer and the heart.',
    'hilary': 'Bishop of Poitiers, the Athanasius of the West; On the Trinity.',
    'ambrose': 'Bishop of Milan; on the Mysteries, the Holy Spirit, and the duties of the clergy.',
    'chrysostom': 'Archbishop of Constantinople, the Golden Mouth; homilies on the whole New Testament.',
    'augustine': 'Bishop of Hippo; the Confessions, the City of God and his homilies on the Psalms and St John.',
    'cassian': 'Brought the wisdom of the Egyptian desert to the West; the Conferences and the Institutes.',
    'cyril-alex': 'Archbishop of Alexandria; defended the Mother of God and the one Christ at Ephesus.',
    'leo': 'Pope of Rome; his Tome was received at Chalcedon: "Peter has spoken through Leo".',
    'vincent': 'Monk of Lérins: the faith "believed everywhere, always and by all".',
    'gregory-dialogist': 'Pope of Rome; the Pastoral Rule, the Dialogues and the Morals on Job.',
    'isaac': 'Bishop of Nineveh, the Syrian; on stillness, prayer and the mercy of God.',
    'damascene': 'Monk of Mar Saba; The Fount of Knowledge, with its Exact Exposition of the Orthodox Faith.',
    'cyril-phil': 'Equal-to-the-Apostles, Enlightener of the Slavs with his brother St Methodius; he defended the Holy Trinity before Muslim scholars at the caliph’s court.',
    'abu-qurrah': 'Bishop of Harran and Arabic-speaking teacher of the Orthodox faith; he answered Muslims in their own language.',
    'palamas': 'Archbishop of Thessalonica, teacher of prayer and of the uncreated light; a captive of the Turks, he spoke with them about Christ.',
    'councils': 'The Creed of Nicaea and Constantinople, and the decrees and canons of the Councils.',
    'chesterton': 'English writer, not an Orthodox Christian (an Anglican, later a Roman Catholic). In Orthodoxy he tells how he came to believe the Creed, the faith of the Church, as the truest answer to the riddles of life.'
  };


  /* 4.52.0 · Topics: what each writing is about (one to four topics), to choose what to read */
  var TOPICS = [
    ['begin', '🌱', 'Good places to begin'], ['prayer', '🙏', 'Prayer'], ['repent', '💧', 'Repentance'], ['virtue', '🕊', 'Virtues and the spiritual life'],
    ['passions', '⚔', 'Passions and spiritual struggle'], ['trinity', '✦', 'The Holy Trinity and the Holy Spirit'], ['christ', '✝', 'Christ: Incarnation, Cross and Resurrection'],
    ['theotokos', '🌹', 'The Mother of God'], ['church', '⛪', 'The Church and her unity'], ['councils', '📜', 'Councils, creeds and canons'],
    ['mysteries', '🍞', 'Baptism, the Eucharist and the Mysteries'], ['scripture', '📖', 'Explaining the Scriptures'], ['creation', '🌍', 'Creation and man'],
    ['last', '⏳', 'Death, resurrection and the life to come'], ['martyrs', '👑', 'Martyrs and lives of saints'], ['monastic', '⛰', 'Monastic life and virginity'],
    ['family', '🏠', 'Marriage, widows and family'], ['alms', '🤲', 'Almsgiving, wealth and the poor'], ['clergy', '🗝', 'Priests and bishops'],
    ['heresy', '🛡', 'Defending the faith against heresies'], ['pagans', '🏛', 'Answering pagans and seekers'], ['feasts', '🕯', 'Feasts and hymns'], ['islam', '💬', 'The Fathers and Islam'], ['letters', '✉', 'Letters']
  ];
  var TOPIC = {}; TOPICS.forEach(function (t) { TOPIC[t[0]] = t; });
  var TAGS = (function () {
    var src = {
      'didache': { 'didache': 'begin church mysteries' },
      'clement-rome': { 'first-epistle-to-the-corinthians': 'church virtue letters' },
      'ignatius': { 'epistle-to-polycarp': 'clergy virtue letters', 'epistle-to-polycarp-syriac': 'clergy letters', 'epistle-to-the-ephesians': 'church christ letters', 'epistle-to-the-magnesians': 'church christ letters', 'epistle-to-the-philadelphians': 'church mysteries letters', 'epistle-to-the-romans': 'begin martyrs letters', 'epistle-to-the-smyrnaeans': 'christ mysteries letters', 'epistle-to-the-trallians': 'church christ letters', 'second-epistle-to-the-ephesians-syriac': 'church letters', 'the-martyrdom-of-ignatius': 'martyrs', 'third-epistle-syriac': 'letters' },
      'polycarp': { 'epistle-to-the-philippians': 'virtue letters', 'martyrdom-of-polycarp': 'begin martyrs' },
      'diognetus': { 'the-epistle-to-diognetus': 'begin pagans' },
      'barnabas': { 'the-epistle-of-barnabas': 'scripture' },
      'hermas': { 'translation-anf-first-book-visions': 'repent', 'translation-anf-second-book-commandments': 'virtue repent', 'translation-anf-third-book-similitudes': 'repent church' },
      'justin': { 'dialogue-with-trypho': 'scripture christ', 'discourse-to-the-greeks': 'pagans', 'exhortation-to-the-greeks': 'pagans', 'fragments-from-lost-writings': 'pagans', 'on-the-resurrection-fragments': 'last', 'on-the-sovereignty-of-god': 'pagans', 'the-first-apology': 'begin pagans mysteries', 'the-martyrdom-of-the-holy-martyrs': 'martyrs', 'the-second-apology': 'pagans martyrs' },
      'irenaeus': { 'fragments-from-the-lost-writings-of-irenaeus': 'church', 'irenaeus-against-heresies-book-1': 'heresy', 'irenaeus-against-heresies-book-2': 'heresy', 'irenaeus-against-heresies-book-3': 'heresy christ church', 'irenaeus-against-heresies-book-4': 'heresy scripture', 'irenaeus-against-heresies-book-5': 'heresy last', 'the-proof-of-the-apostolic-preaching': 'begin christ scripture' },
      'athenagoras': { 'a-plea-for-the-christians': 'pagans trinity', 'on-the-resurrection-of-the-dead': 'last' },
      'theophilus': { 'theophilus-to-autolycus-book-1': 'pagans', 'theophilus-to-autolycus-book-2': 'pagans creation', 'theophilus-to-autolycus-book-3': 'pagans' },
      'hippolytus': { 'fragments-dogmatical-and-historical': 'christ', 'fragments-exegetical-fragments-from-commentaries-on-various-books-of-s': 'scripture', 'on-christ-and-antichrist': 'last scripture', 'the-refutation-of-all-heresies': 'heresy' },
      'cyprian': { 'letters': 'letters church', 'the-seventh-council-of-carthage-under-cyprian': 'councils mysteries', 'treatise-1-on-the-unity-of-the-church': 'begin church', 'treatise-2-on-the-dress-of-virgins': 'monastic', 'treatise-3-on-the-lapsed': 'repent church', 'treatise-4-on-the-lord-s-prayer': 'begin prayer', 'treatise-5-an-address-to-demetrianus': 'pagans', 'treatise-6-on-the-vanity-of-idols': 'pagans', 'treatise-7-on-the-mortality': 'last', 'treatise-8-on-works-and-alms': 'alms', 'treatise-9-on-the-advantage-of-patience': 'virtue', 'treatise-10-on-jealousy-and-envy': 'passions', 'treatise-11-exhortation-to-martyrdom-addressed-to-fortunatus': 'martyrs', 'treatise-12-three-books-of-testimonies-against-the-jews': 'scripture christ' },
      'thaumaturgus': { 'a-declaration-of-faith': 'trinity', 'a-metaphrase-of-the-book-of-ecclesiastes': 'scripture', 'canonical-epistle': 'councils repent', 'homily-concerning-the-holy-mother-of-god-ever-virgin': 'theotokos feasts', 'the-oration-and-panegyric-addressed-to-origen': 'virtue' },
      'dionysius-alex': { 'a-commentary-on-the-beginning-of-ecclesiastes': 'scripture', 'an-exposition-of-luke-22-46-etc': 'scripture prayer', 'containing-epistles-or-fragments-of-epistles': 'letters church', 'containing-various-sections-of-the-works': 'trinity', 'of-the-one-substance': 'trinity', 'on-john-8-12': 'scripture', 'on-luke-22-42-etc': 'scripture christ', 'on-the-reception-of-the-lapsed-to-penitence': 'repent church', 'the-gospel-according-to-luke': 'scripture' },
      'methodius': { 'concerning-free-will': 'creation', 'de-cibis': 'scripture', 'de-vita': 'last', 'discourse-1-marcella': 'monastic', 'discourse-2-theophila': 'monastic family', 'discourse-3-thaleia': 'monastic', 'discourse-5-thallousa': 'monastic', 'discourse-6-agathe': 'monastic', 'discourse-7-procilla': 'monastic', 'discourse-8-thekla': 'monastic', 'discourse-9-tusiane': 'monastic', 'discourse-10-domnina': 'monastic', 'discourse-11-arete': 'monastic', 'fragments': 'creation', 'from-the-discourse-on-the-resurrection': 'last', 'on-leprosy': 'scripture', 'oration-concerning-simeon-and-anna': 'feasts theotokos', 'oration-on-the-psalms': 'scripture', 'some-other-fragments-of-the-same-methodius': 'creation', 'the-banquet-of-the-ten-virgins': 'monastic', 'three-fragments-from-the-homily-on-the-cross-and-passion-of-christ': 'christ' },
      'athanasius': { 'against-the-heathen': 'pagans', 'circular-letter': 'letters heresy', 'council-of-nicaea': 'councils', 'councils-of-ariminum-and-seleucia': 'councils heresy', 'de-decretis-or-defence-of-the-nicene-definition': 'councils trinity', 'defence-against-the-arians': 'heresy church', 'defence-before-constantius': 'church', 'defence-of-his-flight': 'clergy', 'deposition-of-arius': 'heresy councils', 'four-discourses-against-the-arians': 'trinity christ heresy', 'history-of-the-arians': 'heresy church', 'letters-of-athanasius': 'letters trinity feasts', 'life-of-antony': 'begin monastic', 'on-luke-10-22-matt-11-27': 'scripture trinity', 'on-the-incarnation-of-the-word': 'begin christ', 'on-the-opinion-of-dionysius': 'trinity', 'statement-of-faith': 'trinity', 'to-the-bishops-of-africa': 'councils', 'to-the-bishops-of-egypt': 'heresy', 'tome-or-synodal-letter-to-the-people-of-antioch': 'councils church' },
      'ephrem': { 'against-bardaisan-s-domnus': 'heresy', 'against-mani': 'heresy', 'against-marcion-1': 'heresy', 'against-marcion-2': 'heresy', 'against-marcion-3': 'heresy', 'discourse-to-hypatius-1': 'heresy', 'discourse-to-hypatius-2': 'heresy', 'discourse-to-hypatius-3': 'heresy', 'discourse-to-hypatius-4': 'heresy', 'discourse-to-hypatius-5': 'heresy', 'fifteen-hymns-for-the-feast-of-the-epiphany': 'feasts mysteries', 'homily-on-admonition-and-repentance': 'repent', 'homily-on-our-lord': 'christ', 'homily-on-the-sinful-woman': 'repent scripture', 'nineteen-hymns-on-the-nativity-of-christ-in-the-flesh': 'feasts christ theotokos', 'on-virginity': 'monastic', 'other-beatitudes': 'virtue', 'stanzas-against-bardaisan': 'heresy', 'the-pearl-seven-hymns-on-the-faith': 'christ feasts' },
      'aphrahat': { 'demonstration-2-on-love': 'virtue', 'demonstration-7-on-penitents': 'repent', 'on-faith': 'virtue', 'the-demonstrations': 'virtue scripture' },
      'basil': { 'address-to-young-men-on-the-right-use-of-greek-literature': 'begin virtue', 'letters': 'letters trinity church', 'on-the-spirit': 'trinity', 'the-hexaemeron': 'creation scripture', 'the-longer-rules': 'monastic' },
      'cyril-jer': { 'catechetical-lectures': 'begin mysteries trinity' },
      'nazianzen': { 'letters': 'letters christ', 'orations': 'trinity feasts' },
      'nyssa': { 'against-eunomius': 'trinity heresy', 'answer-to-eunomius-second-book': 'trinity heresy', 'funeral-oration-on-meletius': 'clergy last', 'letters': 'letters', 'life-of-st-macrina': 'begin monastic last', 'on-not-three-gods': 'trinity', 'on-infants-early-deaths': 'last', 'on-pilgrimages': 'virtue', 'on-the-baptism-of-christ': 'mysteries feasts', 'on-the-faith': 'trinity', 'on-the-holy-spirit-against-the-followers-of-macedonius': 'trinity', 'on-the-holy-trinity-and-of-the-godhead-of-the-holy-spirit': 'trinity', 'on-the-making-of-man': 'creation', 'on-the-soul-and-the-resurrection': 'last', 'on-virginity': 'monastic', 'the-great-catechism': 'begin christ mysteries' },
      'macarius': { 'fifty-spiritual-homilies': 'prayer passions virtue' },
      'ambrose': { 'concerning-repentance': 'repent', 'concerning-the-mysteries': 'mysteries', 'concerning-virgins': 'monastic', 'concerning-widows': 'family', 'exposition-of-the-christian-faith': 'trinity heresy', 'letters': 'letters church', 'on-paradise': 'creation scripture', 'on-the-blessings-of-the-patriarchs': 'scripture', 'on-the-decease-of-his-brother-saytrus': 'last', 'on-the-duties-of-the-clergy': 'clergy virtue', 'on-the-harmony-of-matthew-and-luke-in-the-genealogy-of-christ': 'scripture christ', 'on-the-holy-spirit': 'trinity', 'on-the-instruction-of-the-virgin-and-the-perpetual-virginity-of-mary': 'theotokos monastic', 'on-the-sacrament-of-the-incarnation-of-the-lord': 'christ', 'on-the-sacraments': 'mysteries', 'on-tobit': 'scripture alms', 'sermon-against-auxentius-on-the-giving-up-of-the-basilicas': 'church', 'the-memorial-of-symmachus': 'pagans', 'the-six-days-of-creation': 'creation scripture' },
      'chrysostom': { 'a-treatise-to-prove-that-no-one-can-harm-the-man-who-does-not-injure-h': 'begin virtue', 'against-marcionists-and-manichaeans': 'heresy', 'an-exhortation-to-theodore-after-his-fall': 'repent monastic', 'concerning-lowliness-of-mind': 'virtue', 'correspondence-of-st-chrysostom-with-innocent-bishop-of-rome': 'letters church', 'eulogy-saint-ignatius': 'martyrs', 'four-discourses-chiefly-on-the-parable-of-the-rich-man-and-lazarus': 'alms last scripture', 'homilies': 'virtue', 'homilies-concerning-the-power-of-demons': 'passions', 'homilies-concerning-the-statues': 'repent virtue', 'homilies-on-1-corinthians': 'scripture', 'homilies-on-1-thessalonians': 'scripture', 'homilies-on-1-timothy': 'scripture clergy', 'homilies-on-2-corinthians': 'scripture', 'homilies-on-2-thessalonians': 'scripture', 'homilies-on-2-timothy': 'scripture', 'homilies-on-colossians': 'scripture', 'homilies-on-ephesians': 'scripture family', 'homilies-on-eutropius': 'repent', 'homilies-on-hebrews': 'scripture', 'homilies-on-john': 'scripture', 'homilies-on-matthew': 'scripture', 'homilies-on-philemon': 'scripture', 'homilies-on-philippians': 'scripture', 'homilies-on-romans': 'scripture', 'homilies-on-the-acts-of-the-apostles': 'scripture', 'homilies-on-titus': 'scripture clergy', 'instructions-to-catechumens': 'begin mysteries', 'letter-to-a-young-widow': 'family', 'letters-to-olympias': 'letters virtue', 'on-the-holy-martyr-s-babylas': 'martyrs', 'to-castus-valerius-diophantus-cyriacus': 'letters', 'to-those-who-had-not-attended-the-assembly': 'church', 'treatise-on-the-priesthood': 'begin clergy' },
      'augustine': { 'a-letter-addressed-to-the-count-valerius': 'family letters', 'a-treatise-concerning-the-correction-of-the-donatists': 'church heresy', 'a-treatise-on-faith-and-the-creed': 'begin trinity', 'acts-or-disputation-against-fortunatus': 'heresy', 'against-lying': 'virtue', 'against-the-epistle-of-manichaeus-called-fundamental': 'heresy', 'concerning-faith-of-things-not-seen': 'virtue', 'concerning-the-nature-of-good-against-the-manichaeans': 'heresy creation', 'concerning-two-souls': 'heresy creation', 'confessions': 'begin repent prayer', 'enchiridion-on-faith-hope-and-love': 'begin virtue', 'exposition-of-certain-propositions-from-the-epistle-to-the-romans': 'scripture', 'in-answer-to-the-letters-of-petilian': 'heresy church', 'letters': 'letters', 'of-holy-virginity': 'monastic', 'of-the-morals-of-the-catholic-church': 'virtue church', 'of-the-work-of-monks': 'monastic', 'on-baptism': 'mysteries heresy', 'on-care-to-be-had-for-the-dead': 'last', 'on-christian-doctrine': 'scripture', 'on-continence': 'virtue', 'on-lying': 'virtue', 'on-patience': 'virtue', 'on-the-catechising-of-the-uninstructed': 'clergy begin', 'on-the-creed': 'trinity', 'on-the-good-of-marriage': 'family', 'on-the-good-of-widowhood': 'family', 'on-the-morals-of-the-manichaeans': 'heresy', 'on-the-profit-of-believing': 'pagans', 'on-the-psalms': 'scripture prayer', 'on-the-trinity': 'trinity', 'our-lord-s-sermon-on-the-mount': 'scripture virtue', 'prayer-of-st-augustin': 'prayer', 'reply-to-faustus-the-manichaean': 'heresy scripture', 'sermons-on-selected-lessons-of-the-new-testament': 'scripture', 'ten-homilies-on-the-first-epistle-of-john': 'scripture virtue', 'the-city-of-god': 'pagans last', 'the-enchiridion': 'virtue', 'the-harmony-of-the-gospels': 'scripture', 'tractates-on-john': 'scripture', 'two-books-of-soliloquies': 'prayer' },
      'cassian': { 'conferences-of-john-cassian-part-i': 'monastic prayer passions', 'conferences-of-john-cassian-part-ii': 'monastic virtue', 'conferences-of-john-cassian-part-iii': 'monastic virtue', 'the-seven-books-on-the-incarnation-of-the-lord': 'christ heresy', 'the-twelve-books-on-the-institutes-of-the-coenobia': 'monastic passions' },
      'cyril-alex': { 'against-diodore-of-tarsus-and-theodore-of-mopsuestia': 'christ heresy', 'against-the-synousiasts-fragments': 'christ', 'commentary-on-the-gospel-of-john': 'scripture christ', 'commentary-on-the-gospel-of-luke': 'scripture', 'five-tomes-against-nestorius': 'christ theotokos heresy', 'scholia-on-the-incarnation-of-the-only-begotten': 'christ', 'that-christ-is-one': 'christ' },
      'leo': { 'letters': 'letters christ church', 'sermons': 'feasts christ' },
      'vincent': { 'the-commonitory': 'begin church heresy' },
      'hilary': { 'homilies-on-the-psalms': 'scripture', 'on-the-councils-or-the-faith-of-the-easterns': 'councils trinity', 'on-the-trinity': 'trinity' },
      'gregory-dialogist': { 'dialogues': 'martyrs last', 'morals-on-the-book-of-job': 'scripture virtue', 'register-of-epistles': 'letters church', 'the-book-of-pastoral-rule': 'clergy' },
      'isaac': { 'mystic-treatises': 'begin prayer monastic passions' },
      'damascene': { 'philosophical-chapters': 'christ trinity', 'on-heresies': 'heresy islam church', 'disputation-between-a-christian-and-a-saracen': 'islam christ', 'an-exact-exposition-of-the-orthodox-faith': 'begin trinity christ' },
      'cyril-phil': { 'debate-with-the-saracens': 'islam trinity' },
      'abu-qurrah': { 'from-the-debates-with-the-saracens': 'islam christ' },
      'councils': { 'council-of-ancyra-of-314': 'councils repent', 'council-of-carthage-of-257': 'councils mysteries', 'council-of-carthage-of-419': 'councils', 'council-of-chalcedon-of-451': 'councils christ', 'council-of-constantinople-of-381': 'councils trinity', 'council-of-constantinople-of-553': 'councils christ', 'council-of-constantinople-of-681': 'councils christ', 'council-of-ephesus': 'councils theotokos christ', 'council-of-gangra': 'councils family', 'council-of-laodicea': 'councils', 'council-of-neocaesarea-of-315': 'councils', 'council-of-nicaea-of-325': 'begin councils trinity', 'council-of-nicaea-of-787': 'councils church', 'council-of-sardica-of-343': 'councils clergy', 'quinisext-council': 'councils', 'synod-of-antioch-of-341': 'councils' }
    }, out = {};
    Object.keys(src).forEach(function (f) { Object.keys(src[f]).forEach(function (w) { out[f + '/' + w] = src[f][w].split(' '); }); });
    return out;
  })();
  function tagsOf(f, w) { return TAGS[f + '/' + w] || []; }
  /* single parts of a writing that belong to a topic (Father, writing, part) */
  var PARTS = { islam: [['damascene', 'on-heresies', 5, 'On Heresies, 101: The Ishmaelites']] };
  /* a Father's topics: the most frequent among his writings ("Letters" and "Good places to begin" left out) */
  function topicsOf(f) {
    var n = {}; f.works.forEach(function (w) { tagsOf(f.id, w.id).forEach(function (t) { if (t !== 'letters' && t !== 'begin') n[t] = (n[t] || 0) + 1; }); });
    return Object.keys(n).sort(function (a, b) { return n[b] - n[a] || TOPICS.indexOf(TOPIC[a]) - TOPICS.indexOf(TOPIC[b]); }).slice(0, 5);
  }
  function topicLabel(id) { var t = TOPIC[id]; return t ? t[1] + ' ' + T(t[2]) : id; }
  /* the topic chips; pick(id) when one is chosen */
  function topicChips(pick, only) {
    var row = el('div', 'kjt-hf__topics');
    TOPICS.forEach(function (t) { if (only && only.indexOf(t[0]) < 0) return; var b = btn('kjt-hf__topic', '', function () { pick(t[0]); }); b.appendChild(el('span', 'kjt-hf__ti', t[1])); b.appendChild(document.createTextNode(T(t[2]))); b.dataset.t = t[0]; row.appendChild(b); });
    return row;
  }
  /* 4.56.0 · Read by topic: a grid of coloured tiles (the first eight, then "All topics"), each with how many writings it has */
  var TCOL = [['#7a5bb5', '#b59be0'], ['#2e86c1', '#5dc1b9'], ['#e08a1e', '#f3c548'], ['#2e9e6b', '#7ccf8f'], ['#c0392b', '#f08a7a'], ['#8e2438', '#d06a8a'], ['#0b7778', '#5dc1b9'], ['#8b5a2b', '#e0b97a']];
  function topicCount(cat, id) {
    var n = 0; (cat || []).forEach(function (f) { f.works.forEach(function (w) { if (tagsOf(f.id, w.id).indexOf(id) >= 0) n++; }); });
    return n + (PARTS[id] || []).length;
  }
  function topicGrid(cat, pick) {
    var wrap = el('div', 'kjt-hf__tgrid'), grid = el('div', 'kjt-hf__tg'), open = false;
    try { open = sessionStorage.getItem('kjt_hf_tall') === '1'; } catch (e) {}
    var list = TOPICS.map(function (t) { return [t, topicCount(cat, t[0])]; }).filter(function (x) { return x[1] > 0; });
    list.forEach(function (x, i) {
      var t = x[0], c = TCOL[i % TCOL.length], b = btn('kjt-hf__tile', '', function () { pick(t[0]); });
      b.style.setProperty('--c1', c[0]); b.style.setProperty('--c2', c[1]); b.dataset.t = t[0];
      b.appendChild(el('span', 'kjt-hf__tile-i', t[1])); b.appendChild(el('strong', '', T(t[2])));
      b.appendChild(el('small', '', x[1] + ' ' + T(x[1] === 1 ? 'writing' : 'writings')));
      if (i >= 8) b.classList.add('kjt-hf__tile--more');
      grid.appendChild(b);
    });
    wrap.appendChild(grid);
    if (list.length > 8) {
      var more = btn('kjt-hf__tmore', '', function () { open = !open; paint(); try { sessionStorage.setItem('kjt_hf_tall', open ? '1' : '0'); } catch (e) {} });
      var paint = function () { wrap.classList.toggle('is-open', open); more.textContent = open ? '▴ ' + T('Fewer topics') : '▾ ' + T('All topics') + ' (' + list.length + ')'; };
      paint(); wrap.appendChild(more);
    }
    return wrap;
  }
  /* the writings on one topic, Father by Father (in the order of the eras); open(fid, wid) to read */
  function topicList(cat, id, open) {
    var box = el('div', 'kjt-hf__tlist'), byId = {}; (cat || []).forEach(function (f) { byId[f.id] = f; });
    ERAS.forEach(function (e) { e[2].forEach(function (fid) { var f = byId[fid]; if (!f) return;
      var ws = f.works.filter(function (w) { return tagsOf(fid, w.id).indexOf(id) >= 0; }); if (!ws.length && !(PARTS[id] || []).some(function (x) { return x[0] === fid; })) return;
      var sec = el('section', 'kjt-hf__tfather'), h = el('p', 'kjt-hf__tname'); h.appendChild(face(fid, 'kjt-hf__tface')); var hn = el('span'); hn.appendChild(el('strong', '', f.name)); hn.appendChild(el('small', '', life(f))); h.appendChild(hn); sec.appendChild(h);
      (PARTS[id] || []).forEach(function (x) { if (x[0] !== fid || ws.some(function (w) { return w.id === x[1] && false; })) return; var b = btn('kjt-hf__work kjt-hf__work--part', '', function () { open(fid, x[1], x[2]); }); b.appendChild(el('strong', '', x[3])); b.appendChild(el('small', '', T('One part of the writing'))); sec.appendChild(b); });
      ws.forEach(function (w) { var b = btn('kjt-hf__work', '', function () { open(fid, w.id); }); b.appendChild(el('strong', '', w.t)); var more = tagsOf(fid, w.id).filter(function (t) { return t !== id; }).map(topicLabel).join(' · '); b.appendChild(el('small', '', (w.n > 1 ? w.n + ' ' + T('parts') : '') + (w.n > 1 && more ? ' · ' : '') + more)); sec.appendChild(b); });
      box.appendChild(sec); }); });
    if (!box.children.length) box.appendChild(el('p', 'kjt-hf__wait', T('Nothing found.')));
    return box;
  }

  function mount(root, opt) {
    opt = opt || {};
    var page = !opt.app, cat = null, kept = store('kept') || {}, size = store('size') || 0;
    root.innerHTML = ''; root.classList.add('kjt-hf');
    var view = el('div', 'kjt-hf__view'); root.appendChild(view);
    function setTitle(t) { if (opt.title) opt.title(t); }
    /* where we are: [] list, [f] a Father, [f, w, n] a work at part n */
    var stack = [];
    function go(to, replace) {
      var was = stack.length; stack = to;
      if (page) { var h = '#/' + to.join('/'); if (location.hash !== h) { try { if (replace) history.replaceState(null, '', h); else history.pushState(null, '', h); } catch (e) { location.hash = h; } } }
      else if (!replace && to.length && !was && opt.sub) opt.sub(); /* the app: one step back at a time, from wherever you are */
      draw();
    }
    if (page) window.addEventListener('popstate', function () { fromHash(); draw(); });
    else if (opt.onBack) opt.onBack(function () { if (!stack.length) return false; stack = stack.length >= 2 ? [stack[0]] : []; draw(); if (stack.length && opt.sub) opt.sub(); return true; });
    function fromHash() { var m = /^#\/(.*)$/.exec(location.hash || ''); stack = m && m[1] ? m[1].split('/').filter(Boolean).map(decodeURIComponent) : []; if (stack[2]) stack[2] = +stack[2] || 0; }
    if (page) fromHash();
    function loading() { view.innerHTML = ''; view.appendChild(el('p', 'kjt-hf__wait', T('Loading…'))); }
    function failed() { view.innerHTML = ''; view.appendChild(el('p', 'kjt-hf__wait', T('Open this once with internet: it is then kept on this device.'))); }
    function father(id) { return (cat || []).filter(function (f) { return f.id === id; })[0]; }
    function draw() {
      kept = store('kept') || {}; /* 4.97.0: kept or taken off in the Library meanwhile */
      if (!cat) { loading(); get('lib_index').then(function (c) { cat = c; draw(); }, failed); return; }
      if (stack.length && /^~/.test(stack[0])) return drawTopic(stack[0].slice(1));
      if (stack.length >= 2) return drawWork(stack[0], stack[1], +stack[2] || 0);
      if (stack.length === 1 && father(stack[0])) return drawFather(father(stack[0]));
      drawIndex();
    }
    function card(f) {
      var b = btn('kjt-hf__card', '', function () { go([f.id]); });
      b.appendChild(face(f.id, 'kjt-hf__face'));
      var tx = el('span', 'kjt-hf__ctext');
      tx.appendChild(el('strong', '', f.name)); tx.appendChild(el('small', 'kjt-hf__when', life(f)));
      if (ABOUT[f.id]) tx.appendChild(el('span', 'kjt-hf__about', T(ABOUT[f.id])));
      var n = f.works.length; tx.appendChild(el('span', 'kjt-hf__count', n + ' ' + T(n === 1 ? 'work' : 'works') + (kept[f.id] ? ' · ✓ ' + T('On this device') : '')));
      b.appendChild(tx);
      return b;
    }
    var toTopics = false;
    function drawIndex() {
      setTitle(T('The Church Fathers')); view.innerHTML = '';
      var head = el('div', 'kjt-hf__intro');
      head.appendChild(el('p', '', T('The writings of the Church Fathers, from the disciples of the Apostles to St John of Damascus, and the Holy Councils. Read them here, or keep them on your device to read without internet.')));
      head.appendChild(el('p', 'kjt-hf__note', T('In English: the classic translations of the Ante-Nicene and Nicene and Post-Nicene Fathers (Schaff and Wace), free for everyone to read.')));
      view.appendChild(head);
      var last = store('last');
      if (last && father(last.f)) {
        var lf = father(last.f), lw = lf.works.filter(function (w) { return w.id === last.w; })[0];
        if (lw) { var c = btn('kjt-hf__continue', '', function () { go([last.f, last.w, last.n || 0]); }); c.appendChild(face(last.f, 'kjt-hf__cface')); var ct = el('span', 'kjt-hf__ctext'); ct.appendChild(el('span', 'kjt-hf__k', '📖 ' + T('Continue reading'))); ct.appendChild(el('strong', '', lw.t)); ct.appendChild(el('small', '', lf.name + (last.t ? ' · ' + last.t : ''))); c.appendChild(ct); view.appendChild(c); }
      }
      var q = el('input', 'kjt-hf__search'); q.type = 'search'; q.placeholder = T('Find a Father or a work…'); view.appendChild(q);
      var th = el('h3', 'kjt-hf__th', T('Read by topic')); view.appendChild(th); var tg = topicGrid(cat, function (t) { go(['~' + t]); }); view.appendChild(tg);
      if (toTopics) { toTopics = false; setTimeout(function () { th.scrollIntoView({ block: 'start', behavior: 'smooth' }); }, 60); }
      /* 4.77.0: the Fathers in their eras, or every Father by name (A to Z), as in the Linux app */
      var how = store('how') === 'az' ? 'az' : 'era', sw = el('div', 'kjt-hf__how'); sw.setAttribute('role', 'tablist');
      [['era', '🕰 ' + T('By era')], ['az', '🔤 ' + T('By author (A–Z)')]].forEach(function (x) { var b = btn('kjt-hf__howb', x[1], function () { how = x[0]; store('how', how); paintHow(); fill(); }); b.dataset.how = x[0]; b.setAttribute('role', 'tab'); sw.appendChild(b); });
      function paintHow() { [].forEach.call(sw.children, function (b) { b.setAttribute('aria-selected', b.dataset.how === how ? 'true' : 'false'); }); }
      paintHow(); view.appendChild(sw);
      var list = el('div', 'kjt-hf__eras'); view.appendChild(list);
      function sortName(n) { return String(n).replace(/^(?:(?:St\.?|Saint|Saints|Pope|Blessed|Venerable|The)\s+)+/i, '').trim(); }
      function fill() {
        var s = q.value.trim().toLowerCase(); list.innerHTML = '';
        var match = function (f) { return !s || (f.name + ' ' + (ABOUT[f.id] || '') + ' ' + f.works.map(function (w) { return w.t; }).join(' ')).toLowerCase().indexOf(s) >= 0; };
        if (how === 'az') {
          var all = (cat || []).filter(match).sort(function (a, b) { return sortName(a.name).localeCompare(sortName(b.name)); }), letter = '', g = null;
          all.forEach(function (f) {
            var L = sortName(f.name).charAt(0).toUpperCase();
            if (L !== letter) { letter = L; var sec = el('section', 'kjt-hf__era kjt-hf__letter'); sec.appendChild(el('h3', '', L)); g = el('div', 'kjt-hf__grid'); sec.appendChild(g); list.appendChild(sec); }
            var c = card(f), ws = el('span', 'kjt-hf__wlist'); f.works.slice(0, 6).forEach(function (w, i) { ws.appendChild(document.createTextNode((i ? ' · ' : '') + w.t)); }); if (f.works.length > 6) ws.appendChild(document.createTextNode(' …'));
            var tx = c.querySelector('.kjt-hf__ctext'); if (tx) tx.appendChild(ws); g.appendChild(c);
          });
          if (!list.children.length) list.appendChild(el('p', 'kjt-hf__wait', T('Nothing found.')));
          return;
        }
        /* 4.81.0: books in other languages (the Russian Philokalia and Lives of the Saints): their own section, first for readers of that language */
        var ru = (cat || []).filter(function (f) { return f.lang === 'ru'; }).map(function (f) { return f.id; }), eras = ERAS.slice();
        if (ru.length) { var re = ['In Russian · На русском', 'The Philokalia in the translation of St Theophan the Recluse, and the Lives of the Saints by St Dimitry of Rostov, day by day.', ru]; if ((document.documentElement.lang || '').slice(0, 2) === 'ru') eras.unshift(re); else eras.push(re); }
        eras.forEach(function (e) {
          var fs = e[2].map(father).filter(Boolean).filter(function (f) { return !s || (f.name + ' ' + (ABOUT[f.id] || '') + ' ' + f.works.map(function (w) { return w.t; }).join(' ')).toLowerCase().indexOf(s) >= 0; });
          if (!fs.length) return;
          var sec = el('section', 'kjt-hf__era'); sec.appendChild(el('h3', '', T(e[0]))); sec.appendChild(el('p', 'kjt-hf__erap', T(e[1])));
          var g = el('div', 'kjt-hf__grid'); fs.forEach(function (f) { g.appendChild(card(f)); }); sec.appendChild(g); list.appendChild(sec);
        });
        if (!list.children.length) list.appendChild(el('p', 'kjt-hf__wait', T('Nothing found.')));
      }
      q.addEventListener('input', fill); fill();
    }
    function drawTopic(id) {
      var t = TOPIC[id]; if (!t) { go([], true); return; }
      setTitle(T(t[2])); view.innerHTML = '';
      view.appendChild(btn('kjt-hf__back', '‹ ' + T('All the Fathers'), function () { go([]); }));
      var h = el('h2', 'kjt-hf__thead'); h.appendChild(el('span', 'kjt-hf__ti', t[1])); h.appendChild(document.createTextNode(T(t[2]))); view.appendChild(h);
      view.appendChild(topicList(cat, id, function (fid, wid, n) { go([fid, wid, n || 0]); }));
      view.appendChild(btn('kjt-hf__back kjt-hf__back--topics', '🗂 ' + T('All topics'), function () { toTopics = true; go([]); }));
      try { scrollTo(0, Math.min(scrollY, root.getBoundingClientRect().top + scrollY - 80)); } catch (e) {}
    }
    function drawFather(f) {
      setTitle(f.name); view.innerHTML = '';
      var top = el('div', 'kjt-hf__fhead');
      top.appendChild(btn('kjt-hf__back', '‹ ' + T('All the Fathers'), function () { go([]); }));
      var hero = el('div', 'kjt-hf__hero'), pw = el('div', 'kjt-hf__pwrap'); pw.appendChild(face(f.id, 'kjt-hf__portrait', true)); hero.appendChild(pw); /* the site's watermark wraps the picture inside this frame */
      var ht = el('div', 'kjt-hf__htext');
      ht.appendChild(el('h2', '', f.name)); ht.appendChild(el('p', 'kjt-hf__when', life(f))); if (f.source) ht.appendChild(el('p', 'kjt-hf__when kjt-hf__src', f.source)); /* 4.81.0: where the text comes from */
      if (ABOUT[f.id]) ht.appendChild(el('p', 'kjt-hf__about', T(ABOUT[f.id])));
      bio(f.id, ht);
      var tps = topicsOf(f); if (tps.length) { var tw = el('div', 'kjt-hf__ftopics'); tw.appendChild(el('span', 'kjt-hf__ftl', T('Wrote about'))); var tcs = topicChips(function (x) { go(['~' + x]); }, tps); tw.appendChild(tcs); ht.appendChild(tw); }
      var keep = btn('kjt-hf__keep', '', function () { keepAll(f, keep); }); paintKeep(f, keep); ht.appendChild(keep);
      hero.appendChild(ht); top.appendChild(hero);
      view.appendChild(top);
      sayingsOf(f, view);
      var ul = el('div', 'kjt-hf__works');
      f.works.forEach(function (w) {
        var b = btn('kjt-hf__work', '', function () { go([f.id, w.id, 0]); });
        b.appendChild(el('strong', '', w.t)); var tg = tagsOf(f.id, w.id).map(topicLabel).join(' · '); b.appendChild(el('small', '', (w.n > 1 ? w.n + ' ' + T('parts') : '') + (w.n > 1 && tg ? ' · ' : '') + tg));
        ul.appendChild(b);
      });
      view.appendChild(ul);
    }
    /* 4.133.0: the address of a place in a work (kept in a Study Pad with the words taken from it) */
    function passUrl(fid, wid, n) { var b = (location.href.split('#')[0] || ''); if (!/^https?:/.test(b)) b = (window.KJTB_HF && KJTB_HF.page) || ''; return b ? b + '#/' + [fid, wid, n].map(encodeURIComponent).join('/') : ''; }
    /* 4.130.0: sayings of this Father by theme; each one opens the very homily it comes from */
    var sayP = null;
    function sayingsOf(f, view) {
      if (!sayP) sayP = fetch(url('lib_sayings'), { credentials: 'omit' }).then(function (r) { return r.json(); }).catch(function () { return caches.match(url('lib_sayings')).then(function (r) { return r ? r.json() : null; }); }).then(function (j) { return j && j.success ? j.data : {}; }).catch(function () { return {}; });
      var box = el('section', 'kjt-hf__say'); box.hidden = true; view.appendChild(box);
      sayP.then(function (d) {
        var s = d && d[f.id]; if (!s || !s.themes || !s.themes.length) return;
        var n = s.themes.reduce(function (a, t) { return a + t.s.length; }, 0);
        box.appendChild(el('h3', 'kjt-hf__th', '❝ ' + T('Sayings by theme') + ' (' + n + ')'));
        s.themes.forEach(function (t, i) {
          var dt = el('details', 'kjt-hf__sayt'); if (i === 0) dt.open = true;
          var sm = el('summary', ''); sm.appendChild(el('span', 'kjt-hf__ti', t.i || '☦')); sm.appendChild(document.createTextNode(T(t.t) + ' · ' + t.s.length)); dt.appendChild(sm);
          t.s.forEach(function (x) {
            var fig = el('figure', 'kjt-hf__sayq'); fig.setAttribute('lang', 'en'); fig.setAttribute('dir', 'ltr');
            var bq = el('blockquote', '', x.q); bq.setAttribute('data-kjt-notr', ''); fig.appendChild(bq);
            var cap = el('figcaption', '');
            if (window.KJTB_PAD_ADD) { var pb = btn('kjt-hf__sayadd', '＋ ' + T('Study Pad'), function () { KJTB_PAD_ADD({ quote: x.q, who: f.name, cite: x.c, url: x.w ? passUrl(f.id, x.w, x.n || 0) : '' }); }); pb.title = T('Add to a Study Pad'); cap.appendChild(pb); }
            if (x.w && f.works.some(function (w) { return w.id === x.w; })) { var b = btn('kjt-hf__sayc', '📖 ' + x.c, function () { go([f.id, x.w, x.n || 0]); }); b.title = T('Read it where it comes from'); cap.appendChild(b); }
            else cap.appendChild(el('cite', '', x.c));
            fig.appendChild(cap); dt.appendChild(fig);
          });
          box.appendChild(dt);
        });
        if (s.src) box.appendChild(el('p', 'kjt-hf__src', T(s.src)));
        box.hidden = false;
      });
    }
    function paintKeep(f, b) {
      var mb = Math.max(0.1, Math.round(f.works.reduce(function (s, w) { return s + w.kb; }, 0) / 102.4) / 10);
      b.textContent = kept[f.id] ? '✓ ' + T('Kept on this device') + ' · ' + T('Remove') : '⬇ ' + T('Keep on this device') + ' (' + mb + ' MB)';
    }
    function keepAll(f, b) {
      if (b.dataset.busy) return;
      if (kept[f.id]) { /* take them off the device */
        caches.keys().then(function (ks) { return Promise.all(ks.map(function (k) { return caches.open(k).then(function (c) { return c.keys().then(function (rs) { return Promise.all(rs.filter(function (r) { var u = new URL(r.url); return u.searchParams.get('op') === 'lib_work' && u.searchParams.get('f') === f.id; }).map(function (r) { return c.delete(r); })); }); }); })); }).catch(function () {});
        delete kept[f.id]; store('kept', kept); paintKeep(f, b); return;
      }
      if (!navigator.onLine) { b.textContent = T('This needs the internet. Try again when you are connected.'); return; }
      b.dataset.busy = '1'; var i = 0, ok = 0;
      (function next() {
        if (i >= f.works.length) { delete b.dataset.busy; if (ok === f.works.length) { kept[f.id] = Date.now(); store('kept', kept); } paintKeep(f, b); return; }
        var w = f.works[i++]; b.textContent = T('Keeping…') + ' ' + i + ' / ' + f.works.length;
        /* the offline copy (service worker) keeps every answer; without it, the browser's own store does */
        var u = url('lib_work', { f: f.id, w: w.id });
        fetch(u, { credentials: 'omit' }).then(function (r) { if (!r.ok) throw 0; ok++; if (!navigator.serviceWorker || !navigator.serviceWorker.controller) return caches.open('kjtb-public-verses-3.6.0').then(function (c) { return c.put(u, r); }); }).catch(function () {}).then(next);
      })();
    }
    var cache = {};
    function work(f, w) { var k = f + '/' + w; if (cache[k]) return Promise.resolve(cache[k]);
      var u = url('lib_work', { f: f, w: w });
      return fetch(u, { credentials: 'omit' }).then(function (r) { return r.json(); }).catch(function () { return caches.match(u).then(function (r) { if (!r) throw new Error('offline'); return r.json(); }); })
        .then(function (j) { if (!j || !j.success) throw new Error('x'); cache[k] = j.data; return j.data; }); }
    function drawWork(fid, wid, n) {
      var f = father(fid); if (!f) { go([], true); return; }
      loading();
      work(fid, wid).then(function (w) {
        var parts = w.p || [], p = parts[Math.min(n, parts.length - 1)] || { t: '', h: '' }; n = parts.indexOf(p);
        setTitle(w.t); view.innerHTML = '';
        var bar = el('div', 'kjt-hf__rbar');
        bar.appendChild(btn('kjt-hf__back', '‹ ' + f.name, function () { go([fid]); }));
        var fs = el('span', 'kjt-hf__fs'); fs.appendChild(btn('', T('A−'), function () { font(-1); })); fs.appendChild(btn('', T('A+'), function () { font(1); })); bar.appendChild(fs);
        view.appendChild(bar);
        var art = el('article', 'kjt-hf__text'); art.setAttribute('lang', 'en'); art.setAttribute('dir', 'ltr'); art.setAttribute('data-kjt-notr', '');
        var kick = el('p', 'kjt-hf__kick'); kick.appendChild(face(fid, 'kjt-hf__kface')); kick.appendChild(document.createTextNode(f.name)); art.appendChild(kick); art.appendChild(el('h2', '', w.t));
        if (parts.length > 1) {
          var sel = el('select', 'kjt-hf__toc'); sel.setAttribute('aria-label', T('Contents'));
          parts.forEach(function (x, i) { var o = el('option', '', (i + 1) + '. ' + x.t); o.value = i; if (i === n) o.selected = true; sel.appendChild(o); });
          sel.addEventListener('change', function () { go([fid, wid, +sel.value]); });
          art.appendChild(sel);
          if (p.t && p.t !== w.t) art.appendChild(el('h3', 'kjt-hf__pt', p.t));
        }
        var body = el('div', 'kjt-hf__body'); body.innerHTML = p.h; art.appendChild(body);
        /* footnotes jump inside the text */
        body.addEventListener('click', function (e) { var a = e.target.closest && e.target.closest('a[href^="#"]'); if (!a) return; e.preventDefault(); var t = body.querySelector('[id="' + a.getAttribute('href').slice(1).replace(/"/g, '') + '"]'); if (t) t.scrollIntoView({ block: 'center', behavior: 'smooth' }); });
        var nav = el('div', 'kjt-hf__pnav');
        if (n > 0) nav.appendChild(btn('kjt-hf__prev', '← ' + parts[n - 1].t, function () { go([fid, wid, n - 1]); }));
        if (n < parts.length - 1) nav.appendChild(btn('kjt-hf__next', parts[n + 1].t + ' →', function () { go([fid, wid, n + 1]); }));
        art.appendChild(nav);
        art.appendChild(el('p', 'kjt-hf__src', w.src || T('Translation: Ante-Nicene and Nicene and Post-Nicene Fathers, and other editions in the public domain.')));
        view.appendChild(art); applyFont();
        /* 4.133.0: choose words in the text: "＋ Study Pad" puts them into one of your Study Pads, with where they come from */
        if (window.KJTB_PAD_ADD) {
          var sel = btn('kjt-hf__selpad', '🗂 ＋ ' + T('Study Pad'), function () {
            var t = String(window.getSelection ? getSelection().toString() : '').trim(); if (!t) return;
            KJTB_PAD_ADD({ quote: t, who: f.name, cite: w.t + (parts.length > 1 && p.t && p.t !== w.t ? ' · ' + p.t : ''), url: passUrl(fid, wid, n) });
            sel.hidden = true;
          }); sel.hidden = true; sel.title = T('Add the chosen words to a Study Pad'); document.body.appendChild(sel);
          var place = function () {
            if (!document.body.contains(art)) { sel.remove(); document.removeEventListener('selectionchange', onSel); return; }
            var s0 = window.getSelection && getSelection(); if (!s0 || s0.isCollapsed || !art.contains(s0.anchorNode) || String(s0).trim().length < 3) { sel.hidden = true; return; }
            var rc = s0.getRangeAt(0).getBoundingClientRect(); sel.hidden = false;
            sel.style.top = Math.max(8, rc.top - 46) + 'px'; sel.style.left = Math.max(8, Math.min(innerWidth - 170, rc.left + rc.width / 2 - 70)) + 'px';
          };
          var tm = 0, onSel = function () { clearTimeout(tm); tm = setTimeout(place, 180); };
          document.addEventListener('selectionchange', onSel); window.addEventListener('scroll', function () { if (!sel.hidden) place(); }, { passive: true });
        }
        store('last', { f: fid, w: wid, n: n, t: parts.length > 1 ? p.t : '' });
        try { (opt.scroller || window).scrollTo(0, 0); } catch (e) {}
        if (opt.scrollTop) opt.scrollTop();
      }, failed);
    }
    function applyFont() { var z = store('font') || 0, t = view.querySelector('.kjt-hf__text'); if (t) t.style.fontSize = (1.08 + z * 0.08).toFixed(2) + 'rem'; }
    function font(d) { var z = Math.max(-3, Math.min(6, (store('font') || 0) + d)); store('font', z); applyFont(); }
    draw();
    return { home: function () { go([]); } };
  }
  /* ---------- 4.50.0 · The Church Fathers in the Bible reader (Bible Corner and the app): the switch "Bible | Church Fathers"
     above the reader opens this. A Father, a writing and its part are chosen like a book and a chapter; the text has
     the Bible's text size, Listen reads it aloud (the device's voice), and the Bible places it names can be tapped. ---------- */
  function cached(u) {
    return fetch(u, { credentials: 'omit' }).then(function (r) { if (!r.ok) throw 0; return r.json(); })
      .catch(function () { return caches.match(u).then(function (r) { if (!r) throw new Error('offline'); return r.json(); }); })
      .then(function (j) { if (!j || !j.success) throw new Error('x'); return j.data; });
  }
  var libCache = {}, libIndex = null;
  function libCat() { if (!libIndex) libIndex = cached(url('lib_index')).catch(function (e) { libIndex = null; throw e; }); return libIndex; }
  function libWork(f, w) { var k = f + '/' + w; if (!libCache[k]) libCache[k] = cached(url('lib_work', { f: f, w: w })).catch(function (e) { delete libCache[k]; throw e; }); return libCache[k]; }

  /* the Bible places in the old translations: "Matt. vii. 13, 14", "1 Cor. xv. 32", "Ps. cxxxv. 7", "S. Luke 10:35" */
  var BK = [['GEN', 'Genesis', 'Gen(?:esis)?'], ['EXO', 'Exodus', 'Ex(?:od(?:us)?)?'], ['LEV', 'Leviticus', 'Lev(?:it(?:icus)?)?'], ['NUM', 'Numbers', 'Num(?:b(?:ers)?)?'], ['DEU', 'Deuteronomy', 'Deut(?:eronomy)?'],
    ['JOS', 'Joshua', 'Josh(?:ua)?'], ['JDG', 'Judges', 'Judg(?:es)?'], ['RUT', 'Ruth', 'Ruth'], ['1SA', '1 Samuel', 'Sam(?:uel)?', '12'], ['1KI', '1 Kings', 'K(?:in)?gs', '12'], ['1CH', '1 Chronicles', 'Chr(?:on(?:icles)?)?', '12'],
    ['EZR', 'Ezra', 'Ezra'], ['NEH', 'Nehemiah', 'Neh(?:emiah)?'], ['EST', 'Esther', 'Esth(?:er)?'], ['JOB', 'Job', 'Job'], ['PSA', 'Psalms', 'Ps(?:alms?|a|s)?'], ['PRO', 'Proverbs', 'Prov(?:erbs)?'],
    ['ECC', 'Ecclesiastes', 'Eccl(?:es(?:iastes)?)?'], ['SNG', 'Song of Solomon', 'Cant(?:icles)?|Song of Sol(?:omon)?|Song of Songs'], ['ISA', 'Isaiah', 'Is(?:a(?:iah)?|ai)?'], ['JER', 'Jeremiah', 'Jer(?:emiah)?'],
    ['LAM', 'Lamentations', 'Lam(?:entations)?'], ['EZK', 'Ezekiel', 'Ezek(?:iel)?'], ['DAN', 'Daniel', 'Dan(?:iel)?'], ['HOS', 'Hosea', 'Hos(?:ea)?'], ['JOL', 'Joel', 'Joel'], ['AMO', 'Amos', 'Amos'],
    ['OBA', 'Obadiah', 'Obad(?:iah)?'], ['JON', 'Jonah', 'Jon(?:ah)?'], ['MIC', 'Micah', 'Mic(?:ah)?'], ['NAM', 'Nahum', 'Nah(?:um)?'], ['HAB', 'Habakkuk', 'Hab(?:akkuk)?'], ['ZEP', 'Zephaniah', 'Zeph(?:aniah)?'],
    ['HAG', 'Haggai', 'Hag(?:gai)?'], ['ZEC', 'Zechariah', 'Zech(?:ariah)?'], ['MAL', 'Malachi', 'Mal(?:achi)?'], ['TOB', 'Tobit', 'Tob(?:it)?'], ['JDT', 'Judith', 'Judith'], ['WIS', 'Wisdom of Solomon', 'Wisd(?:om)?'],
    ['SIR', 'Sirach', 'Ecclus|Sir(?:ach)?'], ['BAR', 'Baruch', 'Bar(?:uch)?'], ['1MA', '1 Maccabees', 'Macc(?:abees)?', '12'],
    ['MAT', 'Matthew', 'Matt(?:h(?:ew)?)?|Mt'], ['MRK', 'Mark', 'Mark|Mk'], ['LUK', 'Luke', 'Luke|Lk'], ['JHN', 'John', 'John|Joh|Jn'], ['ACT', 'Acts', 'Acts'], ['ROM', 'Romans', 'Rom(?:ans)?'],
    ['1CO', '1 Corinthians', 'Cor(?:inthians)?', '12'], ['GAL', 'Galatians', 'Gal(?:atians)?'], ['EPH', 'Ephesians', 'Eph(?:esians)?'], ['PHP', 'Philippians', 'Phil(?:ippians)?'], ['COL', 'Colossians', 'Col(?:ossians)?'],
    ['1TH', '1 Thessalonians', 'Thess(?:alonians)?', '12'], ['1TI', '1 Timothy', 'Tim(?:othy)?', '12'], ['TIT', 'Titus', 'Tit(?:us)?'], ['PHM', 'Philemon', 'Philem(?:on)?'], ['HEB', 'Hebrews', 'Heb(?:rews)?'],
    ['JAS', 'James', 'Jas|James'], ['1PE', '1 Peter', 'Pet(?:er)?', '12'], ['1JN', '1 John', 'John|Joh|Jn', '123'], ['JUD', 'Jude', 'Jude'], ['REV', 'Revelation', 'Rev(?:elation)?|Apoc(?:alypse)?']];
  BK.forEach(function (b) { b.re = new RegExp('^(?:' + b[2] + ')$'); });
  var REF = new RegExp('(?:\\b(III|II|IV|I|[1-4])\\.?\\s?)?(?:\\b(?:St|S)\\.?\\s)?\\b(' + BK.map(function (b) { return b[2]; }).join('|') + ')\\.?\\s+(\\d{1,3}|[ivxlc]{1,8})(?:\\s?[:.]\\s?|,\\s)(\\d{1,3})(?:\\s?[-–]\\s?(\\d{1,3}))?(?![\\d:])', 'g');
  function roman(s) { if (/^\d+$/.test(s)) return +s; var v = { i: 1, v: 5, x: 10, l: 50, c: 100 }, n = 0; for (var i = 0; i < s.length; i++) { var a = v[s[i]], b = v[s[i + 1]] || 0; n += a < b ? -a : a; } return /^c{0,1}(xc|xl|l?x{0,3})(ix|iv|v?i{0,3})$/.test(s) ? n : 0; }
  function findRef(m) {
    var pre = m[1] ? ({ I: 1, II: 2, III: 3, IV: 4 }[m[1]] || +m[1]) : 0, name = m[2], c = roman(m[3]), v = +m[4], v2 = m[5] ? +m[5] : 0;
    if (!c || !v || c > 151 || (v2 && v2 <= v)) return null;
    var hit = null;
    BK.forEach(function (b) { if (hit || !b.re.test(name)) return; if (b[3] ? (pre && b[3].indexOf(String(pre)) >= 0) : !(pre && BK.some(function (x) { return x[3] && x.re.test(name); }))) hit = b; });
    if (!hit) return null;
    var code = hit[3] ? pre + hit[0].slice(1) : hit[0], full = hit[3] ? pre + hit[1].slice(1) : hit[1];
    if (code === '4KI') return null;
    return { b: code, n: full, c: c, v: v, v2: v2, num: !!hit[3] };
  }
  function linkRefs(root) {
    var w = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, { acceptNode: function (n) { return n.parentNode.closest('a,button,script,style') ? NodeFilter.FILTER_REJECT : NodeFilter.FILTER_ACCEPT; } }), list = [], n;
    while ((n = w.nextNode())) if (/\d/.test(n.data)) list.push(n);
    list.forEach(function (t) {
      var s = t.data, m, at = 0, frag = null; REF.lastIndex = 0;
      while ((m = REF.exec(s))) {
        var r = findRef(m); if (!r) continue;
        var start = m.index; if (m[1] && !r.num) start += m[0].indexOf(m[2]) - (m[0].slice(0, m[0].indexOf(m[2])).match(/(?:St|S)\.?\s$/) || [''])[0].length;
        frag = frag || document.createDocumentFragment();
        frag.appendChild(document.createTextNode(s.slice(at, start)));
        var b = el('button', 'kjtb-fr__ref', s.slice(start, m.index + m[0].length)); b.type = 'button';
        b.dataset.b = r.b; b.dataset.n = r.n; b.dataset.c = r.c; b.dataset.v = r.v; if (r.v2) b.dataset.v2 = r.v2;
        frag.appendChild(b); at = m.index + m[0].length;
      }
      if (frag) { frag.appendChild(document.createTextNode(s.slice(at))); t.parentNode.replaceChild(frag, t); }
    });
  }
  /* the text in paragraphs (the old editions break lines with <br>): each paragraph can be read aloud; the notes after the line are not */
  function paras(body) {
    var out = document.createDocumentFragment(), cur = null, fn = false, brs = 0, kids = [].slice.call(body.childNodes), notesAt = -1;
    /* the notes begin at the last line (<hr>) that has notes after it (a line between a heading and the text is not the notes) */
    kids.forEach(function (n, i) { if (n.nodeType === 1 && n.tagName === 'HR') { for (var j = i + 1; j < kids.length; j++) { var k = kids[j]; if (k.nodeType === 1 && (/^fn\d/.test(k.id || '') || (k.querySelector && k.querySelector('[id^="fn"]')))) { notesAt = i; break; } if (k.nodeType === 1 && k.tagName === 'HR') break; } } });
    function close() { if (cur && /\S/.test(cur.textContent)) out.appendChild(cur); cur = null; brs = 0; }
    kids.forEach(function (n, i) {
      if (n.nodeType === 1 && n.tagName === 'BR') { if (!cur) return; if (++brs >= 2) close(); else cur.appendChild(n); return; }
      if (n.nodeType === 3 && !/\S/.test(n.data)) { if (cur) cur.appendChild(n); return; }
      if (n.nodeType === 1 && /^(H[1-6]|P|DIV|HR|BLOCKQUOTE|UL|OL|TABLE|PRE|CENTER|SECTION)$/.test(n.tagName)) {
        close(); if (i === notesAt || (n.tagName === 'SECTION' && n.querySelector && n.querySelector('[id^="fn"]'))) fn = true;
        if (fn) { if (n.classList) n.classList.add('kjtb-fr__fn'); } else if (/^(H[1-6]|P|BLOCKQUOTE)$/.test(n.tagName)) n.classList.add('kjtb-fr__u');
        out.appendChild(n); return;
      }
      if (!cur) cur = el('p', fn ? 'kjtb-fr__p kjtb-fr__fn' : 'kjtb-fr__p kjtb-fr__u');
      brs = 0; cur.appendChild(n);
    });
    close(); body.innerHTML = ''; body.appendChild(out);
  }
  function speakable(p) { var c = p.cloneNode(true); [].forEach.call(c.querySelectorAll('sup,a[href^="#"]'), function (x) { x.remove(); }); return c.textContent.replace(/\s+/g, ' ').trim(); }
  function sentences(s) {
    var bits = s.match(/[^.!?;:]+(?:[.!?;:]+["'”’)\]]*|$)\s*/g) || [s], out = [], cur = '';
    bits.forEach(function (b) {
      while (b.length > 280) { var k = b.lastIndexOf(', ', 260); if (k < 80) k = b.lastIndexOf(' ', 260); if (k < 40) k = 260; if (cur) { out.push(cur); cur = ''; } out.push(b.slice(0, k + 1)); b = b.slice(k + 1); }
      if ((cur + b).length > 280) { if (cur) out.push(cur); cur = b; } else cur += b;
    });
    if (cur.trim()) out.push(cur); return out.map(function (x) { return x.trim(); }).filter(Boolean);
  }

  /* 4.55.0 · highlights in the Fathers' writings (the Bible reader's Church Fathers side): words chosen in a paragraph are
     highlighted in one of four colours, and each colour can be given a name ("Prayer", "Humility"…). "My highlights" lists
     them all, by colour, and opens the writing at the place. Kept on this device, and on the account when signed in, in a
     record of their own (kjtb_fmarks): the Bible study is never touched. Merged like the Bible's marks: the newest change wins. */
  var HL = (function () {
    var R = window.KJTB_READING || {}, KEY = 'kjtb_fmarks_v1_' + (R.userId || 0), COLS = ['yellow', 'green', 'blue', 'pink'], subs = [];
    function load() { try { var d = JSON.parse(localStorage.getItem(KEY)) || {}; return { m: Array.isArray(d.m) ? d.m : [], c: d.c && typeof d.c === 'object' && !Array.isArray(d.c) ? d.c : {} }; } catch (e) { return { m: [], c: {} }; } }
    var data = load();
    function keep() { try { localStorage.setItem(KEY, JSON.stringify(data)); } catch (e) {} }
    function changed() { keep(); subs.forEach(function (f) { try { f(); } catch (e) {} }); sync(); }
    function uid() { return (Date.now().toString(36) + Math.random().toString(36).slice(2, 10)).slice(0, 20); }
    function byId(id) { return data.m.filter(function (m) { return m.id === id && !m.d; })[0] || null; }
    function cap(k) { return k.charAt(0).toUpperCase() + k.slice(1); }
    var busy = false, again = false, st = 0;
    function sync() {
      clearTimeout(st); if (!R.signedIn || !R.ajax) return;
      st = setTimeout(function () {
        if (!navigator.onLine) return; if (busy) { again = true; return; } busy = true;
        var send = function (nonce) { return fetch(R.ajax, { method: 'POST', credentials: 'same-origin', body: new URLSearchParams({ action: 'kjtb_fmarks', nonce: nonce, data: JSON.stringify(data) }) }).then(function (r) { return r.json(); }); };
        send(R.nonce).then(function (j) {
          if (j && j.success) return j;
          return fetch(R.ajax + '?action=kjtb_sync_nonce&clientUser=' + encodeURIComponent(R.userId || 0), { credentials: 'same-origin', cache: 'no-store' }).then(function (r) { return r.json(); }).then(function (n) { if (n && n.success) { R.nonce = n.data.nonce; return send(R.nonce); } });
        }).then(function (j) {
          var s = j && j.success && j.data; if (!s || !Array.isArray(s.m)) return;
          var mine = load(), m = {}, c = s.c && typeof s.c === 'object' && !Array.isArray(s.c) ? s.c : {};
          s.m.forEach(function (x) { m[x.id] = x; });
          mine.m.forEach(function (x) { if (!m[x.id] || x.u > m[x.id].u) m[x.id] = x; });
          Object.keys(mine.c).forEach(function (k) { if (!c[k] || (mine.c[k].u || 0) > (c[k].u || 0)) c[k] = mine.c[k]; });
          data = { m: Object.keys(m).map(function (k) { return m[k]; }), c: c }; keep(); subs.forEach(function (f) { try { f(); } catch (e) {} });
        }).catch(function () {}).then(function () { busy = false; if (again) { again = false; sync(); } });
      }, 1500);
    }
    window.addEventListener('online', sync); setTimeout(sync, 1500);
    return {
      cols: COLS, byId: byId, on: function (f) { subs.push(f); }, signedIn: !!R.signedIn,
      live: function () { return data.m.filter(function (m) { return !m.d; }); },
      named: function (k) { return !!(data.c[k] && data.c[k].n); },
      name: function (k) { return (data.c[k] && data.c[k].n) || T(cap(k)); },
      rename: function (k, n) { data.c[k] = { n: String(n || '').replace(/\s+/g, ' ').trim().slice(0, 30), u: Date.now() }; changed(); },
      add: function (m) { m.id = uid(); m.u = Date.now(); data.m.push(m); changed(); return m; },
      recolour: function (id, k) { var m = byId(id); if (m) { m.k = k; m.u = Date.now(); changed(); } },
      remove: function (id) { var m = byId(id); if (m) { m.d = 1; m.u = Date.now(); changed(); } }
    };
  })();

  function reader(card, host) {
    var box = el('div', 'kjtb-fr'), S = window.speechSynthesis, cat = null, cur = null, last = store('last');
    var pick = el('div', 'kjtb-fr__pick'), selF = el('select'), selW = el('select'), selP = el('select');
    [[selF, 'Father'], [selW, 'Writing'], [selP, 'Part']].forEach(function (x) { var l = el('label', 'kjtb-fr__l'); l.appendChild(el('span', '', T(x[1]))); l.appendChild(x[0]); pick.appendChild(l); });
    /* 4.51.0: back to all the Fathers (their portraits) from any writing */
    var home = btn('kjtb-fr__home', '‹ ' + T('All the Fathers'), function () { stopT(); start(); var t = box.getBoundingClientRect().top; if (t < 0) box.scrollIntoView({ block: 'start', behavior: 'smooth' }); });
    home.hidden = true; box.appendChild(home);
    box.appendChild(pick);
    function navBar(bottom) {
      var nav = el('nav', 'kjtb-verse-nav kjtb-fr__nav' + (bottom ? ' kjtb-fr__nav--b' : ''));
      nav.appendChild(btn('kjtb-step kjtb-fr__prev', '← ' + T('Previous'), function () { step(-1); }));
      if (!bottom) {
        var mid = el('span', 'kjtb-fr__mid');
        mid.appendChild(btn('kjtb-fr__fs', T('A−'), function () { font(-1); })); mid.appendChild(btn('kjtb-fr__fs', T('A+'), function () { font(1); }));
        mid.appendChild(btn('kjtb-fr__listen', '🎧 ' + T('Listen'), function () { listen(); }));
        mid.appendChild(btn('kjtb-fr__hlb', '🖍 ' + T('Highlights'), function () { hlList(); }));
        nav.appendChild(mid);
      }
      nav.appendChild(btn('kjtb-step kjtb-fr__next', T('Next') + ' →', function () { step(1); }));
      return nav;
    }
    var nav = navBar(false); box.appendChild(nav);
    var bar = el('div', 'kjtb-fr__tts'); bar.hidden = true;
    var bPlay = btn('kjtb-fr__play', '', function () { if (tts.paused) resume(); else pause(); }), bStop = btn('kjtb-fr__stop', '■ ' + T('Stop'), function () { stopT(); });
    var rate = el('select', 'kjtb-fr__rate'); ['0.8', '0.9', '1', '1.1', '1.25', '1.5'].forEach(function (r) { var o = el('option', '', r + '×'); o.value = r; rate.appendChild(o); });
    try { rate.value = localStorage.getItem('kjtb_tts_rate') || '1'; } catch (e) {} if (!rate.value) rate.value = '1';
    rate.addEventListener('change', function () { try { localStorage.setItem('kjtb_tts_rate', rate.value); } catch (e) {} if (tts.on && !tts.paused) { tts.gen++; S.cancel(); setTimeout(speak, 80); } });
    var rl = el('label', 'kjtb-fr__rl'); rl.appendChild(el('span', '', T('Speed'))); rl.appendChild(rate);
    var tnote = el('p', 'kjtb-fr__tnote');
    bar.appendChild(bPlay); bar.appendChild(bStop); bar.appendChild(rl); bar.appendChild(tnote); box.appendChild(bar);
    var view = el('div', 'kjtb-fr__view'); box.appendChild(view);
    var nav2 = navBar(true); box.appendChild(nav2);
    if (host) host.appendChild(box); else { var head = card.querySelector('.kjtb-mode'); (head || card.firstChild).after(box); }

    function fontPx() { var px = 18; try { px = parseInt(localStorage.getItem('kjtbReaderFontPx') || '18', 10) || 18; } catch (e) {} return Math.max(14, Math.min(28, px)); }
    function applyFont() { var t = view.querySelector('.kjt-hf__text'); if (t) t.style.fontSize = fontPx() + 'px'; }
    function font(d) {
      var b = document.getElementById(d < 0 ? 'kjtb-font-down' : 'kjtb-font-up');
      if (b) b.click(); else try { localStorage.setItem('kjtbReaderFontPx', String(Math.max(14, Math.min(28, fontPx() + d * 2)))); } catch (e) {}
      applyFont();
    }
    function father(id) { return (cat || []).filter(function (f) { return f.id === id; })[0]; }
    function fillFathers() {
      selF.innerHTML = ''; var o0 = el('option', '', T('Choose a Father…')); o0.value = ''; selF.appendChild(o0);
      ERAS.forEach(function (e) { var g = el('optgroup'); g.label = T(e[0]); e[2].forEach(function (id) { var f = father(id); if (!f) return; var o = el('option', '', f.name); o.value = id; g.appendChild(o); }); if (g.children.length) selF.appendChild(g); });
    }
    function fillWorks(f) { selW.innerHTML = ''; f.works.forEach(function (w) { var o = el('option', '', w.t); o.value = w.id; selW.appendChild(o); }); }
    selF.addEventListener('change', function () { var f = father(selF.value); if (f) open(f.id, f.works[0].id, 0); });
    selW.addEventListener('change', function () { if (cur) open(cur.f, selW.value, 0); });
    selP.addEventListener('change', function () { if (cur) open(cur.f, cur.w, +selP.value); });
    function wait(t) { view.innerHTML = ''; view.appendChild(el('p', 'kjt-hf__wait', t)); }
    function start() {
      cur = null; home.hidden = true; selF.value = ''; selW.parentNode.hidden = true; selP.parentNode.hidden = true; nav.hidden = nav2.hidden = true;
      view.innerHTML = ''; var s = el('div', 'kjtb-fr__start');
      /* 4.52.0: or choose by topic */
      if (HL.live().length) { var hb = btn('kjtb-fr__hlopen', '', function () { hlList(); }); hb.appendChild(el('strong', '', '🖍 ' + T('My highlights'))); hb.appendChild(el('small', '', String(HL.live().length))); s.appendChild(hb); }
      var lead = el('p', 'kjtb-fr__lead', T('Read by topic')); s.appendChild(lead); s.appendChild(topicGrid(cat, topic));
      s.appendChild(el('p', 'kjtb-fr__lead', T('Choose a Father to read')));
      ERAS.forEach(function (e) { var g = el('div', 'kjtb-fr__grid'); e[2].forEach(function (id) { var f = father(id); if (!f) return;
        var b = btn('kjtb-fr__who', '', function () { open(f.id, f.works[0].id, 0); }); b.appendChild(face(f.id, 'kjtb-fr__face')); var tx = el('span'); tx.appendChild(el('strong', '', f.name)); tx.appendChild(el('small', '', life(f))); b.appendChild(tx); g.appendChild(b); });
        if (g.children.length) { s.appendChild(el('h3', 'kjtb-fr__era', T(e[0]))); s.appendChild(g); } });
      view.appendChild(s);
    }
    function topic(id) {
      var t = TOPIC[id]; if (!t) return;
      cur = null; home.hidden = false; selF.value = ''; selW.parentNode.hidden = true; selP.parentNode.hidden = true; nav.hidden = nav2.hidden = true;
      view.innerHTML = ''; var s = el('div', 'kjtb-fr__start');
      var h = el('h3', 'kjt-hf__thead'); h.appendChild(el('span', 'kjt-hf__ti', t[1])); h.appendChild(document.createTextNode(T(t[2]))); s.appendChild(h);
      s.appendChild(topicList(cat, id, function (fid, wid, n) { open(fid, wid, n || 0); var tp = box.getBoundingClientRect().top; if (tp < 0) box.scrollIntoView({ block: 'start', behavior: 'smooth' }); }));
      s.appendChild(btn('kjt-hf__back kjt-hf__back--topics', '🗂 ' + T('All topics'), function () { start(); setTimeout(function () { var g = view.querySelector('.kjt-hf__tgrid'); if (g) g.scrollIntoView({ block: 'center', behavior: 'smooth' }); }, 50); }));
      view.appendChild(s);
      var tp = box.getBoundingClientRect().top; if (tp < 0) box.scrollIntoView({ block: 'start' });
    }
    function open(fid, wid, n, keepSpeech) {
      if (!keepSpeech) stopT();
      var f = father(fid); if (!f) { start(); return; }
      if (!f.works.some(function (w) { return w.id === wid; })) { wid = f.works[0].id; n = 0; }
      wait(T('Loading…'));
      libWork(fid, wid).then(function (w) {
        var parts = w.p && w.p.length ? w.p : [{ t: '', h: '' }]; n = Math.max(0, Math.min(n || 0, parts.length - 1));
        var p = parts[n]; cur = { f: fid, w: wid, n: n, parts: parts.length, pt: parts.length > 1 ? (p.t || '') : '' };
        home.hidden = false; selF.value = fid; fillWorks(f); selW.value = wid; selW.parentNode.hidden = false;
        selP.innerHTML = ''; parts.forEach(function (x, i) { var o = el('option', '', (i + 1) + '. ' + (x.t || w.t)); o.value = i; selP.appendChild(o); }); selP.value = n; selP.parentNode.hidden = parts.length < 2;
        nav.hidden = nav2.hidden = false;
        var wi = f.works.map(function (x) { return x.id; }).indexOf(wid);
        [nav, nav2].forEach(function (b) { b.querySelector('.kjtb-fr__prev').disabled = n === 0 && wi <= 0; b.querySelector('.kjtb-fr__next').disabled = n >= parts.length - 1 && wi >= f.works.length - 1; });
        view.innerHTML = '';
        var art = el('article', 'kjt-hf__text kjtb-fr__text'); art.setAttribute('lang', 'en'); art.setAttribute('dir', 'ltr'); art.setAttribute('data-kjt-notr', '');
        var kick = el('p', 'kjt-hf__kick'); kick.appendChild(face(fid, 'kjt-hf__kface')); kick.appendChild(document.createTextNode(f.name)); kick.appendChild(el('span', 'kjtb-fr__life', life(f) || '')); art.appendChild(kick);
        art.appendChild(el('h2', 'kjtb-fr__u', w.t));
        if (parts.length > 1 && p.t && p.t !== w.t) art.appendChild(el('h3', 'kjt-hf__pt kjtb-fr__u', p.t));
        var body = el('div', 'kjt-hf__body'); body.innerHTML = p.h; paras(body); linkRefs(body); art.appendChild(body);
        art.appendChild(el('p', 'kjt-hf__src', w.src || T('Translation: Ante-Nicene and Nicene and Post-Nicene Fathers, and other editions in the public domain.')));
        view.appendChild(art); applyFont(); hlPaint();
        if (jumpTo) { var jt = jumpTo; jumpTo = null; setTimeout(function () { hlFlash(jt); }, 60); }
        store('last', { f: fid, w: wid, n: n, t: parts.length > 1 ? p.t : '' });
        if (tts.auto) { tts.auto = false; tts.list = queue(); tts.at = 0; speak(); }
      }, function () { wait(T('Open this once with internet: it is then kept on this device.')); });
    }
    function step(d) {
      if (!cur) return; var f = father(cur.f), ws = f.works.map(function (x) { return x.id; }), wi = ws.indexOf(cur.w), auto = tts.auto;
      if (cur.n + d >= 0 && cur.n + d < cur.parts) open(cur.f, cur.w, cur.n + d, auto);
      else if (ws[wi + d]) open(cur.f, ws[wi + d], 0, auto);
      else return false;
      if (!auto) { var t = box.getBoundingClientRect().top; if (t < 0 || t > innerHeight) box.scrollIntoView({ block: 'start', behavior: 'smooth' }); }
      return true;
    }
    /* clicks in the text: the notes, the Bible places, and (while listening) a paragraph to read from */
    view.addEventListener('click', function (e) {
      var r = e.target.closest && e.target.closest('.kjtb-fr__ref'); if (r) { verses(r.dataset); return; }
      var mk = e.target.closest && e.target.closest('mark.kjtb-fm');
      if (mk && !(getSelection && String(getSelection()))) { var hm = HL.byId(mk.dataset.id); if (hm) { hlBar('mark', hm); return; } }
      var a = e.target.closest && e.target.closest('a[href^="#"]');
      if (a) { e.preventDefault(); var t = view.querySelector('[id="' + a.getAttribute('href').slice(1).replace(/"/g, '') + '"]'); if (t) t.scrollIntoView({ block: 'center', behavior: 'smooth' }); return; }
      var u = tts.on && e.target.closest && e.target.closest('.kjtb-fr__u');
      if (u && !(getSelection && String(getSelection()))) { var i = tts.list.map(function (x) { return x.el; }).indexOf(u); if (i >= 0) { tts.at = i; tts.paused = false; tts.gen++; S.cancel(); setTimeout(speak, 80); paint(); } }
    });

    /* ---- 4.55.0: highlights (see HL above) ---- */
    var jumpTo = null, hbar = null, hpend = null, hsel = 0, hlFilter = '';
    function units() { return [].slice.call(view.querySelectorAll('.kjtb-fr__text .kjtb-fr__u')); }
    /* a paragraph's own words: without the note numbers */
    function tnodes(p) {
      var out = [], w = document.createTreeWalker(p, NodeFilter.SHOW_TEXT, { acceptNode: function (n) { return n.parentNode.closest('sup') ? NodeFilter.FILTER_REJECT : NodeFilter.FILTER_ACCEPT; } });
      while (w.nextNode()) out.push(w.currentNode); return out;
    }
    function fullText(p) { return tnodes(p).map(function (t) { return t.data; }).join(''); }
    function offsetOf(p, node, off) {
      var r = document.createRange(), n = 0; try { r.selectNodeContents(p); r.setEnd(node, off); } catch (e) { return -1; }
      tnodes(p).forEach(function (t) { if (t === node) n += off; else if (r.comparePoint(t, t.length) === 0) n += t.length; });
      return n;
    }
    function hlUnwrap() { [].slice.call(view.querySelectorAll('mark.kjtb-fm')).forEach(function (m) { var p = m.parentNode; while (m.firstChild) p.insertBefore(m.firstChild, m); m.remove(); p.normalize(); }); }
    function hlWrap(p, s, e, m) {
      var n = 0;
      tnodes(p).forEach(function (t) {
        var a = n, b = n + t.length; n = b; if (b <= s || a >= e) return;
        var from = Math.max(0, s - a), to = Math.min(t.length, e - a), node = t;
        if (to < node.length) node.splitText(to); if (from > 0) node = node.splitText(from);
        var mk = document.createElement('mark'); mk.className = 'kjtb-fm kjtb-fm--' + m.k; mk.dataset.id = m.id; mk.title = HL.name(m.k);
        node.parentNode.insertBefore(mk, node); mk.appendChild(node);
      });
    }
    function hlPaint() {
      hlUnwrap(); if (!cur) return; var us = units();
      HL.live().forEach(function (m) {
        if (m.f !== cur.f || m.w !== cur.w || m.n !== cur.n) return;
        var p = us[m.p], s = m.s, e = m.e, head = String(m.x || '').slice(0, 200);
        /* if the text was corrected since, the words are looked for in the part */
        if (!p || fullText(p).slice(s, s + head.length) !== head) { p = null; us.some(function (u) { var i = fullText(u).indexOf(head); if (i < 0) return false; p = u; e = i + (e - s); s = i; return true; }); }
        if (p) hlWrap(p, s, e, m);
      });
    }
    HL.on(function () { var s = getSelection && getSelection(); if (cur && !box.hidden && !(s && !s.isCollapsed)) hlPaint(); });
    function hlHide() { if (hbar) hbar.hidden = true; hpend = null; }
    function hlFlash(id) {
      var ms = view.querySelectorAll('mark.kjtb-fm[data-id="' + id + '"]'); if (!ms.length) return;
      ms[0].scrollIntoView({ block: 'center', behavior: 'smooth' });
      [].forEach.call(ms, function (m) { m.classList.add('is-flash'); setTimeout(function () { m.classList.remove('is-flash'); }, 1800); });
    }
    function hlBar(kind, d) {
      if (!hbar) { hbar = el('div', 'kjtb-pmbar kjtb-fmbar'); hbar.setAttribute('role', 'toolbar'); document.body.appendChild(hbar); }
      hbar.innerHTML = ''; hpend = d;
      var b = function (cls, label, text, fn) { var x = btn(cls, text, fn); x.setAttribute('aria-label', label); x.title = label; x.addEventListener('mousedown', function (e) { e.preventDefault(); }); hbar.appendChild(x); return x; };
      hbar.appendChild(el('span', 'kjtb-pmbar__t', kind === 'mark' ? '“' + d.x.slice(0, 32) + (d.x.length > 32 ? '…' : '') + '”' : T('Highlight')));
      HL.cols.forEach(function (k) {
        var named = HL.named(k);
        b('kjtb-pmbar__c kjtb-pmbar__c--' + k + (named ? ' kjtb-fmbar__n' : '') + (kind === 'mark' && d.k === k ? ' is-on' : ''), T('Highlight') + ': ' + HL.name(k), named ? HL.name(k) : '', function () {
          if (kind === 'mark') { HL.recolour(d.id, k); hlHide(); hlPaint(); return; }
          var p = hpend; if (!p) return;
          HL.add({ f: cur.f, w: cur.w, n: cur.n, pt: cur.pt || '', p: p.p, s: p.s, e: p.e, k: k, x: p.x });
          try { getSelection().removeAllRanges(); } catch (e) {} hlHide(); hlPaint();
          try { if (navigator.vibrate) navigator.vibrate(8); } catch (e) {}
        });
      });
      /* 4.61.0: share these words: a picture with the Father's name, or the text */
      if (window.KJTB_SHARE && cur) b('kjtb-fmbar__share', T('Share'), '📤 ' + T('Share'), function () {
        var f = father(cur.f), wk = f && f.works.filter(function (w) { return w.id === cur.w; })[0], nm = f ? f.name : '', tt = (wk ? wk.t : '') + (cur.pt && wk && cur.pt !== wk.t ? ' · ' + cur.pt : '');
        var x = String(d.x || '').replace(/\s+/g, ' ').trim(); hlHide(); try { getSelection().removeAllRanges(); } catch (e) {}
        KJTB_SHARE({ text: x, ref: nm, work: tt, kicker: T('The Church Fathers'), file: nm, face: FACE_DIR ? FACE_DIR + cur.f + '.webp?v=1' : '', share: '\u201c' + x + '\u201d\n\u2014 ' + nm + (tt ? ', ' + tt : '') });
      });
      if (kind === 'mark') b('kjtb-pmbar__rm', T('Remove this mark'), '🗑 ' + T('Remove'), function () { HL.remove(d.id); hlHide(); hlPaint(); });
      b('kjtb-pmbar__x', T('Close'), '✕', hlHide);
      hbar.hidden = false;
    }
    document.addEventListener('selectionchange', function () {
      clearTimeout(hsel); hsel = setTimeout(function () {
        if (box.hidden || !cur) return;
        var s = getSelection(); if (!s || s.isCollapsed || !s.rangeCount) { if (hpend && !hpend.id) hlHide(); return; }
        var r = s.getRangeAt(0), at = function (n) { n = n.nodeType === 1 ? n : n.parentElement; return n && n.closest ? n.closest('.kjtb-fr__u') : null; };
        var p1 = at(r.startContainer), p2 = at(r.endContainer);
        if (!p1 || p1 !== p2 || !view.contains(p1) || !p1.closest('.kjtb-fr__text')) return;
        var a = offsetOf(p1, r.startContainer, r.startOffset), z = offsetOf(p1, r.endContainer, r.endOffset), full = fullText(p1);
        if (a < 0 || z <= a) return;
        while (a < z && /\s/.test(full[a])) a++; while (z > a && /\s/.test(full[z - 1])) z--;
        if (z - a < 1) return;
        hlBar('new', { p: units().indexOf(p1), s: a, e: z, x: full.slice(a, z).slice(0, 1000) });
      }, 300);
    });
    function hlList() {
      stopT(); hlHide(); cur = null; home.hidden = false; selF.value = ''; selW.parentNode.hidden = true; selP.parentNode.hidden = true; nav.hidden = nav2.hidden = true;
      view.innerHTML = ''; var s = el('div', 'kjtb-fr__start kjtb-fr__hl'), all = HL.live();
      s.appendChild(el('h3', 'kjt-hf__thead', '🖍 ' + T('My highlights')));
      var row = el('div', 'kjtb-fr__hlcols');
      row.appendChild(btn('kjtb-fr__hlc' + (hlFilter ? '' : ' is-on'), T('All') + ' · ' + all.length, function () { hlFilter = ''; hlList(); }));
      HL.cols.forEach(function (k) {
        var wrap = el('span', 'kjtb-fr__hlcw'), n = all.filter(function (m) { return m.k === k; }).length;
        var c = btn('kjtb-fr__hlc' + (hlFilter === k ? ' is-on' : ''), '', function () { hlFilter = k; hlList(); });
        c.appendChild(el('i', 'kjtb-fr__sw kjtb-fr__sw--' + k)); c.appendChild(document.createTextNode(HL.name(k) + ' · ' + n)); wrap.appendChild(c);
        var ed = btn('kjtb-fr__hle', '✎', function () {
          wrap.innerHTML = ''; var f = el('form', 'kjtb-fr__hlname'), i = el('input'); i.maxLength = 30; i.value = HL.named(k) ? HL.name(k) : ''; i.placeholder = T(k.charAt(0).toUpperCase() + k.slice(1)); i.setAttribute('aria-label', T('Name this colour'));
          f.appendChild(el('i', 'kjtb-fr__sw kjtb-fr__sw--' + k)); f.appendChild(i); f.appendChild(el('button', 'kjtb-fr__hlok', T('Save')));
          var done = false, save = function (e) { if (e) e.preventDefault(); if (done) return; done = true; HL.rename(k, i.value); hlList(); };
          f.addEventListener('submit', save); i.addEventListener('blur', function () { setTimeout(save, 150); }); wrap.appendChild(f); i.focus();
        });
        ed.title = T('Name this colour'); ed.setAttribute('aria-label', T('Name this colour') + ': ' + HL.name(k)); wrap.appendChild(ed); row.appendChild(wrap);
      });
      s.appendChild(row);
      s.appendChild(el('p', 'kjtb-fr__hlnote', T('Select some words in a writing to highlight them. Tap ✎ to give a colour a name.')));
      var list = el('div', 'kjtb-fr__hllist'), shown = all.filter(function (m) { return !hlFilter || m.k === hlFilter; }).sort(function (a, b) { return b.u - a.u; });
      if (!shown.length) list.appendChild(el('p', 'kjtb-fr__hlnone', T('No highlights yet.')));
      shown.forEach(function (m) {
        var f = father(m.f), w = f && f.works.filter(function (x) { return x.id === m.w; })[0];
        var it = btn('kjtb-fr__hli kjtb-fr__hli--' + m.k, '', function () { jumpTo = m.id; open(m.f, m.w, m.n); var t = box.getBoundingClientRect().top; if (t < 0) box.scrollIntoView({ block: 'start' }); });
        it.appendChild(face(m.f, 'kjtb-fr__hlface'));
        var tx = el('span', 'kjtb-fr__hltx'); tx.appendChild(el('q', '', m.x.length > 220 ? m.x.slice(0, 220) + '…' : m.x));
        tx.appendChild(el('small', '', (f ? f.name : m.f) + ' · ' + (w ? w.t : m.w) + (m.pt ? ' · ' + m.pt : '') + (HL.named(m.k) ? ' · ' + HL.name(m.k) : '')));
        it.appendChild(tx); list.appendChild(it);
      });
      s.appendChild(list);
      if (!HL.signedIn) s.appendChild(el('p', 'kjtb-fr__hlnote', T('Kept on this device. Sign in to keep them on your account too.')));
      view.appendChild(s);
      var tp = box.getBoundingClientRect().top; if (tp < 0) box.scrollIntoView({ block: 'start' });
    }

    /* ---- the Bible places: the verses in a small window, and "Open in the Bible" ---- */
    var pop = null, books = {};
    function trNow() { var t = document.getElementById('kjtb-translation'); return (t && t.value) || 'eng-kjv'; }
    function bookIn(tr, code) {
      if (!books[tr]) books[tr] = cached(url('books', { tr: tr })).catch(function (e) { delete books[tr]; throw e; });
      var C = window.KJTB_CANON || function (x) { return x; };
      return books[tr].then(function (d) { return (d || []).filter(function (x) { return C(x.book_code) === code; })[0] || null; });
    }
    function verses(d) {
      if (!pop) {
        pop = el('div', 'kjtb-fr__pop'); pop.setAttribute('role', 'dialog');
        pop.appendChild(btn('kjtb-fr__px', '×', function () { pop.hidden = true; })); pop.querySelector('.kjtb-fr__px').setAttribute('aria-label', T('Close'));
        pop.appendChild(el('strong', 'kjtb-fr__pt')); pop.appendChild(el('div', 'kjtb-fr__pv')); pop.appendChild(el('p', 'kjtb-fr__pn'));
        pop.appendChild(btn('kjtb-fr__open', '📖 ' + T('Open in the Bible'), function () { var x = pop._go; if (!x) return; pop.hidden = true; if (window.KJTB_MODE) KJTB_MODE('bible'); location.hash = '#/read/' + encodeURIComponent(x.tr) + '/' + encodeURIComponent(x.b) + '/' + x.c + '/' + x.v + (x.v2 ? '-' + x.v2 : ''); }));
        document.body.appendChild(pop);
      }
      var c = +d.c, v = +d.v, v2 = +d.v2 || 0, name = d.n, tr = trNow();
      pop.hidden = false; pop._go = null;
      pop.querySelector('.kjtb-fr__pt').textContent = name + ' ' + c + (window.KJTB_CV||(/^de\b/i.test(document.documentElement.lang)?',':':')) + v + (v2 ? '–' + v2 : '');
      var pv = pop.querySelector('.kjtb-fr__pv'), pn = pop.querySelector('.kjtb-fr__pn'); pv.textContent = T('Loading…'); pn.innerHTML = '';
      if (d.b === 'PSA' && c >= 9 && c <= 147) {
        pn.appendChild(document.createTextNode(T('The Fathers often number the Psalms as the Greek Bible does.') + ' '));
        pn.appendChild(btn('kjtb-fr__alt', T('Show Psalm {n}').replace('{n}', c + 1), function () { verses({ b: 'PSA', n: name, c: c + 1, v: v, v2: v2 || '' }); }));
      }
      bookIn(tr, d.b).then(function (b) { if (b) return [tr, b]; return tr === 'eng-kjv' ? null : bookIn('eng-kjv', d.b).then(function (x) { return x ? ['eng-kjv', x] : null; }); }).then(function (hit) {
        if (!hit) { pv.textContent = T('This book is not in this Bible.'); return; }
        return cached(url('chapter', { tr: hit[0], book: hit[1].book_code, chapter: c })).then(function (rows) {
          var vs = (rows || []).filter(function (r) { return +r.verse >= v && +r.verse <= (v2 || v); }).slice(0, 12);
          if (!vs.length) { pv.textContent = T('This verse is not in this Bible.'); return; }
          pv.innerHTML = ''; vs.forEach(function (r) { var p = el('p'); p.appendChild(el('sup', '', String(r.verse))); p.appendChild(document.createTextNode(' ' + String(r.text).replace(/\\\+?wj\*?|<[^>]*>/g, ''))); pv.appendChild(p); });
          var tro = window.KJTB && KJTB.versions && KJTB.versions[hit[0]]; if (tro && tro[2] === 'rtl') pv.dir = 'rtl'; else pv.removeAttribute('dir');
          pop._go = { tr: hit[0], b: hit[1].book_code, c: c, v: v, v2: v2 };
        });
      }).catch(function () { pv.textContent = T('Open this once with internet: it is then kept on this device.'); });
    }

    /* ---- Listen: the device's own voice reads the writing, paragraph by paragraph, and goes on to the next part ---- */
    var tts = { on: false, paused: false, list: [], at: 0, gen: 0, auto: false, now: null };
    function queue() { var out = []; [].forEach.call(view.querySelectorAll('.kjtb-fr__u'), function (u) { sentences(speakable(u)).forEach(function (t) { out.push({ el: u, t: t }); }); }); return out; }
    function score(v) { var n = v.name || ''; return (/natural|neural|premium|enhanced/i.test(n) ? 8 : 0) + (/online|google|siri/i.test(n) ? 4 : 0) + (/en[-_]GB/i.test(v.lang) ? 1 : 0) + (v.default ? 1 : 0); }
    function voice() {
      var all = (S && S.getVoices()) || [], en = all.filter(function (v) { return /^en([-_]|$)/i.test(v.lang || ''); }).sort(function (a, b) { return score(b) - score(a); }), keep = null;
      try { keep = localStorage.getItem('kjtb_tts_voice_en'); } catch (e) {}
      return en.filter(function (v) { return v.name === keep; })[0] || en[0] || null;
    }
    function paint() {
      bar.hidden = !tts.on; bPlay.textContent = tts.paused ? '▶ ' + T('Continue') : '⏸ ' + T('Pause');
      [].forEach.call(box.querySelectorAll('.kjtb-fr__listen'), function (b) { b.classList.toggle('is-on', tts.on); });
    }
    function mark(p) { if (tts.now) tts.now.classList.remove('kjtb-now'); tts.now = p; if (!p) return; p.classList.add('kjtb-now'); var r = p.getBoundingClientRect(); if (r.top < 90 || r.bottom > innerHeight - 90) p.scrollIntoView({ block: 'center', behavior: 'smooth' }); }
    function speak() {
      var my = ++tts.gen; if (!tts.on || tts.paused) return;
      if (tts.at >= tts.list.length) { tts.auto = true; if (step(1) === false) { tts.auto = false; stopT(); } return; }
      var it = tts.list[tts.at], u = new SpeechSynthesisUtterance(it.t), v = voice();
      if (v) { u.voice = v; u.lang = v.lang; } else u.lang = 'en-GB';
      u.rate = +rate.value || 1; mark(it.el);
      u.onend = function () { if (my !== tts.gen || !tts.on || tts.paused) return; tts.at++; speak(); };
      u.onerror = function (e) { if (my !== tts.gen || !tts.on || tts.paused) return; if (e && /interrupted|canceled/.test(e.error)) return; tts.at++; setTimeout(speak, 50); };
      try { S.speak(u); } catch (e) { stopT(); }
    }
    function listen() {
      if (tts.on) { stopT(); return; }
      if (!S || !window.SpeechSynthesisUtterance) { bar.hidden = false; tnote.textContent = T('This device has no voice for this language. You can add one in the settings of your device (Speech, or Text-to-speech), or try another browser.'); bPlay.hidden = bStop.hidden = rl.hidden = true; return; }
      [].forEach.call(document.querySelectorAll('audio,video'), function (a) { try { a.pause(); } catch (e) {} });
      try { S.cancel(); } catch (e) {}
      function go() {
        bPlay.hidden = bStop.hidden = rl.hidden = false;
        if (!voice()) { bar.hidden = false; tnote.textContent = T('This device has no voice for this language. You can add one in the settings of your device (Speech, or Text-to-speech), or try another browser.'); bPlay.hidden = bStop.hidden = rl.hidden = true; return; }
        tnote.textContent = '';
        tts.on = true; tts.paused = false; tts.list = queue();
        var first = 0, top = 0; tts.list.some(function (x, i) { if (x.el.getBoundingClientRect().bottom > 80) { first = i; return true; } return false; }); top = first;
        tts.at = top; paint(); speak();
      }
      if (voice()) go(); else { var done = false, f = function () { if (done) return; done = true; go(); }; try { S.addEventListener('voiceschanged', f); } catch (e) {} setTimeout(f, 1500); }
    }
    function pause() { tts.paused = true; tts.gen++; try { S.cancel(); } catch (e) {} paint(); }
    function resume() { tts.paused = false; paint(); setTimeout(speak, 60); }
    function stopT() { if (!tts.on && !tts.now) { bar.hidden = true; return; } tts.on = false; tts.paused = false; tts.auto = false; tts.gen++; try { S && S.cancel(); } catch (e) {} mark(null); paint(); }
    document.addEventListener('visibilitychange', function () { /* the phone's browser stops the voice in the background: it goes on from the same place */ });

    function show() {
      box.hidden = false;
      var go = function () { if (cur) return; last = store('last'); if (last && father(last.f)) open(last.f, last.w, last.n || 0); else start(); };
      if (cat) { go(); return; }
      wait(T('Loading…'));
      libCat().then(function (c) { cat = c; fillFathers(); go(); }, function () { wait(T('Open this once with internet: it is then kept on this device.')); });
    }
    function hide() { stopT(); hlHide(); box.hidden = true; if (pop) pop.hidden = true; }
    box.hidden = true;
    return { show: show, hide: hide, font: applyFont };
  }

  /* 4.97.0: for the Library of the app (panels.js): the Fathers kept on this device; keep one (with its progress)
     or take it off. The same copies as the Father's own "Keep on this device" button. */
  function libKeep(f, onProg, stopped) {
    var i = 0, ok = 0;
    return new Promise(function (done) {
      (function next() {
        if (stopped && stopped()) return done('stopped');
        if (i >= f.works.length) {
          if (ok === f.works.length) { var k = store('kept') || {}; k[f.id] = Date.now(); store('kept', k); return done('ok'); }
          return done(navigator.onLine ? 'partial' : 'offline');
        }
        var w = f.works[i++]; if (onProg) onProg(i / f.works.length, w.t + ' · ' + i + ' / ' + f.works.length);
        var u = url('lib_work', { f: f.id, w: w.id });
        fetch(u, { credentials: 'omit' }).then(function (r) { if (!r.ok) throw 0; ok++; if (!navigator.serviceWorker || !navigator.serviceWorker.controller) return caches.open('kjtb-public-verses-3.6.0').then(function (c) { return c.put(u, r); }); }).catch(function () {}).then(next);
      })();
    });
  }
  function libRemove(fid) {
    var k = store('kept') || {}; delete k[fid]; store('kept', k);
    return caches.keys().then(function (ks) { return Promise.all(ks.map(function (n) { return caches.open(n).then(function (c) { return c.keys().then(function (rs) { return Promise.all(rs.filter(function (r) { var u = new URL(r.url); return u.searchParams.get('op') === 'lib_work' && u.searchParams.get('f') === fid; }).map(function (r) { return c.delete(r); })); }); }); })); }).catch(function () {});
  }
  window.KJT_FATHERS = { mount: mount, reader: reader, face: face,
    lib: { cat: function () { return libCat(); }, kept: function () { return store('kept') || {}; }, keep: libKeep, remove: libRemove } };
  var auto = document.querySelector('[data-kjt-hf-page]');
  if (auto) mount(auto, {});
})();
