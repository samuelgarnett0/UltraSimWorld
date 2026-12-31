import numpy as np,sys
from scipy.io import wavfile
from scipy.signal import stft
n=sys.argv[1]; sr,x=wavfile.read(n+'.wav'); x=x.astype(np.float32)/32768; m=x.mean(1)
hop=512; f,t,Z=stft(m,sr,nperseg=4096,noverlap=4096-hop); M=np.abs(Z); fr=sr/hop
rms=np.sqrt(np.convolve(m**2,np.ones(sr)/sr,'same'))[::sr]; db=20*np.log10(rms+1e-6); print(n,len(m)/sr,'level/s:',' '.join('%d'%v for v in db))
fl=np.maximum(np.diff(np.log1p(20*M),axis=1),0).sum(0); fl-=np.convolve(fl,np.ones(43)/43,'same'); ac=np.correlate(fl,fl,'full')[len(fl)-1:]
best=max((sum(ac[int(round(k*60/b*fr))] for k in(1,2,4,8,16)),b) for b in np.arange(60,180,.05)); bpm=best[1]; print('bpm',bpm,sorted(((round(sum(ac[int(round(k*60/b*fr))] for k in(1,2,4,8,16))/ac[0],3),round(b,2)) for b in np.arange(60,180,.5)),reverse=True)[:8])
# features: log band energies + chroma, at 10 fps
bands=np.geomspace(60,12000,41); B=np.array([M[(f>=a)&(f<b)].sum(0) for a,b in zip(bands,bands[1:])]); B=np.log1p(30*B)
idx=(f>80)&(f<4000); pc=np.round(12*np.log2(f[idx]/440)).astype(int)%12; C=np.array([M[idx][pc==i].sum(0) for i in range(12)]); C/=C.max(0)+1e-6
F=np.vstack([B/B.std()-B.mean(1,keepdims=True)/B.std(),C*2.0])
k=8; n2=F.shape[1]//k; F=F[:,:n2*k].reshape(F.shape[0],n2,k).mean(2); F=F/np.linalg.norm(F,axis=0,keepdims=True); fr=fr/k
G=F.T@F; N=n2; w=int(6*fr); res=[]
for lag in range(int(45*fr),N-2*w):
    s=np.diagonal(G,lag); c=np.cumsum(np.r_[0,s]); q=(c[2*w:]-c[:-2*w])/(2*w)
    for i in np.argsort(-q)[:3]: res.append((q[i],lag/fr,(i+w)/fr))
res.sort(reverse=True); out=[]
for r in res:
    if all(abs(r[1]-o[1])>.4 or abs(r[2]-o[2])>6 for o in out): out.append(r)
    if len(out)>=12: break
for r in out: print('sim %.4f  loop %.2fs from %.2f to %.2f  = %.2f beats'%(r[0],r[1],r[2],r[2]+r[1],r[1]*bpm/60))
