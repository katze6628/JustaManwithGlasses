import requests,json,sys,os,concurrent.futures as cf
from haal import GEB,get
g=sys.argv[1]; X0,Y0,X1,Y1=GEB[g]; s=requests.Session()
def wfs(url,typ,naam,D=600,extra=''):
    uit=f'ruw/{naam}_{g}.json'
    if os.path.exists(uit): return
    def c(a):
        x,y=a; l=[]; i=0
        while True:
            r=get(s,f'{url}?service=WFS&version=2.0.0&request=GetFeature&typeNames={typ}&count=1000&startIndex={i}&outputFormat=application/json&srsName=EPSG:28992&bbox={x},{y},{x+D},{y+D}'+extra)
            if r is None: break
            try: f=r.json()['features']
            except Exception as e: print('json',naam,r.text[:200]); break
            l+=f; i+=1000
            if len(f)<1000: return l
        return l
    d={}
    with cf.ThreadPoolExecutor(6) as p:
        for l in p.map(c,[(x,y) for x in range(X0,X1,D) for y in range(Y0,Y1,D)]):
            for f in l: d[f.get('id') or json.dumps(f['geometry'])[:90]]=dict(p=f['properties'],g=f['geometry'])
    json.dump(list(d.values()),open(uit,'w')); print(g,naam,len(d),flush=True)
wfs('https://service.pdok.nl/lv/bag/wfs/v2_0','bag:pand','pand'); wfs('https://service.pdok.nl/lv/bag/wfs/v2_0','bag:verblijfsobject','vbo'); wfs('https://service.pdok.nl/rws/nationaal-wegenbestand-wegen/wfs/v1_0','nwbwegen:wegvakken','nwb'); wfs('https://service.pdok.nl/kadaster/kadastralekaart/wfs/v5_0','kadastralekaart:Perceel','perceel')
# hoogte
def ahn(c):
    os.makedirs('ruw/ahn',exist_ok=True); D=1000
    def f(a):
        x,y=a; p=f'ruw/ahn/{g}_{c}_{x}_{y}.tif'
        if os.path.exists(p): return 0
        r=get(s,f'https://service.pdok.nl/rws/ahn/wcs/v1_0?service=WCS&version=2.0.1&request=GetCoverage&coverageId={c}_05m&subset=x({x},{x+D})&subset=y({y},{y+D})&format=image/tiff')
        if r is not None: open(p,'wb').write(r.content); return len(r.content)
        return -1
    with cf.ThreadPoolExecutor(4) as p: print(g,c,sum(p.map(f,[(x,y) for x in range(X0,X1,D) for y in range(Y0,Y1,D)])),flush=True)
ahn('dtm'); ahn('dsm')
