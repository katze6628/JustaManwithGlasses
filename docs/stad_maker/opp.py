"""Een oppervlak (punten, normalen, raaklijnen, kleur, uv, uv2, driehoeken) direct in het ingepakte formaat van Godot 4 zetten."""
import numpy as np, struct
FMT=34896613439
def oct_(n):
    n=n/np.abs(n).sum(1,keepdims=True); o=n[:,:2].copy(); m=n[:,2]<0; a=n[m]; o[m,0]=(1-np.abs(a[:,1]))*np.where(a[:,0]>=0,1,-1); o[m,1]=(1-np.abs(a[:,0]))*np.where(a[:,1]>=0,1,-1); return o*.5+.5
def as_hoek(N,T):
    N=N/np.linalg.norm(N,axis=1,keepdims=True); T=T/np.linalg.norm(T,axis=1,keepdims=True); B=np.cross(N,T); B/=np.linalg.norm(B,axis=1,keepdims=True)
    R=np.stack([T,B,N],2); R=R   # rijen: x,y,z ; kolommen T,B,N
    # kwaternion, stabiel ook bij 180 graden
    m=R; t=np.einsum('nii->n',m); q=np.zeros((len(N),4)); 
    c=np.stack([1+m[:,0,0]-m[:,1,1]-m[:,2,2],1-m[:,0,0]+m[:,1,1]-m[:,2,2],1-m[:,0,0]-m[:,1,1]+m[:,2,2],1+t],1); k=c.argmax(1); i=np.arange(len(k)); s=np.sqrt(np.maximum(c[i,k],1e-12))*2
    a=m[:,2,1]-m[:,1,2]; b=m[:,0,2]-m[:,2,0]; d=m[:,1,0]-m[:,0,1]; xy=m[:,0,1]+m[:,1,0]; xz=m[:,0,2]+m[:,2,0]; yz=m[:,1,2]+m[:,2,1]
    Q=np.stack([np.stack([s/4,xy/s,xz/s,a/s],1),np.stack([xy/s,s/4,yz/s,b/s],1),np.stack([xz/s,yz/s,s/4,d/s],1),np.stack([a/s,b/s,d/s,s/4],1)],1)[i,k]
    Q*=np.where(Q[:,3:]<0,-1,1); h=2*np.arccos(np.clip(Q[:,3],-1,1)); v=Q[:,:3]; l=np.linalg.norm(v,axis=1,keepdims=True); v=np.where(l>1e-9,v/np.maximum(l,1e-9),np.array([[0,1.,0]])); return v,h
def oppervlak(V,N,T,U,C=None,U2=None,I=None):
    V=np.asarray(V,np.float64); a0=V.min(0); s=np.maximum(V.max(0)-a0,1e-4); ax,h=as_hoek(np.asarray(N,float),np.asarray(T,float)); w=np.clip(h/np.pi*.5+.5,.500008,1)
    f=lambda x: np.clip(np.floor(x*65535+.0),0,65535).astype('<u2')
    P=np.c_[f((V-a0)/s),f(w)[:,None]]; O=f(oct_(-ax)); U=np.asarray(U,float); us=np.maximum(np.abs(U).max(0),1e-4)*2; u=np.clip(np.round((U/us+.5)*65535),0,65535).astype('<u2')
    if C is None: C=np.ones((len(V),4))
    c=np.clip(np.round(np.asarray(C)*255),0,255).astype(np.uint8)
    if U2 is None: us2=np.array([0.,0.]); u2=np.full((len(V),2),32767,'<u2')
    else: U2=np.asarray(U2,float); us2=np.maximum(np.abs(U2).max(0),1e-4)*2; u2=np.clip(np.round((U2/us2+.5)*65535),0,65535).astype('<u2')
    A=np.concatenate([c,u.view(np.uint8).reshape(-1,4),u2.view(np.uint8).reshape(-1,4)],1)
    I=np.asarray(I).reshape(-1); ib=I.astype('<u2' if len(V)<=65535 else '<u4').tobytes()
    kop=struct.pack('<IIIII10f',len(V),len(I),len(P)*8+len(O)*4,A.size,len(ib),*a0,*s,*us,*us2)
    return kop+P.tobytes()+O.tobytes()+A.tobytes()+ib
if __name__=='__main__':
    V=[(24.01062,2.550075,27.73106),(25.26367,7.831626,-51.7492),(-0.83325,0.855091,-9.857883),(9.151428,4.470631,20.9977),(24.63504,2.504994,56.86563),(15.40462,5.205039,56.79669)]
    N=[(0,1,0),(1,0,0),(0.163004,-0.053334,-0.985183),(-0.690806,0.640035,-0.336367),(-0.701611,-0.434453,0.564794),(-0.643026,0.753484,0.137039)]
    T=np.array([1.0,0,0,0,0,-1.0,0.83054983615875,-0.53156918287277,0.1661964058876,0.39602652192116,-0.05428934842348,-0.91663283109665,-0.707370698452,0.52014601230621,-0.47861754894257,0.01224550511688,0.18903163075447,-0.98189461231232]).reshape(-1,3)
    U=[(-0.668518,2.282361),(8.946571,4.110436),(-2.495704,4.34507),(5.957599,0.87211),(6.980546,3.075831),(-2.552394,3.253376)]
    b=oppervlak(V,N,T,U,None,None,range(6))[60:]; e=bytes.fromhex('b4f3323e54bbffbfffffffff0000ffbf00000000bb62c3fff161ab8475aba7e9d4f98a3cffffaff1489f9d9fd5fff3e1ffffff7fff7f0000f21a48a34aee1d433de576e314ecf833')
    x=np.frombuffer(b[:72],'<u2').astype(int); y=np.frombuffer(e,'<u2').astype(int); print(np.abs(x-y)); print(x[24:],y[24:])
