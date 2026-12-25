"""Clean tailored shapes for the character mock-ups. Metres, Y up, facing -Z, character's right = +X."""
import numpy as np, json
A=np.array
def ss(a,b,x): t=np.clip((np.asarray(x,float)-a)/(b-a),0,1); return t*t*(3-2*t)
def g(x,c,s): return np.exp(-((np.asarray(x,float)-c)/s)**2)
def sp(v,e): return np.sign(v)*np.abs(v)**e
def ridge(x,k=1.6): f=np.asarray(x)%1.0; return (1-np.abs(f*2-1))**k      # soft pleat, sharp valley
def fold(x,skew=.72): f=np.asarray(x)%1.0; return np.where(f<skew,np.sin(f/skew*np.pi/2)**2,np.clip(np.cos((f-skew)/(1-skew)*np.pi/2),0,1)**1.2) # leaning fold: soft one side, crisp the other
def cat(P,n,ts=None):
    P=np.array(P,float); m=len(P); Q=np.r_[[2*P[0]-P[1]],P,[2*P[-1]-P[-2]]]; o=[]
    for t in (np.linspace(0,m-1,n) if ts is None else np.asarray(ts)*(m-1)):
        i=min(int(t),m-2); u=t-i; a,b,c,d=Q[i:i+4]; o.append(.5*(2*b+(c-a)*u+(2*a-5*b+4*c-d)*u*u+(3*b-a-3*c+d)*u**3))
    return np.array(o)
def lerpk(x,pts): # smooth keyed value
    X=[p[0] for p in pts]; Y=[p[1] for p in pts]; from scipy.interpolate import PchipInterpolator
    return PchipInterpolator(X,Y,extrapolate=True)(np.clip(x,X[0],X[-1]))
def normals(V,T,weld=1):
    n=np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]); N=np.zeros_like(V,float); [np.add.at(N,T[:,k],n) for k in range(3)]
    if weld: _,inv=np.unique(np.round(V*20000).astype(int),axis=0,return_inverse=True); M=np.zeros((inv.max()+1,3)); np.add.at(M,inv.ravel(),N); N=M[inv.ravel()]
    return N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-12)
def grid(P,wrap=False,flip=False):
    r,c=P.shape[:2]; T=[]
    for i in range(r-1):
        for j in range(c if wrap else c-1): a,b,d,e=i*c+j,i*c+(j+1)%c,(i+1)*c+(j+1)%c,(i+1)*c+j; T+=[(a,b,d),(a,d,e)]
    T=np.array(T); return P.reshape(-1,3),(T[:,[0,2,1]] if flip else T)
class Doc:
    def __init__(s): s.p=[]
    def add(s,name,mat,V,T,N=None,UV=None,C=None):
        V=np.asarray(V,float); T=np.asarray(T,int); N=normals(V,T) if N is None else N; UV=np.zeros((len(V),2)) if UV is None else UV; C=np.tile([1.,0,0,1],(len(V),1)) if C is None else C
        s.p.append((name,mat,V,N,UV,C,T)); return N
    def orient(s,V,T,cen): # make faces look away from cen (function or point)
        c=V[T].mean(1); n=np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]); q=cen(c) if callable(cen) else cen; return T if ((c-q)*n).sum(1).sum()>0 else T[:,[0,2,1]]
    def write(s,fn,mats):
        h=[]; b=b''
        for name,mat,V,N,UV,C,T in s.p: h.append(dict(name=name,mat=mat,nv=len(V),ni=T.size)); b+=V.astype('<f4').tobytes()+N.astype('<f4').tobytes()+UV.astype('<f4').tobytes()+np.asarray(C).astype('<f4').tobytes()+T[:,::-1].astype('<i4').tobytes()
        j=json.dumps(dict(parts=h,mats=mats)).encode(); open(fn,'wb').write(len(j).to_bytes(4,'little')+j+b); print(fn,sum(p[6].shape[0] for p in s.p),'tris')
def shell(d,name,mat,lin,P,th=.005,wrap=False,cen=None,C=None,lout=None,edge=None):
    """Outer sheet, lining behind it and a rim joining them: reads as real cloth with thickness."""
    V,T=grid(P,wrap); T=d.orient(V,T,cen); N=normals(V,T); d.add(name,mat,V,T,N,C=C); Vi=V-N*th; d.add(name+'_in',lin,Vi,T[:,::-1])
    r,c=P.shape[:2]; loops=[]
    if not wrap: idx=[i*c for i in range(r)]+[(r-1)*c+j for j in range(1,c)]+[i*c+c-1 for i in range(r-2,-1,-1)]+[j for j in range(c-2,0,-1)]; loops=[idx]
    else: loops=[[j for j in range(c)],[(r-1)*c+j for j in range(c)]]
    for q in loops:
        q=np.array(q); n=len(q); W=np.r_[V[q],Vi[q]]; k=np.arange(n); k2=(k+1)%n; F=np.r_[np.c_[k,k2,k2+n],np.c_[k,k2+n,k+n]]; m=V.mean(0); F=d.orient(W,F,lambda c: np.repeat(V[q].mean(0)[None],len(c),0)); d.add(name+'_rim',edge or mat,W,F)
    return V,N
def frames(C,ref):
    D=np.gradient(C,axis=0); D/=np.linalg.norm(D,axis=1,keepdims=True); ref=np.broadcast_to(ref,C.shape); f=ref-D*(ref*D).sum(1,keepdims=True); f/=np.linalg.norm(f,axis=1,keepdims=True); return D,f,np.cross(D,f)
