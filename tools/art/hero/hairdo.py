"""Messy layered black hair: big clumps from the crown, each a thick tapering blade with a sharp, slightly split tip."""
from geo import *
R=lambda *v: np.array(v,float); rad=np.radians
def dirv(az,el): a,e=rad(az),rad(el); return R(np.sin(a)*np.cos(e),np.sin(e),-np.cos(a)*np.cos(e))
class Scalp:
    def __init__(s,V,size=.24):
        s.k=size/.24; s.C=R(0,.140*s.k,.006*s.k); Q=V[V[:,1]>.02*s.k]-s.C; q=Q[(np.abs(Q[:,0])<.074*s.k)|(Q[:,1]>.03*s.k)]; r=np.linalg.norm(q,axis=1); from scipy.interpolate import RBFInterpolator, LinearNDInterpolator, NearestNDInterpolator
        az=np.degrees(np.arctan2(q[:,0],-q[:,2])); el=np.degrees(np.arcsin(q[:,1]/r)); A3=np.r_[az-360,az,az+360]; E3=np.tile(el,3); r3=np.tile(r,3); ga,ge=np.meshgrid(np.arange(-180,181,5.),np.arange(-60,91,5.)); f=LinearNDInterpolator(np.c_[A3,E3],r3)(ga,ge); nn=NearestNDInterpolator(np.c_[A3,E3],r3)(ga,ge); T=np.where(np.isnan(f),nn,f)
        from scipy.ndimage import gaussian_filter; s.T=gaussian_filter(T,1.0,mode=('nearest','wrap')); s.T[-1]=s.T[-1].mean()
    def r(s,az,el): a=(az+180)%360/5; e=np.clip((el+60)/5,0,29.999); i,j=int(a),int(e); u,v=a-i,e-j; i2=min(i+1,72); T=s.T; return (T[j,i]*(1-u)+T[j,i2]*u)*(1-v)+(T[j+1,i]*(1-u)+T[j+1,i2]*u)*v
    def on(s,az,el,h=0):
        if el>90: el,az=180-el,az+180
        return s.C+dirv(az,el)*(s.r(az,el)+h*s.k)
SEG=1.
class Hair:
    def __init__(s,sc,seed=4): s.sc=sc; s.V,s.N,s.U,s.C,s.T,s.n=[],[],[],[],[],0; s.rg=np.random.default_rng(seed)
    def blade(s,P,w,th=.36,bulge=.40,root=.5,tw=0.,ao=1.,seg=16,twist=0.,out=None):
        seg=max(6,int(seg*SEG)); P=cat(P,seg); t=np.linspace(0,1,seg); k=s.sc.k; w=w*k
        W=w*np.where(t<bulge,root+(1-root)*np.sin(t/bulge*np.pi/2),np.clip((1-(t-bulge)/(1-bulge))*(1+.75*(t-bulge)/(1-bulge)),0,1)**1.12); W=np.maximum(W,.0004)
        D=np.gradient(P,axis=0); D/=np.linalg.norm(D,axis=1,keepdims=True); prof=np.array([(-1,0),(-.78,.46),(-.42,.86),(0,1.),(.42,.80),(.78,.40),(1,0),(.45,-.30),(-.45,-.30)]); m=len(prof); prev=None; tint=s.rg.uniform(); g0=P-s.sc.C; g0/=np.linalg.norm(g0,axis=1,keepdims=True)
        for i in range(seg):
            n=g0[i] if out is None else out; n=n-D[i]*(n@D[i]); n/=np.linalg.norm(n)
            if prev is not None: n=n*.45+prev*.55; n-=D[i]*(n@D[i]); n/=np.linalg.norm(n)
            prev=n; x=np.cross(D[i],n); a=twist*t[i]; n2=n*np.cos(a)+x*np.sin(a); x2=x*np.cos(a)-n*np.sin(a)
            for a_,b_ in prof:
                s.V.append(P[i]+x2*a_*W[i]+n2*b_*W[i]*th*(1.25-.5*t[i])); q=x2*a_*.85+n2*(max(b_,-.2)*.9+.15); q/=np.linalg.norm(q); q=q*.74+g0[i]*.26; s.N.append(q/np.linalg.norm(q)); s.U.append((a_,t[i])); s.C.append((ao*(.70+.30*ss(0,.5,t[i])),tint,t[i],.25+.75*np.clip((1-t[i])*4,0,1)))
        n0=s.n
        for i in range(seg-1):
            for j in range(m): a,b,c,d=n0+i*m+j,n0+i*m+(j+1)%m,n0+(i+1)*m+(j+1)%m,n0+(i+1)*m+j; s.T+=[(a,c,b),(a,d,c)]
        s.n+=seg*m
    def clump(s,P,w,split=.45,th=.36,ao=1.,twist=0.,**k): # main blade plus a slimmer one parting from it near the tip
        s.blade(P,w,th,ao=ao,twist=twist,**k)
        if split:
            Q=cat(P,7); D=Q[-1]-Q[-3]; n=Q[4]-s.sc.C; n/=np.linalg.norm(n); x=np.cross(D/np.linalg.norm(D),n)*(1 if s.rg.uniform()<.5 else -1); q=Q.copy(); f=np.linspace(0,1,7)[:,None]; q+=x*w*s.sc.k*(.35+split*1.5*f**1.6)*np.minimum(f*3,1)+n*.002; q[-1]=q[-2]+(q[-1]-q[-2])*s.rg.uniform(.35,.8); s.blade(q,w*.52,th,ao=ao*.96,twist=twist,**k)
    def cap(s,lift=.012,line=None): # under-layer so no scalp shows
        n,m=48,20; n0=s.n; az=np.arange(n)*360/n-180
        for j in range(m+1):
            for a in az: lo=line(a); el=lo+(90-lo)*(j/m)**.9; p=s.sc.on(a,el,lift*min(1,.2+j/m*4)); s.V.append(p); q=dirv(a,el); s.N.append(q); s.U.append((0,.3)); s.C.append((.55,.5,.2,.0))
        for j in range(m):
            for i in range(n): a,b,c,d=n0+j*n+i,n0+j*n+(i+1)%n,n0+(j+1)*n+(i+1)%n,n0+(j+1)*n+i; s.T+=[(a,b,c),(a,c,d)]
        s.n+=n*(m+1)
def slerp(a,b,t): o=np.arccos(np.clip(a@b,-1,1)); return a if o<1e-4 else (np.sin((1-t)*o)*a+np.sin(t*o)*b)/np.sin(o)
def azel(d): return np.degrees(np.arctan2(d[0],-d[2])),np.degrees(np.arcsin(np.clip(d[1],-1,1)))
def flow(H,root,tip,h0,lift,h1,bow=0,curl=0.,ph=0.,n=8): # path over the skull from one direction to another, rising, falling, curling at the end
    a,b=dirv(*root),dirv(*tip); o=[]; ax=np.cross(a,b); ax/=max(np.linalg.norm(ax),1e-6)
    for t in np.linspace(0,1,n): d=slerp(a,b,t)+ax*(bow*np.sin(np.pi*t)+curl*t**1.5*np.sin(5.0*t+ph)); d/=np.linalg.norm(d); o.append(H.sc.on(*azel(d),h0*(1-t)+lift*np.sin(np.pi*t**.75)+h1*t**2.2))
    return np.array(o)
def mop(sc,eye,seed=4,skin=None,drop=0.,wild=1.):
    from scipy.spatial import cKDTree
    fr=skin[skin[:,2]<-.02]; kd=cKDTree(fr[:,:2]); H=Hair(sc,seed); u=H.rg.uniform; k=sc.k; ex,ey=eye[0],eye[1]; TH=.52
    def line(a): return float(np.interp(abs(a),[0,30,50,62,75,86,95,112,125,140,180],[46,44,38,18,-2,-4,14,12,-18,-34,-36]))
    H.cap(.012,line); sgn=lambda: 1 if u()<.5 else -1
    def fl(r,t,h0,l,h1,w,sp=.5,ao=1.,b=.10,c=.12,**q): H.clump(flow(H,r,t,h0,l*wild,h1*wild,bow=u(-b,b),curl=c*sgn()*u(.5,1.2),ph=u(-.5,.8)),w,sp,ao=ao,th=TH,**q)
    # nape
    for a in np.linspace(120,240,7): fl((a+u(-6,6),10),(a+u(-12,12),-47+u(-8,8)),.010,.010,.016+u(0,.022),.019+u(0,.007),ao=.8)
    # behind the ears and across the back: big overlapping clumps, each turning its own way
    for a in np.linspace(108,252,6): fl((a*.6+180*.4,44),(a+u(-14,14),-26+u(-9,9)),.012,.024,.026+u(0,.028),.026+u(0,.009),b=.18,c=.20,ao=.92)
    for a in np.linspace(100,260,6): fl((a*.35+180*.65,64),(a+u(-15,15),-2+u(-14,12)),.016,.032,.034+u(0,.026),.030+u(0,.010),b=.22,c=.24)
    # sides
    for sg in(1,-1):
        for a,e,w,l,h in((110,-16,.024,.026,.034),(94,-6,.026,.032,.040),(82,-24,.019,.026,.020),(67,-33,.0150,.022,.010),(56,-14,.018,.028,.018)): fl((sg*(a+26),60),(sg*(a+u(-4,4)),e+u(-5,4)),.012,l,h+u(0,.008),w,b=.10,c=.14,ao=.95)
    def fz(x,y): d,i=kd.query([x,max(y,eye[1]-.02)],k=10); w=1/(d+.003); return float((fr[i][:,2]*w).sum()/w.sum())
    def bang(x,y,rx,w,lift,bow,curl=0.,sp_=.4,ao=1.):
        x,y=x*k,y*k; ax=np.degrees(np.arctan2(x,.085*k)); r=sc.on(rx,84,.020); m1=sc.on(rx*.75+ax*.25,66,.030+lift); m2=sc.on(rx*.3+ax*.7+bow*20,47,.028+lift*.9); xm=(m2[0]+x)/2+bow*.020*k; ym=(m2[1]+y)/2; m3=R(xm,ym,min(fz(xm,ym)-(.016+lift*.7)*k,(m2[2]+fz(x,y))/2-.004*k)); m4=R(x-curl*.012*k,y+.016*k,fz(x,y)-(.014+lift*.5)*k); tip=R(x+curl*.006*k,y,fz(x,y)-(.009+lift*.4)*k); H.clump([r,m1,m2,m3,m4,tip],w,sp_,ao=ao,th=.62,seg=20)
    e=ey/k
    for x,y,rx,w,b in((-.056,.020,-52,.014,.2),(-.034,.030,-34,.014,-.1),(-.012,.032,-12,.014,.1),(.012,.032,10,.014,.15),(.036,.030,32,.014,.1),(.058,.020,54,.014,-.2)): bang(x,e+y,rx,w,.000,b,0,.0,.70)
    for x,y,rx,w,b,c,l in((-.070,-.024,-66,.0140,-.35,.9,.009),(-.052,.006,-48,.0140,.45,-1.2,.017),(-.031,.013,-30,.0145,-.50,1.0,.010),(-.004,-.012,-14,.0150,-.75,1.5,.021),(.017,.016,8,.0140,.45,-1.2,.011),(.035,.007,26,.0145,.60,-1.3,.019),(.054,-.004,46,.0135,-.40,1.1,.010),(.072,-.028,66,.0140,.30,-1.0,.015)): bang(x,e+y-drop,rx,w,l,b,c,.42)
    for x,y,rx,w,b,c,l in((-.042,.040,-26,.0130,1.0,-1.4,.031),(.006,.044,14,.0130,-.9,1.4,.034),(.050,.036,36,.0125,.8,-1.2,.029)): bang(x,e+y,rx,w,l,b,c,.4)
    # crown: loose tufts that give the broken silhouette
    for a0,e0,a1,e1,l,h,w in((14,76,66,26,.034,.046,.027),(-20,78,-70,24,.036,.050,.027),(148,76,106,30,.034,.056,.029),(-158,74,-110,28,.036,.060,.029),(44,86,96,48,.034,.056,.025),(-48,86,-100,50,.036,.058,.025),(180,72,190,24,.036,.050,.030),(-150,80,-44,60,.034,.052,.021),(140,82,30,64,.036,.050,.021),(100,78,150,38,.034,.054,.024),(-100,78,-146,36,.034,.056,.024)): fl((a0,e0),(a1+u(-8,8),e1+u(-7,7)),.018,l,h+u(-.004,.010),w,.55,b=.20,c=.26)
    V=np.array(H.V); T=np.array(H.T); N=np.array(H.N); f=np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]); bad=(f*N[T].sum(1)).sum(1)<0; T[bad]=T[bad][:,[0,2,1]]
    # depth between layers: how far each point sits below the hair above it
    C=np.array(H.C); q=V-sc.C; rr=np.linalg.norm(q,axis=1); dn=q/rr[:,None]; kt=cKDTree(dn); top=np.array([np.percentile(rr[i],88) for i in kt.query_ball_point(dn,.10)]); C[:,0]*=1-.55*ss(.004*k,.030*k,top-rr); return V,N,np.array(H.U),C,T
