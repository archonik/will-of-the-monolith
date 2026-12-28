import sys,numpy as np
from rd import rd
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
m1,mono,cust=sys.argv[1:4]
G={'stock':(.85,.25,.2),'grip':(.95,.6,.1),'handguard':(.25,.6,.3),'frontsight':(.2,.45,.85),'muzzle':(.6,.3,.75),'body':(.32,.32,.34),'rearsight':(.1,.7,.75),'magazine60':(.8,.75,.3),'laser':(.95,.35,.6),'foregrip':(.5,.35,.2)}
parts={k:[] for k in G}; old=[]
def add(k,P,ix,off=(0,0,0)): parts[k].append((P+off,ix))
top=lambda P,z0,z1,w=.012: P[(P[:,2]>z0)&(P[:,2]<z1)&(np.abs(P[:,0]-.0009)<w)][:,1]
for t,P,B,ix,N in rd(m1):
    if 'sight' in t: add('rearsight',P,ix)
    if 'body' in t:
        body=P; _,w=np.unique(P.round(5),axis=0,return_inverse=True); w=w.ravel(); e=w[ix]; n=w.max()+1
        _,l=connected_components(coo_matrix((np.ones(2*len(e)),(np.r_[e[:,0],e[:,1]],np.r_[e[:,1],e[:,2]])),(n,n)),directed=False); f=l[e[:,0]]
        for c in np.unique(f):
            i=ix[f==c]; q=P[i.ravel()]; lo,hi=q.min(0),q.max(0); m=(lo+hi)/2
            k='stock' if hi[2]<-.035 else 'grip' if lo[1]<-.05 and hi[2]<.05 else 'muzzle' if lo[2]>.435 else 'frontsight' if lo[2]>.38 and hi[2]<.44 else 'handguard' if lo[2]>.17 and hi[2]<.345 else 'body'
            add(k,P,i)
for t,P,B,ix,N in rd(mono):
    if 'part' in t and 'mono' in t: old.append(P)
    if '60rnd' in t: add('magazine60',P,ix,(0,-.0095,.0015))
    if 'anpeq' in t: L=(P,ix)
for t,P,B,ix,N in rd(cust):
    if 'foregrip' in t: R=(P,ix)
old=np.concatenate(old); lo,hi=L[0].min(0),L[0].max(0); a=np.percentile(top(old,lo[2],hi[2]),99.5); b=np.percentile(top(body,.20,.32),99.5); dz=.262-(lo[2]+hi[2])/2
print('laser z %.3f..%.3f, rail top old %.4f, M1 %.4f: lower by %.1f mm, back by %.0f mm'%(lo[2],hi[2],a,b,1e3*(a-b),-1e3*dz)); add('laser',*L,(0,b-a,dz))
lo,hi=R[0].min(0),R[0].max(0); s=old[(old[:,2]>lo[2])&(old[:,2]<hi[2])&(np.abs(old[:,0])<.012)]; u=np.percentile(s[:,1],.5); h=body[(body[:,2]>.22)&(body[:,2]<.32)&(np.abs(body[:,0]-.0009)<.012)]; v=np.percentile(h[:,1],.5)
print('foregrip z %.3f..%.3f, rail bottom old %.4f, M1 %.4f'%(lo[2],hi[2],u,v)); add('foregrip',*R,(0,v-u,.275-(lo[2]+hi[2])/2))
with open('parts.obj','w') as f:
    base=1
    for k,L in parts.items():
        if not L: continue
        f.write('usemtl %s\n'%k)
        for P,ix in L:
            for q in P: f.write('v %f %f %f\n'%(q[0],q[1],-q[2]))
            for x in ix+base: f.write('f %d %d %d\n'%(x[0],x[2],x[1]))
            base+=len(P)
print({k:sum(len(i) for _,i in L) for k,L in parts.items()})
