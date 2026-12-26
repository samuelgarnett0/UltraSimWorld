"""Packs Aethel for the game: assets/hero/hero.bin, atlas.png, face.png, eyes.png."""
import sys,json,time; T0=time.time(); from kit import *; import vroid,vhair,hairdo,trimesh,handkit; from rig import HSZ; from scipy.spatial import cKDTree
from paths import OUT
GAME=__file__.rsplit('/tools/',1)[0]+'/assets/hero/'; say=lambda *a: print(*a,round(time.time()-T0,1),flush=True); NB=len(BN); Gb,Tb=bind()
# ------------------------------------------------ weights
def W0(n): return np.zeros((n,NB),'f4')
def torso(P):
    w=W0(len(P)); y=P[:,1]; a=ss(.98,1.07,y); b=ss(1.12,1.22,y); w[:,IX['hips']]=1-a; w[:,IX['spine']]=a*(1-b); w[:,IX['chest']]=b
    for s,k in(('r',1),('l',-1)):
        S=R(*REST['ua_'+s]); u=(P-S)@R(k*np.sin(ANG),-np.cos(ANG),0); f=ss(-.06,.085,u)*ss(1.270,1.405,y)*ss(.09,.155,P[:,0]*k); c=ss(.03,.12,P[:,0]*k)*ss(1.33,1.44,y)*.45*(1-f); q=1-f-c; w*=q[:,None]; w[:,IX['ua_'+s]]+=f; w[:,IX['cl_'+s]]+=c
    return w
def tails(P,w): # coat below the waist hangs from its own bones
    y=P[:,1]; q=1-ss(.955,1.035,y); lo=1-ss(.850,.925,y); bk=ss(-.045,.055,P[:,2]); r=np.where(np.abs(P[:,2])>.09,(P[:,0]>0)*1.,ss(-.02,.02,P[:,0])); w=w*(1-q[:,None])
    for s,f in(('r',r),('l',1-r)):
        for n,g_ in(('cf',1-bk),('cb',bk)): w[:,IX[n+'1_'+s]]+=q*f*g_*(1-lo); w[:,IX[n+'2_'+s]]+=q*f*g_*lo
    return w
def armw(P,s,t=None):
    k=1 if s=='r' else -1; w=W0(len(P)); E=A('fa_'+s); d=A('ha_'+s)-E; d/=np.linalg.norm(d); u=(P-E)@d; f=ss(-.045,.045,u); w[:,IX['ua_'+s]]=1-f; w[:,IX['fa_'+s]]=f
    if t is not None: a=ss(0,.20,t)[:,None]; w=torso(P)*(1-a)+w*a
    return w
def legw(P,s):
    k=1 if s=='r' else -1; w=W0(len(P)); y=P[:,1]; h=ss(.845,.985,y); m=ss(.045,.0,P[:,0]*k)*ss(.78,.86,y); h=np.maximum(h,m*.75); b=1-ss(.455,.555,y); f=(1-ss(.095,.135,y))*.5; w[:,IX['hips']]=h; w[:,IX['th_'+s]]=(1-h)*(1-b); w[:,IX['sh_'+s]]=(1-h)*b*(1-f); w[:,IX['ft_'+s]]=(1-h)*b*f; return w
def one(P,**k): w=W0(len(P)); [w.__setitem__((slice(None),IX[b]),v) for b,v in k.items()]; return w
def shoew(P,s): w=W0(len(P)); f=ss(-.085,-.125,P[:,2])*.9; a=ss(.135,.175,P[:,1])*.55; w[:,IX['to_'+s]]=f; w[:,IX['sh_'+s]]=a; w[:,IX['ft_'+s]]=1-f-a; return w
def hand(s): # the shared hand, on the end of his arm
    V,T,N,Wh,uv,_=handkit.side(s,HSZ,True); u_=np.unique(T); q_=np.zeros(len(V),int); q_[u_]=np.arange(len(u_)); T=q_[T]; V,N,Wh,uv=V[u_],N[u_],Wh[u_],uv[u_]; i=IX['ha_'+s]; w=W0(len(V)); w[:,i]=Wh[:,0]; e=ss(-.010,.030,V[:,1])*.8; w*=(1-e)[:,None]
    for j in range(15): w[:,IX[f'{handkit.FN[j//3]}{j%3+1}_{s}']]=Wh[:,j+1]*(1-e)
    w[:,IX['fa_'+s]]+=e; V=V*np.where(V[:,1:2]>0,[[.93,1,.93]],1.); return V@Gb[i].T+Tb[i],T,N@Gb[i].T,uv,w
# ------------------------------------------------ mesh bucket
class Bucket:
    def __init__(s): s.r=[]; s.n=0
    def add(s,mat,V,T,N=None,uv=None,m=None,w=None,limb=0.,ao=1.,cen=None,ink=1.):
        V=np.asarray(V,float); T=np.asarray(T,int)
        if N is None:
            n=np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]); c=V[T].mean(1)-(V.mean(0) if cen is None else cen); T=T if (c*n).sum()>0 else T[:,[0,2,1]]; N=normals(V,T)
        else: n=np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]); T=T if (n*N[T].mean(1)).sum()>0 else T[:,[0,2,1]]
        k=len(V); s.r.append((V,N,np.full((k,2),-1.) if uv is None else uv,np.c_[V[:,0]+V[:,2],V[:,1]] if m is None else m,np.c_[np.full(k,mat),np.broadcast_to(ao,k),np.full(k,ink),np.full(k,limb)],w,T+s.n)); s.n+=k
    def done(s): return [np.concatenate([q[i] for q in s.r]) for i in range(7)]
def sheet(b,mat,S,wf,limb=0.,step=(1,1),rows=None,cols=None,lining=None,ink=1.,**k): # a pattern surface, thinned, with its fine normals kept
    P,N,U,M=S.P,S.N,S.uv,S.m; r,c=P.shape[:2]
    if S.wrap: P=np.concatenate([P,P[:,:1]],1); N=np.concatenate([N,N[:,:1]],1); c+=1
    i=np.unique(np.r_[np.arange(0,r,step[0]),r-1]) if rows is None else rows; j=np.unique(np.r_[np.arange(0,c,step[1]),c-1]) if cols is None else cols; p,n,u,m=[A_[np.ix_(i,j)] for A_ in(P,N,U,M)]; V,T=grid(p); w=wf(V); b.add(mat,V,T,n.reshape(-1,3),u.reshape(-1,2),m.reshape(-1,2),w,limb,ink=ink); return p,n,w
def back(b,mat,p,n,wf,th,limb=0.,edges='tblr'): # lining and turned edges, so cloth has thickness
    q=p-n*th; V,T=grid(q); b.add(mat,V,T,-n.reshape(-1,3),None,None,wf(p.reshape(-1,3)),limb,.75)
    for e in edges: a,c,nn={'t':(p[0],q[0],n[0]),'b':(p[-1],q[-1],n[-1]),'l':(p[:,0],q[:,0],n[:,0]),'r':(p[:,-1],q[:,-1],n[:,-1])}[e]; V,T=grid(np.stack([a,c])); o={'t':p[0]-p[1],'b':p[-1]-p[-2],'l':p[:,0]-p[:,1],'r':p[:,-1]-p[:,-2]}[e]; o=o/np.maximum(np.linalg.norm(o,axis=1,keepdims=True),1e-9); b.add(2 if e=='b' and mat==1 and k_hem else mat,V,T,np.r_[o,o],None,None,wf(np.r_[a,a]),limb,.9)
k_hem=False
def outfit():
    global k_hem
    at=Atlas(); jac=jacket(at); col=collar(at); sl={s:sleeve(at,s) for s in 'rl'}; lg={s:leg(at,s) for s in 'rl'}; te=tee(at,jac); cf={s:cuff(at,sl[s],s) for s in 'rl'}; bg=bag(at); art=shoe_art(); at.x+0
    if at.x+art.width+8>at.W: at.x=4; at.y+=at.row+8; at.row=0
    rect=(at.x,at.y,art.width,art.height); at.im.paste(art,rect[:2]); at.row=max(at.row,art.height); print('atlas used',at.y+at.row); say('cloth'); b=Bucket(); m=jac.P.shape[1]; jw=lambda P: tails(P,torso(P)); iv=int(jac.irow(VENT))
    half=[np.unique(np.r_[np.arange(0,m//2,2),m//2-1]),np.unique(np.r_[np.arange(m//2,m,2),m-1])]; n=jac.P.shape[0]; up=np.unique(np.r_[np.arange(0,iv,2),iv]); lo=np.unique(np.r_[np.arange(iv,n,2),n-1]); k_hem=True
    allc=np.unique(np.r_[half[0],half[1]]); p,nn,_=sheet(b,0,jac,jw,rows=up,cols=allc); back(b,1,p[::3,::3] if 0 else p,nn,jw,.0035,edges='lr')
    for h in half: p,nn,_=sheet(b,0,jac,jw,rows=lo,cols=h); back(b,1,p,nn,jw,.0035,edges='blr')
    k_hem=False; cw=lambda P: one(P,chest=.80,neck=.20); p,nn,_=sheet(b,0,col,cw,step=(2,2)); back(b,1,p,nn,cw,.0045,edges='lr'); e=p[0]; q=e-nn[0]*.0045; up_=R(0,1,0); prof=np.stack([e+nn[0]*.0010-up_*.0060,e+nn[0]*.0016-up_*.002,e+nn[0]*.0012+up_*.0008,(e+q)/2+up_*.0016,q-nn[0]*.0010+up_*.0008,q-nn[0]*.0014-up_*.0024]); V,T=grid(prof); b.add(2,V,T,w=cw(V),cen=np.repeat(((e+q)/2-up_*.004).mean(0)[None],len(T),0)*R(0,1,0)+V[T].mean(1)*R(1,0,1)*.93)
    for s,lb in(('r',1.),('l',2.)):
        S=sl[s]; r,c=S.P.shape[:2]; tt=np.linspace(0,1,r); i=np.unique(np.r_[np.arange(0,r-8,2),r-8]); wf=lambda V,s=s,i=i,c=c: armw(V,s,np.repeat(tt[i],len(V)//len(i))); sheet(b,0,S,wf,lb,rows=i,cols=np.unique(np.r_[np.arange(0,c+1,2)]))
        p,nn,_=sheet(b,0,cf[s],lambda V: armw(V,s),lb,step=(1,1)); inn=np.stack([p[-1],cf[s].C[-1]+(p[-1]-cf[s].C[-1])*.90,cf[s].C[-3]+(p[-3]-cf[s].C[-3])*.72,cf[s].C[-5]+(p[-5]-cf[s].C[-5])*.55]); V,T=grid(inn); b.add(1,V,T,w=armw(V,s),limb=lb,ao=np.repeat([.9,.5,.15,.05],p.shape[1]),cen=np.repeat((cf[s].C[-1]+ (cf[s].C[-1]-cf[s].C[-5])*4)[None],len(T),0)*1.)
        b.r[-1]=(b.r[-1][0],)+(np.tile((cf[s].C[-1]-cf[s].C[-5])/np.linalg.norm(cf[s].C[-1]-cf[s].C[-5]),(len(V),1)),)+b.r[-1][2:]
        sheet(b,4,lg[s],lambda V: legw(V,s),3. if s=='r' else 4.,step=(2,2))
        for mt,V,T,uv in shoe(at,s,rect): b.add(mt,V,T,uv=uv,w=shoew(V,s),limb=3. if s=='r' else 4.)
    sheet(b,3,te,torso,5.,step=(2,2)); bw=lambda P: one(P,bag2=1.); sheet(b,10,bg,bw,6.,step=(1,2)); p,nn,x=strap(jac,bg); q=band(p,nn,x,.034,.0036); V,T=grid(q,True); hi=ss(1.20,1.40,V[:,1])[:,None]; w=bw(V)*(1-hi)+torso(V)*hi; b.add(11,V,T,w=w,limb=6.,cen=np.repeat(p,1,0)[np.clip(T[:,0]//q.shape[1],0,len(p)-1)])
    # second strap leaves the buckle and runs down the outer side of the bag
    c_,M_,h_=bg.c,bg.M,bg.h; loc=lambda *v: c_+M_@R(*v); e_=M_@R(0,0,1.); K2=np.array([p[84]+nn[84]*.004,(p[84]*.55+loc(.050,.165,.035)*.45)+e_*.012,loc(.066,.146,h_[2]*.72),loc(.076,.105,h_[2]*1.07),loc(.078,.02,h_[2]*1.16),loc(.076,-.055,h_[2]*1.20)]); p2=cat(K2,60); n2=cat(np.array([nn[84],(nn[84]+e_)/2,(e_+R(0,.7,0))/1.2,e_,e_,e_]),60); D2=np.gradient(p2,axis=0); D2/=np.linalg.norm(D2,axis=1,keepdims=True); n2-=D2*(n2*D2).sum(1,keepdims=True); n2/=np.linalg.norm(n2,axis=1,keepdims=True); x2=np.cross(D2,n2)
    q=band(p2,n2,x2,.030,.0034); V,T=grid(q,True); hi=ss(1.20,1.40,V[:,1])[:,None]; b.add(11,V,T,w=bw(V)*(1-hi)+torso(V)*hi,limb=6.,cen=np.repeat(p2,1,0)[np.clip(T[:,0]//q.shape[1],0,len(p2)-1)])
    for i in(30,84): # sliders on the strap
        q=np.stack([p[i-3+j]+x[i]*a*.021+nn[i]*o for j,(a,o) in enumerate(((0,0),)*0)],0) if 0 else None; c=p[i]+nn[i]*.0030; D=np.cross(nn[i],x[i]); ring=[]; 
        for a in np.linspace(0,2*np.pi,28,endpoint=False): ring.append([c+x[i]*sp(np.cos(a),.35)*(.021+r_*np.cos(t))+D*sp(np.sin(a),.35)*(.013+r_*np.cos(t))+nn[i]*(np.sin(t)*r_+.001) for r_,t in [(.0032,t) for t in np.linspace(0,2*np.pi,6,endpoint=False)]])
        V,T=grid(np.array(ring+[ring[0]]),True); hi=ss(1.12,1.36,V[:,1])[:,None]; b.add(9,V,T,w=bw(V)*(1-hi)+torso(V)*hi,limb=6.,cen=np.repeat(c[None],len(T),0))
    say('assembled'); return at,b
def bake(V,N,scene,n=40,dist=.35): # soft contact shading
    m=trimesh.Trimesh(*scene,process=False); it=trimesh.ray.ray_pyembree.RayMeshIntersector(m) if hasattr(trimesh.ray,'ray_pyembree') else m.ray; g_=np.pi*(3-5**.5); k=np.arange(n)+.5; z=np.sqrt(1-k/n); r=np.sqrt(k/n); L=np.stack([r*np.cos(g_*k),r*np.sin(g_*k),z],1); a=np.where(np.abs(N[:,:1])<.9,[[1,0,0]],[[0,1,0]]); t=np.cross(N,a); t/=np.linalg.norm(t,axis=1,keepdims=True); bt=np.cross(N,t); acc=np.zeros(len(V)); O=V+N*.004
    for l in L:
        d=t*l[0]+bt*l[1]+N*l[2]; loc,ir,_=it.intersects_location(O,d,multiple_hits=False); q=np.zeros(len(V)); q[ir]=1-np.clip(np.linalg.norm(loc-O[ir],axis=1)/dist,0,1)**.6; acc+=q
    return 1-acc/n
# ------------------------------------------------ head
def sub(F,*Q): # smooth subdivision carrying any number of shape channels
    o=[]
    for q in Q: q=np.c_[q,np.zeros((len(q),3-q.shape[1]))] if q.shape[1]<3 else q; v,f=trimesh.remesh.subdivide_loop(q,F,1); o.append(v)
    return f,o
MORPH=dict(blink=dict(EYE_Close=1),narrow=dict(EYE_Angry=1),wide=dict(EYE_Surprised=1),happy=dict(EYE_Joy=1),frown=dict(BRW_Angry=1),worry=dict(BRW_Sorrow=1),lift=dict(BRW_Surprised=1),A=dict(MTH_A=1),I=dict(MTH_I=1),U=dict(MTH_U=1),E=dict(MTH_E=1),O=dict(MTH_O=1),smile=dict(MTH_Fun=1),grin=dict(MTH_Joy=1),sad=dict(MTH_Sorrow=1),grit=dict(MTH_Angry=1),smirk=dict(MTH_I=.5,MTH_Fun=.85))
def head():
    vroid.TAG=''; at_=R(0,1.511,.000); h=vroid.head(expr={}); vroid.textures=lambda *a,**k: None; base={p[0]:p for p in h.parts}; mo={}
    for k,e in MORPH.items(): mo[k]={p[0]:p[2] for p in vroid.head(expr=e,lop=.55 if k=='smirk' else 0.).parts}
    say('morphs'); names=list(MORPH); hw=lambda V: one(V,head=1.); TX={'white':(0,0,.25,.5),'iris':(.25,0,.5,.5) ,'mouthin':(.75,0,.25,.5),'lash':(0,.5,.5,.5),'brow':(.5,.5,.5,.5)}
    im=Image.new('RGBA',(2048,1024),(0,0,0,0))
    for n,f in(('white','v_white'),('iris','v_iris'),('mouthin','v_mouth'),('lash','v_lash'),('brow','v_brow')):
        x,y,w,hh=TX[n]; t=Image.open(OUT+f+'.png').convert('RGBA'); a=np.asarray(t).astype('f4'); A8=a[...,3]>10; from scipy.ndimage import distance_transform_edt; i=distance_transform_edt(~A8,return_indices=True)[1]; a[...,:3]=a[...,:3][tuple(i)]; t=Image.fromarray(a.astype('u1')).resize((int(w*2048)-8,int(hh*1024)-8),Image.LANCZOS); im.paste(t,(int(x*2048)+4,int(y*1024)+4))
    im.save(GAME+'eyes.png'); Image.open(OUT+'v_skin.png').convert('RGB').resize((1024,1024),Image.LANCZOS).save(GAME+'face.png')
    S,E=Bucket(),Bucket(); mS,mE=[[] for _ in names],[[] for _ in names]
    for n in('face','ears'):
        _,_,V,F,U,N=base[n]; f,o=sub(F,V,U,N,*[mo[k][n]-V for k in names]); u=o[1][:,:2]; nn=o[2]/np.linalg.norm(o[2],axis=1,keepdims=True); S.add(0,o[0]+at_,f,nn,u,u,hw(o[0])); [q.append(d) for q,d in zip(mS,o[3:])]
    skn=np.r_[base['face'][2],base['scalp'][2]]+at_
    for i,n in enumerate(('white','mouthin','iris','lash','brow')):
        _,_,V,F,U,N=base[n]; f,o=sub(F,V,U,*[mo[k][n]-V for k in names]); x,y,w,hh=TX[n]; u=o[1][:,:2]%1.0001; u=np.c_[x+4/2048+u[:,0]*(w-8/2048),y+4/1024+u[:,1]*(hh-8/1024)]; E.add(i,o[0]+at_,f,np.tile(R(0,0,-1.),(len(o[0]),1)),u,u,hw(o[0])); [q.append(d) for q,d in zip(mE,o[2:])]
    n=26; C=cat(np.array([R(0,1.418,.018),R(0,1.480,.028),R(0,1.535,.022),R(0,1.590,.024)]),n); ph=np.linspace(0,2*np.pi,48,endpoint=False); t=np.linspace(0,1,n); a=lerpk(t,[(0,.092),(.22,.063),(.45,.0555),(.7,.0525),(1,.054)]); d=lerpk(t,[(0,.076),(.25,.060),(1,.0575)]); P=C[:,None]+np.stack([a[:,None]*np.sin(ph),0*a[:,None]*ph,-d[:,None]*np.cos(ph)],-1); fr=np.exp(-((ph-np.pi)/.5)**2)*0+np.cos(ph).clip(0,1)[None]**10; P[...,2]-=fr*.0045*np.exp(-((t-.52)/.10)**2)[:,None]
    V,T=grid(P,True); b=ss(.05,.40,np.repeat(t,48)); c=ss(.55,.95,np.repeat(t,48)); w=W0(len(V)); w[:,IX['chest']]=1-b; w[:,IX['neck']]=b*(1-c); w[:,IX['head']]=b*c; S.add(1,V,T,w=w,cen=np.repeat(C,1,0)[np.clip(T[:,0]//48,0,n-1)]); [q.append(0*V) for q in mS]
    for s in 'rl': V,T,N,uv,w=hand(s); S.add(2,V,T,N=N,uv=uv,w=w,limb=1. if s=='r' else 2.); [q.append(0*V) for q in mS]
    hairdo.SEG=.62; V,N,U,C,T=vhair.build(h); V=V+at_; hs=Bucket(); w=one(V,head=1.); y=V[:,1]; x=V[:,0]; z=V[:,2]; t=C[:,2]*ss(1.70,1.60,y); fr=ss(-.040,-.075,z)*ss(.085,.055,np.abs(x)); bk=ss(.03,.07,z); sd=(1-fr)*(1-bk); q=ss(.35,1.,C[:,2])*ss(1.72,1.62,y)
    for f_,b1,b2 in((fr,'hf1','hf2'),(bk,'hb1','hb2'),(sd*(x>0),'hs1_r','hs2_r'),(sd*(x<=0),'hs1_l','hs2_l')): g_=q*f_; e=ss(.5,1,q); w[:,IX[b1]]+=g_*(1-e); w[:,IX[b2]]+=g_*e; w[:,IX['head']]-=g_
    tf=ss(1.785,1.800,y)*ss(.05,.03,np.hypot(x,z-.02)); w*=(1-tf)[:,None]; w[:,IX['ht1']]+=tf; hs.add(0,V,T,N,U,U,w); hs.r[-1]=hs.r[-1][:4]+(C,)+hs.r[-1][5:]
    _,_,V,F,U2,N=base['scalp']; f,o=sub(F,V,N); hs.add(0,o[0]+at_,f,o[1]/np.linalg.norm(o[1],axis=1,keepdims=True),np.zeros((len(o[0]),2)),None,hw(o[0])); hs.r[-1]=hs.r[-1][:4]+(np.tile([.62,.5,.5,0.],(len(o[0]),1)),)+hs.r[-1][5:]; say('hair'); return S,E,hs,mS,mE,names
def pack(name,b,mo=None):
    V,N,U,M,C,W,T=b.done(); i=np.argsort(-W,1)[:,:4]; w=np.take_along_axis(W,i,1); w/=np.maximum(w.sum(1,keepdims=True),1e-6); return dict(name=name,V=V,N=N,UV=U,UV2=M,C=C,B=i,W=w,T=T,mo=[np.concatenate(q) for q in mo] if mo else [])
if __name__=='__main__':
    at,cl=outfit(); S,E,Hs,mS,mE,names=head(); parts=[pack('cloth',cl),pack('hair',Hs),pack('skin',S,mS),pack('eyes',E,mE)]
    sc=[p for p in parts if p['name']!='eyes']; o=np.cumsum([0]+[len(p['V']) for p in sc]); scene=(np.concatenate([p['V'] for p in sc]),np.concatenate([p['T']+k for p,k in zip(sc,o)]))
    for p in parts[:1]+parts[2:3]: a=bake(p['V'],p['N'],scene); p['C'][:,1]=np.clip(p['C'][:,1]*(.10+.90*a**1.15),0,1)
    say('shaded'); used=at.y+at.row+4; hh=2048 if used<=2048 else 4096; at.im.crop((0,0,at.W,hh)).save(GAME+'atlas.png'); parts[0]['UV'][:,1]*=np.where(parts[0]['UV'][:,0]>=0,at.H/hh,1)
    b=b''; H=dict(bones=BN,par=PAR,rest=[list(map(float,REST[n])) for n in BN],bind=[[*map(float,g_.T.ravel()),*map(float,t)] for g_,t in zip(Gb,Tb)],morphs=names,parts=[])
    for p in parts:
        e=dict(name=p['name'],nv=len(p['V']),ni=p['T'].size,nm=len(p['mo'])); print(p['name'],len(p['V']),'verts',len(p['T']),'tris')
        for k,f in(('V','<f4'),('N','<f4'),('UV','<f4'),('UV2','<f4'),('C','<f4'),('B','<i4'),('W','<f4')): b+=np.asarray(p[k]).astype(f).tobytes()
        b+=p['T'][:,::-1].astype('<i4').tobytes()+b''.join(m.astype('<f4').tobytes() for m in p['mo']); H['parts'].append(e)
    import zlib; z=zlib.compress(b,9); H['raw']=len(b); j=json.dumps(H).encode(); open(GAME+'hero.bin','wb').write(len(j).to_bytes(4,'little')+j+z); say('written %.1f MB'%(len(z)/1e6))
