"""De botsblokken van alle gebouwen en schuurtjes als veelhoeken: precies wat het spel ook gebruikt"""
import pickle,numpy as np,shapely,shapely.geometry as G
from lagen import geo,lees,deel
from basis import *
def blokken():
    u=[]
    for g in REG:
        for h in pickle.load(open(f'uit/huis_{g}.pkl','rb')):
            for d in h['obb']: m=np.array(d[:2]); a=np.array(d[2:4]); b=np.array([-a[1],a[0]]); u.append(G.Polygon([m+a*d[4]+b*d[5],m-a*d[4]+b*d[5],m-a*d[4]-b*d[5],m+a*d[4]-b*d[5]]))
        for f in lees(g,'overigbouwwerk'):
            t=next((str(f['p'][k]) for k in('plus_type','type','bgt_type') if f['p'].get(k) and f['p'][k]!='niet-bgt'),'')
            if t in('overkapping','open loods'): continue
            for q in deel(geo(g,f['g'])):
                if q.area>=1.5: u.append(q.simplify(.05).minimum_rotated_rectangle)
    return [q for q in u if q.geom_type=='Polygon']
