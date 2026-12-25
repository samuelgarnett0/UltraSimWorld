"""Aethel's head: CC0 VRoid Project head and hair, reshaped and redrawn to the design sheet."""
from geo import *; from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import gaussian_filter
R=lambda *v: np.array(v,float); TAG=''
from paths import OUT, HERE
O_=HERE+'src/'
hx=lambda s: np.array([int(s[i:i+2],16) for i in(1,3,5)])/255
SKIN,NAVY='#f3d3b3','#232a42'
def canvas(w,h,bg=(0,0,0,0)): return Image.new('RGBA',(w,h),bg)
def stroke(d,pts,ws,col): # tapered pen line
    p=cat([(*q,0) for q in pts],60)[:,:2]; w=np.interp(np.linspace(0,1,60),np.linspace(0,1,len(ws)),ws)
    for (x,y),r in zip(p,w): d.ellipse([x-r,y-r,x+r,y+r],fill=col)
def textures(iris='#1fd6cf',open_=False):
    S=2 # drawn at twice size, kept at 2048
    # --- skin: flat colour, only the lines the sheet draws
    im=canvas(2048*S,2048*S,tuple((hx(SKIN)*255).astype(int))+(255,)); d=ImageDraw.Draw(im); K=2*S; ln=(92,48,42,255); sh=(201,146,112,255)
    P=lambda *q: [(x*K,y*K) for x,y in q]
    d.polygon(P((512,612),(519,650),(531,686),(516,694),(509,680)),fill=sh)                     # shadow down the side of the nose
    stroke(d,P((508,676),(511,688),(519,690)),[1.0*K,2.0*K,.8*K],ln); stroke(d,P((527,684),(530,688)),[1.0*K,.8*K],ln); stroke(d,P((513,628),(514,652)),[.3*K,.9*K,.4*K],(150,92,74,255))
    stroke(d,P((450,777),(476,773),(512,776),(548,772),(576,774)),[(1.8 if open_ else 1)*K*q_ for q_ in(.6,1.7,2.1,1.6,.6)],ln); stroke(d,P((490,803),(512,808),(534,803)),[.4*K,1.8*K,.4*K],(168,104,84,255))
    for m in(0,1): # fold above the eye and soft shade under the brow
        X=lambda x: (1023-x if m else x)
        stroke(d,P((X(286),553),(X(300),582),(X(326),600)),[2.4*K,1.7*K,.5*K],(30,18,26,255)) # lower lid
        stroke(d,P((X(300),482),(X(345),466),(X(398),478),(X(428),500)),[.4*K,1.6*K,1.4*K,.3*K],(140,84,70,255))
    sk=np.asarray(im).copy(); t8=Image.open(O_+'t8.png').convert('RGB').resize((2048*S,2048*S),Image.LANCZOS); L=np.asarray(t8.convert('L')).astype(float); 
    ear=np.zeros((1024,1024),bool); ear[:165,:235]=ear[:165,-235:]=True; ear[855:,:215]=ear[855:,-215:]=True; ear=np.kron(ear,np.ones((K,K),bool)); a=np.asarray(t8).astype(float)/255; lum=(a@R(.3,.55,.15)); m=np.clip((.80-lum)/.10,0,1)*ear; c=hx(SKIN)*(1-m[...,None])+np.array(sh[:3])/255*m[...,None]; sk[ear]=np.dstack([c*255,np.full(m.shape,255)])[ear]
    Image.fromarray(sk).resize((2048,2048),Image.LANCZOS).save(OUT+TAG+'v_skin.png')
    a=np.zeros((1024,1024,4)); a[...,3]=1; a[...,:3]=hx('#4b1a22'); a[:512,:512,:3]=hx('#f4f3f2'); q=np.asarray(Image.open(O_+'t4.png').convert('RGB').resize((1024,1024))).astype(float)/255; tg=(q[:512,512:,0]>.60); a[:512,512:,:3]=np.where(tg[...,None],hx('#c8606a'),hx('#4b1a22')); Image.fromarray((a*255).astype('u1')).save(OUT+'v_mouth.png')
    # --- eyes
    n=2048; im=np.zeros((n//2,n,4)); y,x=np.mgrid[0:n//2,0:n]; c=hx(iris)
    for cx_,s in((502,1),(1546,-1)):
        X,Y=(x-cx_)/236*s,(y-512)/268; r=np.hypot(X,Y); m=r<1.0; v=ss(-.75,.75,Y); col=c[None,None]*(.30+.85*v)[...,None]
        col=col+(np.array([.65,1,.97])-col)*(ss(.25,.75,Y)*ss(.95,.35,np.hypot(X/1.1,(Y-.55)/.55))*.75)[...,None]           # glow at the bottom
        ring=g(r,.60,.035)+.0; col*=1-.35*ring[...,None]; seg=(np.abs(np.sin(np.arctan2(Y,X)*9))**14)*ss(.62,.66,r)*ss(.88,.84,r); col*=1-.22*seg[...,None]   # segmented ring from the cut-in
        col*=1-(.80*ss(.86,.97,r))[...,None]; pu=1-ss(.90,1.08,np.hypot(X/.27,(Y+.04)/.36)); col*=(1-.93*pu)[...,None]; col*=1-(.55*ss(-.35,-.80,Y))[...,None]
        h=1-ss(.85,1.1,np.hypot((X+.40)/.17,(Y+.42)/.17)); h2=1-ss(.85,1.1,np.hypot((X-.62)/.26,(Y-.30)/.055)); h3=1-ss(.85,1.1,np.hypot((X+.66)/.22,(Y-.34)/.055)); H=np.clip(h+h2*.95+h3*.9,0,1)[...,None]; col=col*(1-H)+H; im[...,:3][m]=col[m]; im[...,3]=np.maximum(im[...,3],1-ss(.985,1.015,r)); im[...,:3][~m&(np.abs(X)<1.4)]=im[...,:3][~m&(np.abs(X)<1.4)]*0+c*.06
    Image.fromarray((np.clip(im,0,1)*255).astype('u1')).save(OUT+'v_iris.png')
    w=np.ones((512,1024,3))*hx('#f3f4f7'); yy=np.mgrid[0:512,0:1024][0]; k=ss(265,215,yy)[...,None]; w=w*(1-k)+hx('#a9b2c8')*k; Image.fromarray((np.dstack([w,np.ones((512,1024))])*255).astype('u1')).save(OUT+'v_white.png')
    # --- lashes: solid ink
    t=Image.open(O_+'t13.png').convert('RGBA').resize((4096,1024),Image.LANCZOS); a=np.asarray(t).astype(float)/255; al=a[...,3]; yy=np.mgrid[0:1024,0:4096][0]; al=np.where(yy>468,al*(yy<500),np.clip(al*1.5,0,1)); al=np.maximum(al,gaussian_filter(al,3)>.35); o=np.zeros(a.shape); o[...,:3]=hx('#0d0c16'); o[...,3]=al; Image.fromarray((o*255).astype('u1')).save(OUT+'v_lash.png')
    # --- brows: thick at the nose, sharp at the tail
    im=canvas(4096,1024); d=ImageDraw.Draw(im); q=4096/490/1.0; Bq=lambda *p: [(a_*q,b_*q) for a_,b_ in p]
    for m in(0,1): X=lambda x: (490-x if m else x); stroke(d,Bq((X(34),78),(X(80),66),(X(140),62),(X(200),68),(X(217),72)),[.8*q,5.0*q,8.6*q,10.5*q,7.0*q],(20,20,32,255))
    im.save(OUT+'v_brow.png')
    # --- hair: navy, inked strands, broken light streaks
    W,H=1024,2048; rg=np.random.default_rng(7); im=canvas(W*2,H*2,tuple((hx(NAVY)*255).astype(int))+(255,)); d=ImageDraw.Draw(im)
    for i in range(70): x0=rg.uniform(0,W*2); L_=rg.uniform(.25,.7); y0=rg.uniform(-.1,.7); dx=rg.uniform(-20,20); stroke(d,[(x0,y0*H*2),(x0+dx,(y0+L_/2)*H*2),(x0+dx*.4,(y0+L_)*H*2)],[.5,rg.uniform(2.5,7),.5],tuple((hx('#141828')*255).astype(int))+(255,))
    for i in range(30): x0=rg.uniform(0,W*2); y0=rg.uniform(.0,.8); L_=rg.uniform(.15,.4); stroke(d,[(x0,y0*H*2),(x0+rg.uniform(-14,14),(y0+L_/2)*H*2),(x0,(y0+L_)*H*2)],[.5,rg.uniform(6,16),.5],tuple((hx('#2b3452')*255).astype(int))+(255,))
    x=0
    while x<W*1.12: # the sheet's lightning-shaped shine
        w=rg.uniform(26,60); c0=.40+rg.uniform(-.035,.035); up,dn=rg.uniform(.05,.12),rg.uniform(.04,.11); col=tuple((hx(rg.choice(['#5f7cad','#6f8dbd','#4b6494']))*255).astype(int))+(255,); X0=x
        d.polygon([(X0+w*.15,(c0-.01)*H*2),(X0+w*.42,(c0-up)*H*2),(X0+w*.55,(c0-up*.25)*H*2),(X0+w*.86,(c0-up*.7)*H*2),(X0+w*.98,(c0+.015)*H*2),(X0+w*.70,(c0+dn)*H*2),(X0+w*.56,(c0+dn*.30)*H*2),(X0+w*.30,(c0+dn*.75)*H*2)],fill=col); x+=w+rg.uniform(4,60)
    im.resize((W,H),Image.LANCZOS).save(OUT+'v_hair.png')
class Head: pass
def unpack(z): # face parts share one set of points, hair locks another
    d={'morph':z['morph'],'mn':z['mn']}
    for g_,r in(('face',range(0,10)),('hair',range(17,131))):
        for k in 'VNU': a=z[g_+k]; d.update({f'{i}_{k}':a for i in r})
        d.update({f'{i}_T':z[f'{i}_T'].astype(int) for i in r})
    return d
def shape(V): # longer, firmer jaw: a grown man's face
    V=V.copy(); e=np.exp(-((np.abs(V[:,0])-.031)/.034)**6-((V[:,1]-1.602)/.020)**4)*ss(-.04,-.06,V[:,2]); V[:,1]+=e*(V[:,1]-1.600)*.12; V[:,0]+=np.sign(V[:,0])*e*(np.abs(V[:,0])-.031)*.05; y=V[:,1]; f=ss(.03,-.06,V[:,2]); b=1.575; V[:,1]=np.where(y<b,b-(b-y)*1.0,y); V[:,0]*=1+.055*g(y,1.538,.016)*ss(.01,.045,np.abs(V[:,0]))-.02*g(y,1.59,.03); V[:,0]*=.985; return V
def head(expr={},lop=0.,size=.248,iris='#1fd6cf'):
    op_=any(k_.startswith('MTH') for k_ in expr); textures(iris,op_); d=unpack(np.load(O_+'head.npz')); c=np.load(O_+'cap.npz'); h=Head(); V=d['0_V'].astype(float); mn=[str(x).split('Fcl_')[1] for x in d['mn']]
    for k,w in expr.items(): V=V+d['morph'][mn.index(k)]*(w*(1+(lop*np.clip(d['0_V'][:,:1]/.022,-1,1) if k.startswith('MTH') else 0)))
    allV=V; V0=V; V=shape(V); f=d['5_T']; lo=V[np.unique(f)][:,1].min(); hi=c['13_V'][np.unique(c['13_T'])][:,1].max(); k=size/(hi-lo); o=R(0,lo,.013); tr=lambda X: (X-o)*k
    h.parts=[]; Nn=d['0_N'].astype(float); cen=R(0,.140,.0)
    def part(i,n,mat,flat=False,src=None):
        s=src if src is not None else d; T=s[f'{i}_T']; u,inv=np.unique(T,return_inverse=True); W=tr(V[u] if src is None else shape(s[f'{i}_V'].astype(float))[u]); F=inv.reshape(-1,3); N=normals(W,F)
        if flat: N=np.tile(R(0,0,-1.),(len(W),1))
        h.parts.append((n,mat,W,F,s[f'{i}_U'][u].astype(float),N)); return W
    from heads import smooth_face
    W=part(5,'face','face'); n_,m_,W,F,U,N=h.parts[-1]; h.parts[-1]=(n_,m_,W,F,U,smooth_face(W,N,cen,R(.080,.125,.094),.80)); h.skin=np.r_[W,tr(c['13_V'][np.unique(c['13_T'])])]; part(8,'ears','face'); q=h.parts[-1][2]; [q.__setitem__(m_,(q[m_]-c_)*[.62,.80,.88]+c_) for m_,c_ in((q[:,0]>0,q[q[:,0]>0].mean(0)*[.82,1.03,1]),(q[:,0]<0,q[q[:,0]<0].mean(0)*[.82,1.03,1]))]
    part(13,'scalp','scalp',src=c); m1=d['1_T']; uv=d['1_U'][m1].mean(1); teeth=(uv[:,0]<.5)&(uv[:,1]<.5); ty=d['0_V'][m1][:,:,1].mean(1); mid=ty[teeth].mean(); d=dict(d); up=np.unique(m1[teeth&(ty>=mid)]); q=np.abs(V[up,0]); yb=V[up][q<.007][:,1].min(); V[up,1]=np.maximum(V[up,1],yb+.10*np.maximum(q-.007,0)); V[up,1]-=(.0034 if op_ else 0); d['1_T']=m1[~(teeth&(ty<mid))]; part(1,'mouthin','mouth' if any(k_.startswith(('MTH','ALL')) for k_ in expr) else 'shut',True); part(4,'white','white',True); part(2,'iris','iris',True); part(7,'lash','lash',True); part(0,'brow','brow',True)
    T=np.concatenate([d[f'{i}_T'] for i in range(17,131)]); u,inv=np.unique(T,return_inverse=True); HV=d['17_V'].astype(float)[u]; h.hair=(tr(HV*R(.985,1,1)),inv.reshape(-1,3),d['17_U'][u].astype(float),d['17_N'].astype(float)[u]); ix=np.concatenate([np.full(d[f'{i}_T'].size,i) for i in range(17,131)]); lock=np.zeros(len(u),int); lock[inv.ravel()]=ix; h.lock=lock
    F=dict(shader='face',noshadow=True,kind=3.,line=0.); h.eye=R(.031,(1.604-lo)*k,0)
    h.mats=dict(face=dict(shader='face',tex=OUT+TAG+'v_skin.png',base='#ffffff',shade='#d8b9b4',kind=1.,line=.9,ink='#1a0f14',soft=.02,edge=.02),scalp=dict(base='#1a2034',shade='#808098',line=0.),shut=dict(F,base='#5c302a'),mouth=dict(F,tex=OUT+'v_mouth.png'),white=dict(F,tex=OUT+'v_white.png'),iris=dict(F,tex=OUT+'v_iris.png',pull=.0006),lash=dict(F,tex=OUT+'v_lash.png',pull=.0012,cut=.4),brow=dict(F,tex=OUT+'v_brow.png',pull=.0016,cut=.4)); return h
