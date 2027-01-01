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
        log('bibles', STORE.bibles(), round(time.time() - t0), 's'); yield 6000
        w = app.get_windows()[0]; log('gtk', Gtk.get_major_version(), Gtk.get_minor_version(), 'adw', Adw.get_minor_version(), type(w.get_native().get_renderer()).__name__, 'lang', os.environ.get('LANG'))
        shot('01-bible')
        for i, k in enumerate(['today', 'study', 'library', 'maps', 'dict', 'church', 'settings', 'pray', 'menu'], 2):
            try: w.show(k); yield 3500; shot('%02d-%s' % (i, k))
            except Exception: log(k, traceback.format_exc()[-400:])
        for i, k in enumerate(['fun', 'atlas', 'measures', 'alphabet', 'helps'], 20):
            try:
                w.show(k); yield 7000
                pg = w.pages.get(k); wv = getattr(pg, 'wv', None); log(k, type(pg).__name__, 'web', wv and wv.uri, wv and wv.title, wv and wv.rect)
                if wv:
                    wv.run_js("document.body.innerText.length+' '+location.protocol+' '+(function(){try{localStorage.setItem('k','1');return localStorage.getItem('k')}catch(e){return e}})()", lambda r, e, k=k: log('  js', k, r, e)); yield 800
                shot('%02d-%s' % (i, k))
            except Exception: log(k, traceback.format_exc()[-600:])
        # a click in the web page, as from the mouse
        try:
            import AppKit
            w.show('fun'); yield 3000
            wv = w.pages['fun'].wv
            if wv:
                wv.run_js("window.__c=0;document.addEventListener('click',()=>window.__c++,true);1"); yield 300
                for ty in (1, 2):
                    e = AppKit.NSEvent.mouseEventWithType_location_modifierFlags_timestamp_windowNumber_context_eventNumber_clickCount_pressure_(ty, (200, 200), 0, time.time(), wv.win.windowNumber(), None, 0, 1, 1.0)
                    AppKit.NSApp().postEvent_atStart_(e, False); yield 150
                yield 800; wv.run_js('window.__c', lambda r, e: log('clicks that reached the page:', r, e)); yield 500; shot('30-clicked')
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
        for l in ('ar', 'zh', 'hi', 'ml'):
            from kjt.core import SET
            SET.set('lang', l); SET.set('lang_chosen', True); w.language_changed(); yield 3000; w.show('today'); yield 2500; shot('4-' + l)
        log('END'); app.really_quit()
    g = steps()
    def nxt():
        try: ms = next(g)
        except StopIteration: return False
        except Exception: log('FAILED', traceback.format_exc()); app.really_quit(); return False
        GLib.timeout_add(ms, nxt); return False
    GLib.timeout_add(4000, nxt)
    return app
