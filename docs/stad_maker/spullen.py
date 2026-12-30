"""Losse dingen op straat uit de BGT, bomen, geparkeerde auto's, wandelpaden, straatnaamborden. Uitvoer uit/spul.pkl, uit/pad.pkl"""
import pickle,shapely,shapely.geometry as G,shapely.ops as O,math
from shapely.strtree import STRtree
from scipy.spatial import cKDTree
from scipy import ndimage as N
from scipy.ndimage import gaussian_filter1d
from collections import defaultdict,Counter
from lagen import geo,lees,deel
from basis import *
R=np.load('uit/R.npy',mmap_mode='r'); NET=pickle.load(open('uit/net.pkl','rb')); Dk,DEK=pickle.load(open('uit/dek2.pkl','rb')); rng=np.random.default_rng(5)
def ras(p): p=np.atleast_2d(p); i=np.clip(((p[:,0]-GX0)*2).astype(int),0,R.shape[1]-1); j=np.clip(((p[:,1]-GZ0)*2).astype(int),0,R.shape[0]-1); return R[j,i]
S=defaultdict(list)      # soort -> [x,z,...]
wp=np.concatenate([e['p'] for e in NET['E']]+[e['p'] for e in NET['dood']]); wt=np.concatenate([np.gradient(e['p'],axis=0) for e in NET['E']+NET['dood']]); wb=np.concatenate([np.full(len(e['p']),e['w']) for e in NET['E']+NET['dood']]); wa=np.concatenate([np.full(len(e['p']),(e['m']=='asfalt')*(e['frc']<=5 or e['w']>6.5)) for e in NET['E']+NET['dood']]); KT=cKDTree(wp)
for g in REG:
    x0,z0,x1,z1=vlak(g); chm=np.load(f'uit/chm_{g}.npy',mmap_mode='r'); pd=[q for f in json.load(open(f'ruw/pand_{g}.json')) for q in deel(geo(g,f['g']))]; pt=STRtree(pd)
    for c in('paal','straatmeubilair','bak','kast','bord','mast'):
        for f in lees(g,c):
            p=f['p']; t=p.get('plus_type') or p.get('type') or p.get('bgt_type') or ''; t={'niet-bgt':'','waardeOnbekend':''}.get(t,t); t=next((str(p[k]) for k in('plus_type','type','bgt_type') if p.get(k) and p[k]!='niet-bgt'),c); q=np.array(f['g']['coordinates'][:2]); q=np.array(plan(g,q[0],q[1])); S[t].append((g,*q))
    # bomen
    hi=lambda q: float(chm[min(max(int(q[0]-x0),0),chm.shape[0]-1),min(max(int(q[1]-z0),0),chm.shape[1]-1)])
    B=[]
    for f in lees(g,'vegetatieobject_punt'):
        q=np.array(f['g']['coordinates'][:2]); q=np.array(plan(g,q[0],q[1])); i=int(q[0]-x0); j=int(q[1]-z0); h=chm[max(i-2,0):i+3,max(j-2,0):j+3]; h=float(np.max(h)) if h.size else 6; B.append((*q,min(max(h,3.5),24)))
    bt=cKDTree(np.array(B)[:,:2]) if B else None; a=np.asarray(chm); sm=N.gaussian_filter(a,1.0); mx=N.maximum_filter(sm,size=7); I,J=np.nonzero((sm==mx)&(sm>(3.2 if g=='k' else 5.0))&(sm<32)); P=np.c_[I+x0+.5,J+z0+.5]; bi=pt.query(shapely.points(P),predicate='dwithin',distance=1.2)[0]; ok=np.ones(len(P),bool); ok[bi]=False
    vlakheid=N.generic_gradient_magnitude if False else None; ru=a-N.uniform_filter(a,3); rv=np.sqrt(N.uniform_filter(ru*ru,5)); ok&=rv[I,J]>.35      # bladerdak is ruw, daken zijn vlak
    k=ras(P); ok&=np.isin(k,(0,3,4,5))
    if bt is not None: ok&=bt.query(P)[0]>(3.0 if g=='k' else 5.0)
    n0=len(B); B+=[(P[i][0],P[i][1],float(sm[I[i],J[i]])+.8) for i in np.flatnonzero(ok)]; S['boom']+=[(g,*b) for b in B]; print(g,'bomen',n0,len(B),flush=True)
# ------------------------------------------------ geparkeerde auto's
for g in REG:
    L=pickle.load(open(f'uit/lagen_{g}.pkl','rb'))
    pk=O.unary_union([q['g'].buffer(.12) for q in L if q['s']=='parkeer' and q['n']==0]); n=0
    for q in deel(pk):
        if q.area<8: continue
        for s in ([q] if q.area<900 else [q]):
            r=s.minimum_rotated_rectangle; c=np.array(r.exterior.coords)[:4]; a,b=c[1]-c[0],c[3]-c[0]; la,lb=np.hypot(*a),np.hypot(*b)
            if la<lb: a,b,la,lb=b,a,lb,la
            u=a/la; w=b/max(lb,.01); m0=(c[0] if np.hypot(*(c[1]-c[0]))>=np.hypot(*(c[3]-c[0])) else c[0]); in_=shapely.prepared.prep(s.buffer(.35))
            def zet(p,f,L_=4.3,B_=1.75):
                global n
                t=np.array([-f[1],f[0]]); x=G.Polygon([p+f*L_/2+t*B_/2,p-f*L_/2+t*B_/2,p-f*L_/2-t*B_/2,p+f*L_/2-t*B_/2])
                if in_.contains(x): S['auto'].append((g,*p,math.atan2(-f[0],-f[1]))); return True
            if lb<3.4:      # langs de stoep
                for k in range(int(la/5.7)):
                    p=m0+u*(k+.5)*la/max(1,int(la/5.7))+w*lb/2
                    if rng.random()<.62: zet(p,u*(1 if rng.random()<.75 else -1),4.3,1.7)
            else:      # haaks, eventueel meer rijen
                rij=max(1,int(round(lb/5.2)));
                for v in range(rij):
                    for k in range(int(la/2.5)):
                        p=m0+u*(k+.5)*la/max(1,int(la/2.5))+w*lb*(v+.5)/rij
                        if rng.random()<(.55 if q.area<400 else .34): zet(p,w*(1 if rng.random()<.6 else -1),4.3,1.75)
print('autos',len(S['auto']))
# ------------------------------------------------ straatnaamborden op de hoeken
arm=defaultdict(list)
for e in NET['E']+NET['dood']:
    p=e['p']; 
    if len(p)<4 or not e['n']: continue
    for q in(p,p[::-1]): arm[(round(q[0][0]/4),round(q[0][1]/4))].append((q[0],q[min(5,len(q)-1)]-q[0],e['n'],e['w']))
bord=[]
for k,l in arm.items():
    if len({a[2] for a in l})<2: continue
    c=np.mean([a[0] for a in l],0); gez=set()
    if any(np.hypot(*(c-b[0]))<16 for b in bord[-60:]): continue
    for q,d,n,w in l:
        if n in gez or len(gez)>=2: continue
        d=d/max(np.hypot(*d),.01); t=np.array([-d[1],d[0]])
        for s in(1,-1):
            ok=False
            for af in(w/2+.5,w/2+1.2,w/2+2.0,w/2+3.2):
                for v in(4.5,6.5,9.0):
                    p=q+d*v+t*s*af
                    if ras(p)[0] in(4,5) and ras(p+t*s*.4)[0]!=1 and ras(p-d*.3)[0]!=1: ok=True; break
                if ok: break
            if ok: S['naam'].append(('',*p,math.atan2(t[0],t[1]),n)); bord.append((c,)); gez.add(n); break
print('naamborden',len(S['naam']))
# lantaarns kijken naar de weg
u=[]
for g,x,z in S.pop('lichtmast'):
    d,i=KT.query((x,z)); v=wp[i]-np.array([x,z]); 
    if ras((x,z))[0]==1 and d<1.5: continue
    u.append((g,x,z,math.atan2(v[0],v[1]) if d<40 else 0.0,1 if d<14 and wa[i] else 0))
ln=[]
FX=json.load(open('uit/fix.json'))['weg'] if os.path.exists('uit/fix.json') else []
if FX: ln.append(np.array(FX,float))
for e in NET['E']:
    p=e['p']; q=G.LineString(p); m=np.array([q.interpolate(v).coords[0] for v in np.arange(0,q.length,.7)]); t=np.gradient(m,axis=0) if len(m)>1 else np.zeros((len(m),2)); t/=np.maximum(np.hypot(*t.T)[:,None],1e-6); n_=np.c_[-t[:,1],t[:,0]]
    for o in ([0] if e['r'] else [e['w']/4,-e['w']/4,0]): ln.append(m+n_*o)
LN=cKDTree(np.concatenate(ln)); np.save('uit/stroken.npy',np.concatenate(ln))
u=[q for q in u if LN.query(q[1:3])[0]>1.12]; na=len(S['auto']); S['auto']=[q for q in S['auto'] if min(LN.query([(q[1]+math.sin(q[3])*k,q[2]+math.cos(q[3])*k) for k in(-1.7,0,1.7)])[0])>1.85]; nb=len(S['boom']); S['boom']=[q for q in S['boom'] if LN.query(q[1:3])[0]>1.4]
for t in list(S):
    if t not in('auto','boom','lamp','naam'): S[t]=[q for q in S[t] if LN.query(q[1:3])[0]>1.15]
print('van de weg gehaald: autos',na-len(S['auto']),'bomen',nb-len(S['boom'])); S['lamp']=u; print('lampen',len(u),{k:len(v) for k,v in S.items()}); pickle.dump(dict(S),open('uit/spul.pkl','wb'))
# ------------------------------------------------ waar mensen lopen
PAD=[]
from obbs import blokken
PB=blokken(); PBT=STRtree(PB)
def voeg(p,vrij=False):
    l=G.LineString(p)
    if not vrij:      # nergens door een huis heen
        j=PBT.query(l,predicate='dwithin',distance=.33)
        if len(j):
            r=l.difference(O.unary_union([PB[i].buffer(.35) for i in j]))
            for x in ([r] if r.geom_type=='LineString' else getattr(r,'geoms',[])):
                if x.geom_type=='LineString' and x.length>9: voeg(np.array(x.coords),True)
            return
    q=l.simplify(.12)
    if q.length<9: return
    PAD.append(np.array([q.interpolate(v).coords[0] for v in np.linspace(0,q.length,max(2,int(q.length/3.0)+1))]))
for e in NET['E']+NET['dood']:
    if e.get('syn') or e['L']<10 or e['niv']>0: continue
    q=G.LineString(e['p']); n=int(q.length/1.5)+1; s=np.array([q.interpolate(v).coords[0] for v in np.linspace(0,q.length,n)]); t=np.gradient(s,axis=0); t/=np.maximum(np.hypot(*t.T)[:,None],1e-6); nn=np.c_[-t[:,1],t[:,0]]; r=np.arange(.5,13,.25)
    for z in(1,-1):
        M=np.stack([ras(s+nn*z*v) for v in r],1); af=np.full(n,np.nan)
        for i in range(n):
            m=M[i]; k=0
            while k<len(r) and m[k] not in(4,): 
                if m[k]==0 and r[k]>e['w']/2+1.0: k=len(r)
                k+=1
            if k>=len(r): continue
            j=k
            while j<len(r) and m[j]==4: j+=1
            if (j-k)*.25<.75: continue
            af[i]=(r[k]+min(r[j-1],r[k]+2.4))/2+.05
        ok=~np.isnan(af); i=0
        while i<n:
            if not ok[i]: i+=1; continue
            j=i; gat=0
            while j+1<n and (ok[j+1] or gat<2) and (not ok[j+1] or np.isnan(af[j]) or abs(af[j+1]-af[j])<1.6): j+=1; gat=0 if ok[j] else gat+1
            while not ok[j]: j-=1
            if j-i>6: a=np.interp(np.arange(i,j+1),np.arange(i,j+1)[ok[i:j+1]],af[i:j+1][ok[i:j+1]]); a=gaussian_filter1d(a,1.5); voeg(s[i:j+1]+nn[i:j+1]*z*a[:,None])
            i=j+1
# voetgangersstraten en losse paden: de hartlijn zelf
for g in REG:
    x0,z0,x1,z1=vlak(g)
    for f in json.load(open(f'ruw/nwb_{g}.json')):
        p=f['p']; 
        if p['bstCode'] not in('VP','VZ','ERF','VD') : continue
        q=f['g']; c=np.array(q['coordinates'] if q['type']=='LineString' else max(q['coordinates'],key=len),float)[:,:2]; c=np.c_[plan(g,c[:,0],c[:,1])]; l=G.LineString(c).intersection(G.box(x0,z0,x1,z1))
        for l in ([l] if l.geom_type=='LineString' else getattr(l,'geoms',[])):
            if l.length<8 or l.geom_type!='LineString': continue
            s=np.array([l.interpolate(v).coords[0] for v in np.linspace(0,l.length,int(l.length/1.5)+1)]); k=np.isin(ras(s),(4,3,5)); i=0
            while i<len(s):
                if not k[i]: i+=1; continue
                j=i
                while j+1<len(s) and k[j+1]: j+=1
                if j-i>5: voeg(s[i:j+1])
                i=j+1
# dubbel weg: een pad dat grotendeels op een ander ligt
al=cKDTree(np.concatenate(PAD)); eig=np.concatenate([np.full(len(p),i) for i,p in enumerate(PAD)]); weg=set()
for i,p in enumerate(PAD):
    c=0
    for x in p: c+=any(eig[j]!=i and eig[j] not in weg and len(PAD[eig[j]])>=len(p) for j in al.query_ball_point(x,.7))
    if c>.7*len(p): weg.add(i)
PAD=[p for i,p in enumerate(PAD) if i not in weg]
ein=np.array([q for p in PAD for q in(p[0],p[-1])]); kt=cKDTree(ein); LK=[]; el=Counter()
for i,p in enumerate(PAD):
    rl=[]
    for z in(0,1):
        a=ein[i*2+z]; l=[]
        for j in kt.query_ball_point(a,17.0):
            if j//2==i: continue
            b=ein[j]; d=np.hypot(*(b-a)); s=ras(a+(b-a)*np.linspace(0,1,max(3,int(d/.4)))[:,None])
            if (s==2).any() or ((s==0).sum()>1): continue
            oversteek=(s==1).any()
            if not oversteek and d>9: continue
            l.append((d,int(j//2),int(j%2),int(oversteek)))
        l.sort(); l=[q for q in l if q[3]==0][:3]+[q for q in l if q[3]==1][:3]; rl.append([(j,y,o) for _,j,y,o in l]); el[len(l)]+=1
    LK.append(rl)
def _wegbomen():
    """geen bomen door een brugdek, op het spoor, op een perron of door een overkapping"""
    from shapely.strtree import STRtree; V=[d['g'].buffer(.8) for d in pickle.load(open('uit/dek2.pkl','rb'))[1]]
    for g in REG:
        def ge(c,wil):
            p=f'ruw/bgt_{g}_{c}.json'
            return [shapely.transform(shapely.geometry.shape(f['g']),lambda a: np.c_[plan(g,a[:,0],a[:,1])]) for f in json.load(open(p)) if wil in json.dumps(f['p'])] if os.path.exists(p) else []
        V+=[q.buffer(4.2) for q in ge('spoor','')]+[q.buffer(1.0) for q in ge('kunstwerkdeel_vlak','perron')]+[q.buffer(1.0) for q in ge('overigbouwwerk','')]
    t=STRtree(V); P=shapely.points(np.array([q[1:3] for q in S['boom']],float)); weg_=set(t.query(P,predicate='within')[0].tolist()); n=len(S['boom']); S['boom']=[q for i,q in enumerate(S['boom']) if i not in weg_]; print('bomen van brug, spoor en perron',n-len(S['boom']))
# palen en bomen een stukje opzij als ze midden op het looppad staan
LP=cKDTree(np.concatenate([np.array([G.LineString(p).interpolate(v).coords[0] for v in np.arange(0,G.LineString(p).length,.4)]) for p in PAD])); vz=0; wgh=0
for t in ('lamp','boom'):
    u=[]
    for q in S[t]:
        p=np.array(q[1:3],float); d,i=LP.query(p); nodig=.42 if t=='lamp' else .50
        if d>=nodig: u.append(q); continue
        v=(p-LP.data[i])/max(d,.01) if d>.02 else np.array([1.,0]); ok=False
        for h in (0,3.14,1.57,-1.57,.8,-.8):
            r=np.array([v[0]*math.cos(h)-v[1]*math.sin(h),v[0]*math.sin(h)+v[1]*math.cos(h)]); n_=LP.data[i]+r*(nodig+.08)
            if LP.query(n_)[0]>=nodig-.02 and LN.query(n_)[0]>1.15 and ras(n_)[0]!=2: ok=True; break
        if ok: u.append((q[0],float(n_[0]),float(n_[1]),*q[3:])); vz+=1
        else: wgh+=1
    S[t]=u
na=len(S['auto']); S['auto']=[q for q in S['auto'] if min(LP.query([(q[1]+math.sin(q[3])*k,q[2]+math.cos(q[3])*k) for k in(-1.7,-.6,.6,1.7)])[0])>1.12]; print('verschoven',vz,'weg',wgh,'autos op de stoep weg',na-len(S['auto'])); _wegbomen()
pickle.dump(dict(S),open('uit/spul.pkl','wb'))
print('paden',len(PAD),'km %.1f'%(sum(np.hypot(*np.diff(p,axis=0).T).sum() for p in PAD)/1000),'dubbel weg',len(weg),el); pickle.dump((PAD,LK),open('uit/pad.pkl','wb')); np.save('uit/lopen.npy',np.concatenate([np.array([G.LineString(p).interpolate(v).coords[0] for v in np.arange(0,G.LineString(p).length,.5)]) for p in PAD]))
