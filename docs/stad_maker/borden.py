"""Wegwijzers op de grote kruisingen en plaatsnaamborden bij de ingangen. Uitvoer uit/borden.pkl"""
import pickle,numpy as np,math
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import dijkstra
from collections import defaultdict
from basis import *
RIV=[(188900+px*4300/1806,510300-py*4400/1848) for px,py in((-200,60),(0,200),(300,380),(600,520),(780,700),(860,860),(960,960),(1090,1250),(1180,1550),(1400,1720),(1806,1780),(2100,1790))]; RIV=np.array([plan('k',*p) for p in RIV])
def plaats(x,z):
    if z>2330: return 0      # Bolle
    zr=np.interp(x,RIV[:,0],RIV[:,1]); return 1 if z>zr else 2      # Kampfen, Iesselmuden
if __name__=='__main__':
    N=pickle.load(open('uit/net.pkl','rb')); E,kn=N['E'],N['kn']; R=np.load('uit/R.npy',mmap_mode='r'); n=len(kn); I=[];J=[];W=[];arm=defaultdict(list)
    for i,e in enumerate(E):
        k=e['L']/(4 if e.get('syn') else {3:3.2,4:2.6,5:2.0}.get(e['frc'],1.0)*(1.4 if e['w']>5.5 else 1)); I.append(e['a']);J.append(e['b']);W.append(k); arm[e['a']].append((i,0))
        if e['r']==0: I.append(e['b']);J.append(e['a']);W.append(k); arm[e['b']].append((i,1))
        else: arm[e['b']].append((i,-1))
    M=coo_matrix((W,(I,J)),shape=(n,n)).tocsr().T
    def dicht(x,z): return int(np.hypot(*(kn-np.array([x,z])).T).argmin())
    doel={0:dicht(2850,5700),1:dicht(700,250),2:dicht(1500,-800)}; D={p:dijkstra(M,indices=k) for p,k in doel.items()}; WZ=[]
    ras=lambda p: R[min(max(int((p[1]-GZ0)*2),0),R.shape[0]-1),min(max(int((p[0]-GX0)*2),0),R.shape[1]-1)]
    import shapely,shapely.geometry as G_; tr_=shapely.STRtree([G_.LineString(e['p']).buffer(e['w']/2+.7,cap_style='flat') for e in E]); naast=lambda q: len(tr_.query(G_.Point(q),predicate='intersects'))==0
    kand=sorted(range(n),key=lambda k:-sum((e_['frc']<=5 or e_.get('syn',0)) and e_['w']>5 for e_ in (E[a[0]] for a in arm[k])))
    for k in kand:
        a=arm[k]
        if len(a)<3 or sum((E[q[0]]['frc']<=5 or E[q[0]].get('syn',0)) and E[q[0]]['w']>5 for q in a)<2: continue
        if any(np.hypot(*(kn[k]-np.array(w[:2])))<260 for w in WZ): continue
        hier=plaats(*kn[k]); l=[]
        for p in (0,1,2):
            if p==hier and np.hypot(*(kn[k]-kn[doel[p]]))<900: continue
            best=None
            for i,z in a:
                if z<0: continue
                e=E[i]; v=e['b'] if z==0 else e['a']; c=e['L']/(2.5)+D[p][v]
                if np.isfinite(D[p][v]) and (best is None or c<best[0]): best=(c,i,z)
            if best: q=E[best[1]]['p'] if best[2]==0 else E[best[1]]['p'][::-1]; d=q[min(5,len(q)-1)]-q[0]; l.append([p,round(math.atan2(-d[1],d[0]),3)])
        if not l: continue
        for r in np.arange(6,17,1.0):      # een plek op de berm of stoep
            ok=False
            for h in np.arange(0,6.28,.3):
                q=kn[k]+np.array([math.cos(h),math.sin(h)])*r
                if ras(q) in(4,5,7) and naast(q) and all(ras(q+np.array([math.cos(b),math.sin(b)])*1.3) in(4,5,7,0) for b in(0,1.57,3.14,4.71)): ok=True; break
            if ok: WZ.append([round(float(q[0]),2),round(float(q[1]),2),l]); break
    KOM=[]
    for e in E:
        if e.get('syn') and e['g']=='r' and e['n'] not in N['ring']:
            for s,z in((e['p'],0),(e['p'][::-1],1)):
                x0=min(abs(s[0][0]-v) for v in(-1830,3330,4430)); z0=min(abs(s[0][1]-v) for v in(-2330,2330,7290))
                if min(x0,z0)<8 or (e['r'] and z==0): continue      # s begint bij de plaats
                d=(s[0]-s[min(4,len(s)-1)]); d/=np.hypot(*d); rn=np.array([-d[1],d[0]]); p=next((q_ for m_ in(3,5,8,12,16) for o_ in(1.5,2.2,3.0) for q_ in[s[min(m_,len(s)-1)]+rn*(e['w']/2+o_)] if naast(q_) and ras(q_) not in(1,2,3,6)),None)
                if p is not None: KOM.append([round(float(p[0]),2),round(float(p[1]),2),round(math.atan2(-d[0],-d[1]),3),plaats(*s[0])])
    for e in E:      # de bruggen tussen Kampfen en Iesselmuden
        if e['g']=='k' and e['niv']>0 and plaats(*e['p'][0])!=plaats(*e['p'][-1]):
            for s in(e['p'],e['p'][::-1]):
                if e['r'] and s is not e['p']: continue
                d=s[-1]-s[-4]; d/=np.hypot(*d); rn=np.array([-d[1],d[0]]); q=s[-1]+d*14+rn*(e['w']/2+2.0)
                if ras(q) in(4,5,0,7) and naast(q): KOM.append([round(float(q[0]),2),round(float(q[1]),2),round(math.atan2(-d[0],-d[1]),3),plaats(*s[-1])])
    FX_=[q for q in json.load(open('uit/fix.json'))['weg']]; vr=lambda w: all(np.hypot(w[0]-q[0],w[1]-q[1])>.9 for q in FX_); WZ=[w for w in WZ if vr(w)]; KOM=[w for w in KOM if vr(w)]
    print('wegwijzers',len(WZ),'komborden',len(KOM)); pickle.dump((WZ,KOM),open('uit/borden.pkl','wb'))
