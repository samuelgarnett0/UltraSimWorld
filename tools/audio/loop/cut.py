import numpy as np,sys,subprocess
from scipy.io import wavfile
from scipy.signal import stft
def flux(m,sr,hop=128):
    f,t,Z=stft(m,sr,nperseg=1024,noverlap=1024-hop,padded=False); L=np.log1p(30*np.abs(Z)); return np.maximum(np.diff(L,axis=1),0),sr/hop
def go(n,A,lag,win,lo,hi):
    sr,x=wavfile.read(n+'.wav'); x=x.astype(np.float64)/32768; m=x.mean(1)
    # lag, refined on where the hits land
    a=m[int((A-1)*sr):int((A+win)*sr)]; b=m[int((A+lag-1.12)*sr):int((A+lag+win+.12)*sr)]; Fa,fr=flux(a,sr); Fb,_=flux(b,sr); k=Fb.shape[1]-Fa.shape[1]
    s=[np.sum(Fa*Fb[:,i:i+Fa.shape[1]])/np.linalg.norm(Fb[:,i:i+Fa.shape[1]])/np.linalg.norm(Fa) for i in range(k)]; i=int(np.argmax(s)); L=int(round((lag-.12+i/fr)*sr))
    # finer still, on the wave itself
    P=int(A*sr); seg=m[P:P+sr*4]; r=range(-140,141); c=[np.dot(seg,m[P+L+d:P+L+d+len(seg)])/np.linalg.norm(seg)/np.linalg.norm(m[P+L+d:P+L+d+len(seg)]) for d in r]; j=int(np.argmax(c))
    if c[j]>.3: L+=r[j]
    print(n,'lag %.4f s, hits agree %.3f, wave agree %.3f'%(L/sr,s[i],c[j]))
    # cut just before a clear hit that both sides share, where the levels are closest
    Fm,fr=flux(m,sr); e=Fm.sum(0); best=None
    for t in np.arange(lo,hi,.01):
        q=int(t*fr); q2=int((t+L/sr)*fr); 
        if q2+20>=len(e): break
        o=min(e[q-1:q+3].max(),e[q2-1:q2+3].max())/(np.median(e[q-200:q+200])+1e-6)
        la=20*np.log10(np.sqrt(np.mean(m[int(t*sr):int((t+2)*sr)]**2))+1e-6); lb=20*np.log10(np.sqrt(np.mean(m[int((t-2)*sr)+L:int(t*sr)+L]**2))+1e-6); v=min(o,4)-.35*abs(la-lb)
        if best is None or v>best[0]: best=(v,t,o,la,lb)
    v,t,o,la,lb=best; print('  cut at %.2f / %.2f, hit x%.1f, level in %.1f before %.1f dB'%(t,t+L/sr,o,la,lb))
    A0=int((t-.012)*sr); B0=A0+L; fd=int(.045*sr); y=x[:B0].copy(); w=np.linspace(0,np.pi/2,fd)[:,None]; y[-fd:]=y[-fd:]*np.cos(w)+x[A0-fd:A0]*np.sin(w)
    # leading silence off
    st=np.argmax(np.abs(m)>.004); st=max(0,st-int(.02*sr)); return sr,y[st:],A0-st
def seam(y,sr,A0):
    z=np.vstack([y[-sr*6:],y[A0:A0+sr*6]]); m=z.mean(1); F,fr=flux(m,sr); e=F.sum(0); q=int(6*fr); hf=np.abs(np.diff(m)); print('  join: biggest step at join %.4f, elsewhere %.4f; onset there %.0f, others up to %.0f'%(hf[6*sr-50:6*sr+50].max(),np.r_[hf[:6*sr-2000],hf[6*sr+2000:]].max(),e[q-3:q+6].max(),e.max())); return z
def save(n,out,sr,y,A0,target=-11.0):
    wavfile.write(out+'_l.wav',sr,(np.clip(y,-1,1)*32767).astype(np.int16)); r=subprocess.run(['ffmpeg','-hide_banner','-i',out+'_l.wav','-af','ebur128','-f','null','-'],capture_output=True,text=True).stderr; lu=float(r.split('I:')[-1].split('LUFS')[0]); g=10**((target-lu)/20); g=min(g,.98/np.abs(y).max()); print('  loudness %.1f, gain %.2f, loop from %.4f, length %.3f'%(lu,g,A0/sr,len(y)/sr))
    wavfile.write(out+'_l.wav',sr,(y*g*32767).astype(np.int16)); subprocess.run(['ffmpeg','-v','error','-y','-i',out+'_l.wav','-c:a','libvorbis','-q:a','3.5',out+'.ogg'],check=True); wavfile.write(out+'_seam.wav',sr,(seam(y,sr,A0)*g*32767).astype(np.int16)); open(out+'.loop','w').write('%.6f'%(A0/sr))
if __name__=='__main__':
    C={'day':(8,157.09,8,6,16),'night':(6.5,160.0,6,5,11),'city':(9,141.27,8,7.6,16)}
    k=sys.argv[1]; a=C[k]; sr,y,A0=go(k,*a); save(k,'o_'+k,sr,y,A0,float(sys.argv[2]))
