import numpy as np, json, os
REG={'k':dict(X0=188300,Y0=505900,X1=193200,Y1=510300,dx=190000,dz=508100),'z':dict(X0=198600,Y0=501700,X1=204000,Y1=506400,dx=199700,dz=508860)}
# wereldgrens in plan-coordinaten (x oost, z zuid)
GX0,GX1,GZ0,GZ1=-1980,4560,-2460,7440     # veelvoud van 60 (x) en 120 (z) komt van de vakken
STAP=2.0
def plan(g,x,y): r=REG[g]; return np.asarray(x)-r['dx'],r['dz']-np.asarray(y)
def vlak(g): r=REG[g]; a=plan(g,r['X0'],r['Y1']); b=plan(g,r['X1'],r['Y0']); return float(a[0]),float(a[1]),float(b[0]),float(b[1])   # x0,z0,x1,z1
class Rooster:
    def __init__(s,a,x0,z0,st): s.a=a; s.x0=x0; s.z0=z0; s.st=st
    def __call__(s,x,z):
        x=np.asarray(x,float); z=np.asarray(z,float); u=np.clip((x-s.x0)/s.st,0,s.a.shape[0]-1.001); v=np.clip((z-s.z0)/s.st,0,s.a.shape[1]-1.001); i=u.astype(int); j=v.astype(int); a=u-i; b=v-j; h=s.a
        return (h[i,j]*(1-a)+h[i+1,j]*a)*(1-b)+(h[i,j+1]*(1-a)+h[i+1,j+1]*a)*b
def hoogte(): return Rooster(np.load('/home/claude/echt/uit/H.npy',mmap_mode='r'),GX0,GZ0,STAP)
