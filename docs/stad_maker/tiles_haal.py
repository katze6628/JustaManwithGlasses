import sys,json,os,requests,concurrent.futures as cf
from tiles import crawl; from haal import GEB,get
g=sys.argv[1]; u=crawl(g,*GEB[g]); s=requests.Session(); print(g,len(u),flush=True)
def h(q):
    n='ruw/t3/%s_%s'%(g,q[0].split('/t/')[1].replace('/','_'))
    if not os.path.exists(n): r=get(requests.Session(),q[0]); open(n,'wb').write(r.content) if r else None
    return n
with cf.ThreadPoolExecutor(6) as p: l=list(p.map(h,u))
json.dump([(n,q[1],q[2]) for n,q in zip(l,u)],open(f'ruw/{g}_t3.json','w')); print('klaar',g,sum(os.path.getsize(n) for n in l)/1e6)
