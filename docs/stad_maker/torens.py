"""De torens van de drie plaatsen: midden, maat en richting van het bovenste deel, zodat het spel er klokken, galmgaten en een spits op kan zetten"""
import pickle,json,numpy as np,shapely.geometry as G,math
from basis import *
W={'peperbus':('z','0193100000000171'),'poort':('z','0193100000041732'),'bovenkerk':('k','0166100000016070'),'nieuwe':('k','0166100000014447'),'buiten':('k','0166100000012459'),'dorp':('k','0166100000019872')}
H={g:{u['id']:u for u in pickle.load(open(f'uit/huis_{g}.pkl','rb'))} for g in REG}; U={}
CUT={'peperbus':(.55,50,(.27,.19,.145,.4)),'poort':(.30,21.65,(.33,.205,.135,.3)),'bovenkerk':(.55,47,(.33,.245,.18,.6)),'nieuwe':(.55,33,(.36,.31,.25,.5)),'buiten':(.55,40,(.31,.20,.15,.2)),'dorp':(.72,19.0,(.33,.20,.14,.3))}
for n,(f,cut,k) in CUT.items():
    g,i=W[n]; u=H[g][i]; y0,yt=u['y0'],u['yt']; P=[]
    for x,z,h,p,_,_ in u['muur2']:
        if p[:,1].max()>y0+(yt-y0)*f: m=p[p[:,1]>y0+(yt-y0)*f*.95]; P+=[(x+math.cos(h)*s,z-math.sin(h)*s) for s in m[:,0]]
    c=np.array(G.MultiPoint(P).minimum_rotated_rectangle.exterior.coords)[:4]; a,b=c[1]-c[0],c[3]-c[0]; m=c.mean(0)
    U[n]=dict(id=i,cut=round(y0+cut,2),c=[float(v) for v in m],ha=float(np.hypot(*a))/2,hb=float(np.hypot(*b))/2,yaw=math.atan2(-a[1],a[0]),y0=y0,kl=k,rect=[[float(v) for v in q] for q in c]); print(n,{k_:v for k_,v in U[n].items() if k_!='rect'})
# de poort: het vlak om alles heen, los van het huisje ernaast
q=U['poort']; c_=np.array(q['c']); a_=q['yaw']; ux=np.array([math.cos(a_),-math.sin(a_)]); uz=np.array([math.sin(a_),math.cos(a_)]); q['rect']=[[float(v) for v in c_+ux*x+uz*z] for x,z in((-10.2,-7.6),(6.4,-7.6),(6.4,7.8),(-10.2,7.8))]; q['kaal']=1
json.dump(U,open('uit/torens.json','w'),default=float)
open('/home/claude/gfx/scripts/nl_torenplek.gd','w').write('extends RefCounted\n## Gemaakt door docs/stad_maker/torens.py: x, z (plan), grond, snede, halve maten, richting, steenkleur\nconst T := {\n'+''.join(f'\t"{n}": [{q["c"][0]:.2f}, {q["c"][1]:.2f}, {q["y0"]:.2f}, {q["cut"]:.2f}, {q["ha"]:.2f}, {q["hb"]:.2f}, {q["yaw"]:.4f}, Vector4{tuple(q["kl"])}],\n' for n,q in U.items())+'}\n')
