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
        front=c[-1][2]<-.045; k_=int(np.clip(round(wm/.0088),1,4)); of=np.linspace(-.72,.72,k_) if k_>1 else R(0.)
        for j,o in enumerate(of):
            t=np.linspace(0,1,len(c)); ww=np.maximum(w,wm*.62*ss(.0,.5,t)); fan=1+.35*t**2; P=c+x*(ww*o*fan)[:,None]+g0*(hh*(.75-.5*o*o)+.0015+.0022*u())[:,None]
            e=P[-1]-P[-2]; P=np.r_[P[:-1],[P[-1]+e*(u(-.75,.40) if front else u(-.7,.35))]]; P[-2:]+=x[-2:]*o*wm*R([.15],[.45])*u(.4,1.3)
            H.blade(P,min(wm/k_*1.45,.0165)/k*u(.85,1.15),.40,bulge=.45,root=.55,ao=1.,seg=14,twist=u(-.35,.35))
    line=lambda a: 40.
    def fl(r,t,h0,l,h1,w,b=.08,c=.10,sp=.5,ao=1.,**q): H.clump(flow(H,r,t,h0,l,h1,bow=u(-b,b),curl=c*(1 if u()<.5 else -1)*u(.4,1.),ph=u(-.5,.8)),w,sp,ao=ao,th=.42,**q)
    for sg in(1,-1): # locks in front of and over the ears
        for a,e,w,l,hh in((64,-44,.0105,.018,.010),(71,-37,.0125,.022,.012),(78,-24,.0130,.026,.015),(86,-13,.0145,.028,.018),(95,-17,.0140,.028,.020),(104,-27,.0140,.026,.019),(112,-36,.0140,.022,.018)): fl((sg*(a+24),62),(sg*(a+u(-3,3)),e+u(-3,3)),.016,l,hh+u(0,.006),w,.06,.10,.7)
    for a in np.linspace(118,242,11): fl((a*.7+180*.3,22+u(-6,6)),(a+u(-7,7),-50+u(-8,9)),.012,.012,.014+u(0,.020),.0135+u(0,.004),.08,.14,.7,.85) # nape flicks
    for a in np.linspace(100,260,13): fl((a*.45+180*.55,60+u(-8,8)),(a+u(-9,9),-14+u(-14,14)),.018,.030,.030+u(0,.018),.0160+u(0,.005),.10,.16,.8) # back layer
    for a0,e0,a1,e1,l,hh,w in((14,78,58,34,.030,.036,.015),(-18,78,-60,32,.030,.038,.015),(40,82,84,38,.030,.038,.015),(-44,82,-88,40,.030,.038,.015),(120,80,102,34,.030,.038,.015),(-124,80,-104,34,.030,.038,.015),(160,78,150,30,.030,.038,.016),(-160,78,-150,30,.030,.038,.016)): fl((a0,e0),(a1+u(-6,6),e1+u(-6,6)),.022,l,hh,w,.10,.16,.9)
    for a in np.linspace(-168,168,15): fl((a+u(-8,8),88),(a+u(-14,14),50+u(-9,9)),.026,.024,.026+u(0,.004),.0200+u(0,.004),.05,.08,.6)
    cr=R(.004,top+.031,.020)
    for q,w in((R(-.044,.026,-.018),.0085),(R(-.026,.034,.004),.0070),(R(.030,.022,.004),.0060)): H.blade(np.array([cr-R(0,.010,0),cr+q*R(.25,.62,.4),cr+q*R(.62,1.,.8),cr+q*R(1.05,.92,1.1)]),w,.5,bulge=.35,ao=1.,seg=10,out=R(0,0,-1.))
    V2,N2,U2,C2,T2=map(np.array,(H.V,H.N,H.U,H.C,H.T)); f=np.cross(V2[T2[:,1]]-V2[T2[:,0]],V2[T2[:,2]]-V2[T2[:,0]]); bad=(f*N2[T2].sum(1)).sum(1)<0; T2[bad]=T2[bad][:,[0,2,1]]
    m=keep[h.lock]; F=T[m[T].all(1)]; e=V-C0; e/=np.linalg.norm(e,axis=1,keepdims=True); Nb=normals(V,F,0); Nb=np.where(((Nb*e).sum(1)<-.2)[:,None],-Nb,Nb)*.6+e*.4; Nb/=np.linalg.norm(Nb,axis=1,keepdims=True)+1e-9; f=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); bad=(f*Nb[F].sum(1)).sum(1)<0; F=F.copy(); F[bad]=F[bad][:,[0,2,1]]
    Va=np.r_[V2,V]; Na=np.r_[N2,Nb]; Ta=np.r_[T2,F+len(V2)]; Ca=np.r_[C2,np.c_[np.full(len(V),.80),np.full(len(V),.5),U[:,1],np.ones(len(V))*.6]]; Ua=np.r_[U2,np.zeros((len(V),2))]
    q=Va-C0; rr=np.linalg.norm(q,axis=1); dn=q/rr[:,None]; from scipy.spatial import cKDTree; kt=cKDTree(dn); tp=np.array([np.percentile(rr[i],90) for i in kt.query_ball_point(dn,.09,workers=4)]); Ca[:,0]*=1-.60*ss(.003,.022,tp-rr); Ua[:,1]=np.degrees(np.arcsin(np.clip(dn[:,1],-1,1)))/90
    return Va,Na,Ua,Ca,Ta
