"""Verkeerslichten: echte palen uit de BGT, gekoppeld aan de kruispunten van het rijnet. Uitvoer uit/stoplicht.json"""
import pickle,json,math,shapely.geometry as G
from collections import defaultdict
from scipy.cluster.hierarchy import fcluster,linkage
from basis import *
N=pickle.load(open('uit/net.pkl','rb')); S=pickle.load(open('uit/spul.pkl','rb')); E,kn=N['E'],N['kn']
P=np.array([q[1:3] for q in S['verkeersregelinstallatiepaal']]); D=np.array([q[1:3] for q in S.get('drukknoppaal',[])]); c=fcluster(linkage(P,'single'),42,'distance'); deg=defaultdict(int); uit=[]; tel=[0,0,0]
for e in E: deg[e['a']]+=1; deg[e['b']]+=1
for i in range(1,c.max()+1):
    q=P[c==i]
    if len(q)<3: continue
    hull=G.MultiPoint(q).convex_hull.buffer(9); M={k for k in range(len(kn)) if deg[k]>=3 and abs(kn[k]-q[0]).max()<150 and hull.contains(G.Point(kn[k]))}
    if not M: continue
    A=[]
    for j,e in enumerate(E):
        for z,(a,b) in enumerate(((e['a'],e['b']),(e['b'],e['a']))):
            if b not in M or a in M or (z==1 and e['r']): continue
            p=e['p'] if z==0 else e['p'][::-1]; s=np.r_[0,np.cumsum(np.hypot(*np.diff(p,axis=0).T))]; t=p[-1]-p[max(0,np.searchsorted(s,s[-1]-14)-1)]; A.append(dict(k=int(b),e=j,h=math.atan2(t[1],t[0]),p=p[s>s[-1]-34],w=e['w'],r=e['r'],g=0,rang=-e['frc']+e['w']*.1))
    if len(A)<2: continue
    h0=max(A,key=lambda a:a['rang'])['h']
    for a in A: d=abs((a['h']-h0+math.pi/2)%math.pi-math.pi/2); a['g']=0 if d<math.pi/4 else 1
    if len({a['g'] for a in A})<2: 
        l=sorted(A,key=lambda a:abs((a['h']-h0+math.pi/2)%math.pi-math.pi/2)); 
        if abs((l[-1]['h']-h0+math.pi/2)%math.pi-math.pi/2)>.35: l[-1]['g']=1
    L=[]
    for x in q:
        best=None
        for a in A:
            d=np.hypot(*(a['p']-x).T); m=int(d.argmin()); t=np.array([math.cos(a['h']),math.sin(a['h'])]); re=float((x-a['p'][m])@np.array([-t[1],t[0]])); v=float(d[m])+(0 if re>0 or a['r'] else 7.0)      # rechts van de weg, of waar dan ook bij eenrichting
            if best is None or v<best[0]: best=(v,a)
        a=best[1]; auto=best[0]<a['w']/2+6.5; L.append([round(float(x[0]),2),round(float(x[1]),2),round(math.atan2(-math.cos(a['h']),-math.sin(a['h'])),3),1 if auto else 2,a['g'] if auto else 1-a['g']]); tel[0 if auto else 1]+=1
    for a in A:      # elke tak die geregeld wordt krijgt minstens een licht
        if not any(l[3]==1 and l[4]==a['g'] and min(np.hypot(*(a['p']-np.array(l[:2])).T))<a['w']/2+7 for l in L):
            t=np.array([math.cos(a['h']),math.sin(a['h'])]); x=a['p'][-1]-t*9+np.array([-t[1],t[0]])*(a['w']/2+1.1); L.append([round(float(x[0]),2),round(float(x[1]),2),round(math.atan2(-t[0],-t[1]),3),1,a['g']]); tel[2]+=1
    uit.append([round(float(q[:,0].mean()),1),round(float(q[:,1].mean()),1),[[a['k'],a['e'],a['g']] for a in A],L,[int(m) for m in M]])
print('kruispunten',len(uit),'autolichten',tel[0],'fiets/voet',tel[1],'erbij gezet',tel[2]); json.dump(uit,open('uit/stoplicht.json','w'))
