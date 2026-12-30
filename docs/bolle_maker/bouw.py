from net import *
from shapely.strtree import STRtree
from shapely.prepared import prep
import time; T0=time.time()
def lijn(w): return G.LineString(np.vstack([w['p'],w['p'][:1]]) if w['dicht'] else w['p'])
VK={'straat':2.05}      # parkeerstrook aan de rechterkant
zone={'ring':0,'weg':0}
def buf(l,r): return l.buffer(r,cap_style='round',join_style='round',quad_segs=6)
# ---------------------------------------------------------------- verharding
rij={}; 
for w in W:
    k=K[w['k']]; rij.setdefault(k[1],[]).append(buf(lijn(w),k[0]/2))
for h_ in HOF: rij['elleboog'].append(G.Point(h_).buffer(8.2,quad_segs=10))
KEER=[]      # keerlussen: doodlopende wegen en de rand van de kaart
for i,p in enumerate(kn):
    if deg[i]!=1 or any(np.hypot(*(p-h_))<3 for h_ in HOF): continue
    e=next(e for e in E if i in (e['a'],e['b'])); q=np.array(e['p']); q=q if e['a']==i else q[::-1]; rand_=GRENS.boundary.distance(G.Point(p))<15
    if e['k'] in('oud','straat'): print('los eind',e['k'],p); continue
    c=np.array(G.LineString(q).interpolate(13).coords[0]) if rand_ else p; KEER.append((i,c,rand_)); rij['asfalt'].append(G.Point(c).buffer(9.0,quad_segs=10))
print('keerlussen',len(KEER))
eil=O.unary_union([G.Point(h_).buffer(2.6,quad_segs=8) for h_ in HOF])
park=[]; pstrook=[]
for w in W:
    if w['k']!='straat': continue
    l=lijn(w); a=2.4; rg=buf(l,a+2.05).difference(buf(l,a-.05))
    if w['dicht']:
        pl_=G.Polygon(l); q0,q1=w['p'][0],w['p'][1]; tt=(q1-q0)/np.hypot(*(q1-q0)); bin_=pl_.contains(G.Point(q0+np.array([-tt[1],tt[0]])*3)); st=rg.intersection(pl_) if bin_ else rg.difference(pl_)
    else: st=l.buffer(a+2.05,single_sided=True,join_style='round').difference(buf(l,a-.05))
    pstrook.append(st)
kn_g=O.unary_union([G.Point(p).buffer(13.5) for i,p in enumerate(kn) if deg[i]!=1 or True]); wegvlak0=O.unary_union([g for l in rij.values() for g in l])
pstrook=O.unary_union(pstrook).difference(kn_g).difference(O.unary_union([buf(lijn(w),K[w['k']][0]/2+5.5) for w in W if w['k'] in('ring','weg')])).buffer(-.3).buffer(.3)
pstrook=pstrook.difference(wegvlak0)
def rond_hoek(g,r): return g.buffer(r,quad_segs=5).buffer(-r,quad_segs=5)
weg_al=O.unary_union([rond_hoek(wegvlak0,4.5),pstrook]).difference(eil)
# parkeerterreinen: een rechthoek naast een weg
PT=[(-330,-215,'ring'),(235,250,'ring'),(-150,335,'ring'),(-10,-330,'ring'),(-560,600,'straat'),(150,700,'straat'),(-700,-560,'straat'),(650,240,'straat'),(330,-585,'bedrijf'),(1190,40,'straat'),(-700,-70,'weg')]
PK=[]; bezet=[]
wegcor={}
def cor(k): kk=K[k]; return kk[0]/2+kk[2]+kk[3]+kk[4]
corr=O.unary_union([buf(lijn(w),cor(w['k'])+(2.05 if w['k']=='straat' else 0)) for w in W]+[G.Point(h_).buffer(9.9) for h_ in HOF]+[G.Point(c).buffer(10.6) for _,c,_r in KEER])
nietvrij=O.unary_union([wat.buffer(3),sl.buffer(15),corr])
for x,y,_ in PT:
    c=np.array([x*S,-y*S]); beste=None
    for w in W:
        if w['k'] in('oud','hof'): continue
        l=lijn(w)
        for u in np.arange(20,l.length-20,6):
            p=np.array(l.interpolate(u).coords[0]); 
            if np.hypot(*(p-c))>70: continue
            t=np.array(l.interpolate(u+1).coords[0])-np.array(l.interpolate(u-1).coords[0]); t/=np.hypot(*t)
            for s in(-1,1):
                n_=np.array([-t[1],t[0]])*s; o=p+n_*(cor(w['k'])+(2.05 if w['k']=='straat' else 0)+.6); 
                r=G.Polygon([o-t*17,o+t*17,o+t*17+n_*16.4,o-t*17+n_*16.4])
                if r.buffer(-.8).intersects(nietvrij) or any(r.buffer(2).intersects(b) for b in bezet): continue
                q=np.hypot(*(o+n_*8-c)); 
                if beste is None or q<beste[0]: beste=(q,r,o,t,n_,p,w['k'])
    if beste: _,r,o,t,n_,p,k_=beste; bezet.append(r); PK.append((r,o,t,n_)); rij['parkeer']=rij.get('parkeer',[])+[r,G.LineString([p,o+n_*2]).buffer(2.6,cap_style='flat')]
pvl=O.unary_union(rij.get('parkeer',[])); weg_al=O.unary_union([weg_al,pvl]); print('parkeerterreinen',len(PK))
asf=rond_hoek(O.unary_union(rij['asfalt']),4.5).intersection(weg_al); kep=O.unary_union(rij['keper']).difference(asf); ell=O.unary_union(rij['elleboog']).difference(asf).difference(kep).difference(eil); pvl=pvl.difference(asf).difference(kep).difference(ell); ps=pstrook.difference(asf).difference(kep).difference(ell)
rest=weg_al.difference(O.unary_union([asf,kep,ell,pvl,ps])); kep=O.unary_union([kep,rest.buffer(.001)]).difference(asf)
band=weg_al.buffer(.18,quad_segs=4).difference(weg_al)
wb=weg_al.buffer(.18,quad_segs=4); fp=[]; stoep=[]; berm=[]
for w in W:
    k=K[w['k']]; l=lijn(w); a=k[0]/2+(2.05 if w['k']=='straat' else 0)
    if k[3]: fp.append(buf(l,k[0]/2+k[2]+k[3]).difference(buf(l,k[0]/2+k[2])))
    if k[4]: stoep.append(buf(l,a+k[2]+k[3]+k[4]))
    if k[2]: berm.append(buf(l,k[0]/2+k[2]))
for h_ in HOF: stoep.append(G.Point(h_).buffer(9.8,quad_segs=10))
for _,c,_r in KEER: stoep.append(G.Point(c).buffer(10.4,quad_segs=10))
berm=O.unary_union(berm).difference(wb); grotecor=O.unary_union([buf(lijn(w),K[w['k']][0]/2+K[w['k']][2]) for w in W if K[w['k']][3]]); fp=O.unary_union(fp).difference(wb).difference(grotecor)
stoep=rond_hoek(O.unary_union(stoep),2.0).difference(wb).difference(fp).difference(O.unary_union([buf(lijn(w),K[w['k']][0]/2+K[w['k']][2]+K[w['k']][3]) for w in W if K[w['k']][3]]))
print('verharding %.0fs'%(time.time()-T0))
# ---------------------------------------------------------------- gebouwen
LAND=GRENS.difference(wat); KAMPFEN=O.unary_union([buf(G.LineString(q),14) for q in (kade2,lang,burg)]).difference(iessel).difference(burgel); BINNEN=O.unary_union([KAMPFEN,buf(G.LineString(kd),13).intersection(ster(400,330)).difference(binnen)]).union(G.Polygon(lus).buffer(17).union(O.unary_union([buf(G.LineString(q),14) for q in (hs,ds)])).intersection(binnen)).difference(wat)
geb=[]; occ=[]; tuin=[]     # geb: dict
def recht(a,x,f,B,D,voor=0): a=np.array(a); return G.Polygon([a+f*voor,a+x*B+f*voor,a+x*B-f*D,a-f*D])
def yaw(f): return math.atan2(f[0],f[1])
class Tree:
    def __init__(s): s.g=[];s.t=None
    def add(s,g): s.g.append(g)
    def raakt(s,g): 
        b=g.bounds
        for q in s.g:
            c=q.bounds
            if c[0]<b[2] and c[2]>b[0] and c[1]<b[3] and c[3]>b[1] and q.intersects(g): return True
        return False
occ=Tree(); verbod=O.unary_union([weg_al.buffer(.3),fp,stoep,wat.buffer(1.5),sl.buffer(12.5)]); vp=prep(verbod); binp=prep(BINNEN.buffer(-3)); gr_=prep(GRENS.buffer(-14))
# bijzondere gebouwen eerst
def bijz(t,x,y,a,B,D,**kw): f=np.array([math.sin(a),math.cos(a)]); X=np.array([f[1],-f[0]]); o=np.array([x*S,-y*S])-X*B/2+f*D/2; g=recht(o,X,f,B,D); geb.append(dict(t=t,o=o,yaw=a,B=B,D=D,n=1,g=g,tuin=0,kl=0,**kw)); occ.add(g.buffer(kw.get('ruim',4))); return g
kerk=bijz('kerk',26,80,math.pi/2+.03,20,40,ruim=5); occ.add(G.box(-8*S,-66*S,62*S,-30*S)); bijz('bus',-104,86,math.pi*.5,11,11,ruim=3); bijz('museum',88,-150,math.pi*.80,24,16,ruim=7)
a_=[kadep(217,a) for a in (118,)][0]; bijz('muurtoren',a_[0],a_[1],0,7,7,ruim=1)
def poortop(q,t_,soort):      # een poort over de weg, met de doorgang in de rijrichting
    q=np.array(q); i=np.argmin(np.hypot(*(q-np.array([t_[0]*S,-t_[1]*S])).T)); i=min(max(i,1),len(q)-2); th=q[i+1]-q[i-1]; d=dict(t=soort,o=q[i],yaw=math.atan2(th[0],th[1]),B=15,D=8,n=1,g=G.Point(q[i]).buffer(9),tuin=0,kl=0); geb.append(d); occ.add(d['g'].buffer(1))
brs=[w for w in W if w['naam']=='Brugstraat'][0]['p']; kls=[w for w in W if w['naam']=='Klokkensteeg'][0]['p']
poortop(brs,oever(10,11.0+75+13.5+19),'poort2'); poortop(kls,oever(250,11.0+75+13.5+19),'poort')
bijz('klok',*oever(128,11.0+56),math.pi*.5,9,9,ruim=2); bijz('kerk',*oever(-330,11.0+58),math.pi*1.0,20,40,ruim=3); bijz('dorpskerk',1180,-165,math.pi*1.5,9,26,ruim=5); bijz('dorpskerk',1010,40,math.pi*.2,9,26,ruim=5)
bb=np.array(brugw); lb=G.LineString(brugw)
for u_,s_ in((-31,-1),(-31,1),(31,-1),(31,1)):
    m_=lb.project(G.Point(1592*S,-10*S))+u_; p_=np.array(lb.interpolate(m_).coords[0]); t_=np.array(lb.interpolate(m_+1).coords[0])-p_; n_=np.array([-t_[1],t_[0]])*s_; geb.append(dict(t='brugtoren',o=p_+n_*11.2,yaw=math.atan2(-n_[0],-n_[1]),B=4,D=4,n=1,g=G.Point(p_+n_*11.2).buffer(2),tuin=0,kl=0))

i=np.argmin(np.hypot(*(hs-np.array([-60*S,205*S])).T)); th=hs[i+1]-hs[i-1]; poort=dict(t='poort',o=hs[i],yaw=math.atan2(th[0],th[1]),B=15,D=8,n=1,g=G.Point(hs[i]).buffer(8.5),tuin=0,kl=0); geb.append(poort); occ.add(poort['g'].buffer(1))
bijz('station',-60,-398,0.0+math.pi,44,10,ruim=5); bijz('station',1385,-218,0.0+math.pi,44,10,ruim=5)
for i_ in range(11):      # de kassen van Iesselmuden, tussen de sloten
    for y_ in range(-285,-860,-9):
        x_=780+i_*70+20*(y_+960)/1390+35-26.5; g=recht(np.array([x_*S,-y_*S]),np.array([1.0,0]),np.array([0,1.0]),32,40)
        if x_<790 or vp.intersects(g) or occ.raakt(g) or not gr_.contains(g): continue
        geb.append(dict(t='kas',o=np.array([x_*S,-y_*S]),yaw=0.0,B=32,D=40,n=1,g=g,tuin=0,kl=int(rng.integers(1<<20)))); occ.add(g.buffer(3.5))
def rijen(e,s,soort,B,D,stoep_,voor,tuin_,nmax,kopruim,seedkl):
    l=G.LineString(e['p']); L=l.length; k=K[e['k']]; ps_=2.05 if (e['k']=='straat' and s>0) else 0; af=k[0]/2+ps_+k[2]+k[3]+k[4]+voor+.05; u=kopruim; c=0
    while u<L-kopruim+(2.0 if callable(B) else B*.4):
        ok=False
        for n in range(nmax,0,-1):
            b=B if not callable(B) else B(); 
            um=min(L,u+n*b); p0=np.array(l.interpolate(u).coords[0]); p1=np.array(l.interpolate(um).coords[0]); t=p1-p0; d_=np.hypot(*t)
            if d_<n*b*.9: continue
            t/=d_; N=np.array([-t[1],t[0]])*s; f=-N; X=np.array([f[1],-f[0]]); 
            # voorste punt van de bocht bepaalt de afstand
            q=np.array([l.interpolate(v).coords[0] for v in np.linspace(u,um,6)]); uit=max(0,((q-p0)@N).max()); mis=((q-p0)@N).max()-((q-p0)@N).min()
            if n>1 and mis>1.6: continue
            m=(p0+p1)/2+N*(af+uit); o=m-X*n*b/2; g=recht(o,X,f,n*b,D)
            if not gr_.contains(g) or vp.intersects(g) or occ.raakt(g.buffer(.02 if soort=='pand' else 1.6,join_style='mitre')): continue
            y_=0
            for y in (tuin_ if tuin_ else [0]):
                gy=recht(o-f*D,X,f,n*b,y) if y else None
                if gy is None or not (vp.intersects(gy) or occ.raakt(gy)): y_=y; ok=True; break
            if not ok: continue
            geb.append(dict(t=soort,o=o,yaw=yaw(f),B=b,D=D,n=n,g=g,tuin=y_,voor=voor,kl=int(rng.integers(1<<20)),kr=seedkl)); occ.add(g if not y_ else recht(o,X,f,n*b,D+y_))
            if voor: tuin.append((recht(o+f*(voor-.0),X,f,n*b,voor),'voor',len(geb)-1))
            if y_: tuin.append((recht(o-f*D,X,f,n*b,y_),'achter',len(geb)-1))
            u=um+(.04 if soort=='pand' else 1.8+rng.random()*1.5); break
        if not ok: u+=1.0 if soort=='pand' else 2.5
wijkvan=lambda p: min([('oud',C,150),('70',(-590,600),190),('nieuw',(110,660),190),('30',(-710,-650),190),('70',(630,220),110),('dorp',(1200,40),140),('70',(2210,200),160)],key=lambda q:np.hypot(p[0]/S-q[1][0],-p[1]/S-q[1][1])/q[2])[0]
order=sorted(range(len(E)),key=lambda i:{'oud':0,'straat':1,'hof':2,'bedrijf':3,'weg':4,'ring':5,'polder':6}[E[i]['k']])
for i in order:
    e=E[i]; w_=W[e['w']]; mid=e['p'][len(e['p'])//2]; wk=wijkvan(mid)
    for s in w_.get('zij',(-1,1)):
        if e['k']=='oud' or w_.get('huis'): rijen(e,s,'pand',lambda: rng.choice([5.2,5.8,6.4,7.0]),10.5,0,2.08 if e['k']=='straat' else 0,None,1,3.2,0)
        elif e['k'] in('straat','hof'):
            if binp.contains(G.Point(mid)) or not any(np.hypot(mid[0]/S-q[0],-mid[1]/S-q[1])<q[2] for q in [(-590,600,330),(110,660,330),(-710,-650,330),(630,220,230),(1200,40,210),(2210,200,230)]): continue
            so,B,D={'70':('70',5.4,8.8),'nieuw':('nieuw',5.7,10.0),'30':('30',5.9,8.6),'dorp':('30',5.9,8.6),'oud':('30',5.9,8.6)}[wk]; rijen(e,s,so,B,D,0,3.6 if e['k']=='straat' else 2.6,[9,7,5.5,4],{'dorp':2}.get(wk,8 if e['k']=='straat' else 5),9.0 if e['k']=='straat' else 6.5,int(e['w'])*7+(s>0))
        elif e['k']=='bedrijf': rijen(e,s,'loods',24.0,14.0,0,9.0,[3],1,14.0,0)
        elif e['k']=='ring': 
            m=mid; rijen(e,s,'portiek',15.6,9.7,0,6.0,[4],2,26.0,int(e['w']))
print('gebouwen',len(geb),Counter(g['t'] for g in geb),'huizen',sum(g['n'] for g in geb),'%.0fs'%(time.time()-T0))
if __name__=='__main__':
    import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt; from matplotlib.path import Path; from matplotlib.patches import PathPatch
    def teken(ax,g,k,z):
        for q in ([g] if g.geom_type=='Polygon' else [x for x in getattr(g,'geoms',[]) if x.geom_type=='Polygon']):
            v=[];c=[]
            for r in [q.exterior]+list(q.interiors): a=np.array(r.coords); v+=list(a); c+=[Path.MOVETO]+[Path.LINETO]*(len(a)-2)+[Path.CLOSEPOLY]
            ax.add_patch(PathPatch(Path(v,c),fc=k,ec='none',zorder=z))
    f=plt.figure(figsize=(28,15),dpi=100); ax=f.add_axes([0,0,1,1]); ax.set_xlim(-800,1540); ax.set_ylim(630,-625); ax.set_aspect('equal'); ax.axis('off'); im=ax.imshow(HH.T,extent=(gx[0],gx[-1],gz[-1],gz[0]),cmap='YlGn',vmin=-3,vmax=8,zorder=0)
    for g_,k,z in[(BINNEN,'#d9c3ad',1),(wat,'#79b0d8',2),(stoep,'#cfcfcf',3),(berm,'#a9cf8a',3),(fp,'#b5543f',4),(asf,'#5b5b5e',5),(kep,'#a56a55',5),(ell,'#b88573',5),(pvl,'#8a8a90',5),(ps,'#8a8a90',5)]: teken(ax,g_,k,z)
    for t,k,i in tuin: teken(ax,t,'#9ccf7a' if k=='achter' else '#c5dcae',5.5)
    KL={'pand':'#7e3b2b','70':'#8a5a3c','30':'#9b3d2a','nieuw':'#6b6157','loods':'#5a6c80','portiek':'#7a6a4f','kerk':'#3a2a5a','poort':'#3a2a5a','station':'#3a2a5a','kas':'#bfe6ea'}
    for g in geb: teken(ax,g['g'],KL.get(g['t'],'#3a2a5a'),6)
    ax.plot(*spoor.T,color='k',lw=3,zorder=7); f.savefig('/home/claude/bolle/kaart.png'); print('kaart')
