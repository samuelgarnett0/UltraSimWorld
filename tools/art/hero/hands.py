import sys; sys.path.insert(0,__file__.rsplit('/',2)[0])
from geo import *; import body as B
def hand(side,wrist,axis,palm,curl=(.16,.24,.30,.34),spread=.02,thumb=.10,size=.86,gather=.9):
    """Relaxed adult hand. axis: forearm direction, palm: way the palm faces."""
    V=B.shape('male'); J=lambda n: B.joint(V,n); s='l' # source left hand, mirrored for the right
    w=J(s+'-hand'); el=J(s+'-elbow'); F=[[J(f'{s}-finger-{i}-{k}') for k in(1,2,3,4)] for i in(1,2,3,4,5)]
    ids=B.GR['body']; d=(F[2][0]-w); d/=np.linalg.norm(d); keep=ids[((V[ids]-w)@d>-.42)&(np.linalg.norm(V[ids]-w,axis=1)<2.6)]; ks=set(keep); fs=[f for f,g_ in zip(B.F,B.G) if g_=='body' and all(v in ks for v in f)]
    ac=F[1][0]-F[4][0]; nrm=np.cross(d,ac); nrm/=np.linalg.norm(nrm); side_=np.cross(nrm,d); L=lambda p: np.stack([(p-w)@side_,(p-w)@nrm,(p-w)@d],-1)*.1*size # local: across, normal, along
    P=L(V[keep]); jn=[[L(q) for q in f] for f in F]
    best=np.full(len(P),9.); who=np.zeros(len(P),int); 
    for i,f in enumerate(jn):
        for a,b in zip(f[:-1],f[1:]): t=np.clip(((P-a)@(b-a))/((b-a)@(b-a)),0,1); q=np.linalg.norm(P-a-(b-a)*t[:,None],axis=1); m=q<best; best[m]=q[m]; who[m]=i
    pn=P[:,1]; sg=1 if (np.mean([jn[0][2][1]])<0) else 1
    def rotv(X,c,ax,an): ax=ax/np.linalg.norm(ax); q=X-c; co,si=np.cos(an)[:,None],np.sin(an)[:,None]; return c+q*co+np.cross(ax,q)*si+ax*(q@ax)[:,None]*(1-co)
    fl=1. # flex toward the palm
    palmside=np.sign(np.mean(P[(who>0)][:,1]*0)+1)
    for i in range(1,5):
        m=who==i; X=P[m]; f=[q.copy() for q in jn[i]]; ax=R3(-1,0,0); c=curl[i-1]
        lean=lambda g: np.arctan2(g[3][0]-g[0][0],g[3][2]-g[0][2]); an=-gather*(lean(jn[i])-lean(jn[2])); D=f[1]-f[0]; D/=np.linalg.norm(D); X=rotv(X,f[0],R3(0,1,0),an*ss(-.012,.012,(X-f[0])@D)); f=[f[0]]+[rotv(q[None],f[0],R3(0,1,0),np.array([an]))[0] for q in f[1:]] # the scan has the hand stretched open: swing every finger in beside the middle one
        for k,amt in ((0,.75),(1,1.15),(2,.75)):
            D=f[k+1]-f[k]; D/=np.linalg.norm(D); t=(X-f[k])@D; an=fl*c*amt*ss(-.007,.007,t); X=rotv(X,f[k],ax,an); 
            for q in range(k+1,4): f[q]=rotv(f[q][None],f[k],ax,np.array([fl*c*amt]))[0]
        P[m]=X
    m=who==0; X=P[m]; f=[q.copy() for q in jn[0]]; D=f[1]-f[0]; D/=np.linalg.norm(D); t=(X-f[0])@D; X=rotv(X,f[0],R3(0,.6,.4),thumb*ss(0,.03,t)); sx=np.sign(jn[1][0][0]-jn[4][0][0]); X=rotv(X,f[0],R3(1,0,0),.30*gather*ss(-.004,.030,t)); P[m]=rotv(X,f[0],R3(0,1,0),-sx*.30*gather*ss(-.004,.030,t)) # and the thumb closer to the palm
    ix={v:i for i,v in enumerate(keep)}; T=[]
    for f in fs:
        q=[ix[v] for v in f]
        for k in range(1,len(q)-1): T.append((q[0],q[k],q[k+1]))
    a=np.asarray(axis,float); a/=np.linalg.norm(a); p=np.asarray(palm,float); p=p-a*(p@a); p/=np.linalg.norm(p); x=np.cross(p,a)*(1 if side=='L' else -1); M=np.stack([x,p,a],1); T=np.array(T); Wd=P@M.T+np.asarray(wrist); c=Wd.mean(0); n=np.cross(Wd[T[:,1]]-Wd[T[:,0]],Wd[T[:,2]]-Wd[T[:,0]]); T=T if ((Wd[T].mean(1)-c)*n).sum()>0 else T[:,[0,2,1]]; return Wd,T
R3=lambda *v: np.array(v,float)
