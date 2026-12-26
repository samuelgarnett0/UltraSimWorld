"""Draws the folds on Aethel's clothes: tapered shapes with one crisp edge, where cloth really pulls (armpit, elbow, waist, crotch, knee, ankle).
folds.png shares the atlas layout. R shade, G pen line, B light catching a ridge. Also smooths the cloth's normals so the big forms read cleanly."""
import numpy as np, json, zlib, os; from PIL import Image, ImageDraw; from scipy.spatial import cKDTree; from scipy.ndimage import gaussian_filter, map_coordinates, distance_transform_edt
import hairpatch as H; from geo import *; from kit import *; from faceshade import raster; un=lambda q: q/np.maximum(np.linalg.norm(q,axis=-1,keepdims=True),1e-9); R=lambda *v: np.array(v,float); Q='/home/user/art/cache/cloth0.npy'; PX=2600
class Art: # a sheet of paper in metres
    def __init__(s,x0,x1,y0,y1): s.b=(x0,x1,y0,y1); s.w,s.h=int((x1-x0)*PX),int((y1-y0)*PX); s.im=[Image.new('L',(s.w,s.h),0) for _ in range(3)]; s.d=[ImageDraw.Draw(i) for i in s.im]
    def q(s,P): P=np.asarray(P,float); return np.c_[(P[:,0]-s.b[0])*PX,(s.b[3]-P[:,1])*PX]
    def dart(s,pts,w,flip=1,line=.0011,light=.0,blunt=.0,belly=.30,shade=1.): # starts wide (or from nothing, with a belly), ends in a point; the crisp edge carries the pen line
        P=cat(np.c_[np.asarray(pts,float),np.zeros(len(pts))],60)[:,:2]; t=np.linspace(0,1,60); D=un(np.gradient(P,axis=0)); n=np.c_[-D[:,1],D[:,0]]*flip; W=w*np.where(t<belly,blunt+(1-blunt)*np.sin(t/belly*np.pi/2),np.clip((1-(t-belly)/(1-belly)),0,1)**.9)
        if shade: s.d[0].polygon([tuple(v) for v in np.r_[s.q(P),s.q(P+n*W[:,None])[::-1]]],fill=int(255*shade))
        if line: lw=line*np.sin(np.clip(t*1.15+.02,0,1)*np.pi)**.6*.5; s.d[1].polygon([tuple(v) for v in np.r_[s.q(P-n*lw[:,None]),s.q(P+n*lw[:,None])[::-1]]],fill=255)
        if light: o=P-n*.0022; s.d[2].polygon([tuple(v) for v in np.r_[s.q(o),s.q(o-n*(W*light)[:,None])[::-1]]],fill=255)
    def poly(s,P,c=0,v=255): s.d[c].polygon([tuple(q) for q in s.q(P)],fill=v)
    def get(s,X,Y): c=[((s.b[3]-Y)*PX),((X-s.b[0])*PX)]; return np.stack([map_coordinates(np.asarray(i,'f4')/255,c,order=1,mode='constant') for i in s.im],-1)
    def turn(s,seed,n,box,w,ang,ln=(.05,.11)): # a few loose folds scattered in a box, all roughly one way
        r=np.random.default_rng(seed)
        for i in range(n): x=r.uniform(box[0],box[1]); y=r.uniform(box[2],box[3]); a=np.radians(ang+r.uniform(-14,14)); L=r.uniform(*ln); d=R(np.cos(a),np.sin(a)); c=R(-d[1],d[0])*r.uniform(-.012,.012); s.dart([(x,y),R(x,y)+d*L*.5+c,R(x,y)+d*L],w*r.uniform(.7,1.2),1 if r.uniform()<.5 else -1)
# ---- pictures: u to the right of the picture when you face that side of him
def tee():
    a=Art(-.22,.22,.86,1.52)
    for P,w,f in (([(-.115,1.385),(-.075,1.300),(-.050,1.190)],.017,1),([(.120,1.375),(.085,1.290),(.062,1.205)],.015,-1),([(-.135,1.255),(-.060,1.205),(.022,1.180)],.013,-1),([(.140,1.225),(.065,1.150),(-.020,1.120)],.017,1),([(-.140,1.150),(-.070,1.110),(.012,1.098)],.012,-1),([(.140,1.120),(.070,1.075),(-.045,1.052)],.018,1),([(-.140,1.075),(-.075,1.040),(-.010,1.032)],.014,-1),([(.140,1.040),(.085,1.010),(.010,1.000)],.013,1),
        ([(-.105,.905),(-.082,.965),(-.070,1.030)],.013,-1),([(-.030,.905),(-.022,.950),(-.028,1.005)],.010,1),([(.045,.905),(.050,.955),(.040,.995)],.011,-1),([(.100,.905),(.092,.970),(.074,1.020)],.012,1)): a.dart(P,w,f,line=.0010)
    a.poly([(-.020,1.052),(.004,1.036),(.034,1.060),(.012,1.046)]); a.poly([(-.052,1.105),(-.030,1.086),(-.002,1.100),(-.028,1.094)]); return a
def coatf():
    a=Art(-.26,.26,.78,1.52)
    for s in(1,-1):
        for P,w,f in (([(.165,1.400),(.128,1.352),(.108,1.270)],.013,1),([(.172,1.372),(.150,1.322),(.140,1.250)],.011,1),([(.185,1.190),(.140,1.150),(.088,1.140)],.012,1),([(.185,1.130),(.135,1.095),(.090,1.092)],.014,1),([(.185,1.075),(.140,1.050),(.098,1.052)],.010,1),([(.110,1.190),(.128,1.140),(.120,1.090)],.008,-1),([(.150,.800),(.142,.900),(.128,1.010)],.013,-1),([(.105,.800),(.108,.880),(.100,.960)],.010,1),([(.185,.810),(.176,.910),(.160,1.000)],.011,1)): a.dart([(x*s,y) for x,y in P],w,f*s,light=.55)
    return a
def coatb():
    a=Art(-.26,.26,.78,1.52)
    for s in(1,-1):
        for P,w,f in (([(.165,1.385),(.120,1.330),(.060,1.312)],.013,1),([(.172,1.345),(.130,1.285),(.082,1.262)],.012,1),([(.185,1.180),(.120,1.142),(.040,1.140)],.013,1),([(.185,1.120),(.110,1.092),(.020,1.098)],.015,1),([(.180,1.060),(.115,1.045),(.055,1.055)],.011,1),([(.135,.800),(.128,.900),(.105,1.010)],.014,-1),([(.070,.800),(.074,.890),(.062,.985)],.011,1),([(.172,.810),(.165,.900),(.150,.990)],.011,1)): a.dart([(x*s,y+(.012 if s>0 else 0)),] if 0 else [(x*s,y+(.010 if s>0 else 0)) for x,y in P],w,f*s,light=.5)
    return a
def tube(kind,seed): # round a limb: u = angle * mean radius, 0 at the front, + towards the outside; v = along it, 0 at the top
    r=np.random.default_rng(seed); a=Art(-.24,.24,-.02,1.0); J=lambda k: r.uniform(-k,k)
    D=lambda P,w,f=1,**k: a.dart([(u+J(.005),v+J(.004)) for u,v in P],w*r.uniform(.88,1.12),f,**{**dict(light=.5),**k})
    if kind=='arm': # shoulder at 0, elbow about .27, wrist about .52. inside of the elbow is at the front
        for P,w,f in (([(-.12,.050),(-.06,.085),(.01,.098)],.011,1),([(.13,.040),(.07,.090),(.02,.150)],.012,-1),([(-.13,.125),(-.07,.150),(-.01,.190)],.011,1),([(.12,.150),(.06,.185),(.00,.205)],.010,-1),
            ([(-.085,.215),(-.03,.240),(.030,.236)],.012,1),([(.085,.225),(.030,.252),(-.030,.256)],.013,-1),([(-.090,.262),(-.03,.274),(.040,.268)],.014,1),([(.090,.288),(.030,.290),(-.036,.282)],.013,-1),([(-.085,.315),(-.03,.304),(.026,.300)],.010,-1),([(.150,.262),(.128,.285),(.100,.292)],.009,1),([(-.150,.262),(-.128,.285),(-.100,.292)],.009,-1),
            ([(-.10,.345),(-.05,.375),(.00,.380)],.010,1),([(.11,.370),(.05,.405),(-.01,.418)],.011,-1),([(-.11,.415),(-.05,.440),(.03,.446)],.012,1),([(.11,.440),(.05,.462),(-.02,.468)],.012,-1),([(-.12,.470),(-.06,.482),(.02,.484)],.010,1)): D([(u,v) for u,v in P],w,f)
    else: # hip at 0, knee about .44, ankle about .84. the back of the knee is behind, at +-.17
        for P,w,f in (([(-.115,.055),(-.060,.080),(.010,.078)],.013,1),([(-.120,.085),(-.060,.120),(.020,.128)],.014,1),([(-.115,.125),(-.070,.170),(-.020,.205)],.012,1),([(.120,.060),(.080,.130),(.060,.220)],.012,-1),([(-.05,.210),(-.030,.290),(-.036,.360)],.010,1),([(.060,.240),(.050,.320),(.058,.390)],.010,-1),([(.17,.180),(.150,.250),(.140,.320)],.013,1),
            ([(-.130,.395),(-.070,.412),(-.010,.404)],.012,1),([(.130,.402),(.070,.420),(.016,.414)],.012,-1),([(-.125,.448),(-.075,.458),(-.026,.452)],.011,-1),([(.125,.455),(.075,.468),(.030,.462)],.011,1),([(-.110,.490),(-.050,.500),(.010,.520)],.012,1),([(.110,.500),(.060,.530),(.020,.570)],.010,-1),([(.20,.420),(.160,.436),(.120,.430)],.014,1),([(-.20,.420),(-.160,.436),(-.120,.430)],.014,-1),([(.20,.462),(.160,.470),(.125,.462)],.012,1),([(-.20,.462),(-.160,.470),(-.125,.462)],.012,-1),
            ([(-.020,.560),(-.026,.640),(-.018,.700)],.009,1),([(.085,.600),(.075,.670),(.060,.730)],.010,-1),([(-.110,.690),(-.050,.722),(.010,.728)],.012,1),([(.110,.730),(.050,.752),(-.012,.756)],.012,-1),([(-.110,.768),(-.050,.784),(.025,.786)],.013,1),([(.110,.796),(.050,.808),(-.020,.810)],.012,-1),([(-.110,.822),(-.05,.830),(.030,.832)],.010,1)): D([(u,v) for u,v in P],w,f)
    return a
def main():
    J,raw=H.read(); p=0
    for e in J['parts']:
        if e['name']=='cloth': ce=e; c0=p
        p+=H.size(e)
    nv,ni=ce['nv'],ce['ni']; b=raw[c0:c0+H.size(ce)]
    if not J.get('folds'): np.save(Q,np.frombuffer(b,'u1')); Image.open(H.GAME+'atlas.png').save('/home/user/art/cache/atlas0.png'); J['folds']=1
    b=np.load(Q).tobytes(); N0=np.frombuffer(b[nv*12:nv*24],'<f4').reshape(-1,3).astype(float); V=np.frombuffer(b[:nv*12],'<f4').reshape(-1,3).astype(float); U=np.frombuffer(b[nv*24:nv*32],'<f4').reshape(-1,2).astype(float); C=np.frombuffer(b[nv*40:nv*56],'<f4').reshape(-1,4); T=np.frombuffer(b[nv*88:nv*88+ni*4],'<i4').reshape(-1,3); m=C[:,0].round().astype(int); limb=C[:,3].round().astype(int); assert len(N0)==nv
    at=Image.open('/home/user/art/cache/atlas0.png').convert('RGBA'); te=(m==3)&(U[:,0]>=0); a0=U[te].min(0); a1=U[te].max(0); r0=R(.640,.490); r1=R(.990,.985); o0=(a0*at.size).round().astype(int); o1=(a1*at.size).round().astype(int); n0=(r0*at.size).round().astype(int); n1=(r1*at.size).round().astype(int); at.paste(at.crop((*o0,*o1)).resize(tuple(n1-n0),Image.LANCZOS),tuple(n0)); at.save(H.GAME+'atlas.png'); U[te]=r0+(U[te]-a0)/(a1-a0)*(r1-r0) # room for the shirt's folds
    N=N0.copy() # big calm forms
    for mt,rad,mix in((0,.045,.72),(3,.060,.92),(4,.045,.78)):
        for l in np.unique(limb[m==mt]):
            i=np.where((m==mt)&(limb==l)&(U[:,0]>=0))[0]
            if not len(i): continue
            k=cKDTree(V[i]); nb=k.query_ball_point(V[i],rad); S=np.array([(N0[i[q]]*np.clip(N0[i[q]]@N0[i[j]],0,1)[:,None]).sum(0) for j,q in enumerate(nb)]); N[i]=un(N0[i]*(1-mix)+un(S)*mix)
    A=Image.open(H.GAME+'atlas.png').size; W,Ht=A[0]//2,A[1]//2; out=np.zeros((Ht,W,3)); cov=np.zeros((Ht,W),bool); print('atlas',A,'verts',nv)
    tw=lambda U_: U_
    def lay(sel,fn): # sel: triangles
        t=T[sel]; 
        if not len(t): return
        X,k=rast2(U,t,np.c_[V,N0],W,Ht); X,k=X,k; i=np.where(k&~cov); col=fn(X[i][:,:3],un(X[i][:,3:6])); out[i]=col; cov[i]=True
    mt=m[T[:,0]]; lt=limb[T[:,0]]; has=(U[T][:,:,0]>=0).all(1); fT,fF,fB=tee(),coatf(),coatb()
    lay(has&(mt==3),lambda P,n: fT.get(-P[:,0]*np.where(n[:,2]<0,1,-1),P[:,1]))
    lay(has&(mt==0)&(lt==0),lambda P,n: np.where((P[:,2]<.012)[:,None],fF.get(-P[:,0],P[:,1]),fB.get(P[:,0],P[:,1]))*ss(1.47,1.44,P[:,1])[:,None])
    def limbs(P,s,arm,art):
        k=1 if s=='r' else -1; j=[A_('ua_'+s),A_('fa_'+s),A_('ha_'+s)] if arm else [A_('th_'+s),A_('sh_'+s),A_('ft_'+s)]; a,b_,c=j; d1,d2=b_-a,c-b_; l1,l2=np.linalg.norm(d1),np.linalg.norm(d2); u1=(P-a)@d1/l1; u2=(P-b_)@d2/l2; lo=u1>l1; v=np.where(lo,l1+np.maximum(u2,0),u1); ax=np.where(lo[:,None],b_+d2/l2*u2[:,None],a+d1/l1*u1[:,None]); q=P-ax; ph=np.arctan2(q[:,0]*k,-q[:,2]); r_=.052 if arm else .068; return art.get(ph*r_*(1 if True else k),v*(.52/(l1+l2) if arm else .84/(l1+l2)))
    A_=lambda n: R(*REST[n])
    for s,l in(('r',1),('l',2)): art=tube('arm',11+l); lay(has&(mt==0)&(lt==l),lambda P,n,s=s,art=art: limbs(P,s,True,art))
    for s,l in(('r',3),('l',4)): art=tube('leg',20+l); lay(has&(mt==4)&(lt==l),lambda P,n,s=s,art=art: limbs(P,s,False,art))
    idx=distance_transform_edt(~cov,return_indices=True)[1]; out=out[tuple(idx)]; far=distance_transform_edt(~cov)>12; out[far]=0; out=np.stack([gaussian_filter(out[...,i],.55) for i in range(3)],-1); Image.fromarray((np.clip(out,0,1)*255).astype('u1')).save(H.GAME+'folds.png')
    raw=raw[:c0]+b[:nv*12]+N.astype('<f4').tobytes()+U.astype('<f4').tobytes()+b[nv*32:]+raw[c0+len(b):]; H.write(J,raw); print('folds',out.shape,cov.mean().round(3)); x=[np.asarray(a.im[0].resize((a.w//4,a.h//4))) for a in(fT,fF,fB,tube('arm',12),tube('leg',23))]; h=max(q.shape[0] for q in x); Image.fromarray(np.concatenate([np.pad(q,((0,h-q.shape[0]),(0,8)),constant_values=128) for q in x],1)).save('/home/user/art/out/folds_art.png')
def rast2(U,T,A,W,Ht): # raster() for an oblong sheet
    out=np.zeros((Ht,W,A.shape[1])); m=np.zeros((Ht,W),bool); PU=U*R(W,Ht)-.5
    for t in T:
        p=PU[t]; lo=np.maximum(np.floor(p.min(0)).astype(int),0); hi=np.minimum(np.ceil(p.max(0)).astype(int),[W-1,Ht-1]); d=(p[1,1]-p[2,1])*(p[0,0]-p[2,0])+(p[2,0]-p[1,0])*(p[0,1]-p[2,1])
        if abs(d)<1e-9 or (hi<lo).any(): continue
        x,y=np.meshgrid(np.arange(lo[0],hi[0]+1),np.arange(lo[1],hi[1]+1)); a=((p[1,1]-p[2,1])*(x-p[2,0])+(p[2,0]-p[1,0])*(y-p[2,1]))/d; b=((p[2,1]-p[0,1])*(x-p[2,0])+(p[0,0]-p[2,0])*(y-p[2,1]))/d; c=1-a-b; k=(a>-.03)&(b>-.03)&(c>-.03)
        if k.any(): out[y[k],x[k]]=a[k][:,None]*A[t[0]]+b[k][:,None]*A[t[1]]+c[k][:,None]*A[t[2]]; m[y[k],x[k]]=True
    return out,m
if __name__=='__main__': main()
