"""Wegen vlak trekken: het lengteprofiel van elke straat wordt glad, het dwarsprofiel recht. H2raw -> H2"""
import pickle,shapely.geometry as G
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter1d
from PIL import Image,ImageDraw
from basis import *
Dk,DEK_=pickle.load(open('uit/dek.pkl','rb')); RC=np.load('uit/R.npy',mmap_mode='r'); code=lambda p: RC[min(int((p[1]-GZ0)*2),RC.shape[0]-1),min(int((p[0]-GX0)*2),RC.shape[1]-1)]; OD=[]; HI=[]; dv=lambda p: Dk.get((int(np.floor(p[0])),int(np.floor(p[1]))))
def boven_of_onder(dd,y,s,hi):
    """gaat de straat over het viaduct of eronderdoor? De kaart zegt het niet altijd; de rustigste hoogtelijn wint"""
    dd=list(dd); n=len(dd); i=0
    while i<n:
        if dd[i] is None or not(dd[i]-y[i]>1.8 and code(s[i]) in(1,3,4)): i+=1; continue
        j=i
        while j+1<n and dd[j+1] is not None: j+=1
        i0=i
        while i0>0 and dd[i0-1] is not None: i0-=1
        a,b=max(0,i0-8),min(n,j+9); tv=lambda v: np.abs(np.diff(v)).sum(); over=tv(np.r_[y[a:i0],[dd[k] for k in range(i0,j+1)],y[j+1:b]]); onder=tv(y[a:b])
        if not hi and onder<=over+.3:
            for k in range(i0,j+1): dd[k]=None
        i=j+1
    return dd
def kade(H):
    """harde kades blijven recht tot aan het water: hoogte van de kade zelf, niet halverwege de bodem"""
    Rm=np.load('uit/R.npy',mmap_mode='r'); a,b=H.shape[0]-1,H.shape[1]-1
    def blok(f): m=np.zeros((a+2,b+2),bool); m[1:-1,1:-1]=f(np.asarray(Rm).T).reshape(a,4,b,4).any((1,3)); return m[:-1,:-1]|m[1:,:-1]|m[:-1,1:]|m[1:,1:]
    w=blok(lambda r:r==2); h=blok(lambda r:(r==0)|(r==1)|(r==3)|(r==4)); veilig=h&~w; doel=np.argwhere(h&w); v=np.argwhere(veilig); D,k=cKDTree(v).query(doel,distance_upper_bound=3.2); ok=np.isfinite(D); doel=doel[ok]; n=H[tuple(v[k[ok]].T)]; o=H[tuple(doel.T)]; m=(n>o)&(n-o<6); H[tuple(doel[m].T)]=n[m]
    # het dek van een brug sluit aan op de opgehoogde kade
    kp=np.c_[GX0+doel[m][:,0]*STAP,GZ0+doel[m][:,1]*STAP]; vrij=np.array([(int(np.floor(a)),int(np.floor(b))) not in Dk for a,b in kp]); kp=kp[vrij]; kn=n[m][vrij]; ks=(n-o)[m][vrij]; dk=np.array(list(Dk)); dv_=np.array(list(Dk.values())); D2,k2=cKDTree(kp).query(dk+.5,distance_upper_bound=7.0); ok2=np.isfinite(D2); k2=np.minimum(k2,len(kp)-1); g=np.clip(1-D2/7,0,1)*ok2*(np.abs(kn[k2]-dv_)<1.0)*(kn[k2]>dv_); nv=dv_+(kn[k2]-dv_)*np.nan_to_num(g)
    for a,v in zip(dk[g>0],nv[g>0]): Dk[(int(a[0]),int(a[1]))]=float(v)
    print('dek langs kade',int((g>0).sum())); print('kade',m.sum(),'opgehoogd %.2f'%(n-o)[m].mean()); return H
def pukkels(H):
    """bij bruggen is de hoogte uit het gemeten oppervlak genomen; een auto of struik geeft daar een losse bult"""
    from scipy.ndimage import median_filter
    B0=np.load('uit/H.npy',mmap_mode='r'); m=np.abs(H-B0)>.2; md=median_filter(H,5); x=m&(np.abs(H-md)>.3); H[x]=md[x]; print('pukkels weg',int(x.sum())); return H
H=kade(pukkels(np.load('uit/H2raw.npy').astype(np.float32))); R=Rooster(H,GX0,GZ0,STAP); NET=pickle.load(open('uit/net.pkl','rb')); P=[];Y=[];W=[]; im=Image.new('L',(H.shape[0],H.shape[1]),0); d=ImageDraw.Draw(im)
for e in NET['E']+NET['dood']:
    if e['L']<4: continue
    hi=e['niv']>0
    l=G.LineString(e['p']); n=max(3,int(l.length)+1); s=np.array([l.interpolate(v).coords[0] for v in np.linspace(0,l.length,n)]); t=np.gradient(s,axis=0); t/=np.maximum(np.hypot(*t.T)[:,None],1e-6); nn=np.c_[-t[:,1],t[:,0]]; w=min(e['w'],9)
    y=np.median([R(*(s+nn*o).T) for o in(-w*.3,0,w*.3)],0); dd=[dv(q) for q in s]; dd=boven_of_onder(dd,y,s,hi); op=np.array([a is not None for a in dd]); hoog=np.array([a is not None and a-b>1.8 and code(q)!=2 for a,b,q in zip(dd,y,s)]); y=np.array([a if a is not None else b for a,b in zip(dd,y)]); y=gaussian_filter1d(y,min(4.0,n/5),mode='nearest'); OD.append(op); HI.append(np.full(n,hi)|hoog); P.append(s); Y.append(y); W.append(np.full(n,w/2)); d.line([((x-GX0)/2,(z-GZ0)/2) for x,z in s],fill=1,width=int(w/2)+4)
P=np.concatenate(P);Y=np.concatenate(Y);W=np.concatenate(W); OD=np.concatenate(OD); HI=np.concatenate(HI); PA,YA,WA=P,Y,W; m_=~(HI&OD); P,Y,W=P[m_],Y[m_],W[m_]; laag=~OD[m_]; T=cKDTree(P); m=np.asarray(im).T>0; I,J=np.nonzero(m); q=np.c_[GX0+I*STAP,GZ0+J*STAP]; D,k=T.query(q,k=3); w=1/np.maximum(D,.3)**2; y=(Y[k]*w).sum(1)/w.sum(1); f=np.clip((W[k[:,0]]+2.6-D[:,0])/1.6,0,1); f*=np.array([dv(p) is None or l_ or code(p)==2 or abs(dv(p)-R(*p))<1.0 for p,l_ in zip(q,laag[k[:,0]])]); o=H[I,J]; H[I,J]=o*(1-f)+y*f
def plat(H,x0,z0,x1,z1,y,rand=4.0):      # een erf in het spel zelf (de sloperij) ligt vlak
    X=GX0+np.arange(H.shape[0])*STAP; Z=GZ0+np.arange(H.shape[1])*STAP; dx=np.maximum(np.maximum(x0-X,X-x1),0)[:,None]; dz=np.maximum(np.maximum(z0-Z,Z-z1),0)[None]; w=np.clip(1-np.hypot(dx,dz)/rand,0,1); H[:]=H*(1-w)+y*w
plat(H,-1479.0,-327.0,-1449.7,-296.0,.94)
np.save('uit/H2.npy',H)
ko=np.array(list(Dk)); vo=np.array(list(Dk.values())); T2=cKDTree(PA[OD]); Y2=YA[OD]; W2=WA[OD]; D,k=T2.query(ko+.5,k=3); ok=np.isfinite(D[:,0]); w=1/np.maximum(D,.3)**2; y=(Y2[np.minimum(k,len(Y2)-1)]*w).sum(1)/w.sum(1); f=np.clip((W2[k[:,0]]+2.6-D[:,0])/1.6,0,1)*(np.abs(y-vo)<2.0); vn=vo*(1-f)+y*f
pickle.dump(({(int(a),int(b)):float(v) for (a,b),v in zip(ko,vn)},DEK_),open('uit/dek2.pkl','wb')); print('dek',int((f>0).sum()),'verschil p99 %.2f'%np.percentile(np.abs(vn-vo),99)); print('vlak',len(P),'knopen',len(I),'verschil p50/p99 %.3f %.3f'%tuple(np.percentile(np.abs(H[I,J]-o),[50,99])))
if len(__import__('sys').argv)>2:
    x,z=map(float,__import__('sys').argv[1:3]); D,k=T.query([x,z],k=6); print('buren',[(round(float(d),1),P[i].round(1).tolist(),round(float(Y[i]),2),round(float(W[i]),1)) for d,i in zip(D,k)]); print('raw',R(np.array([x]),np.array([z])))
