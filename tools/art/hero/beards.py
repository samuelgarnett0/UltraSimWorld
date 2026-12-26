"""Aethel's facial hair: the townsfolk's beards (../whisker.py) moved onto his own face, and a drawing of stubble for the skin.
-> assets/hero/beard.bin (2 goatee, 3 full beard, 4 moustache) and assets/hero/stubble.png (R how thick it grows there, G the drawn hairs)"""
import numpy as np, json, zlib; from PIL import Image; from scipy.ndimage import gaussian_filter, distance_transform_edt, map_coordinates
from mathutils import Vector; from mathutils.bvhtree import BVHTree
import faceshade as FS, hairpatch as H; from geo import *
OUT_='/home/user/art/out/'; K_=1.1526; E1=np.array([0,1.668,0]); E2=np.array([0,.1055,0]); un=FS.un
YM=((-.1125,-.1185),(-.0810,-.0930),(-.0690,-.0800),(-.0585,-.0690),(-.0190,-.0230),(.0060,.0060)) # heights on a townsman's face, and the same places on his, from the eyes, in their size
half=lambda a,q: (np.round(np.asarray(a,float)*q)/q).astype('<f2')
def beards(V,T):
    his=BVHTree.FromPolygons([Vector(v) for v in V],[tuple(int(i) for i in t) for t in T if V[t].mean(0)[1]>-.03]); O=np.array([0,.046,-.030]); ss=FS.ss; out=[]
    d=lambda a,e: np.array([np.sin(a)*np.cos(e),np.sin(e),-np.cos(a)*np.cos(e)])
    A=np.radians(np.linspace(-96,96,97)); E=np.radians(np.linspace(-74,46,61)); rr=np.zeros((61,97))
    for i,e in enumerate(E):
        for j,a in enumerate(A): v=d(a,e); h=his.ray_cast(Vector(O),Vector(v))[0]; rr[i,j]=np.linalg.norm(np.array(h)-O) if h is not None else np.nan
    bad=~np.isfinite(rr)|(rr>.125); rr=rr[tuple(distance_transform_edt(bad,return_indices=True)[1])]; rr=(gaussian_filter(rr,(1.2,1.6))*.7+rr*.3); fr=lambda a,e: map_coordinates(rr,[(np.degrees(e)+74)/2,(np.degrees(a)+96)/2],order=1,mode='nearest') # his jaw, seen from the middle of it
    def at(a,e,h): return O+np.moveaxis(d(a,e),0,-1)*(fr(a,e)+h)[...,None]
    def el_of(a,y): # the direction in which his face is y high
        g=np.radians(np.linspace(-70,44,115)); return np.array([g[np.argmin(np.abs(at(np.full(115,x),g,np.zeros(115))[:,1]-yy))] for x,yy in zip(a,y)])
    def coat(amax,n,top,hang,thick,seed,lay,shift=0.): # clumps side by side, each ending in a point
        rg=np.random.default_rng(seed); m=9; e_=np.linspace(-amax,amax,n+1)+0; e_[1:-1]+=rg.uniform(-.16,.16,n-1)*amax*2/n; V_=[];N_=[];U_=[];C_=[];T_=[]; b0=0
        for q in range(n):
            x=np.linspace(-1,1,m); a=np.radians(np.clip(e_[q]+(e_[q+1]-e_[q])*(x*1.10+1)/2+shift,-94,94)); ad=np.degrees(np.abs(a)); mid=np.degrees(a[m//2]); t=np.linspace(0,1,15); tip=1-np.abs(x)**1.5; e0=el_of(a,np.interp(ad,*top)+tip*.0030*rg.uniform(.4,1.5)); eb=np.radians(np.interp(ad,[0,30,60,96],[-52,-50,-46,-40])); L=hang(abs(mid))*rg.uniform(.75,1.2); row=[]
            for k in t:
                f=min(k/.78,1); e=e0+(eb-e0)*f*(.80+.20*tip); p=at(a,e,thick*(np.sin(min(f*1.5,1)*np.pi/2)**.8)*(.55+.45*np.sqrt(np.clip(1-x**2,0,1)))*(1-.25*f)+.0004); dn=max(k-.78,0)/.22; c=p.mean(0); w=1-dn**1.4; g=np.array([0,-1,0])*.8+un(np.array([c[0]*.3,0,-abs(c[2])*.4]))*.45; p=c+(p-c)*np.array([w,1-dn*.5,w])[None]+un(g)*L*dn*(.35+.65*tip[:,None]); row.append(p)
            P=np.array(row); dx=np.gradient(P,axis=1); dy=np.gradient(P,axis=0); nn=un(np.cross(dx,dy)); s_=np.sign((nn*(P-O)).sum(-1).mean()) or 1; nn=un(nn*s_*.6+un(P-O-np.array([0,-.01,.01]))*.9); X,Tt=np.meshgrid(x,t); V_.append(P.reshape(-1,3)); N_.append(nn.reshape(-1,3)); U_.append(np.c_[X.ravel(),np.full(X.size,-.2)]); C_.append(np.c_[np.full(X.size,lay),np.full(X.size,rg.random()),Tt.ravel(),np.ones(X.size)]); y,z=np.meshgrid(np.arange(14),np.arange(m-1),indexing='ij'); I=(y*m+z).ravel()+b0; T_.append(np.r_[np.c_[I,I+1,I+m],np.c_[I+1,I+m+1,I+m]]); b0+=X.size
        return V_,N_,U_,C_,T_
    def join(*G):
        o=[[],[],[],[],[]]; b=0
        for g in G: n=sum(len(v) for v in g[0]); [o[k].extend(g[k]) for k in range(4)]; o[4]+=[t+b for t in g[4]]; b+=n
        return [np.concatenate(x) for x in o]
    def tash(w,drop,th,seed): # two pointed halves from under the nose
        g=[[],[],[],[],[]]; b=0; rg=np.random.default_rng(seed)
        for sg in (1,-1):
            for lay,k0,dy in ((.98,1.,0),(.80,.72,-.0022)):
                t=np.linspace(0,1,17); x=np.linspace(-1,1,7); a=np.radians(sg*(1.2+w*k0*t)); y=.0500-.0010*np.sin(t*3)-drop*t**2.2+dy; wd=th*(np.sin(np.clip(t*1.06+.10,0,1)*np.pi)**.62); P=np.array([[at(np.array([aa]),el_of([aa],[yy+q*ww]),np.array([.0004+.0030*np.sqrt(max(0,1-q*q))*min(1,ww/th*1.3)]))[0] for q in x] for aa,yy,ww in zip(a,y,wd)]); nn=un(P-O); nn=un(nn+np.array([0,1,0])*x[None,:,None]*.5); X,Tt=np.meshgrid(x,t); n=X.size
                g[0].append(P.reshape(-1,3)); g[1].append(nn.reshape(-1,3)); g[2].append(np.c_[X.ravel()*.95,np.full(n,-.2)]); g[3].append(np.c_[np.full(n,lay),np.full(n,rg.random()),Tt.ravel(),np.ones(n)]); u,v=np.meshgrid(np.arange(16),np.arange(6),indexing='ij'); I=(u*7+v).ravel()+b; g[4].append(np.r_[np.c_[I,I+1,I+7],np.c_[I+1,I+8,I+7]]); b+=n
        return g
    full=([0,10,17,26,36,50,64,78,96],[.0270,.0275,.0300,.0455,.0490,.0540,.0640,.0800,.1080]); chin=([0,8,16,24],[.0245,.0235,.0190,.0140]); ch=lambda a: .0100-.0062*min(a/70,1); lower=lambda q,k: (q[0],[v-k for v in q[1]])
    sets={2:join(coat(21,5,chin,lambda a:.0125-.006*a/21,.0042,3,.98),coat(17,4,lower(chin,.004),lambda a:.0150,.0026,4,.72),tash(23,.0070,.0030,5)),3:join(coat(93,19,full,ch,.0052,6,.98),coat(90,16,lower(full,.006),lambda a: ch(a)*1.25,.0030,7,.70,2.),tash(26,.0085,.0034,8)),4:join(tash(27,.0060,.0040,9))}
    for i,(q,N,U,C,Tt) in sets.items(): out.append((i,q,N,dict(UV=U,ao=C[:,0],b=C[:,1]*255,c=C[:,2]*255,cap=C[:,3],T=Tt))); print(i,len(q),np.round(q.min(0),4),np.round(q.max(0),4))
    b_=b''; J=dict(parts=[])
    for i,q,N,b in out:
        n=len(q); U=b['UV']; C=np.c_[b['ao'],b['b']/255,np.clip(b['c']/255,0,1),np.ones(n)]; e=dict(id=i,n=n)
        for nm,x in (('V',half(q+H.at_,16384)),('N',half(un(N),127)),('U',half(np.c_[U[:,0],np.full(n,-.2)],1024)),('C',(np.clip(C,0,1)*255+.5).astype('u1')),('I',b['T'][:,::-1].astype('<i4'))): y=np.ascontiguousarray(x).tobytes(); e[nm]=[len(b_),len(y)]; b_+=y
        J['parts'].append(e)
    J['raw']=len(b_); j=json.dumps(J,separators=(',',':')).encode(); open(H.GAME+'beard.bin','wb').write(len(j).to_bytes(4,'little')+j+zlib.compress(b_,9))
def stubble(V,N,U,T,S=512):
    A,m=FS.raster(U,T,np.c_[V,N],S); P=A[...,:3]; idx=distance_transform_edt(~m,return_indices=True)[1]; P=P[tuple(idx)]; az=np.degrees(np.arctan2(P[...,0],-(P[...,2]-.012))); y=P[...,1]; a=np.abs(az); ss=FS.ss
    top=np.interp(a,[0,9,15,27,36,50,64,76,90],[.0360,.0355,.0350,.0500,.0530,.0580,.0710,.0900,.1100])-.0035 # the line it grows up to on the cheek
    ym=.0345; lip=(np.exp(-((y-(ym+.0125))/.0062)**2)*ss(27,17,a)); jaw=ss(-.004,.016,top-y); mouth=np.exp(-((y-ym)/.0062)**2)*ss(17,12,a); d=np.clip(np.maximum(jaw,lip)-mouth*1.2,0,1)*ss(96,84,a); d=gaussian_filter(d,S/170)
    rg=np.random.default_rng(5); G=np.zeros((S*3,S*3)); n=2600; pts=np.argwhere(m&(d>.15)); pts=pts[rg.permutation(len(pts))[:n]]
    from PIL import ImageDraw; im=Image.new('L',(S*3,S*3)); dr=ImageDraw.Draw(im)
    for r,c in pts:
        if rg.random()>d[r,c]*1.1: continue
        s=1 if c>S/2 else -1; L=rg.uniform(9,17)*S/512; an=rg.normal(0,.35); x0,y0=c*3+rg.uniform(0,3),r*3+rg.uniform(0,3); dr.line([x0,y0,x0+np.sin(an)*L+s*L*.25,y0+np.cos(an)*L],fill=int(rg.uniform(150,255)),width=3)
    G=np.asarray(im.resize((S,S),Image.LANCZOS)).astype(float)/255; Image.fromarray((np.dstack([d*m[...,None][...,0],G*m,np.zeros((S,S))])*255+.5).astype('u1')).save(H.GAME+'stubble.png')
if __name__=='__main__':
    V,N,U,T=FS.raw(); print('his face',V.min(0),V.max(0)); beards(V,T); stubble(V,N,U,T)
