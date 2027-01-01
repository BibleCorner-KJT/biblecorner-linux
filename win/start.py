# Copyright (C) 2027 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""KJT Bible Corner on Windows: where everything is (inside the app's folder), and where your own things are kept
(AppData\\Local\\KJT Bible Corner), before the app itself starts."""
import os, sys

R = os.environ['KJT_RUNTIME']; HERE = os.path.dirname(os.path.abspath(__file__)); E = os.environ; NAME = 'KJT Bible Corner'
_dll = os.add_dll_directory(os.path.join(R, 'bin'))
H = os.path.join(E.get('KJT_HOME') or E.get('LOCALAPPDATA') or os.path.expanduser(r'~\AppData\Local'), NAME)
E['XDG_DATA_HOME'] = os.path.join(H, 'data'); E['XDG_CONFIG_HOME'] = os.path.join(H, 'config'); E['XDG_CACHE_HOME'] = C = os.path.join(H, 'cache')
for d in (E['XDG_DATA_HOME'], E['XDG_CONFIG_HOME'], C):
    os.makedirs(d, exist_ok=True)
S = os.path.join(R, 'share'); L = os.path.join(R, 'lib')
E['XDG_DATA_DIRS'] = S; E['GTK_EXE_PREFIX'] = E['GTK_DATA_PREFIX'] = R
E['GI_TYPELIB_PATH'] = os.path.join(L, 'girepository-1.0'); E['GSETTINGS_SCHEMA_DIR'] = os.path.join(S, 'glib-2.0', 'schemas'); E['GSETTINGS_BACKEND'] = 'keyfile'
E['GIO_MODULE_DIR'] = os.path.join(L, 'gio', 'modules'); E['SSL_CERT_FILE'] = os.path.join(R, 'ssl', 'cacert.pem')
E['GST_PLUGIN_SYSTEM_PATH_1_0'] = os.path.join(L, 'gstreamer-1.0'); E['GST_REGISTRY_1_0'] = os.path.join(C, 'gst.bin')
E['GST_PLUGIN_SCANNER_1_0'] = os.path.join(R, 'libexec', 'gstreamer-1.0', 'gst-plugin-scanner.exe'); E['GST_REGISTRY_FORK'] = 'no'
t = os.path.join(L, 'gdk-pixbuf-2.0', '2.10.0', 'loaders.cache')
if os.path.exists(t):
    E['GDK_PIXBUF_MODULE_FILE'] = t


def put(path, text):
    try:
        if open(path, encoding='utf-8').read() == text:
            return
    except OSError:
        pass
    with open(path, 'w', encoding='utf-8') as f:
        f.write(text)


# the letters: Windows' own fonts, chosen in the same way as on Linux (so the Orthodox cross is always our own, right one)
E['PANGOCAIRO_BACKEND'] = 'fontconfig'; E['FONTCONFIG_FILE'] = os.path.join(C, 'fonts.conf')
W = os.path.join(E.get('SystemRoot', r'C:\Windows'), 'Fonts'); own = os.path.join(E.get('LOCALAPPDATA', ''), 'Microsoft', 'Windows', 'Fonts')


def prefer(fam, names):
    return '<alias binding="same"><family>%s</family><prefer>%s</prefer></alias>' % (fam, ''.join('<family>%s</family>' % n for n in names))


REST = ['Nirmala UI', 'Microsoft YaHei UI', 'Microsoft YaHei', 'Microsoft JhengHei UI', 'Noto Color Emoji', 'Segoe UI Symbol']
SANS = ['Segoe UI', 'Tahoma', 'Arial'] + REST
SERIF = ['Times New Roman', 'Georgia', 'SimSun'] + REST
put(E['FONTCONFIG_FILE'], '<?xml version="1.0"?><!DOCTYPE fontconfig SYSTEM "fonts.dtd"><fontconfig><dir>%s</dir><dir>%s</dir><dir>%s</dir><cachedir>%s</cachedir>' % (W, own, os.path.join(HERE, 'fonts'), os.path.join(C, 'fonts'))
    + ''.join(prefer(f, SANS) for f in ('Adwaita Sans', 'Cantarell', 'system-ui', 'Sans', 'sans', 'sans-serif', 'Helvetica')) + prefer('Serif', SERIF) + prefer('serif', SERIF)
    + prefer('Monospace', ['Consolas', 'Courier New']) + prefer('monospace', ['Consolas', 'Courier New']) + prefer('emoji', ['Noto Color Emoji'])
    + '<selectfont><rejectfont><glob>*seguiemj*</glob></rejectfont></selectfont>'
    # letters made of fixed pictures (the little colour pictures) in the size that is asked for: fontconfig's own rule
    + '<match target="font"><test name="outline" compare="eq"><bool>false</bool></test><edit name="pixelsizefixupfactor" mode="assign"><divide><name target="pattern">pixelsize</name><name target="font">pixelsize</name></divide></edit>'
      '<edit name="matrix" mode="assign"><times><name>matrix</name><matrix><name>pixelsizefixupfactor</name><double>0</double><double>0</double><name>pixelsizefixupfactor</name></matrix></times></edit>'
      '<edit name="size" mode="assign"><divide><name>size</name><name>pixelsizefixupfactor</name></divide></edit></match>'
    + '<match target="font"><edit name="antialias" mode="assign"><bool>true</bool></edit><edit name="hintstyle" mode="assign"><const>hintslight</const></edit></match></fontconfig>')
# the computer's own language
try:
    import ctypes
    b = ctypes.create_unicode_buffer(85); n, z = ctypes.c_ulong(), ctypes.c_ulong(85)
    l = b.value.split('\0')[0] if ctypes.windll.kernel32.GetUserPreferredUILanguages(8, ctypes.byref(n), b, ctypes.byref(z)) else ''
    if not l:
        ctypes.windll.kernel32.GetUserDefaultLocaleName(b, 85); l = b.value or 'en-US'
    p = l.split('-')
    l = ('zh_TW' if 'Hant' in p or p[-1] in ('TW', 'HK', 'MO') else 'zh_CN') if p[0] == 'zh' else 'tl_PH' if p[0] in ('fil', 'tl') else l.replace('-', '_')
    E['LANG'] = l + '.UTF-8'; E['LANGUAGE'] = l + ':' + l.split('_')[0]
    for k in ('LC_ALL', 'LC_MESSAGES'):
        E.pop(k, None)
    ctypes.windll.shell32.SetCurrentProcessExplicitAppUserModelID('today.knowingjesus.KJT')   # one picture in the taskbar, our own
except Exception:
    pass
sys.path.insert(0, HERE); sys.argv = [NAME]
if sys.stderr is None or sys.stdout is None:
    sys.stdout = sys.stderr = open(os.path.join(C, 'last.log'), 'w', encoding='utf-8', buffering=1)
from kjt.main import main
sys.exit(main())
