"""Aethel's outfit from the design sheet: high-collar navy jacket with cyan piping, white tee, slim black trousers, high-tops, shoulder bag. Hand in pocket, hand at the collar."""
from geo import *; import outfit as O, hands
from outfit import disc,tube,ring
from scipy.spatial import cKDTree
from PIL import Image, ImageDraw
from paths import OUT
R=lambda *v: np.array(v,float); 
J=dict(hipR=R(.090,.928,.0),hipL=R(-.088,.916,.004),knR=R(.052,.505,-.052),knL=R(-.192,.545,-.098),anR=R(-.004,.095,-.020),anL=R(.012,.262,.128),
       shR=R(.166,1.425,.010),shL=R(-.168,1.438,.010),elR=R(.292,1.190,.066),elL=R(-.318,1.190,-.030),wrR=R(.186,.968,-.030),wrL=R(-.232,1.408,-.128))
FT=dict(R=(R(-.16,0,-.98),R(0,1,0)),L=(R(.52,-.78,-.32),R(.30,.50,-.80)))
def tilt(y): return -.06*ss(1.15,1.45,y)+.07*ss(1.15,.95,y)
def cx(y): return lerpk(y,[(.55,.012),(.92,.010),(1.15,.002),(1.35,-.002),(1.56,-.002)])
def cz(y): return lerpk(y,[(.55,.004),(.92,.002),(1.10,-.004),(1.25,.002),(1.40,.012),(1.50,.022),(1.56,.018)])
def sec(y,th,a,bf,bb,e=.84): s,c=np.sin(th),np.cos(th); x=a*sp(s,e); z=np.where(c>0,-bf,bb)*np.abs(c)**e; return np.stack([cx(y)+x,y+x*tilt(y),cz(y)+z],-1)
A_=[(.72,.206),(.82,.200),(.95,.184),(1.05,.170),(1.13,.164),(1.22,.168),(1.31,.178),(1.38,.185),(1.425,.182),(1.448,.165),(1.468,.128),(1.485,.096),(1.505,.080)]
F_=[(.72,.142),(.85,.136),(.98,.124),(1.10,.114),(1.22,.117),(1.32,.116),(1.40,.102),(1.45,.083),(1.485,.070),(1.505,.064)]
B_=[(.72,.158),(.85,.146),(.98,.130),(1.08,.114),(1.15,.108),(1.25,.112),(1.35,.111),(1.42,.097),(1.46,.080),(1.485,.069),(1.505,.062)]
def op(y,side): return lerpk(y,[(.815,1.86),(.90,1.80),(.975,1.66),(1.05,1.24),(1.13,.86),(1.22,.60),(1.30,.50),(1.40,.52),(1.45,.60),(1.50,.80)] if side>0 else [(.72,1.10),(.85,1.02),(1.0,.86),(1.15,.62),(1.28,.44),(1.40,.46),(1.45,.58),(1.50,.80)])
def jk(y,th,off=0.): # jacket surface, folds included
    y=np.atleast_1d(np.asarray(y,float)); th=np.atleast_1d(np.asarray(th,float)); y,th=np.broadcast_arrays(y,th); th=np.mod(th,2*np.pi); p=sec(y,th,lerpk(y,A_),lerpk(y,F_),lerpk(y,B_)); out=np.stack([np.sin(th),0*th,-np.cos(th)],-1); k=th/(2*np.pi); s=np.sin(th)
    sk=ss(1.12,.82,y); w=sk*(.030*(fold(k*9+.10*np.sin(y*8)+.4*np.sin(k*9),.62)-.42)*(.6+.4*np.sin(k*15+1)))
    w=w+.011*g(y,1.10,.060)*(fold(y*15+1.6*np.abs(s)+k*5)-.45)*(.35+.65*np.abs(s))+.0085*ss(1.12,1.22,y)*ss(1.43,1.36,y)*(fold(y*9+np.abs(s)*3.0+.3)-.45)*np.abs(s)**1.5
    d1=np.abs(th-op(y,1)); d2=np.abs(2*np.pi-th-op(y,-1)); w=w+.030*sk*g(d1,0,.35)+.062*sk*g(d2,0,.45)
    return p+out*(w+off)[...,None]
def nrm_(y,th,h=.004): a=jk(y+h,th)-jk(y-h,th); b=jk(y,th+.02)-jk(y,th-.02); n=np.cross(a,b); n/=np.maximum(np.linalg.norm(n,axis=-1,keepdims=True),1e-9); o=np.stack([np.sin(th),0*th,-np.cos(th)],-1); return n*np.sign((n*o).sum(-1,keepdims=True))
def seam(d,name,mat,ys,ths,w,lift=.0016,m=60,taper=False,out=1): # flat piping lying on the jacket
    t=np.linspace(0,1,m); y=np.interp(t,np.linspace(0,1,len(ys)),ys); th=np.interp(t,np.linspace(0,1,len(ths)),ths); p=jk(y,th); n=nrm_(y,th)*out; band(d,name,mat,p,n,w,lift,taper)
def band(d,name,mat,p,n,w,lift=.0016,taper=False):
    D=np.gradient(p,axis=0); D/=np.linalg.norm(D,axis=1,keepdims=True); s=np.cross(D,n); s/=np.linalg.norm(s,axis=1,keepdims=True); w=np.full(len(p),w/2)
    if taper: w*=np.minimum(1,np.minimum(np.arange(len(p)),np.arange(len(p))[::-1])/6+.1)
    P=np.stack([p-s*w[:,None]-n*.001,p-s*w[:,None]*.9+n*lift,p+s*w[:,None]*.9+n*lift,p+s*w[:,None]-n*.001],1); V,T=grid(P); f=np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]); T=T if (f*np.repeat(n,4,0)[T[:,0]]).sum()>0 else T[:,[0,2,1]]; d.add(name,mat,V,T)
def edge(d,name,mat,P,N,idx,inn,w,lift=.0014): # piping along a cloth edge, wrapping both faces. idx: edge points, inn: neighbours further in
    a=np.array([P[i] for i in idx]); b=np.array([P[i] for i in inn]); n=np.array([N[i] for i in idx]); v=b-a; L=np.linalg.norm(v,axis=1,keepdims=True); v=v/np.maximum(L,1e-6)*w; th=.0052; Q=np.stack([a+v+n*lift,a-v*.06+n*lift,a-v*.12-n*th*.5,a-v*.06-n*(th+lift),a+v-n*(th+lift)],1); V,T=grid(Q); f=np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]); m=np.arange(len(T))%8<2; T=T if (f[m]*n[T[m][:,0]//5]).sum()>0 else T[:,[0,2,1]]; d.add(name,mat,V,T)
CY=lambda c: np.c_[cx(c[:,1]),c[:,1],cz(c[:,1])]
def jacket(d):
    ys=np.r_[np.linspace(.815,1.40,64),np.linspace(1.407,1.482,18)]; n=150; P=np.zeros((len(ys),n,3))
    for i,y in enumerate(ys):
        a,b=op(y,1),2*np.pi-op(y,-1); th=np.linspace(a,b,n); P[i]=jk(y,th); k=th/(2*np.pi); P[i][:,1]+=ss(.93,.815,y)*(.016*np.sin(k*4*np.pi+.5)+.035*g(k,.5,.13)-.020*(g(k,op(.815,1)/6.283,.05)+g(k,1-op(.815,-1)/6.283,.06)))
    V,N=shell(d,'jacket','coat','lining',P,.0052,cen=CY); N=N.reshape(P.shape); r=len(ys)
    idx=[(i,0) for i in range(0,r-2)]; edge(d,'pipeR','neon',P,N,idx,[(i,3) for i,_ in idx],.0072); idx=[(i,n-1) for i in range(0,r-2)]; edge(d,'pipeL','neon',P,N,idx,[(i,n-4) for i,_ in idx],.0072)
    idx=[(0,j) for j in range(n)]; edge(d,'hem','coat2',P,N,idx,[(3,j) for _,j in idx],.012)
    y=np.linspace(.825,1.468,40); seam(d,'plkR','neon',y,[op(q,1)+.042/lerpk(q,A_)*1.0+.05 for q in y],.0036); seam(d,'plkL','neon',y,[2*np.pi-op(q,-1)-.042/lerpk(q,A_)*1.0-.05 for q in y],.0036)
    seam(d,'ragR','neon',[1.478,1.40,1.315],[1.02,.98,1.10],.0050); seam(d,'ragL','neon',[1.478,1.40,1.315],[6.283-1.02,6.283-.98,6.283-1.10],.0050); seam(d,'ragRb','coat2',[1.485,1.40,1.300],[2.35,2.28,2.05],.0030); seam(d,'ragLb','coat2',[1.485,1.40,1.300],[6.283-2.35,6.283-2.28,6.283-2.05],.0030)
    for k,q in enumerate((1.395,1.295,1.190,1.085,.975,.875)): t=op(q,1)+.021/lerpk(q,A_)+.02; stud(d,'stud%d'%k,jk(q,t)[0],nrm_(R(q),R(t))[0])
    seam(d,'pocketA','ink',[1.305,1.302],[.93,1.30],.017,.0012,20); seam(d,'pocketB','neon',[1.305,1.302],[.95,1.28],.0055,.0026,20); seam(d,'pleat','coat2',[1.27,1.17],[1.13,1.10],.0022,.0014,20,True)
    crest(d,1.312,6.283-.865)
    for s_ in(1,-1): t=1.55 if s_>0 else 6.283-1.55; seam(d,'vent%d'%s_,'neon',[.825,.96],[t,t+.03*s_],.0040,m=24)
    seam(d,'yoke','coat2',[1.395]*30,np.linspace(2.0,4.283,30),.0028)
    return P
def stud(d,name,p,n,r=.0078):
    M=basis(n); 
    for q,(rr,h,mt) in enumerate(((r,.0026,'metal'),(r*.62,.0034,'metal2'),(r*.30,.0042,'metal'))): a=np.linspace(0,2*np.pi,20,endpoint=False); L=np.r_[np.c_[np.cos(a)*rr,np.sin(a)*rr,0*a],np.c_[np.cos(a)*rr*.94,np.sin(a)*rr*.94,0*a+h],[[0,0,h]]]; V=L@M.T+p; T=[]; m=20; [T.extend([(i,(i+1)%m,m+(i+1)%m),(i,m+(i+1)%m,m+i),(m+i,m+(i+1)%m,2*m)]) for i in range(m)]; d.add(f'{name}_{q}',mt,V,d.orient(V,np.array(T),p-n*.01))
def basis(n,up=(0,1,0)): n=n/np.linalg.norm(n); x=np.cross(up,n); x/=np.linalg.norm(x); return np.stack([x,np.cross(n,x),n],1)
def patch(d,name,mat,p,M,poly,lift): L=np.array([(x,y,lift) for x,y in poly]); V=L@M.T+p; T=np.array([(0,i,i+1) for i in range(1,len(poly)-1)]); d.add(name,mat,V,d.orient(V,T,p-M[:,2]*.02))
def crest(d,y,t):
    p,n=jk(y,t)[0],nrm_(R(y),R(t))[0]; M=basis(n); sh=lambda k:[(x*k*.86,q*k*.90) for x,q in((0,-.026),(.017,-.012),(.019,.017),(.008,.021),(0,.017),(-.008,.021),(-.019,.017),(-.017,-.012))]; c=lambda q:q[::-1]
    for nm,mt,k,l in(('crestA','ink',1.12,.0024),('crestB','neon',1.0,.0032),('crestC','coat2',.72,.0040)): q=[(0,0)]+sh(k)+[sh(k)[0]]; L=np.array([(x,y_,l) for x,y_ in q]); V=L@M.T+p; T=np.array([(0,i,i+1) for i in range(1,len(q)-1)]); d.add(nm,mt,V,d.orient(V,T,p-n*.02))
    patch(d,'crestD','neon',p,M,[(-.010,.007),(-.002,.007),(.009,-.009),(.001,-.009)],.0048); patch(d,'crestE','neon',p,M,[(.004,.009),(.010,.009),(.010,.001),(.007,.001)],.0048)
def collar(d):
    n=110; u=np.linspace(-1,1,n); rows=18; P=np.zeros((rows,n,3)); au=np.abs(u); th=np.pi+u*(np.pi-.66)
    for i in range(rows):
        v=i/(rows-1); hgt=.094+.004*np.cos(u*np.pi)-.004*ss(.8,1,au); y0=1.477-.020*ss(.45,1,au); f=ss(.50,1,au); open_=np.where(u>0,1.25,.95) # his left flap is pulled wider
        a=.084+.006*f+.010*v+.018*v**2*(1-f*.4)+.030*v*f*open_; b=.068+.010*f+.010*v+.016*v**2+.018*v*f; y=y0+hgt*v
        P[i]=np.stack([cx(1.5)+a*sp(np.sin(th),.94),y,cz(1.48)+.003-b*sp(np.cos(th),.94)],-1); P[i][:,1]+=(P[i][:,0]-cx(1.5))*tilt(1.5)
    V,N=shell(d,'collar','coat','coat2',P,.0052,cen=lambda c: np.tile(R(cx(1.5),1.5,cz(1.5)),(len(c),1))); N=N.reshape(P.shape); r=rows
    idx=[(i,0) for i in range(r)]+[(r-1,j) for j in range(1,n)]+[(i,n-1) for i in range(r-2,-1,-1)]; inn=[(min(i,r-4),3) for i in range(r)]+[(r-4,min(max(j,3),n-4)) for j in range(1,n)]+[(min(i,r-4),n-4) for i in range(r-2,-1,-1)]; edge(d,'collar_pipe','neon',P,N,idx,inn,.0078)
    for j,s_ in((8,0),(n-9,1)):
        p=P[1:-3,j]; band(d,'collar_seam%d'%s_,'ink',p,N[1:-3,j],.0016,.0010); 
    q=(10,4); stud(d,'collar_stud',P[q],N[q],.0088); q=(10,n-5); stud(d,'collar_stud2',P[q],N[q],.0088)
def sleeve(d,s,seed):
    sg=1 if s=='R' else -1; S,E,W=J['sh'+s],J['el'+s],J['wr'+s]; C=cat([S,(S+E)/2+R(sg*.012,.004,.004),E,(E+W)/2,W],110); L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(C,axis=0),axis=1))]; t=L/L[-1]; q=np.linspace(0,1,110); C=cat(C,110,np.interp(q,t,q)); t=q
    D=np.gradient(C,axis=0); D/=np.linalg.norm(D,axis=1,keepdims=True); f0=R(0,0,-1.); fo=[]; cur=f0-D[0]*(f0@D[0]); cur/=np.linalg.norm(cur)
    for i in range(110): cur=cur-D[i]*(cur@D[i]); cur/=np.linalg.norm(cur); fo.append(cur.copy())
    fo=np.array(fo); ou=np.cross(D,fo); ou*=np.sign(ou[0]@R(sg,0,0)); m=56; ph=np.linspace(0,2*np.pi,m,endpoint=False); ra=lerpk(t,[(0,.057),(.25,.056),(.5,.053),(.75,.048),(1,.047)]); rb=lerpk(t,[(0,.066),(.25,.061),(.5,.056),(.75,.051),(1,.050)])
    bd=(W-E)/np.linalg.norm(W-E)-(E-S)/np.linalg.norm(E-S); bd/=np.linalg.norm(bd); i0=55; b_ang=np.arctan2(bd@fo[i0],bd@ou[i0]); P=np.zeros((110,m,3)); amp=1.35 if s=='L' else 1.
    for i in range(110):
        ins=np.cos(ph-b_ang); dr=amp*.0110*g(t[i],.52,.080)*(fold(t[i]*14+.9*np.sin(ph-b_ang)+.25*seed)-.45)*(.35+.65*np.clip(ins+.35,0,1.35))-.012*amp*g(t[i],.51,.055)*np.clip(ins,0,1)+.006*g(t[i],.52,.07)*np.clip(-ins,0,1)
        dr+=.0075*g(t[i],.24,.13)*(fold(t[i]*8+ph/np.pi+.3*seed)-.45)+.0065*g(t[i],.76,.09)*(fold(t[i]*11+.8*np.sin(ph+1)+.6*seed)-.45)
        P[i]=C[i]+(ou[i]*np.cos(ph)[:,None]*(ra[i]+dr)[:,None]+fo[i]*np.sin(ph)[:,None]*(rb[i]+dr)[:,None])
    ce=R(sg*.150,1.370+sg*tilt(1.4)*.15,.010); y=ce[1]+.080*np.cos(ph); z=ce[2]-.066*np.sin(ph); Q=np.zeros((m,3))
    for k in range(m): a,f,b=lerpk(y[k],A_),lerpk(y[k],F_),lerpk(y[k],B_); zz=z[k]-cz(y[k]); r_=min(abs(zz)/(f if zz<0 else b),.98); x=a*max(1-r_**(2/.84),0)**(.42); Q[k]=[cx(y[k])+sg*x*.985,y[k]+sg*x*.985*tilt(y[k]),z[k]]
    b=ss(0,.30,t)[:,None,None]; P=Q[None]*(1-b)+P*b+np.stack([np.full(m,sg*1.),0*ph,0*ph],-1)[None]*(.010*np.sin(np.pi*np.clip(t/.34,0,1)))[:,None,None]*np.clip(np.cos(ph)*.5+.5,0,1)[None,:,None]
    ce_=lambda c: C[cKDTree(C).query(c)[1]]; e=104; shell(d,'sleeve'+s,'coat','coat2',P[:e],.0045,wrap=True,cen=ce_)
    def hoop(nm,mt,i0,i1,o,k=4): rr=np.linspace(i0,i1,k); X=[]; [X.append(C[int(i)]+(P[int(i)]-C[int(i)])*(1+o/.048)) for i in rr]; X=np.array(X); X=np.r_[[C[int(rr[0])]+(P[int(rr[0])]-C[int(rr[0])])*.99],X,[C[int(rr[-1])]+(P[int(rr[-1])]-C[int(rr[-1])])*.99]]; V,T=grid(X,True); d.add(nm,mt,V,d.orient(V,T,ce_))
    hoop('cuffpipe'+s,'neon',84,88,.0022); hoop('cuffend'+s,'neon',100,103.9,.0018); hoop('strap'+s,'coat2',92,98,.0040)
    k=int(((np.pi/2 if s=='R' else np.pi/2)+.55*sg)/(2*np.pi)*m)%m; p=P[95][k]; n_=p-C[95]; n_/=np.linalg.norm(n_); M=basis(n_,D[95]); 
    for nm,mt,h_,l in(('buckA','ink',(.0125,.0150),.0060),('buckB','metal2',(.0108,.0132),.0072),('buckC','coat2',(.0060,.0085),.0080)): patch(d,nm+s,mt,p,M,[(-h_[0],-h_[1]),(h_[0],-h_[1]),(h_[0],h_[1]),(-h_[0],h_[1])],l)
    # ribbed knit cuff
    nr=10; m2=72; a2=np.linspace(0,2*np.pi,m2,endpoint=False); X=np.zeros((nr,m2,3)); ax=D[103]
    for i in range(nr): v=i/(nr-1); r_=(.040-.0025*v)*(1+.028*np.sign(np.sin(a2*18))); X[i]=C[101]+ax*(v*.034)+ou[101]*(np.cos(a2)*r_)[:,None]+fo[101]*(np.sin(a2)*r_*1.04)[:,None]
    shell(d,'knit'+s,'knit','knit',X,.004,wrap=True,cen=ce_); return C,D
def tee(d):
    ys=np.linspace(.925,1.497,70); n=110; th=np.linspace(0,2*np.pi,n,endpoint=False); P=np.zeros((70,n,3))
    for i,y in enumerate(ys):
        a=lerpk(y,[(.872,.188),(.95,.186),(1.03,.168),(1.12,.145),(1.22,.148),(1.34,.164),(1.41,.165),(1.445,.132),(1.47,.096),(1.497,.076)]); f=lerpk(y,[(.872,.122),(.98,.116),(1.08,.104),(1.16,.099),(1.25,.105),(1.34,.106),(1.41,.088),(1.45,.074),(1.497,.066)]); b=lerpk(y,[(.872,.126),(1.0,.112),(1.10,.094),(1.25,.094),(1.40,.074),(1.47,.052),(1.497,.050)]); p=sec(np.full(n,y),th,a,f,b,.88)
        o=np.stack([np.sin(th),0*th,-np.cos(th)],-1); w=.0260*g(y,1.00,.085)*(fold(y*11+1.5*np.sin(th*1.0+.7)+.35*np.sin(th*3))-.45)+.0200*g(y,1.19,.10)*(fold(y*7+2.1*np.sin(th+.8))-.45)+.0120*g(y,1.36,.06)*(fold(y*9-1.6*np.abs(np.sin(th*.5+.2)))-.45)+.0080*ss(1.06,.925,y)*(fold(th*7/(2*np.pi)+.2*np.sin(y*20),.6)-.45)
        p=p+o*w[:,None]; p[:,1]+=ss(1.03,.925,y)*(.020*np.sin(th+.5)+.006*np.sin(th*5))-.034*ss(1.445,1.497,y)*np.cos(th); P[i]=p
    for i,y in enumerate(ys): # the shirt always stays inside the jacket
        c_=R(cx(y),0,cz(y)); q=P[i]-c_; j_=jk(np.full(n,min(y,1.46)),th)-c_; rt=np.hypot(q[:,0],q[:,2]); rj=np.hypot(j_[:,0],j_[:,2])-.011; f_=np.minimum(1,rj/rt); P[i][:,0]=c_[0]+q[:,0]*f_; P[i][:,2]=c_[2]+q[:,2]*f_
    shell(d,'tee','tee','tee',P,.004,wrap=True,cen=CY); ring(d,'neckband','tee2',P[-1]+R(0,.001,0),.0062,.0040)
def leg(d,s):
    sg=1 if s=='R' else -1; H,K,A=J['hip'+s],J['kn'+s],J['an'+s]; n=140; t=np.linspace(0,1,n); C=cat([H+R(0,.045,0),H+R(0,-.09,-.004),(H+K)/2+R(0,-.02,-.006),K,(K+A)/2,A-(A-K)/np.linalg.norm(A-K)*.004],n); D=np.gradient(C,axis=0); D/=np.linalg.norm(D,axis=1,keepdims=True); cur=R(0,0,-1.) if s=='R' else R(-.25,0,-1.); fo=[]
    for i in range(n): cur=cur-D[i]*(cur@D[i]); cur/=np.linalg.norm(cur); fo.append(cur.copy())
    fo=np.array(fo); ou=np.cross(D,fo); ou*=np.sign(ou[0]@R(sg,0,0)); m=60; ph=np.linspace(0,2*np.pi,m,endpoint=False); a=lerpk(t,[(0,.062),(.07,.080),(.16,.086),(.35,.074),(.55,.058),(.68,.056),(.85,.051),(1,.050)]); f=lerpk(t,[(0,.070),(.07,.086),(.16,.090),(.35,.079),(.55,.062),(.68,.057),(.85,.054),(1,.056)]); b=lerpk(t,[(0,.104),(.16,.100),(.35,.080),(.55,.060),(.68,.067),(.85,.057),(1,.054)]); P=np.zeros((n,m,3)); q=.4 if s=='R' else .1; bent=1.6 if s=='L' else 1.
    for i in range(n):
        co,si=np.cos(ph),np.sin(ph); fz=np.where(si>0,f[i],b[i]); dr=bent*.0085*g(t[i],.575,.050)*(fold(t[i]*20+.9*co+q)-.45)*(.35+.65*np.clip(-si+.35,0,1.2))+.0075*g(t[i],.44,.085)*(fold(t[i]*9-co*1.4+q)-.45)+.0085*g(t[i],.13,.10)*(fold(t[i]*9+co*sg*1.6+si*.9+q)-.45)+.0060*g(t[i],.74,.10)*(fold(t[i]*9+co*1.3+si+q)-.45)
        dr+=.0120*g(t[i],.955,.050)*(fold(t[i]*17+.8*np.sin(ph+1.2+q*3))-.40); P[i]=C[i]+ou[i]*(co*(a[i]+dr))[:,None]+fo[i]*(si*(fz+dr))[:,None]
    ce_=lambda c: C[cKDTree(C).query(c)[1]]; shell(d,'leg'+s,'trouser','trouser',P,.004,wrap=True,cen=ce_)
    k=0; pth=P[14:n-3,k]; band(d,'side'+s,'stripe',pth,ou[14:n-3],.013,.0010); pth=P[14:n-3,int(m*.25)]; band(d,'crease'+s,'crease',pth,fo[14:n-3],.0016,.0008,True); return P
def hips(d):
    ys=np.r_[np.linspace(.792,.84,9)[:-1],np.linspace(.84,1.06,22)]; th=np.linspace(0,2*np.pi,72,endpoint=False); P=np.zeros((30,72,3))
    for i,y in enumerate(ys): a=lerpk(y,[(.792,.004),(.80,.040),(.84,.130),(.90,.168),(.96,.166),(1.03,.146),(1.06,.140)]); f=lerpk(y,[(.792,.030),(.81,.060),(.84,.082),(.92,.103),(1.0,.097),(1.06,.092)]); b=lerpk(y,[(.792,.030),(.81,.070),(.84,.098),(.90,.120),(.97,.116),(1.06,.094)]); P[i]=sec(np.full(72,y),th,a,f,b,.88)
    shell(d,'hips','trouser','trouser',P,.004,wrap=True,cen=CY)
def shoe_tex():
    W,H=2048,1280; S=6400. # px per metre; z -.10..+.22, y -.0..+.20
    im=Image.new('RGBA',(W,H),(38,42,60,255)); d=ImageDraw.Draw(im); P=lambda *q: [((z+.10)*S,H-(y+.0)*S) for z,y in q]; ink=(8,8,14,255); cy=(38,190,196,255); cd=(22,132,146,255); nv=(26,29,44,255); gr=(70,78,104,255)
    def pl(c,*q): d.polygon(P(*q),fill=c); d.line(P(*q,q[0]),fill=ink,width=9,joint='curve')
    pl(nv,(.105,0),(.112,.052),(.150,.050),(.230,.030),(.230,0))      # toe
    pl(gr,(-.10,0),(-.10,.075),(-.050,.080),(-.030,.030),(.02,.022),(.02,0))  # heel counter
    pl(cy,(-.10,.122),(-.10,.170),(.030,.170),(.030,.150),(-.030,.140)) # ankle panel
    pl(cy,(-.020,.036),(.028,.094),(.052,.088),(.030,.058),(.078,.064),(.100,.040),(.060,.026)) # side flash
    pl(cd,(.004,.040),(.032,.076),(.024,.050),(.064,.054),(.078,.040)); d.line(P((.035,.20),(.030,.145),(.062,.098),(.110,.066)),fill=ink,width=11,joint='curve')
    for o in(.006,): d.line(P((.028,.20),(.022,.143),(.055,.093),(.104,.060)),fill=(96,106,136,255),width=4)
    d.line(P((-.10,.118),(-.034,.134),(.028,.146)),fill=ink,width=9); im.resize((1024,640),Image.LANCZOS).save(OUT+'shoe.png')
def shoe(d,s):
    from skimage.measure import marching_cubes; from scipy.sparse import coo_matrix
    A=J['an'+s]; f,u=FT[s]; f=f/np.linalg.norm(f); u=u-f*(u@f); u/=np.linalg.norm(u); sd=np.cross(u,f); o=A-u*.090; h=.0032; X,Y,Z=np.meshgrid(np.arange(-.075,.075,h),np.arange(-.004,.185,h),np.arange(-.110,.215,h),indexing='ij')
    def cap(a,b,ra,rb,sx=1.): a,b=R(*a),R(*b); ab=b-a; px,py,pz=(X-a[0])/sx,Y-a[1],Z-a[2]; t=np.clip((px*ab[0]/sx+py*ab[1]+pz*ab[2])/(ab@ab),0,1); return np.sqrt((px-ab[0]*t/sx)**2+(py-ab[1]*t)**2+(pz-ab[2]*t)**2)-(ra+(rb-ra)*t)
    def un(a,b,k): q=np.clip(.5+.5*(b-a)/k,0,1); return b*(1-q)+a*q-k*q*(1-q)
    q=cap((0,.09,-.002),(0,.200,-.004),.046,.0515,.93); q=un(q,cap((0,.056,-.030),(0,.048,.020),.043,.042,.92),.03); q=un(q,cap((0,.054,.030),(0.004,.033,.126),.042,.0370,1.12),.045); q=un(q,np.maximum(cap((0,.125,.040),(0,.190,.054),.016,.013,1.7),-9),.012); q=np.maximum(np.maximum(q,.018-Y),Y-(.172+.10*np.clip(Z,0,.08)))
    V,T,_,_=marching_cubes(q,0); V=V*h+[-.075,-.004,-.110]; E=np.r_[T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]; M=coo_matrix((np.ones(len(E)*2),(np.r_[E[:,0],E[:,1]],np.r_[E[:,1],E[:,0]])),(len(V),)*2).tocsr(); M.data[:]=1; dg=np.asarray(M.sum(1)).ravel()
    for _ in range(5): V=V*.4+(M@V)/dg[:,None]*.6
    W=lambda v: o+v[:,:1]*sd*(1 if s=='R' else -1)+v[:,1:2]*u+v[:,2:]*f; U=W(V); d.add('shoe'+s,'shoe',U,d.orient(U,T,U.mean(0)),UV=np.c_[(V[:,2]+.10)/.32,1-V[:,1]/.20])
    z=np.linspace(-.079,.194,50); wR=lerpk(z,[(-.079,.012),(-.066,.032),(-.03,.040),(.03,.038),(.09,.047),(.14,.050),(.172,.037),(.188,.018),(.194,.004)]); ox=lerpk(z,[(-.08,0),(.05,0),(.194,.006)]); pts=np.r_[np.c_[ox+wR,z],np.c_[ox-wR,z][::-1]]; c=pts.mean(0)
    def slab(nm,mt,rows): P=[]; [P.append(W(np.c_[((pts-c)*k+c)[:,0],np.full(len(pts),y)+.011*ss(.12,.194,pts[:,1]),((pts-c)*k+c)[:,1]])) for y,k in rows]; V,T=grid(np.array(P),True); d.add(nm+s,mt,V,d.orient(V,T,V.mean(0)))
    slab('sole','sole',((.0,.5),(.0,.96),(.003,1.0),(.019,1.02),(.030,1.01),(.032,.8))); slab('soleline','sole2',((.0105,.98),(.0105,1.026),(.0130,1.026),(.0130,.98)))
    zf=lambda y: float(np.interp(y,[.060,.075,.095,.12,.165],[.098,.074,.058,.0525,.060]))
    for k in range(6):
        y=.070+.080*k/5; w=.021; 
        for sg_ in((1,-1) if k<5 else (1,)): x=np.linspace(-w,w,11); yy=y+sg_*x/w*.008; tube(d,f'lace{s}{k}{sg_}','lace',W(np.c_[x,yy,[zf(q)+.0045-.30*xx*xx/.022 for q,xx in zip(yy,x)]]),.0024)
    for sg_ in(1,-1): tube(d,f'bow{s}{sg_}','lace',W(np.array([[0,.118,.060],[sg_*.018,.128,.066],[sg_*.034,.112,.062],[sg_*.030,.096,.058]])),.0022)
def bag(d):
    c=R(.070,1.165,.225); M=np.stack([R(.985,.17,0),R(-.17,.985,0),R(0,0,1)],1); n,m=40,64; th=np.linspace(0,2*np.pi,m,endpoint=False); v=np.linspace(-1,1,n)
    def bx(h,e,o): X=np.zeros((n,m,3)); [X.__setitem__(i,np.stack([h[0]*sp(np.sin(th),e)*(1-abs(v[i])**9)**.5,np.full(m,h[1]*v[i]),-h[2]*sp(np.cos(th),e)*(1-abs(v[i])**9)**.5*(1+.10*(1-v[i]))],-1)+o) for i in range(n)]; return X@M.T+c
    X=bx(R(.175,.190,.072),.34,R(0,0,0)); V,T=grid(X,True); d.add('bag','bag',V,d.orient(V,T,c)); X=bx(R(.135,.100,.030),.30,R(0,-.060,.082)); V,T=grid(X,True); d.add('bagpocket','bag2',V,d.orient(V,T,V.mean(0)))
    for x in(-.10,.10): L=np.array([[x,yy,.0790+.007*(1-yy/.19)] for yy in np.linspace(.17,-.17,20)]); band(d,'bagstrap%d'%(x*100),'strap',L@M.T+c,np.tile(M[:,2],(20,1)),.026,.012)
    for sg in(1,-1): # shoulder straps, over the jacket and back under the arm
        Y=[1.330,1.40,1.455]; pth=[c+M@R(sg*.075,.150,-.070)]+[jk(1.440,np.pi-sg*.62,.006)[0]]+[jk(1.468,np.pi/2 if sg>0 else 1.5*np.pi,.010)[0]*1.0]; t=lambda a: a if sg>0 else 2*np.pi-a
        pth=[c+M@R(sg*.075,.155,-.068),jk(1.425,t(2.35),.008)[0],jk(1.472,t(1.62),.010)[0],jk(1.440,t(1.18),.008)[0],jk(1.36,t(1.10),.007)[0],jk(1.27,t(1.12),.007)[0],jk(1.19,t(1.32),.010)[0],jk(1.13,t(1.75),.012)[0],c+M@R(sg*.150,-.140,-.060)]
        p=cat(pth,70); nn=p-np.c_[cx(p[:,1]),p[:,1]-.10*ss(1.40,1.47,p[:,1]),cz(p[:,1])]; nn/=np.linalg.norm(nn,axis=1,keepdims=True); band(d,'shoulder%d'%sg,'strap',p,nn,.030,.0045); band(d,'shoulderline%d'%sg,'strap2',p+nn*.0046,nn,.0030,.0006)
def build(d,skin='skin'):
    shoe_tex(); jacket(d); collar(d); CR,DR=sleeve(d,'R',1); CL,DL=sleeve(d,'L',2); tee(d); hips(d); leg(d,'R'); leg(d,'L'); shoe(d,'R'); shoe(d,'L'); bag(d)
    W=J['wrL']; P,T=hands.hand('L',W+DL[-1]*.004,R(.80,.52,.30),R(.10,-.62,.78),curl=(.50,.62,.72,.80),thumb=.38,size=.94); d.add('handL',skin,P,T)
    W=J['wrR']; P,T=hands.hand('R',W+DR[-1]*.004,R(-.30,-.95,-.05),R(-.72,.10,.55),curl=(.2,.25,.3,.3),thumb=.10,size=.94); d.add('handR',skin,P,T)
    pk=np.array([sec(R(y),R(t),.172,.108,.12,.88)[0] for y,t in((.955,1.05),(.935,1.22),(.910,1.40))]); band(d,'pocketline','ink',cat(pk,20),np.tile(R(.5,0,-.85),(20,1)),.0030,.0016)
