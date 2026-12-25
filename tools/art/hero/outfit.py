"""The main character's clothes: open dark coat with a high collar, pale tee, slim trousers, laced boots. Standing pose, one hand in the coat pocket."""
from geo import *
import sys
from scipy.spatial import cKDTree
R=lambda *v: np.array(v,float)
J=dict(hipL=R(-.098,.930,.004),hipR=R(.080,.910,.000),knL=R(-.100,.500,-.010),knR=R(.112,.490,-.050),anL=R(-.092,.090,.022),anR=R(.150,.090,-.012),
       shL=R(-.166,1.425,.010),shR=R(.168,1.438,.010),elL=R(-.262,1.178,.074),elR=R(.236,1.180,.042),wrL=R(-.196,.968,-.036),wrR=R(.250,.945,-.030),toeL=R(-.24,0,-.97),toeR=R(.42,0,-.91))
def tilt(y): return .075*ss(1.15,1.45,y)-.11*ss(1.15,.95,y)
def cx(y): return lerpk(y,[(.55,-.012),(.92,-.012),(1.15,-.004),(1.35,.002),(1.52,.004)])
def cz(y): return lerpk(y,[(.55,.006),(.92,.004),(1.10,-.004),(1.25,.002),(1.40,.012),(1.50,.022),(1.56,.018)])
def torso(y,th,a,bf,bb,e=.82): # a half width, bf depth in front, bb depth behind
    s,c=np.sin(th),np.cos(th); x=a*sp(s,e); z=np.where(c>0,-bf,bb)*np.abs(c)**e; return np.stack([cx(y)+x,y+x*tilt(y),cz(y)+z],-1)
COAT=dict(a=[(.60,.232),(.72,.212),(.84,.196),(.95,.180),(1.03,.164),(1.11,.154),(1.20,.160),(1.30,.176),(1.38,.186),(1.425,.184),(1.448,.168),(1.468,.128),(1.485,.092),(1.500,.070)],
          f=[(.60,.150),(.80,.134),(.95,.122),(1.10,.106),(1.22,.112),(1.32,.114),(1.40,.100),(1.45,.080),(1.485,.064),(1.500,.058)],
          b=[(.60,.176),(.80,.150),(.95,.132),(1.05,.112),(1.12,.104),(1.25,.110),(1.35,.110),(1.42,.096),(1.46,.078),(1.485,.064),(1.500,.056)])
def coat_pt(y,th): return torso(y,th,lerpk(y,COAT['a']),lerpk(y,COAT['f']),lerpk(y,COAT['b']))
def opening(y,side): # angle of the coat's front edge. The two sides hang differently so it never looks symmetrical
    return lerpk(y,[(.60,.86 if side>0 else .62),(.80,.66 if side>0 else .48),(1.0,.46 if side>0 else .36),(1.12,.36 if side>0 else .30),(1.25,.36),(1.40,.44),(1.50,.80)])
def coat(d):
    ys=np.r_[np.linspace(.60,1.40,60),np.linspace(1.408,1.500,22)]; n=120; P=np.zeros((len(ys),n,3))
    for i,y in enumerate(ys):
        t0=opening(y,1); t1=2*np.pi-opening(y,-1); u=np.linspace(0,1,n); th=t0+(t1-t0)*u; p=coat_pt(np.full(n,y),th)
        out=np.stack([np.sin(th),0*th,-np.cos(th)],-1)
        sk=ss(1.06,.62,y); k=th/(2*np.pi)
        w=sk*(.040*(fold(k*11+.10*np.sin(y*7)+.4*np.sin(k*9),.6)-.45)*(.65+.35*np.sin(k*17+1))+.012*np.sin(k*2*np.pi*3+y*5)) # skirt pleats open toward the hem
        w+=.0035*g(y,1.105,.05)*(fold(y*30+2.2*np.sin(k*2*np.pi)+k*6)-.5)*(1+.6*np.cos(th*1)) # waist creases
        w+=.0055*ss(1.12,1.24,y)*ss(1.44,1.36,y)*(fold(y*15+np.abs(np.sin(th))*2.6)-.5)*np.abs(np.sin(th))**2 # pulls from the armpit
        q=p+out*w[:,None]; hem=.012*np.sin(k*2*np.pi*2.0+.6)*ss(.72,.60,y)-.030*(g(k,.12,.05)+g(k,.88,.05))*ss(.80,.6,y)+.020*g(k,.5,.10)*ss(.80,.6,y); q[:,1]+=hem
        P[i]=q
    # centre back vent
    V,N=shell(d,'coat','coat','lining',P,.0055,cen=lambda c: np.c_[cx(c[:,1]),c[:,1],cz(c[:,1])],edge='neon')
    return P
def sleeve(d,side,mat='coat',r=((0,.056,.064),(.25,.054,.060),(.5,.050,.054),(.75,.0455,.049),(1,.0425,.046)),end=1.0,seed=0):
    sg=1 if side=='R' else -1; S,E,W=J['sh'+side],J['el'+side],J['wr'+side]; rng=np.random.default_rng(seed)
    C=cat([S,(S+E)/2+[sg*.010,0,.002],E+R(0,0,.004),(E+W)/2+[0,0,.006],W],90); L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(C,axis=0),axis=1))]; t=L/L[-1]; C=cat(C,90,np.interp(np.linspace(0,1,90),t,np.linspace(0,1,90))); t=np.linspace(0,1,90)
    D,fo,_=frames(C,R(0,0,-1.)); ou=np.cross(D,fo); ou*=np.sign((ou@R(sg,0,0)))[:,None]
    m=48; ph=np.linspace(0,2*np.pi,m,endpoint=False); ra=lerpk(t,[(a,b) for a,b,c in r]); rb=lerpk(t,[(a,c) for a,b,c in r]); P=np.zeros((90,m,3))
    bend=fo if side=='L' else fo
    for i in range(90):
        inn=np.sin(ph) # +1 front = inside of the elbow bend
        dr=.0085*g(t[i],.53,.075)*(fold(t[i]*17+.8*np.cos(ph)+.25*seed)-.42)*(.45+.55*np.clip(inn+.3,0,1.3))
        dr+=.0045*g(t[i],.24,.14)*(fold(t[i]*10+ph/(2*np.pi)*2+.3*seed)-.5)+.0055*g(t[i],.88,.08)*(fold(t[i]*15+.7*np.sin(ph*1+1)+.6*seed)-.45)
        dr+=.0040*np.sin(ph+t[i]*7+seed)*g(t[i],.72,.15)
        P[i]=C[i]+(ou[i]*np.cos(ph)[:,None]*(ra[i]+dr)[:,None]+fo[i]*np.sin(ph)[:,None]*(rb[i]+dr)[:,None])
    # set-in armhole: ring lying on the coat body, blended into the tube
    c0=R(sg*.150,1.372,.010); y=c0[1]+.079*np.cos(ph); z=c0[2]-.064*np.sin(ph); A_=np.zeros((m,3))
    for k in range(m):
        a,f,b=lerpk(y[k],COAT['a']),lerpk(y[k],COAT['f']),lerpk(y[k],COAT['b']); zz=z[k]-cz(y[k]); q=min(abs(zz)/(f if zz<0 else b),.98); x=a*(1-q**(1/.82*1.0))**(.82) if q<1 else 0; x=a*max(1-q**(2/.82),0)**(.82/2); A_[k]=[cx(y[k])+sg*x*.985,y[k]+sg*x*.985*tilt(y[k]),z[k]]
    b=ss(0,.30,t)[:,None,None]; off=np.clip(t/.30,0,1)[:,None,None]; tube0=P-0; P=A_[None]*(1-b)+tube0*b+ (np.stack([np.full(m,sg*1.),0*ph,0*ph],-1)[None]*(.011*np.sin(np.pi*np.clip(t/.34,0,1))**1.0)[:,None,None]*np.clip(np.cos(ph)*.5+.5,0,1)[None,:,None])
    k=int(90*end); P=P[:k]; shell(d,'sleeve'+side,mat,'coat2',P,.004,wrap=True,cen=lambda c: C[cKDTree(C).query(c)[1]]); return C,t
def leg(d,side):
    sg=1 if side=='R' else -1; H,K,N_=J['hip'+side],J['kn'+side],J['an'+side]; n=130
    C=cat([H+R(0,.075,.0),H+R(0,-.10,-.004),(H+K)/2+R(0,-.02,-.008),K,(K+N_)/2+R(0,0,.010),N_+R(0,.03,0)],n); t=np.linspace(0,1,n); fd=J['toe'+side]; D,fo,_=frames(C,fd); ou=np.cross(D,fo); ou*=np.sign(ou@R(sg,0,0))[:,None]
    m=56; ph=np.linspace(0,2*np.pi,m,endpoint=False); a=lerpk(t,[(0,.086),(.16,.088),(.35,.074),(.55,.057),(.68,.056),(.80,.050),(.86,.044),(1,.036)]); f=lerpk(t,[(0,.092),(.16,.092),(.35,.080),(.55,.062),(.68,.058),(.80,.055),(.86,.047),(1,.038)]); b=lerpk(t,[(0,.104),(.16,.100),(.35,.080),(.55,.060),(.68,.068),(.80,.060),(.86,.048),(1,.038)])
    P=np.zeros((n,m,3)); s=.4 if side=='R' else 0
    for i in range(n):
        co,si=np.cos(ph),np.sin(ph); fz=np.where(si>0,f[i],b[i])
        dr=.0055*g(t[i],.565,.045)*(fold(t[i]*24+.9*co+s)-.45)*(.35+.65*np.clip(-si+.35,0,1.2))+.0045*g(t[i],.47,.06)*(fold(t[i]*11-co*1.2+s)-.5)*(1 if side=='R' else .6)
        dr+=.0085*g(t[i],.80,.050)*(fold(t[i]*19+.8*np.sin(ph+1.2+s*3))-.40)+.0050*g(t[i],.12,.10)*(fold(t[i]*13+co*sg*1.4+si*.7+s)-.5)
        dr+=.0035*g(t[i],.76,.12)*np.sin(ph*2+t[i]*22+s)
        P[i]=C[i]+ou[i]*(co*(a[i]+dr))[:,None]+fo[i]*(si*(fz+dr))[:,None]
    shell(d,'leg'+side,'trouser','trouser',P,.004,wrap=True,cen=lambda c: C[cKDTree(C).query(c)[1]])
    # pressed line down the outside seam
    sv=[]
    for i in range(12,n-4): sv.append(P[i][0]+(P[i][0]-C[i])*.012)
    strip(d,'seam'+side,'line',np.array(sv),fo[12:n-4],.0011)
def strip(d,name,mat,path,wd,w,lift=0): # thin drawn line lying on a surface
    path=np.asarray(path); w=np.broadcast_to(w,len(path)).copy(); w[:3]*=[.1,.5,.8]; w[-3:]*=[.8,.5,.1]; P=np.stack([path-wd*w[:,None],path+wd*w[:,None]],1); V,T=grid(P); V=np.r_[V,V]; T=np.r_[T,T[:,::-1]+len(V)//2]; d.add(name,mat,V,T,np.tile(R(0,0,-1.),(len(V),1)))
def hips(d):
    ys=np.r_[np.linspace(.792,.84,9)[:-1],np.linspace(.84,1.075,24)]; th=np.linspace(0,2*np.pi,72,endpoint=False); P=np.zeros((32,72,3))
    for i,y in enumerate(ys): a=lerpk(y,[(.792,.004),(.80,.040),(.84,.130),(.90,.168),(.96,.168),(1.03,.146),(1.075,.139)]); f=lerpk(y,[(.792,.030),(.81,.060),(.84,.082),(.92,.104),(1.0,.098),(1.075,.092)]); b=lerpk(y,[(.792,.030),(.81,.070),(.84,.098),(.90,.120),(.97,.118),(1.075,.094)]); P[i]=torso(np.full(72,y),th,a,f,b,.88)
    shell(d,'hips','trouser','trouser',P,.004,wrap=True,cen=lambda c: np.c_[cx(c[:,1]),c[:,1],cz(c[:,1])])
    ys=np.linspace(1.028,1.066,6); P=np.array([torso(np.full(72,y),th,.1440-.0012*abs(k-2.5),.0950-.001*abs(k-2.5),.0960,.88) for k,y in enumerate(ys)]); shell(d,'belt','belt','belt',P,.003,wrap=True,cen=lambda c: np.c_[cx(c[:,1]),c[:,1],cz(c[:,1])])
def box(d,name,mat,c,h,rot=None,bev=.25):
    s=np.array([(x,y,z) for x in(-1,1) for y in(-1,1) for z in(-1,1)],float); F=[]
    from scipy.spatial import ConvexHull
    p=np.r_[s*[1-bev,1-bev*h[0]/h[1],1],s*[1,1-bev*h[0]/h[1],1-bev],s*[1-bev,1,1-bev]]*h; hull=ConvexHull(p); T=hull.simplices; V=p if rot is None else p@rot.T; V=V+c; V2=V[T].reshape(-1,3); F=np.arange(len(V2)).reshape(-1,3); n=np.cross(V2[1::3]-V2[0::3],V2[2::3]-V2[0::3]); fl=((V2[0::3]-c)*n).sum(1)<0; F[fl]=F[fl][:,[0,2,1]]; N=np.repeat(n*np.where(fl,-1,1)[:,None],3,0); N/=np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9); d.add(name,mat,V2,F,N)
def tee(d):
    ys=np.linspace(.965,1.497,64); n=96; th=np.linspace(0,2*np.pi,n,endpoint=False); P=np.zeros((64,n,3))
    for i,y in enumerate(ys):
        a=lerpk(y,[(.965,.166),(1.03,.156),(1.12,.138),(1.22,.145),(1.34,.166),(1.41,.168),(1.445,.140),(1.47,.100),(1.497,.074)]); f=lerpk(y,[(.965,.114),(1.05,.103),(1.14,.095),(1.25,.104),(1.34,.106),(1.41,.088),(1.45,.068),(1.497,.050)]); b=lerpk(y,[(.965,.110),(1.10,.090),(1.25,.096),(1.40,.082),(1.497,.050)]); p=torso(np.full(n,y),th,a,f,b,.88)
        o=np.stack([np.sin(th),0*th,-np.cos(th)],-1); w=.0075*g(y,1.05,.075)*(fold(y*24+1.1*np.sin(th*1.0+.5)+.5*np.sin(th*3))-.45)+.0045*g(y,1.20,.09)*(fold(y*14+1.8*np.sin(th+.8))-.5)+.004*ss(1.05,.965,y)*np.sin(th*7+1)
        p=p+o*w[:,None]; p[:,1]+=.010*np.cos(th)*ss(1.02,.965,y)*-1-.030*ss(1.45,1.497,y)*np.cos(th); P[i]=p
    shell(d,'tee','tee','tee',P,.004,wrap=True,cen=lambda c: np.c_[cx(c[:,1]),c[:,1],cz(c[:,1])])
    q=P[-1]; ring(d,'neckband','tee2',q+R(0,.001,0),.0058,.0042)
    return P
def ring(d,name,mat,path,h,w,m=8): # rolled band around a closed path
    n=len(path); c=path.mean(0); D=np.roll(path,-1,0)-np.roll(path,1,0); D/=np.linalg.norm(D,axis=1,keepdims=True); o=path-c; o-=D*(o*D).sum(1,keepdims=True); o[:,1]*=.3; o/=np.linalg.norm(o,axis=1,keepdims=True); u=np.cross(D,o); u*=np.sign(u[:,1:2]); a=np.linspace(0,2*np.pi,m,endpoint=False); P=np.array([path+o*np.cos(k)*w+u*np.sin(k)*h for k in a]); P=np.transpose(P,(1,0,2)); P=np.r_[P,P[:1]]; V,T=grid(P,True); T=d.orient(V,T,lambda q: path[cKDTree(path).query(q)[1]]); d.add(name,mat,V,T)
def collar(d):
    """Turned-up collar standing round the neck, joined to the lapels, points flicking forward."""
    n=90; u=np.linspace(-1,1,n); rows=16; P=np.zeros((rows,n,3)); au=np.abs(u); th=np.pi+u*(np.pi-.50)
    for i in range(rows):
        v=i/(rows-1); hgt=.088*(1-.46*ss(.72,1,au)); fl=.004+.012*v+.016*v**2.2+.016*v*ss(.45,.95,au); y0=1.474-.030*ss(.50,1,au); a=lerpk(y0,COAT['a'])*0+.0835+.010*ss(.5,1,au)+fl; b=.066+.010*ss(.5,1,au)+fl; y=y0+hgt*v
        P[i]=np.stack([cx(1.5)+a*sp(np.sin(th),.92),y,cz(1.48)+.002-b*sp(np.cos(th),.92)-.014*v*ss(.6,1,au)],-1); P[i][:,1]+=(P[i][:,0]-cx(1.5))*tilt(1.5)
    shell(d,'collar','coat','coat2',P,.0045,cen=lambda c: np.tile(R(cx(1.5),1.5,cz(1.5)),(len(c),1)),edge='neon')
def lapel(d,side):
    sg=1 if side>0 else -1; n=75; ys=np.linspace(1.112,1.478,n); m=9; P=np.zeros((n,m,3))
    for i,y in enumerate(ys):
        t0=opening(y,side); k=(y-1.112)/.37; w=lerpk(k,[(0,.001),(.22,.030),(.50,.058),(.70,.080),(.745,.084)]) if k<.75 else lerpk(k,[(.75,.050),(.80,.056),(.92,.050),(1,.040)])
        a,f=lerpk(y,COAT['a']),lerpk(y,COAT['f']); x0=float(a*np.sin(t0)**.82)
        for j in range(m):
            q=j/(m-1); x=min(x0+w*q-.002,a*.97); th=np.arcsin(min((x/a)**(1/.82),1)); p=coat_pt(R(y),R(sg*th))[0] if sg>0 else coat_pt(R(y),R(2*np.pi-th))[0]; lift=.0045+.010*np.sin(np.pi*min(q*1.15,1))*(1-q*.6)+.002; up=.018*q*ss(.55,.80,k); P[i,j]=p+R(sg*np.sin(th)*lift,up,-np.cos(th)*lift)
    shell(d,'lapel%d'%sg,'coat2','coat2',P,.004,cen=lambda c: np.c_[cx(c[:,1]),c[:,1],cz(c[:,1])+.02])
def details(d,P):
    # patch pockets, buttons, chain
    for sg in(-1,1):
        y0,y1=.845,.975; n=16; th0=.98 if sg>0 else .92; path=[]
        for k in range(n): th=th0+(.62)*k/(n-1); th=th if sg>0 else 2*np.pi-th; y=.985-.012*k/(n-1); ys=np.abs(P[:,60,1]-y).argmin(); path.append(coat_pt(R(y),R(th))[0]+R(np.sin(th),0,-np.cos(th))*.0105)
        path=np.array(path); Q=np.stack([path,path+R(0,-.013,0),path+R(0,-.028,0)],1); shell(d,'pocket%d'%sg,'coat2','coat2',Q,.004,cen=lambda c: np.c_[cx(c[:,1]),c[:,1],cz(c[:,1])])
    for y in(1.085,.985): p=coat_pt(R(y),R(opening(y,1)+.12))[0]; disc(d,'btn%.2f'%y,'metal',p+R(.003,0,-.010),.0085)
    th=np.linspace(-.95,.95,40); drop=np.cos(th*np.pi/1.9); path=np.stack([cx(1.48)+.066*np.sin(th*1.45),1.482-.075*drop**1.5,cz(1.46)-.060-.040*drop],-1); tube(d,'chain','metal',path,.0014); disc(d,'tag','metal',path[20]+R(0,-.010,-.003),.0075)
def tube(d,name,mat,path,r,m=6):
    D,f,s=frames(np.asarray(path,float),R(0.1,1.,.2)); a=np.linspace(0,2*np.pi,m,endpoint=False); P=np.array([path+f*np.cos(k)*r+s*np.sin(k)*r for k in a]).transpose(1,0,2); V,T=grid(P,True); T=d.orient(V,T,lambda c: path[cKDTree(path).query(c)[1]]); d.add(name,mat,V,T)
def disc(d,name,mat,c,r,m=16,h=.004):
    a=np.linspace(0,2*np.pi,m,endpoint=False); P=np.array([np.stack([np.cos(a)*q,np.sin(a)*q,np.full(m,z)],-1)+c for q,z in((r,h),(r,0),(r*.86,-h*.5),(r*.7,-h*.4),(.0001,-h*.35))]); V,T=grid(P,True); T=d.orient(V,T,c+R(0,0,h)); d.add(name,mat,V,T)
def boot(d,side):
    from skimage.measure import marching_cubes
    A_=J['an'+side]; f=J['toe'+side]/np.linalg.norm(J['toe'+side]); s=np.cross(R(0,1,0),f); o=R(A_[0],0,A_[2]); h=.0035
    X,Y,Z=np.meshgrid(np.arange(-.075,.075,h),np.arange(-.004,.250,h),np.arange(-.115,.225,h),indexing='ij') # local: x side, y up, z forward
    def el(c,r): return (np.sqrt(((X-c[0])/r[0])**2+((Y-c[1])/r[1])**2+((Z-c[2])/r[2])**2)-1)*min(r)
    def cap(a,b,ra,rb,sx=1.):
        a,b=R(*a),R(*b); ab=b-a; px,py,pz=(X-a[0])/sx,Y-a[1],Z-a[2]; t=np.clip((px*ab[0]/sx+py*ab[1]+pz*ab[2])/(ab@ab),0,1); return np.sqrt((px-ab[0]*t/sx)**2+(py-ab[1]*t)**2+(pz-ab[2]*t)**2)-(ra+(rb-ra)*t)
    def un(a,b,k): q=np.clip(.5+.5*(b-a)/k,0,1); return b*(1-q)+a*q-k*q*(1-q)
    q=cap((0,.10,-.004),(0,.262,.000),.0455,.0515,.95); q=un(q,cap((0,.058,-.030),(0,.050,.020),.043,.042,.92),.03); q=un(q,cap((0,.056,.030),(0.004,.034,.128),.044,.0385,1.10),.045); q=un(q,el((.004,.036,.140),(.046,.036,.050)),.02)
    lv=Y; q+=.0022*np.exp(-((Z-.045)/.03)**2)*np.sin((Y+Z*.9)*150)*(Y>.05) # ankle creases
    q=np.maximum(q,.020-Y); V,T,_,_=marching_cubes(q,0); V=V*h+[-.075,-.004,-.115]; V,T=V,T
    W=lambda v: o+v[:,:1]*s*(1 if side=='R' else -1)+v[:,1:2]*R(0,1,0)+v[:,2:]*f
    from scipy.sparse import coo_matrix
    E=np.r_[T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]; M=coo_matrix((np.ones(len(E)*2),(np.r_[E[:,0],E[:,1]],np.r_[E[:,1],E[:,0]])),(len(V),)*2).tocsr(); M.data[:]=1; dg=np.asarray(M.sum(1)).ravel()
    for _ in range(6): V=V*.4+(M@V)/dg[:,None]*.6
    U=W(V); T=d.orient(U,T,U.mean(0)); d.add('boot'+side,'boot',U,T)
    # sole: outline of the foot, extruded, with a heel block
    z=np.linspace(-.079,.196,46); wR=lerpk(z,[(-.079,.012),(-.066,.031),(-.03,.038),(.03,.036),(.09,.046),(.14,.050),(.175,.036),(.190,.018),(.196,.004)]); ox=lerpk(z,[(-.08,0),(.05,0),(.196,.006)]); pts=np.r_[np.c_[ox+wR,z],np.c_[ox-wR,z][::-1]]; m=len(pts); rows=[]
    for yy,k in((.000,.97),(.004,1.0),(.024,1.02),(.030,1.0),(.030,.6)):
        c=pts.mean(0); q=(pts-c)*k+c; yb=np.where((q[:,1]>.0)&(yy<.012)&(q[:,1]<.055),yy+.010*np.sin(np.clip((q[:,1])/.055,0,1)*np.pi)**.5,yy); toe=.010*ss(.13,.196,q[:,1]); rows.append(W(np.c_[q[:,0],yb+toe,q[:,1]]))
    P=np.array(rows); V,T=grid(P,True); T=d.orient(V,T,V.mean(0)); d.add('sole'+side,'sole',V,T)
    # laces
    for k in range(6):
        t=k/5; y=.078+.140*t; zf=float(np.interp(y,[.07,.09,.12,.22],[.066,.054,.0475,.0525])); w=.020; path=W(np.array([[x,y+.004*np.cos(x/w*1.5),zf-.35*x*x/.02] for x in np.linspace(-w,w,9)])+[0,0,.0025]); tube(d,'lace%s%d'%(side,k),'lace',path,.0024)
def build(d):
    P=coat(d); sleeve(d,'R',seed=1); sleeve(d,'L',seed=2,end=.99); hips(d); leg(d,'L'); leg(d,'R'); tee(d); collar(d); lapel(d,1); lapel(d,-1); details(d,P); boot(d,'L'); boot(d,'R')
