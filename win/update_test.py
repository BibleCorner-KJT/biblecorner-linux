# only for the test machine: the app finds a newer version, checks it, and the installer puts it in place when it closes
import base64, hashlib, http.server, json, os, threading
OUT, KEY, EXE = os.environ['SMOKE'], os.environ['TESTKEY'], os.environ['NEWEXE']
def log(*a):
    with open(OUT + '/update.txt', 'a') as f: f.write(' '.join(str(x) for x in a) + '\n')
from kjt import win
pub, sig = json.load(open(KEY))
class H(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass
    def __init__(self, *a): super().__init__(*a, directory=os.path.dirname(EXE))
s = http.server.ThreadingHTTPServer(('127.0.0.1', 0), H); threading.Thread(target=s.serve_forever, daemon=True).start()
U = 'http://127.0.0.1:%d/' % s.server_port
win.CHANNEL, win.RELEASES = U + 'latest.json', U; win.public_key = lambda: base64.b64decode(pub)
m = {'version': '99.0', 'url': U + os.path.basename(EXE), 'size': os.path.getsize(EXE), 'sha256': win._sum(EXE), 'sig': sig}
def put(x): json.dump({'windows': x}, open(os.path.join(os.path.dirname(EXE), 'latest.json'), 'w'))
def tryit(name, x):
    put(x)
    try: log(name, win.fetch_update(), '| ready:', win.installed_version())
    except Exception as e: log(name, 'REFUSED', e)
log('before', win.version_of(win.bundle()))
tryit('changed version number', dict(m, version='99.1'))
tryit('another file', dict(m, sha256='0' * 64))
tryit('another address', dict(m, url='https://example.com/x.exe'))
tryit('the right one', m)
win.started(); win.restart_latest()
log('the installer is at work', win.put_in_place())
os._exit(0)
