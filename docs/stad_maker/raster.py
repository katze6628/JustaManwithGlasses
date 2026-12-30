"""Raster .5 m met wat er onder je voeten ligt (laag 0) en de dekken erboven (laag 1), plus dekhoogte. Hele wereld in twee memmaps."""
import pickle,shapely,shapely.geometry as G,shapely.ops as O
from PIL import Image,ImageDraw
from shapely.strtree import STRtree
from scipy.spatial import cKDTree
from scipy import ndimage as N
from lagen import geo,lees,deel
from basis import *
C=.5; nx=int((GX1-GX0)/C); nz=int((GZ1-GZ0)/C)
def teken(l,x0,z0,w,h,start=255):
    im=Image.new('L',(w,h),start); d=ImageDraw.Draw(im)
    for a,k in l: d.polygon([((x-x0)/C-.5,(z-z0)/C-.5) for x,z in a.exterior.coords],fill=k)
    return np.asarray(im)
if __name__=='__main__':
    R=np.full((nz,nx),5,np.uint8); H=np.load('uit/H.npy'); Dk={}; DEK=[]
    for g in REG:
        L=pickle.load(open(f'uit/lagen_{g}.pkl','rb')); x0,z0,x1,z1=vlak(g); w=int((x1-x0)/C); h=int((z1-z0)/C); d0=Rooster(np.load(f'uit/dtm_{g}.npy',mmap_mode='r'),x0+.5,z0+.5,1.0); ds=np.load(f'uit/dsm_{g}.npy',mmap_mode='r')
        # welke stukken liggen boven iets anders?
        lo=[q for q in L if q['s'] not in('erf','oever') or q['n']<0]; t=STRtree([q['g'] for q in lo]); dek=[]
        for q in L:
            q['dek']=0
            if q['n']<=-9: continue
            j=[a for a in t.query(q['g']) if lo[a]['n']<q['n'] and lo[a] is not q and lo[a]['g'].intersection(q['g']).area>max(1.0,.04*q['g'].area)] if q['n']>=0 else []
            j=[a for a in j if lo[a]['r'] in(1,2,3,4) or lo[a]['s'] in('spoor',)]
            if j: q['dek']=2 if any(lo[a]['r']!=2 for a in j) else 1; dek.append(q)
        # aangrenzende dekdelen (zelfde niveau) horen erbij
        for q in L:
            if q['n']>=1 and not q['dek']:
                if any(p['g'].distance(q['g'])<.3 and p['n']==q['n'] for p in dek if p['dek']==2): q['dek']=0
        pr=[ (p['p'],geo(g,p['g'])) for p in lees(g,'overbruggingsdeel')]
        l0=sorted([q for q in L if not q['dek']],key=lambda q:(q['n'],-q['g'].area)) ; a=teken([(q['g'],q['r']) for q in l0],x0,z0,w,h,0).copy()
        pd=[x for f in json.load(open(f'ruw/pand_{g}.json')) if f['p'].get('status','').startswith('Pand in') or 'Verbouwing' in f['p'].get('status','') for x in deel(geo(g,f['g']))]; pa=teken([(x,1) for x in pd],x0,z0,w,h,0); a[(pa==1)&(a!=2)&(a!=1)]=0
        i=int((x0-GX0)/C); j=int((z0-GZ0)/C); R[j:j+h,i:i+w]=a
        # dekken: hoogte per punt van 1 m uit het oppervlaktemodel, laagste kwart in 4 m omtrek, daarna glad, aan de landhoofden op maaiveld
        dl=[q for q in L if q['dek']]; un=deel(O.unary_union([q['g'].buffer(.05) for q in dl])) if dl else []; H_=Rooster(H,GX0,GZ0,STAP); lt=STRtree([q['g'] for q in l0])
        for q in dl: DEK.append(dict(g=q['g'],m=q['m'],r=q['r'],h=q['h'],s=q['s'],soort=q['dek'],reg=g))
        laag=[q['g'] for q in L if q['n']<0]; 
        for u in un:
            b=u.bounds; X,Z=np.meshgrid(np.arange(np.floor(b[0])-1,b[2]+2)+.5,np.arange(np.floor(b[1])-1,b[3]+2)+.5,indexing='ij'); m=shapely.contains_xy(u.buffer(.8),X,Z); P=np.c_[X[m],Z[m]]
            if not len(P): continue
            ix=np.clip((P[:,0]-x0).astype(int),0,ds.shape[0]-1); iz=np.clip((P[:,1]-z0).astype(int),0,ds.shape[1]-1); y=ds[ix,iz].astype(float); kt=cKDTree(P); nb=kt.query_ball_point(P,4.0); y=np.array([np.percentile(y[n],25) for n in nb]); 
            rand=deel(O.unary_union([l0[a]['g'] for a in lt.query(u.buffer(.4),predicate='intersects') if l0[a]['r'] in(1,3,4,0) and l0[a]['g'].intersection(u).area<=.5]))
            for a in lt.query(u.buffer(24.0),predicate='intersects'):
                q=l0[a]
                if q['r'] not in(1,3,4) or q['n']<0: continue
                s_=q['g'].intersection(u.buffer(24.0)).buffer(1.2); b2=s_.bounds; X2,Z2=np.meshgrid(np.arange(int((b2[0]-GX0)//2),int((b2[2]-GX0)//2)+2),np.arange(int((b2[1]-GZ0)//2),int((b2[3]-GZ0)//2)+2),indexing='ij'); xx=GX0+X2*2.; zz=GZ0+Z2*2.; m2=shapely.contains_xy(s_,xx,zz)&~shapely.contains_xy(u,xx,zz)
                for i2,j2,x2,z2 in zip(X2[m2],Z2[m2],xx[m2],zz[m2]):
                    i3=int(x2-x0); j3=int(z2-z0); w3=ds[max(i3-2,0):i3+3,max(j3-2,0):j3+3]
                    if w3.size: v3=float(np.percentile(w3,25)); H[i2,j2]=v3 if abs(v3-H[i2,j2])<3.0 else H[i2,j2]
            if rand:
                ru=O.unary_union(rand); dd=shapely.distance(shapely.points(P),ru); vast=dd<1.6; gy=H_(P[:,0],P[:,1]); w_=np.clip(1-dd/7.0,0,1); 
                if vast.any(): v=cKDTree(P[vast]).query(P)[1]; y=y*(1-w_)+gy[vast][v]*w_
            for _ in range(3): y=np.array([y[n].mean() for n in nb])
            for p,v in zip(P,y): Dk[(int(np.floor(p[0])),int(np.floor(p[1])))]=max(v,Dk.get((int(np.floor(p[0])),int(np.floor(p[1]))),-99))
        # verdiepte wegen (niveau -1): onder het dek loopt de bodem door
        for q in L:
            if q['n']<0 and q['r']!=2:
                b=q['g'].bounds; X,Z=np.meshgrid(np.arange(int((b[0]-GX0)//2),int((b[2]-GX0)//2)+2),np.arange(int((b[1]-GZ0)//2),int((b[3]-GZ0)//2)+2),indexing='ij'); xx=GX0+X*2.;zz=GZ0+Z*2.; m=shapely.contains_xy(q['g'].buffer(1.2),xx,zz); o=O.unary_union([p['g'] for p in dl if p['g'].intersects(q['g'])]) if dl else None
                if o is None or o.is_empty or not m.any(): continue
                bd=m&shapely.contains_xy(o.buffer(2.0),xx,zz); op=m&~bd
                if not bd.any(): continue
                ref=H[X[op],Z[op]]; lowest=np.percentile(ref,15) if op.any() else None; dek_=np.array([Dk.get((int(np.floor(a_)),int(np.floor(b_))),1.0) for a_,b_ in zip(xx[bd],zz[bd])]); H[X[bd],Z[bd]]=np.minimum(dek_-2.9,lowest) if lowest is not None else dek_-2.9
        pickle.dump(L,open(f'uit/lagen_{g}.pkl','wb')); print(g,'dekken',len(dl),'boven weg',sum(q['dek']==2 for q in dl),flush=True)
    np.save('uit/R.npy',R); np.save('uit/H2raw.npy',H); pickle.dump((Dk,DEK),open('uit/dek.pkl','wb')); print(np.bincount(R.ravel()), 'dekpunten',len(Dk))
