from bouw import *
from PIL import Image, ImageDraw
OX=6000.0; WL=-1.05   # waterpeil
allg=O.unary_union([g['g'] for g in geb if g['t'] not in('poort','poort2','brugtoren')]).buffer(-.12)
tv=[t for t,k,i in tuin if k=='voor']; ta=[t for t,k,i in tuin if k=='achter']
tmat={}
for t,k,i in tuin:
    g=geb[i]; m={'voor':{'pand':'tegel','loods':'elleboog','portiek':'gras'}.get(g['t'],['terras','gras','aarde','tegel'][g['kl']%4]),'achter':{'loods':'tegel','portiek':'gras'}.get(g['t'],['gras','terras','gras'][g['kl']%3])}[k]; tmat.setdefault(m,[]).append(t)
hard_=O.unary_union([wb,fp,stoep])
deck=hard_.intersection(wat); wat_open=wat
dorp=BINNEN.difference(O.unary_union([hard_,allg,wat])); tu={m:O.unary_union(l).difference(O.unary_union([hard_,wat])) for m,l in tmat.items()}; tual=O.unary_union(list(tu.values()))
gras=GRENS.difference(O.unary_union([hard_,wat,BINNEN,allg,tual,berm.buffer(0)])).union(berm.difference(wat))
bermw=berm.intersection(wat); stoep=O.unary_union([stoep,bermw])
wit=[]
for e in E:
    if e['k'] not in('ring','weg','polder','bedrijf'): continue
    l=G.LineString(e['p']); L=l.length; u=15.0
    while u+3<L-14: a,b=l.interpolate(u).coords[0],l.interpolate(u+3).coords[0]; wit.append(G.LineString([a,b]).buffer(.055,cap_style='flat')); u+=9 if e['k']!='ring' else 6
    # haaientanden waar een lagere weg op een hogere uitkomt
auto=[]; boom=[]; lamp=[]; heg=[]; schut=[]; hek=[]; pro=[]
for r,o,t,n_ in PK:
    for rij_,dn in((0,2.7),(1,13.7)):
        for j in range(13):
            c=o+t*(-16.9+2.6*(j+.5)); 
            if rij_==0 and abs(-16.9+2.6*(j+.5))<3.6: continue
            m=c+n_*dn; wit.append(G.LineString([c+t*1.3+n_*(dn-2.4),c+t*1.3+n_*(dn+2.4)]).buffer(.045,cap_style='flat'))
            if rng.random()<.62: f=n_*(1 if rij_ else -1)*(1 if rng.random()<.7 else -1); auto.append((*m,math.atan2(-f[0],-f[1])))
psp=prep(ps.buffer(.12))
for ei,e in enumerate(E):
    l=G.LineString(e['p']); L=l.length; k=K[e['k']]
    def op_(u,af):
        p=np.array(l.interpolate(u).coords[0]); t=np.array(l.interpolate(min(L,u+.6)).coords[0])-np.array(l.interpolate(max(0,u-.6)).coords[0]); t/=np.hypot(*t); return p+np.array([-t[1],t[0]])*af,t
    if e['k']=='straat':
        u=8.0; j=0
        while u<L-8:
            m,t=op_(u,2.4+1.0); q=G.Polygon([m-t*2.2-np.array([-t[1],t[0]])*.85,m+t*2.2-np.array([-t[1],t[0]])*.85,m+t*2.2+np.array([-t[1],t[0]])*.85,m-t*2.2+np.array([-t[1],t[0]])*.85])
            if psp.contains(q):
                j+=1
                if j%5==3: boom.append((*m,.9))
                elif rng.random()<.66: auto.append((*m,math.atan2(-t[0],-t[1])+(math.pi if rng.random()<.5 else 0)))
                u+=5.9
            else: u+=1.5
    if k[2] and e['k']!='polder':
        for s in(-1,1):
            u=17.0+4*(s>0)
            while u<L-16: m,t=op_(u,s*(k[0]/2+k[2]/2)); boom.append((*m,1.15)) if not wat.contains(G.Point(m)) else None; u+=15
    if e['k']=='polder':
        for s in(-1,1):
            u=12.0+6*(s>0)
            while u<L-12: m,t=op_(u,s*(k[0]/2+2.6)); boom.append((*m,1.3)) if not wat.buffer(1).contains(G.Point(m)) and rng.random()<.8 else None; u+=13
    st={'ring':30,'weg':32,'polder':60,'straat':25,'hof':20,'oud':19,'bedrijf':32}[e['k']]; u=st*.4; j=0
    while u<L-5:
        hoog=e['k'] in('ring','weg','polder','bedrijf'); s=1 if j%2 else -1
        if e['k']=='straat': s=-1
        ps_=2.05 if e['k']=='straat' and s>0 else 0; af=k[0]/2+ps_+(k[2]*.35 if k[2] else .35); m,t=op_(u,s*af); n_=np.array([-t[1],t[0]])*s; lamp.append((*m,math.atan2(-n_[0],-n_[1]),1 if hoog else 0)); u+=st; j+=1
def strooi(g,af,kans,s0,s1,minaf=None):
    if g.is_empty: return
    b=g.bounds; pg=prep(g); l=[]
    for _ in range(int((b[2]-b[0])*(b[3]-b[1])/(af*af)*1.3)):
        p=(rng.uniform(b[0],b[2]),rng.uniform(b[1],b[3]))
        if rng.random()<kans and pg.contains(G.Point(p)) and all((p[0]-q[0])**2+(p[1]-q[1])**2>af*af for q in l): l.append(p); boom.append((*p,rng.uniform(s0,s1)))
wijkg=O.unary_union([G.Polygon(w['p']) for w in W if w['dicht'] and w['k']=='straat']); vrijg=gras.buffer(-3.2)
strooi(vrijg.intersection(binnen),9,.8,1.0,1.4); strooi(vrijg.intersection(wijkg),11,.55,.8,1.2); strooi(vrijg.intersection(ster(400,330)).difference(binnen),13,.5,1.0,1.4)
kpl=O.unary_union([G.LineString([oever(y,136) for y in range(440,-400,-40)]).buffer(24)]); strooi(vrijg.intersection(kpl),10,.6,1.1,1.6)
for x,y,r in [(1450,300,90),(1470,-420,80),(2200,-300,130),(1420,620,90),(-420,190,60),(300,-120,70),(-250,-560,110),(1010,900,90),(620,780,60),(-60,-620,70),(900,-820,120)]: strooi(vrijg.intersection(G.Point(x*S,-y*S).buffer(r*S*1.3)),7.5,.8,1.0,1.5)
huis=[]; obb=[]; vr_=prep(O.unary_union([weg_al,O.unary_union([buf(lijn(w),K[w['k']][0]/2+.3) for w in W])]).intersection(weg_al).buffer(.12)); lamp=[q for q in lamp if not vr_.contains(G.Point(q[:2]))]; boom=[q for q in boom if not vr_.contains(G.Point(q[:2]))]
KLE=['pand','70','30','nieuw','loods','portiek','kerk','poort','station','museum','bus','muurtoren','klok','dorpskerk','brugtoren','poort2','kas']
for gi,g in enumerate(geb):
    X=np.array([math.cos(g['yaw']),-math.sin(g['yaw'])]); f=np.array([math.sin(g['yaw']),math.cos(g['yaw'])]); o=np.array(g['o'])
    if g['t'] in('poort','poort2','brugtoren'): huis.append((KLE.index(g['t']),0,*o,float(h(*o)),g['yaw'],0,gi)); continue
    ym=[]
    for i in range(g['n']):
        a=o+X*g['B']*i; c=[a+X*g['B']*u-f*g['D']*v+f*.3*(v==0) for u in(0,.5,1) for v in(0,)]; y=min(float(h(*q)) for q in c); ym.append(y); huis.append((KLE.index(g['t']),i,*a,y,g['yaw'],g['kl'],g.get('kr',0),g['B']))
    m=o+X*g['B']*g['n']/2-f*g['D']/2; obb.append((*m,*X,g['B']*g['n']/2,g['D']/2,min(ym)-1.5,max(ym)+{'loods':7,'portiek':12,'kerk':22,'pand':12,'bus':60,'klok':34,'museum':14,'muurtoren':12,'dorpskerk':12,'kas':4.6}.get(g['t'],9)))
    if g['tuin'] and g['t'] in('70','30','nieuw'):
        D_,T_=g['D'],g['tuin']
        for i in range(g['n']+1): a=o+X*g['B']*i-f*D_; schut.append((*a,*(a-f*T_)))
        a=o-f*(D_+T_); schut.append((*a,*(a+X*g['B']*g['n'])))
    if g['t'] in('70','30','nieuw') and g.get('voor',0)>3:
        for i in range(g['n']):
            if rng.random()<.5: a=o+X*(g['B']*i+1.6)+f*(g['voor']-.35); heg.append((*a,*(a+X*(g['B']-1.8)),int(rng.integers(3))))
heg=[q for q in heg if not vr_.intersects(G.LineString([q[:2],q[2:4]]))]
# leuningen op de bruggen
for pg in (deck.geoms if hasattr(deck,'geoms') else [deck]):
    if pg.geom_type!='Polygon' or pg.area<20: continue
    r=np.array(pg.exterior.coords); wb_=wat.boundary
    for a,b in zip(r[:-1],r[1:]):
        if np.hypot(*(b-a))>.05 and wb_.distance(G.Point((a+b)/2))>.35: hek.append((*a,*b))
print('auto',len(auto),'boom',len(boom),'lamp',len(lamp),'schut',len(schut),'hek',len(hek),'huis',len(huis),'%.0fs'%(time.time()-T0))
# ---------------------------------------------------------------- hoogte van de rand van vlakken en het rooster
lagen=[('asfalt',asf,-.07),('keper',kep,-.07),('elleboog',ell,-.07),('parkeer',O.unary_union([pvl,ps]),-.07),('betonlicht',band,0.0),('gras',eil.difference(O.unary_union([G.Point(0,0).buffer(.01)])),.05),('fietspad',fp,-.005),('tegel',stoep,0.0),('elleboog',dorp,-.004),('gras',gras,.0)]+[(m,g,.004) for m,g in tu.items()]+[('wit',O.unary_union(wit).intersection(weg_al),-.064)]
MAT=['asfalt','keper','elleboog','parkeer','betonlicht','gras','fietspad','tegel','terras','aarde','wit','water','beton','steenkade']
CX,CZ=60.0,120.0; kx0,kx1=round((GRENS.bounds[0])/60),round(GRENS.bounds[2]/60); kz0,kz1=round(GRENS.bounds[1]/120),round(GRENS.bounds[3]/120)
def polys(g): return [g] if g.geom_type=='Polygon' else [q for q in getattr(g,'geoms',[]) for q in polys(q)] if g.geom_type!='Polygon' and hasattr(g,'geoms') else []
def norm(x,z): e=1.0; gx_=(h(x+e,z)-h(x-e,z))/2; gz_=(h(x,z+e)-h(x,z-e))/2; n=np.stack([-gx_,np.ones_like(gx_),-gz_],-1); return n/np.linalg.norm(n,axis=-1,keepdims=True)
class M:
    def __init__(s): s.d={}
    def add(s,m,V,N,I): q=s.d.setdefault(m,[[],[],[],0]); q[0].append(V); q[1].append(N); q[2].append(np.asarray(I)+q[3]); q[3]+=len(V)
tegels={(x,z):M() for x in range(kx0,kx1+1) for z in range(kz0,kz1+1)}
CEL=7.5
for m,g,dh in lagen:
    ps_all=polys(g); tr=STRtree(ps_all); 
    for (kx,kz),T in tegels.items():
        bx=G.box(kx*60-30,kz*120-60,kx*60+30,kz*120+60); idx=tr.query(bx); 
        if not len(idx): continue
        c_=O.unary_union([ps_all[i].intersection(bx) for i in idx])
        for q0 in polys(c_):
            if q0.area<.004: continue
            b=q0.bounds
            for i in range(int((b[0]-kx*60+30)//CEL),int((b[2]-kx*60+30-1e-6)//CEL)+1):
                kol=q0.intersection(G.box(kx*60-30+i*CEL,b[1]-1,kx*60-30+(i+1)*CEL,b[3]+1))
                for q1 in polys(kol):
                    b1=q1.bounds
                    for j in range(int((b1[1]-kz*120+60)//CEL),int((b1[3]-kz*120+60-1e-6)//CEL)+1):
                        for q in polys(q1.intersection(G.box(b1[0]-1,kz*120-60+j*CEL,b1[2]+1,kz*120-60+(j+1)*CEL))):
                            if q.area<.002: continue
                            q=G.polygon.orient(q); rs=[np.array(r.coords)[:-1] for r in [q.exterior]+list(q.interiors)]; v=np.concatenate(rs); e_=np.cumsum([len(r) for r in rs]).astype(np.uint32); I=ear.triangulate_float64(v,e_)
                            if not len(I): continue
                            I=I.reshape(-1,3); a,b_,c=v[I[:,0]],v[I[:,1]],v[I[:,2]]; ar=(b_[:,0]-a[:,0])*(c[:,1]-a[:,1])-(b_[:,1]-a[:,1])*(c[:,0]-a[:,0]); I[ar<0]=I[ar<0][:,::-1]
                            T.add(m,np.c_[v[:,0]-kx*60,h(v[:,0],v[:,1])+dh,v[:,1]-kz*120],norm(v[:,0],v[:,1]),I)
print('grond %.0fs'%(time.time()-T0))
def wand(l,m,boven,onder,naar):
    """verticale vlakken langs lijnstukken; naar(a,b) geeft de kant waar je ze ziet"""
    for a,b in l:
        d=b-a; L=np.hypot(*d)
        if L<.02: continue
        n=max(1,int(np.ceil(L/6))); 
        for i in range(n):
            p,q=a+d*i/n,a+d*(i+1)/n; c=(p+q)/2; k=(round(c[0]/60),round(c[1]/120))
            if k not in tegels: continue
            N=np.array([-d[1],d[0]])/L*naar(p,q); y=[float(h(*p)),float(h(*q))]; o=np.array([k[0]*60,0,k[1]*120])
            V=np.array([[p[0],y[0]+boven,p[1]],[q[0],y[1]+boven,q[1]],[q[0],onder if onder<-.9 else y[1]+onder,q[1]],[p[0],onder if onder<-.9 else y[0]+onder,p[1]]])-o; I=[[0,1,2],[0,2,3]]; nn=np.cross(V[1]-V[0],V[2]-V[0]); 
            if nn@np.array([N[0],0,N[1]])>0: I=[[0,2,1],[0,3,2]]
            tegels[k].add(m,V,np.tile([N[0],0,N[1]],(4,1)),I)
def randen(g):
    for q in polys(g):
        for r in [q.exterior]+list(q.interiors): c=np.array(r.coords); yield from zip(c[:-1],c[1:])
pw=prep(weg_al); wand(randen(weg_al),'betonlicht',0.0,-.071,lambda p,q:(1 if pw.contains(G.Point((p+q)/2+np.array([-(q-p)[1],(q-p)[0]])/np.hypot(*(q-p))*.05)) else -1))
wat_s=wat.simplify(.05); pwa=prep(wat_s); kade=O.unary_union([gracht]).buffer(1.0)
naarw=lambda p,q:(1 if pwa.contains(G.Point((p+q)/2+np.array([-(q-p)[1],(q-p)[0]])/np.hypot(*(q-p))*.08)) else -1)
rl=list(randen(wat_s)); kp=prep(kade); wand([r for r in rl if kp.contains(G.Point((r[0]+r[1])/2))],'beton',.0,-1.9,naarw); wand([r for r in rl if not kp.contains(G.Point((r[0]+r[1])/2))],'aarde',.0,-1.9,naarw)
dk=prep(deck); wand([(np.array(s[:2]),np.array(s[2:])) for s in hek],'beton',.0,-.55,lambda p,q:(-1 if dk.contains(G.Point((p+q)/2+np.array([-(q-p)[1],(q-p)[0]])/np.hypot(*(q-p))*.08)) else 1))
for (kx,kz),T in tegels.items():
    bx=G.box(kx*60-30,kz*120-60,kx*60+30,kz*120+60)
    for q in polys(wat.intersection(bx).intersection(GRENS.buffer(60))):
        if q.area<.02: continue
        q=G.polygon.orient(q); rs=[np.array(r.coords)[:-1] for r in [q.exterior]+list(q.interiors)]; v=np.concatenate(rs); I=ear.triangulate_float64(v,np.cumsum([len(r) for r in rs]).astype(np.uint32)).reshape(-1,3); a,b_,c=v[I[:,0]],v[I[:,1]],v[I[:,2]]; ar=(b_[:,0]-a[:,0])*(c[:,1]-a[:,1])-(b_[:,1]-a[:,1])*(c[:,0]-a[:,0]); I[ar<0]=I[ar<0][:,::-1]; T.add('water',np.c_[v[:,0]-kx*60,np.full(len(v),WL),v[:,1]-kz*120],np.tile([0,1,0],(len(v),1)),I)
# ---------------------------------------------------------------- rooster met wat je onder je voeten hebt: 0 land 1 weg 2 water 3 fietspad
CEL2=.5; w_=int((GRENS.bounds[2]-GRENS.bounds[0])/CEL2); h_=int((GRENS.bounds[3]-GRENS.bounds[1])/CEL2); im=Image.new('L',(w_,h_),0); dr=ImageDraw.Draw(im)
def vul(g,k):
    for q in polys(g):
        dr.polygon([((x-GRENS.bounds[0])/CEL2,(y-GRENS.bounds[1])/CEL2) for x,y in q.exterior.coords],fill=k)
        for r in q.interiors: 
            m2=Image.new('L',(w_,h_),0); 
            dr.polygon([((x-GRENS.bounds[0])/CEL2,(y-GRENS.bounds[1])/CEL2) for x,y in r.coords],fill=0)
vul(wat,2)
im_w=Image.new('L',(w_,h_),0); d2=ImageDraw.Draw(im_w); X_,Y_=np.meshgrid(GRENS.bounds[0]+(np.arange(w_)+.5)*CEL2,GRENS.bounds[1]+(np.arange(h_)+.5)*CEL2); ras=np.zeros((h_,w_),np.uint8)
for g,k in((wat,2),(O.unary_union([stoep,fp,band]).intersection(wat),0),(weg_al,1),(stoep.difference(wat),4),(O.unary_union([gras,tual]),5)): shapely.prepare(g); ras[shapely.contains_xy(g,X_,Y_)]=k
# ---------------------------------------------------------------- wandelnet
pad=[]; einden={}; wv_=prep(weg_al.buffer(.05)); prep(stoep)
for ei,e in enumerate(E):
    k=K[e['k']]; l=G.LineString(e['p'])
    if e['k']=='polder' : continue
    for s in(-1,1):
        af=k[0]/2+(2.05 if e['k']=='straat' and s>0 else 0)+k[2]+k[3]+k[4]*.55; o=l.offset_curve(af*s)
        if e['k']=='straat':      # aan welke kant ligt de parkeerstrook? kies de lijn die het meest over de stoep loopt
            z_a=k[0]/2+k[4]*.55; kand=[l.offset_curve((z_a+x)*s) for x in(0,2.05)]; kand=[q for q in kand if q.geom_type=='LineString' and q.length>8]
            if not kand: continue
            o=kand[0] if len(kand)<2 or kand[0].intersection(weg_al).length<.12*kand[0].length else kand[1]
        if o.geom_type!='LineString' or o.length<8: continue
        c=np.array(o.coords)
        if np.hypot(*(c[0]-e['p'][0]))>np.hypot(*(c[-1]-e['p'][0])): c=c[::-1]
        o=G.LineString(c); L=o.length; 
        def eind(nd): return 1.0 if deg[nd]==1 else af+3.2
        ka,kb=[max([K[E[j]['k']][0]/2+K[E[j]['k']][2]+K[E[j]['k']][3]+K[E[j]['k']][4]*.55+(2.0 if E[j]['k']=='straat' else 0) for j in range(len(E)) if j!=ei and nd in(E[j]['a'],E[j]['b'])]+[1.0]) for nd in(e['a'],e['b'])]
        if L<ka+kb+4: continue
        q=[o.interpolate(u).coords[0] for u in np.linspace(ka,L-kb,max(2,int((L-ka-kb)/4)))]; 
        in_=[wv_.contains(G.Point(p)) for p in q]; N_=min(8,len(q)//2-1); va=max([x+1 for x in range(N_) if in_[x]]+[0]); tm=min([len(q)-1-x for x in range(N_) if in_[-1-x]]+[len(q)])      # niet op de rijweg beginnen of eindigen
        if all(in_): continue
        if tm-va>=2: q=q[va:tm]
        i=len(pad); pad.append(q); 
        for nd,z in((e['a'],0),(e['b'],1)): 
            p=np.array(q[0 if z==0 else -1])-kn[nd]; einden.setdefault(nd,[]).append((math.atan2(p[1],p[0]),i,z,ei,s))
pg_=prep(O.unary_union([G.LineString(q) for q in pad]).buffer(.45)); heg=[q for q in heg if not pg_.intersects(G.LineString([q[:2],q[2:4]]))]
link=[[[],[]] for _ in pad]
for nd,l in einden.items():
    l.sort()
    for j in range(len(l)):
        a,b=l[j],l[(j+1)%len(l)]
        if a is b: continue
        over=1 if a[3]==b[3] else 0
        if over and K[E[a[3]]['k']][0]>99: continue
        link[a[1]][a[2]].append((b[1],b[2],over)); link[b[1]][b[2]].append((a[1],a[2],over))
# ---------------------------------------------------------------- straatnaambordjes op de hoeken
naam=[]; stp=prep(stoep.difference(wv_.context).buffer(-.12)); pad_u=O.unary_union([G.LineString(q) for q in pad]); lp_=O.unary_union([G.Point(q[:2]) for q in lamp+boom])
for i,p in enumerate(kn):
    if deg[i]<3: continue
    al=set()
    for e in E:
        if i not in(e['a'],e['b']) or not e['naam'] or e['naam'] in al or e['k']=='hof': continue
        q=np.array(e['p']); q=q if e['a']==i else q[::-1]; l=G.LineString(q); beste=None
        for u in np.arange(5,22,.5):
            if u>l.length*.45: break
            c=np.array(l.interpolate(u).coords[0]); d=np.array(l.interpolate(u+.5).coords[0])-c; d/=np.hypot(*d); z=np.array([-d[1],d[0]])
            for s in(1,-1):
                for af in np.arange(2.4,9.6,.2):
                    r=c+z*s*af; P=G.Point(r)
                    if stp.contains(P) and pad_u.distance(P)>.42 and lp_.distance(P)>1.2 and (beste is None or u+af*.3<beste[0]): beste=(u+af*.3,r,d)
            if beste is not None and u>beste[0]: break
        if beste is None: continue
        al.add(e['naam']); d=beste[2]; naam.append((*beste[1],math.atan2(-d[1],d[0]),e['naam']))
print('naambordjes',len(naam))
kom=[]
def kom_(l,u,nm,gem):      # l loopt naar de plaats toe
    c=np.array(l.interpolate(u).coords[0]); d=np.array(l.interpolate(u+1).coords[0])-c; d/=np.hypot(*d); r=c+np.array([-d[1],d[0]])*(K['weg'][0]/2+.95); kom.append([round(float(r[0]),2),round(float(r[1]),2),round(math.atan2(-d[0],-d[1]),3),nm,gem])
for e in E:
    if e['k']!='polder': continue
    for nd in(e['a'],e['b']):
        if not any(f['k'] not in('polder',) and nd in(f['a'],f['b']) for f in E): continue
        q=np.array(e['p']); q=q if e['b']==nd else q[::-1]; l=G.LineString(q)
        if l.length>70: kom_(l,l.length-34,*(('Iesselmuden','gemeente Kampfen') if kn[nd][0]>560 else ('Bolle','gemeente Bolle')))
for i,c,r_ in KEER:
    if not r_: continue
    e=next(e for e in E if i in(e['a'],e['b'])); q=np.array(e['p']); q=q if e['a']==i else q[::-1]; kom_(G.LineString(q),46,'Bolle','gemeente Bolle')
for q_,rv,nm in((brugw,0,'Kampfen'),(brugw,1,'Iesselmuden'),(kring,0,'Kampfen'),(kring,1,'Kampfen')):
    q=np.array(q_)[::-1] if rv else np.array(q_); l=G.LineString(q); kom_(l,l.length-26 if q_ is brugw else 30,nm,'gemeente Kampfen')
# ---------------------------------------------------------------- wegwijzers: van elke grote kruising de kortste weg naar de drie plaatsen
import heapq
DOEL={0:np.argmin([np.hypot(*(p-np.array([-60*S,-30*S]))) for p in kn]),1:np.argmin([np.hypot(*(p-np.array([oever(10,11)[0]*S,-10*S]))) for p in kn]),2:np.argmin([np.hypot(*(p-np.array([1150*S,-20*S]))) for p in kn])}
EL=[G.LineString(e['p']).length*{'ring':1,'weg':1,'polder':1.05,'bedrijf':1.3,'straat':1.5,'oud':1.7,'hof':9}[e['k']] for e in E]
def afst(b):
    d={int(b):0.0}; h_=[(0.0,int(b))]
    while h_:
        c,n=heapq.heappop(h_)
        if c>d[n]: continue
        for e,l in zip(E,EL):
            if n in(e['a'],e['b']):
                m=e['b'] if e['a']==n else e['a']
                if c+l<d.get(m,1e9): d[m]=c+l; heapq.heappush(h_,(c+l,m))
    return d
AF={k:afst(b) for k,b in DOEL.items()}; wijzer=[]; hrd=prep(weg_al.buffer(.35)); vry=prep(O.unary_union([stoep,berm,gras]).difference(wat.buffer(.6)))
for i,p in enumerate(kn):
    ar=[(e,l) for e,l in zip(E,EL) if i in(e['a'],e['b'])]
    if len(ar)<3 or sum(e['k'] in('ring','weg','polder') for e,_ in ar)<2: continue
    b=[]
    for k in DOEL:
        if AF[k][i]<170: continue
        e=min(ar,key=lambda q:q[1]+AF[k][q[0]['b'] if q[0]['a']==i else q[0]['a']])[0]; q=np.array(e['p']); q=q if e['a']==i else q[::-1]; d=q[min(9,len(q)-1)]-q[0]; b.append([k,round(math.atan2(-d[1],d[0]),3)])
    best=None
    for a in np.arange(0,2*np.pi,.2):
        for r in np.arange(6,17,.5):
            c=p+np.array([math.cos(a),math.sin(a)])*r; P_=G.Point(c)
            if not hrd.contains(P_) and vry.contains(P_) and pad_u.distance(P_)>.7 and lp_.distance(P_)>1.6 and allg.distance(P_)>1.6 and fp.distance(P_)>.4 and (best is None or r<best[0]): best=(r,c)
    if best is not None and b: wijzer.append([round(float(best[1][0]),2),round(float(best[1][1]),2),b])
print('wegwijzers',len(wijzer))
muur=[]      # wat er over is van de stadsmuur
for a in range(60,136,3):
    if abs(a+1.5-91)<7 or a in(75,78,108): continue
    p,q=kadep(218,a),kadep(218,a+3); muur.append([round(v,2) for v in(p[0]*S,-p[1]*S,q[0]*S,-q[1]*S)])
print('komborden',len(kom),kom[:4])
# ---------------------------------------------------------------- schrijven
buf_=bytearray(); idx={}
for k,T in tegels.items():
    if not T.d: continue
    s=bytearray(struct.pack('<H',len(T.d)))
    for m,(V,N,I,_) in T.d.items():
        V=np.concatenate(V); N=np.concatenate(N); I=np.concatenate([np.asarray(i).reshape(-1) for i in I])
        # dubbele punten samenvoegen
        q=np.c_[np.round(V*[500,1000,500]).astype(np.int32),np.round(N*100).astype(np.int32)]; u,inv=np.unique(q,axis=0,return_inverse=True); I=inv.reshape(-1)[I]
        t=I.reshape(-1,3); t=t[(t[:,0]!=t[:,1])&(t[:,1]!=t[:,2])&(t[:,0]!=t[:,2])]
        s+=struct.pack('<HII',MAT.index(m),len(u),t.size); s+=np.clip(u[:,:3],-32768,32767).astype('<i2').tobytes()+u[:,3:].astype('i1').tobytes(); s+=(t.astype('<u2') if len(u)<65536 else t.astype('<u4')).tobytes()
    idx[k]=(len(buf_),len(s)); buf_+=s
print('grond bytes',len(buf_),'tegels',len(idx))
OBJ={f'{k[0]+100},{k[1]}':{} for k in tegels}
def erbij(n,l,xy=lambda r:(r[0],r[1])):
    for r in l:
        x,z=xy(r); k=f'{round(x/60)+100},{round(z/120)}'
        if k in OBJ: OBJ[k].setdefault(n,[]).append([round(float(v),3) for v in r])
erbij('h',huis,lambda r:(r[2],r[3])); erbij('o',obb); erbij('a',auto); erbij('b',boom); erbij('l',lamp); erbij('s',schut); erbij('g',heg); erbij('k',hek)
for x,z,y_,n_ in naam: k=f'{round(x/60)+100},{round(z/120)}'; OBJ[k].setdefault('n',[]).append([round(float(x),2),round(float(z),2),round(float(y_),3),n_])
net=dict(kn=[[round(float(a),2) for a in p] for p in kn],E=[dict(a=e['a'],b=e['b'],k=e['k'],n=e['naam'],p=[[round(float(v),2) for v in p] for p in e['p']]) for e in E],pad=[[[round(float(v),2) for v in p] for p in q] for q in pad],link=link,spoor=[[round(float(v),2) for v in p] for p in spoor],gat=[[round(q.x,1),round(q.y,1)] for q in gaten],hof=[[round(float(v),2) for v in p] for p in HOF],kom=kom,wijzer=wijzer,muur=muur,keer=[[int(i),round(float(c[0]),2),round(float(c[1]),2),int(r_)] for i,c,r_ in KEER],park=[[*(round(float(v),2) for v in o),*(round(float(v),3) for v in t),*(round(float(v),3) for v in n_)] for r,o,t,n_ in PK],water=[[[round(x,1),round(y,1)] for x,y in q.simplify(1).exterior.coords] for q in polys(wat)],K={k:v for k,v in K.items()},grens=[round(v,1) for v in GRENS.bounds],kerk=[float(v) for v in kerk.centroid.coords[0]])
def z_(b): return zlib.compress(bytes(b),9)
js=json.dumps(dict(net=net,obj=OBJ,idx={f'{k[0]+100},{k[1]}':v for k,v in idx.items()},hoog=[x0,z0,H0,nx,nz],ras=[GRENS.bounds[0],GRENS.bounds[1],CEL2,w_,h_]),separators=(',',':')).encode()
hh=np.round(HH*1000).astype('<i2').tobytes()
with open('bolle.dat','wb') as f:
    for b in(js,hh,ras.tobytes(),bytes(buf_)): c=z_(b); f.write(struct.pack('<II',len(b),len(c))+c); print(len(b),len(c))
print('klaar %.0fs'%(time.time()-T0),'paden',len(pad),'links',sum(len(a)+len(b) for a,b in link))
