"""Gebouwen: van 3D-BAG-model naar gevels met gaten, daken, ramen/deuren, goten, botsdozen en een simpel verte-model. Uitvoer uit/huis_<g>.pkl: vak -> dict"""
import pickle,shapely,shapely.geometry as G,shapely.ops as O,math,sys,hashlib,time
import mapbox_earcut as ear
from shapely.strtree import STRtree
from collections import defaultdict,Counter
from multiprocessing import Pool
from lagen import geo,lees,deel
from basis import *
def zaad(*a): return int.from_bytes(hashlib.md5(repr(a).encode()).digest()[:4],'little')
# kleurenpartijen (lineair), per tijd
OUD=[(.33,.150,.095),(.25,.12,.085),(.30,.17,.12),(.36,.20,.13),(.20,.13,.11),(.40,.21,.14)]; STUC=[(.62,.60,.54),(.55,.52,.45),(.66,.64,.60),(.50,.46,.36),(.42,.44,.42)]
DERTIG=[(.30,.125,.075),(.36,.15,.09),(.27,.115,.08),(.33,.17,.10)]; ZEVENTIG=[(.40,.30,.20),(.46,.38,.27),(.34,.20,.13),(.30,.24,.19),(.44,.33,.24),(.26,.17,.13)]; NIEUW=[(.36,.17,.11),(.24,.20,.18),(.42,.30,.22),(.17,.14,.13),(.50,.44,.36),(.33,.13,.09)]
METAAL=[(.42,.44,.45),(.16,.24,.33),(.55,.54,.50),(.25,.30,.27),(.62,.62,.60),(.30,.31,.33),(.36,.09,.07)]
PANR=[(.27,.095,.055),(.31,.115,.065),(.24,.10,.07)]; PANZ=[(.050,.052,.058),(.075,.072,.070),(.10,.085,.075)]
KOZ=[(.80,.79,.75),(.76,.72,.60),(.060,.065,.072),(.82,.82,.80),(.12,.20,.15),(.20,.10,.06)]
DEUR=[(.035,.09,.055),(.03,.06,.14),(.20,.03,.025),(.05,.05,.055),(.16,.075,.03),(.62,.60,.55),(.03,.12,.13),(.28,.20,.09)]
def tijd(j): return 'oud' if j<1905 else '30' if j<1946 else '70' if j<1989 else 'nieuw'
def tri(q):
    q=G.polygon.orient(q); rs=[np.array(r.coords)[:-1] for r in [q.exterior]+list(q.interiors)]; v=np.concatenate(rs)[:,:2]; I=ear.triangulate_float64(v,np.cumsum([len(r) for r in rs]).astype(np.uint32)).reshape(-1,3); return v,I
def init(g_):
    global g,GEB,PD,PT,PG,RW,H_,x0,z0,ADR,IDX,X1_,Z1_
    g=g_; GEB=pickle.load(open(f'ruw/geb_{g}.pkl','rb')); H_=Rooster(np.load('uit/H2.npy',mmap_mode='r'),GX0,GZ0,STAP); x0,z0,X1_,Z1_=vlak(g); RW=np.load('uit/R.npy',mmap_mode='r')
    PD=[]; 
    for f in json.load(open(f'ruw/pand_{g}.json')):
        p=f['p']; s=p.get('status','')
        if not(s.startswith('Pand in') or 'erbouwing' in s): continue
        q=geo(g,f['g']); q=max(deel(q),key=lambda a:a.area) if deel(q) else None
        if q is not None and q.area>3: PD.append((p['identificatie'],p,q))
    PG=[q for _,_,q in PD]; PT=STRtree(PG); IDX={p[0]:i for i,p in enumerate(PD)}
    # adressen per pand
    ADR=defaultdict(list)
    for f in json.load(open(f'ruw/vbo_{g}.json')):
        p=f['p']; 
        for i in str(p['pandidentificatie']).split(','): ADR[i.strip()].append((p['gebruiksdoel'] or '',p['openbare_ruimte'],p['huisnummer']))
def richt(t,n,q,y0):
    """de bron geeft niet betrouwbaar aan wat buiten is: zelf bepalen met de voetafdruk en de dakhoogte"""
    n=n.copy(); t=t.copy(); vl=np.abs(n[:,1])>.2; f=vl&(n[:,1]<0); n[f]*=-1; t[f]=t[f][:,::-1]; vloer=vl&(t[:,:,1].max(1)<y0+.12); t,n,vl=t[~vloer],n[~vloer],vl[~vloer]
    d=t[vl]; a,b,c=d[:,0][:,[0,2]],d[:,1][:,[0,2]],d[:,2][:,[0,2]]; dt=(b[:,0]-a[:,0])*(c[:,1]-a[:,1])-(b[:,1]-a[:,1])*(c[:,0]-a[:,0]); dt=np.where(np.abs(dt)<1e-9,1e-9,dt)
    w=np.flatnonzero(~vl)
    if not len(w) or not len(d): return t,n
    m=t[w].mean(1); h=n[w][:,[0,2]]; h=h/np.maximum(np.hypot(*h.T)[:,None],1e-6); bi=[]
    for s in(1,-1):
        p=m[:,[0,2]]+h*.14*s; in_=shapely.contains_xy(q,p[:,0],p[:,1]); dy=p[:,None,1]-a[None,:,1]; dx=p[:,None,0]-a[None,:,0]
        v=(dx*(c[:,1]-a[:,1])-dy*(c[:,0]-a[:,0]))/dt; u=((b[:,0]-a[:,0])*dy-(b[:,1]-a[:,1])*dx)/dt; ok=(v>-.02)&(u>-.02)&(v+u<1.02); y=d[:,0,1]+v*(d[:,1,1]-d[:,0,1])+u*(d[:,2,1]-d[:,0,1]); top=np.where(ok,y,-99).max(1); bi.append(in_&(top>m[:,1]+.02))
    om=bi[0]&~bi[1]; n[w[om]]*=-1; t[w[om]]=t[w[om]][:,::-1]; return t,n
def model(i):
    """driehoeken in plan: (n,3,3) met y omhoog"""
    id_,p,q=PD[i]; r=GEB.get(id_)
    if r:
        T=[]
        for l,v,J in r['l']: x,z=plan(g,v[:,0],v[:,1]); T.append(np.stack([x,v[:,2],z],1)[J])
        t=np.concatenate(T); a=t[:,1]-t[:,0]; b=t[:,2]-t[:,0]; n=np.cross(a,b); l=np.linalg.norm(n,axis=1); ok=l>1e-4; t=t[ok]; n=n[ok]/l[ok][:,None]; y0=t[:,:,1].min(); 
        if t[:,:,1].max()-y0>1.5: return *richt(t,n,q,float(y0)),float(y0)
    # geen model: recht omhoog trekken
    c=np.array(q.exterior.coords)[:-1]; y0=float(np.min(H_(c[:,0],c[:,1]))); h=3.0 if q.area<40 else 6.0; T=[];N_=[]; c2=np.array(G.polygon.orient(q).exterior.coords)
    for a,b in zip(c2[:-1],c2[1:]):
        d=b-a; L=np.hypot(*d)
        if L<.05: continue
        n=np.array([d[1],0,-d[0]])/L; A=[a[0],y0,a[1]];B=[b[0],y0,b[1]];C_=[b[0],y0+h,b[1]];D=[a[0],y0+h,a[1]]; T+=[[A,B,C_],[A,C_,D]]; N_+=[n,n]
    v,I=tri(q)
    for k in I: T.append([[v[j][0],y0+h,v[j][1]] for j in k]); N_.append([0,1,0])
    return np.array(T),np.array(N_,float),y0
_dak={}
def dakhoogte(i,P):
    """hoogte van het dak van pand i op punten P (x,z); -99 als er niets is"""
    if i not in _dak:
        t,n,y0=model(i); m=n[:,1]>.2; t=t[m]; _dak[i]=(t[:,:,[0,2]],t[:,:,1],y0)
        if len(_dak)>4000: _dak.pop(next(iter(_dak)))
    t,y,y0=_dak[i]; u=np.full(len(P),-99.)
    if not len(t): return u
    a,b,c=t[:,0],t[:,1],t[:,2]; d=(b[:,0]-a[:,0])*(c[:,1]-a[:,1])-(b[:,1]-a[:,1])*(c[:,0]-a[:,0]); d=np.where(np.abs(d)<1e-9,1e-9,d)
    for k,p in enumerate(P):
        v=((p[0]-a[:,0])*(c[:,1]-a[:,1])-(p[1]-a[:,1])*(c[:,0]-a[:,0]))/d; w=((b[:,0]-a[:,0])*(p[1]-a[:,1])-(b[:,1]-a[:,1])*(p[0]-a[:,0]))/d; m=(v>-.05)&(w>-.05)&(v+w<1.05)
        if m.any(): u[k]=(y[:,0]+v*(y[:,1]-y[:,0])+w*(y[:,2]-y[:,0]))[m].max()
    return u
def weg_af(o,n,L=26):
    """afstand vanaf de gevel tot openbare weg of stoep, recht vooruit; 99 als er iets tussen staat"""
    for d in np.arange(.75,L,.5):
        p=o+n*d; i=int((p[0]-GX0)*2); j=int((p[1]-GZ0)*2)
        if not(0<=i<RW.shape[1] and 0<=j<RW.shape[0]): return 99
        k=RW[j,i]
        if k in(1,3,4): return d
        if k==2: return 60+d
    return 99
def dozen(q):
    """voetafdruk opdelen in gedraaide rechthoeken"""
    q=q.simplify(.12); r=q.minimum_rotated_rectangle
    if r.geom_type!='Polygon': return []
    c=np.array(r.exterior.coords)[:4]; a,b=c[1]-c[0],c[3]-c[0]; la,lb=np.hypot(*a),np.hypot(*b)
    if la<lb: a,b,la,lb=b,a,lb,la
    u=a/la; w=np.array([-u[1],u[0]]); m=c.mean(0)
    if q.area/r.area>.93 or q.area<12: return [(m[0],m[1],u[0],u[1],la/2,lb/2)]
    e=np.array(q.exterior.coords)[:-1]; d1=(e-m)@u; xs=np.unique(np.round(d1,1)); 
    if len(xs)>40: xs=np.linspace(xs[0],xs[-1],40)
    uit=[]
    for s0,s1 in zip(xs[:-1],xs[1:]):
        if s1-s0<.15: continue
        A=m+u*s0; B=m+u*s1; st=G.Polygon([A-w*200,B-w*200,B+w*200,A+w*200]).intersection(q)
        for k in deel(st):
            if k.area<.15: continue
            t=(np.array(k.exterior.coords)-m)@w; f=k.area/(s1-s0); y0,y1=t.min(),t.max(); 
            if f<(y1-y0)*.97: v=(y0+y1)/2; y0,y1=v-f/2-.05*(y1-y0-f),v+f/2+.05*(y1-y0-f)
            if uit and abs(uit[-1][1]-s0)<.05 and abs(uit[-1][2]-y0)<.12 and abs(uit[-1][3]-y1)<.12: uit[-1][1]=s1
            else: uit.append([s0,s1,y0,y1])
    return [(*(m+u*(a+b)/2+w*(c_+d)/2),u[0],u[1],(b-a)/2,(d-c_)/2) for a,b,c_,d in uit]
KERK={'0193100000042358','0193100000042359','0193100000017814'}      # de Broerenkerk is een boekwinkel, maar blijft een kerk
def verwerk(i):
    id_,p,q=PD[i]; c=q.centroid
    if not(x0<c.x<X1_ and z0<c.y<Z1_): return None
    t,n,y0=model(i); jr=int(p.get('bouwjaar') or 1970); tw=tijd(jr); ad=ADR.get(id_,[]); doel=(p.get('gebruiksdoel') or '')+','+','.join(a[0] for a in ad); na=len(ad); opp=q.area; yt=t[:,:,1].max(); hoog=yt-y0
    rz=np.random.default_rng(zaad(id_)); blokz=zaad(jr,round(c.x/260),round(c.y/260)) if tw!='oud' else zaad(id_); rb=np.random.default_rng(blokz)
    woon='woon' in doel; winkel='winkel' in doel or 'bijeenkomst' in doel and opp<400 and tw=='oud'; ind='industrie' in doel or (na==0 and opp>120); kerk=('bijeenkomst' in doel and hoog>13 and jr<1965 and opp>250 and ('winkel' not in doel and 'kantoor' not in doel or id_ in KERK)); klein=na==0 and opp<60; kantoor=not woon and not ind and na>0; flat=woon and na>=6 and hoog>8.5
    soort='kerk' if kerk else 'schuur' if klein else 'flat' if flat else 'woon' if woon else 'loods' if ind else 'kantoor' if kantoor else 'schuur'
    # kleuren
    wt=0
    if soort=='loods' and jr>1965: kl=METAAL[rb.integers(len(METAAL))]; wt=2
    elif soort=='schuur' and na==0: kl=(.10,.085,.07) if rb.random()<.45 and jr>1945 else {'oud':OUD,'30':DERTIG,'70':ZEVENTIG,'nieuw':NIEUW}[tw][rb.integers(4)]; wt=3 if kl[0]==.10 else 0
    elif tw=='oud': 
        if rz.random()<.24 and soort!='kerk': kl=STUC[rz.integers(len(STUC))]; wt=1
        else: kl=OUD[rz.integers(len(OUD))]
    else: 
        l={'30':DERTIG,'70':ZEVENTIG,'nieuw':NIEUW}[tw]; kl=l[rb.integers(len(l))]
        if rb.random()<(.12 if tw=='nieuw' else .03): kl=STUC[rb.integers(3)]; wt=1
    kl=tuple(np.array(kl)*(1+rz.normal()*.02)); r_=rz.random() if tw=='oud' else rb.random(); pan=(PANR if r_<(.62 if tw in('oud','30') else .30 if tw=='70' else .18) else PANZ)[int(rb.integers(3))]; koz=KOZ[[0,1,4,3][rz.integers(4)]] if tw=='oud' else KOZ[{'30':[0,1,0],'70':[0,3,5],'nieuw':[2,3,2]}[tw][rb.integers(3)]]; dk=DEUR[(rz if tw=='oud' else rb).integers(len(DEUR))]
    if rz.random()<.25: dk=DEUR[rz.integers(len(DEUR))]
    uit=dict(muur2=[],R=[],kl=kl,wt=wt,pan=pan,koz=koz,dk=dk,z=float(rz.random()),id=id_,soort=soort,y0=y0,yt=float(yt),jr=jr,c=(c.x,c.y),dak=[],doel=doel[:40],front=None)
    # daken en ondersteboven vlakken
    dk_=(n[:,1]>.25); uit['dak']=(t[dk_].astype(np.float32),n[dk_].astype(np.float32)); helling=np.degrees(np.arccos(np.clip(n[dk_][:,1],0,1))); ar=np.linalg.norm(np.cross(t[dk_][:,1]-t[dk_][:,0],t[dk_][:,2]-t[dk_][:,0]),axis=1); schuin=bool(ar[helling>15].sum()>.4*ar.sum()); uit['schuin']=schuin
    # muren per vlak
    w=np.abs(n[:,1])<=.25; nul=np.array([c.x,c.y]); tw_,nw=t[w]-np.array([c.x,0,c.y]),n[w]; o_ar=np.linalg.norm(np.cross(tw_[:,1]-tw_[:,0],tw_[:,2]-tw_[:,0]),axis=1); vo_=np.argsort(-o_ar); tw_,nw=tw_[vo_],nw[vo_]; ho=np.degrees(np.arctan2(nw[:,2],nw[:,0])); gr={}
    for k in range(len(tw_)):
        m=nw[k,[0,2]]; m=m/np.hypot(*m); d=float(tw_[k][:,[0,2]].mean(0)@m)
        for key in gr:
            if gr[key][0]@m>.9985 and abs(key[1]-d)<.09 or gr[key][0]@m>.985 and o_ar[k]<1.5 and np.abs(tw_[k][:,[0,2]]@gr[key][0]-key[1]).max()<.06: gr[key][1].append(k); break
        else: gr[(len(gr),d)]=[m,[k]]
    muren=[]
    for (_,d),(m,ks) in gr.items():
        u=np.array([m[1],-m[0]]); ps=[]
        for k in ks:
            a=tw_[k]; s=a[:,[0,2]]@u; po=G.Polygon(np.c_[s,a[:,1]])
            if po.area>.002: ps.append(po if po.is_valid else po.buffer(0))
        if not ps: continue
        try: W=O.unary_union([a.buffer(.004,join_style='mitre') for a in ps]).buffer(-.004,join_style='mitre')
        except Exception: W=shapely.make_valid(shapely.set_precision(O.unary_union([shapely.set_precision(a.buffer(0),.01) for a in ps],grid_size=.01),.01))
        for po in deel(W):
            if po.area<.12: continue
            po=po if po.is_valid else max(deel(po.buffer(0)),key=lambda a:a.area); b=po.bounds; o=nul+m*d; po=po.simplify(.02)
            # voet doortrekken tot onder de grond
            if b[1]<y0+.35:
                e=np.array(po.exterior.coords); lo=e[:,1]<y0+.35; s_=e[lo][:,0]; po=shapely.union(po,G.box(s_.min(),y0-.9,s_.max(),y0+.05),grid_size=.005) if len(s_) and s_.max()-s_.min()>.05 else po; po=max(deel(po),key=lambda a:a.area)
            muren.append(dict(m=m,u=u,o=o,p=po,b=b))
    # zichtbaar deel: wat niet achter de buren zit
    zicht=[]
    for M in muren:
        s0,yy0,s1,yy1=M['b']; k=max(2,int((s1-s0)/.8)+1); ss=np.linspace(s0+.12,s1-.12,k) if s1-s0>.4 else np.array([(s0+s1)/2]); P=M['o']+M['u']*ss[:,None]+M['m']*.32; hi=np.full(len(ss),-99.)
        pi,gi=PT.query(shapely.points(P),predicate='within')
        for j in set(gi):
            mm=pi[gi==j]
            if j==i: continue      # elk vlak van het model is een buitenmuur, ook onder een overstek of achter een balkon
            h=dakhoogte(j,P[mm]); hi[mm]=np.maximum(hi[mm],h)
        M['hi']=hi; M['ss']=ss; bo=[]; ds=(ss[1]-ss[0])/2 if len(ss)>1 else (s1-s0)/2+.2
        for a,h in zip(ss,hi):
            if h>y0+.8: bo.append(G.box(a-ds-(.3 if a==ss[0] else 0),y0-3,a+ds+(.3 if a==ss[-1] else 0),h-.06))
        v=shapely.difference(M['p'],shapely.union_all(bo,grid_size=.005),grid_size=.005) if bo else M['p']
        for z in deel(v):
            if z.area>.10: zicht.append(dict(M,p=z,b=z.bounds,vrij=not bo))
    # voorkant
    grond=[M for M in zicht if M['b'][1]<y0+.5 and M['b'][2]-M['b'][0]>2.0 and M['b'][3]-y0>2.0]
    for M in grond:
        s0,_,s1,_=M['b']; f=[weg_af(M['o']+M['u']*(s0+(s1-s0)*a),M['m']) for a in(.2,.5,.8)]; M['af']=min(f)+.25*sorted(f)[1]
    front=min(grond,key=lambda M:M['af']-min(4,(M['b'][2]-M['b'][0])*.25),default=None)
    if front is not None: uit['front']=(*(front['o']+front['u']*(front['b'][0]+front['b'][2])/2),*front['m'],float(front['af']),float(front['b'][2]-front['b'][0]))
    HV={'oud':3.15,'30':2.95,'70':2.75,'nieuw':2.9}[tw]; deuren=0; ndeur=max(1,min(na,12)) if soort in('woon','flat') else 1
    if soort=='kerk': HV=9
    def raam(M,ty,s,y,b,h,ben,fl=0,kl_=None): return (ty,s,y,b,h,ben,fl,kl_)
    for M in zicht:
        W=M['p']; s0,b0,s1,b1=M['b']; br=s1-s0; R=[]; is_grond=b0<y0+.5; voor=M is front; af=M.get('af',99); aan=voor or af<14
        e=np.array(W.exterior.coords); 
        # goothoogte van deze muur: laagste punt van de bovenrand
        cs=[]; 
        for s in np.linspace(s0+.25,s1-.25,7) if br>.7 else []:
            k=W.intersection(G.LineString([(s,b0-1),(s,b1+1)])); 
            if not k.is_empty: cs.append(k.bounds[3])
        top=min(cs) if cs else b1; hg=top-y0
        if is_grond and br>1.3 and hg>1.9:
            if soort=='kerk':
                k=max(1,int(br/4.6)); hh=min(hg-3.2,9.0)
                if hh>1.8:
                    for a in range(k): R.append((10,s0+(a+.5)*br/k,y0+2.2+hh/2,min(1.9,br/k*.42),hh,0,0))
                if voor: R=[r for r in R if abs(r[1]-(s0+s1)/2)>2]; R.append((5,(s0+s1)/2,y0+1.6,2.2,3.2,1,1))
            elif soort=='schuur':
                if br>2.2 and (voor or br>3.5) : 
                    if opp>13 and br>2.7 and voor: R.append((8,(s0+s1)/2,y0+1.08,min(2.5,br-.4),2.12,1,0))
                    elif voor: R.append((5,s0+.75,y0+1.03,.9,2.05,1,2))
            elif soort=='loods':
                k=max(1,int(br/6.0))
                for a in range(k):
                    m_=s0+(a+.5)*br/k; z=rz.random()
                    if (voor or af<20) and z<.42 and hg>3.6 and br/k>4: R.append((9,m_,y0+min(4.2,hg-.6)/2,3.6,min(4.2,hg-.6),1,0))
                    elif (voor or af<20) and z<.62: R.append((5,m_-1.2,y0+1.05,1.0,2.1,1,3)); R.append((11,m_+.9,y0+1.7,2.4,1.2,1,0))
                    elif hg>4.4 and z<.86: R.append((11,m_,y0+hg-1.3,min(3.6,br/k-.8),.9,0,0))
            else:
                nv=max(1,int(round(hg/HV))); vh=hg/nv
                if vh<2.35 and nv>1: nv-=1; vh=hg/nv
                puur=winkel and aan and (voor or af<6) and soort!='flat'
                if soort=='flat' or soort=='kantoor':
                    bay=3.4 if soort=='flat' else 2.9; k=max(1,int((br-.4)/bay)); st=(br-.4)/k
                    for v in range(nv):
                        for a in range(k):
                            m_=s0+.2+(a+.5)*st; y_=y0+v*vh; ben=1 if v==0 else 0
                            if v==0 and puur: R.append((7,m_,y_+1.45,st-.35,2.6,1,0)); continue
                            if v==0 and aan and a%4==1: R.append((5,m_,y_+1.12,1.5,2.24,1,3)); deuren+=1; continue
                            if soort=='kantoor': R.append((11 if tw!='oud' else 4,m_,y_+vh*.52,min(st-.5,2.3) if tw!='oud' else 1.2,min(1.55,vh-1.1),ben,0))
                            elif br>7 and (a%2==0) : R.append((6,m_,y_+1.2,min(2.2,st-.4),2.2,ben,1))      # met balkon
                            else: R.append((1,m_,y_+vh*.53,min(1.9,st-.5),1.45,ben,0))
                else:
                    for v in range(nv):
                        y_=y0+v*vh
                        if v==0:
                            if puur and br>2.6:
                                b_=br-.5; dz=1 if br>3.6 else 0; R.append((7,s0+.25+(b_-1.15*dz)/2,y_+min(1.5,vh*.5),b_-1.15*dz-.1,min(2.75,vh-.45),1,0)); deuren+=1
                                if dz: R.append((5,s1-.25-.5,y_+min(1.5,vh*.5),1.0,min(2.75,vh-.45),1,3))
                                continue
                            if voor or (not aan and M is not front and grond and af>14 and br>3.2 and M['vrij']):
                                nd=(max(1,min(ndeur,int(br/2.4))) if voor else 1); st=br/nd
                                for a in range(nd):
                                    l=s0+a*st; sp=((zaad(id_)//7)%2 if tw=='oud' else a%2 if nd>1 else blokz%2); db=.98 if tw!='oud' else 1.05; dh=min(2.35 if tw!='oud' else 2.75,vh-.3)
                                    if st<1.7: R.append((5,l+st/2,y_+dh/2,db,dh,1,0)); continue
                                    x=l+.38+db/2 if not sp else l+st-.38-db/2
                                    if voor: R.append((5,x,y_+dh/2,db,dh,1,0)); deuren+=1
                                    else: R.append((6,x+(.45 if not sp else -.45),y_+1.12,1.9 if st>4.2 else .95,2.2,1,0))
                                    a0,a1=(x+db/2+.35+(0 if voor else .9),l+st-.35) if not sp else (l+.35,x-db/2-.35-(0 if voor else .9)); vr=a1-a0
                                    if vr<.7: continue
                                    if tw=='oud':
                                        k=max(1,int(vr/1.75)); 
                                        for j in range(k): R.append((3 if blokz%3 else 4,a0+(j+.5)*vr/k,y_+.72+min(1.95,vh-1.15)/2,min(1.12,vr/k-.3),min(1.95,vh-1.15),1,0))
                                    elif tw=='30': b_=min(2.5,vr); R.append((2 if b_>1.7 else 1,(a0+a1)/2,y_+1.45,b_,1.55,1,0))
                                    elif tw=='70': b_=min(3.0,vr); R.append((1 if b_>1.6 else 0,(a0+a1)/2,y_+1.40,b_,1.75,1,0))
                                    else: b_=min(2.4,vr); R.append((1 if b_>1.5 else 0,(a0+a1)/2,y_+1.32,b_,2.0,1,0))
                            else:
                                k=int((br-1.2)/4.5); 
                                for a in range(k): 
                                    if rz.random()<.6: R.append((0,s0+.6+(a+.5)*(br-1.2)/k,y_+1.6,.95,1.2,1,0))
                        else:
                            if not voor and M['vrij'] and not aan and af<=14 and br<4: continue
                            zij=not voor and br>5.5 and not(af>14 and grond and M['m']@front['m']<-.7) if front is not None else True
                            k=max(1,int((br-.5)/(1.8 if tw=='oud' else 2.45))) if not zij else int((br-1)/4.6); st=(br-.5)/max(k,1)
                            for a in range(k):
                                m_=s0+.25+(a+.5)*st; 
                                if zij and rz.random()<.35: continue
                                ty,b_,h_={'oud':(3,1.08,1.75),'30':(1,1.35,1.35),'70':(1,1.75,1.25),'nieuw':(0,1.05,1.55)}[tw]; b_=min(b_,st-.35); h_=min(h_,vh-1.05)
                                if b_>.45 and h_>.6: R.append((ty if b_>1.1 or ty!=1 else 0,m_,y_+vh-.42-h_/2-(.15 if tw=='oud' else .1),b_,h_,0,0))
                # raam in de topgevel
                if b1-top>2.1 and br>3.0 and soort!='kantoor': R.append(({'oud':3,'30':1,'70':1,'nieuw':0}[tw],(s0+s1)/2,top+1.05,min(1.2,br*.25),1.25,0,0))
        elif not is_grond and soort in('woon','flat') and .75<b1-b0<2.6 and br>.9 and M['b'][1]>y0+2.3:      # dakkapel of hoger stuk
            R.append((2 if br>2.4 else 1 if br>1.4 else 0,(s0+s1)/2,(b0+b1)/2,br-.22,b1-b0-.24,0,9))
        elif not is_grond and br>1.8 and b1-b0>2.3 and soort in('woon','flat','kantoor'):
            nv=max(1,int(round((top-b0)/2.9))); k=max(1,int((br-.4)/2.6)); vh=(top-b0)/nv
            for v in range(nv):
                for a in range(k): R.append((1 if tw!='oud' else 3,s0+.2+(a+.5)*(br-.4)/k,b0+v*vh+vh*.52,min(1.5,(br-.4)/k-.4),min(1.45,vh-1.0),0,0))
        # gaten: alleen waar het raam echt in de muur past
        goed=[]; gat=[]; WB=W.buffer(-.07,join_style='mitre'); shapely.prepare(WB)
        for r in R:
            ty,s,y,b,h=r[:5]; dr=ty in(5,6,7,8,9) and r[6]!=1 or ty in(5,8,9); q_=G.box(s-b/2,y-h/2,s+b/2,y+h/2)
            if ty==10: q_=G.Polygon([(s-b/2,y-h/2),(s+b/2,y-h/2)]+[(s+b/2*c_,y+h/2-b*.9+b*.9*s_) for c_,s_ in((1,0),(.93,.38),(.72,.70),(.40,.92),(0,1),(-.40,.92),(-.72,.70),(-.93,.38),(-1,0))])
            if b<.4 or h<.5 or not WB.contains(q_) or any(q_.distance(x)<.10 for x in gat): continue
            gat.append(q_); goed.append(r); uit['R'].append((ty,s,y,b,h,r[5],r[6]))
        Ws=W.simplify(.03); Ws=Ws if Ws.is_valid and Ws.geom_type=='Polygon' and Ws.area>.05 else W; o_=M['o']+M['u']*s0; li=[]
        # goten, daklijsten en windveren langs de bovenrand
        if W.area>1.0:
            for a,b_ in zip(e[:-1],e[1:]):
                L=np.hypot(*(b_-a)); 
                if L<.6 or min(a[1],b_[1])<y0+1.9: continue
                hor=abs(b_[1]-a[1])<.05*L; mid=(a+b_)/2
                if W.contains(G.Point(mid[0],mid[1]+.03)) or abs(b_[0]-a[0])<.3*L: continue      # geen bovenrand
                if len(M['hi']) and M['hi'][np.argmin(np.abs(M['ss']-mid[0]))]>mid[1]-.2: continue
                if not hor and tw=='oud': continue
                li.append((a[0]-s0,a[1],b_[0]-s0,b_[1],(0 if schuin else 1) if hor else 2))
        uit['muur2'].append((float(o_[0]),float(o_[1]),math.atan2(M['m'][0],M['m'][1]),np.array(G.polygon.orient(Ws).exterior.coords)[:-1]-np.array([s0,0]),[(r[0],r[1]-s0,*r[2:7]) for r in goed],li))
    uit['obb']=[(*d,y0,float(yt)) for d in dozen(q)]; uit['pol']=np.array(q.exterior.coords)[:,:2]
    # schoorsteen op de nok
    if soort=='woon' and schuin and jr<1995 and rz.random()<.75:
        a=uit['dak'][0].reshape(-1,3); k=a[:,1].argmax(); m_=a[np.abs(a[:,1]-a[k,1])<.15]; s=m_[rz.integers(len(m_))]*.75+m_.mean(0)*.25; uit['sch']=(float(s[0]),float(s[1]),float(s[2]),math.atan2(*(front['m'] if front is not None else (0,1))))
    return uit
def veilig(i):
    try: return verwerk(i)
    except Exception as e: return ('fout',i,repr(e)[:200])
if __name__=='__main__':
    for g_ in sys.argv[1:]:
        t0=time.time(); init(g_); 
        with Pool(2,initializer=init,initargs=(g_,)) as po: U=[]; [U.append(u) for u in po.imap_unordered(veilig,range(len(PD)),chunksize=100)]
        f=[u for u in U if isinstance(u,tuple)]; U=[u for u in U if isinstance(u,dict)]; print(g_,'huizen',len(U),'fouten',len(f),f[:3],'%.0fs'%(time.time()-t0),Counter(u['soort'] for u in U)); print('ramen',sum(len(u['R']) for u in U),Counter(r[0] for u in U for r in u['R']),'muurpunten',sum(len(m[3]) for u in U for m in u['muur2']),'lijsten',sum(len(m[5]) for u in U for m in u['muur2']),'dozen',sum(len(u['obb']) for u in U),'dakdriehoeken',sum(len(u['dak'][0]) for u in U)); pickle.dump(U,open(f'uit/huis_{g_}.pkl','wb'),protocol=5)
