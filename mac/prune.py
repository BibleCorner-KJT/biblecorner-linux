# Copyright (C) 2027 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""prune.py ENV RUNTIME: copies from the building folder ENV into the app's RUNTIME only what the app uses:
Python, GTK and the sound, with the libraries they need (directly, or through another library)"""
import os, re, shutil, subprocess, sys

ENV, R = sys.argv[1:]; PY = 'python3.13'
S, L = os.path.join(ENV, 'lib'), os.path.join(R, 'lib')
SKIP = {'test', 'idlelib', 'ensurepip', 'tkinter', 'turtledemo', 'lib2to3', '__pycache__', 'pkgconfig', 'cmake', 'pip', 'setuptools', 'wheel', '_distutils_hack', 'tests', 'include', 'PyObjCTest'}


def skip(_d, names):
    return [n for n in names if n in SKIP or n.endswith(('.a', '.la', '.h', '.pyc', '.pth')) or n.startswith(('config-3', '_tkinter')) or re.match(r'(pip|setuptools|wheel)-', n)]


def tree(src, dst):
    if os.path.isdir(src):
        shutil.copytree(src, dst, symlinks=True, ignore=skip, dirs_exist_ok=True)


os.makedirs(L, exist_ok=True)
tree(os.path.join(S, PY), os.path.join(L, PY))
tree(os.path.join(S, 'gdk-pixbuf-2.0'), os.path.join(L, 'gdk-pixbuf-2.0')); tree(os.path.join(S, 'gio', 'modules'), os.path.join(L, 'gio', 'modules'))
tree(os.path.join(ENV, 'libexec', 'gstreamer-1.0'), os.path.join(R, 'libexec', 'gstreamer-1.0'))
for d in ('glib-2.0/schemas', 'gtk-4.0', 'mime', 'icons/Adwaita', 'icons/hicolor'):
    tree(os.path.join(ENV, 'share', d), os.path.join(R, 'share', d))
loc = os.path.join(ENV, 'share', 'locale')
for l in sorted(os.listdir(loc)) if os.path.isdir(loc) else []:
    for m in ('gtk40.mo', 'libadwaita.mo', 'glib20.mo'):
        f = os.path.join(loc, l, 'LC_MESSAGES', m)
        if os.path.exists(f):
            os.makedirs(os.path.join(R, 'share', 'locale', l, 'LC_MESSAGES'), exist_ok=True); shutil.copy(f, os.path.join(R, 'share', 'locale', l, 'LC_MESSAGES', m))
os.makedirs(os.path.join(R, 'ssl'), exist_ok=True); shutil.copy(os.path.realpath(os.path.join(ENV, 'ssl', 'cacert.pem')), os.path.join(R, 'ssl', 'cacert.pem'))

# the sound
GST = ('coreelements playback audioconvert audioresample volume scaletempo audioparsers mpg123 typefindfunctions osxaudio autodetect soup '
       'id3demux isomp4 libav gio app audiorate audiofx ogg vorbis opus opusparse wavparse icydemux curl').split()
g = os.path.join(L, 'gstreamer-1.0'); os.makedirs(g, exist_ok=True); have = []
for n in GST:
    for f in ('libgst%s.dylib' % n, 'libgst%s.so' % n):
        if os.path.exists(os.path.join(S, 'gstreamer-1.0', f)):
            shutil.copy(os.path.join(S, 'gstreamer-1.0', f), g); have.append(n)
print('sound parts:', have, '| not there:', [n for n in GST if n not in have])
# the descriptions of the libraries for Python
t = os.path.join(L, 'girepository-1.0'); os.makedirs(t, exist_ok=True); names = set()
for f in os.listdir(os.path.join(S, 'girepository-1.0')):
    if re.match(r'(Gtk-4|Gdk|Gsk|Adw|Gio|GLib|GObject|GModule|Graphene|Pango|cairo|Gst-|GstBase|GstAudio|GstVideo|GstPbutils|GstTag|HarfBuzz|freetype2|fontconfig|Rsvg|xlib)', f):
        p = os.path.join(S, 'girepository-1.0', f); shutil.copy(p, t)
        names |= {m.decode() for m in re.findall(rb'[\w.+-]+\.dylib', open(p, 'rb').read())}


def deps(f):
    o = subprocess.run(['otool', '-L', f], capture_output=True, text=True).stdout.splitlines()[1:]
    return [x.split(' (')[0].strip() for x in o if ' (' in x]


todo = [os.path.join(S, n) for n in names | {'libpython3.13.dylib', 'libfontconfig.1.dylib', 'libgtk-4.1.dylib', 'libsoup-3.0.0.dylib', 'libsoup-3.0.dylib'}]
for d, _ds, fs in os.walk(R):
    todo += [os.path.join(d, f) for f in fs if f.endswith(('.so', '.dylib')) or 'libexec' in d]
seen = set()
while todo:
    f = todo.pop()
    if f in seen or not os.path.exists(f):
        continue
    seen.add(f)
    if os.path.dirname(f) == S:
        q = os.path.join(L, os.path.basename(f))
        if not os.path.lexists(q):
            if os.path.islink(f):
                os.symlink(os.path.basename(os.path.realpath(f)), q); todo.append(os.path.realpath(f))
            else:
                shutil.copy(f, q)
    for x in deps(f):
        if not x.startswith(('/usr/lib', '/System')):
            todo.append(os.path.join(S, os.path.basename(x)))
print('libraries:', sum('.dylib' in f for f in os.listdir(L)))
print('soup', [f for f in os.listdir(L) if 'soup' in f], 'biggest', sorted(((os.path.getsize(os.path.join(L, f)) >> 20, f) for f in os.listdir(L) if f.endswith('.dylib') and not os.path.islink(os.path.join(L, f))), reverse=True)[:12])
