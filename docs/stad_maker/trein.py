"""Het spoor als doorlopende lijn met hoogte, elke 4 m een punt: het Kamper lijntje, in Kampfen en in Bolle. Uitvoer uit/trein.json"""
import json,pickle,shapely,shapely.geometry as G,shapely.ops as O,networkx as nx
from scipy.ndimage import gaussian_filter1d,median_filter
from lagen import geo,lees
from basis import *
H=Rooster(np.load('uit/H2.npy',mmap_mode='r'),GX0,GZ0,STAP); Dk,_=pickle.load(open('uit/dek2.pkl','rb')); U=[]
def y_(p): v=Dk.get((int(np.floor(p[0])),int(np.floor(p[1])))); return v if v is not None else float(H(*p))
EIND={'k':((1330,-75),(3195,560)),'z':((-1095,3050),(3133,6740))}
for g in REG:
    gr=nx.Graph(); ls=[]
    for f in lees(g,'spoor'):
        q=geo(g,f['g']); 
        for l in ([q] if q.geom_type=='LineString' else getattr(q,'geoms',[])): ls.append(np.array(l.coords)[:,:2])
    print(g,len(ls),[ [round(float(v)) for v in (*l[0],*l[-1])] for l in ls[:4]])
    pt={}
    def kn(p):
        k=(round(p[0]/1.5),round(p[1]/1.5))
        for a in(-1,0,1):
            for b in(-1,0,1):
                if (k[0]+a,k[1]+b) in pt: return (k[0]+a,k[1]+b)
        pt[k]=p; return k
    for l in ls:
        q=G.LineString(l); n=max(1,int(q.length/8)); s=[q.interpolate(v).coords[0][:2] for v in np.linspace(0,q.length,n+1)]
        for a,b in zip(s[:-1],s[1:]): x,y=kn(a),kn(b); gr.add_edge(x,y,w=np.hypot(a[0]-b[0],a[1]-b[1])) if x!=y else None
    P=np.array([pt[k] for k in gr]); K=list(gr); 
    # losse stukken aan elkaar (tot 30 m)
    comps=sorted(nx.connected_components(gr),key=len,reverse=True)
    from scipy.spatial import cKDTree
    T=cKDTree(P); ci={k:i for i,c in enumerate(comps) for k in c}
    for i,k in enumerate(K):
        for j in T.query_ball_point(P[i],26):
            if ci[K[j]]!=ci[k]: gr.add_edge(k,K[j],w=np.hypot(*(P[i]-P[j]))*4)
    a,b=[K[T.query(e)[1]] for e in EIND[g]]
    try: r=nx.shortest_path(gr,a,b,weight='w')
    except Exception as e: print('geen pad',g,e); continue
    q=G.LineString([pt[k] for k in r]).simplify(.8); n=int(q.length/4); s=np.array([q.interpolate(v).coords[0] for v in np.linspace(0,q.length,n+1)]); s=np.c_[gaussian_filter1d(s[:,0],3,mode='nearest'),gaussian_filter1d(s[:,1],3,mode='nearest')]; y=np.array([y_(p) for p in s]); y=gaussian_filter1d(median_filter(y,9,mode='nearest'),6,mode='nearest'); U.append([[round(float(p[0]),2),round(float(v),2),round(float(p[1]),2)] for p,v in zip(s,y)]); print(g,'spoor',round(q.length),'m',U[-1][0],U[-1][-1],'hoogte',y.min().round(1),y.max().round(1))
json.dump(U,open('uit/trein.json','w'))
