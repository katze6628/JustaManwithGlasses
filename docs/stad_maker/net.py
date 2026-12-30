"""Rijnet: NWB-hartlijnen op de echte rijbanen, uitvalswegen naar een ringweg die alles verbindt. Uitvoer uit/net.pkl"""
import pickle,shapely,shapely.geometry as G,shapely.ops as O,re
from shapely.strtree import STRtree
from collections import defaultdict,Counter
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from scipy.ndimage import gaussian_filter1d,median_filter
from raster import C,teken
from basis import *
def plaats(s):      # straatnamen blijven echt, alleen de plaatsnamen niet
    import re; return re.sub(r'\b(Kampen|Zwolle|IJsselmuiden)\b',lambda m:{'Kampen':'Kampfen','Zwolle':'Bolle','IJsselmuiden':'Iesselmuden'}[m[1]],s)
def naam(s):
    for a,b in(('IJsselmuiden','Iesselmuden'),('IJssel','Iessel'),('Zwolle','Bolle'),('Zwolse','Bolse'),('Zwols','Bols'),('Kamper','Kampfer'),('Kampen','Kampfen')): s=s.replace(a,b)
    return s
E=[]; P={}      # P: knoop -> plek
for g in REG:
    L=pickle.load(open(f'uit/lagen_{g}.pkl','rb')); x0,z0,x1,z1=vlak(g); w=int((x1-x0)/C); h=int((z1-z0)/C)
    rb=sorted([q for q in L if q['r']==1 and q['s']!='parkeer'],key=lambda q:-q['g'].area); alle=sorted([q for q in L if not(q['r']==1 and q['s']!='parkeer') and q['n']==0],key=lambda q:-q['g'].area)
    RW=teken(sorted([(q['g'],0) for q in alle]+[(q['g'],1) for q in rb],key=lambda a:-a[0].area),x0,z0,w,h,0).copy(); RW[teken([(q['g'],1) for q in rb if q['n']>0],x0,z0,w,h,0)==1]=1      # rijbaan (zonder parkeervakken), dekken gaan voor
    np.save(f'uit/rw_{g}.npy',RW); rt=STRtree([q['g'] for q in rb]); rect=G.box(x0+2,z0+2,x1-2,z1-2)
    def op(p): i=np.clip(((p[:,0]-x0)/C).astype(int),0,w-1); j=np.clip(((p[:,1]-z0)/C).astype(int),0,h-1); return RW[j,i]
    af=Counter()
    for f in json.load(open(f'ruw/nwb_{g}.json')):
        p=f['p']; q=f['g']; ls=q['coordinates'] if q['type']=='LineString' else max(q['coordinates'],key=len); c=np.array(ls,float)[:,:2]; c=np.c_[plan(g,c[:,0],c[:,1])]; l=G.LineString(c)
        if p['rijrichtng']=='O' or p['bstCode'] in('FP','VP','VZ','BU','OVB'): af[p['bstCode']]+=1; continue
        k=l.intersection(rect)
        if k.is_empty: continue
        a,b=(g,p['jteIdBeg']),(g,p['jteIdEnd'])
        for k in ([k] if k.geom_type=='LineString' else [x for x in getattr(k,'geoms',[]) if x.geom_type=='LineString']):
            if k.length<1: continue
            kc=np.array(k.coords); aa=a if np.hypot(*(kc[0]-c[0]))<.5 else (g,'x',round(kc[0][0]),round(kc[0][1])); bb=b if np.hypot(*(kc[-1]-c[-1]))<.5 else (g,'x',round(kc[-1][0]),round(kc[-1][1])); n=max(2,int(k.length/2.0)+1); s=np.array([k.interpolate(v).coords[0] for v in np.linspace(0,k.length,n)])
            t=np.gradient(s,axis=0); t/=np.maximum(np.hypot(*t.T)[:,None],1e-6); nn=np.c_[-t[:,1],t[:,0]]      # rechts van de rijrichting (z naar zuid)
            o=op(s).mean()
            if o<.62 and k.length>8 and p['bstCode'] in('RB','HR','PAR','NRB','','AFR','OPR','DST','PST','GRB'):      # hartlijn ligt naast de baan: zoek hem opzij
                b_=max(((op(s+nn*v).mean()-abs(v)*.02,v) for v in(1,-1,2,-2,3,-3,4,-4,5,-5,6,-6)),key=lambda a:a[0])
                if b_[0]>.72: s=s+nn*b_[1]; o=1; af['opzij gelegd']+=1
            if o<.62: af['geen rijbaan']+=1; continue
            r=np.arange(0,9.01,.25); Rr=np.stack([op(s+nn*v) for v in r],1); Ll=np.stack([op(s-nn*v) for v in r],1); eind=lambda M: np.where((M==0).any(1),r[(M==0).argmax(1)],9.0)
            dr,dl=eind(Rr),eind(Ll); ok=(op(s)==1)&(dr+dl<14)
            # midden zoeken waar de hartlijn net naast de baan valt
            if ok.sum()>=2: idx=np.arange(n); dr=np.interp(idx,idx[ok],dr[ok]); dl=np.interp(idx,idx[ok],dl[ok])
            kr=min(n,9)|1; dr=median_filter(dr,kr); dl=median_filter(dl,kr); br=float(np.median(dr+dl)) if ok.sum()>=2 else 4.5; sh=np.clip((dr-dl)/2,-2.2,2.2)
            if kr>3: sh=gaussian_filter1d(sh,2.0)
            s2=s+nn*sh[:,None]; hw=Counter(rb[i]['m'] for i in rt.query(l) if rb[i]['g'].intersects(l)).most_common(1); hw=hw[0][0] if hw else 'asfalt'; niv=max([rb[i]['n'] for i in rt.query(k) if rb[i]['g'].intersection(k).length>.4*k.length] or [0])
            E.append(dict(a=aa,b=bb,p=s2,w=br,r={'B':0,'H':1,'T':-1}[p['rijrichtng']],n=plaats(p['sttNaam'] or ''),m=hw,frc=int(p['frc'] or 7),beh=p['wegbehsrt'],bst=p['bstCode'],niv=niv,g=g,L=k.length))
    print(g,'wegvakken',sum(e['g']==g for e in E),af.most_common(9),flush=True)
# T omdraaien
for e in E:
    if e['r']==-1: e['p']=e['p'][::-1]; e['a'],e['b']=e['b'],e['a']; e['r']=1
# straten die door een gebouw heen lopen vallen af voor het verkeer
from lagen import geo,deel
from obbs import blokken
pd=blokken(); RUIM=[]
for g in REG:
    t=STRtree(pd); nw=0
    for e in E:
        if e['g']!=g: continue
        l=G.LineString(e['p']).buffer(min(e['w']/2,e['w']/4+1.0) if e['r']==0 else 1.05,cap_style='flat')
        if any(pd[i].intersection(l).area>.15 for i in t.query(l)):
            if e['niv']>0 or e['frc']<=4: RUIM+=[[*map(float,pd[i].intersection(l).centroid.coords[0])] for i in t.query(l) if pd[i].intersection(l).area>.15]; continue
            e['geb']=1; nw+=1
    print(g,'door gebouwen',nw)
HOOFD=lambda e: e['niv']>0 or e['frc']<=4
FIX=json.load(open('uit/fix.json')) if os.path.exists('uit/fix.json') else dict(dood=[],weg=[])
if FIX['dood']:
    from scipy.spatial import cKDTree
    dp=cKDTree(np.array([q for f in FIX['dood'] for q in(f[:2],f[2:4],f[4:6])])); nw=0
    for e in E:
        m=e['p'][len(e['p'])//2]; q=G.LineString(e['p'])
        for i in dp.query_ball_point(m,max(12,e['L']/2+3)):
            if q.distance(G.Point(dp.data[i]))<1.0: e['geb']=1; nw+=1; break
    print('dood door de proef',nw)
def knopen():
    d=defaultdict(list)
    for i,e in enumerate(E): d[e['a']].append((i,0)); d[e['b']].append((i,1))
    return d
# ------------------------------------------------ ringweg, met uitvalswegen
RAND=130.0; Z_MID=2330.0; kx0,kz0,kx1,kz1=vlak('k'); zx0,zz0,zx1,zz1=vlak('z')
def bocht(p,r=60):
    u=[]; 
    for i,q in enumerate(p):
        if i in(0,len(p)-1): u.append(q); continue
        a=np.array(p[i-1],float);b=np.array(q,float);c=np.array(p[i+1],float); d1=(a-b)/np.hypot(*(a-b)); d2=(c-b)/np.hypot(*(c-b)); s=b+d1*r; e=b+d2*r
        for t in np.linspace(0,1,14): u.append(tuple((1-t)**2*s+2*t*(1-t)*b+t*t*e))
    return u
A=(kx0-RAND,Z_MID); B=(kx1+RAND,Z_MID); ringen={'Noorderring':bocht([A,(kx0-RAND,kz0-RAND),(kx1+RAND,kz0-RAND),B]),'Grensweg':[A,B],'Zuiderring':bocht([A,(zx0-RAND+0,Z_MID+60),(zx0-RAND,zz1+RAND),(zx1+RAND,zz1+RAND),(zx1+RAND,Z_MID+0),B])}
ringen['Zuiderring']=bocht([A,(zx0-RAND,zz1+RAND),(zx1+RAND,zz1+RAND),(zx1+RAND,Z_MID),B])
RL={k:G.LineString(v) for k,v in ringen.items()}; kn=knopen(); uit=[]
for k,l in kn.items():
    if len(l)!=1 or k[1]!='x': continue
    e=E[l[0][0]]; p=e['p'][0] if l[0][1]==0 else e['p'][-1]; q=e['p'][min(4,len(e['p'])-1)] if l[0][1]==0 else e['p'][max(-5,-len(e['p']))]; d=(p-q)/max(.1,np.hypot(*(p-q))); rang=e['frc']; uit.append((rang+(3 if e['w']<4.4 else 0),k,p,d,e))
uit.sort(key=lambda u:u[0]); gek=[]; op_ring=defaultdict(list)
for rg,k,p,d,e in uit:
    if e['w']<3.6: continue
    g=k[0]; x0,z0,x1,z1=vlak(g); zijde=min((('w',p[0]-x0),('o',x1-p[0]),('n',p[1]-z0),('z',z1-p[1])),key=lambda a:a[1])[0]; n={'w':(-1,0),'o':(1,0),'n':(0,-1),'z':(0,1)}[zijde]; n=np.array(n,float)
    # snijpunt van de verlengde weg met de ring
    doel=p+n*(RAND+2 if not (g=='k' and zijde=='z') and not (g=='z' and zijde=='n') else abs(Z_MID-p[1]))+np.clip(d@np.array([-n[1],n[0]]),-.6,.6)*60*np.array([-n[1],n[0]])
    rn=min(RL,key=lambda r:RL[r].distance(G.Point(doel))); u=RL[rn].project(G.Point(doel))
    fl='b' if e['r']==0 else 'u' if kn[k][0][1]==1 else 'i'
    if any(abs(u-v[0])<(10 if {fl,v[1]}=={'u','i'} else 130) for v in op_ring[rn]) or u<50 or u>RL[rn].length-50: continue
    q=np.array(RL[rn].interpolate(u).coords[0]); op_ring[rn].append((u,fl,('ring',rn,round(u,1)))); l=40; t=np.linspace(0,1,30)[:,None]; b=(1-t)**3*p+3*t*(1-t)**2*(p+d*l)+3*t*t*(1-t)*(q-n*l)+t**3*q
    uitw=kn[k][0][1]; r=0 if e['r']==0 else 1; eig=k; 
    if r==1 and uitw==0: b=b[::-1]; aa,bb=('ring',rn,round(u,1)),k
    else: aa,bb=k,('ring',rn,round(u,1))
    E.append(dict(a=aa,b=bb,p=b,w=max(5.4,min(7.0,e['w'])) if r==0 else 4.6,r=r,n=e['n'],m='asfalt',frc=5,beh='G',bst='',niv=0,g='r',L=G.LineString(b).length,syn=1))
for rn,l in RL.items():
    s=sorted(op_ring[rn]); pts=[(0,None,'A')]+s+[(l.length,None,'B')]
    for (u,_,a),(v,_,b) in zip(pts,pts[1:]):
        n=max(2,int((v-u)/4)); c=np.array([l.interpolate(t).coords[0] for t in np.linspace(u,v,n)]); E.append(dict(a=('ring',a) if isinstance(a,str) else a,b=('ring',b) if isinstance(b,str) else b,p=c,w=6.4,r=0,n=rn,m='asfalt',frc=4,beh='P',bst='',niv=0,g='r',L=v-u,syn=1))
print('uitvalswegen',len([e for e in E if e.get('syn')]),{k:len(v) for k,v in op_ring.items()})
# ------------------------------------------------ knopen met meer dan 4 armen splitsen, dan alleen wat rond te rijden is
kn=knopen(); nr=0
for k,l in list(kn.items()):
    while len(l)>4:
        # de twee armen die het dichtst bij elkaar liggen krijgen een eigen knoop een stukje verderop
        ri=[]; 
        for i,z in l: q=E[i]['p'] if z==0 else E[i]['p'][::-1]; v=q[min(3,len(q)-1)]-q[0]; ri.append(np.arctan2(v[1],v[0]))
        o=np.argsort(ri); d=[(np.angle(np.exp(1j*(ri[o[(m+1)%len(o)]]-ri[o[m]]))),m) for m in range(len(o))]; m=min(d)[1]; x,y=l[o[m]],l[o[(m+1)%len(o)]]; nr+=1; nk=('split',nr); c=E[x[0]]['p'][0 if x[1]==0 else -1]; r_=(ri[o[m]]+min(d)[0]/2); np_=c+np.array([np.cos(r_),np.sin(r_)])*9.0
        for i,z in(x,y): E[i]['a' if z==0 else 'b']=nk; q=E[i]['p'].copy(); q[0 if z==0 else -1]=np_; E[i]['p']=q
        E.append(dict(a=k,b=nk,p=np.linspace(c,np_,4),w=6.0,r=0,n=E[x[0]]['n'],m=E[x[0]]['m'],frc=5,beh='G',bst='',niv=0,g=E[x[0]]['g'],L=9.0)); l=[q for q in l if q not in(x,y)]+[(len(E)-1,0)]
print('gesplitst',nr)
def houd():
    kn=knopen(); ba=[]; idx={}
    for i,e in enumerate(E):
        if e.get('geb') or e['bst']=='BUS': continue
        for z in ((0,1) if e['r']==0 else (0,)): idx[(i,z)]=len(ba); ba.append((i,z))
    I=[];J=[]
    for (i,z),n in idx.items():
        e=E[i]; k=e['b'] if z==0 else e['a']
        for j,y in kn[k]:
            if j==i: continue
            if (j,y) in idx: I.append(n); J.append(idx[(j,y)])
    c=connected_components(coo_matrix((np.ones(len(I)),(I,J)),shape=(len(ba),)*2),directed=True,connection='strong')[1]; gr=Counter(c).most_common(1)[0][0]; return {b for b,q in zip(ba,c) if q==gr}
h=houd(); N_=[]
for i,e in enumerate(E):
    a,b=(i,0) in h,(i,1) in h
    if not a and not b: e['dood']=1; N_.append(e); continue
    if e['r']==0 and not(a and b):
        if b: e['p']=e['p'][::-1]; e['a'],e['b']=e['b'],e['a']
        e['r']=1; e['half']=1
    N_.append(e)
leef=[e for e in N_ if not e.get('dood')]; print('rijdbaar',len(leef),'van',len(N_),'km %.1f'%(sum(e['L'] for e in leef)/1000),'half',sum(1 for e in leef if e.get('half')),Counter(e['g'] for e in leef))
# knoop met twee armen en dezelfde straat: samenvoegen
E=leef
while True:
    kn=knopen(); weg=set(); kl=0
    for k,l in kn.items():
        if len(l)!=2: continue
        (i,x),(j,y)=l
        if i==j or i in weg or j in weg: continue
        e,f=E[i],E[j]
        if e['n']!=f['n'] or (e['r']!=f['r']) or abs(e['w']-f['w'])>1.6 or e['g']!=f['g'] or e['niv']!=f['niv']: continue
        if e['r']==1 and x==y: continue
        if e['r']==1 and x==0: i,j,e,f,x,y=j,i,f,e,y,x      # e komt aan, f gaat weg
        p=e['p'] if x==1 else e['p'][::-1]; q=f['p'] if y==0 else f['p'][::-1]; a=e['a'] if x==1 else e['b']; b=f['b'] if y==0 else f['a']
        if a==b: continue
        m=(p[-1]+q[0])/2; p=np.vstack([p[:-1],[m],q[1:]]); L_=e['L']+f['L']; e.update(p=p,a=a,b=b,w=(e['w']*e['L']+f['w']*f['L'])/L_,L=L_,frc=min(e['frc'],f['frc'])); weg|={i,j}; f['dood']=1; kl+=1; weg.add(j)
    E=[e for e in E if not e.get('dood')]
    if not kl: break
kn=knopen(); print('na samenvoegen',len(E),'knopen',len(kn),Counter(len(l) for l in kn.values()))
# knooppunt = gemiddelde van de einden; de einden vloeien daarheen
KN={k:i for i,k in enumerate(kn)}; PL=[None]*len(KN)
for k,l in kn.items(): PL[KN[k]]=np.mean([E[i]['p'][0 if z==0 else -1] for i,z in l],0)
for e in E:
    p=e['p'].copy(); s=np.r_[0,np.cumsum(np.hypot(*np.diff(p,axis=0).T))]; T=max(s[-1],.01); da=PL[KN[e['a']]]-p[0]; db=PL[KN[e['b']]]-p[-1]; f=np.clip(1-s/min(14,T/2+.01),0,1)[:,None]; g_=np.clip(1-(T-s)/min(14,T/2+.01),0,1)[:,None]; p=p+da*f+db*g_
    q=G.LineString(p).simplify(.06); n=max(2,int(q.length/3.0)+1); e['p']=np.array([q.interpolate(v).coords[0] for v in np.linspace(0,q.length,n)]); e['L']=q.length; e['a']=KN[e['a']]; e['b']=KN[e['b']]
pickle.dump(dict(E=E,kn=np.array(PL),dood=[e for e in N_ if e.get('dood')],ring=ringen),open('uit/net.pkl','wb')); print('namen',len({e['n'] for e in E}),Counter(e['bst'] for e in E).most_common(12), 'breedte',np.percentile([e['w'] for e in E],[5,25,50,75,95]))
