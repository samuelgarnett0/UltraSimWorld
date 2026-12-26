"""Aethel's own haircut, the one he walked in with: big swept layers. Kept as modelled (src/original_hair.npz), with the stray thorns laid back into the hair and the nape drawn in to a taper."""
import sys,os,numpy as np; HERE=os.path.dirname(os.path.abspath(__file__)); from geo import *; from scipy.spatial import cKDTree
R=lambda *v: np.array(v,float); un=lambda q: q/np.maximum(np.linalg.norm(q,axis=-1,keepdims=True),1e-9)
def build(tidy=True):
    z=np.load(HERE+'/src/original_hair.npz'); V,N,U,C,T=[z[k].astype(float) if k!='T' else z[k].astype(int) for k in 'VNUCT']
    if not tidy: return V,N,U,C,T
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
    c=R(0,.140,.006); q=V-c; r=np.linalg.norm(q,axis=1); d=q/r[:,None]; az=np.abs(np.degrees(np.arctan2(d[:,0],-d[:,2]))); n=len(V); _,L=connected_components(coo_matrix((np.ones(len(T)*2),(np.r_[T[:,0],T[:,1]],np.r_[T[:,1],T[:,2]])),(n,n)),False); hair=C[:,3]>.01; kt=cKDTree(d[hair]); rh=r[hair]
    ref=np.array([np.percentile(rh[i],55) if len(i) else 0 for i in kt.query_ball_point(d,.20,workers=4)]); ex=(r-ref)*(az>72)*(d[:,1]<.72)*(C[:,2]>.55)*hair; m=np.zeros(L.max()+1); np.maximum.at(m,L,ex); gone=m>.0125; print('locks',len(m),'thorns taken off',gone.sum()); keep=~gone[L]; T=T[keep[T].all(1)]
    s=ss(.080,.010,V[:,1])*ss(.0,.02,V[:,2]-.005); a=np.arctan2(V[:,0],V[:,2]-.022); rr=np.hypot(V[:,0],V[:,2]-.022); a2=a*(1-.30*s); rr=rr+.0055*s; V[:,0]=np.where(s>0,np.sin(a2)*rr,V[:,0]); V[:,2]=np.where(s>0,.022+np.cos(a2)*rr,V[:,2])
    u=np.unique(T); k=np.zeros(n,int); k[u]=np.arange(len(u)); V,N,U,C,T=V[u],N[u],U[u],C[u],k[T]
    import hair3 as h; from hairdo import dirv; q=np.load('/home/user/art/cache/head.npz'); H=h.Hair3(q['skin'],q['eye'],11); u=H.rg.uniform; h.nape(H)
    for as_,e0,w,l,up,tip in((np.linspace(128,232,7),-30,.0195,.60,-.006,.012),(np.linspace(134,226,6),-14,.0205,.72,-.006,.010)): # under the long layers at the back
        for a in as_: H.lay(dirv(a+u(-5,5),e0+u(-6,6)),w*u(.85,1.2),bow=u(-.10,.10),curl=u(-.16,.16),up=up,tip=tip,flick=.003,points=3,layer=l,frm=.60,spread=1.3,rise=.42)
    v,nn,uu,cc,t=h.finish(H); cc[:,0]*=.92; print('nape',len(t)); return np.r_[V,v],np.r_[N,nn],np.r_[U,uu],np.r_[C,cc],np.r_[T,t+len(V)]
