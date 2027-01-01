# Copyright (C) 2027 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""KJT Bible Corner on a Mac: where everything is (inside the app), and where your own things are kept
(Library/Application Support/KJT Bible Corner), before the app itself starts."""
import os, sys

R = os.environ['KJT_RUNTIME']; HERE = os.path.dirname(os.path.abspath(__file__)); E = os.environ
H = os.path.expanduser('~/Library'); NAME = 'KJT Bible Corner'
E['XDG_DATA_HOME'] = os.path.join(H, 'Application Support', NAME)
E['XDG_CONFIG_HOME'] = os.path.join(H, 'Application Support', NAME, 'config')
E['XDG_CACHE_HOME'] = C = os.path.join(H, 'Caches', NAME)
for d in (E['XDG_DATA_HOME'], E['XDG_CONFIG_HOME'], C):
    os.makedirs(d, mode=0o700, exist_ok=True)
E['XDG_DATA_DIRS'] = R + '/share'; E['GTK_EXE_PREFIX'] = E['GTK_DATA_PREFIX'] = R
E['GI_TYPELIB_PATH'] = R + '/lib/girepository-1.0'; E['GSETTINGS_SCHEMA_DIR'] = R + '/share/glib-2.0/schemas'
E['GIO_MODULE_DIR'] = R + '/lib/gio/modules'; E['SSL_CERT_FILE'] = R + '/ssl/cacert.pem'
E['GST_PLUGIN_SYSTEM_PATH_1_0'] = R + '/lib/gstreamer-1.0'; E['GST_PLUGIN_SCANNER_1_0'] = R + '/libexec/gstreamer-1.0/gst-plugin-scanner'
E['GST_REGISTRY_1_0'] = os.path.join(C, 'gst-%s.bin' % os.path.basename(R))
E['PATH'] = '/usr/bin:/bin:/usr/sbin:/sbin'
for k in list(E):
    if k.startswith('DYLD_') or k in ('GTK_PATH', 'GTK_THEME'):
        del E[k]


def put(path, text):
    try:
        if open(path, encoding='utf-8').read() == text:
            return
    except OSError:
        pass
    with open(path, 'w', encoding='utf-8') as f:
        f.write(text)


# the pictures' readers, with the place where the app stands now
t = os.path.join(HERE, 'loaders-%s.cache' % os.path.basename(R).split('-', 1)[1])
if os.path.exists(t):
    E['GDK_PIXBUF_MODULE_FILE'] = os.path.join(C, 'loaders.cache'); put(E['GDK_PIXBUF_MODULE_FILE'], open(t).read().replace('@RUNTIME@', R))
# the letters: the Mac's own fonts, chosen in the same way as on Linux (so the Orthodox cross is always our own, right one)
E['PANGOCAIRO_BACKEND'] = 'fc'
E['FONTCONFIG_FILE'] = os.path.join(C, 'fonts.conf')


def prefer(fam, names):
    return '<alias binding="same"><family>%s</family><prefer>%s</prefer></alias>' % (fam, ''.join('<family>%s</family>' % n for n in names))


REST = ['Geeza Pro', 'Kohinoor Devanagari', 'Kohinoor Bangla', 'Malayalam Sangam MN']
SANS = ['System Font', 'Helvetica Neue', 'Arial'] + REST + ['PingFang SC', 'Hiragino Sans GB', 'STHeiti', 'Apple Color Emoji']
SERIF = ['Times New Roman', 'Times'] + REST + ['Songti SC', 'STSong', 'Apple Color Emoji']
put(E['FONTCONFIG_FILE'], '<?xml version="1.0"?><!DOCTYPE fontconfig SYSTEM "fonts.dtd"><fontconfig><dir>/System/Library/Fonts</dir><dir>/Library/Fonts</dir><dir>%s/Fonts</dir><cachedir>%s/fonts</cachedir>' % (H, C)
    + ''.join(prefer(f, SANS) for f in ('Adwaita Sans', 'Cantarell', 'system-ui', 'Sans', 'sans', 'sans-serif', '.AppleSystemUIFont', 'Helvetica')) + prefer('Serif', SERIF) + prefer('serif', SERIF)
    + prefer('Monospace', ['Menlo']) + prefer('monospace', ['Menlo']) + prefer('emoji', ['Apple Color Emoji'])
    + '<selectfont><rejectfont><pattern><patelt name="family"><string>LastResort</string></patelt></pattern></rejectfont><rejectfont><pattern><patelt name="family"><string>.LastResort</string></patelt></pattern></rejectfont><rejectfont><glob>*/LastResort*</glob></rejectfont><rejectfont><glob>* W?.ttc</glob></rejectfont><rejectfont><glob>*ProN.ttc</glob></rejectfont><rejectfont><glob>*SDGothic*</glob></rejectfont></selectfont>'
    + '<match target="font"><edit name="hinting" mode="assign"><bool>false</bool></edit><edit name="antialias" mode="assign"><bool>true</bool></edit></match></fontconfig>')
# the computer's own language
try:
    import Foundation
    langs = Foundation.NSLocale.preferredLanguages() or ['en']
    l = str(langs[0]).replace('-', '_'); p = l.split('_')
    l = ('zh_TW' if 'Hant' in p or p[-1] in ('TW', 'HK', 'MO') else 'zh_CN') if p[0] == 'zh' else 'tl_PH' if p[0] == 'fil' else l
    E['LANG'] = l + '.UTF-8'; E['LANGUAGE'] = l + ':' + l.split('_')[0]
    for k in ('LC_ALL', 'LC_MESSAGES'):
        E.pop(k, None)
except Exception:
    pass
# a Mac whose graphics cannot be used (a virtual one): the app is drawn without them
try:
    import ctypes
    gl = ctypes.CDLL('/System/Library/Frameworks/OpenGL.framework/OpenGL'); pix, n = ctypes.c_void_p(), ctypes.c_int()
    if gl.CGLChoosePixelFormat((ctypes.c_int * 4)(73, 99, 0x3200, 0), ctypes.byref(pix), ctypes.byref(n)) or not pix.value:   # accelerated, OpenGL 3.2
        E.setdefault('GSK_RENDERER', 'cairo')
except Exception:
    pass
sys.path.insert(0, HERE); sys.argv = [NAME]
from kjt.main import main
sys.exit(main())
