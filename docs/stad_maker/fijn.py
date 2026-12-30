"""Fijne grondhoogte (halve meter) bij keermuren, onderdoorgangen en bruggen. Het gewone rooster van 2 m smeert een muur uit tot een helling; hier blijft de grond aan elke kant van de muur vlak.
Uitvoer uit/fijn.pkl: {(kx,kz): int16 (241 z, 121 x) in cm} en uit/landhoofd.pkl: muren onder de uiteinden van een brug die niet in de kaart staan"""
import json,pickle,sys,shapely,shapely.geometry as G; from basis import *
from PIL import Image,ImageDraw
from scipy import ndimage as N
from shapely.strtree import STRtree
from collections import defaultdict
S=.5
class Fijn:
    """H zoals altijd, maar in de vakken met een fijn rooster daaruit"""
    def __init__(s,basis,F): s.b=basis; s.F=F; s.a=basis.a
    def __call__(s,x,z):
        y=np.array(s.b(x,z),float); X=np.broadcast_to(np.asarray(x,float),y.shape); Z=np.broadcast_to(np.asarray(z,float),y.shape)
        if not s.F: return y
        kx=np.floor(X/60+.5).astype(int); kz=np.floor(Z/120+.5).astype(int); flat=y.reshape(-1); xf=X.reshape(-1); zf=Z.reshape(-1); ks=np.c_[kx.reshape(-1),kz.reshape(-1)]
        for k in {tuple(q) for q in ks} if len(ks) else ():
            f=s.F.get(k)
            if f is None: continue
            m=(ks[:,0]==k[0])&(ks[:,1]==k[1]); u=np.clip((xf[m]-k[0]*60+30)/S,0,119.999); v=np.clip((zf[m]-k[1]*120+60)/S,0,239.999); i=u.astype(int); j=v.astype(int); a=u-i; b=v-j; g=f.astype(float)*.01
            flat[m]=(g[j,i]*(1-a)+g[j,i+1]*a)*(1-b)+(g[j+1,i]*(1-a)+g[j+1,i+1]*a)*b
        return flat.reshape(y.shape) if y.ndim else y
def geo(g,f): q=shapely.transform(G.shape(f),lambda a: np.c_[plan(g,a[:,0],a[:,1])]); return q if q.is_valid else shapely.make_valid(q)
def pol(q): return [q] if q.geom_type=='Polygon' else [y for x in getattr(q,'geoms',[]) for y in pol(x)]
def masker(l,x0,z0,nx,nz,rand=0.0):
    im=Image.new('L',(nx*2,nz*2),0); d=ImageDraw.Draw(im)
    for q in l:
        for p in pol(q.buffer(rand) if rand else q):
            T=lambda r:[((x-x0)/S*2+1,(z-z0)/S*2+1) for x,z in np.asarray(r.coords)[:,:2]]; d.polygon(T(p.exterior),fill=1)
            for r in p.interiors: d.polygon(T(r),fill=0)
    a=np.asarray(im).reshape(nz,2,nx,2); return a.max((1,3))>0
if __name__=='__main__':
    H=Rooster(np.load('uit/H2.npy'),GX0,GZ0,STAP); Dk,DEK=pickle.load(open('uit/dek2.pkl','rb')); F={}; LH=[]
    dkar=lambda x,z: np.array([Dk.get((int(np.floor(a)),int(np.floor(b))),np.nan) for a,b in zip(np.ravel(x),np.ravel(z))])
    for g in REG:
        A=np.load(f'uit/dtm_{g}.npy',mmap_mode='r'); lg=np.load(f'uit/leeg_{g}.npy',mmap_mode='r'); vx,vz,vx1,vz1=vlak(g); raw=Rooster(A,vx+.5,vz+.5,1.0)
        MU=[p for f in json.load(open(f'ruw/bgt_{g}_scheiding_vlak.json')) for p in pol(geo(g,f['g'])) if p.area>.15]; rel=[]
        for q in MU:      # alleen muren met een echt hoogteverschil
            r=q.exterior; n=max(2,int(r.length/1.5)); o=q.buffer(1.3).exterior; v=np.array([o.interpolate(t).coords[0] for t in np.linspace(0,o.length,n)]); y=raw(v[:,0],v[:,1])
            if y.max()-y.min()>.7: rel.append(q)
        # landhoofden: het einde van een brug, waar de grond ophoudt en de weg eronder begint
        lh=[]
        for d in DEK:
            for q in pol(d['g']):
                c=np.array(q.exterior.coords)[:,:2]; ct=q.centroid
                if not(vx<ct.x<vx1 and vz<ct.y<vz1): continue
                for a,b in zip(c[:-1],c[1:]):
                    L=np.hypot(*(b-a))
                    if L<2.0: continue
                    n=np.array([-(b-a)[1],(b-a)[0]])/L; n=n if q.contains(G.Point((a+b)/2+n*.05)) else -n; t=np.linspace(.15,.85,4)[:,None]; p=a+(b-a)*t; bin_=p+n*2.6; bu=p-n*1.6; yd=dkar(p[:,0]+n[0]*.8,p[:,1]+n[1]*.8)
                    if np.isnan(yd).all(): continue
                    hoog=np.abs(raw(bu[:,0],bu[:,1])-np.nanmedian(yd))<.8; laag=np.nanmedian(yd)-H(*(p+n*5.0).T)>1.6
                    if hoog.mean()>.7 and laag.mean()>.7: lh.append(G.LineString([a+n*.35,b+n*.35]).buffer(.15,cap_style='flat'))
        LH+= [(g,q) for q in lh]; al=rel+lh; t_=STRtree(al); wil=set()
        for q in al:
            b=q.buffer(7).bounds
            for x in range(int(np.floor(b[0]/60+.5)),int(np.floor(b[2]/60+.5))+1):
                for z in range(int(np.floor(b[1]/120+.5)),int(np.floor(b[3]/120+.5))+1): wil.add((x,z))
        dekpol=[d['g'] for d in DEK]; dt=STRtree(dekpol); print(g,'muren',len(MU),'met hoogteverschil',len(rel),'landhoofden',len(lh),'vakken',len(wil),flush=True)
        for k in sorted(wil):
            R=12.0; x0=k[0]*60-30-R; z0=k[1]*120-60-R; nx=int((60+2*R)/S)+1; nz=int((120+2*R)/S)+1; bx=G.box(x0,z0,x0+nx*S,z0+nz*S); X=x0+np.arange(nx)*S; Z=z0+np.arange(nz)*S; XX,ZZ=np.meshgrid(X,Z)
            W=masker([al[i] for i in t_.query(bx)],x0-S/2,z0-S/2,nx,nz,.12); D=masker([dekpol[i] for i in dt.query(bx)],x0-S/2,z0-S/2,nx,nz,.3); d=N.distance_transform_edt(~W)*S; h2=H(XX,ZZ); r1=raw(XX,ZZ); i=np.clip((XX-vx).astype(int),0,lg.shape[0]-1); j=np.clip((ZZ-vz).astype(int),0,lg.shape[1]-1); leeg=np.array(lg[i,j]); buiten=(XX<vx+1)|(XX>vx1-1)|(ZZ<vz+1)|(ZZ>vz1-1)
            w2=np.clip((d-2.5)/3.5,0,1); y=r1*(1-w2)+h2*w2; y=np.where(leeg|buiten|(np.abs(r1-h2)>3.0)&(d>2.5),h2,y); weet=~W&((d>.85)&~leeg|(d>2.6))&~D; y=np.where(weet,y,0.0)
            # vullen: gewogen gemiddelde van de buren, muren houden tegen
            lo=~W; w=weet.astype(float); u=y*w
            for sig in range(400):
                nw=np.zeros_like(w); nu=np.zeros_like(u)
                for ax,sh in((0,1),(0,-1),(1,1),(1,-1)):
                    a=np.roll(w,sh,ax)*np.roll(lo,sh,ax); b=np.roll(u,sh,ax)*np.roll(lo,sh,ax); nw+=a; nu+=b
                v=np.where(nw>0,nu/np.maximum(nw,1e-9),0); oud=np.where(w>0,u,0); u=np.where(weet,y,np.where(lo&(nw>0),v,0)); w=np.where(weet|(lo&(nw>0)),1.0,0.0)
                if sig>40 and sig%20==0 and np.abs(u-oud).max()<.004: break
            leegte=w<=0
            if leegte.any(): ii=N.distance_transform_edt(leegte,return_distances=False,return_indices=True); u=u[tuple(ii)]
            # gladstrijken aan elke kant apart
            lof=(~W).astype(float); gl=N.gaussian_filter(u*lof,1.2)/np.maximum(N.gaussian_filter(lof,1.2),1e-6); u=np.where(W,u,u*.4+gl*.6) if False else u
            r=int(R/S); F[k]=np.round(u[r:r+241,r:r+121]*100).clip(-32000,32000).astype('<i2')
    pickle.dump(F,open('uit/fijn.pkl','wb')); pickle.dump(LH,open('uit/landhoofd.pkl','wb')); print('fijn',len(F))
