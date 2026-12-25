"""Builds Aethel, the lead character, from the CC0 VRoid head and the drawn outfit. Follows the user's design sheet."""
import sys; from geo import *
import numpy as np; import fit2, vroid, heads; from mats import MATS, FIT2
from paths import OUT
R=lambda *v: np.array(v,float)
def neck(d,h,M,at,f=1.,wide=False):
    n=22; C=np.array([R(0,-.095,.030),R(0,-.03,.022),R(0,.03,.020),R(0,.075,.022)]); C=cat(C@M.T+at,n); P=np.zeros((n,40,3)); th=np.linspace(0,2*np.pi,40,endpoint=False)
    for i in range(n): t=i/(n-1); a=lerpk(t,[(0,.066),(.22,.050),(.45,.0435),(.7,.0415),(1,.044)] if wide else [(0,.066),(.25,.044),(.6,.0405),(1,.045)]); b=lerpk(t,[(0,.060),(.25,.048),(1,.048)]); b=b*(.93 if wide else 1); P[i]=C[i]+np.stack([a*f*np.sin(th),0*th,-b*f*np.cos(th)],-1)
    V,T=grid(P,True); T=d.orient(V,T,lambda c: np.c_[0*c[:,0]+C[:,0].mean(),c[:,1],0*c[:,0]+C[:,2].mean()]); d.add('neck','neck',V,T,C=np.tile([.72,0,0,1.],(len(V),1)))
def make(name,h,yaw=-10,pitch=3,roll=4,chin=1.546,seed=4,hairk={},ownneck=False,tall=1.,heavy=1.,new=False,skin='#fbe3cf',haircol='#262935'):
    d=Doc(); fit2.build(d); d.p=[(a,b,V*[1-(tall-1)*.6,tall,1-(tall-1)*.4],N,U,C,T) for a,b,V,N,U,C,T in d.p]; chin*=tall; M=heads.rot(yaw,pitch,roll); at=R(.004,chin,.004); piv=R(0,.02,.03); w=lambda V: (V-piv)@M.T+piv+at
    for n,mat,V,T,U,N in h.parts:
        C=np.tile([1.,0,0,1],(len(V),1)); mz=(np.abs(V[:,0])<.042)&(V[:,1]<h.eye[1]*.80)&(V[:,1]>.012)&(V[:,2]<-.02); C[mz,3]=0; d.add(n,mat,w(V),T,N@M.T,UV=U,C=C)
    neck(d,h,M,at,1.09 if ownneck else 1.22 if hasattr(h,'hair') else 1.,hasattr(h,'hair'))
    if hasattr(h,'hair'):
        import vhair; V,N,U,C,T=vhair.build(h); d.add('hair','hair',w(V),T,N@M.T,UV=U,C=C)
    m=dict(FIT2); m.update(h.mats); sk=dict(base=skin,shade='#e2a3a0',kind=1.,line=.7,ink='#5a2a30',soft=.03,edge=.05); sk['shade']='#d8b9b4' if hasattr(h,'hair') else sk['shade']; m['skin']=sk; m['neck']=dict(sk,edge=.12); m['pen']=dict(shader='face',base='#7d3b3d',shade='#ffffff',kind=3.,line=0.,noshadow=True,pull=.006)
    m['hair']=dict(shader='hair',base=haircol,shade='#6f6c90',lite='#8fa0cc',line=.8,ink='#06060c',prio=1,extra='hairshadow')
    if hasattr(h,'hair'): m['hair'].update(shader='feather',base='#262b44',line=.75)
    if heavy!=1:
        for k_,v_ in m.items(): m[k_]=dict(v_); m[k_]['line']=v_.get('line',1.)*heavy
    d.write(OUT+'%s.bin'%name,m); return d
if __name__=='__main__':
    # hero.py [look ...]: writes out/<look>.bin for the Godot viewer in gd/. D is the resting face.
    EX=dict(D=dict(BRW_Angry=.45,EYE_Angry=.35,EYE_Close=.10),smirk=dict(BRW_Angry=.55,EYE_Angry=.45,EYE_Close=.12,MTH_I=.50,MTH_Fun=.85),talk=dict(BRW_Angry=.35,EYE_Angry=.25,MTH_Joy=.62),shock=dict(BRW_Surprised=.8,BRW_Sorrow=.4,EYE_Surprised=.8,MTH_A=.75,MTH_Surprised=.35),rage=dict(BRW_Angry=1.1,EYE_Angry=.55,EYE_Surprised=.25))
    for n_ in sys.argv[1:] or list(EX): vroid.TAG=n_; make(n_,vroid.head(expr=EX[n_],lop=.55 if n_=='smirk' else 0.),new=True,skin=vroid.SKIN,yaw=-8,pitch=5,roll=4,heavy=1.45,chin=1.527)
