"""Close the fingers of the finished hero file in place, without rebuilding him: the hand is made twice, stretched and gathered, and the difference carried over."""
import sys,json,struct,zlib,numpy as np
import os; H=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[H]
import hands; sys.path.remove(H); sys.path.insert(0,H); import kit; from scipy.spatial import cKDTree
F=H.rsplit('/tools/',1)[0]+'/assets/hero/hero.bin'; f=open(F,'rb').read(); n=struct.unpack('<I',f[:4])[0]; j=json.loads(f[4:4+n]); raw=bytearray(zlib.decompress(f[4+n:]))
if j.get('gathered'): sys.exit('already done')
real=hands.hand; p=0
for e in j['parts']:
    nv,ni=e['nv'],e['ni']; pv=p; pn=p+nv*12; pi=p+nv*88; p+=nv*88+ni*4+e['nm']*nv*12
    if e['name']!='skin': continue
    V=np.frombuffer(raw,np.float32,nv*3,pv).reshape(-1,3).copy(); N=np.frombuffer(raw,np.float32,nv*3,pn).reshape(-1,3).copy(); I=np.frombuffer(raw,np.int32,ni,pi).reshape(-1,3)
    for s in 'rl':
        hands.hand=lambda *a,**k: real(*a,gather=0.,**k); A,T=kit.hand(s); hands.hand=real; B_,_=kit.hand(s); t=cKDTree(A); d,i=t.query(V,k=4); near=d[:,0]<.004; w=1/(d+1e-5)**2; w/=w.sum(1,keepdims=True); D=((B_-A)[i]*w[...,None]).sum(1)
        # neighbouring fingers must not borrow from each other: exact corners take their own move
        ex=d[:,0]<2e-4; D[ex]=(B_-A)[i[ex,0]]; print(s,near.sum(),'near',ex.sum(),'exact, moved up to %.3f'%np.linalg.norm(D[near],axis=1).max()); V[near]+=D[near]
        hit=near[I].all(1); fn=np.cross(V[I[hit,1]]-V[I[hit,0]],V[I[hit,2]]-V[I[hit,0]]); acc=np.zeros_like(V); [np.add.at(acc,I[hit,k],fn) for k in range(3)]
        q=np.round(V/2e-5).astype(np.int64); _,g=np.unique(q,axis=0,return_inverse=True); g=g.ravel(); S=np.zeros((g.max()+1,3)); np.add.at(S,g,acc); M=S[g]; L=np.linalg.norm(M,axis=1); mv=near&(np.linalg.norm(D,axis=1)>1e-5)&(L>1e-12); M=M/np.maximum(L,1e-12)[:,None]; sg=np.sign((M[mv]*N[mv]).sum(1).sum()); N[mv]=M[mv]*sg
    raw[pv:pv+nv*12]=V.astype(np.float32).tobytes(); raw[pn:pn+nv*12]=N.astype(np.float32).tobytes()
j['gathered']=1; h=json.dumps(j).encode(); open(F,'wb').write(struct.pack('<I',len(h))+h+zlib.compress(bytes(raw),9)); print('ok')
