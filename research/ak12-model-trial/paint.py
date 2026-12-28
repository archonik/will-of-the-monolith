import numpy as np
from PIL import Image,ImageDraw
d=np.load('uv.npz'); pos,nx=d['pos'],d['nx']; y,z,x=pos[...,1],pos[...,2],pos[...,0]
im=np.asarray(Image.open('body.png').convert('RGB').resize((2048,2048),Image.LANCZOS)).astype('f4')/255
L=im@np.array([.3,.6,.1]); cov=np.isfinite(y); y,z,x=[np.where(cov,a,9) for a in (y,z,x)]
# emblem: ring, crystal, rays
E=1024; e=Image.new('L',(E,E),0); g=ImageDraw.Draw(e); c=E//2
g.ellipse((20,20,E-20,E-20),fill=255); g.ellipse((75,75,E-75,E-75),fill=0)
for k in range(24):
    a=k*np.pi/12; r0,r1=300,420 if k%2 else 395
    g.line([(c+r0*np.cos(a),c+r0*np.sin(a)),(c+r1*np.cos(a),c+r1*np.sin(a))],fill=255,width=20)
g.polygon([(512,180),(620,330),(640,700),(560,840),(450,830),(385,690),(410,340)],fill=255)
for q in ([(512,180),(530,420),(560,840)],[(410,340),(530,420),(620,330)],[(530,420),(500,700),(450,830)]): g.line(q,fill=0,width=12)
e.save('emblem.png'); e=np.asarray(e)/255.
recv=(y>-.075)&(y<.115)&(z<.0265)&(z>-.022)&(np.abs(x-.0009)>.008)
brl=(y>.245)&(z<.047)
worn=np.clip((L-.16)/.12,0,1)  # scratches stay bare
olive=np.array([.36,.35,.215]); paint=((recv|brl)*(1-.8*worn))[...,None]
out=im*(1-paint)+olive*np.clip(.55+2.6*L,0,1.5)[...,None]*paint
lx,lz,R=.058,.047,.0125
for s in (1,-1):
    u=((y-lx)*(1 if s>0 else -1)/R+1)/2; v=(1-(z-lz)/R)/2
    m=(np.sign(nx)==s)&(np.abs(nx)>.25)&(u>=0)&(u<1)&(v>=0)&(v<1); a=np.zeros_like(u)
    a[m]=e[(v[m]*E).astype(int),(u[m]*E).astype(int)]; a=(a*(1-.7*worn)*.9)[...,None]; out=out*(1-a)+np.array([.72,.68,.56])*a; print('logo texels',int(m.sum()))
Image.fromarray((out.clip(0,1)*255).astype('u1')).save('mono_body.png')
