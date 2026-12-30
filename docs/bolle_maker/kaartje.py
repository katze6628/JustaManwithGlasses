# plattegrond voor in het spel, 1 beeldpunt = 1 meter, uit bolle.dat
import struct,zlib,json,numpy as np
from PIL import Image,ImageDraw
f=open('/home/claude/bolle/bolle.dat','rb'); b=[]
for i in range(4):
    n,m=struct.unpack('<II',f.read(8)); b.append(zlib.decompress(f.read(m)))
j=json.loads(b[0]); g=j['net']['grens']; w,h=map(int,j['ras'][3:]); R=np.frombuffer(b[2],np.uint8).reshape(h,w)
kl=np.array([[66,60,57],[153,153,148],[31,64,87],[100]*3,[97,97,94],[33,54,28]],np.uint8); im=Image.fromarray(kl[R]); d=ImageDraw.Draw(im); s=2
for o in [o for t in j['obj'].values() for o in t.get('o',[])]:
    x,z,ux,uz,a,c=o[:6]; P=[((x+ux*p*a-uz*q*c-g[0])*s,(z+uz*p*a+ux*q*c-g[1])*s) for p,q in((-1,-1),(1,-1),(1,1),(-1,1))]; d.polygon(P,fill=(150,62,45) if a*c>200 and o[7]-o[6]>20 else (138,126,114))
sp=[((p[0]-g[0])*s,(p[1]-g[1])*s) for p in j['net']['spoor']]; d.line(sp,fill=(60,60,62),width=8); 
im=im.resize((w//2,h//2),Image.LANCZOS); im.save('/home/claude/gfx/assets/bolle/kaart.png'); print(im.size)
pd=j['net']['pad']
for naam,t in dict(bolle=(-28,180),iesselmuden=(668,-7),kampfen=(1034,4)).items():
    q=min((p for l in pd for p in l),key=lambda p:(p[0]-t[0])**2+(p[1]-t[1])**2); print(naam,q[0]+6000,q[1])
