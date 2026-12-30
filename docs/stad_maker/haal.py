import requests,json,sys,os,concurrent.futures as cf,time
GEB={'k':(188300,505900,193200,510300),'z':(198600,501700,204000,506400)}
CRS='http://www.opengis.net/def/crs/EPSG/0/28992'
BGT=['wegdeel','ondersteunendwegdeel','onbegroeidterreindeel','begroeidterreindeel','waterdeel','ondersteunendwaterdeel','overbruggingsdeel','tunneldeel','kunstwerkdeel_vlak','kunstwerkdeel_lijn','overigbouwwerk','scheiding_lijn','scheiding_vlak','paal','mast','bord','straatmeubilair','bak','kast','vegetatieobject_punt','vegetatieobject_lijn','vegetatieobject_vlak','spoor','openbareruimtelabel','pand_nummeraanduiding','weginrichtingselement_lijn','weginrichtingselement_vlak','weginrichtingselement_punt','gebouwinstallatie','installatie','put']
def get(s,u,**k):
    for i in range(6):
        try:
            r=s.get(u,timeout=90,**k)
            if r.status_code==200: return r
            if r.status_code in(400,404): print('fout',r.status_code,u[:160],r.text[:200]); return None
        except Exception as e: pass
        time.sleep(1.5*(i+1))
    print('opgegeven',u[:150]); return None
def cel(a):
    c,x,y,d=a; s=requests.Session(); u=f'https://api.pdok.nl/lv/bgt/ogc/v1/collections/{c}/items?f=json&crs={CRS}&bbox-crs={CRS}&bbox={x},{y},{x+d},{y+d}&limit=1000&datetime=2026-12-01T00:00:00Z'; l=[]
    while u:
        r=get(s,u)
        if r is None: break
        j=r.json(); l+=[dict(p={k:v for k,v in f['properties'].items() if v is not None and not k.endswith('_codespace') and not k.endswith('_leeg')},g=f['geometry']) for f in j['features'] if not f['properties'].get('eind_registratie') and not f['properties'].get('termination_date')]
        u=next((q['href'] for q in j.get('links',[]) if q['rel']=='next'),None)
    return l
if __name__=='__main__':
    g=sys.argv[1]; X0,Y0,X1,Y1=GEB[g]; D=550
    for c in (sys.argv[2:] or BGT):
        uit=f'ruw/bgt_{g}_{c}.json'
        if os.path.exists(uit): continue
        t=time.time(); cel_=[(c,x,y,D) for x in range(X0,X1,D) for y in range(Y0,Y1,D)]; d={}
        with cf.ThreadPoolExecutor(8) as p:
            for l in p.map(cel,cel_):
                for f in l: d[f['p'].get('lokaal_id',json.dumps(f['g']['coordinates'])[:80])]=f
        json.dump(list(d.values()),open(uit,'w')); print(g,c,len(d),'%.0fs'%(time.time()-t),flush=True)
