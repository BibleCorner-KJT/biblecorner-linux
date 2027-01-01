# only for the test machine: the app finds a newer version, checks it, and puts it in its place when it closes
import base64, hashlib, json, os, sys, threading, http.server
OUT, KEY, DMG = os.environ['SMOKE'], os.environ['TESTKEY'], os.environ['NEWDMG']
def log(*a):
    with open(OUT + '/update.txt', 'a') as f: f.write(' '.join(str(x) for x in a) + '\n')
from kjt import mac
pub, sig = json.load(open(KEY))
class H(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass
    def __init__(self, *a): super().__init__(*a, directory=os.path.dirname(DMG))
s = http.server.ThreadingHTTPServer(('127.0.0.1', 0), H); threading.Thread(target=s.serve_forever, daemon=True).start()
U = 'http://127.0.0.1:%d/' % s.server_port
mac.CHANNEL, mac.RELEASES = U + 'latest.json', U; mac.public_key = lambda: base64.b64decode(pub)
b = open(DMG, 'rb').read(); m = {'version': '99.0', 'url': U + os.path.basename(DMG), 'size': len(b), 'sha256': hashlib.sha256(b).hexdigest(), 'sig': sig}
def put(x): json.dump({'mac': x}, open(os.path.dirname(DMG) + '/latest.json', 'w'))
def tryit(name, x):
    put(x)
    try: log(name, mac.fetch_update(), '| ready:', mac.installed_version())
    except Exception as e: log(name, 'REFUSED', e)
log('before', mac.version_of(mac.bundle()))
tryit('changed version number', dict(m, version='99.1'))
tryit('another file', dict(m, sha256='0' * 64))
tryit('another address', dict(m, url='https://example.com/x.dmg'))
tryit('the right one', m)
log('put in place', mac.put_in_place(), 'now', mac.version_of(mac.bundle()), 'left over', [x for x in os.listdir(os.path.dirname(mac.bundle()))])
os._exit(0)
