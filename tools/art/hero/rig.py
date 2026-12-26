"""Aethel's skeleton. Bone names match the game's people so every animation works on him; extra bones carry hair, coat tails and bag."""
import numpy as np
R=lambda *v: np.array(v,float)
BN=['hips','spine','chest','neck','head','ua_r','fa_r','ha_r','ua_l','fa_l','ha_l','th_r','sh_r','ft_r','th_l','sh_l','ft_l','cl_r','cl_l','f1_r','f2_r','t1_r','t2_r','f1_l','f2_l','t1_l','t2_l','to_r','to_l']
PAR=[-1,0,1,2,3,17,5,6,18,8,9,0,11,12,0,14,15,2,2,7,19,7,21,10,23,10,25,13,16]
ANG=np.radians(38); UA,FA=.262,.243; SX_,SY,SZ=.158,1.420,.006
REST={'hips':(0,.95,0),'spine':(0,1.08,0),'chest':(0,1.25,0),'neck':(0,1.455,.018),'head':(0,1.533,.016)}
for s,k in(('r',1),('l',-1)):
    y1,y2=SY-UA,SY-UA-FA
    REST.update({'cl_'+s:(k*.026,1.435,-.002),'ua_'+s:(k*SX_,SY,SZ),'fa_'+s:(k*SX_,y1,SZ),'ha_'+s:(k*SX_,y2,SZ-.004),'th_'+s:(k*.086,.920,.0),'sh_'+s:(k*.088,.505,-.002),'ft_'+s:(k*.090,.088,.012),'to_'+s:(k*.094,.022,-.105)})
EX=[] # springy extras: name, parent, position (A-pose = rest for these)
def ex(n,p,q): EX.append(n); BN.append(n); PAR.append(BN.index(p)); REST[n]=q
for s,k in(('r',1),('l',-1)):
    ex('cf1_'+s,'hips',(k*.150,1.000,-.085)); ex('cf2_'+s,'cf1_'+s,(k*.168,.900,-.098)); ex('cf3_'+s,'cf2_'+s,(k*.180,.805,-.104))
    ex('cb1_'+s,'hips',(k*.085,1.000,.122)); ex('cb2_'+s,'cb1_'+s,(k*.092,.900,.140)); ex('cb3_'+s,'cb2_'+s,(k*.098,.805,.150))
ex('hf1','head',(0,1.735,-.050)); ex('hf2','hf1',(0,1.655,-.105)); ex('hf3','hf2',(0,1.600,-.112))
for s,k in(('r',1),('l',-1)): ex('hs1_'+s,'head',(k*.075,1.700,-.010)); ex('hs2_'+s,'hs1_'+s,(k*.100,1.620,-.025)); ex('hs3_'+s,'hs2_'+s,(k*.098,1.550,-.030))
ex('hb1','head',(0,1.680,.100)); ex('hb2','hb1',(0,1.590,.115)); ex('hb3','hb2',(0,1.520,.105))
ex('ht1','head',(0,1.785,.010)); ex('ht2','ht1',(-.02,1.825,.005))
ex('bag1','chest',(.128,1.440,.030)); ex('bag2','bag1',(.188,1.270,.160))
import sys; sys.path.insert(0,__file__.rsplit('/',2)[0]); import handkit; HSZ=.965
for n,p in zip(handkit.BONES,handkit.PARS): BN.append(n); PAR.append(BN.index(p))
REST.update(handkit.rests({s:REST['ha_'+s] for s in 'rl'},HSZ)); FING=set(handkit.BONES)
IX={b:i for i,b in enumerate(BN)}
def rz(a): c,s=np.cos(a),np.sin(a); return np.array([[c,-s,0],[s,c,0],[0,0,1]])
def bind(): # global rotation and position of every bone in the A-pose the clothes are cut in
    G,T=[],[]
    for b in BN:
        k=1 if b.endswith('_r') else -1; arm=b[:3] in('ua_','fa_','ha_','f1_','f2_','t1_','t2_') or b in FING
        if arm: S=np.array(REST['ua_r' if k>0 else 'ua_l']); M=rz(k*ANG); G.append(M); T.append(S+M@(np.array(REST[b])-S))
        else: G.append(np.eye(3)); T.append(np.array(REST[b],float))
    return G,T
for s,k in(('r',1),('l',-1)): # fingers hang from the hand
    x,y,z=REST['ha_'+s]; REST.update({'f1_'+s:(x,y-.092,z-.002),'f2_'+s:(x,y-.130,z-.004),'t1_'+s:(x,y-.026,z-.024),'t2_'+s:(x,y-.062,z-.046)})
def A(b): return bind()[1][IX[b]]
