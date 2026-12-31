"""Where every point of the town's drawing board ends up on the ground. Writes assets/town/bend.bin.
Starts from the approved plan (plan.py) and relaxes it: streets still curve the way the plan has them, but corners stay close to square and lengths close to true."""
import sys,math,numpy as np,scipy.sparse as sp
from scipy.sparse.linalg import spsolve
from scipy.ndimage import map_coordinates
src=open(__file__.replace('bend.py','plan.py')).read().split("# staggered")[0].replace("from PIL import Image,ImageDraw,ImageFont","")
exec(src)
H=10.0; x=np.arange(-762.5,317.6+1e-6,H); z=np.arange(-722.5,407.6,H); nx,nz=len(x),len(z); X,Z=np.meshgrid(x,z)
U=np.clip(X,-420,320); V=np.clip(Z,-440,420)
tx=Fx.ev(V,U); tz=Fz.ev(V,U)
s3=lambda v:np.clip(v,0,1)**2*(3-2*np.clip(v,0,1))
fade=s3((332-Z)/90)*s3((Z+505)/110) # the pitches to the south and the golf course to the north stay exactly where they are drawn
tx=tx*fade; tz=tz*fade
idx=lambda j,i:j*nx+i
rows=[];cols=[];vals=[];rhs=[];nr=0
def add(R,C,Vv,b):
    global nr
    n=len(b); rows.append(np.asarray(R)+nr); cols.append(np.asarray(C)); vals.append(np.asarray(Vv)); rhs.append(np.asarray(b,float)); nr+=n
N_=nx*nz; J,I=np.mgrid[0:nz,0:nx]; k=idx(J,I)
town=((X>-330)&(X<200)&(Z>-360)&(Z<340)).astype(float); core=np.maximum(town,.25)
# whole sites drawn as one piece: they move and turn, but keep their shape [x0,z0,x1,z1,how stiff]
SITES=[(-94,-232,-6,-148,60),(-292,-32,-208,52,12),(-92,-132,-8,-48,10),(-292,-232,-208,-196,10),(-192,-132,-108,-48,12),(-292,-332,-208,-248,12),(-192,-32,-108,52,8),(-192,-316,-160,-248,12),(-300,232,-206,325,12),(140,232,176,290,12),(-8,152,8,228,8)]
stiff=np.zeros_like(X)
for a_,b_,c_,d_,s_ in SITES: stiff=np.maximum(stiff,s_*((X>=a_-3)&(X<=c_+3)&(Z>=b_-3)&(Z<=d_+3)))
hold=np.where((Z>331)|(Z<-504),60.0,np.where(town>0,.008,.0015)) # how firmly the plan is followed
w=np.sqrt(hold).ravel()
for o,t in((0,tx),(N_,tz)): add(np.arange(N_),k.ravel()+o,w,w*t.ravel())
# cells: dx, dz of the displacement
j,i=np.mgrid[0:nz-1,0:nx-1]; j=j.ravel(); i=i.ravel(); n=len(j); a=idx(j,i); b=idx(j,i+1); c=idx(j+1,i); r=np.arange(n); wc=core[j,i]; ws=stiff[j,i]
def d(o1,s1,p1,o2,s2,p2,wt): # s1*(P1 difference)+s2*(P2 difference)=0
    add(np.r_[r,r,r,r],np.r_[p1[0]+o1,p1[1]+o1,p2[0]+o2,p2[1]+o2],np.r_[-s1*wt,s1*wt,-s2*wt,s2*wt]/H,np.zeros(n))
CONF,LEN,BEND=4.0,.5,40.0
d(0,1,(a,b),N_,-1,(a,c),CONF*wc+4*ws); d(0,1,(a,c),N_,1,(a,b),CONF*wc+4*ws) # square corners
for o,q in((0,b),(N_,c)): add(np.r_[r,r],np.r_[a+o,q+o],np.r_[-LEN*wc-4*ws,LEN*wc+4*ws]/H,np.zeros(n)) # true lengths
j,i=np.mgrid[1:nz-1,1:nx-1]; j=j.ravel(); i=i.ravel(); n2=len(j); r=np.arange(n2)
for o in(0,N_):
    for p,q,s in((idx(j,i-1),idx(j,i+1),0),(idx(j-1,i),idx(j+1,i),1)): add(np.r_[r,r,r],np.r_[p+o,idx(j,i)+o,q+o],np.r_[np.ones(n2),-2*np.ones(n2),np.ones(n2)]*BEND/H/H,np.zeros(n2))
A=sp.csr_matrix((np.concatenate(vals),(np.concatenate(rows),np.concatenate(cols))),shape=(nr,2*N_)); B=np.concatenate(rhs)
s=spsolve((A.T@A).tocsc(),A.T@B); dx=s[:N_].reshape(nz,nx); dz=s[N_:].reshape(nz,nx)
# ---- how it came out
def stats(dx,dz):
    a1=1+np.gradient(dx,H,axis=1); a2=np.gradient(dz,H,axis=1); b1=np.gradient(dx,H,axis=0); b2=1+np.gradient(dz,H,axis=0); m=(X>-305)&(X<185)&(Z>-345)&(Z<325)
    sx=np.hypot(a1,a2); sz=np.hypot(b1,b2); sh=np.degrees(np.arcsin((a1*b1+a2*b2)/sx/sz)); an=np.degrees(np.arctan2(a2,a1)); cu=np.abs(np.gradient(np.radians(an),H,axis=1)); cv=np.abs(np.gradient(np.arctan2(b1,b2),H,axis=0))
    P=lambda v:np.percentile(v[m],[0,3,50,97,100]).round(2)
    print('along',P(sx),'down',P(sz),'skew',P(sh),'bearing',P(an),'tightest bends',round(1/cu[m].max()),round(1/cv[m].max()),'moved from plan',np.hypot(dx-tx,dz-tz)[m].mean().round(1),np.hypot(dx-tx,dz-tz)[m].max().round(1))
stats(tx,tz); stats(dx,dz)
for a_,b_,c_,d_,s_ in SITES:
    m=(X>=a_)&(X<=c_)&(Z>=b_)&(Z<=d_)&(Z<396); P=np.c_[X[m],Z[m]]; Q=P+np.c_[dx[m],dz[m]]
    if len(P)>2: p=P-P.mean(0); q=Q-Q.mean(0); u,_,v=np.linalg.svd(p.T@q); R=u@v; print((a_,b_,c_,d_),'turned %.1f, out of true by at most %.2f m'%(math.degrees(math.atan2(R[0,1],R[0,0])),np.abs(p@R-q).max()))
# ---- five-metre lattice, forward; and the way back on a five-metre world lattice
fx=np.arange(-762.5,317.6,5.0); fz=np.arange(-722.5,402.6,5.0); FX,FZ=np.meshgrid(fx,fz)
at=lambda D,px,pz:map_coordinates(D,[(pz+722.5)/H,(px+762.5)/H],order=3,mode='nearest')
f=np.stack([at(dx,FX,FZ),at(dz,FX,FZ)],-1).astype(np.float32); f[(fz>331)|(fz<-504)]=0
wx,wz=FX.copy(),FZ.copy(); lin=lambda D,px,pz:map_coordinates(D,[(pz+722.5)/5,(px+762.5)/5],order=1,mode='nearest')
for q in range(60): ex=wx+lin(f[...,0],wx,wz)-FX; ez=wz+lin(f[...,1],wx,wz)-FZ; wx-=ex*.8; wz-=ez*.8
print('way back, worst miss',np.hypot(ex,ez)[8:-8,8:-8].max())
g=np.stack([wx-FX,wz-FZ],-1).astype(np.float32); g[(fz>331)|(fz<-504)]=0
print(f.shape); 
if len(sys.argv)>2: # a picture of it
    from PIL import Image,ImageDraw
    im=Image.new('RGB',(1300,1300),'#eee9da'); g_=ImageDraw.Draw(im); at5=lambda px,pz:((px+float(lin(f[...,0],np.array([px]),np.array([pz]))[0])+480)*1.5,(pz+float(lin(f[...,1],np.array([px]),np.array([pz]))[0])+470)*1.5)
    for zz in ZS+SZ:
        g_.line([at5(q,zz) for q in np.arange(-300,(esp(zz) if zz<160 else 90)+1,10)],fill='#444',width=9)
    for xx in XS: g_.line([at5(xx,q) for q in np.arange(-340,321,10)],fill='#444',width=9)
    g_.line([at5(esp(q),q) for q in np.arange(-340,151,10)],fill='#c80',width=10)
    for a_,b_,c_,d_,s_ in SITES: g_.polygon([at5(*q) for q in((a_,b_),(c_,b_),(c_,d_),(a_,d_))],outline='#2a7')
    im.save(sys.argv[2])
open(sys.argv[1],'wb').write(np.array(f.shape[:2][::-1],np.int32).tobytes()+f.tobytes()+g.tobytes())
