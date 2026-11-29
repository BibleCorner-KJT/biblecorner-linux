/* KJT Local Bible 4.48.0 (4.50.0: also in the Bible reader, KJT_FATHERS.reader) · The Holy Fathers: their writings to read (website page and the app).
   KJT_FATHERS.mount(element, options) shows the library in any element:
     - the page "The Holy Fathers" (The Faith > Know): the address remembers where you are (#/basil/on-the-spirit/3);
     - the app's menu: the phone's Back steps back (options.sub / options.onBack).
   A Father's writings can be kept on the device (the offline copy keeps them), to read without internet.
   The last place read is remembered on this device. */
(function () {
  'use strict';
  var CFG = window.KJTB_HF || window.KJTB_OFFLINE_CONFIG || {};
  /* 4.49.0: the Fathers' portraits (assets/img/fathers/<id>.webp, and <id>-full.webp with the name) */
  var IMG = (function () { var sc = document.currentScript; return sc && sc.src ? sc.src.replace(/fathers\.js(\?.*)?$/, 'img/fathers/') : ''; })();
  var PORTRAIT = { 'clement-rome': 1, ignatius: 1, polycarp: 1, justin: 1, irenaeus: 1, athenagoras: 1, theophilus: 1, hippolytus: 1, cyprian: 1, thaumaturgus: 1, 'dionysius-alex': 1, methodius: 1, athanasius: 1, ephrem: 1, aphrahat: 1, basil: 1, 'cyril-jer': 1, nazianzen: 1, nyssa: 1, macarius: 1, hilary: 1, ambrose: 1, chrysostom: 1, augustine: 1, cassian: 1, 'cyril-alex': 1, leo: 1, vincent: 1, 'gregory-dialogist': 1, isaac: 1, damascene: 1 };
  /* the early writings and the Councils have an emblem instead of a portrait */
  var EMBLEM = { didache: '📜', diognetus: '✉️', barnabas: '✉️', hermas: '🐑', councils: '☦' };
  function face(id, cls, full) {
    if (PORTRAIT[id] && IMG) { var im = el('img', cls); im.src = IMG + id + (full ? '-full' : '') + '.webp?v=1'; im.alt = ''; im.loading = 'lazy'; im.decoding = 'async'; im.width = full ? 640 : 240; im.height = full ? 640 : 240; return im; }
    var e = el('span', cls + ' kjt-hf__emblem', EMBLEM[id] || '☦'); e.setAttribute('aria-hidden', 'true'); return e;
  }
  /* 4.49.0: birth and repose (c. = about; the year of birth is unknown for a few) */
  var LIFE = { 'clement-rome': '† c. 99', ignatius: 'c. 35 – c. 108', polycarp: 'c. 69 – c. 155', justin: 'c. 100 – c. 165', irenaeus: 'c. 130 – c. 202', athenagoras: 'c. 133 – c. 190', theophilus: '† c. 183', hippolytus: 'c. 170 – c. 235', cyprian: 'c. 210 – 258', thaumaturgus: 'c. 213 – c. 270', 'dionysius-alex': 'c. 190 – 264', methodius: '† c. 311', athanasius: 'c. 296 – 373', ephrem: 'c. 306 – 373', aphrahat: 'c. 270 – c. 345', basil: 'c. 330 – 379', 'cyril-jer': 'c. 313 – 386', nazianzen: 'c. 329 – 390', nyssa: 'c. 335 – c. 395', macarius: 'c. 300 – 391', hilary: 'c. 310 – c. 367', ambrose: 'c. 339 – 397', chrysostom: 'c. 347 – 407', augustine: '354 – 430', cassian: 'c. 360 – c. 435', 'cyril-alex': 'c. 376 – 444', leo: 'c. 400 – 461', vincent: '† c. 445', 'gregory-dialogist': 'c. 540 – 604', isaac: 'c. 613 – c. 700', damascene: 'c. 675 – 749', didache: 'c. 70 – 120', diognetus: '2nd century', barnabas: 'c. 100 – 130', hermas: '2nd century', councils: '325 – 787' };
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
  function url(op, p) { var u = new URL(ajax(), location.href); u.search = new URLSearchParams(Object.assign({ action: 'kjtb_data', op: op, v: '1' }, p || {})); return u.href; }
  function get(op, p) { return fetch(url(op, p), { credentials: 'omit' }).then(function (r) { return r.json(); }).then(function (j) { if (!j || !j.success) throw new Error((j && j.data && j.data.message) || 'error'); return j.data; }); }

  var ERAS = [
    ['The Apostolic Fathers', 'Disciples of the Apostles, and the first writings after the New Testament.', ['didache', 'clement-rome', 'ignatius', 'polycarp', 'diognetus', 'barnabas', 'hermas']],
    ['Before the Council of Nicaea', 'Martyrs and teachers of the second and third centuries.', ['justin', 'irenaeus', 'athenagoras', 'theophilus', 'hippolytus', 'cyprian', 'thaumaturgus', 'dionysius-alex', 'methodius']],
    ['The great Fathers of the fourth century', 'The age of the Creed: the Trinity and the Holy Spirit defended, and the desert in bloom.', ['athanasius', 'ephrem', 'aphrahat', 'basil', 'cyril-jer', 'nazianzen', 'nyssa', 'macarius', 'hilary', 'ambrose', 'chrysostom']],
    ['The fifth century and after', 'Christ, true God and true man; the monks; and the Orthodox faith set out.', ['augustine', 'cassian', 'cyril-alex', 'leo', 'vincent', 'gregory-dialogist', 'isaac', 'damascene']],
    ['The Holy Councils', 'The Creed, the definitions and the canons of the Ecumenical and local Councils.', ['councils']]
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
    'damascene': 'Monk of Mar Saba; An Exact Exposition of the Orthodox Faith.',
    'councils': 'The Creed of Nicaea and Constantinople, and the decrees and canons of the Councils.'
  };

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
      if (!cat) { loading(); get('lib_index').then(function (c) { cat = c; draw(); }, failed); return; }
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
    function drawIndex() {
      setTitle(T('The Holy Fathers')); view.innerHTML = '';
      var head = el('div', 'kjt-hf__intro');
      head.appendChild(el('p', '', T('The writings of the Holy Fathers, from the disciples of the Apostles to St John of Damascus, and the Holy Councils. Read them here, or keep them on your device to read without internet.')));
      head.appendChild(el('p', 'kjt-hf__note', T('In English: the classic translations of the Ante-Nicene and Nicene and Post-Nicene Fathers (Schaff and Wace), free for everyone to read.')));
      view.appendChild(head);
      var last = store('last');
      if (last && father(last.f)) {
        var lf = father(last.f), lw = lf.works.filter(function (w) { return w.id === last.w; })[0];
        if (lw) { var c = btn('kjt-hf__continue', '', function () { go([last.f, last.w, last.n || 0]); }); c.appendChild(face(last.f, 'kjt-hf__cface')); var ct = el('span', 'kjt-hf__ctext'); ct.appendChild(el('span', 'kjt-hf__k', '📖 ' + T('Continue reading'))); ct.appendChild(el('strong', '', lw.t)); ct.appendChild(el('small', '', lf.name + (last.t ? ' · ' + last.t : ''))); c.appendChild(ct); view.appendChild(c); }
      }
      var q = el('input', 'kjt-hf__search'); q.type = 'search'; q.placeholder = T('Find a Father or a work…'); view.appendChild(q);
      var list = el('div', 'kjt-hf__eras'); view.appendChild(list);
      function fill() {
        var s = q.value.trim().toLowerCase(); list.innerHTML = '';
        ERAS.forEach(function (e) {
          var fs = e[2].map(father).filter(Boolean).filter(function (f) { return !s || (f.name + ' ' + (ABOUT[f.id] || '') + ' ' + f.works.map(function (w) { return w.t; }).join(' ')).toLowerCase().indexOf(s) >= 0; });
          if (!fs.length) return;
          var sec = el('section', 'kjt-hf__era'); sec.appendChild(el('h3', '', T(e[0]))); sec.appendChild(el('p', 'kjt-hf__erap', T(e[1])));
          var g = el('div', 'kjt-hf__grid'); fs.forEach(function (f) { g.appendChild(card(f)); }); sec.appendChild(g); list.appendChild(sec);
        });
        if (!list.children.length) list.appendChild(el('p', 'kjt-hf__wait', T('Nothing found.')));
      }
      q.addEventListener('input', fill); fill();
    }
    function drawFather(f) {
      setTitle(f.name); view.innerHTML = '';
      var top = el('div', 'kjt-hf__fhead');
      top.appendChild(btn('kjt-hf__back', '‹ ' + T('All the Fathers'), function () { go([]); }));
      var hero = el('div', 'kjt-hf__hero'), pw = el('div', 'kjt-hf__pwrap'); pw.appendChild(face(f.id, 'kjt-hf__portrait', true)); hero.appendChild(pw); /* the site's watermark wraps the picture inside this frame */
      var ht = el('div', 'kjt-hf__htext');
      ht.appendChild(el('h2', '', f.name)); ht.appendChild(el('p', 'kjt-hf__when', life(f)));
      if (ABOUT[f.id]) ht.appendChild(el('p', 'kjt-hf__about', T(ABOUT[f.id])));
      bio(f.id, ht);
      var keep = btn('kjt-hf__keep', '', function () { keepAll(f, keep); }); paintKeep(f, keep); ht.appendChild(keep);
      hero.appendChild(ht); top.appendChild(hero);
      view.appendChild(top);
      var ul = el('div', 'kjt-hf__works');
      f.works.forEach(function (w) {
        var b = btn('kjt-hf__work', '', function () { go([f.id, w.id, 0]); });
        b.appendChild(el('strong', '', w.t)); b.appendChild(el('small', '', w.n > 1 ? w.n + ' ' + T('parts') : ''));
        ul.appendChild(b);
      });
      view.appendChild(ul);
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
        art.appendChild(el('p', 'kjt-hf__src', T('Translation: Ante-Nicene and Nicene and Post-Nicene Fathers, and other editions in the public domain.')));
        view.appendChild(art); applyFont();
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
  /* ---------- 4.50.0 · The Holy Fathers in the Bible reader (Bible Corner and the app): the switch "Bible | Holy Fathers"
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

  function reader(card) {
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
    var head = card.querySelector('.kjtb-mode'); (head || card.firstChild).after(box);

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
      view.innerHTML = ''; var s = el('div', 'kjtb-fr__start'); s.appendChild(el('p', 'kjtb-fr__lead', T('Choose a Father to read')));
      ERAS.forEach(function (e) { var g = el('div', 'kjtb-fr__grid'); e[2].forEach(function (id) { var f = father(id); if (!f) return;
        var b = btn('kjtb-fr__who', '', function () { open(f.id, f.works[0].id, 0); }); b.appendChild(face(f.id, 'kjtb-fr__face')); var tx = el('span'); tx.appendChild(el('strong', '', f.name)); tx.appendChild(el('small', '', life(f))); b.appendChild(tx); g.appendChild(b); });
        if (g.children.length) { s.appendChild(el('h3', 'kjtb-fr__era', T(e[0]))); s.appendChild(g); } });
      view.appendChild(s);
    }
    function open(fid, wid, n, keepSpeech) {
      if (!keepSpeech) stopT();
      var f = father(fid); if (!f) { start(); return; }
      if (!f.works.some(function (w) { return w.id === wid; })) { wid = f.works[0].id; n = 0; }
      wait(T('Loading…'));
      libWork(fid, wid).then(function (w) {
        var parts = w.p && w.p.length ? w.p : [{ t: '', h: '' }]; n = Math.max(0, Math.min(n || 0, parts.length - 1));
        var p = parts[n]; cur = { f: fid, w: wid, n: n, parts: parts.length };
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
        art.appendChild(el('p', 'kjt-hf__src', T('Translation: Ante-Nicene and Nicene and Post-Nicene Fathers, and other editions in the public domain.')));
        view.appendChild(art); applyFont();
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
      var a = e.target.closest && e.target.closest('a[href^="#"]');
      if (a) { e.preventDefault(); var t = view.querySelector('[id="' + a.getAttribute('href').slice(1).replace(/"/g, '') + '"]'); if (t) t.scrollIntoView({ block: 'center', behavior: 'smooth' }); return; }
      var u = tts.on && e.target.closest && e.target.closest('.kjtb-fr__u');
      if (u && !(getSelection && String(getSelection()))) { var i = tts.list.map(function (x) { return x.el; }).indexOf(u); if (i >= 0) { tts.at = i; tts.paused = false; tts.gen++; S.cancel(); setTimeout(speak, 80); paint(); } }
    });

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
      pop.querySelector('.kjtb-fr__pt').textContent = name + ' ' + c + ':' + v + (v2 ? '–' + v2 : '');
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
    function hide() { stopT(); box.hidden = true; if (pop) pop.hidden = true; }
    box.hidden = true;
    return { show: show, hide: hide, font: applyFont };
  }

  window.KJT_FATHERS = { mount: mount, reader: reader, face: face };
  var auto = document.querySelector('[data-kjt-hf-page]');
  if (auto) mount(auto, {});
})();
