"""takes the Java interfaces off the closures in games.jar that older phones (Android 7) do not have: strip.py games.jar"""
import sys,zipfile,struct
KEEP=('kg/','haxe/','java/lang/annotation/Annotation','java/lang/Runnable','java/lang/Iterable','java/util/Iterator','java/util/Comparator','java/lang/Comparable')
refs=set()
def fix(b):
    n=struct.unpack('>H',b[8:10])[0]; p=10; cp=[None]*n; i=1
    while i<n:
        t=b[p]
        if t==1: l=struct.unpack('>H',b[p+1:p+3])[0]; cp[i]=b[p+3:p+3+l].decode('utf8','replace'); p+=3+l
        elif t in(7,8,16,19,20): cp[i]=(t,struct.unpack('>H',b[p+1:p+3])[0]); p+=3
        elif t==15: p+=4
        elif t in(5,6): p+=9; i+=1
        else: p+=5
        i+=1
    nm=lambda k: cp[cp[k][1]]
    q=p+6; c=struct.unpack('>H',b[q:q+2])[0]; I=struct.unpack('>%dH'%c,b[q+2:q+2+2*c]); k=[x for x in I if nm(x).startswith(KEEP)]
    gone={nm(x) for x in I if x not in k}
    for x in cp:
        if isinstance(x,tuple) and x[0]==7 and cp[x[1]].startswith('java') and cp[x[1]] not in gone: refs.add(cp[x[1]])
    return b[:q]+struct.pack('>H%dH'%len(k),len(k),*k)+b[q+2+2*c:]
f=sys.argv[1]; z=zipfile.ZipFile(f); o=[(i,z.read(i)) for i in z.infolist()]; z.close()
with zipfile.ZipFile(f,'w',zipfile.ZIP_DEFLATED) as w:
    for i,d in o:
        if i.filename.startswith('META-INF/'): continue
        w.writestr(i.filename,fix(d) if i.filename.endswith('.class') else d)
if len(sys.argv)>2: print('\n'.join(sorted(refs)))
