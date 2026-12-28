import struct,sys,numpy as np
from collections import Counter
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from mags import ch
F={1:(60,0),2:(64,4),3:(70,6),4:(76,8)}
def bones(D):
    b=D[13]; c=struct.unpack_from('<I',b)[0]; a=4; N=[]
    for _ in range(c): e=b.index(b'\0',a); N.append(b[a:e].decode()); a=b.index(b'\0',e+1)+61
    return N
def rd(p):
    D=dict(ch(open(p,'rb').read())); N=bones(D)
    for i,m in ch(D[9]):
        C=dict(ch(m)); t=C[2].split(b'\0')[0].decode().split('\\')[-1]; f,n=struct.unpack_from('<II',C[3]); f=f//0x12071980 if f>9 else f; st,p0=F[f]; v=C[3][8:]
        P=np.array([struct.unpack_from('<3f',v,k*st+p0) for k in range(n)]); B=[struct.unpack_from('<I',v,k*60+56)[0] if f==1 else struct.unpack_from('<H',v,k*st)[0] for k in range(n)]
        c=struct.unpack_from('<I',C[4])[0]; ix=np.array(struct.unpack_from('<%dH'%c,C[4],4)).reshape(-1,3); yield t,P,B,ix,N
