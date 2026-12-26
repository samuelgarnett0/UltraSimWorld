"""Feathered hair: every big lock of the CC0 base is broken into slim pointed strands, then side locks, nape flicks and a small crown tuft are added to match the sheet."""
from geo import *; import hairdo; from hairdo import Hair, Scalp, flow, dirv
R=lambda *v: np.array(v,float)
def lines(V,U,lock,C):
    out=[]
    for l in np.unique(lock):
        v,u=V[lock==l],U[lock==l]; b=np.clip(((u[:,1]-u[:,1].min())/max(np.ptp(u[:,1]),1e-6)*9).astype(int),0,8); rows=[v[b==i] for i in range(9) if (b==i).sum()>=2]
        if len(rows)<4: continue
        c=np.array([r.mean(0) for r in rows]); D=np.gradient(c,axis=0); D/=np.linalg.norm(D,axis=1,keepdims=True)+1e-9; g0=c-C; g0/=np.linalg.norm(g0,axis=1,keepdims=True); x=np.cross(D,g0); x/=np.linalg.norm(x,axis=1,keepdims=True)+1e-9
        w=np.array([np.abs((r-q)@a).max() for r,q,a in zip(rows,c,x)]); h=np.array([((r-q)@a).max() for r,q,a in zip(rows,c,g0)]); out.append((c,x,g0,w,h))
    return out
def build(h,seed=5):
    V,T,U,N=h.hair; sc=Scalp(h.skin,h.skin[:,1].max()); H=Hair(sc,seed); rg=H.rg; u=rg.uniform; k=sc.k; top=h.skin[:,1].max(); C0=sc.C; ey=h.eye[1]
    keep=np.array([(V[h.lock==l][:,1].max()<top+.026) if (h.lock==l).any() else False for l in range(h.lock.max()+1)]) # drop the long antenna strand
    n0=0
    for c,x,g0,w,hh in lines(V,U,h.lock,C0):
        if c[:,1].max()>top+.026: continue
        L=np.linalg.norm(np.diff(c,axis=0),axis=1).sum(); wm=w.max()
        if L<.03: continue
        front=c[-1][2]<-.045; rear=c[:,2].mean()>.012; k_=1 if rear else int(np.clip(round(wm/.0088),1,4)); of=np.linspace(-.72,.72,k_) if k_>1 else R(0.)
        if rear: # back of the head: broad smooth masses, not wisps
            t=np.linspace(0,1,len(c)); P=c+g0*(hh*.55)[:,None]; H.blade(P,min(wm*1.35,.026)/k,.34,bulge=.45,root=.7,ao=1.,seg=14); continue
        for j,o in enumerate(of):
            t=np.linspace(0,1,len(c)); ww=np.maximum(w,wm*.62*ss(.0,.5,t)); fan=1+.35*t**2; P=c+x*(ww*o*fan)[:,None]+g0*(hh*(.75-.5*o*o)+.0015+.0022*u())[:,None]
            e=P[-1]-P[-2]; P=np.r_[P[:-1],[P[-1]+e*(u(-.75,.40) if front else u(-.7,.35))]]; P[-2:]+=x[-2:]*o*wm*R([.15],[.45])*u(.4,1.3)
            H.blade(P,min(wm/k_*1.45,.0165)/k*u(.85,1.15),.40,bulge=.45,root=.55,ao=1.,seg=14,twist=u(-.35,.35))
    line=lambda a: 40.
    def fl(r,t,h0,l,h1,w,b=.08,c=.10,sp=.5,ao=1.,**q): H.clump(flow(H,r,t,h0,l,h1,bow=u(-b,b),curl=c*(1 if u()<.5 else -1)*u(.4,1.),ph=u(-.5,.8)),w,sp,ao=ao,th=.42,**q)
    for sg in(1,-1): # locks in front of and over the ears
        for a,e,w,l,hh in((64,-44,.0105,.018,.010),(71,-37,.0125,.022,.012),(78,-24,.0130,.026,.015),(86,-13,.0145,.028,.018),(95,-10,.0140,.026,.016),(104,-14,.0140,.024,.014)): fl((sg*(a+24),62),(sg*(a+u(-3,3)),e+u(-3,3)),.016,l,hh+u(0,.006),w,.06,.10,.7)
    for i,a in enumerate(np.linspace(122,238,9)): # nape: tapers down the neck into the collar
        d=dirv(a,0); q=[sc.on(a*.75+45,18,.010),sc.on(a,-8,.011),sc.on(a,-30,.009),R(d[0]*.064*k,.040*k,.026*k+d[2]*.060*k),R(d[0]*.058*k,.004*k,.026*k+d[2]*.056*k),R(d[0]*.055*k,-.030*k,.026*k+d[2]*.053*k)]; H.blade(np.array(q),.0165,.30,bulge=.45,root=.8,ao=.62,seg=14)
    for a in np.linspace(112,248,9): fl((a*.45+180*.55,64+u(-6,6)),(a+u(-5,5),-6+u(-9,5)),.016,.022,.016+u(0,.007),.0230+u(0,.005),.05,.07,.55) # back layer ends in broad points
    for a in np.linspace(130,230,5): fl((a*.45+180*.55,80),(a+u(-7,7),14+u(-7,7)),.020,.026,.022+u(0,.006),.0250+u(0,.005),.06,.08,.5)
    for sg in(1,-1): # flicks that break the outline from behind: long smooth locks whose ends turn out
        for a,e,L,w in((108,44,.034,.0160),(102,24,.038,.0180),(102,4,.032,.0180),(106,-14,.022,.0150)):
            a+=u(-5,5); e+=u(-3,3)+(3 if sg>0 else -2); d=dirv(sg*a,0); up=R(0,1,0); m=sc.on(sg*a,e+6,.022+.010*(e>10)); H.blade(np.array([sc.on(sg*(a+20),min(e+58,86),.012),sc.on(sg*(a+10),e+38,.021),sc.on(sg*(a+3),e+20,.024),m,m+(d*L*.42-up*.013)*k,m+(d*L-up*.017)*k]),w,.40,bulge=.50,root=.55,ao=1.,seg=22,out=R(d[0]*.35,.1,1.))
    for a0,e0,a1,e1,l,hh,w in((14,78,58,34,.030,.036,.015),(-18,78,-60,32,.030,.038,.015),(40,82,84,38,.030,.038,.015),(-44,82,-88,40,.030,.038,.015),(120,80,102,34,.030,.038,.015),(-124,80,-104,34,.030,.038,.015),(160,78,150,30,.030,.038,.016),(-160,78,-150,30,.030,.038,.016)): fl((a0,e0),(a1+u(-6,6),e1+u(-6,6)),.022,l,hh,w,.10,.16,.9)
    for a in np.linspace(-168,168,15): fl((a+u(-8,8),88),(a+u(-14,14),50+u(-9,9)),.026,.024,.026+u(0,.004),.0200+u(0,.004),.05,.08,.6)
    cr=R(.004,top+.031,.020)
    H.blade(np.array([cr+R(-.004,-.012,0),cr+R(-.010,.008,.002),cr+R(-.002,.026,.004),cr+R(.018,.036,.006),cr+R(.036,.036,.008)]),.0068,.5,bulge=.40,root=.9,ao=1.,seg=18,out=R(0,.1,-1.))
    V2,N2,U2,C2,T2=map(np.array,(H.V,H.N,H.U,H.C,H.T)); f=np.cross(V2[T2[:,1]]-V2[T2[:,0]],V2[T2[:,2]]-V2[T2[:,0]]); bad=(f*N2[T2].sum(1)).sum(1)<0; T2[bad]=T2[bad][:,[0,2,1]]
    m=keep[h.lock]; F=T[m[T].all(1)]; e=V-C0; e/=np.linalg.norm(e,axis=1,keepdims=True); Nb=normals(V,F,0); Nb=np.where(((Nb*e).sum(1)<-.2)[:,None],-Nb,Nb)*.6+e*.4; Nb/=np.linalg.norm(Nb,axis=1,keepdims=True)+1e-9; f=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); bad=(f*Nb[F].sum(1)).sum(1)<0; F=F.copy(); F[bad]=F[bad][:,[0,2,1]]
    V=V*R(.95,1,1); V2=V2*R(.95,1,1)
    Va=np.r_[V2,V]; Na=np.r_[N2,Nb]; Ta=np.r_[T2,F+len(V2)]; Ca=np.r_[C2,np.c_[np.full(len(V),.80),np.full(len(V),.5),U[:,1],np.ones(len(V))*.6]]; Ua=np.r_[U2,np.zeros((len(V),2))]
    q=Va-C0; rr=np.linalg.norm(q,axis=1); dn=q/rr[:,None]; from scipy.spatial import cKDTree; kt=cKDTree(dn); tp=np.array([np.percentile(rr[i],90) for i in kt.query_ball_point(dn,.09,workers=4)]); Ca[:,0]*=1-.60*ss(.003,.022,tp-rr); Ua[:,1]=np.degrees(np.arcsin(np.clip(dn[:,1],-1,1)))/90
    return Va,Na,Ua,Ca,Ta
