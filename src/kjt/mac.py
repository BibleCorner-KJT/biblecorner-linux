# Copyright (C) 2026-2027 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""KJT Bible Corner on a Mac: the same app as on Linux. Only what a Mac does in another way is here:
 - the pages shown inside the app (games, Living Atlas, alphabet, measures, Daily Helps): the Mac's own WebKit
 - updates: a new version is fetched, checked (SHA-256 and our signature) and opens the next time the app starts
 - where am I (only when asked), staying awake during a download, the shortcuts with ⌘
Nothing here is loaded on Linux."""
import base64, ctypes, hashlib, json, os, plistlib, shutil, subprocess, sys, tempfile, threading, time, urllib.request

import objc
from gi.repository import Gdk, Gio, GLib, GObject, Gtk

APP_ID = 'today.knowingjesus.KJT'
CHANNEL = 'https://raw.githubusercontent.com/BibleCorner-KJT/biblecorner-linux/mac-release/latest.json'
RELEASES = 'https://github.com/BibleCorner-KJT/biblecorner-linux/releases/download/'


# ------------------------------------------------------------------------------------------------ the web pages
def _frameworks():
    import AppKit, Foundation, WebKit as WK
    return AppKit, Foundation, WK


def _native_window(widget):
    """the Mac window behind a GTK window"""
    n = widget.get_native(); s = n.get_surface() if n else None
    if s is None:
        return None, 0, 0
    f = ctypes.CDLL('@rpath/libgtk-4.1.dylib').gdk_macos_surface_get_native_window
    f.restype = ctypes.c_void_p; f.argtypes = [ctypes.c_void_p]
    p = f(hash(s))
    tx, ty = n.get_surface_transform()
    return (objc.objc_object(c_void_p=p) if p else None), tx, ty


_classes = None


def _make_classes():
    """the few Objective-C classes the pages need (made once, when the first page opens)"""
    global _classes
    if _classes:
        return _classes
    AppKit, Foundation, WK = _frameworks()

    def safe(f):
        """a mistake in a callback is written down; it never stops the app"""
        import functools

        @functools.wraps(f)
        def g(*a):
            try:
                return f(*a)
            except Exception as e:
                from .core import log_problem
                log_problem('web page %s: %s' % (f.__name__, str(e)[:200]))
        return objc.selector(g, signature=b'v@:' + b'@' * (f.__code__.co_argcount - 1))

    class KJTWebWindow(AppKit.NSWindow):
        def canBecomeKeyWindow(self):
            return True

        def canBecomeMainWindow(self):
            return False

        def performKeyEquivalent_(self, ev):
            if ev.modifierFlags() & AppKit.NSEventModifierFlagCommand:
                sel = {'c': 'copy:', 'v': 'paste:', 'x': 'cut:', 'a': 'selectAll:', 'z': 'undo:'}.get((ev.charactersIgnoringModifiers() or '').lower())
                if sel and AppKit.NSApp().sendAction_to_from_(sel, None, self):
                    return True
            return objc.super(KJTWebWindow, self).performKeyEquivalent_(ev)

    class KJTWebPage(WK.WKWebView):
        def acceptsFirstMouse_(self, ev):   # the first click already plays, it does not only wake the page
            return True

    class KJTWebDelegate(AppKit.NSObject):
        def webView_decidePolicyForNavigationAction_decisionHandler_(self, wv, action, handler):
            ok = True
            try:
                ok = self.owner.decide(action)
            finally:
                handler(WK.WKNavigationActionPolicyAllow if ok else WK.WKNavigationActionPolicyCancel)

        def webView_createWebViewWithConfiguration_forNavigationAction_windowFeatures_(self, wv, conf, action, feat):
            self.owner.decide(action, new_window=True)
            return None

        @safe
        def webView_didFinishNavigation_(self, wv, nav):
            self.owner.sync_state(); GLib.timeout_add(150, self.owner.shown)

        @safe
        def webView_didCommitNavigation_(self, wv, nav):
            self.owner.sync_state()

        def webView_runJavaScriptAlertPanelWithMessage_initiatedByFrame_completionHandler_(self, wv, msg, frame, done):
            _ask(msg, None, False); done()

        def webView_runJavaScriptConfirmPanelWithMessage_initiatedByFrame_completionHandler_(self, wv, msg, frame, done):
            done(_ask(msg, None, True) is not None)

        def webView_runJavaScriptTextInputPanelWithPrompt_defaultText_initiatedByFrame_completionHandler_(self, wv, msg, text, frame, done):
            done(_ask(msg, text or '', True))

        @safe
        def userContentController_didReceiveScriptMessage_(self, ucc, m):
            self.owner.ucm.emit('script-message-received::' + m.name(), _Value(m.body()))

        def observeValueForKeyPath_ofObject_change_context_(self, key, obj, change, ctx):
            try:
                self.owner.sync_state()
            except Exception:
                pass

    class KJTScheme(AppKit.NSObject):
        @safe
        def webView_startURLSchemeTask_(self, wv, task):
            r = _SchemeRequest(task); _open_tasks[id(r)] = r; _task_of[objc.pyobjc_id(task)] = r
            try:
                _schemes[task.request().URL().scheme()](r)
            except Exception as e:
                r.finish_error(e)

        @safe
        def webView_stopURLSchemeTask_(self, wv, task):
            r = _task_of.pop(objc.pyobjc_id(task), None)
            if r:
                r.stopped = True; _open_tasks.pop(id(r), None)

    _classes = (KJTWebWindow, KJTWebDelegate, KJTScheme, KJTWebPage)
    return _classes


def _ask(msg, text, two):
    AppKit, _f, _w = _frameworks()
    a = AppKit.NSAlert.alloc().init(); a.setMessageText_(msg or ''); a.addButtonWithTitle_('OK')
    if two:
        from .i18n import _ as tr
        a.addButtonWithTitle_(tr('Cancel'))
    f = None
    if text is not None:
        f = AppKit.NSTextField.alloc().initWithFrame_(((0, 0), (260, 24))); f.setStringValue_(text); a.setAccessoryView_(f)
    ok = a.runModal() == AppKit.NSAlertFirstButtonReturn
    return ((f.stringValue() if f is not None else '') if ok else None)


_schemes, _open_tasks, _task_of = {}, {}, {}


class _Value:
    def __init__(self, v):
        self.v = v

    def to_string(self):
        return self.v if isinstance(self.v, str) else json.dumps(self.v) if isinstance(self.v, (int, float, bool)) else str(self.v)


class _Headers:
    def __init__(self, req):
        self.req = req

    def get_one(self, name):
        return self.req.valueForHTTPHeaderField_(name)


class _SchemeRequest:
    """a file or page the games ask for: this app answers it itself (sitecache), from its own copy or the website"""
    def __init__(self, task):
        self.task = task; self.req = task.request(); self.stopped = False

    def get_uri(self):
        return str(self.req.URL().absoluteString())

    def get_http_method(self):
        return self.req.HTTPMethod()

    def get_http_headers(self):
        return _Headers(self.req)

    def get_http_body(self):
        b = self.req.HTTPBody()
        if b is not None:
            data = bytes(b)
        else:
            st = self.req.HTTPBodyStream(); data = b''
            if st is not None:
                st.open()
                while True:
                    n, part = st.read_maxLength_(None, 65536)
                    if n <= 0:
                        break
                    data += bytes(part[:n])
                st.close()
        return Gio.MemoryInputStream.new_from_bytes(GLib.Bytes.new(data)) if data else None

    def _forget(self):
        _open_tasks.pop(id(self), None); _task_of.pop(objc.pyobjc_id(self.task), None)

    def finish_with_response(self, resp):
        if self.stopped:
            return
        _a, F, _w = _frameworks()
        r = F.NSHTTPURLResponse.alloc().initWithURL_statusCode_HTTPVersion_headerFields_(
            self.req.URL(), resp.status, 'HTTP/1.1', {'Content-Type': resp.ctype, 'Content-Length': str(len(resp.data)), 'Access-Control-Allow-Origin': '*', 'Cache-Control': 'no-cache'})
        try:
            self.task.didReceiveResponse_(r)
            if resp.data and not self.stopped:
                self.task.didReceiveData_(F.NSData.dataWithBytes_length_(resp.data, len(resp.data)))
            if not self.stopped:
                self.task.didFinish()
        finally:
            self._forget()

    def finish_error(self, e):
        if self.stopped:
            return
        _a, F, _w = _frameworks()
        self.task.didFailWithError_(F.NSError.errorWithDomain_code_userInfo_('KJT', 1, {'why': str(e)})); self._forget()


class _UCM(GObject.Object):
    __gsignals__ = {'script-message-received': (GObject.SignalFlags.RUN_LAST | GObject.SignalFlags.DETAILED, None, (object,))}

    def __init__(self):
        super().__init__()
        self.scripts, self.names = [], []

    def register_script_message_handler(self, name, _world=None):
        self.names.append(name)

    def add_script(self, s):
        self.scripts.append(s)


class _Settings:
    def __getattr__(self, n):
        if n.startswith('set_'):
            return lambda *_a: None
        raise AttributeError(n)


class _Decision:
    def __init__(self, action):
        self.action = action; self.ok = True

    def get_navigation_action(self):
        return self

    def get_request(self):
        return self

    def get_uri(self):
        u = self.action.request().URL()
        return str(u.absoluteString()) if u is not None else ''

    def is_user_gesture(self):
        return self.action.navigationType() == 0   # a link was clicked

    def ignore(self):
        self.ok = False

    def use(self):
        self.ok = True


class WebView(Gtk.DrawingArea):
    """a place in the GTK window; the Mac's own web page lies exactly on it, in a window without a frame that belongs to ours"""
    __gsignals__ = {'decide-policy': (GObject.SignalFlags.RUN_LAST, bool, (object, object), GObject.signal_accumulator_true_handled)}
    uri = GObject.Property(type=str, default='')
    title = GObject.Property(type=str, default='')

    def __init__(self, network_session=None, **kw):
        super().__init__(**kw)
        self.ucm = _UCM(); self.win = self.wk = self.parent_win = None; self.todo = None; self.timer = 0; self.rect = None
        self.ready = False; self.set_draw_func(self.wait_sign)
        self.connect('map', lambda *_a: self.start()); self.connect('unmap', lambda *_a: self.hide_page()); self.connect('unrealize', lambda *_a: self.hide_page())

    # what the app asks of a WebKitGTK view
    def wait_sign(self, _a, cr, w, h):
        """while the page is on its way: three quiet dots, not an empty white page"""
        c = self.get_color()
        for i in (-1, 0, 1):
            cr.set_source_rgba(c.red, c.green, c.blue, .35); cr.arc(w / 2 + i * 22, h / 2, 5, 0, 6.3); cr.fill()

    def shown(self):
        if not self.ready and self.win is not None:
            self.ready = True; self.win.setAlphaValue_(1.0)
        return False

    def get_user_content_manager(self):
        return self.ucm

    def get_settings(self):
        return _Settings()

    def get_title(self):
        return self.title

    def get_uri(self):
        return self.uri

    def can_go_back(self):
        return bool(self.wk and self.wk.canGoBack())

    def go_back(self):
        if self.wk:
            self.wk.goBack()

    def load_uri(self, u):
        self.todo = u
        if self.wk:
            self.load()

    def run_js(self, js, done=None):
        self.wk.evaluateJavaScript_completionHandler_(js, lambda r, e: done(r, e) if done else None)

    # ----
    def make(self):
        AppKit, F, WK = _frameworks(); Win, Dele, Scheme, Page = _make_classes()
        conf = WK.WKWebViewConfiguration.alloc().init()
        self.scheme = Scheme.alloc().init()
        for s in _schemes:
            conf.setURLSchemeHandler_forURLScheme_(self.scheme, s)
        conf.setMediaTypesRequiringUserActionForPlayback_(0)
        self.dele = Dele.alloc().init(); self.dele.owner = self
        ucc = conf.userContentController()
        for n in self.ucm.names:
            ucc.addScriptMessageHandler_name_(self.dele, n)
        for s in self.ucm.scripts:
            ucc.addUserScript_(WK.WKUserScript.alloc().initWithSource_injectionTime_forMainFrameOnly_(s.js, 0, False))
        r = ((0, 0), (200, 200))
        self.wk = Page.alloc().initWithFrame_configuration_(r, conf)
        self.wk.setNavigationDelegate_(self.dele); self.wk.setUIDelegate_(self.dele)
        self.wk.setAutoresizingMask_(AppKit.NSViewWidthSizable | AppKit.NSViewHeightSizable)
        for k in ('title', 'URL', 'canGoBack'):
            self.wk.addObserver_forKeyPath_options_context_(self.dele, k, 0, 0)
        self.win = Win.alloc().initWithContentRect_styleMask_backing_defer_(r, AppKit.NSWindowStyleMaskBorderless, AppKit.NSBackingStoreBuffered, False)
        self.win.setAlphaValue_(0.0); GLib.timeout_add(20000, self.shown); self.win.setReleasedWhenClosed_(False); self.win.setHasShadow_(False); self.win.setContentView_(self.wk)
        self.win.setCollectionBehavior_(AppKit.NSWindowCollectionBehaviorFullScreenAuxiliary)
        self.win.setAnimationBehavior_(AppKit.NSWindowAnimationBehaviorNone)

    def load(self):
        u, self.todo = self.todo, None
        if not u:
            return
        _a, F, _w = _frameworks()
        url = F.NSURL.URLWithString_(u)
        if u.startswith('file:'):
            d = F.NSURL.fileURLWithPath_(os.path.dirname(GLib.filename_from_uri(u.split('#')[0])[0]))
            cur = self.wk.URL()
            if cur is not None and str(cur.absoluteString()).split('#')[0] == u.split('#')[0] and str(cur.absoluteString()) != u:
                self.wk.loadFileURL_allowingReadAccessToURL_(F.NSURL.URLWithString_(u.split('#')[0] + '?r=%d' % (time.time() * 1000) + ('#' + u.split('#', 1)[1] if '#' in u else '')), d); return
            self.wk.loadFileURL_allowingReadAccessToURL_(url, d)
        else:
            self.wk.loadRequest_(F.NSURLRequest.requestWithURL_(url))

    def decide(self, action, new_window=False):
        d = _Decision(action)
        kind = PolicyDecisionType.NEW_WINDOW_ACTION if new_window or action.targetFrame() is None else PolicyDecisionType.NAVIGATION_ACTION
        self.emit('decide-policy', d, kind)
        return d.ok

    def sync_state(self):
        if not self.wk:
            return
        u = self.wk.URL(); u = str(u.absoluteString()) if u is not None else ''; t = str(self.wk.title() or '')
        if u != self.uri:
            self.uri = u
        else:
            self.notify('uri')
        if t != self.title:
            self.title = t

    def start(self):
        if self.wk is None:
            try:
                self.make()
            except Exception as e:
                from .core import log_problem
                log_problem('web page: ' + str(e)[:200]); return
        if self.todo:
            self.load()
        self.place()
        if not self.timer:
            self.timer = GLib.timeout_add(50, self.place)

    def covered(self):
        """a question or a page of the app lies over this place: the web page steps aside"""
        r = self.get_root()
        try:
            return r.get_visible_dialog() is not None
        except Exception:
            return False

    def place(self):
        if not self.get_mapped() or self.win is None:
            self.timer = 0
            return False
        ok, b = self.compute_bounds(self.get_root()); nw, tx, ty = _native_window(self)
        if not ok or nw is None or self.covered() or b.get_width() < 2 or not nw.isVisible():
            self.hide_page(keep=True); return True
        f = nw.contentRectForFrameRect_(nw.frame())
        x, y, w, h = b.get_x() + tx, b.get_y() + ty, b.get_width(), b.get_height()
        rect = ((round(f.origin.x + x), round(f.origin.y + f.size.height - y - h)), (round(w), round(h)))
        if rect != self.rect:
            self.win.setFrame_display_(rect, True); self.rect = rect
        if self.parent_win is not nw and self.win.parentWindow() != nw:
            nw.addChildWindow_ordered_(self.win, 1); self.parent_win = nw
            if nw.isKeyWindow():
                self.win.makeKeyWindow()
        return True

    def hide_page(self, keep=False):
        if self.win is not None and self.win.parentWindow() is not None:
            p = self.win.parentWindow(); p.removeChildWindow_(self.win); self.win.orderOut_(None)
            if p.isVisible():
                p.makeKeyWindow()
        self.parent_win = None; self.rect = None
        if not keep and self.timer:
            GLib.source_remove(self.timer); self.timer = 0


class PolicyDecisionType:
    NAVIGATION_ACTION, NEW_WINDOW_ACTION, RESPONSE = 'navigation', 'new-window', 'response'


class UserContentInjectedFrames:
    ALL_FRAMES, TOP_FRAME = 0, 1


class UserScriptInjectionTime:
    START, END = 0, 1


class CookiePersistentStorage:
    SQLITE = 1


class UserScript:
    def __init__(self, js):
        self.js = js

    @staticmethod
    def new(js, *_a):
        return UserScript(js)


class NetworkSession:
    @staticmethod
    def new(*_a):
        return NetworkSession()   # the Mac keeps the pages' own storage in this app's folder


class URISchemeResponse:
    def __init__(self, stream, n):
        self.data = stream.read_bytes(max(1, n), None).get_data() or b''; self.status = 200; self.ctype = 'text/html'

    @staticmethod
    def new(stream, n):
        return URISchemeResponse(stream, n)

    def set_status(self, n, _why=None):
        self.status = n

    def set_content_type(self, t):
        self.ctype = t


class WebContext:
    _one = None

    @classmethod
    def get_default(cls):
        cls._one = cls._one or cls()
        return cls._one

    def register_uri_scheme(self, scheme, answer):
        _schemes[scheme] = answer

    def get_security_manager(self):
        return None


class WebKit:
    """the names of WebKitGTK that the app uses"""
    WebView, PolicyDecisionType, UserContentInjectedFrames, UserScriptInjectionTime = WebView, PolicyDecisionType, UserContentInjectedFrames, UserScriptInjectionTime
    CookiePersistentStorage, UserScript, NetworkSession, URISchemeResponse, WebContext = CookiePersistentStorage, UserScript, NetworkSession, URISchemeResponse, WebContext


# ------------------------------------------------------------------------------------------------ small things
_awake = None


def stay_awake(on):
    """no sleep in the middle of a download"""
    global _awake
    _a, F, _w = _frameworks(); pi = F.NSProcessInfo.processInfo()
    if on and _awake is None:
        _awake = pi.beginActivityWithOptions_reason_(F.NSActivityUserInitiated | F.NSActivityIdleSystemSleepDisabled, 'Downloading')
    elif not on and _awake is not None:
        pi.endActivity_(_awake); _awake = None


_loc = None


def locate(done, timeout=25):
    """Churches near me: the Mac asks you first"""
    global _loc
    state = {'over': False}

    def finish(v):
        if not state['over']:
            state['over'] = True
            try:
                _loc[0].stopUpdatingLocation()
            except Exception:
                pass
            done(v)
        return False
    try:
        import CoreLocation as CL
        if _loc is None:
            import AppKit

            class KJTLocation(AppKit.NSObject):
                def locationManager_didUpdateLocations_(self, m, places):
                    c = places[-1].coordinate(); self.cb((float(c.latitude), float(c.longitude)))

                def locationManager_didFailWithError_(self, m, e):
                    if e.code() == 1:   # not allowed
                        self.cb(None)
            m = CL.CLLocationManager.alloc().init(); d = KJTLocation.alloc().init(); m.setDelegate_(d); _loc = (m, d)
        _loc[1].cb = finish
        _loc[0].requestWhenInUseAuthorization(); _loc[0].startUpdatingLocation()
    except Exception:
        finish(None); return
    GLib.timeout_add_seconds(timeout, finish, None)


_room = None


def window_buttons():
    """the window's three buttons stand on the left on a Mac; in Arabic, Persian and Urdu the page's own buttons make room there"""
    global _room
    from .i18n import rtl
    d = Gdk.Display.get_default()
    if _room is None:
        _room = Gtk.CssProvider(); _room.load_from_string('.content-pane headerbar box.end { margin-left: 78px; }')
    (Gtk.StyleContext.add_provider_for_display(d, _room, 900) if rtl() else Gtk.StyleContext.remove_provider_for_display(d, _room))


def look(settings):
    """the Mac's own letter, in the size the app has on Linux"""
    settings.set_property('gtk-xft-dpi', 96 * 1024); settings.set_property('gtk-font-name', 'System Font 10.5')
    window_buttons()


def keys(text):
    """the shortcuts as they are on a Mac"""
    return text.replace('<Control>', '<Meta>').replace('<Ctrl>', '<Meta>').replace('Ctrl+', '⌘').replace('Ctrl', '⌘')


# ------------------------------------------------------------------------------------------------ updates
def bundle():
    """…/KJT Bible Corner.app, '' when the app runs from its files"""
    p = os.environ.get('KJT_BUNDLE', '')
    return p if p.endswith('.app') and os.path.isdir(p) else ''


def _stage():
    return os.path.join(GLib.get_user_cache_dir(), 'kjt-update')


def version_of(app):
    try:
        with open(os.path.join(app, 'Contents', 'Info.plist'), 'rb') as f:
            d = plistlib.load(f)
        return d['CFBundleShortVersionString'] if d.get('CFBundleIdentifier') == APP_ID else ''
    except Exception:
        return ''


# Ed25519, only the checking of a signature (RFC 8032); nothing secret is in the app
_p = 2 ** 255 - 19
_q = 2 ** 252 + 27742317777372353535851937790883648493
_d = -121665 * pow(121666, _p - 2, _p) % _p


def _add(P, Q):
    A, B = (P[1] - P[0]) * (Q[1] - Q[0]) % _p, (P[1] + P[0]) * (Q[1] + Q[0]) % _p
    C, D = 2 * P[3] * Q[3] * _d % _p, 2 * P[2] * Q[2] % _p
    E, F, G, H = B - A, D - C, D + C, B + A
    return E * F % _p, G * H % _p, F * G % _p, E * H % _p


def _mul(s, P):
    Q = (0, 1, 1, 0)
    while s:
        if s & 1:
            Q = _add(Q, P)
        P = _add(P, P); s >>= 1
    return Q


def _point(b):
    y = int.from_bytes(b, 'little'); sign = y >> 255; y &= (1 << 255) - 1
    if y >= _p:
        return None
    x2 = (y * y - 1) * pow(_d * y * y + 1, _p - 2, _p) % _p
    if x2 == 0:
        return None if sign else (0, y, 1, 0)
    x = pow(x2, (_p + 3) // 8, _p)
    if (x * x - x2) % _p:
        x = x * pow(2, (_p - 1) // 4, _p) % _p
    if (x * x - x2) % _p:
        return None
    if x & 1 != sign:
        x = _p - x
    return x, y, 1, x * y % _p


def signed(key, msg, sig):
    if len(key) != 32 or len(sig) != 64:
        return False
    A, R = _point(key), _point(sig[:32]); s = int.from_bytes(sig[32:], 'little')
    if A is None or R is None or s >= _q:
        return False
    h = int.from_bytes(hashlib.sha512(sig[:32] + key + msg).digest(), 'little') % _q
    gy = 4 * pow(5, _p - 2, _p) % _p
    a, b = _mul(s, _point(gy.to_bytes(32, 'little'))), _add(R, _mul(h, A))
    return (a[0] * b[2] - b[0] * a[2]) % _p == 0 and (a[1] * b[2] - b[1] * a[2]) % _p == 0


def public_key():
    try:
        with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mac-update.pub')) as f:
            return base64.b64decode(f.read().strip())
    except Exception:
        return b''


def message(version, size, sha):
    return ('KJT-MAC-1\n%s\n%d\n%s\n' % (version, size, sha)).encode()


def latest():
    with urllib.request.urlopen(urllib.request.Request(CHANNEL, headers={'Cache-Control': 'no-cache'}), timeout=20) as f:
        m = json.loads(f.read(16384))['mac']
    v, u, n, sha = str(m['version']), str(m['url']), int(m['size']), str(m['sha256']).lower()
    if not u.startswith(RELEASES) or not signed(public_key(), message(v, n, sha), base64.b64decode(m['sig'])):
        raise RuntimeError('the signature is not ours')
    return v, u, n, sha


def staged():
    """a new version, checked and ready to take this one's place"""
    a = os.path.join(_stage(), 'KJT Bible Corner.app')
    return a if os.path.exists(os.path.join(_stage(), 'ready')) and version_of(a) else ''


def installed_version():
    return version_of(staged()) or version_of(bundle())


def fetch_update():
    """'installed' (it opens the next time), 'none', or an error"""
    from .update import newer
    b = bundle()
    if not b:
        return 'none'
    v, url, size, sha = latest()
    if not newer(v, version_of(b)):
        return 'none'
    if staged() and version_of(staged()) == v:
        return 'installed'
    if b.startswith('/Volumes/') or '/AppTranslocation/' in b or not os.access(os.path.dirname(b), os.W_OK) or not os.access(b, os.W_OK):
        raise RuntimeError('drag the app to Applications first')
    d = _stage(); shutil.rmtree(d, ignore_errors=True); os.makedirs(d)
    dmg = os.path.join(d, 'new.dmg'); h = hashlib.sha256(); got = 0
    with urllib.request.urlopen(url, timeout=60) as r, open(dmg, 'wb') as f:
        while True:
            part = r.read(1 << 18)
            if not part:
                break
            got += len(part)
            if got > size:
                raise RuntimeError('wrong size')
            h.update(part); f.write(part)
    if got != size or h.hexdigest() != sha:
        raise RuntimeError('the file is not complete')
    mnt = tempfile.mkdtemp(prefix='kjt-')
    subprocess.run(['/usr/bin/hdiutil', 'attach', '-nobrowse', '-readonly', '-noautoopen', '-mountpoint', mnt, dmg], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    try:
        src = os.path.join(mnt, 'KJT Bible Corner.app')
        if version_of(src) != v:
            raise RuntimeError('wrong version')
        subprocess.run(['/usr/bin/ditto', src, os.path.join(d, 'KJT Bible Corner.app')], check=True)
    finally:
        subprocess.run(['/usr/bin/hdiutil', 'detach', '-force', mnt], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    os.remove(dmg)
    subprocess.run(['/usr/bin/codesign', '--verify', '--strict', os.path.join(d, 'KJT Bible Corner.app')], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    with open(os.path.join(d, 'ready'), 'w') as f:
        f.write(v)
    return 'installed'


reopen = False


def put_in_place():
    """when the app closes (or before its window opens): the new version takes the old one's place, whole or not at all"""
    new, b = staged(), bundle()
    if not new or not b:
        return False
    from .update import newer
    if not newer(version_of(new), version_of(b)):
        shutil.rmtree(_stage(), ignore_errors=True); return False
    near, old = b + '.new', b + '.old'
    try:
        for p in (near, old):
            shutil.rmtree(p, ignore_errors=True)
        subprocess.run(['/usr/bin/ditto', new, near], check=True)
        os.rename(b, old)
        try:
            os.rename(near, b)
        except OSError:
            os.rename(old, b); raise
        shutil.rmtree(old, ignore_errors=True); shutil.rmtree(_stage(), ignore_errors=True)
        return True
    except Exception as e:
        shutil.rmtree(near, ignore_errors=True)
        from .core import log_problem
        log_problem('update: ' + str(e)[:200])
        return False


def open_again():
    subprocess.Popen(['/bin/sh', '-c', 'sleep 1; exec /usr/bin/open "$0"', bundle()], start_new_session=True)


def restart_latest():
    global reopen
    reopen = True
