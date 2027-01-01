# Copyright (C) 2027 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""prune.py PREFIX RUNTIME: copies from MSYS2's folder into the app's runtime only what the app uses:
Python, GTK and the sound, with the libraries they need (directly, or through another library)"""
import glob, os, re, shutil, subprocess, sys

ENV, R = sys.argv[1:]; PY = 'python%d.%d' % sys.version_info[:2]; B, S = os.path.join(ENV, 'bin'), os.path.join(ENV, 'lib')
SKIP = {'test', 'idlelib', 'ensurepip', 'tkinter', 'turtledemo', 'lib2to3', '__pycache__', 'pkgconfig', 'cmake', 'pip', 'setuptools', 'wheel', '_distutils_hack', 'tests', 'include'}


def skip(_d, names):
    return [n for n in names if n in SKIP or n.endswith(('.a', '.la', '.h', '.pyc', '.pth')) or n.startswith(('config-3', '_tkinter', '_test')) or re.match(r'(pip|setuptools|wheel)-', n)]


def tree(src, dst):
    if os.path.isdir(src):
        shutil.copytree(src, dst, ignore=skip, dirs_exist_ok=True)


os.makedirs(os.path.join(R, 'bin'))
site = os.path.join(R, 'lib', PY); shutil.copytree(os.path.join(S, PY), site, ignore=lambda d, n: skip(d, n) + [x for x in n if os.path.basename(d) == 'site-packages' and not x.lower().startswith(('gi', 'pygobject', 'cairo', 'pycairo'))])
tree(os.path.join(S, 'gdk-pixbuf-2.0'), os.path.join(R, 'lib', 'gdk-pixbuf-2.0')); tree(os.path.join(S, 'gio', 'modules'), os.path.join(R, 'lib', 'gio', 'modules'))
for f in glob.glob(os.path.join(R, 'lib', 'gdk-pixbuf-2.0', '*', 'loaders', '*.dll')):   # kinds of pictures that the app never meets
    if re.search(r'avif|heif|jxl|tiff|xpm|xbm|qtif|ani|icns|pnm|tga', os.path.basename(f)):
        os.remove(f)
for d in ('glib-2.0/schemas', 'gtk-4.0', 'icons/Adwaita', 'icons/hicolor'):
    tree(os.path.join(ENV, 'share', d), os.path.join(R, 'share', d))
loc = os.path.join(ENV, 'share', 'locale')
for l in sorted(os.listdir(loc)):
    for m in ('gtk40.mo', 'libadwaita.mo', 'glib20.mo'):
        f = os.path.join(loc, l, 'LC_MESSAGES', m)
        if os.path.exists(f):
            os.makedirs(os.path.join(R, 'share', 'locale', l, 'LC_MESSAGES'), exist_ok=True); shutil.copy(f, os.path.join(R, 'share', 'locale', l, 'LC_MESSAGES', m))
ca = [f for f in (os.path.join(ENV, 'etc', 'ssl', 'cert.pem'), os.path.join(ENV, 'etc', 'ssl', 'certs', 'ca-bundle.crt'), os.path.join(ENV, 'ssl', 'cert.pem')) if os.path.exists(f)][0]
os.makedirs(os.path.join(R, 'ssl')); shutil.copy(ca, os.path.join(R, 'ssl', 'cacert.pem')); print('certificates', ca)
GST = ('coreelements playback audioconvert audioresample volume scaletempo audioparsers mpg123 typefindfunctions directsound wasapi2 autodetect soup '
       'id3demux gio app audiorate audiofx ogg vorbis opus opusparse wavparse icydemux').split()
g = os.path.join(R, 'lib', 'gstreamer-1.0'); os.makedirs(g); have = []
for n in GST:
    f = os.path.join(S, 'gstreamer-1.0', 'libgst%s.dll' % n)
    if os.path.exists(f):
        shutil.copy(f, g); have.append(n)
print('sound parts:', have, '| not there:', [n for n in GST if n not in have])
for f in glob.glob(os.path.join(ENV, 'libexec', 'gstreamer-1.0', 'gst-plugin-scanner.exe')):
    os.makedirs(os.path.join(R, 'libexec', 'gstreamer-1.0'), exist_ok=True); shutil.copy(f, os.path.join(R, 'libexec', 'gstreamer-1.0'))
t = os.path.join(R, 'lib', 'girepository-1.0'); os.makedirs(t); names = set()
for f in os.listdir(os.path.join(S, 'girepository-1.0')):
    if re.match(r'(Gtk-4|Gdk-4|GdkPixbuf|GdkWin32-4|Gsk|Adw|Gio|GLib|GObject|GModule|Graphene|Pango|cairo|Gst-|GstBase|GstAudio|GstVideo|GstPbutils|GstTag|HarfBuzz|freetype2|fontconfig|Rsvg|win32)', f):
        p = os.path.join(S, 'girepository-1.0', f); shutil.copy(p, t); names |= {m.decode() for m in re.findall(rb'[\w.+-]+\.dll', open(p, 'rb').read())}


def deps(f):
    o = subprocess.run([os.path.join(B, 'objdump.exe'), '-p', f], capture_output=True, text=True, errors='replace').stdout
    return re.findall(r'DLL Name: (\S+)', o)


all_ = {f.lower(): f for f in os.listdir(B) if f.lower().endswith('.dll')}
todo = [os.path.join(B, n) for n in names | {'lib%s.dll' % PY, 'libfontconfig-1.dll', 'librsvg-2-2.dll', 'gdbus.exe', 'gspawn-win64-helper.exe', 'gspawn-win64-helper-console.exe'}]
for d, _ds, fs in os.walk(R):
    todo += [os.path.join(d, f) for f in fs if f.endswith(('.pyd', '.dll', '.exe'))]
seen = set()
while todo:
    f = todo.pop()
    if f.lower() in seen or not os.path.exists(f):
        continue
    seen.add(f.lower())
    if os.path.normcase(os.path.dirname(f)) == os.path.normcase(B):
        shutil.copy(f, os.path.join(R, 'bin'))
    todo += [os.path.join(B, all_[x.lower()]) for x in deps(f) if x.lower() in all_]
L = os.listdir(os.path.join(R, 'bin')); print('libraries:', len(L), 'biggest', sorted(((os.path.getsize(os.path.join(R, 'bin', f)) >> 20, f) for f in L), reverse=True)[:12])
# the licence of every part goes with it
lic = os.path.join(ENV, 'share', 'licenses'); out = os.path.join(R, 'licenses')
for d in os.listdir(lic) if os.path.isdir(lic) else []:
    if os.path.isdir(os.path.join(lic, d)) and not re.match(r'(gcc$|binutils|cmake|llvm|clang|qt)', d):
        shutil.copytree(os.path.join(lic, d), os.path.join(out, d), dirs_exist_ok=True)
