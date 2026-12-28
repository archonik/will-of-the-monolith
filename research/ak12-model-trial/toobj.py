import struct,sys,os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
def ch(d):
    o,a=[],0
    while a+8<=len(d):
        k,s=struct.unpack_from('<II',d,a); o.append((k,d[a+8:a+8+s])); a+=8+s
    return o
F={1:(60,0,48),2:(64,4,56),3:(70,6,62),4:(76,8,68)}
src,out,skip=sys.argv[1],sys.argv[2],sys.argv[3].split(',') if len(sys.argv)>3 else []
D=dict(ch(open(src,'rb').read())); base=1; f=open(out,'w'); mt=set()
for i,m in ch(D[9]):
    C=dict(ch(m)); t=C[2].split(b'\0')[0].decode().replace('\\','/'); 
    if any(s and s in t for s in skip) or t=='none': continue
    fmt,n=struct.unpack_from('<II',C[3]); fmt=fmt//0x12071980 if fmt>9 else fmt; st,p,uv=F[fmt]; v=C[3][8:]
    f.write('g m%d\nusemtl %s\n'%(i,t.replace('/','|'))); mt.add(t)
    P=[struct.unpack_from('<6f',v,k*st+p) for k in range(n)]; U=[struct.unpack_from('<2f',v,k*st+uv) for k in range(n)]
    for q in P: f.write('v %f %f %f\n'%(q[0],q[1],-q[2]))
    for q in U: f.write('vt %f %f\n'%(q[0],1-q[1]))
    for q in P: f.write('vn %f %f %f\n'%(q[3],q[4],-q[5]))
    c=struct.unpack_from('<I',C[4])[0]; ix=struct.unpack_from('<%dH'%c,C[4],4)
    # detail levels: chunk 6 (SWIDATA) means only the first window is the full mesh
    if 6 in C:
        num,=struct.unpack_from('<I',C[6],16); off,tr,_=struct.unpack_from('<IHH',C[6],20); ix=ix[off:off+tr*3]
    for k in range(0,len(ix),3):
        a,b,d=(x+base for x in ix[k:k+3]); f.write('f %d/%d/%d %d/%d/%d %d/%d/%d\n'%(a,a,a,d,d,d,b,b,b))
    base+=n; print(t,n,len(ix)//3)
