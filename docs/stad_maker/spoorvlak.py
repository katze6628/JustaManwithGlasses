"""Na trein.py: de grond en de spoorbrug onder de rails precies op de hoogte van het spoor, zodat er geen drempel of plaat door de rails steekt."""
import json,pickle; from basis import *
from scipy.spatial import cKDTree
H=np.load('uit/H2.npy'); Dk,DEK=pickle.load(open('uit/dek2.pkl','rb')); T=json.load(open('uit/trein.json')); P=[]
for l in T:
    a=np.array(l,float); s=np.r_[0,np.cumsum(np.hypot(np.diff(a[:,0]),np.diff(a[:,2])))]; t=np.arange(0,s[-1],.5); P.append(np.c_[np.interp(t,s,a[:,0]),np.interp(t,s,a[:,1]),np.interp(t,s,a[:,2])])
P=np.concatenate(P); K=cKDTree(P[:,[0,2]]); n=0; m=0; vast=set()
for (i,j) in list(Dk):
    d,k=K.query((i+.5,j+.5))
    if d<3.2 and abs(Dk[(i,j)]-P[k,1])<1.2: w=min(1,max(0,(3.2-d)/1.0)); Dk[(i,j)]=Dk[(i,j)]*(1-w)+(P[k,1]-.02)*w; n+=1
I=np.unique(np.concatenate([np.c_[np.round((P[:,0]-GX0)/STAP).astype(int)+a,np.round((P[:,2]-GZ0)/STAP).astype(int)+b] for a in range(-3,4) for b in range(-3,4)]),axis=0); I=I[(I[:,0]>=0)&(I[:,0]<H.shape[0])&(I[:,1]>=0)&(I[:,1]<H.shape[1])]
d,k=K.query(np.c_[GX0+I[:,0]*STAP,GZ0+I[:,1]*STAP]); y=P[k,1]-.02; o=H[I[:,0],I[:,1]]; w=np.clip((4.6-d)/2.4,0,1)*(np.abs(o-y)<.8); H[I[:,0],I[:,1]]=o*(1-w)+y*w; m=int((w>0).sum())
np.save('uit/H2.npy',H); pickle.dump((Dk,DEK),open('uit/dek2.pkl','wb')); print('spoor vlak: dek',n,'grond',m)
