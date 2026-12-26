import numpy as np, trimesh; from PIL import Image
H=dict(np.load(__file__.rsplit('/',1)[0]+'/hand.npz')); un=lambda q: q/np.maximum(np.linalg.norm(q,axis=-1,keepdims=True),1e-9)
def rot(a,t): a=un(np.asarray(a,float)); K=np.array([[0,-a[2],a[1]],[a[2],0,-a[0]],[-a[1],a[0],0]]); return np.eye(3)+np.sin(t)*K+(1-np.cos(t))*K@K
def ctl(c1,c2,ct): # the game's three dials -> 15 bends, spread, thumb swing
    A=np.zeros((5,3)); op=1-min(max(c1,0),1)
    for i in range(4): A[i+1]=(.06+.035*i+c1*(.94+.05*i),.14+.03*i+c2*(1.0+.03*i),.07+.02*i+c2*.62)
    sp=np.array([0,.05,.0,-.045,-.10])*op; A[0]=(ct*.55,.10+max(ct,0)*.9+min(ct,0)*.3,.16+max(ct,0)*1.1+min(ct,0)*.5); return A,sp,ct*1.15
def pose(A,sp=None,sw=0.,V=None,sw2=0.):
    sp=np.zeros(5) if sp is None else sp; W=H['W']; V=H['V'] if V is None else V; G=[(np.eye(3),np.zeros(3))]
    for i in range(5):
        R=np.eye(3); p=np.zeros(3); last=np.zeros(3)
        for k in range(3):
            q=H['pos'][i*3+k]; p=p+R@(q-last); last=q; r=rot(H['axis'][i*3+k],A[i][k])
            if k==0: r=(rot((0,1,0),sw)@rot((1,0,0),sw2) if i==0 else rot((1,0,0),sp[i]))@r
            R=R@r; G.append((R,p.copy()))
    o=W[:,:1]*V; P0=np.r_[[[0,0,0]],H['pos']]
    for j in range(1,16): R,p=G[j]; o=o+W[:,j:j+1]*((V-P0[j])@R.T+p)
    return o,G
def view(meshes,d,up=(0,1,0),c=(-.02,-.09,-.01),w=.24,px=360): # meshes: [(V,T,colour)]
    d=un(np.asarray(d,float)); r=un(np.cross(d,up)); u=np.cross(r,d); V=np.concatenate([m[0] for m in meshes]); o=0; F=[]; cid=[]
    for i,(v,t,cc) in enumerate(meshes): F.append(t+o); o+=len(v); cid+= [i]*len(t)
    F=np.concatenate(F); cid=np.array(cid); M=trimesh.Trimesh(V,F,process=False); it=trimesh.ray.ray_pyembree.RayMeshIntersector(M); g=(np.arange(px)+.5)/px-.5; X,Y=np.meshgrid(g,-g); O=np.asarray(c)-d*1.+(X[...,None]*r+Y[...,None]*u)*w; O=O.reshape(-1,3); loc,ir,itr=it.intersects_location(O,np.repeat(d[None],len(O),0),multiple_hits=False)
    N=np.zeros_like(V); n=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); [np.add.at(N,F[:,k],n) for k in range(3)]; N=un(N); b=trimesh.triangles.points_to_barycentric(V[F[itr]],loc); nn=un((N[F[itr]]*b[...,None]).sum(1)); L=un(-d*.6+u*.7-r*.4); s=nn@L; im=np.ones((px*px,3))*.86; z=np.full(px*px,9.); z[ir]=np.linalg.norm(loc-O[ir],axis=1); col=np.array([np.array(m[2])/255 for m in meshes])[cid[itr]]; im[ir]=col*np.where(s>.15,1.05,.74)[:,None]; im=im.reshape(px,px,3); z=z.reshape(px,px); e=np.zeros((px,px),bool)
    for ax_ in(0,1): q=np.abs(np.roll(z,1,ax_)+np.roll(z,-1,ax_)-2*z); e|=q>.0022
    im[e]=.12; return Image.fromarray((np.clip(im,0,1)*255).astype('u1'))
SK=(246,214,190)
VIEWS=[((1,0,0),(0,1,0)),((-1,0,0),(0,1,0)),((0,0,1),(0,1,0)),((0,0,-1),(0,1,0)),((.8,.35,.5),(0,1,0)),((.6,.7,-.5),(0,1,0))]
def board(rows,fn,px=300):
    im=Image.new('RGB',(px*len(VIEWS),px*len(rows)))
    for j,ms in enumerate(rows):
        for i,(d,u) in enumerate(VIEWS): im.paste(view(ms,d,u,px=px),(i*px,j*px))
    im.save(fn,quality=92)
if __name__=='__main__':
    rows=[]
    for c in((0,0,0),(.16,.22,-.04),(.36,.46,-.16),(1.35,1.5,.55),(.85,.95,0)): A,sp,sw=ctl(*c); P,_=pose(A,sp,sw); rows.append([(P,H['T'],SK)])
    board(rows,'/home/user/art/out/hv.jpg')
