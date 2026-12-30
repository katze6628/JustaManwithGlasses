"""AHN naar hoogterooster (2 m), boomhoogte en dekhoogte (1 m)."""
import tifffile,glob,re,numpy as np,logging
from scipy import ndimage as N
from basis import *
logging.disable(50); os.makedirs('uit',exist_ok=True)
nx=int((GX1-GX0)/STAP)+1; nz=int((GZ1-GZ0)/STAP)+1; H=np.full((nx,nz),np.nan,np.float32)
def laad(g,c):
    r=REG[g]; W=int((r['X1']-r['X0'])); Hh=int(r['Y1']-r['Y0']); A=np.full((Hh*2,W*2),np.nan,np.float32)
    for f in glob.glob(f'ruw/ahn/{g}_{c}_*.tif'):
        x,y=map(int,re.findall(r'_(\d+)_(\d+)\.tif',f)[0]); a=tifffile.imread(f).astype(np.float32); a[(a>1e5)|(a<-50)]=np.nan
        D=2000; px=(x-r['X0'])*2; py=(r['Y1']-(y+1000))*2; a=a[:D,:D]
        sy=max(0,-py); ey=min(a.shape[0],Hh*2-py); sx=max(0,-px); ex=min(a.shape[1],W*2-px)
        if ey>sy and ex>sx: A[py+sy:py+ey,px+sx:px+ex]=a[sy:ey,sx:ex]
    return A
def vul(a):
    m=np.isnan(a); i=N.distance_transform_edt(m,return_distances=False,return_indices=True); return a[tuple(i)]
def blok(a,n,f):  # n x n samenvatten
    h,w=a.shape[0]//n*n,a.shape[1]//n*n; return f(a[:h,:w].reshape(h//n,n,w//n,n).transpose(0,2,1,3).reshape(h//n,w//n,n*n),axis=2)
import warnings; warnings.filterwarnings('ignore')
for g in REG:
    d=laad(g,'dtm'); s=laad(g,'dsm'); print(g,d.shape,'leeg dtm %.3f dsm %.3f'%(np.isnan(d).mean(),np.isnan(s).mean()),flush=True)
    d1=blok(d,2,np.nanmedian); s1=blok(s,2,np.nanmax); sm=blok(s,2,np.nanmedian); del d,s
    v=vul(d1); leeg=np.isnan(d1); gl=N.gaussian_filter(v,6); v=np.where(leeg&(N.distance_transform_edt(leeg)>3),gl,v)
    np.save(f'uit/dtm_{g}.npy',v.T); np.save(f'uit/leeg_{g}.npy',leeg.T); np.save(f'uit/chm_{g}.npy',np.where(np.isnan(s1),0,s1-v).astype(np.float32).T); np.save(f'uit/dsm_{g}.npy',np.where(np.isnan(sm),v,sm).astype(np.float32).T)
    f=N.gaussian_filter(v,1.0); x0,z0,x1,z1=vlak(g); R=Rooster(f.T,x0+.5,z0+.5,1.0)
    X=GX0+np.arange(nx)*STAP; Z=GZ0+np.arange(nz)*STAP; ix=np.flatnonzero((X>=x0)&(X<=x1)); iz=np.flatnonzero((Z>=z0)&(Z<=z1)); XX,ZZ=np.meshgrid(X[ix],Z[iz],indexing='ij'); H[np.ix_(ix,iz)]=R(XX,ZZ)
    print(g,'klaar',np.percentile(v,[1,10,50,90,99]).round(2),flush=True)
m=np.isnan(H); dist,i=N.distance_transform_edt(m,return_indices=True); V=H[tuple(i)]; gl=N.gaussian_filter(V,25); w=np.clip(dist*STAP/60,0,1); H=np.where(m,V*(1-w)+np.clip(gl,-.6,1.2)*w,H)
np.save('uit/H.npy',H.astype(np.float32)); print(H.shape,H.min(),H.max())
