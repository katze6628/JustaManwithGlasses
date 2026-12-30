"""Bolle: het stratenplan. Alles in meters, x = oost, z = zuid. Uitvoer: bolle.json (voor de plattegrond) en bolle.bin (voor het spel)."""
import numpy as np, json, struct, zlib, math
from scipy.interpolate import splprep, splev
from scipy.ndimage import gaussian_filter
import shapely, shapely.geometry as G, shapely.ops as O
from shapely import affinity as A
import mapbox_earcut as ear
S=.62; rng=np.random.default_rng(11)
def P(l): return [(x*S,-y*S) for x,y in l]
def glad(p,dicht=False,stap=2.0):
    p=np.array(p,float)
    if len(p)==2: n=max(2,int(np.hypot(*(p[1]-p[0]))/stap)+1); return np.linspace(p[0],p[1],n)
    if dicht: p=np.vstack([p,p[0]])
    tck,_=splprep(p.T,s=0,per=dicht,k=min(3,len(p)-1)); q=np.array(splev(np.linspace(0,1,1500),tck)).T
    d=np.r_[0,np.cumsum(np.hypot(*np.diff(q,axis=0).T))]; n=max(3,int(d[-1]/stap)+1); u=np.linspace(0,d[-1],n); return np.c_[np.interp(u,d,q[:,0]),np.interp(u,d,q[:,1])]
# klasse: rijbaan, materiaal, [berm], fietspad, stoep, vmax, rang, parkeerstrook
K={'ring':(6.8,'asfalt',1.8,2.2,2.0,13.9,4),'weg':(6.4,'asfalt',1.5,2.0,1.8,12.5,3),'polder':(5.6,'asfalt',1.6,0,0,14.5,2),'straat':(4.8,'keper',0,0,2.0,8.0,1),'hof':(4.4,'elleboog',0,0,1.5,4.5,0),'oud':(4.2,'keper',0,0,1.6,5.5,1),'bedrijf':(6.2,'asfalt',0,0,1.8,9.0,2)}
W=[]   # wegen: (naam, klasse, punten, dicht)
def weg(k,p,dicht=False,naam='',zij=(-1,1),huis=None): q=glad(P(p),dicht); W.append(dict(k=k,p=q,dicht=dicht,naam=naam,zij=zij,huis=huis)); return q
ring=weg('ring',[(-560,40),(-500,330),(-240,420),(120,400),(330,330),(420,60),(340,-270),(60,-360),(-280,-360),(-500,-230)],True,'Ring')
def op(q,x,y):   # dichtstbijzijnde punt van een weg, terug in plankoordinaten
    a=np.array([x*S,-y*S]); i=np.argmin(np.hypot(*(q-a).T)); return (q[i][0]/S,-q[i][1]/S)
R=lambda x,y: op(ring,x,y)
noord=weg('weg',[R(-240,420),(-262,560),(-330,730),(-300,930)],naam='Noorderweg'); oostw=weg('weg',[R(330,330),(420,420),(500,560),(560,820),(560,930)],naam='Plasweg'); west=weg('weg',[R(-560,40),(-740,10),(-960,-30),(-1100,-20),(-1180,120),(-1195,450),(-1185,720),(-1080,880),(-900,918)],naam='Rivierweg'); zuid=weg('weg',[R(60,-360),(66,-520),(40,-760),(24,-925)],naam='Zuiderweg')
snel=weg('weg',[(-900,918),(-700,935),op(noord,-300,930),(100,935),op(oostw,560,930),(900,900),(1240,930),(1620,900),(1900,915),(2060,840),(2100,680)],naam='Snelweg')
dijkw=weg('weg',[op(west,-1100,-20),(-1165,-160),(-1170,-400),(-1080,-600),(-1030,-780),(-880,-915),(-500,-940),op(zuid,24,-925)],naam='Zuiderdijk'); dijko=weg('weg',[op(zuid,24,-925),(400,-945),(900,-920),(1400,-905),(1650,-890),(1900,-830),(2020,-650),(1990,-450)],naam='Zuiderdijk')
apw=weg('polder',[R(420,60),(640,-20),(860,-90),(1050,-20),(1150,20)],naam='Iesselmuderweg'); rond=weg('polder',[op(apw,1150,20),(1330,110),(1420,330),(1300,560),(1120,640),(880,590),(700,560),op(oostw,500,560)],naam='Rondweg'); 
bw=weg('bedrijf',[R(330,-290),(420,-430),(430,-600),(430,-800)],naam='Bedrijvenweg'); b2=weg('bedrijf',[(180,-520),op(bw,425,-510),(690,-500)],naam='Ambachtsweg'); b3=weg('bedrijf',[(180,-690),op(bw,430,-690),(690,-680)],naam='Nijverheidsweg'); b4=weg('bedrijf',[op(b2,200,-520),op(b3,200,-690)],naam='Loodsweg'); zuo=weg('polder',[op(apw,1150,20),(1290,-130),(1240,-420),(1000,-640),op(b3,690,-680)],naam='Polderweg')
kasw=weg('bedrijf',[op(zuo,1240,-400),(1120,-400),(960,-385),(800,-420),op(b2,690,-500)],naam='Kassenweg',zij=())
# binnenstad
C=(-60,30)
hs=weg('oud',[(-60,-215),(-52,-100),(-30,20),(-56,130),(-66,262)],naam='Grotestraat'); ds=weg('oud',[(-292,62),(-170,45),op(hs,-30,20),(90,40),(214,22)],naam='Melkmarkt'); lus=weg('oud',[(-170,45),(-180,130),(-100,195),(20,185),(106,130),(108,40),(60,-90),(-54,-108),(-160,-60)],True,'Wal'); 
weg('straat',[tuple(hs_/S*np.array([1,-1])) for hs_ in (hs[0],)]+[(-66,-290),R(-70,-360)],naam='Poortbrug'); weg('straat',[(hs[-1][0]/S,-hs[-1][1]/S),(-62,340),R(-60,410)],naam='Kerkbrug'); weg('straat',[(ds[-1][0]/S,-ds[-1][1]/S),(300,34),R(415,40)],naam='Oosterbrug'); weg('straat',[(ds[0][0]/S,-ds[0][1]/S),(-420,58),R(-560,50)],naam='Westerbrug')
steeg=weg('oud',[op(lus,-180,130),(-110,120),op(hs,-56,130),(30,120),op(lus,106,130)],naam='Kerkstraat')
# woonwijken: een kronkelende lus, doorsteken en hofjes
HOF=[]
def hof(q,i,kant,l,k='straat'):
    p=q[i]; t=q[(i+2)%len(q)]-q[i-2]; t/=np.hypot(*t); n=np.array([-t[1],t[0]])*kant; b=rng.normal()*.35; e=p+n*l*S*1.25+t*l*S*b; m=p+n*l*S*.6+t*l*S*b*.2; w=glad([p,m,e])
    if any(np.hypot(*(v['p']-e).T).min()<(15 if v['k'] in('straat','hof') else 24) for v in W) or min(np.hypot(*(h_-e)) for h_ in HOF+[np.array([1e9,0])])<30: return
    W.append(dict(k='hof',p=w,dicht=False,naam='')); HOF.append(e)
def wijk(lus_,takken,naam):
    q=weg('straat',lus_,True,naam)
    for i,kant,l in takken: hof(q,int(i*len(q))%len(q),-kant,l)
    return q
nw=wijk([(-745,385),(-640,440),(-540,370),(-420,420),(-370,560),(-430,650),(-370,770),(-500,830),(-610,750),(-740,800),(-815,660),(-745,540)],[(.05,-1,55),(.14,1,50),(.25,-1,60),(.36,1,45),(.46,-1,60),(.58,1,50),(.68,-1,55),(.80,1,45),(.93,-1,55)],'Merelhof')
weg('straat',[op(nw,-745,540),(-640,590),(-540,560),op(nw,-430,640)],naam='Lijsterpad'); weg('straat',[op(nw,-420,420),(-415,385),R(-420,375)],naam='Merelweg')
bo=wijk([(-130,500),(0,545),(110,480),(250,520),(355,620),(280,710),(330,810),(170,850),(60,785),(-70,840),(-155,720),(-90,610)],[(.07,1,50),(.17,-1,60),(.30,1,50),(.43,1,45),(.56,-1,55),(.67,1,45),(.79,-1,55),(.93,1,45)],'Bolsterlaan')
weg('straat',[op(bo,-90,610),(40,655),(150,620),op(bo,280,710)],naam='Bolsterpad'); weg('straat',[op(bo,-20,540),(-40,470),R(-30,415)],naam='Bolsterweg')
zw=wijk([(-840,-420),(-740,-475),(-640,-440),(-550,-540),(-600,-640),(-510,-740),(-620,-850),(-730,-795),(-840,-840),(-910,-700),(-850,-570)],[(.05,-1,50),(.17,1,50),(.31,-1,60),(.45,1,50),(.56,-1,55),(.70,1,50),(.86,-1,55)],'Zwaluwstraat')
weg('straat',[op(zw,-850,-570),(-750,-620),(-680,-590),op(zw,-600,-640)],naam='Mussenstraat'); weg('straat',[R(-500,-230),(-640,-215),(-780,-280),op(zw,-840,-420)],naam='Zuidwesterweg')
oo=wijk([(530,70),(620,55),(690,150),(765,195),(750,320),(640,330),(560,390),(490,290),(540,190)],[(.13,1,45),(.34,1,45),(.56,-1,50),(.80,1,40)],'Dennenlaan'); weg('straat',[R(418,140),(470,150),op(oo,530,150)],naam='Dennenweg')
ap=wijk([(1100,-40),(1230,-75),(1330,30),(1290,150),(1150,150),(1070,60)],[(.30,1,45),(.72,1,45)],'Dorpsstraat')
# de kade aan de noordkant van de gracht: huizen aan het water
def kadep(r,a): return (-60+r*1.05*math.cos(math.radians(a)),30+r*.92*math.sin(math.radians(a)))
kd=weg('oud',[R(-545,215),(-430,205),kadep(263,146)]+[kadep(263,a) for a in range(136,40,-10)]+[kadep(265,34),(270,190),R(395,215)],naam='Gerritsgracht',zij=(-1,))
# ------------------------------------------------ Kampfen, aan de overkant van de Iessel
iessel_l=glad(P([(1790,-1150),(1660,-560),(1605,-150),(1592,150),(1625,480),(1700,800),(1790,1150)])); IB=34.0
def oever(y,af): a=iessel_l[np.argmin(np.abs(iessel_l[:,1]+y*S))]; return (a[0]/S+(IB+af)/S,y)      # punt af meter ten oosten van de waterkant
kade2=weg('straat',[oever(y,11.0) for y in (500,360,250,130,10,-110,-200,-320,-440)],naam='Iesselkade',zij=(-1,),huis='pand')
lang=weg('oud',[oever(y,11.0+37.5) for y in (500,360,250,130,10,-110,-200,-320,-440)],naam='Lange Straat',huis='pand')
burg=weg('oud',[oever(y,11.0+75) for y in (500,360,250,130,10,-110,-200,-320,-440)],naam='Burgwal',zij=(1,),huis='pand')
def opk(q,y): return op(q,*oever(y,11.0 if q is kade2 else 86.0))
kring=weg('weg',[(2100,680),(2075,560),(2010,430),(1965,130),(1985,-150),(1990,-300),(1990,-450)],naam='Kampferring')
for y,nm in ((500,'Noordstraat'),(250,'Klokkensteeg'),(-200,'Vissteeg'),(-440,'Zuidstraat')):
    e=[opk(kade2,y),opk(burg,y)]; 
    if y==250: e.append(op(kring,1985,262))
    if y==500: e.append(op(kring,2050,510))
    if y==-440: e.append(op(kring,1990,-425))
    weg('oud',e,naam=nm,huis='pand')
brugw=weg('weg',[op(rond,1335,118),(1395,85),(1460,40),(1530,14),(1592,10),opk(kade2,10)],naam='Stadsbrug')
weg('oud',[opk(kade2,10),opk(burg,10),op(kring,1968,10)],naam='Brugstraat',huis='pand')
ka=wijk([(2110,40),(2200,20),(2300,90),(2340,230),(2270,360),(2160,380),(2090,290),(2130,160)],[(.12,1,45),(.33,1,45),(.52,-1,50),(.78,-1,40)],'Zilverstraat'); weg('straat',[op(kring,1968,170),(2040,175),op(ka,2130,160)],naam='Koperstraat')
# ------------------------------------------------ water, spoor
def ster(r0,r1,n=10,glad_=None):
    l=[]
    for i in range(720):
        a=np.pi/2+.1+i*np.pi/360; u=(i/720*n*2); j=int(u); f=u-j; ra,rb=(r0,r1) if j%2==0 else (r1,r0); pa,pb=[np.array([rr*np.cos(np.pi/2+.1+(j+k_)*np.pi/n),rr*np.sin(np.pi/2+.1+(j+k_)*np.pi/n)]) for rr,k_ in((ra,0),(rb,1))]; q=pa+(pb-pa)*f
        if glad_:      # aan de noordkant geen punten maar een vloeiende gracht
            g=np.degrees(np.arctan2(q[1],q[0]))%360; w=np.clip((g-26)/14,0,1)*np.clip((156-g)/14,0,1); rn=np.hypot(*q); q=q/rn*(rn*(1-w)+glad_*w)
        l.append(((-60+q[0]*1.05)*S,-(30+q[1]*.92)*S))
    return G.Polygon(l)
binnen=ster(268,208,glad_=222); gracht=ster(318,248,glad_=248).buffer(-4).buffer(4).difference(binnen)
rivier=G.LineString(glad(P([(-1330,-700),(-1130,-560),(-1020,-250),(-910,60),(-950,420),(-1090,800),(-1060,1090)]))).buffer(27); iessel=G.LineString(iessel_l).buffer(IB); burgel=G.LineString(P([oever(y,11.0+75+13.5) for y in (455,360,250,130,10,-110,-200,-320,-385)])).buffer(4.6); arm=G.LineString(glad(P([(-930,120),(-760,150),(-640,110),(-470,95),(-330,70)]))).buffer(8)
plas=G.Polygon(glad(P([(700,640),(860,660),(960,760),(860,850),(700,830),(630,730)]),True))
sloten=[G.LineString(P([(780+i*70,-960),(800+i*70,430-i*10)])).buffer(1.1) for i in range(12)]
spoor=glad(P([(-1330,-180),(-820,-180),(-430,-400),(-100,-440),(260,-395),(800,-250),(1100,-262),(1420,-250)]))
GRENS=G.box(-1240*S,-965*S,2420*S,1006*S)
# ------------------------------------------------ hoogte
H0=4.0; x0,z0=-1300*S,-1000*S; nx,nz=int((2500*S-x0)/H0)+2,int((1020*S-z0)/H0)+2; gx=x0+np.arange(nx)*H0; gz=z0+np.arange(nz)*H0; XX,ZZ=np.meshgrid(gx,gz,indexing='ij')
def ss(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
pts=shapely.points(XX,ZZ)
n=gaussian_filter(rng.normal(size=XX.shape),16); n/=n.std(); HH=.32*n
rc=np.hypot((XX+60*S)/1.05,(ZZ+30*S)/.92); terp=1-ss(215*S,262*S,rc); HH=HH*(1-ss(300*S,200*S,rc))+2.2*(1-ss(120*S,250*S,rc))
d=shapely.distance(rivier,pts); HH=np.maximum(HH*ss(0,30,d),0)+3.0*ss(13,7,np.abs(d-10))*(XX>-1200*S)*0+np.where(True,2.6*np.exp(-((d-14)/6.0)**2),0)
di=shapely.distance(iessel,pts); HH=np.maximum(HH*ss(0,22,di),0)+2.8*np.exp(-((di-26)/7.0)**2)      # uiterwaard en dan de dijk
kx=XX/S-np.interp(-ZZ/S,[-1150,-560,-150,150,480,800,1150],[1790,1660,1605,1592,1625,1700,1790]); kf=ss(20,50,kx)*(1-ss(330,420,kx))*(1-ss(500,640,np.abs(-ZZ/S-25))); HH=HH*(1-kf)+1.7*kf      # Kampfen ligt op een lage oeverwal
bl=G.LineString(brugw['p'] if isinstance(brugw,dict) else brugw); bd=shapely.distance(bl,pts); bu=shapely.line_locate_point(bl,pts); u0,u1=[bl.project(q) for q in sorted([g_ for g_ in getattr(bl.intersection(iessel.boundary),'geoms',[])],key=lambda q:bl.project(q))][:2]; bh=5.2*ss(u0-75,u0+6,bu)*(1-ss(u1-14,u1+13,bu))+0*bu; bh=np.maximum(bh,1.7*ss(u1-20,u1,bu)); HH=np.where(bd<17,np.maximum(HH,bh*(1-ss(9.5,17,bd))),HH)
db=np.hypot(XX-120*S,ZZ+650*S); HH+=2.4*np.exp(-(db/(170*S))**2)
al=O.unary_union([G.LineString(w['p']) for w in W]); 
wz=O.unary_union([G.LineString(w['p']).buffer(K[w['k']][0]/2+K[w['k']][2]+K[w['k']][3]+K[w['k']][4]+1) for w in W])
# spoordijk: vier meter hoog, met openingen waar een weg eronderdoor gaat
sl=G.LineString(spoor); ds_=shapely.distance(sl,pts); door=[p for p in (sl.intersection(G.LineString(np.vstack([w['p'],w['p'][:1]]) if w['dicht'] else w['p'])) for w in W) if not p.is_empty]
gaten=[]
for p in door: gaten+= [p] if p.geom_type=='Point' else [q for q in getattr(p,'geoms',[]) if q.geom_type=='Point']
gat=O.unary_union(gaten) if gaten else G.Point(9e9,9e9); dg=shapely.distance(gat,pts); station=G.Point(-60*S,430*S); 
dijk=4.2*(1-ss(4.5,13,ds_))*ss(12,24,dg); HH=np.maximum(HH*(1-ss(16,6,ds_)*.0),dijk)
# het water ligt laag, wegen glad
HH=gaussian_filter(HH,.6); HH=np.clip(HH,-.3,6)
wat=O.unary_union([gracht,rivier,iessel,burgel.difference(iessel.buffer(5)),arm.difference(binnen),plas]+sloten); 
def h(x,z):
    u=np.clip((np.asarray(x)-x0)/H0,0,nx-1.001); v=np.clip((np.asarray(z)-z0)/H0,0,nz-1.001); i=u.astype(int); j=v.astype(int); a=u-i; b=v-j
    return HH[i,j]*(1-a)*(1-b)+HH[i+1,j]*a*(1-b)+HH[i,j+1]*(1-a)*b+HH[i+1,j+1]*a*b
print('hoogte',HH.shape,HH.min(),HH.max(),'spoorgaten',len(gaten),'weg totaal %.1f km'%(sum(G.LineString(w['p']).length for w in W)/1000))
