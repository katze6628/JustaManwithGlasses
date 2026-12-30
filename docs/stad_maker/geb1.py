"""3D-gebouwen (LoD2.2) uit de tegels naar RD/NAP, per BAG-pand. Uitvoer ruw/geb_<gebied>.pkl: id -> (punten n x 3, driehoeken m x 3, laag), bouwjaar"""
import json,numpy as np,pickle,sys,shapely.geometry as G
from haal import GEB
CT={5120:np.int8,5121:np.uint8,5122:np.int16,5123:np.uint16,5125:np.uint32,5126:np.float32}
TEL=[0,0]
def lees(n):
    k=json.load(open(f'ruw/dec/{n}.json')); b=np.memmap(f'ruw/dec/{n}.bin',np.uint8,'r')
    def bv(i): o,l=k['off'][i]; return np.array(b[o:o+l])
    def acc(i):
        a=k['accessors'][i]; c={'SCALAR':1,'VEC3':3}[a['type']]; t=CT[a['componentType']]; r=bv(a['bufferView']); st=k['bv'][a['bufferView']]['s'] or c*np.dtype(t).itemsize
        r=r[a.get('byteOffset',0):]; r=np.lib.stride_tricks.as_strided(r,(a['count'],c*np.dtype(t).itemsize),(st,1)).copy(); v=r.reshape(-1).view(t).reshape(a['count'],c)
        return np.maximum(v/{np.int16:32767.,np.int8:127.}[t],-1) if a.get('normalized') else v
    pt=k['meta']['propertyTables'][0]; P=pt['properties']
    so=bv(P['identificatie']['stringOffsets']).view(np.uint32); sv=bv(P['identificatie']['values']).tobytes(); ids=[sv[so[i]:so[i+1]].decode() for i in range(pt['count'])]
    def num(naam):
        r=bv(P[naam]['values']); w=len(r)//pt['count']; ct=k['meta']['schema']['classes']['building']['properties'][naam]['componentType']; t={'INT32':np.int32,'INT64':np.int64,'FLOAT32':np.float32,'FLOAT64':np.float64,'UINT16':np.uint16,'INT16':np.int16,'UINT8':np.uint8,'UINT32':np.uint32,'INT8':np.int8}[ct]; return r[:pt['count']*np.dtype(t).itemsize].view(t).astype(float)
    jr=num('oorspronkelijkBouwjaar'); hg=num('rf_h_ground'); M=np.array(k['nodes'][0]['matrix'],float).reshape(4,4).T; uit=[]
    for li,p in enumerate(k['meshes'][0]['primitives']):
        v=acc(p['attributes']['POSITION']); v=(np.c_[v,np.ones(len(v))]@M.T)[:,:3]; v=np.c_[v[:,0],-v[:,2],v[:,1]]; f=acc(p['attributes']['_FEATURE_ID_0'])[:,0].astype(int); I=acc(p['indices']).reshape(-1,3).astype(np.int64); nn=acc(p['attributes']['NORMAL']); nn=np.c_[nn[:,0],-nn[:,2],nn[:,1]]; kr=np.cross(v[I[:,1]]-v[I[:,0]],v[I[:,2]]-v[I[:,0]]); fl=np.einsum('ij,ij->i',kr,nn[I[:,0]])<0; I=I.copy(); I[fl]=I[fl][:,::-1]; TEL[0]+=len(fl); TEL[1]+=int(fl.sum()); uit.append((v,f,I))
    return ids,jr,hg,uit
if __name__=='__main__':
    for g in sys.argv[1:]:
        tl=json.load(open(f'ruw/{g}_tiles.json')); R={}; X0,Y0,X1,Y1=GEB[g]
        pand={('NL.IMBAG.Pand.'+str(p['p']['identificatie'])):p for p in json.load(open(f'ruw/pand_{g}.json'))}; print(len(tl),'tegels',len(pand),'panden',list(pand)[0])
        A=[];B=[];raw=[]
        for u,_,T in tl:
            n='_'.join(u.split('/')[-3:]).replace('.glb',''); ids,jr,hg,uit=lees(n); T=np.array(T,float).reshape(-1)[:16].reshape(4,4); T=T.T if abs(T[3,:3]).max()>1 else T
            for li,(v,f,I) in enumerate(uit):
                e=v@T[:3,:3].T+T[:3,3]; o=np.argsort(f[I[:,0]],kind='stable'); fi=f[I[:,0]][o]; I=I[o]; kn=np.flatnonzero(np.diff(fi))+1
                for s in np.split(np.arange(len(I)),kn):
                    if not len(s): continue
                    b=int(f[I[s[0],0]]); J=I[s]; un,inv=np.unique(J,return_inverse=True); raw.append((ids[b],li,e[un],inv.reshape(-1,3),jr[b],hg[b]))
        # passing: ecef -> lokaal -> RD
        c=np.mean([r[2].mean(0) for r in raw[::50]],0); up=c/np.linalg.norm(c); ea=np.cross([0,0,1],up); ea/=np.linalg.norm(ea); no=np.cross(up,ea); Q=np.stack([ea,no,up])
        def key(s): return s if s in pand else 'NL.IMBAG.Pand.'+s.split('.')[-1].split('-')[0]
        print('voorbeeld id',raw[0][0]); L=[];D=[];Z=[];ZD=[]
        for i,l,e,J,jr,hg in raw:
            if l==0 and key(i) in pand:
                q=(e-c)@Q.T; b=np.array(G.shape(pand[key(i)]['g']).bounds) if len(L)<6000 else None
                if b is not None:
                    # vergelijk zwaartepunt van de voetafdruk
                    a=q[J]; ar=np.abs((a[:,1,0]-a[:,0,0])*(a[:,2,1]-a[:,0,1])-(a[:,1,1]-a[:,0,1])*(a[:,2,0]-a[:,0,0]))
                    if ar.sum()<20: continue
                    m=(a.mean(1)*ar[:,None]).sum(0)/ar.sum(); cp=G.shape(pand[key(i)]['g']).centroid; L.append(m); D.append([cp.x,cp.y]); ZD.append(hg)
        L=np.array(L);D=np.array(D);ZD=np.array(ZD); sc=np.array([1e3,1e3]); f=lambda q: np.c_[np.ones(len(q)),q[:,0]/1e3,q[:,1]/1e3,(q[:,0]/1e3)**2,(q[:,1]/1e3)**2,q[:,0]*q[:,1]/1e6]
        ok=np.ones(len(L),bool)
        for _ in range(4): W=np.linalg.lstsq(f(L[ok]),D[ok],rcond=None)[0]; r=np.hypot(*(f(L)@W-D).T); ok=r<max(.05,np.median(r)*4)
        WZ=np.linalg.lstsq(f(L[ok]),(ZD-L[:,2])[ok],rcond=None)[0]; rz=np.abs(f(L)@WZ+L[:,2]-ZD); print('punten',len(L),'fout mediaan %.3f p90 %.3f'%(np.median(r),np.percentile(r,90)),'hoogte %.3f'%np.median(rz),'schaal',W[1:3])
        for i,l,e,J,jr,hg in raw:
            q=(e-c)@Q.T; F=f(q); xy=F@W; z=F@WZ+q[:,2]; m=xy.mean(0)
            if not(X0-50<m[0]<X1+50 and Y0-50<m[1]<Y1+50): continue
            R.setdefault(key(i).split('.')[-1],dict(jr=int(jr),hg=float(hg),l=[]))['l'].append((l,np.c_[xy,z].astype(np.float64),J.astype(np.int32)))
        pickle.dump(R,open(f'ruw/geb_{g}.pkl','wb')); print('omgedraaid',TEL); print(g,'gebouwen',len(R),'in bag',sum(1 for k in R if 'NL.IMBAG.Pand.'+k in pand))
