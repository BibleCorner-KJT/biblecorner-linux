# only for the test machine: opens the app's pages one after another and takes pictures of the window
import ctypes, os, subprocess, sys, time, traceback
OUT = os.environ['SMOKE']
def log(*a):
    with open(OUT + '/log.txt', 'a') as f: f.write(' '.join(str(x) for x in a) + '\n')
def shot(n):
    """the window as the app draws it"""
    from gi.repository import Gtk, Graphene
    try:
        w = Gtk.Application.get_default().get_active_window(); p = Gtk.WidgetPaintable.new(w); W, H = w.get_width(), w.get_height(); s = Gtk.Snapshot(); p.snapshot(s, W, H)
        node = s.to_node(); r = Graphene.Rect(); r.init(0, 0, W, H); w.get_native().get_renderer().render_texture(node, r).save_to_png('%s/%s.png' % (OUT, n))
    except Exception: log('shot', n, traceback.format_exc()[-300:])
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
        w.bible.search_btn.set_active(True) if hasattr(w.bible, 'search_btn') else None; yield 1500; shot('01-search')
        for i, k in enumerate([] if os.environ.get('SMOKE_WEB') else ['today', 'study', 'library', 'maps', 'dict', 'church', 'settings', 'pray', 'menu'], 2):
            try: w.show(k); yield 3500; shot('%02d-%s' % (i, k))
            except Exception: log(k, traceback.format_exc()[-400:])
        # 4.81: the games and the pages drawn by the app itself
        for i, k in enumerate(['fun', 'atlas', 'measures', 'alphabet', 'helps'], 20):
            try: w.show(k); yield 3500; log(k, type(w.pages.get(k)).__name__); shot('%02d-%s' % (i, k))
            except Exception: log(k, traceback.format_exc()[-600:])
        from kjt import native
        log('no web engine:', not any(x in sys.modules for x in ('WebKit', 'gi.repository.WebKit')))
        for i, k in enumerate(['chess', 'sail', 'tower', 'sudoku', 'jonah', 'solitaire', 'manna'], 30):
            try:
                w.show('fun'); w.pages['fun'].play(k); yield 3000
                v = w.pages['fun'].view; log('game', k, v.app.game is not None, v.get_width(), v.get_height(), 'full', w.is_fullscreen())
                for _n in range(3):
                    c = v.app.card
                    if c is None: break
                    c.btns[0].f(); yield 1200
                yield 1500; shot('%02d-%s' % (i, k)); v.app.quit(); yield 2500
            except Exception: log('game', k, traceback.format_exc()[-600:])
        # the sound
        try:
            from kjt import audio
            from gi.repository import Gst
            log('sound', [n for n in ('playbin', 'mpg123audiodec', 'scaletempo', 'directsoundsink', 'wasapi2sink', 'souphttpsrc', 'curlhttpsrc', 'giosrc', 'avdec_mp3', 'id3demux') if Gst.ElementFactory.find(n)])
        except Exception: log('sound', traceback.format_exc()[-400:])
        try:
            from kjt.core import NET; log('online', NET.online())
            import urllib.request; log('https', urllib.request.urlopen('https://raw.githubusercontent.com/BibleCorner-KJT/biblecorner-linux/main/LICENSE', timeout=15).status)
        except Exception as e: log('https', e)
        try:
            from kjt import win; log('bundle', win.version_of(win.bundle()) or 'not installed'); win.stay_awake(True); win.stay_awake(False)
            r = []; win.locate(r.append, 6); yield 17000; log('where am I', r)
        except Exception: log('win', traceback.format_exc()[-400:])
        try:
            from gi.repository import Gio; b = Gio.bus_get_sync(Gio.BusType.SESSION, None); log('bus', b.get_unique_name(), 'one app', app.get_is_registered(), app.get_is_remote())
        except Exception as e: log('bus', e)
        # a chapter read aloud
        try:
            a = w.audio; log('audio has', [x for x in dir(a) if not x.startswith('_')][:60])
        except Exception: log('audio', traceback.format_exc()[-300:])
        try:
            from kjt import native; log('game sounds', native.sound_test())
        except Exception: log('game sounds', traceback.format_exc()[-400:])
        try:   # the sound: an MP3 is read and played to its end (the test machine has no loudspeaker)
            from gi.repository import Gst
            f = os.environ.get('SMOKE_MP3')
            if f:
                for src in ('filesrc location="%s"' % f.replace('\\', '/'), 'souphttpsrc location=' + os.environ.get('SMOKE_URL', '')):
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
