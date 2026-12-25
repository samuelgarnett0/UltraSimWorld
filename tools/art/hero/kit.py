"""Aethel's cuffs, shoes, hands, belt and shoulder bag."""
from wear import *; import hands
def ringsurf(P,cen): return Surf(P,True,cen)
def cuff(at,sl,s):
    k=1 if s=='r' else -1; n0,n=126,16; C=sl.C; i=np.linspace(n0,149.4,n); m=72; ph=np.linspace(0,2*np.pi,m,endpoint=False); P=np.zeros((n,m,3)); cen=np.zeros_like(P)
    for r,ii in enumerate(i):
        a=int(ii); u=ii-a; b=min(a+1,149); L=lambda A_: A_[a]*(1-u)+A_[b]*u; c=L(C); fl=1.10+.05*r/(n-1)-.05*ss(2,0,r); P[r]=c+L(sl.o)[None]*(np.cos(ph)*L(sl.a)*fl)[:,None]+L(sl.f)[None]*(np.sin(ph)*L(sl.b)*fl)[:,None]; cen[r]=c
    X,Y,Lx,Ly=metric(P,True); cv=Canvas(Lx,Ly,1500); q=lambda d,v: (d/360*Lx,v*Ly)
    cv.poly([(0,0),(Lx,0),(Lx,Ly),(0,Ly)],hx('#262a36'),.0004)
    for v0,v1 in((.03,.17),(.83,.97)): cv.poly([q(-5,v0),q(365,v0),q(365,v1),q(-5,v1)],CY,.0010); [cv.line([q(-5,v),q(365,v)],.0011,INK) for v in(v0,v1)]
    cv.poly([q(28,.27),q(128,.27),q(140,.50),q(128,.73),q(28,.73)],INK,.0018); cv.poly([q(31,.31),q(126,.31),q(136,.50),q(126,.69),q(31,.69)],hx('#39405a'),.0030); cv.stitch([q(34,.37),q(122,.37)]); cv.stitch([q(34,.63),q(122,.63)])
    x,y=q(112,.5); r=.0062; e=lambda r: [(x+np.cos(t)*r,y+np.sin(t)*r) for t in np.linspace(0,6.283,24)]; cv.poly(e(r*1.25),INK,.0036); cv.poly(e(r),hx('#9ca3b4'),.0052); cv.poly(e(r*.5),hx('#6b7288'),.0040)
    D=cv.relief(X,Y)[:,:m]; q_=Surf(P,True,cen); P=P+q_.N*D[...,None]; q_=Surf(P,True,cen); q_.uv=at.uv(at.put(cv),cv,X,Y); q_.m=np.stack([X,Y],-1); q_.C=cen[:,0]; return q_
def bag(at):
    c=R(.214,1.040,.150); th0=np.radians(40); M=np.stack([R(np.cos(th0),0,-np.sin(th0)),R(0,1,0),R(np.sin(th0),0,np.cos(th0))],1); h=R(.128,.112,.058) # x across, y up, z out from the hip
    tilt=np.radians(-7); T_=np.array([[np.cos(tilt),-np.sin(tilt),0],[np.sin(tilt),np.cos(tilt),0],[0,0,1]]); M=M@T_
    n,m=44,120; ph=np.linspace(0,2*np.pi,m,endpoint=False); v=np.linspace(1,-1,n); P=np.zeros((n,m,3))
    for i,y in enumerate(v): f=(1-abs(y)**7)**.34; tp=1-.10*ss(-.2,1,y); P[i]=np.stack([h[0]*tp*f*sp(np.sin(ph),.36)*(1+.03*np.sin(y*4)),np.full(m,h[1]*y),h[2]*tp*f*sp(np.cos(ph),.46)*(1+.16*ss(.6,-.6,y))],-1)
    P=P@M.T+c; cen=np.broadcast_to(c,P.shape); X,Y,Lx,Ly=metric(P,True); q=lambda a,y: (float(np.interp(a%(2*np.pi),np.r_[ph,2*np.pi],X[0])),float(np.interp(-y,-v,Y[:,0])))
    # paint: front is ph=0 (wraps the sheet's ends), so shift the drawing by half a turn when unwrapping
    cv=Canvas(Lx,Ly,1300); W=Lx; mid=W/2; xs=lambda x: x
    fr=[float(np.interp(a,np.r_[ph,2*np.pi],X[0])) for a in(np.pi*.25,np.pi*.75,np.pi*1.25,np.pi*1.75)]; DK,LT=hx('#242c3a'),hx('#465066')
    def panel(x0,x1,y0,y1,c,hh,o=.0012): p=[(x0+.006,y0),(x1-.006,y0),(x1,y0+.006),(x1,y1-.010),(x1-.010,y1),(x0+.010,y1),(x0,y1-.010),(x0,y0+.006)]; cv.poly(p,c,hh); cv.line(p+[p[0]],o,INK); return p
    for sh in(-W,0,W): # the front pocket straddles the sheet edge: draw it three times
        a=sh-(W-fr[3]); b=sh+fr[0]; w=b-a; panel(a+.012,b-.012,Ly*.46,Ly*.86,hx('#323c4e'),.0075); panel(a+.006,b-.006,Ly*.40,Ly*.56,hx('#38435a'),.0105); cv.stitch([(a+.016,Ly*.535),(b-.016,Ly*.535)]); cv.stitch([(a+.018,Ly*.60),(a+.018,Ly*.83)]); cv.stitch([(b-.018,Ly*.60),(b-.018,Ly*.83)])
        cx=(a+b)/2; panel(cx-.011,cx+.011,Ly*.50,Ly*.63,hx('#9ca3b4'),.0125,.0010); cv.line([(cx-.006,Ly*.585),(cx+.006,Ly*.585)],.0022,INK); cv.line([(b-.034,Ly*.66),(b-.034,Ly*.80)],.0045,CY); cv.line([(b-.034,Ly*.655),(b-.034,Ly*.805)],.0009,INK)
    for a_,b_ in((fr[0],fr[1]),(fr[2],fr[3])): panel(a_+.008,b_-.008,Ly*.20,Ly*.88,DK,.0030); cv.stitch([((a_+b_)/2,Ly*.24),((a_+b_)/2,Ly*.84)])
    cv.poly([(0,Ly*.205),(W,Ly*.205),(W,Ly*.245),(0,Ly*.245)],DK,-.0010); cv.line([(0,Ly*.200),(W,Ly*.200)],.0011,INK); cv.line([(0,Ly*.250),(W,Ly*.250)],.0011,INK); z=0
    while z<W: cv.poly([(z,Ly*.217),(z+.0018,Ly*.217),(z+.0018,Ly*.233),(z,Ly*.233)],hx('#8b95b3')); z+=.0034
    cv.line([(0,Ly*.905),(W,Ly*.905)],.0045,CY); cv.line([(0,Ly*.895),(W,Ly*.895)],.0010,INK); cv.line([(0,Ly*.915),(W,Ly*.915)],.0010,INK)
    D=cv.relief(X,Y)[:,:m]*np.minimum(1,ss(1.,.9,np.abs(v)))[:,None]; s=Surf(P,True,cen); P=P+s.N*D[...,None]; s=Surf(P,True,cen); s.uv=at.uv(at.put(cv),cv,X,Y); s.m=np.stack([X,Y],-1); s.c=c; s.M=M; s.h=h; return s
def strap(jac,bg): # over the right shoulder, down to both top corners of the bag
    th=lambda y,t: jac.p(jac.irow(y),jac.jc(t,y))[0]; nm=lambda y,t: jac.n(jac.irow(y),jac.jc(t,y))[0]
    K=[(1.18,1.30),(1.26,1.18),(1.34,1.06),(1.41,1.02),(1.452,1.14),(1.470,1.57),(1.452,2.02),(1.41,2.14),(1.34,2.10),(1.26,1.98),(1.18,1.86)]
    P=[th(y,t)+nm(y,t)*.0065 for y,t in K]; N=[nm(y,t) for y,t in K]; c,M,h=bg.c,bg.M,bg.h; a=c+M@R(h[0]*.86,h[1]*.78,-.012); b=c+M@R(-h[0]*.86,h[1]*.78,-.012); 
    if a[2]>b[2]: a,b=b,a
    e=R(1,0,0); P=[a,(a+P[0])/2+e*.010]+P+[(b+P[-1])/2+e*.010,b]; N=[e,e]+N+[e,e]; p=cat(P,120); n=cat(N,120); D=np.gradient(p,axis=0); D/=np.linalg.norm(D,axis=1,keepdims=True); n-=D*(n*D).sum(1,keepdims=True); n/=np.linalg.norm(n,axis=1,keepdims=True); x=np.cross(D,n); return p,n,x
def band(p,n,x,w,h,rnd=.35): # soft-edged webbing: a closed flat tube
    pr=[(-1,.0),(-.92,rnd),(-.80,1),(-.3,1.06),(.3,1.06),(.80,1),(.92,rnd),(1,.0),(.8,-.3),(-.8,-.3)]; return np.stack([p+x*(a*w/2)+n*(b*h) for a,b in pr],1)
def shoe_art():
    W,H=2048,1280; S=6400.; im=Image.new('RGBA',(W,H),(38,41,54,255)); d=ImageDraw.Draw(im); P=lambda *q: [((z+.10)*S,H-y*S) for z,y in q]; ink=(8,8,14,255); cy=CY; cd=(30,138,150,255); nv=(29,32,44,255); gr=(62,69,92,255); st=(120,130,158,255)
    def pl(c,*q): d.polygon(P(*q),fill=c); d.line(P(*q,q[0]),fill=ink,width=9,joint='curve')
    pl(nv,(.105,0),(.110,.054),(.150,.052),(.230,.030),(.230,0)); pl(gr,(-.10,0),(-.10,.078),(-.052,.084),(-.030,.034),(.02,.024),(.02,0)); d.line(P((-.10,.071),(-.056,.077),(-.036,.030)),fill=st,width=4)
    pl(cy,(-.10,.118),(-.10,.146),(.090,.146),(.090,.118)); pl(gr,(-.018,.112),(-.018,.152),(.022,.152),(.022,.112)); d.ellipse([(.002+.10-.0065)*S,H-.1385*S,(.002+.10+.0065)*S,H-.1255*S],fill=(156,163,180,255),outline=ink,width=7)
    pl(cy,(-.020,.036),(.028,.098),(.050,.092),(.030,.060),(.078,.066),(.100,.042),(.060,.026)); pl(cd,(.004,.040),(.032,.078),(.024,.052),(.064,.055),(.078,.040)); d.line(P((.040,.112),(.066,.098),(.112,.066)),fill=ink,width=10,joint='curve'); d.line(P((.034,.107),(.060,.092),(.106,.060)),fill=st,width=4)
    d.line(P((-.10,.168),(.09,.168)),fill=ink,width=8); return im.resize((820,512),Image.LANCZOS)
def shoe(at,s,rect):
    from skimage.measure import marching_cubes; from scipy.sparse import coo_matrix
    k=1 if s=='r' else -1; A_=R(*REST['ft_'+s]); t=np.radians(7*k); f=R(np.sin(t),0,-np.cos(t)); u=R(0,1,0); sd=np.cross(f,u)*k; o=R(A_[0],0,A_[2]+.004); h=.0046; X,Y,Z=np.meshgrid(np.arange(-.075,.075,h),np.arange(-.006,.190,h),np.arange(-.110,.215,h),indexing='ij')
    def cap(a,b,ra,rb,sx=1.): a,b=R(*a),R(*b); ab=b-a; px,py,pz=(X-a[0])/sx,Y-a[1],Z-a[2]; t=np.clip((px*ab[0]/sx+py*ab[1]+pz*ab[2])/(ab@ab),0,1); return np.sqrt((px-ab[0]*t/sx)**2+(py-ab[1]*t)**2+(pz-ab[2]*t)**2)-(ra+(rb-ra)*t)
    def un(a,b,k): q=np.clip(.5+.5*(b-a)/k,0,1); return b*(1-q)+a*q-k*q*(1-q)
    q=cap((0,.09,-.002),(0,.200,-.004),.0425,.0425,.93); q=un(q,cap((0,.056,-.030),(0,.048,.020),.043,.042,.92),.03); q=un(q,cap((0,.054,.030),(0.004,.033,.126),.042,.0370,1.12),.045); q=un(q,cap((0,.125,.040),(0,.185,.052),.016,.013,1.7),.012); q=np.maximum(np.maximum(q,.018-Y),Y-(.150+.10*np.clip(Z,0,.08)))
    V,T,_,_=marching_cubes(q,0); V=V*h+[-.075,-.006,-.110]; E=np.r_[T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]; M=coo_matrix((np.ones(len(E)*2),(np.r_[E[:,0],E[:,1]],np.r_[E[:,1],E[:,0]])),(len(V),)*2).tocsr(); M.data[:]=1; dg=np.asarray(M.sum(1)).ravel()
    for _ in range(4): V=V*.4+(M@V)/dg[:,None]*.6
    W=lambda v: o+v[:,:1]*sd+v[:,1:2]*u+v[:,2:]*f; uv=np.c_[(rect[0]+(V[:,2]+.10)/.32*rect[2])/at.W,(rect[1]+np.clip(1-V[:,1]/.20,0,1)*rect[3])/at.H]; out=[(5,W(V),T,uv)]
    z=np.linspace(-.079,.194,40); wR=lerpk(z,[(-.079,.012),(-.066,.032),(-.03,.040),(.03,.038),(.09,.047),(.14,.050),(.172,.037),(.188,.018),(.194,.004)]); ox=lerpk(z,[(-.08,0),(.05,0),(.194,.006)]); pts=np.r_[np.c_[ox+wR,z],np.c_[ox-wR,z][::-1]]; c=pts.mean(0)
    def slab(mt,rows): P=[W(np.c_[((pts-c)*q+c)[:,0],np.full(len(pts),y)+.012*ss(.12,.194,pts[:,1])+.004*ss(-.05,-.08,pts[:,1]),((pts-c)*q+c)[:,1]]) for y,q in rows]; V,T=grid(np.array(P),True); out.append((mt,V,T,None))
    slab(6,((.0,.02),(.0,.90),(.002,1.0),(.018,1.022),(.030,1.012),(.0325,.93),(.0325,.80))); slab(7,((.0098,1.0),(.0098,1.032),(.0132,1.032),(.0132,1.0)))
    for q in np.linspace(-.070,.180,17): # tread bars, seen when he walks
        w=float(np.interp(q,z,wR))*.92; x0=float(np.interp(q,z,ox)); y0=.012*ss(.12,.194,q)+.004*ss(-.05,-.08,q); B=np.array([[x0+a*w,y0+b,q+e] for a in(-1,1) for b in(-.0025,.001) for e in(-.0035,.0035)]); T=np.array([(0,1,3),(0,3,2),(4,6,7),(4,7,5),(0,4,5),(0,5,1),(2,3,7),(2,7,6),(0,2,6),(0,6,4),(1,5,7),(1,7,3)]); out.append((7,W(B),T,None))
    zf=lambda y: float(np.interp(y,[.060,.075,.095,.12,.165],[.098,.074,.058,.0525,.060]))
    for i in range(4):
        y=.066+.012*i; w=.020
        for g_ in(1,-1): x=np.linspace(-w,w,9); yy=y+g_*x/w*.0065; p=W(np.c_[x,yy,[zf(q)+.0048-.30*xx*xx/.022 for q,xx in zip(yy,x)]]); D=np.gradient(p,axis=0); D/=np.linalg.norm(D,axis=1,keepdims=True); a=np.cross(D,f); a/=np.linalg.norm(a,axis=1,keepdims=True); b=np.cross(D,a); ph=np.linspace(0,2*np.pi,6,endpoint=False); V,T=grid(np.stack([p+a*(np.cos(t)*.0026)+b*(np.sin(t)*.0020) for t in ph],1),True); out.append((8,V,T,None))
    return out
def hand(s):
    k=1 if s=='r' else -1; d=A('ha_'+s)-A('fa_'+s); d/=np.linalg.norm(d); P,T=hands.hand('R' if k>0 else 'L',A('ha_'+s)-d*.010,d+R(0,0,-.10),R(-k*.80,-.35,.30),curl=(.24,.34,.44,.52),thumb=.16,size=.90); return P,T
