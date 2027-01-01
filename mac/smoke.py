# only for the test machine: opens the app's pages one after another and takes pictures of the screen
import os, subprocess, sys, time, traceback
OUT = os.environ['SMOKE']
def log(*a):
    with open(OUT + '/log.txt', 'a') as f: f.write(' '.join(str(x) for x in a) + '\n')
def shot(n): subprocess.run(['/usr/sbin/screencapture', '-x', '-t', 'jpg', '%s/%s.jpg' % (OUT, n)])
def go(App):
    from gi.repository import GLib, Gtk, Adw
    app = App()
    def steps():
        t0 = time.time()
        from kjt.core import STORE
        while not STORE.bibles() and time.time() - t0 < 150: yield 1000
        log('bibles', STORE.bibles(), round(time.time() - t0), 's'); yield 14000
        w = app.get_windows()[0]; log('gtk', Gtk.get_major_version(), Gtk.get_minor_version(), 'adw', Adw.get_minor_version(), type(w.get_native().get_renderer()).__name__, 'lang', os.environ.get('LANG'))
        shot('01-bible')
        try: w.bible.scroll.get_vadjustment().set_value(300)
        except Exception: log('scroll', traceback.format_exc()[-300:])
        yield 1500; shot('01-bible-b')
        from kjt import mac; w.bible.search_btn.set_active(True) if hasattr(w.bible, 'search_btn') else None; yield 1500; shot('01-search')
        for i, k in enumerate([] if os.environ.get('SMOKE_WEB') else ['today', 'study', 'library', 'maps', 'dict', 'church', 'settings', 'pray', 'menu'], 2):
            try: w.show(k); yield 3500; shot('%02d-%s' % (i, k))
            except Exception: log(k, traceback.format_exc()[-400:])
        for i, k in enumerate(['fun', 'atlas', 'measures', 'alphabet', 'helps'], 20):
            try:
                log('open', k); w.show(k); log('opened', k); yield 7000
                for _i in range(20):
                    if k != 'fun' or w.pages[k].wv.ready: log('ready after', 7 + _i); break
                    yield 1000
                pg = w.pages.get(k); wv = getattr(pg, 'wv', None); log(k, type(pg).__name__, 'web', wv and wv.uri, wv and wv.title, wv and wv.rect)
                if wv:
                    wv.run_js("document.body.innerText.length+' '+location.protocol+' '+(function(){try{localStorage.setItem('k','1');return localStorage.getItem('k')}catch(e){return e}})()", lambda r, e, k=k: log('  js', k, r, e)); yield 800
                shot('%02d-%s' % (i, k))
            except Exception: log(k, traceback.format_exc()[-600:])
        # a click in the web page, as from the mouse (the system's own way, and the app's)
        try:
            import AppKit; Q = None
        except Exception: Q = None
        for k in ('measures', 'fun'):
            try:
                import AppKit
                w.show(k); yield 4000
                wv = w.pages[k].wv
                wv.run_js("window.__c=0;window.__m=0;window.__k='';['mousedown'].forEach(n=>document.addEventListener(n,()=>window.__c++,true));document.addEventListener('mousemove',()=>window.__m++,true);document.addEventListener('keydown',e=>window.__k+=e.key,true);1"); yield 300
                f = wv.win.frame(); H = AppKit.NSScreen.screens()[0].frame().size.height; x, y = f.origin.x + 300, H - (f.origin.y + 300)
                log('front', AppKit.NSApp().isActive(), 'key', wv.win.isKeyWindow(), 'level', wv.win.level())
                try:
                    from ctypes import CDLL, Structure, c_double, c_void_p, c_uint32, c_int
                    cg = CDLL('/System/Library/Frameworks/CoreGraphics.framework/CoreGraphics')
                    class P(Structure): _fields_ = [('x', c_double), ('y', c_double)]
                    cg.CGEventCreateMouseEvent.restype = c_void_p; cg.CGEventCreateMouseEvent.argtypes = [c_void_p, c_uint32, P, c_uint32]; cg.CGEventPost.argtypes = [c_uint32, c_void_p]
                    for t in (5, 1, 2, 5, 1, 2): cg.CGEventPost(0, cg.CGEventCreateMouseEvent(None, t, P(x + (t == 5) * 4, y), 0)); yield 250
                    cg.CGEventCreateKeyboardEvent.restype = c_void_p; cg.CGEventCreateKeyboardEvent.argtypes = [c_void_p, c_uint32, c_int]
                    for d in (1, 0): cg.CGEventPost(0, cg.CGEventCreateKeyboardEvent(None, 0, d)); yield 200
                except Exception: log('cg', traceback.format_exc()[-300:])
                yield 1000; wv.run_js("window.__c+' clicks, '+window.__m+' moves, keys '+window.__k", lambda r, e, k=k: log('mouse in', k, ':', r, e)); yield 700; log('key now', wv.win.isKeyWindow()); shot('30-clicked-' + k)
            except Exception: log('click', traceback.format_exc()[-600:])
        # the sound
        try:
            from kjt import audio
            from gi.repository import Gst
            log('sound', [n for n in ('playbin', 'mpg123audiodec', 'scaletempo', 'osxaudiosink', 'souphttpsrc', 'curlhttpsrc', 'giosrc', 'avdec_mp3', 'id3demux') if Gst.ElementFactory.find(n)])
        except Exception: log('sound', traceback.format_exc()[-400:])
        try:
            from kjt.core import NET; log('online', NET.online())
            import urllib.request; log('https', urllib.request.urlopen('https://raw.githubusercontent.com/BibleCorner-KJT/biblecorner-linux/main/LICENSE', timeout=15).status)
        except Exception as e: log('https', e)
        try:
            from kjt import mac; log('bundle', mac.version_of(mac.bundle()))
            from kjt import church; r = []; log('location class', __import__('CoreLocation').__name__)
        except Exception: log('mac', traceback.format_exc()[-400:])
        # a chapter read aloud
        try:
            a = w.audio; log('audio has', [x for x in dir(a) if not x.startswith('_')][:60])
        except Exception: log('audio', traceback.format_exc()[-300:])
        # a question over a web page: the page steps aside
        try:
            w.show('measures'); yield 2000; app.keys(); yield 1500; log('page aside under a question:', w.pages['measures'].wv.win.isVisible() is False or not w.pages['measures'].wv.win.isVisible()); shot('31-question'); w.get_visible_dialog().close(); yield 1000; log('and back:', w.pages['measures'].wv.win.isVisible())
        except Exception: log('question', traceback.format_exc()[-300:])
        try:   # the sound: an MP3 is read and played to its end (the test machine has no loudspeaker)
            from gi.repository import Gst
            f = os.environ.get('SMOKE_MP3')
            if f:
                for src in ('filesrc location="%s"' % f, 'souphttpsrc location=' + os.environ.get('SMOKE_URL', '')):
                    p = Gst.parse_launch(src + ' ! decodebin ! audioconvert ! scaletempo ! audioconvert ! audioresample ! fakesink'); p.set_state(Gst.State.PLAYING)
                    m = p.get_bus().timed_pop_filtered(30 * Gst.SECOND, Gst.MessageType.EOS | Gst.MessageType.ERROR); log('mp3', src[:12], m.type if m else 'nothing', m.parse_error() if m and m.type == Gst.MessageType.ERROR else ''); p.set_state(Gst.State.NULL)
        except Exception: log('mp3', traceback.format_exc()[-400:])
        try:
            from gi.repository import Pango
            for fam, txt in (('System Font Bold', '教父论约'), ('Serif', '约经'), ('Sans', '经论')):
                lay = w.create_pango_layout(txt); lay.set_font_description(Pango.FontDescription(fam + ' 14')); it = lay.get_iter(); fs = []
                while True:
                    r = it.get_run_readonly()
                    if r: fs.append(r.item.analysis.font.describe().to_string())
                    if not it.next_run(): break
                log('letters', fam, fs)
        except Exception: log('letters', traceback.format_exc()[-300:])
        for l in ('ar', 'zh', 'hi', 'ml'):
            from kjt.core import SET
            SET.set('lang', l); SET.set('lang_chosen', True); w.language_changed(); yield 3000; w.show('today'); yield 2500; shot('4-' + l); w.show('bible'); yield 6000; shot('5-' + l); b = w.bible; log(l, 'chapter', b.tr, b.book, b.ch, 'letters', b.view.get_buffer().get_char_count(), 'high', b.view.get_height(), 'in db', len(STORE.chapters(b.tr, b.book) or []))
        log('END'); app.really_quit()
    g = steps()
    def nxt():
        try: ms = next(g)
        except StopIteration: return False
        except Exception: log('FAILED', traceback.format_exc()); app.really_quit(); return False
        GLib.timeout_add(ms, nxt); return False
    GLib.timeout_add(4000, nxt)
    return app
