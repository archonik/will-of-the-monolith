import json,struct,sys,numpy as np
from PIL import Image,ImageDraw,ImageFilter
from rd import rd
from mags import ch
# 1. the rifle with laser, foregrip and the 60
extra=[(json.load(open('mags.json'))['m60'][0],'60rnd',(0,-.0095,.0015)),(sys.argv[1],'foregrip',(0,-.0022,-.005)),(json.load(open('mags.json'))['m60'][0],'anpeq',(0,-.0081,-.075))]
o=open('acog.obj').read().rstrip(); base=o.count('\nv ')+1
for p,key,off in extra:
    D=dict(ch(open(p,'rb').read()))
    for i,m in ch(D[9]):
        C=dict(ch(m)); t=C[2].split(b'\0')[0].decode()
        if key not in t: continue
        n=struct.unpack_from('<II',C[3])[1]; v=C[3][8:]; c=struct.unpack_from('<I',C[4])[0]; ix=np.array(struct.unpack_from('<%dH'%c,C[4],4)).reshape(-1,3)+base
        A=[struct.unpack_from('<6f',v,k*60)+struct.unpack_from('<2f',v,k*60+48) for k in range(n)]
        o+='\ng %s\nusemtl %s\n'%(key,t.replace('\\','|'))+''.join('v %f %f %f\n'%(a[0]+off[0],a[1]+off[1],-a[2]-off[2]) for a in A)+''.join('vt %f %f\n'%(a[6],1-a[7]) for a in A)+''.join('vn %f %f %f\n'%(a[3],a[4],-a[5]) for a in A)+''.join('f %d/%d/%d %d/%d/%d %d/%d/%d\n'%(x[0],x[0],x[0],x[2],x[2],x[2],x[1],x[1],x[1]) for x in ix)
        o=o.rstrip(); base+=n
open('full.obj','w').write(o+'\n')
# 2. which part each texel belongs to
K=['body','stock','grip','muzzle','frontsight','handguard']; f=np.load('piece.npy'); N=2048
for t,P,B,ix,_ in rd(sys.argv[2]):
    if 'mak12_body' in t: break
part={}
for c in np.unique(f):
    q=P[ix[f==c].ravel()]; lo,hi=q.min(0),q.max(0); part[c]='stock' if hi[2]<-.035 else 'grip' if lo[1]<-.05 and hi[2]<.05 else 'muzzle' if lo[2]>.435 else 'frontsight' if lo[2]>.38 and hi[2]<.44 else 'handguard' if lo[2]>.17 and hi[2]<.345 else 'body'
D=dict(ch(open(sys.argv[2],'rb').read()))
for i,m in ch(D[9]):
    C=dict(ch(m))
    if b'mak12_body' in C[2]: v=C[3][8:]; UV=np.array([struct.unpack_from('<2f',v,k*60+48) for k in range(len(P))])
im=Image.new('L',(N,N),255); g=ImageDraw.Draw(im); clash=0
for c,x in zip(f,ix): g.polygon([tuple(p) for p in (UV[x]%1.0001*N)],fill=K.index(part[c]),outline=K.index(part[c]))
lab=np.asarray(im)
z=np.load('uv.npz'); pos,nx=z['pos'],z['nx']; y,h=np.nan_to_num(pos[...,1],nan=9),np.nan_to_num(pos[...,2],nan=9)
cover=(lab==0)&(h>.0285)&(y>-.06)&(y<.2)
src=np.asarray(Image.open('body.png').convert('RGB').resize((N,N),Image.LANCZOS)).astype('f4')/255; L=src@np.array([.3,.6,.1]); worn=np.clip((L-.16)/.12,0,1)
# 3. emblems
def emblem(k):
    E=1024; e=Image.new('L',(E,E),0); g=ImageDraw.Draw(e); c=512; pol=lambda r,a:(c+r*np.cos(a),c+r*np.sin(a))
    def crystal(s=1,dy=0,fill=255):
        T=lambda q:[(c+(a-520)*s,c+(b-512)*s+dy) for a,b in q]; g.polygon(T([(512,180),(620,330),(640,700),(560,840),(450,830),(385,690),(410,340)]),fill=fill)
        for q in ([(512,180),(530,420),(560,840)],[(410,340),(530,420),(620,330)],[(530,420),(500,700),(450,830)]): g.line(T(q),fill=255-fill,width=14)
    if k==0:
        g.ellipse((20,20,1004,1004),fill=255); g.ellipse((75,75,949,949),fill=0)
        for i in range(24): a=i*np.pi/12; g.line([pol(300,a),pol(420 if i%2 else 395,a)],fill=255,width=20)
        crystal()
    if k==1: # solid disc, crystal cut out
        g.ellipse((20,20,1004,1004),fill=255); crystal(1.15,0,0)
    if k==2: # crystal with rays, no ring
        for i in range(16):
            a=i*np.pi/8+np.pi/16; r=490 if i%2 else 400; g.polygon([pol(r,a),pol(250,a-.07),pol(250,a+.07)],fill=255)
        g.ellipse((272,272,752,752),fill=0); crystal(.95)
    if k==3: # halo above, three steps below
        g.arc((172,60,852,740),150,390,fill=255,width=42); crystal(.95,-20)
        for i,w in enumerate((250,340,430)): g.rectangle((c-w,800+i*62,c+w,835+i*62),fill=255)
    return e
EM=[emblem(k) for k in range(4)]; sheet=Image.new('RGB',(1640,410),(28,28,30))
for k,e in enumerate(EM): sheet.paste(Image.new('RGB',(360,360),(196,186,150)),(25+k*410,25),e.resize((360,360),Image.LANCZOS))
sheet.save('look/emblems.png')
# 4. schemes: colour of each part, colour of the emblem
GR,BK,LG,MG,BN=(.33,.33,.2),None,(.52,.53,.52),(.27,.28,.29),(.36,.27,.17)
S={'a_green':(dict(body=GR,handguard=GR),None,(.75,.71,.58),0),'b_greys':(dict(body=MG,handguard=LG,stock=LG,grip=MG),LG,(.1,.1,.1),1),'c_black':({},None,(.78,.62,.28),2),'d_grey_brown':(dict(body=LG,handguard=LG,grip=BN,stock=BN),MG,(.8,.77,.66),3)}
for name,(col,cov,ec,k) in S.items():
    out=src.copy()
    def put(m,c):
        if c is None: return
        a=(m*(1-.8*worn))[...,None]; out[:]=out*(1-a)+np.array(c)*np.clip(.5+3*L,0,1.5)[...,None]*a
    for p,c in col.items(): put((lab==K.index(p))&~cover if p=='body' else lab==K.index(p),c)
    put(cover,cov); e=np.asarray(EM[k])/255.; lx,lz,R=.05,.047,.0145
    for s in (1,-1):
        u=((y-lx)*s/R+1)/2; w=(1-(h-lz)/R)/2; m=(np.sign(nx)==s)&(np.abs(nx)>.25)&(u>=0)&(u<1)&(w>=0)&(w<1); a=np.zeros_like(u); a[m]=e[(w[m]*1024).astype(int),(u[m]*1024).astype(int)]; a=(a*(1-.7*worn)*.92)[...,None]; out=out*(1-a)+np.array(ec)*a
    Image.fromarray((out.clip(0,1)*255).astype('u1')).save('look/%s.png'%name)
