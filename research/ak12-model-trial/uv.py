import numpy as np
v=[];vt=[];F=[];mat=None
for l in open('m1.obj'):
    p=l.split()
    if p[0]=='v': v.append([float(x) for x in p[1:4]])
    elif p[0]=='vt': vt.append([float(x) for x in p[1:3]])
    elif p[0]=='usemtl': mat=p[1]
    elif p[0]=='f' and 'body' in mat: F.append([int(x.split('/')[0])-1 for x in p[1:]])
v=np.array(v);vt=np.array(vt);F=np.array(F); v=np.c_[v[:,0],-v[:,2],v[:,1]]  # x right, y forward, z up
N=2048; pos=np.full((N,N,3),np.nan,'f4'); nx=np.zeros((N,N),'f4'); cnt=np.zeros((N,N),'u1'); side=np.zeros((N,N,2),bool)
for t in F:
    uv=vt[t]%1.0 if (vt[t].min()<0 or vt[t].max()>1) else vt[t]; P=v[t]; q=np.c_[uv[:,0]*N,(1-uv[:,1])*N]
    n=np.cross(P[1]-P[0],P[2]-P[0]); n=n/(np.linalg.norm(n)+1e-12)
    a=np.floor(q.min(0)).astype(int).clip(0,N-1); b=np.ceil(q.max(0)).astype(int).clip(0,N-1)
    X,Y=np.meshgrid(np.arange(a[0],b[0]+1)+.5,np.arange(a[1],b[1]+1)+.5)
    d=(q[1,1]-q[2,1])*(q[0,0]-q[2,0])+(q[2,0]-q[1,0])*(q[0,1]-q[2,1])
    if abs(d)<1e-9: continue
    w0=((q[1,1]-q[2,1])*(X-q[2,0])+(q[2,0]-q[1,0])*(Y-q[2,1]))/d; w1=((q[2,1]-q[0,1])*(X-q[2,0])+(q[0,0]-q[2,0])*(Y-q[2,1]))/d; w2=1-w0-w1
    m=(w0>=-.001)&(w1>=-.001)&(w2>=-.001); r=slice(a[1],b[1]+1),slice(a[0],b[0]+1)
    p=w0[...,None]*P[0]+w1[...,None]*P[1]+w2[...,None]*P[2]
    pos[r][m]=p[m]; nx[r][m]=n[0]; cnt[r][m]=np.minimum(cnt[r][m]+1,9)
    c=P.mean(0)[0]; k=0 if n[0]>.7 else 1 if n[0]<-.7 else None
    if k is not None: side[r][m,k]=True
np.savez_compressed('uv.npz',pos=pos,nx=nx,cnt=cnt,side=side)
u=cnt>0; y,z=pos[...,1],pos[...,2]
print('covered %.0f%%'%(100*u.mean()),'overlap %.0f%% of it'%(100*(cnt>1).sum()/u.sum()))
print('extent',np.nanmin(pos,(0,1)),np.nanmax(pos,(0,1)))
both=side.all(2); print('left and right share texture: %.1f%% of side area'%(100*both.sum()/side.any(2).sum()))
# largest flat side areas per 2 cm slice: which height is flat and unshared
for k,nm in ((0,'right'),(1,'left')):
    s=side[...,k]
    for y0 in np.arange(-.36,.56,.04):
        m=s&(y>=y0)&(y<y0+.04); 
        if m.sum()>800: print(nm,'y %.2f'%y0,'px',int(m.sum()),'shared %.0f%%'%(100*(m&both).sum()/m.sum()),'z %.3f..%.3f'%(np.percentile(z[m],5),np.percentile(z[m],95)))
