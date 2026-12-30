"""Fietsnet: echte fietspaden plus de rustige straten. Uitvoer uit/fiets.pkl"""
import pickle,json,shapely,shapely.geometry as G
from collections import defaultdict,Counter
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from basis import *
R=np.load('uit/R.npy',mmap_mode='r'); NET=pickle.load(open('uit/net.pkl','rb'))
def ras(p): i=np.clip(((p[:,0]-GX0)*2).astype(int),0,R.shape[1]-1); j=np.clip(((p[:,1]-GZ0)*2).astype(int),0,R.shape[0]-1); return R[j,i]
E=[]
for g in REG:
    x0,z0,x1,z1=vlak(g); rect=G.box(x0+4,z0+4,x1-4,z1-4)
    for f in json.load(open(f'ruw/nwb_{g}.json')):
        p=f['p']; q=f['g']
        if p['bstCode'] not in('FP','RB','ERF','BU'): continue
        if p['bstCode']!='FP' and int(p['frc'] or 7)<=4: continue
        c=np.array(q['coordinates'] if q['type']=='LineString' else max(q['coordinates'],key=len),float)[:,:2]; c=np.c_[plan(g,c[:,0],c[:,1])]; l=G.LineString(c)
        if not rect.contains(l) or l.length<2: continue
        n=max(2,int(l.length/2.5)+1); s=np.array([l.interpolate(v).coords[0] for v in np.linspace(0,l.length,n)]); k=ras(s); fp=p['bstCode']=='FP'
        if fp:
            if np.isin(k,(3,1,4,0)).mean()<.8: continue
            t=np.gradient(s,axis=0); t/=np.maximum(np.hypot(*t.T)[:,None],1e-6); nn=np.c_[-t[:,1],t[:,0]]; r=np.arange(0,4.1,.25); a=np.stack([ras(s+nn*v) for v in r],1)!=3; b=np.stack([ras(s-nn*v) for v in r],1)!=3; dr=np.where(a.any(1),r[a.argmax(1)],4); dl=np.where(b.any(1),r[b.argmax(1)],4); w=float(np.clip(np.median(dr+dl),1.4,4.5)); s=s+nn*np.clip((dr-dl)/2,-.8,.8)[:,None]*(k==3)[:,None]
        else:
            if (k==1).mean()<.7: continue
            w=0
        if (k==2).any(): continue
        E.append(dict(a=(g,p['jteIdBeg']),b=(g,p['jteIdEnd']),p=s,w=w,fp=fp,id=p['wvkId'],L=l.length))
# breedte van de straat uit het rijnet
from scipy.spatial import cKDTree
P=np.concatenate([e['p'] for e in NET['E']+NET['dood']]); W=np.concatenate([np.full(len(e['p']),e['w']) for e in NET['E']+NET['dood']]); T=cKDTree(P)
from huis import tijd
import shapely.ops as O
from shapely.strtree import STRtree
from lagen import geo,deel
pd=[q for g in REG for f in json.load(open(f'ruw/pand_{g}.json')) if f['p'].get('status','').startswith('Pand in') for q in deel(geo(g,f['g'])) if q.area>4]; pt=STRtree(pd); goed=[]
for e in E:
    if not e['fp']: e['w']=float(W[T.query(e['p'][len(e['p'])//2])[1]])
    b=G.LineString(e['p']).buffer(max(.6,e['w']/2-.4),cap_style='flat')
    if not any(pd[i].intersection(b).area>.1 for i in pt.query(b)): goed.append(e)
E=goed
while True:
    kn=defaultdict(list); [ (kn[e['a']].append((i,0)),kn[e['b']].append((i,1))) for i,e in enumerate(E)]
    ids={k:i for i,k in enumerate(kn)}; c=connected_components(coo_matrix((np.ones(len(E)),([ids[e['a']] for e in E],[ids[e['b']] for e in E])),shape=(len(ids),)*2),directed=False)[1]; gr=Counter(c).most_common(4); groot={a for a,b in gr if b>150}
    n0=len(E); E=[e for e in E if c[ids[e['a']]] in groot and len(kn[e['a']])>1 and len(kn[e['b']])>1 and e['a']!=e['b']]
    if len(E)==n0: break
# meer dan vier armen: de kortste eruit
kn=defaultdict(list); [ (kn[e['a']].append(i),kn[e['b']].append(i)) for i,e in enumerate(E)]; weg=set()
for k,l in kn.items():
    l=[i for i in l if i not in weg]
    for i in sorted(l,key=lambda i:E[i]['L'])[:max(0,len(l)-4)]: weg.add(i)
E=[e for i,e in enumerate(E) if i not in weg]; kn=defaultdict(list); [ (kn[e['a']].append((i,0)),kn[e['b']].append((i,1))) for i,e in enumerate(E)]
KN={k:i for i,k in enumerate(kn)}; PL=np.array([np.mean([E[i]['p'][0 if z==0 else -1] for i,z in l],0) for l in kn.values()])
for e in E: e['p'][0]=PL[KN[e['a']]]; e['p'][-1]=PL[KN[e['b']]]; e['a']=KN[e['a']]; e['b']=KN[e['b']]
pickle.dump((E,PL),open('uit/fiets.pkl','wb')); print('fietsnet',len(E),'waarvan fietspad',sum(e['fp'] for e in E),'km %.0f'%(sum(e['L'] for e in E)/1000),'knopen',len(PL),Counter(len(l) for l in kn.values()))
