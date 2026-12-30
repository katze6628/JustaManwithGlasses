import struct,brotli,numpy as np,sys
from vakken import MAT
bz=lambda b: len(brotli.compress(b,quality=9))
f=sys.argv[1]; b=open(f,'rb').read(); a,c,d=struct.unpack('<III',b[:12]); B=b[12+a:12+a+c]; C=b[12+a+c:]
j,r,l,s=struct.unpack('<IIII',B[:16]); p=16; print('json',j,bz(B[p:p+j])); p+=j; print('ramen',bz(B[p:p+r*64])); p+=r*64; print('lijst',bz(B[p:p+l*36])); p+=l*36+s*28
for S,p in((B,p),(C,0)):
    k=struct.unpack('<I',S[p:p+4])[0]; p+=4; tot=0
    for _ in range(k):
        m,nv,ni,v,at,ib=struct.unpack('<IIIIII',S[p:p+24]); q=p+4+60; vd=S[q:q+v]; ad=S[q+v:q+v+at]; id_=S[q+v+at:q+v+at+ib]; p=q+v+at+ib; P=np.frombuffer(vd[:nv*8],np.uint8).reshape(-1,8); N=np.frombuffer(vd[nv*8:],np.uint8).reshape(-1,4); A=np.frombuffer(ad,np.uint8).reshape(-1,12)
        print('%-10s v %5d i %5d | pos %6d gesch %6d | nrm %5d | attr %5d gesch %5d | idx %5d gesch %5d | alles %d'%(MAT[m],nv,ni,bz(vd[:nv*8]),bz(P.T.tobytes()),bz(N.tobytes()),bz(ad),bz(A.T.tobytes()),bz(id_),bz(np.frombuffer(id_,np.uint8).reshape(-1,2).T.tobytes()),bz(vd+ad+id_)))
