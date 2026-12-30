import requests,json,os,sys,math,concurrent.futures as cf
from urllib.parse import urljoin
B='https://api.pdok.nl/kadaster/3d-basisvoorziening/ogc/v1/collections/gebouwen/3dtiles'
from pyproj import Transformer
inv=Transformer.from_crs(28992,4326,always_xy=True)
def crawl(naam,x0,y0,x1,y1):
    a=[inv.transform(x,y) for x,y in((x0,y0),(x1,y0),(x0,y1),(x1,y1))]; W,E_=min(p[0] for p in a),max(p[0] for p in a); S,N=min(p[1] for p in a),max(p[1] for p in a); W,S,E_,N=[math.radians(v) for v in(W,S,E_,N)]
    s=requests.Session(); r=s.get(B+'?f=json',timeout=60); base=r.url.split('?')[0]; uit=[]; 
    if not base.endswith('/'): base=base.rsplit('/',1)[0]+'/' if base.endswith('.json') else base+'/'
    st=[(base,r.json()['root'],None)]
    while st:
        b,n,T=st.pop(); g=n['boundingVolume'].get('region')
        if g and (g[0]>E_ or g[2]<W or g[1]>N or g[3]<S): continue
        T=n.get('transform',T); u=n.get('content',{}).get('uri') 
        if u and u.endswith('.json') or u and '.json' in u: 
            q=urljoin(b,u); j=s.get(q,timeout=60).json(); st.append((q,j['root'],T)); continue
        if u and (not n.get('children') or n['geometricError']==0): uit.append((urljoin(b,u),n.get('geometricError'),T))
        elif u: uit.append((urljoin(b,u),n['geometricError'],T))
        for c in n.get('children',[]): st.append((b,c,T))
    json.dump(uit,open(f'ruw/{naam}_tiles.json','w')); return uit
if __name__=='__main__':
    n=sys.argv[1]; u=crawl(n,*map(float,sys.argv[2:6])); from collections import Counter; print(len(u),Counter(x[1] for x in u)); print(u[0][0])
