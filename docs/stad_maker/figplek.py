"""Plekken voor de vaste figuren, uit de echte kaart. Schrijft nl_figurenplek.gd"""
import pickle,math,numpy as np,shapely.geometry as G
from basis import *
R=np.load('uit/R.npy',mmap_mode='r'); PAD,_=pickle.load(open('uit/pad.pkl','rb')); q=np.concatenate(PAD); HK=pickle.load(open('uit/huis_k.pkl','rb')); HZ=pickle.load(open('uit/huis_z.pkl','rb')); NET=pickle.load(open('uit/net.pkl','rb'))
ras=lambda x,z: int(R[int((z-GZ0)*2),int((x-GX0)*2)])
from scipy.spatial import cKDTree
KT=cKDTree(q); ST=cKDTree(np.load('uit/stroken.npy'))
P={}
def vrij(x,z,r=2.0): return all(ras(x+math.cos(a)*r,z+math.sin(a)*r) in(4,0,5) for a in np.arange(0,6.28,.5)) and ST.query((x,z))[0]>3.0
def pui(U,x,z,naam,lijst):
    """een winkel met een brede voorgevel vlakbij"""
    k=[u for u in U if u['front'] and u['front'][5]>4.5 and u['front'][5]<11 and u['front'][4]<9 and u['soort'] in('woon','kantoor') and any(r[0]==7 for r in u['R'])]
    for u in sorted(k,key=lambda u:np.hypot(u['c'][0]-x,u['c'][1]-z)):
        f=u['front']; o=np.array(f[:2]); n=np.array(f[2:4]); p=o+n*1.15
        if u['id'] in lijst or ras(*p) not in(0,4) or ST.query(p)[0]<1.6: continue
        lijst.append(u['id']); return p,math.atan2(n[1],n[0]),(o[0],u['y0'],o[1],math.atan2(n[0],n[1]),f[5])
L=[]; BORD={}
r=pui(HZ,2960,5960,'remco',L); P['remco']=(r[0],r[1]); BORD['remco']=r[2]
r=pui(HK,900,150,'ridder',L); P['ridder']=(r[0],r[1]); BORD['ridder']=r[2]
for naam_,U_,x_,z_ in(('klacht',HZ,3110,5880),('woede',HK,1010,400),('opslag',HK,1720,-760),('kip',HZ,760,4760),('dummy',HZ,2720,5420)):
    r=pui(U_,x_,z_,naam_,L); P[naam_]=(r[0],r[1]); BORD[naam_]=r[2]
def bij_pad(x,z,af=0.0,R_=80):
    """een plek op de stoep, kijkend langs de weg"""
    i=[j for j in KT.query((x,z),k=600)[1]]
    for j in i:
        p=q[j]
        if vrij(*p,1.2) and (not af or ST.query(p)[0]<af): return p,math.atan2(z-p[1],x-p[0])+math.pi
P['koos']=bij_pad(3005,5935); P['docent']=bij_pad(2640,4960); P['bureau']=bij_pad(2760,5780); P['jordy']=bij_pad(2560,5060,9.0)
def veld(x0,z0,kode,ruim,gebied=600):
    for r in np.arange(0,gebied,8):
        for a in np.arange(0,6.28,max(.1,8/max(r,8))):
            x,z=x0+math.cos(a)*r,z0+math.sin(a)*r
            if GX0+40<x<GX1-40 and GZ0+70<z<GZ1-70 and all(ras(x+dx,z+dz) in kode for dx in np.arange(-ruim,ruim+.1,2) for dz in np.arange(-ruim,ruim+.1,2)) and KT.query((x,z))[0]<60: return np.array([x,z])
h=veld(420,-1250,(5,0,4),16,1500); d=q[KT.query(h)[1]]-h; a=math.atan2(d[1],d[0]); P['hennie']=(h,a); P['bonita']=(h+np.array([math.cos(a+1.5),math.sin(a+1.5)])*2.6,a); P['sjonnie']=(h+np.array([math.cos(a-1.5),math.sin(a-1.5)])*4.2,a)
bos=[]
for g in REG:
    for s in pickle.load(open(f'uit/lagen_{g}.pkl','rb')):
        if s['s'] in('bos','struik:bosplantsoen') and s['g'].area>1200: bos.append((s['g'].area,s['g'].representative_point()))
bos.sort(key=lambda a:-a[0]); b=bos[0][1]; i=KT.query((b.x,b.y))[1]; P['bosman']=(q[i],math.atan2(q[i][1]-b.y,q[i][0]-b.x)); print('bos',bos[0][0],b)
# spoor bij station Bolle
import json; from lagen import geo,lees
sp=[np.array(geo('z',f['g']).coords)[:,:2] for f in lees('z','spoor') if f['g']['type']=='LineString']; sp=np.concatenate(sp); i=np.hypot(*(sp-np.array([3133,6745])).T).argmin(); P['rail']=(sp[i],0.0)
s='extends RefCounted\n## Waar de vaste figuren staan: [plek in de wereld, kijkrichting]. Gemaakt door docs/stad_maker/figplek.py uit de echte kaart\nconst P := {\n'+''.join(f'\t"{k}": [Vector2({v[0][0]+6000:.2f}, {v[0][1]:.2f}), {v[1]:.3f}],\n' for k,v in P.items())+'}\n## naam op de gevel: [plek, hoogte van de grond, richting, breedte]\nconst BORD := {\n'+''.join(f'\t"{k}": [Vector3({v[0]+6000:.2f}, {v[1]:.2f}, {v[2]:.2f}), {v[3]:.3f}, {v[4]:.2f}],\n' for k,v in BORD.items())+'}\n'
open('/home/claude/gfx/scripts/nl_figurenplek.gd','w').write(s); print(s)
