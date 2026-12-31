import sys,numpy as np; sys.path.insert(0,sys.argv[1]); import cut
from scipy.io import wavfile
if sys.argv[2]=='blue': # the quiet end runs into the quiet beginning, 66 bars on
    sr,y,A0=cut.go('blue',7.0,66*240/102,7,8.0,14.0); cut.save('blue','o_blue',sr,y,A0,-12.5)
else: # it stops dead on its last chord: that rings on over the start of the first full verse, 78 bars back
    sr,x=wavfile.read('lanes.wav'); x=x.astype(float)/32768; m=x.mean(1); F,fr=cut.flux(m,sr); e=F.sum(0); q=int(169.2*fr); w=int(.09*fr); B=(q-w+int(e[q-w:q+w].argmax()))/fr; L=78*240/124; q=int((B-L)*fr); A_=(q-w+int(e[q-w:q+w].argmax()))/fr; print('last chord %.3f, verse %.3f, bars apart %.3f'%(B,A_,(B-A_)*124/240))
    A=int((A_-.012)*sr); E=int((B-.012)*sr); T=int(1.8*sr); u=(np.cos(np.linspace(0,np.pi/2,T))**2)[:,None]; st=max(0,int(np.argmax(np.abs(m)>.004))-int(.02*sr)); y=np.vstack([x[:E],x[A:A+T]+x[E:E+T]*u*.6])[st:]; A0=A+T-st; cut.save('lanes','o_lanes',sr,y,A0,-11.5)
