import sys,numpy as np; sys.path.insert(0,sys.argv[1]); import cut
from scipy.io import wavfile
sr,x=wavfile.read('cabinet.wav'); x=x.astype(float)/32768
A=int(4.212*sr); L=int(round(348*60/126*sr)); T=int(1.4*sr); st=int(2.9*sr)
w=(np.cos(np.linspace(0,np.pi/2,T))**2)[:,None]; ring=x[A+L:A+L+T]*w*.6
y=np.vstack([x[:A+L],x[A:A+T]+ring]); y=y[st:]; A0=A+T-st
cut.save('cabinet','o_cabinet',sr,y,A0,-11.5)
d=np.abs(np.diff(y.mean(1))); q=A+L-st; print('at the restart: step %.4f, usual max %.4f'%(d[q-60:q+60].max(),d.max()))
