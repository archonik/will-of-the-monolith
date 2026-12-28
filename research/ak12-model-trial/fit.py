import json,mags,struct,numpy as np
from scipy.spatial import cKDTree
J=json.load(open('mags.json')); ref,B,N=mags.load(*J['m1']); ref=ref[B==N.index('magazin')]; top=ref[ref[:,1]>-.03]; T=cKDTree(top)
def full(p,key,bone):
    D=dict(mags.ch(open(p,'rb').read()))
    for i,m in mags.ch(D[9]):
        C=dict(mags.ch(m)); t=C[2].split(b'\0')[0].decode()
        if key in t:
            n=struct.unpack_from('<II',C[3])[1]; v=C[3][8:]; A=np.array([struct.unpack_from('<6f',v,k*60)+struct.unpack_from('<2fI',v,k*60+48) for k in range(n)])
            c=struct.unpack_from('<I',C[4])[0]; ix=np.array(struct.unpack_from('<%dH'%c,C[4],4)).reshape(-1,3); return t,A,ix
for k in ('m45','m60','m45b','drum95'):
    t,A,ix=full(*J[k],None); P=A[:,:3].copy(); Q=A[:,3:6].copy()
    if k=='drum95': # its own model has another origin: put the top of the feed tower on the M1's
        hi=P[P[:,1]>P[:,1].max()-.03]; P+=[top[:,0].mean()-hi[:,0].mean(),top[:,1].max()-P[:,1].max(),top[:,2].mean()-hi[:,2].mean()]
    P0=P.copy(); R=np.eye(3)
    for it in range(80):
        s=(P[:,1]>-.028)&(np.abs(P[:,0])<.02); d,j=T.query(P[s]); ok=d<=np.percentile(d,80); a,b=P[s][ok],top[j[ok]]
        ca,cb=a.mean(0),b.mean(0); U,_,Vt=np.linalg.svd((a-ca).T@(b-cb)); W=Vt.T@np.diag([1,1,np.sign(np.linalg.det(Vt.T@U.T))])@U.T; P=(P-ca)@W.T+cb; Q=Q@W.T; R=W@R
    s=(P[:,1]>-.028)&(np.abs(P[:,0])<.02); d,_=T.query(P[s]); ang=np.degrees(np.arccos(np.clip((np.trace(R)-1)/2,-1,1)))
    print('%s: moved %.1f mm, turned %.1f deg; top fits within %.1f mm (median), %.1f mm (90%%); length below well %.0f mm vs M1 %.0f; width %.0f mm vs %.0f'%(k,1e3*np.linalg.norm((P-P0).mean(0)),ang,1e3*np.median(d),1e3*np.percentile(d,90),1e3*(P[:,1].max()-P[:,1].min()),1e3*(ref[:,1].max()-ref[:,1].min()),1e3*np.ptp(P[:,0]),1e3*np.ptp(ref[:,0])))
    L=open('m1.obj').read().split('\ng m'); L=[L[0]]+[x for x in L[1:] if 'mak12_mag' not in x.split('\n')[1]]
    # vertices of a dropped part are still counted by later ones, so only drop its faces
    src=open('m1.obj').read().split('\ng m'); o=[]
    for x in src:
        if 'mak12_mag' in x[:80]: x='\n'.join(l for l in x.split('\n') if not l.startswith('f '))
        o.append(x)
    s='\ng m'.join(o); base=s.count('\nv ')+1
    with open('m1_%s.obj'%k,'w') as f:
        f.write(s.rstrip()+'\ng mag\nusemtl %s\n'%t.replace('\\','|'))
        for q in P: f.write('v %f %f %f\n'%(q[0],q[1],-q[2]))
        for q in A: f.write('vt %f %f\n'%(q[6],1-q[7]))
        for q in Q: f.write('vn %f %f %f\n'%(q[0],q[1],-q[2]))
        for a,b,c in ix+base: f.write('f %d/%d/%d %d/%d/%d %d/%d/%d\n'%(a,a,a,c,c,c,b,b,b))
