"""puts the engine, the pictures, the sounds and the words where the apps take them: ship.py linux|android"""
import json,os,re,shutil,subprocess,sys,glob
G='/home/claude/games/'; kind=sys.argv[1]; D=sys.argv[2]
def fresh(p): shutil.rmtree(p,ignore_errors=True); os.makedirs(p)
fresh(D); 
for s in ('art','snd','data','lang'): os.makedirs(D+'/'+s)
shutil.copytree(G+'data/art',D+'/art',dirs_exist_ok=True); shutil.copytree(G+'data/snd',D+'/snd',dirs_exist_ok=True)
# the words that are used: every piece of text in the source, and the texts of the data
src='\n'.join(re.sub(r'(?m)(^|\s)//.*$','',re.sub(r'/\*.*?\*/','',open(f).read(),flags=re.S)) for f in glob.glob(G+'src/kg/*.hx')); used=set()
for m in re.finditer(r"'((?:[^'\\\n]|\\.)*)'|\"((?:[^\"\\\n]|\\.)*)\"",src): used.add((m.group(1) if m.group(1) is not None else m.group(2)).replace("\\'","'").replace('\\"','"').replace('\\n','\n'))
def walk(x):
    if isinstance(x,str): used.add(x)
    elif isinstance(x,list): [walk(i) for i in x]
    elif isinstance(x,dict): [walk(i) for i in list(x)+list(x.values())]
for f in ('paul.json','extra.json','words.json','riddles.json'):
    if os.path.exists(G+'data/'+f): walk(json.load(open(G+'data/'+f)))
en=0
for f in sorted(glob.glob(G+'data/lang/*.json')):
    d=json.load(open(f)); o={k:v for k,v in d.items() if k in used and v!=k}; json.dump(o,open(D+'/lang/'+os.path.basename(f),'w'),ensure_ascii=False,separators=(',',':')); en=len(o)
for f in glob.glob(G+'data/*'):
    n=os.path.basename(f)
    if n in('art','snd','lang'): continue
    if os.path.isdir(f): shutil.copytree(f,D+'/data/'+n)
    else: shutil.copy(f,D+'/data/')
if kind=='linux': shutil.copy(G+'out/games.py',D+'/games.py'); shutil.copy(G+'host/engine_check.py',D+'/check.py')
print(en,'words a language;',subprocess.run(['du','-sh',D],capture_output=True,text=True).stdout.split()[0])
