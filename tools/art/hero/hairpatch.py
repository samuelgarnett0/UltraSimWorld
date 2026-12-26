"""Puts a freshly built head of hair into hero.bin without rebuilding the rest."""
import sys,os,json,zlib; from kit import *; import hair3, mouth; un=hair3.un
from paths import OUT
GAME=__file__.rsplit('/tools/',1)[0]+'/assets/hero/'; C_='/home/user/art/cache/head.npz'
if not os.path.exists(C_): import vroid; vroid.TAG=''; h=vroid.head(expr={}); s=[p for p in h.parts if p[0]=='scalp'][0]; np.savez(C_,skin=h.skin,eye=h.eye,sv=s[2],sf=s[3],sn=s[5])
z=np.load(C_); at_=R(0,1.511,.000); NB=len(BN)
def weights(V,C):
    w=np.zeros((len(V),NB),'f4'); w[:,IX['head']]=1; y,x,zz=V[:,1],V[:,0],V[:,2]; t=C[:,2]*ss(1.70,1.60,y); fr=ss(-.040,-.075,zz)*ss(.085,.055,np.abs(x)); bk=ss(.03,.07,zz); sd=(1-fr)*(1-bk); q=ss(.35,1.,C[:,2])*ss(1.72,1.62,y)
    for f_,b1,b2 in((fr,'hf1','hf2'),(bk,'hb1','hb2'),(sd*(x>0),'hs1_r','hs2_r'),(sd*(x<=0),'hs1_l','hs2_l')): g_=q*f_; e=ss(.5,1,q); w[:,IX[b1]]+=g_*(1-e); w[:,IX[b2]]+=g_*e; w[:,IX['head']]-=g_
    tf=ss(1.782,1.798,y)*ss(.06,.04,np.hypot(x,zz-.02)); w*=(1-tf)[:,None]; w[:,IX['ht1']]+=tf; return w
S_='/home/user/art/cache/skin0.npz' # the skin as hero/build.py left it
def read():
    fh=open(GAME+'hero.bin','rb'); n=int.from_bytes(fh.read(4),'little'); H=json.loads(fh.read(n)); return H,zlib.decompress(fh.read())
def write(H,raw): H['raw']=len(raw); j=json.dumps(H).encode(); open(GAME+'hero.bin','wb').write(len(j).to_bytes(4,'little')+j+zlib.compress(raw,6))
def size(e): return e['nv']*88+e['ni']*4+e['nm']*e['nv']*12
def pack(V,N,U,C,W,T,M=()):
    i=np.argsort(-W,1)[:,:4]; w=np.take_along_axis(W,i,1); w/=np.maximum(w.sum(1,keepdims=True),1e-6); b=b''.join(np.asarray(a).astype(f).tobytes() for a,f in((V,'<f4'),(N,'<f4'),(U,'<f4'),(U,'<f4'),(C,'<f4'),(i,'<i4'),(w,'<f4'))); return b+T[:,::-1].astype('<i4').tobytes()+b''.join(m.astype('<f4').tobytes() for m in M)
def hair():
    import original; V,N,U,C,T=original.build(); V=V+at_; return V,N,U,C,weights(V,C),T
def skull(): # skin all the way round under the hair, closed off behind the jaw
    import trimesh; v,f=trimesh.remesh.subdivide_loop(z['sv'],z['sf'],1); v=v-un(v-R(0,.14,.006))*.0006; n=normals(v,f); n=np.where(((n*(v-R(0,.14,0))).sum(1)<0)[:,None],-n,n); o=trimesh.creation.icosphere(3); v2=o.vertices*R(.0555,.062,.060)+R(0,.066,.022); q=trimesh.creation.icosphere(2); w=q.vertices*R(.0058,.018,.0075)+R(.0695,.092,-.029); w[:,0]+=(w[:,1]-.092)*.30; v3=np.r_[w,w*R(-1,1,1)]; f3=np.r_[q.faces,q.faces+len(w)]; n3=np.r_[np.tile(R(1,.15,-.1),(len(w),1)),np.tile(R(-1,.15,-.1),(len(w),1))]; V=np.r_[v,v2,v3]; N=np.r_[n,o.vertices,un(n3)]; T=np.r_[f,o.faces+len(v),f3+len(v)+len(v2)] # v3 fills the sliver of daylight between ear and cheek
    fn=np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]); b=(fn*N[T].sum(1)).sum(1)<0; T=T.copy(); T[b]=T[b][:,[0,2,1]]; W=np.zeros((len(V),NB),'f4'); W[:,IX['head']]=1; C=np.zeros((len(V),4)); C[:,0]=1; C[:,1]=np.r_[np.full(len(v),.30),np.full(len(v2),.20),np.full(len(v3),.95)]; C[:,2]=1; return V+at_,N,np.zeros((len(V),2)),C,W,T
def flange(sk,nv,ni,nm): # closes the open underside of the jaw to the neck; moves with the mouth
    V=np.frombuffer(sk[:nv*12],'<f4').reshape(-1,3).astype(float); C=np.frombuffer(sk[nv*40:nv*56],'<f4').reshape(-1,4); T=np.frombuffer(sk[nv*88:nv*88+ni*4],'<i4').reshape(-1,3); T=T[(C[T,0]==0).all(1)]; _,first,inv=np.unique(np.round(V*20000).astype(int),axis=0,return_index=True,return_inverse=True); inv=inv.ravel(); E=np.sort(inv[np.r_[T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]],1); u,c=np.unique(E,axis=0,return_counts=True); u=first[u[(c==1)&(E is not None)]]
    L=V-at_; ok=(L[u][:,:,1].max(1)<.085)&(np.abs(L[u][:,:,0]).max(1)<.078)&(L[u][:,:,1].min(1)>-.03)&(L[u][:,:,2].max(1)<.03)&~((np.abs(L[u][:,:,0]).max(1)<.03)&(L[u][:,:,1].min(1)>.028)); u=u[ok]; a=u[:,0]; b=u[:,1]; inn=lambda i: np.c_[L[i][:,0]*.30,L[i][:,1]*.75+.022,np.full(len(i),.018)]; m=len(a); P=np.r_[L[a],L[b],inn(a),inn(b)]; N=un(np.r_[np.tile(R(0,-.8,.5),(2*m,1)),np.tile(R(0,-.9,.3),(2*m,1))]+np.r_[L[a],L[b],L[a],L[b]]*R(5,0,0)); i=np.arange(m); T2=np.r_[np.c_[i,i+m,i+3*m],np.c_[i,i+3*m,i+2*m]]; fn=np.cross(P[T2[:,1]]-P[T2[:,0]],P[T2[:,2]]-P[T2[:,0]]); bad=(fn*N[T2].sum(1)).sum(1)<0; T2[bad]=T2[bad][:,[0,2,1]]; C2=np.zeros((4*m,4)); C2[:,0]=1; C2[:,1]=.25; W=np.zeros((4*m,NB),'f4'); W[:,IX['head']]=1; print('jaw edge',m); return (P+at_,N,np.zeros((4*m,2)),C2,W,T2),np.r_[a,b,a,b]
def neckshade(sk,nv):
    a=nv*40; C=np.frombuffer(sk[a:a+nv*16],'<f4').reshape(-1,4).copy(); V=np.frombuffer(sk[:nv*12],'<f4').reshape(-1,3)-at_; n=C[:,0]==1; x=np.abs(V[n,0]); line_=-.040+x*.62-np.clip(V[n,2],0,1)*.4; C[n,1]=np.clip(.5+(line_-V[n,1])/.09,0,1); h=C[:,0]==2; C[h,1]=1; return sk[:a]+C.astype('<f4').tobytes()+sk[a+nv*16:]
def patch():
    H,raw=read(); p=0; P={}
    for e in H['parts']: P[e['name']]=raw[p:p+size(e)]; p+=size(e)
    if H.get('skull'): sk=open(S_,'rb').read(); nv0,ni0=H['skull']
    else: sk=P['skin']; e=[q for q in H['parts'] if q['name']=='skin'][0]; nv0,ni0=e['nv'],e['ni']; open(S_,'wb').write(sk); H['skull']=[nv0,ni0]
    H['parts']=[e for e in H['parts'] if e['name']!='hair']; out=[] # hair lives in files of its own now: cuts.py, cutpack.py
    for e in H['parts']:
        if e['name']=='skin':
            nm=e['nm']; sk=mouth.jaw(neckshade(sk,nv0),nv0,ni0,nm,H['morphs']); q=skull(); g,src=flange(sk,nv0,ni0,nm); n1=len(q[0]); q=tuple(np.r_[q[i],g[i]+(n1 if i==5 else 0)] for i in range(6)); n=len(q[0]); b=pack(*q); o=[]; a=c=0
            for w,ty in((12,1),(12,1),(8,1),(8,1),(16,1),(16,1),(16,1)): o+=[sk[a:a+nv0*w],b[c:c+n*w]]; a+=nv0*w; c+=n*w
            o+=[sk[a:a+ni0*4],(np.frombuffer(b[c:],'<i4')+nv0).astype('<i4').tobytes()]; a+=ni0*4
            for k in range(nm): mo=np.frombuffer(sk[a:a+nv0*12],'<f4').reshape(-1,3); o+=[sk[a:a+nv0*12],np.r_[np.zeros((n1,3),'f4'),mo[src]].astype('<f4').tobytes()]; a+=nv0*12
            out.append(b''.join(o)); e.update(nv=nv0+n,ni=ni0+int(q[5].size)); print('skin',e['nv'],e['ni']//3)
        elif e['name']=='eyes': out.append(mouth.pieces(sk,nv0,ni0,e['nm'],H['morphs'],P['eyes'],e))
        else: out.append(P[e['name']])
    b=b''.join(out); H['raw']=len(b); j=json.dumps(H).encode(); open(GAME+'hero.bin','wb').write(len(j).to_bytes(4,'little')+j+zlib.compress(b,6)); print('patched')
if __name__=='__main__': patch()
