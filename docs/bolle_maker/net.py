from plan import *
L_=[G.LineString(np.vstack([w['p'],w['p'][:1]]) if w['dicht'] else w['p']) for w in W]
# knooppunten
kn=[]
def knoop(p):
    p=np.array(p)
    for i,q in enumerate(kn):
        if np.hypot(*(q-p))<9.0: return i
    kn.append(p); return len(kn)-1
op_weg=[dict() for _ in W]
for i in range(len(W)):
    if not W[i]['dicht']:
        for e in (0,-1):
            p=G.Point(W[i]['p'][e]); 
            for j in range(len(W)):
                if j!=i and L_[j].distance(p)<3.0: a=knoop(L_[j].interpolate(L_[j].project(p)).coords[0]); op_weg[i][a]=0; op_weg[j][a]=0
    for j in range(i+1,len(W)):
        x=L_[i].intersection(L_[j]); l=[x] if x.geom_type=='Point' else list(getattr(x,'geoms',[]))
        for q in l:
            if q.geom_type=='Point': a=knoop(q.coords[0]); op_weg[i][a]=0; op_weg[j][a]=0
            elif q.geom_type=='LineString' and q.length: a=knoop(q.interpolate(.5,normalized=True).coords[0]); op_weg[i][a]=0; op_weg[j][a]=0
E=[]   # takken: van, naar, klasse, punten
for i,w in enumerate(W):
    l=L_[i]; s=sorted((l.project(G.Point(kn[a])),a) for a in op_weg[i])
    if not s: continue
    st=[]
    if w['dicht']: st=[(s[k][0],s[k][1],s[(k+1)%len(s)][0]+(l.length if k==len(s)-1 else 0),s[(k+1)%len(s)][1]) for k in range(len(s))]
    else:
        if s[0][0]>6: st.append((0,None,s[0][0],s[0][1]))
        st+=[(s[k][0],s[k][1],s[k+1][0],s[k+1][1]) for k in range(len(s)-1)]
        if l.length-s[-1][0]>6: st.append((s[-1][0],s[-1][1],l.length,None))
    for a,na,b,nb in st:
        if b-a<4: continue
        n_=max(2,int((b-a)/2)+1); q=np.array([l.interpolate(u%l.length if w['dicht'] else u).coords[0] for u in np.linspace(a,b,n_)])
        if na is None: na=len(kn); kn.append(q[0])
        else: q[0]=kn[na]
        if nb is None: nb=len(kn); kn.append(q[-1])
        else: q[-1]=kn[nb]
        E.append(dict(a=na,b=nb,k=w['k'],p=q,naam=w['naam'],w=i))
from collections import Counter
deg=Counter(); 
for e in E: deg[e['a']]+=1; deg[e['b']]+=1
if __name__=='__main__': print('knopen',len(kn),'takken',len(E),'graden',Counter(deg.values()),[tuple(np.round(kn[k]).astype(int)) for k,v in deg.items() if v>4],'losse einden',[ (tuple(np.round(kn[k]).astype(int))) for k,v in deg.items() if v==1 and not any(np.hypot(*(kn[k]-h_))<3 for h_ in HOF)])
