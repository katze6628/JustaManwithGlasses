import json,requests,os,concurrent.futures as cf
s=requests.Session(); u=[]
for g in 'kz': u+= [x[0] for x in json.load(open(f'ruw/{g}_tiles.json'))]
u=sorted(set(u))
def f(q):
    p='ruw/t3/'+'_'.join(q.split('/')[-3:]); 
    if os.path.exists(p): return
    for i in range(4):
        r=s.get(q,timeout=120)
        if r.ok: open(p,'wb').write(r.content); return
with cf.ThreadPoolExecutor(4) as p: list(p.map(f,u))
print(len(u))
