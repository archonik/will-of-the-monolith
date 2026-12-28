import struct,sys,numpy as np
from collections import Counter
def ch(d):
    o,a=[],0
    while a+8<=len(d):
        k,s=struct.unpack_from('<II',d,a); o.append((k,d[a+8:a+8+s])); a+=8+s
    return o
F={1:(60,0,56),2:(64,4,None),3:(70,6,None),4:(76,8,None)}
def load(p,key):
    D=dict(ch(open(p,'rb').read())); b=D[13]; c=struct.unpack_from('<I',b)[0]; a=4; N=[]
    for _ in range(c): e=b.index(b'\0',a); N.append(b[a:e].decode()); a=b.index(b'\0',e+1)+61
    for i,m in ch(D[9]):
        C=dict(ch(m)); t=C[2].split(b'\0')[0].decode()
        if key not in t: continue
        f,n=struct.unpack_from('<II',C[3]); f=f//0x12071980 if f>9 else f; v=C[3][8:]; st,p0,bo=F[f]
        P=np.array([struct.unpack_from('<3f',v,k*st+p0) for k in range(n)]); B=[struct.unpack_from('<I',v,k*st+bo)[0] if bo else struct.unpack_from('<H',v,k*st)[0] for k in range(n)]
        print(t,'format',f,'bones',{N[k]:x for k,x in Counter(B).items()})
        for k in sorted(set(B)):
            q=P[np.array(B)==k]; print('   ',N[k],'min',q.min(0).round(4),'max',q.max(0).round(4))
        return P,np.array(B),N
for p,key in zip(sys.argv[1::2],sys.argv[2::2]): load(p,key)
