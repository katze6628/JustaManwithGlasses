"""Alles per vak van 60 x 120 m in het spelformaat zetten. Uitvoer uit/v/<kx>_<kz>.bin (ongecomprimeerd: delen A, B, C)"""
import pickle,shapely,shapely.geometry as G,shapely.ops as O,math,sys,struct,time,json
import mapbox_earcut as ear
from shapely.strtree import STRtree
from shapely import prepared
from collections import defaultdict,Counter
from multiprocessing import Pool
from lagen import deel,geo,lees
from huis import zaad,dozen,KOZ as KOZI
from basis import *
from fijn import Fijn
MAT=['asfalt','keper','elleboog','parkeer','betonlicht','gras','fietspad','tegel','terras','aarde','wit','water','beton','steenkade','zand','grind','kunststof','hout','muur','pan','platdak','ver']
CX,CZ=60,120; H0=Rooster(np.load('uit/H2.npy',mmap_mode='r'),GX0,GZ0,STAP); FIJN=pickle.load(open('uit/fijn.pkl','rb')); H=Fijn(H0,FIJN); R=np.load('uit/R.npy',mmap_mode='r'); Dk,DEK0=pickle.load(open('uit/dek2.pkl','rb')); NET=pickle.load(open('uit/net.pkl','rb'))
def nrm(h,x,z): e=1.0; a=(h(x+e,z)-h(x-e,z))/2; b=(h(x,z+e)-h(x,z-e))/2; n=np.stack([-a,np.ones_like(a),-b],-1); return n/np.linalg.norm(n,axis=-1,keepdims=True)
# dekhoogte als rooster van 1 m (dun bezet)
class Dek:
    def __call__(s,x,z):
        x=np.atleast_1d(np.asarray(x,float))-.5; z=np.atleast_1d(np.asarray(z,float))-.5; i=np.floor(x).astype(int); j=np.floor(z).astype(int); a=x-i; b=z-j; u=np.zeros(len(x)); w=np.zeros(len(x))
        for di in(0,1):
            for dj in(0,1):
                g=(a if di else 1-a)*(b if dj else 1-b)
                for k in range(len(x)):
                    v=Dk.get((i[k]+di,j[k]+dj))
                    if v is not None: u[k]+=v*g[k]; w[k]+=g[k]
        n=w<=1e-6
        if n.any(): 
            for k in np.flatnonzero(n): u[k]=H(x[k]+.5,z[k]+.5); w[k]=1
        return u/w
D=Dek()
def tri(q):
    q=G.polygon.orient(q); rs=[np.array(r.coords)[:-1,:2] for r in [q.exterior]+list(q.interiors)]; v=np.concatenate(rs); I=ear.triangulate_float64(v,np.cumsum([len(r) for r in rs]).astype(np.uint32)).reshape(-1,3)
    a,b,c=v[I[:,0]],v[I[:,1]],v[I[:,2]]; ar=(b[:,0]-a[:,0])*(c[:,1]-a[:,1])-(b[:,1]-a[:,1])*(c[:,0]-a[:,0]); I=I.copy(); I[ar<0]=I[ar<0][:,::-1]; return v,I[np.abs(ar)>1e-7]
cm=lambda v: np.clip(np.round(np.asarray(v,float)*100),-32767,32767).astype('<i2')
class M:
    """grond: per materiaal en hoogteverschil punten (x,z in cm) en driehoeken; dekken krijgen ook y; wanden als lijnstukken"""
    def __init__(s,o): s.d={}; s.o=np.array(o,float); s.w=[]; s.st=[]
    def add(s,m,dh,q,y=None,om=False,diep=0):
        """een veelhoek zonder gaten; het spel maakt er zelf driehoeken van"""
        if diep<4:      # na afronden op centimeters mag hij zichzelf niet raken, anders blijft er een gat in de grond
            r_=G.Polygon(np.round((np.array(q.exterior.coords)[:,:2]-s.o)*100))
            if not r_.is_valid:
                for d_ in deel(shapely.set_precision(r_.buffer(0) if diep else shapely.make_valid(r_),1.0)):
                    for e_ in heel(d_):
                        if e_.area>400: s.add(m,dh,G.Polygon(np.array(e_.exterior.coords)[:,:2]/100+s.o),y,om,diep+1)
                return
        c=np.array(q.exterior.coords)[:-1,:2]; p=cm(c-s.o); h=None if y is None else cm(y(c[:,0],c[:,1]))
        ok=np.any(p!=np.roll(p,1,0),1); p=p[ok]; h=h if h is None else h[ok]
        if len(p)<3: return
        s.d.setdefault((m,round(dh*1000),0 if y is None else 2 if om else 1),[]).append(p if h is None else np.c_[p,h])
    def wand(s,m,t,a,b,y=(0,0,0,0)): s.w.append((MAT.index(m),t,*cm(np.array([*(a-s.o),*(b-s.o)])),*cm(y)))
    def uit(s):
        b=b''; k=0
        for (m,dh,t),q in sorted(s.d.items(),key=lambda a:(MAT.index(a[0][0]),a[0][1:])):
            P=np.concatenate([np.r_[p[:1],np.diff(p,axis=0)] for p in q]).astype('<i2'); b+=struct.pack('<BBhII',MAT.index(m),t,dh,len(q),len(P))+np.array([len(p) for p in q],'<u2').tobytes()+P.T.tobytes(); k+=1
        w=np.array(s.w,'<i2').reshape(-1,10); return struct.pack('<II',k,len(w))+b+w.T.tobytes()
def heel(q,diep=0):
    """veelhoek met gaten in stukken zonder gaten"""
    if not q.interiors and len(q.exterior.coords)<140 or diep>9: return [q] if not q.interiors else [G.Polygon(q.exterior)]
    b=q.bounds; c=q.interiors[0].centroid if q.interiors else G.Point((b[0]+b[2])/2,(b[1]+b[3])/2); l,r=(G.box(b[0]-1,b[1]-1,c.x,b[3]+1),G.box(c.x,b[1]-1,b[2]+1,b[3]+1)) if b[2]-b[0]>b[3]-b[1] else (G.box(b[0]-1,b[1]-1,b[2]+1,c.y),G.box(b[0]-1,c.y,b[2]+1,b[3]+1)); return [y for h in(l,r) for x in deel(q.intersection(h)) if x.area>.01 for y in heel(x,diep+1)]
def vlak_(T,m,g,h,dh,cel=None,o=(0,0)):
    if h is H:      # het spel hakt hem zelf in stukken van T.cel meter
        for q in deel(g):
            if q.area>.02:
                for x in heel(q): T.add(m,dh,x)
        return
    cel=min(T.cel,7.5); b=g.bounds
    for i in range(int((b[0]-o[0])//cel),int((b[2]-o[0]-1e-6)//cel)+1):
        for q1 in deel(g.intersection(G.box(o[0]+i*cel,b[1]-1,o[0]+(i+1)*cel,b[3]+1)) if b[2]-b[0]>cel*.01 else g):
            b1=q1.bounds
            for j in range(int((b1[1]-o[1])//cel),int((b1[3]-o[1]-1e-6)//cel)+1):
                for q in deel(q1.intersection(G.box(b1[0]-1,o[1]+j*cel,b1[2]+1,o[1]+(j+1)*cel))):
                    if q.area<.02: continue
                    for x in heel(q): T.add(m,dh,x,None if h is H else (lambda a,b_: h(a,b_)+dh))
def ringen(g):
    for q in deel(g):
        for r in [q.exterior]+list(q.interiors): c=np.array(r.coords)[:,:2]; yield from zip(c[:-1],c[1:])
def links(a,b,n):
    """lijnstuk zo draaien dat de kant waar je hem ziet links van de richting ligt: n = (-dz, dx)"""
    d=b-a; return (a,b) if -d[1]*n[0]+d[0]*n[1]>0 else (b,a)
def celmaat(ox,oz):
    if (round(ox/CX),round(oz/CZ)) in FIJN:
        d=np.diff(FIJN[(round(ox/CX),round(oz/CZ))].astype(int),axis=0); return 3 if (np.abs(d)>60).any() else 5
    x=np.arange(ox-30,ox+31,2.);z=np.arange(oz-60,oz+61,2.); X,Z=np.meshgrid(x,z,indexing='ij'); y=H(X,Z)
    for c in(30,15,10,7.5):
        i=np.floor((X-ox)/c);j=np.floor((Z-oz)/c); x0=ox+i*c;z0=oz+j*c; a=(X-x0)/c;b=(Z-z0)/c; e=np.abs((H(x0,z0)*(1-a)+H(x0+c,z0)*a)*(1-b)+(H(x0,z0+c)*(1-a)+H(x0+c,z0+c)*a)*b-y)
        if np.percentile(e,97)<.035: return c
    return 6
_spy=None
def SPY(q):
    """hoogte van de rails: het lengteprofiel van de spoorlijn, of anders de grond"""
    global _spy
    if _spy is None:
        from scipy.spatial import cKDTree
        P=[]
        for l in json.load(open('uit/trein.json')):
            a=np.array(l,float); s=np.r_[0,np.cumsum(np.hypot(np.diff(a[:,0]),np.diff(a[:,2])))]; t=np.arange(0,s[-1],.5); P.append(np.c_[np.interp(t,s,a[:,0]),np.interp(t,s,a[:,1]),np.interp(t,s,a[:,2])])
        P=np.concatenate(P); _spy=(cKDTree(P[:,[0,2]]),P[:,1])
    d,k=_spy[0].query(np.asarray(q)[:2]); h_=Dk.get((int(np.floor(q[0])),int(np.floor(q[1]))),float(H(*np.asarray(q)[:2]))); return _spy[1][k] if d<1.8 else h_
def init():
    global BRD
    BRD=pickle.load(open('uit/borden.pkl','rb')); WEGH=set()
    from shapely.strtree import STRtree as _T
    sy=O.unary_union([G.LineString(e['p']).buffer(e['w']/2+1.5) for e in NET['E'] if e.get('syn')])
    for g in REG:
        for u in pickle.load(open(f'uit/huis_{g}.pkl','rb')):
            x0,z0,x1,z1=vlak(g); a,b=u['pol'].min(0),u['pol'].max(0)
            if (a[0]<x0+3 or a[1]<z0+3 or b[0]>x1-3 or b[1]>z1-3) and G.Polygon(u['pol']).buffer(0).intersects(sy): WEGH.add(u['id'])
    print('huizen op de ringweg weggelaten',len(WEGH))
    global KM,KMT,LG,LT,HU,HT,PC,PT_,SP,SV,MU,MT_,OB,OT,RNG,NAMEN,DEK,DT,SPOOR,GEVEL
    KM=[]; LG=[]; HU=defaultdict(list); PC=[]; MU=[]; OB=[]; DEK=[dict(d) for d in DEK0]; SPOOR=[]
    for g in REG:
        LG+=[q for q in pickle.load(open(f'uit/lagen_{g}.pkl','rb')) if not q['dek']]
        if os.path.exists(f'uit/huis_{g}.pkl'):
            for u in pickle.load(open(f'uit/huis_{g}.pkl','rb')):
                if u['id'] in WEGH: continue
                HU[(round(u['c'][0]/CX),round(u['c'][1]/CZ))].append(u)
        for f in json.load(open(f'ruw/perceel_{g}.json')):
            for q in deel(geo(g,f['g'])):
                if q.area<60000: PC.append(q)
        for f in lees(g,'scheiding_vlak'):      # keermuren en kademuren: met hun echte vorm
            for q in deel(geo(g,f['g'])):
                if q.area>.15: KM.append(q.simplify(.03))
        KM+=[q for g_,q in pickle.load(open('uit/landhoofd.pkl','rb')) if g_==g]
        for f in lees(g,'scheiding_lijn'):
            t=str(f['p'].get('plus_type') if f['p'].get('plus_type')!='niet-bgt' else '')or str(f['p'].get('bgt_type') or f['p'].get('type')); t=next((str(f['p'][k]) for k in('bgt_type','type','plus_type') if f['p'].get(k) and f['p'][k]!='niet-bgt'),'')
            if t in('muur','hek','geluidsscherm','draadraster'): MU.append((t,shapely.transform(G.shape(f['g']),lambda a: np.c_[plan(g,a[:,0],a[:,1])])))
        for f in lees(g,'overigbouwwerk'):
            t=next((str(f['p'][k]) for k in('plus_type','type','bgt_type') if f['p'].get(k) and f['p'][k]!='niet-bgt'),'')
            for q in deel(geo(g,f['g'])):
                if g=='k' and q.intersects(G.box(-1479.0,-326.0,-1449.7,-297.0)): continue      # hier staat de sloperij
                OB.append((t,q.simplify(.05),g))
        for f in lees(g,'kunstwerkdeel_vlak'):
            if 'steiger' in json.dumps(f['p']) or 'perron' in json.dumps(f['p']):
                for q in deel(geo(g,f['g'])): DEK.append(dict(g=q.simplify(.05),m='hout' if 'steiger' in json.dumps(f['p']) else 'tegel',r=0,h=0,s='steiger',soort=1,reg=g))
        for f in lees(g,'spoor'): SPOOR.append(shapely.transform(G.shape(f['g']),lambda a: np.c_[plan(g,a[:,0],a[:,1])]))
    # ringweg en uitvalswegen: zelf getekend
    syn=[e for e in NET['E'] if e.get('syn')]; wg=O.unary_union([G.LineString(e['p']).buffer(e['w']/2,quad_segs=4) for e in syn]); kr=[G.box(*vlak(g)) for g in REG]; vr=O.unary_union(kr); rand=G.box(GX0,GZ0,GX1,GZ1).difference(vr); wat=[]
    for g in REG:      # rivieren die de rand raken lopen door
        x0,z0,x1,z1=vlak(g); rnd=G.box(x0,z0,x1,z1).exterior
        for q in LG:
            if q['s']!='water' or q['g'].area<3000 or q['g'].distance(rnd)>1: continue
            l=q['g'].buffer(.3).intersection(rnd)
            for s in ([l] if l.geom_type=='LineString' else [a for a in getattr(l,'geoms',[]) if a.geom_type=='LineString']):
                if s.length<14: continue
                c=np.array(s.coords); m=c.mean(0); n=np.array([-1,0]) if m[0]-x0<1 else np.array([1,0]) if x1-m[0]<1 else np.array([0,-1]) if m[1]-z0<1 else np.array([0,1]); wat.append((G.MultiPoint([*c,*(c+n*330)]).convex_hull.buffer(.05).intersection(rand),q['p']))
    wu=O.unary_union([w for w,_ in wat]) if wat else G.Polygon(); 
    # niet in een ander gebied laten lopen, en ringweg als brug eroverheen
    for b in deel(wg.difference(wu)): LG.append(dict(g=b,m='asfalt',r=1,h=-.07,n=0,s='weg',syn=1))
    for w,p in wat:
        for q in deel(w): LG.append(dict(g=q,m='water',r=2,h=0,n=0,s='water',p=p,syn=1))
    for b in deel(wg.buffer(.9).intersection(wu)):
        if b.area<20: continue
        DEK.append(dict(g=b,m='asfalt',r=1,h=0,s='weg',soort=1,reg='r',syn=1))
        for x in np.arange(np.floor(b.bounds[0]),b.bounds[2]+1):
            for z in np.arange(np.floor(b.bounds[1]),b.bounds[3]+1):
                if b.distance(G.Point(x+.5,z+.5))<1.5: Dk[(int(x),int(z))]=float(H(x+.5,z+.5))
    gr_=rand.difference(wg).difference(wu)
    for q in deel(gr_): LG.append(dict(g=q,m='gras',r=5,h=0,n=0,s='wei',syn=1))
    bn=STRtree([G.LineString(e['p']).buffer(1.5) for e in NET['E'] if len(e['p'])>1 and not e['niv']]); nk=[]      # geen muurtje dwars over een rijbaan
    for q in KM:
        for i_ in bn.query(q,predicate='intersects'): q=q.difference(bn.geometries[i_])
        nk+=[x for x in deel(q) if x.area>.1]
    KM[:]=nk
    LT=STRtree([q['g'] for q in LG]); PT_=STRtree(PC); KMT=STRtree(KM); MT_=STRtree([m[1] for m in MU]); OT=STRtree([o[1] for o in OB]); DT=STRtree([d['g'] for d in DEK])
    HT={}; 
    global HA,HAT; HA=[u for l in HU.values() for u in l]; HAT=STRtree([G.Polygon(u['pol']) for u in HA]); 
    SP=pickle.load(open('uit/spul.pkl','rb')); SV=defaultdict(lambda: defaultdict(list)); NAMEN={n:i for i,n in enumerate(sorted({q[4] for q in SP['naam']}|{e['n'] for e in NET['E'] if e['n']}))}
    for t,l in SP.items():
        for q in l: SV[(round(q[1]/CX),round(q[2]/CZ))][t].append(q)
TOR={q['id']:q for q in json.load(open('uit/torens.json')).values()}
UITB='0166100000013335'; SLAG='0166100000013622'; SUPER={'0193100000059708','0193100000059709','0193100000064316','0193100000062895','0193100000067485','0193100000071322'}; SKL=[(.34,.035,.03),(.62,.42,.03),(.05,.22,.09),(.16,.085,.05),(.04,.12,.34),(.50,.17,.03)]      # rood geel groen bruin blauw oranje
VZM=['terras','tegel','gras','aarde','elleboog','gras','tegel']; AZM=['gras','terras','gras','tegel','gras','elleboog']
_ln=[None,None]
_sp=[None]
def SPG():
    if _sp[0] is None: _sp[0]=O.unary_union(SPOOR) if SPOOR else G.Point(9e9,9e9); shapely.prepare(_sp[0])
    return _sp[0]
_tr=[None]
def perronh(g):
    """een perron ligt net boven het spoor ernaast, niet op de hoogte van de tunnel eronder"""
    from scipy.spatial import cKDTree
    if _tr[0] is None: p=np.concatenate([np.array(t,float) for t in json.load(open('uit/trein.json'))]); _tr[0]=(cKDTree(p[:,[0,2]]),p[:,1])
    c=np.array(g.exterior.coords)[:,:2]; d,i=_tr[0][0].query(c)
    return float(np.median(_tr[0][1][i]))+.62 if np.median(d)<30 else float(np.median(H(c[:,0],c[:,1])))+.55
def vrijstuk(a,b,mi):
    """een schutting of muur niet over een rijstrook of looppad: alleen de vrije stukken"""
    from scipy.spatial import cKDTree
    if _ln[0] is None: _ln[0]=cKDTree(np.load('uit/stroken.npy')); _ln[1]=cKDTree(np.load('uit/lopen.npy'))
    L=np.hypot(*(b-a)); n=max(2,int(L/.35)+1); p=a+(b-a)*np.linspace(0,1,n)[:,None]; ok=(_ln[0].query(p)[0]>1.15)&(_ln[1].query(p)[0]>.42)&(shapely.distance(SPG(),shapely.points(p))>1.75)
    if ok.all(): return [(a,b)]
    u=[]; i=0
    while i<n:
        if not ok[i]: i+=1; continue
        j=i
        while j+1<n and ok[j+1]: j+=1
        if j>i and np.hypot(*(p[j]-p[i]))>mi: u.append((p[i],p[j]))
        i=j+1
    return u
def raster_vak(kx,kz):
    i=int((kx*CX-30-GX0)*2); j=int((kz*CZ-60-GZ0)*2); u=np.full((240,120),5,np.uint8); a=max(0,j);b=min(R.shape[0],j+240);c=max(0,i);d=min(R.shape[1],i+120)
    if a<b and c<d: u[a-j:b-j,c-i:d-i]=R[a:b,c:d]
    return u
from raster import teken
def bouw(k):
    kx,kz=k; ox,oz=kx*CX,kz*CZ; bx=G.box(ox-30,oz-60,ox+30,oz+60); T=M((ox,oz)); T.cel=celmaat(ox,oz); X=dict(s=[],g=[],k=[],m=[]); obb=[]; ls=[LG[i] for i in LT.query(bx) if LG[i]['g'].intersects(bx)]; ls.sort(key=lambda q:(q['n'],-q['g'].area)); ras=raster_vak(kx,kz).copy()
    # raster bijwerken met wat we zelf tekenen, en struiken/riet apart
    im=teken([(q['g'].intersection(bx.buffer(1)) if False else q['g'],{'riet':8}.get(q['s'],7 if q['s'].startswith('struik') or q['s']=='bos' else q['r'])) for q in ls if q.get('syn') or q['s']=='riet' or q['s'].startswith('struik') or q['s']=='bos'],ox-30,oz-60,120,240,255); ras[im!=255]=np.where(np.isin(im[im!=255],(7,8))&(ras[im!=255]!=5),ras[im!=255],im[im!=255])
    hu=HU.get(k,[]); buurt=[HA[i] for i in HAT.query(bx.buffer(6))]
    vp=O.unary_union([G.Polygon(u['pol']).buffer(0) for u in buurt]) if buurt else G.Polygon()
    if buurt: 
        tun=[G.Polygon(t_).buffer(.1) for u in buurt for t_ in u.get('tun',[])]; im=teken([(q,1) for q in deel(vp.difference(O.unary_union(tun)) if tun else vp)],ox-30,oz-60,120,240,0); ras[(im==1)&(ras!=1)&(ras!=2)]=6
    # vlakken knippen; wat later komt (kleiner of hoger) wint
    geh=[]; bezet=G.Polygon()
    for q in reversed(ls):
        c=q['g'].intersection(bx)
        if not c.is_empty and bezet.area: c=c.difference(bezet) if c.intersects(bezet) else c
        if c.is_empty or c.area<.01: continue
        geh.append((q,c))
        if q['n']<=0: bezet=O.unary_union([bezet,c.buffer(.001)]) if len(ls)<400 or q['n']<0 else bezet
    weg=O.unary_union([c for q,c in geh if q['r']==1]) if geh else G.Polygon(); hardn=O.unary_union([c for q,c in geh if q['r'] in(4,0,3) and q['s'] not in('spoor',)]) if geh else G.Polygon()
    for q,c in geh:
        m=q['m']
        if q['s']=='water':
            for w in deel(c): 
                for x in heel(w): T.add('water',0,x,lambda a,b_: np.full(len(a),q['p']))
            continue
        if m=='erf':
            rest=c
            for i in PT_.query(c):
                pc=PC[i]; s=c.intersection(pc)
                if s.area<.3: continue
                huizen=[u for u in (HA[j] for j in HAT.query(pc)) if pc.contains(G.Point(u['c'])) and u['front']]; hoofd=max(huizen,key=lambda u:G.Polygon(u['pol']).area,default=None); z=zaad(round(pc.centroid.x,1),round(pc.centroid.y,1)); rest=rest.difference(pc)
                if hoofd is None or hoofd['soort'] in('schuur',):
                    mm='tegel' if pc.area<250 else 'elleboog' if pc.area<4000 else 'gras'
                    for w in deel(s): vlak_(T,mm,w,H,0,7.5,(ox,oz))
                    if mm=='gras': verf(ras,s,ox,oz,5)
                    continue
                f=hoofd['front']; n=np.array(f[2:4]); o=np.array(f[:2]); t=np.array([-n[1],n[0]]); V=G.Polygon([o+t*300,o-t*300,o-t*300+n*300,o+t*300+n*300]); vo=s.intersection(V); ac=s.difference(V)
                if hoofd['soort'] in('loods','kantoor','kerk'): a=b='elleboog' if z%3 else 'beton' if hoofd['soort']=='loods' else 'tegel'; 
                else:
                    a=VZM[z%7]; b=AZM[(z>>4)%6]
                    if pc.area>1500: a=b='gras'
                    if hoofd['jr']<1905 and pc.area<200: a='elleboog'; b=['tegel','elleboog','terras'][z%3]
                    if a=='gras' or a=='aarde':      # pad naar de voordeur
                        pd=G.LineString([o,o+n*14]).buffer(.75,cap_style='flat'); p=vo.intersection(pd); vo=vo.difference(pd); [vlak_(T,'tegel',w,H,0,7.5,(ox,oz)) for w in deel(p)]
                    if pc.area>1500: nab=G.Polygon(hoofd['pol']).buffer(7); p=O.unary_union([vo,ac]).intersection(nab); [vlak_(T,'elleboog',w,H,0,7.5,(ox,oz)) for w in deel(p)]; vo=vo.difference(nab); ac=ac.difference(nab)
                for w in deel(vo): vlak_(T,a,w,H,0,7.5,(ox,oz))
                for w in deel(ac): vlak_(T,b,w,H,0,7.5,(ox,oz))
                if a in('gras','aarde'): verf(ras,vo,ox,oz,5 if a=='gras' else 7)
                if b=='gras': verf(ras,ac,ox,oz,5)
            for w in deel(rest): vlak_(T,'elleboog',w,H,0,7.5,(ox,oz))
            continue
        for w in deel(c): vlak_(T,m,w,H,q['h'],7.5,(ox,oz))
    al=O.unary_union([c for _,c in geh]+[vp]) if geh else vp; gat=bx.difference(al.buffer(.02))
    for w in deel(gat):
        if w.area>.3: vlak_(T,'tegel' if w.area<400 else 'gras',w,H,0,7.5,(ox,oz))
    bi=bx.buffer(-.01)
    # stoeprand
    if weg.area:
        weg=weg.simplify(.04); pw=prepared.prep(weg); hpr=prepared.prep(hardn.buffer(.3)) if hardn.area else None
        for a,b in ringen(weg):
            mid=(a+b)/2; d=b-a; L=np.hypot(*d)
            if L<.03 or not bi.contains(G.Point(mid)): continue
            n=np.array([-d[1],d[0]])/L; n=n if pw.contains(G.Point(mid+n*.05)) else -n; T.wand('betonlicht',1 if hpr is not None and hpr.contains(G.Point(mid)) else 0,*links(a,b,n))
    # waterkant
    wt=[(q,c) for q,c in geh if q['s']=='water']
    if wt:
        wu=O.unary_union([c for _,c in wt]).simplify(.03); pw=prepared.prep(wu); pl=min(q['p'] for q,_ in wt); hp=prepared.prep(hardn.buffer(.6)) if hardn.area else None
        for a,b in ringen(wu):
            mid=(a+b)/2; d=b-a; L=np.hypot(*d)
            if L<.03 or not bi.contains(G.Point(mid)): continue
            n=np.array([-d[1],d[0]])/L; n=n if pw.contains(G.Point(mid+n*.05)) else -n; y=H(np.array([a[0],b[0]]),np.array([a[1],b[1]])); kade=hp is not None and hp.contains(G.Point(mid-n*.3)); T.wand('steenkade' if kade else 'aarde',2,*links(a,b,n),(max(y[0],pl),max(y[1],pl),pl-.6,pl-.6) if links(a,b,n)[0] is a else (max(y[1],pl),max(y[0],pl),pl-.6,pl-.6))
    # ------------------------------------------------ dekken
    dk=[DEK[i] for i in DT.query(bx) if DEK[i]['g'].intersects(bx)]; ras2=None
    if dk:
        ras2=np.zeros((240,120),np.uint8); du=O.unary_union([d['g'].buffer(.03) for d in (DEK[i] for i in DT.query(bx.buffer(3)))])
        for d in sorted(dk,key=lambda d:-d['g'].area):
            st=d['s']=='steiger'; c=d['g'].intersection(bx)
            if st: 
                b=d['g'].centroid; nw=[q['p'] for q,_ in wt]; yy=(min(nw) if nw else float(H(b.x,b.y))-.6)+.65; hf=lambda x,z,yy=yy: np.full(np.shape(np.atleast_1d(x)),yy); 
                if d['m']=='tegel': yy=perronh(d['g'])
            else: hf=D
            d['hf']=hf
            for w in deel(c): vlak_(T,d['m'],w,hf if st else D,(-.07 if d['r']==1 else 0)+(0 if st else 0),7.5,(ox,oz))
            # onderkant en zijkanten
            for w in deel(c):
                for x in heel(w): T.add('beton',0,x,lambda a,b_: hf(a,b_)-.62,True)
        im=teken([(d['g'],d['r'] or 9) for d in sorted(dk,key=lambda d:-d['g'].area)],ox-30,oz-60,120,240,0); ras2=im.copy(); ras2[(im>0)&(ras!=2)]+=16      # onderdoor lopen kan alleen waar geen water is
        for a,b in ringen(du):
            mid=(a+b)/2; d=b-a; L=np.hypot(*d)
            if L<.03 or not bi.contains(G.Point(mid)): continue
            n=np.array([-d[1],d[0]])/L; pd=du.contains(G.Point(mid+n*.06)); n=-n if pd else n; dd=next((q for q in dk if q['g'].distance(G.Point(mid))<.2),None)
            if dd is None: continue
            y=dd['hf'](np.array([a[0],b[0]]),np.array([a[1],b[1]])); buiten=mid+n*.9; yb=float(H(*buiten)); i=int((buiten[0]-GX0)*2);j=int((buiten[1]-GZ0)*2); c0=R[j,i] if 0<=j<R.shape[0] and 0<=i<R.shape[1] else 5; diep=c0==2 or y.mean()-yb>.7
            g_=links(a,b,n); yy=y if g_[0] is a else y[::-1]; T.wand('beton' if dd['m']!='hout' else 'hout',2,*g_,(yy[0],yy[1],yy[0]-.63,yy[1]-.63))
            if diep and dd['s']!='steiger' and L>.25 and SPG().distance(G.LineString([a,b]))>1.6: X['k'].append([*np.round(a,2),*np.round(b,2),round(float(y[0]),2),round(float(y[1]),2)])
    # ------------------------------------------------ keermuren
    for i in KMT.query(bx):
        q=KM[i]; c=q.intersection(bx)
        if c.is_empty or c.area<.01: continue
        br_=min(2.4,2*q.area/max(q.length,.1))      # zo dik is de muur: ook vanaf de lage rand moet je de hoge kant zien
        def top(x,z):
            x=np.atleast_1d(np.asarray(x,float)); z=np.atleast_1d(np.asarray(z,float)); y=np.max([H(x+dx,z+dz) for dx,dz in(((1.3,0),(-1.3,0),(0,1.3),(0,-1.3),(.9,.9),(-.9,-.9),(.9,-.9),(-.9,.9)) if k not in FIJN else [(math.cos(h_)*r_,math.sin(h_)*r_) for r_ in(.8,br_+.55) for h_ in np.arange(0,6.28,.785)])],0)+.18; dk_=np.array([Dk.get((int(np.floor(a_)),int(np.floor(b_))),99.) for a_,b_ in zip(x,z)]); return np.minimum(y,dk_-.65)
        for w in deel(c):
            for x in heel(w): T.add('beton',0,x,top)
        for a,b in ringen(q):
            mid=(a+b)/2; d=b-a; L=np.hypot(*d)
            if L<.05 or not bi.contains(G.Point(mid)): continue
            for a_,b_ in ((a+(b-a)*k/max(1,int(L/3)),a+(b-a)*(k+1)/max(1,int(L/3))) for k in range(max(1,int(L/3)))):
                n=np.array([-d[1],d[0]])/L; n=-n if q.contains(G.Point(mid+n*.02)) else n; g_=links(a_,b_,n); y=top(np.array([g_[0][0],g_[1][0]]),np.array([g_[0][1],g_[1][1]])); on=np.array([float(np.min([H(p_[0]+n[0]*r_,p_[1]+n[1]*r_) for r_ in(.3,1.0,2.0)])) for p_ in g_[:2]])-.35; on=np.minimum(on,y-.2); T.wand('beton',2,*g_,(float(y[0]),float(y[1]),float(on[0]),float(on[1])))
        for d_ in dozen(q): obb.append([*d_[:6],-5.0,float(top(d_[0],d_[1])[0]),2])
    # witte strepen
    for e in SE.get(k,[]):
        for a,b,br in e:
            T.wand('wit',3 if (int(np.floor(a[0])),int(np.floor(a[1]))) not in Dk else 4,a,b,(*((0,0) if (int(np.floor(a[0])),int(np.floor(a[1]))) not in Dk else (float(D(*a)[0]),float(D(*b)[0]))),br,0))
    # rails
    for s in SPOOR:
        if not s.intersects(bx): continue
        c=s.intersection(bx)
        for l in ([c] if c.geom_type=='LineString' else getattr(c,'geoms',[])):
            if l.geom_type=='LineString' and l.length>.5:
                n=max(1,int(l.length/6)); p=np.array([l.interpolate(v).coords[0][:2] for v in np.linspace(0,l.length,n+1)]); X.setdefault('r',[]).extend([[*np.round(a,2),*np.round(b,2),*[round(float(SPY(q_)),2) for q_ in(a,b)]] for a,b in zip(p[:-1],p[1:])])
    # ------------------------------------------------ gebouwen
    huisb=[]; muurb=[]; raamb=[]; lijstb=[]; dakb=[]; sch=[]; u8=lambda v: [int(min(255,max(0,round(float(c)*255)))) for c in v]
    def huis_(kl,zd,wt,pan,y0,rm,muren,dak):
        """muren: (ox,oz,hoek,punten(s,y),ramen,lijsten); dak: driehoeken"""
        pan=tuple(np.array(pan)*(.62 if pan[0]>1.7*pan[1] else 1.0)); kl=tuple(np.array(kl)*(.84 if wt==0 and max(kl)>.33 else .9 if wt==0 else 1.0)); hb=len(huisb); d=cm(dak.reshape(-1,3)-np.array([ox,0,oz])) if len(dak) else np.zeros((0,3),'<i2'); huisb.append(struct.pack('<4B4BhHHBB',*u8(kl),u8([zd])[0],wt,*u8(pan),int(cm(y0)),len(d),len(muren),rm,0)); dakb.append(d.tobytes())
        for mx,mz,hk,p,ra,li in muren:
            p=p[:250]; muurb.append(struct.pack('<hhhBBBB',*map(int,cm([mx-ox,mz-oz])),int(round(hk*10000)),len(p),len(ra),len(li),0)+cm(p).tobytes()); raamb.extend(ra); lijstb.extend(li)
    for u in hu:
        ms=[]; tr=TOR.get(u['id'])
        if tr: rect=G.Polygon(tr['rect']).buffer(.9); u=dict(u,kl=tuple(tr['kl'][:3]),wt=0)
        for V in u['muur2']:
            mx,mz,hk,p,ra,li=V
            if tr and p[:,1].max()>tr['cut']:
                L_=p[:,0].max()/2
                if rect.contains(G.Point(mx+math.cos(hk)*L_,mz-math.sin(hk)*L_)):
                    pc_=G.Polygon(p).buffer(0).intersection(G.box(-99,-99,999,tr['cut'])); pc_=max(deel(pc_),key=lambda a:a.area,default=None)
                    if pc_ is None or pc_.area<.3: continue
                    p=np.array(G.polygon.orient(pc_).exterior.coords)[:-1]; ra=[r for r in ra if r[2]+r[4]/2<tr['cut']-.3]; li=[l for l in li if max(l[1],l[3])<tr['cut']-.3]
            if tr and tr.get('kaal') and rect.contains(G.Point(mx,mz)): ra=[]
            if u['id']==UITB and u['front'] and math.cos(hk-math.atan2(u['front'][2],u['front'][3]))>.97: ra=[]; li=[]      # de gevel van De Uitbuiter staat in het spel zelf
            if u['id']==SLAG and u['front'] and math.cos(hk-math.atan2(u['front'][2],u['front'][3]))>.97: yb_=p[:,1].min()+3.35; ra=[r for r in ra if r[2]-r[4]/2>yb_]; li=[l for l in li if min(l[1],l[3])>yb_]      # de pui van de slagerij ook
            ms.append((mx,mz,hk,p,[struct.pack('<4B4h4B',r[0],int(r[5])+2*int(r[6]==2)+4*KOZI.index(u['koz'])+32*int(r[0]==6 and r[6]==1),zaad(u['id'],round(r[1],1),round(r[2],1))%256,0,*map(int,cm(r[1:5])),*u8(u['dk'] if r[0] in(5,7,8,9) or (r[0]==6 and r[6]==1) else u['kl']),0) for r in ra[:250]],[struct.pack('<4hBB',*map(int,cm(l[:4])),l[4],0) for l in li[:250]]))
        t,nn=u['dak']; t=t.astype(float)
        if tr and len(t): weg_=np.array([rect.contains(G.Point(q_[0],q_[2])) for q_ in t.mean(1)])&(t[:,:,1].max(1)>tr['cut']-.5); t,nn=t[~weg_],nn[~weg_]; r_=tr['rect']; pl_=np.zeros((0,3,3)) if tr.get('kaal') else np.array([[[r_[a][0],tr['cut'],r_[a][1]] for a in q_] for q_ in((0,1,2),(0,2,3))]); t=np.concatenate([t,pl_]); nn=np.concatenate([nn,[[0,1.,0]]*len(pl_)]) if len(pl_) else nn
        if len(t): fl=np.einsum('ij,ij->i',np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]),nn)>0; t[fl]=t[fl][:,::-1]
        if u['id'] in SUPER:      # Het Superdom: een dorp van grote blokken, elk blok zijn eigen kleur
            bl=defaultdict(list)
            for m_ in ms: bl[(round(m_[0]/52),round((m_[1]+17)/52))].append(m_)
            for i_,(b_,l_) in enumerate(sorted(bl.items())): huis_(SKL[(b_[0]*2+b_[1]*3)%6],.3+.1*(i_%5),1,u['pan'],u['y0'],1,l_,t if i_==0 else t[:0])
            continue
        huis_(u['kl'],u['z'],u['wt'],u['pan'],u['y0'],2 if u['soort'] in('loods','schuur','kerk') else 1,ms,t)
        if 'sch' in u: sch.append([round(u['sch'][0]-ox,2),round(u['sch'][1],2),round(u['sch'][2]-oz,2),round(u['sch'][3],3)])
    X['sch']=sch
    for u in buurt+[HA[i] for i in HAT.query(bx.buffer(2))]:
        for d in u['obb']:
            rx=abs(d[2])*d[4]+abs(d[3])*d[5]+1.3; rz=abs(d[3])*d[4]+abs(d[2])*d[5]+1.3
            if abs(d[0]-ox)<30+rx and abs(d[1]-oz)<60+rz: obb.append([d[0],d[1],d[2],d[3],d[4],d[5],-5.0,d[7],0])
    obb=[list(q) for q in dict.fromkeys(tuple(q) for q in obb)]
    # overkappingen en schuurtjes
    for i in OT.query(bx.buffer(2)):
        t,q,g=OB[i]; c=q.centroid
        if q.area<1.5 or (vp.area and vp.intersection(q).area>.6*q.area): continue
        mijn=(round(c.x/CX),round(c.y/CZ))==k; open_=t in('overkapping','open loods')
        if open_ and not mijn: continue
        y0=float(H(c.x,c.y)); z=zaad(round(c.x,1),round(c.y,1)); q=G.polygon.orient(q); hg=2.35+(z%5)*.09 if q.area<70 else 3.4+min(4,q.area/300); dik=.18
        if t in('bassin','bezinkbak'): hg=1.6
        if t in('opslagtank','voedersilo'): hg=6.0
        if not open_: r=q.minimum_rotated_rectangle; c4=np.array(r.exterior.coords)[:4]; a,b=c4[1]-c4[0],c4[3]-c4[0]; la,lb=np.hypot(*a),np.hypot(*b); obb.append([*c4.mean(0),*(a/max(la,.01)),la/2,lb/2,-5.0,y0+hg,0])
        if not mijn: continue
        kl={0:(.10,.085,.07),1:(.20,.16,.12),2:(.055,.055,.06),3:(.30,.28,.25)}[z%4] if t in('schuur','overkapping') else (.45,.46,.46); ms=[]; lo=hg-dik if open_ else -.5
        for a,b in ringen(q):
            d=b-a; L=np.hypot(*d)
            if L<.05: continue
            n=np.array([d[1],-d[0]])/L; n=n if not q.contains(G.Point((a+b)/2+n*.04)) else -n; uu=np.array([n[1],-n[0]]); o_=a if (b-a)@uu>0 else b; ms.append((*o_,math.atan2(n[0],n[1]),np.array([[0,y0+lo],[L,y0+lo],[L,y0+hg],[0,y0+hg]]),[],[]))
        v,I=tri(q); huis_(kl,.4,3 if t=='schuur' else 2,(.09,.09,.095),y0,0,ms,np.stack([v[I][:,:,0],np.full(I.shape,y0+hg),v[I][:,:,1]],2))
        if open_:
            cc=np.array(q.simplify(.4).exterior.coords)[:-1]; ct=cc.mean(0)
            for p in cc[:10]: 
                p=p+(ct-p)/max(np.hypot(*(ct-p)),.1)*.12
                if vp.area and vp.distance(G.Point(p))<.35: continue
                X.setdefault('pp',[]).append([round(p[0],2),round(p[1],2),round(hg-dik,2)]); obb.append([*p,1.,0.,.07,.07,-5.0,y0+hg,3])
    # ------------------------------------------------ schuttingen en heggen langs de perceelgrenzen
    erf=O.unary_union([c for q,c in geh if q['s']=='erf']) if geh else G.Polygon()
    if erf.area>20:
        ac=[];vo=[]; ez=erf.buffer(.12); vb=vp.buffer(.25)
        for i in PT_.query(erf):
            pc=PC[i]
            if pc.area>3500 or pc.area<25: continue
            hh=[u for u in (HA[j] for j in HAT.query(pc)) if u['front'] and u['soort']=='woon' and pc.contains(G.Point(u['c']))]
            if not hh: continue
            u=max(hh,key=lambda u:G.Polygon(u['pol']).area); f=u['front']; n=np.array(f[2:4]); o=np.array(f[:2])-n*.6; t=np.array([-n[1],n[0]]); V=G.Polygon([o+t*300,o-t*300,o-t*300+n*300,o+t*300+n*300]); l=pc.exterior.intersection(ez); ac.append(l.difference(V)); z=zaad(round(pc.centroid.x,1),round(pc.centroid.y,1))
            if z%3==0: vo.append((l.intersection(V).difference(G.Polygon([o+n*2.2+t*300,o+n*2.2-t*300,o+n*300-t*300,o+n*300+t*300])) if False else l.intersection(V),n,z))
        def segm(l,mi,naar,extra=()):
            for s in ([l] if l.geom_type=='LineString' else [x for x in getattr(l,'geoms',[]) if x.geom_type=='LineString']):
                s=s.simplify(.12); c=np.array(s.coords)[:,:2]
                for a,b in zip(c[:-1],c[1:]):
                    if np.hypot(*(b-a))>mi: [naar.append([*np.round(x,2),*np.round(y,2),*extra]) for x,y in vrijstuk(a,b,mi)]
        if ac:
            l=O.unary_union(ac); l=l.difference(vb) if not vb.is_empty else l; l=l.difference(weg.buffer(.3)) if weg.area else l; l=O.linemerge(l) if l.geom_type=='MultiLineString' else l; segm(l,.7,X['s'])
        vv=O.unary_union(ac).buffer(.3) if ac else G.Polygon()
        for l,n,z in vo:      # heg tussen de voortuinen, niet langs de straat
            tmp=[]; segm(l.difference(vb),.9,tmp)
            for a in tmp:
                d=np.array(a[2:4])-np.array(a[:2]); d/=np.hypot(*d)
                if abs(d@n)>.7: X['g'].append([*a,z//3%3])
    for i in MT_.query(bx):
        t,l=MU[i]
        if t=='muur' and l.geom_type=='Polygon': l=l.minimum_rotated_rectangle; c=np.array(l.exterior.coords)[:4] if l.geom_type=='Polygon' else None; l=G.LineString([(c[0]+c[1])/2,(c[2]+c[3])/2]) if c is not None and np.hypot(*(c[0]-c[1]))<np.hypot(*(c[1]-c[2])) else G.LineString([(c[1]+c[2])/2,(c[3]+c[0])/2]) if c is not None else l
        l=l.intersection(bx); 
        if l.is_empty: continue
        for s in ([l] if l.geom_type=='LineString' else [x for x in getattr(l,'geoms',[]) if x.geom_type=='LineString']):
            c=np.array(s.simplify(.05).coords)[:,:2]
            for a,b in zip(c[:-1],c[1:]):
                L=np.hypot(*(b-a))
                if L<.2 or prepared.prep(weg).contains(G.Point((a+b)/2)): continue
                for a,b in vrijstuk(a,b,.4): X['m'].append([*np.round(a,2),*np.round(b,2),{'muur':0,'hek':1,'geluidsscherm':2,'draadraster':1}[t]])
    for l,dik,hg,wat in((X['s'],.05,1.85,1),(X['g'],.22,.95,3)):
        for a in l: p,q=np.array(a[:2]),np.array(a[2:4]); L=np.hypot(*(q-p)); d=(q-p)/L; m=(p+q)/2; y=float(H(*m)); obb.append([*m,*d,L/2,dik,-5.0,y+hg,wat])
    for a in X['m']: p,q=np.array(a[:2]),np.array(a[2:4]); L=np.hypot(*(q-p)); d=(q-p)/L; m=(p+q)/2; yd=Dk.get((int(np.floor(m[0])),int(np.floor(m[1])))); y=float(H(*m)) if yd is None else yd; obb.append([*m,*d,L/2,(.12,.04,.08)[a[4]],-5.0 if yd is None else yd-.5,y+(1.3,1.1,3.2)[a[4]],2 if a[4]!=2 else 0])
    for a in X['k']: p,q=np.array(a[:2]),np.array(a[2:4]); L=np.hypot(*(q-p)); d=(q-p)/L; m=(p+q)/2; y=(a[4]+a[5])/2; obb.append([*m,*d,L/2,.07,y-.8,y+1.05,2])
    # ------------------------------------------------ straatspullen
    sv=SV.get(k,{}); pts=lambda t: sv.get(t,[]); r2=lambda q,n: [round(float(v),3) for v in q[1:n]]
    grijp=prepared.prep(vp.buffer(.25)) if vp.area else None; vrij=lambda q: not(grijp and grijp.contains(G.Point(q[1],q[2])))
    X['l']=[r2(q,5) for q in pts('lamp') if vrij(q)]; X['b']=[r2(q,4) for q in pts('boom') if vrij(q)]; X['a']=[r2(q,4) for q in pts('auto')]; X['n']=[[*r2(q,4),NAMEN[q[4]]] for q in pts('naam')]
    for t,c in(('bank','bk'),('afvalbak','af'),('CAI-kast','ka'),('elektrakast','ka'),('kast','ka'),('abri','ab'),('fietsenrek','fr'),('afsluitpaal','pa'),('speelvoorziening','sp'),('picknicktafel','pt'),('container','co'),('verkeersregelinstallatiepaal','vr'),('bolder','bo'),('brievenbus','br'),('reclamezuil','rz'),('kunstobject','ku'),('fontein','ft'),('haltepaal','hp'),('vlaggenmast','vm'),('bloembak','bb'),('bovenleidingmast','bm'),('slagboom','sb')):
        l=[q for q in pts(t) if vrij(q)]
        if l: X.setdefault(c,[]).extend([[*r2(q,3),richting(q)] for q in l])
    X['wz']=[q for q in BRD[0] if (round(q[0]/CX),round(q[1]/CZ))==k]; X['kom']=[q for q in BRD[1] if (round(q[0]/CX),round(q[1]/CZ))==k]
    X['f']=[[*[round(v,2) for v in u['front']],u['soort'],u['jr'],u['id'],1 if 'winkel' in u['doel'] or 'bijeenkomst' in u['doel'] else 0] for u in hu if u['front'] and u['id'] not in(UITB,SLAG,'0166100000000668')]
    # deel A: raster + dozen + dek
    u_=np.unique(ras); A=struct.pack('<B',int(u_[0]) if len(u_)==1 else 255)+(b'' if len(u_)==1 else ras.tobytes()); ob=np.array(obb,np.float32).reshape(-1,9); A+=struct.pack('<I',len(ob))+ob.tobytes()
    if ras2 is not None and ras2.any():
        gx,gz=np.meshgrid(np.arange(61)+ox-30.,np.arange(121)+oz-60.); hd=np.zeros(gx.size)-99
        nab=np.zeros((121,61),bool); rr=ras2>0; 
        for dj in(0,1):
            for di in(0,1): 
                v=rr[dj::2,di::2]; nab[:120,:60]|=v; nab[1:,1:]|=v; nab[:120,1:]|=v; nab[1:,:60]|=v
        m=nab.ravel(); hd[m]=D(gx.ravel()[m],gz.ravel()[m]); 
        for d in dk:
            if d['s']=='steiger': mm=shapely.contains_xy(d['g'].buffer(1.0),gx,gz).ravel(); hd[mm]=d['hf'](0,0)[0]
        A+=b'\1'+ras2.tobytes()+np.round(hd*100).astype('<i2').tobytes()
    else: A+=b'\0'
    # waterpeil van dit vak
    A+=struct.pack('<f',min([q['p'] for q,_ in wt]) if wt else -1.0)
    if k in FIJN:
        xx,zz=np.meshgrid(ox-30+np.arange(121)*.5,oz-60+np.arange(241)*.5); df=(np.round((FIJN[k]-np.round(H0(xx,zz)*100))/4)*4).astype('<i2'); df[np.abs(df)<=4]=0; A+=b'\x01'+df.tobytes()
    js=json.dumps(X,separators=(',',':')).encode(); D_=[b''.join(l) for l in(huisb,muurb,raamb,lijstb,dakb)]
    D_[2]=np.frombuffer(D_[2],np.uint8).reshape(-1,16).T.tobytes()
    B=struct.pack('<If',len(js),T.cel)+js+T.uit(); C=struct.pack('<8I',len(huisb),len(muurb),len(raamb),len(lijstb),*[len(q) for q in D_[1:]])+b''.join(D_)
    open(f'uit/v/{kx+100}_{kz}.bin','wb').write(struct.pack('<III',len(A),len(B),len(C))+A+B+C); return k,len(A),len(B),len(C),len(raamb),len(obb)
def verf(ras,g,ox,oz,k):
    from raster import teken
    l=deel(g)
    if l: im=teken([(q,1) for q in l],ox-30,oz-60,120,240,0); ras[(im==1)&(ras!=6)]=k
_kt=[None]
def richting(q):
    from scipy.spatial import cKDTree
    if _kt[0] is None: p=np.concatenate([e['p'] for e in NET['E']+NET['dood']]); _kt[0]=(cKDTree(p),p)
    d,i=_kt[0][0].query((q[1],q[2])); v=_kt[0][1][i]-np.array(q[1:3]); return round(math.atan2(v[0],v[1]),3)
SE=defaultdict(list)
def strepen():
    for e in NET['E']:
        if e['m']!='asfalt' or e['w']<5.0: continue
        q=G.LineString(e['p']); u=9.0; L=q.length
        if e['r']==0 and e['w']<11:
            while u+3<L-9:
                a,b=np.array(q.interpolate(u).coords[0]),np.array(q.interpolate(u+3).coords[0]); m=(a+b)/2; SE[(round(m[0]/CX),round(m[1]/CZ))].append([(a,b,.11)]); u+=9
        if e['frc']<=4 or e.get('syn'):
            for s in(1,-1):
                try: o=q.offset_curve(s*(e['w']/2-.25))
                except Exception: continue
                if o.geom_type!='LineString' or o.length<12: continue
                for u in np.arange(6,o.length-6,6.0): a,b=np.array(o.interpolate(u).coords[0]),np.array(o.interpolate(min(u+6,o.length-6)).coords[0]); m=(a+b)/2; SE[(round(m[0]/CX),round(m[1]/CZ))].append([(a,b,.11)]) if np.hypot(*(b-a))>.3 else None
strepen()
def veilig(k):
    try: return bouw(k)
    except Exception as e:
        import traceback; return ('fout',k,traceback.format_exc()[-500:])
if __name__=='__main__':
    os.makedirs('uit/v',exist_ok=True); init(); json.dump(sorted(NAMEN,key=NAMEN.get),open('uit/namen.json','w'),ensure_ascii=False)
    if len(sys.argv)>4: a,b,c,d=map(int,sys.argv[1:5]); ks=[(x,z) for x in range(a,b) for z in range(c,d)]
    else: ks=[(x,z) for x in range(math.ceil((GX0+30)/60),int((GX1-30)//60)+1) for z in range(math.ceil((GZ0+60)/120),int((GZ1-60)//120)+1)]
    print('vakken',len(ks),flush=True); t0=time.time(); S=np.zeros(5); f=0; n=0
    with Pool(2) as po:
        for u in po.imap_unordered(veilig,ks,chunksize=4):
            n+=1
            if u[0]=='fout': f+=1; print(u[1],u[2],flush=True) if f<5 else None
            else: S+=np.array(u[1:],float)
            if n%400==0: print(n,'%.0fs'%(time.time()-t0),(S/1e6).round(1),'fout',f,flush=True)
    print('klaar',n,'fout',f,(S/1e6).round(2),'%.0fs'%(time.time()-t0))
