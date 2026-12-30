"""BGT-vlakken naar lijst: dict(g=polygoon in plan, m=materiaal, r=rasterkode, h=hoogte tov maaiveld, n=niveau, s=soort)"""
import shapely,shapely.geometry as G,shapely.ops as O,pickle,sys
from shapely.strtree import STRtree
from collections import Counter
from basis import *
HARD={'asfalt':'asfalt','gebakken klinkers':'keper','betonstraatstenen':'elleboog','tegels':'tegel','cementbeton':'beton','beton element':'beton','grasklinkers':'parkeer','puin':'aarde','sierbestrating':'tegel','gravel':'zand','grind':'zand','zand':'zand','open verharding':'elleboog','gesloten verharding':'asfalt','half verhard':'zand','onverhard':'zand','kunststof':'kunststof'}
WEG={'rijbaan lokale weg','rijbaan regionale weg','rijbaan autoweg','rijbaan autosnelweg','parkeervlak','OV-baan','overweg','woonerf','spoorbaan'}
def geo(g,f):
    q=shapely.transform(G.shape(f),lambda a: np.c_[plan(g,a[:,0],a[:,1])]); q=q if q.is_valid else shapely.make_valid(q); return q
def deel(q):
    if q.is_empty: return []
    if q.geom_type=='Polygon': return [q]
    return [x for y in getattr(q,'geoms',[]) for x in deel(y)]
def lees(g,c): p=f'ruw/bgt_{g}_{c}.json'; return json.load(open(p)) if os.path.exists(p) else []
def kies(c,p):
    b=p.get('plus_fysiek_voorkomen') or ''; f=p.get('fysiek_voorkomen') or ''; fu=p.get('functie') or ''; hm=HARD.get(b) or HARD.get(f) or 'tegel'
    if c=='wegdeel':
        if fu=='parkeervlak': return ('parkeer' if hm in('elleboog','keper','parkeer') else hm),1,-.07,'parkeer'
        if fu=='spoorbaan': return 'grind',0,0,'spoor'
        if fu in WEG: return hm,1,-.07,'weg' if fu!='OV-baan' else 'ov'
        if fu=='inrit': return hm,4,-.03,'inrit'
        if fu=='fietspad': return ('fietspad' if hm=='asfalt' else hm),3,-.01,'fiets'
        if 'trap' in fu: return hm,4,0,'trap'
        if fu=='voetgangersgebied': return hm,4,0,'plein'
        return hm,4,0,'stoep'
    if c=='ondersteunendwegdeel': return ('gras',5,0,'gras') if 'groen' in f else (hm,0,0,'berm')
    if c=='onbegroeidterreindeel':
        if f=='erf': return 'erf',0,0,'erf'
        return hm,0,0,'hard'
    if c=='begroeidterreindeel':
        if b in('heesters','planten','bosplantsoen','struikrozen','bodembedekkers') or f in('struiken',): return 'aarde',5,0,'struik:'+(b or f)
        if f in('loofbos','houtwal','gemengd bos','naaldbos'): return 'aarde',5,0,'bos'
        if f=='bouwland': return 'aarde',5,0,'akker'
        if f=='rietland': return 'gras',5,0,'riet'
        if f.startswith('grasland'): return 'gras',5,0,'wei'
        return 'gras',5,0,'gras'
    if c=='ondersteunendwaterdeel': return 'gras',5,0,'oever'
    if c=='waterdeel': return ('gras',5,-.1,'gras') if 'greppel' in str(p.get('bgt_type'))+str(p.get('type')) else ('water',2,0,'water')
if __name__=='__main__':
    for g in REG:
        L=[]; 
        for c in('wegdeel','ondersteunendwegdeel','onbegroeidterreindeel','begroeidterreindeel','ondersteunendwaterdeel','waterdeel'):
            for f in lees(g,c):
                p=f['p']; m,r,h,s=kies(c,p); n=int(p.get('relatieve_hoogteligging') or 0)
                q=geo(g,f['g']); q=q.simplify(.05,preserve_topology=True)
                for x in deel(q):
                    if x.area>.02: L.append(dict(g=x,m=m,r=r,h=h,n=n,s=s))
        # waterpeil per samenhangend water
        W=[i for i,q in enumerate(L) if q['s']=='water']; un=deel(O.unary_union([L[i]['g'].buffer(.3) for i in W])); t=STRtree(un)
        d=Rooster(np.load(f'uit/dtm_{g}.npy',mmap_mode='r'),vlak(g)[0]+.5,vlak(g)[1]+.5,1.0); lg=np.load(f'uit/leeg_{g}.npy'); x0,z0,_,_=vlak(g); peil=[]
        for u in un:
            r=u.buffer(1.4).exterior if u.geom_type=='Polygon' else None; k=np.array([r.interpolate(v).coords[0] for v in np.arange(0,r.length,3.0)]); i=np.clip((k[:,0]-x0).astype(int),0,lg.shape[0]-1); j=np.clip((k[:,1]-z0).astype(int),0,lg.shape[1]-1); ok=~lg[i,j]
            y=d(k[:,0],k[:,1]); y=y[ok] if ok.sum()>3 else y; peil.append(float(np.percentile(y,8))-.12)
        for i in W:
            j=[a for a in t.query(L[i]['g']) if un[a].intersects(L[i]['g'])]; L[i]['p']=peil[max(j,key=lambda a: un[a].area)] if j else -1.0
        gr=sorted(((u.area,round(p,2)) for u,p in zip(un,peil)),reverse=True)[:8]; print(g,len(L),Counter(q['s'].split(':')[0] for q in L).most_common(),gr,flush=True)
        pickle.dump(L,open(f'uit/lagen_{g}.pkl','wb'))
