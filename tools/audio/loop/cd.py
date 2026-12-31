import numpy as np,sys; sys.path.insert(0,sys.argv[1])
import cut
from scipy.io import wavfile
sr,x=wavfile.read('cityday.wav'); x=x.astype(float)/32768; m=x.mean(1); F,fr=cut.flux(m,sr); e=F.sum(0); med=np.median(e)
for a,b in((.5,5),(138,150)):
    p=[(i/fr,round(e[i]/med,1)) for i in range(int(a*fr),int(b*fr)) if e[i]==e[max(0,i-30):i+31].max() and e[i]>3*med]; print([(round(t,3),v) for t,v in p])
A=int(1.012*sr); L=int(143.217*sr); T=int(2.0*sr); st=int(.98*sr)
w=(np.cos(np.linspace(0,np.pi/2,T))**2)[:,None]; ring=x[A+L:A+L+T]*w*.6; u=np.linspace(0,1,int(.03*sr))[:,None]; ring[:len(u)]*=1
y=np.vstack([x[:A+L],x[A:A+T]+ring]); y=y[st:]; A0=A+T-st
cut.save('cityday','o_cityday',sr,y,A0)
d=np.abs(np.diff(y.mean(1))); q=A+L-st; print('at the restart: step %.4f, usual max %.4f'%(d[q-60:q+60].max(),d.max()))
