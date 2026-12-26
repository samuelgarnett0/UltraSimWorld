"""Draws the shadows on Aethel's face the way an animator would: for every direction the light can come from there is one clean shape, nose and all.
faceshade.png: R how far round to his right the light can go before this point falls into shade, G the same to his left, B shade cast by the fringe, A unused.
Also redraws the lower lids on face.png along the real edge of the eye."""
import numpy as np, trimesh, json; from PIL import Image, ImageDraw; from scipy.ndimage import gaussian_filter, distance_transform_edt, map_coordinates
import hairpatch as H; from geo import *; R=lambda *v: np.array(v,float); un=lambda q: q/np.maximum(np.linalg.norm(q,axis=-1,keepdims=True),1e-9); S=768; G=H.GAME
def raw():
    sk=open(H.S_,'rb').read(); J,_=H.read(); nv,ni=J['skull']; f=lambda a,w,t='<f4': np.frombuffer(sk[nv*a:nv*a+nv*w*4],t).reshape(-1,w).astype(float); V=f(0,3)-H.at_; N=f(12,3); U=f(24,2); C=f(40,4); T=np.frombuffer(sk[nv*88:nv*88+ni*4],'<i4').reshape(-1,3); T=T[(C[T,0]==0).all(1)]; return V,N,U,T
def raster(U,T,A,S): # attributes over the texture
    out=np.zeros((S,S,A.shape[1])); m=np.zeros((S,S),bool)
    for t in T:
        p=U[t]*S-.5; lo=np.floor(p.min(0)).astype(int); hi=np.ceil(p.max(0)).astype(int); lo=np.clip(lo,0,S-1); hi=np.clip(hi,0,S-1); x,y=np.meshgrid(np.arange(lo[0],hi[0]+1),np.arange(lo[1],hi[1]+1)); d=(p[1,1]-p[2,1])*(p[0,0]-p[2,0])+(p[2,0]-p[1,0])*(p[0,1]-p[2,1])
        if abs(d)<1e-12: continue
        a=((p[1,1]-p[2,1])*(x-p[2,0])+(p[2,0]-p[1,0])*(y-p[2,1]))/d; b=((p[2,1]-p[0,1])*(x-p[2,0])+(p[0,0]-p[2,0])*(y-p[2,1]))/d; c=1-a-b; k=(a>-.02)&(b>-.02)&(c>-.02)
        if k.any(): out[y[k],x[k]]=a[k][:,None]*A[t[0]]+b[k][:,None]*A[t[1]]+c[k][:,None]*A[t[2]]; m[y[k],x[k]]=True
    return out,m
def main():
    V,N,U,T=raw(); hv,hn,hu,hc,ht=hair3_(); cen=R(0,.112,.020); ns=un((V-cen)*R(1/.080**2,.55/.12**2,1/.105**2)); y=V[:,1]; x=np.abs(V[:,0]); nose=np.exp(-(x/.017)**2)*ss(.028,.045,y)*ss(.105,.088,y); jaw=ss(.045,.015,y); mix=np.clip(.20+.62*nose,0,1)[:,None]; NN=un(ns*(1-mix)+N*mix); A,m=raster(U,T,np.c_[V,NN,V[:,0]],S); P,NN=A[...,:3],un(A[...,3:6]); ear=np.abs(P[...,0])>.074
    face=trimesh.Trimesh(V,T,process=False); hair=trimesh.Trimesh(hv,ht,process=False); ii=np.where(m); O=P[ii]+NN[ii]*.0012; steps=np.arange(0,96,6); out=np.zeros((S,S,4)); idx=distance_transform_edt(~m,return_indices=True)[1]
    for ch,sg in((0,1),(1,-1)):
        lit=np.ones(len(O),bool); th=np.full(len(O),1.05); prev=np.ones(len(O))*9
        for a in steps:
            e=np.radians(24); q=np.radians(a)*sg; L=R(np.sin(q)*np.cos(e),np.sin(e),-np.cos(q)*np.cos(e)); d=NN[ii]@L; hit=np.zeros(len(O),bool); near=(np.abs(P[ii][:,0])<.045)&(P[ii][:,1]>.02)&(P[ii][:,1]<.095)
            if a>=18: hh=face.ray.intersects_any(O[near]+L*.0010,np.tile(L,(near.sum(),1))); hit[np.where(near)[0]]=hh
            lv=np.where(hit,-.2,d-.13); new=lit&(lv<0); f=np.where(prev<8,np.clip(prev/np.maximum(prev-lv,1e-6),0,1),0); th[new]=np.clip((a-6+6*f[new])/90,0,1.05); lit&=~new; prev=lv
        t=np.zeros((S,S)); t[ii]=th; t=t[tuple(idx)]; sm=gaussian_filter(t,7.0); near_=np.exp(-(P[...,0]/.020)**2); out[...,ch]=sm*(1-near_*.6)+gaussian_filter(t,2.2)*near_*.6
    acc=np.zeros(len(O)); Ls=[(a,e) for a in(-9,-3,3,9) for e in(36,42,48)] # a high soft key, so the shade hugs the ends of the fringe
    for a,e in Ls: a,e=np.radians(a),np.radians(e); L=R(np.sin(a)*np.cos(e),np.sin(e),-np.cos(a)*np.cos(e)); acc+=hair.ray.intersects_any(O+L*.0005,np.tile(L,(len(O),1)))
    f=np.zeros((S,S)); f[ii]=acc/len(Ls)*ss(.040,.060,P[ii][:,1]); f=f[tuple(idx)]; b=gaussian_filter(f,3.2)>.5; sd=distance_transform_edt(~b)-distance_transform_edt(b); out[...,2]=np.clip(.5+gaussian_filter(sd,1.6)/28,0,1); out[...,3]=1
    Image.fromarray((np.clip(out,0,1)*255+.5).astype('u1')[...,:3]).save(G+'faceshade.png'); lids(V,U,T); return out,m
def hair3_(): # whatever hair is in the game file
    J,raw=H.read(); p=0
    for e in J['parts']:
        if e['name']=='hair': break
        p+=H.size(e)
    n=e['nv']; f=lambda o,c: np.frombuffer(raw,'<f4',n*c,p+o*n).reshape(-1,c).astype(float); return f(0,3)-H.at_,f(12,3),f(24,2),f(40,4),np.frombuffer(raw,'<i4',e['ni'],p+88*n).reshape(-1,3)[:,::-1].astype(int)
def lids(V,U,T): # the edge of the eye opening, lower outer part, as a tapering pen line
    _,first,inv=np.unique(np.round(V*20000).astype(int),axis=0,return_index=True,return_inverse=True); inv=inv.ravel(); E=np.sort(inv[np.r_[T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]],1); u,c=np.unique(E,axis=0,return_counts=True); u=u[c==1]; im=Image.open('/home/user/art/cache/face0.png').convert('RGB'); a=np.asarray(im).copy(); W=a.shape[0]
    skin=a[int(W*.35),W//2].copy(); b=[int(W*q) for q in(.265,.335,.535,.595)]; a[b[2]:b[3],b[0]:b[1]]=skin; a[b[2]:b[3],W-b[1]:W-b[0]]=skin; im=Image.fromarray(a); big=im.resize((W*3,W*3),Image.BICUBIC); dr=ImageDraw.Draw(big)
    for sg in(1,-1):
        P=V[first]; k=u[((P[u][:,:,0]*sg).min(1)>.008)&((P[u][:,:,0]*sg).max(1)<.062)&(np.abs(P[u][:,:,1]-.1055).max(1)<.03)]; nb={}
        for p,q in k: nb.setdefault(p,[]).append(q); nb.setdefault(q,[]).append(p)
        if not nb: print('no eye edge',sg); continue
        loops=[]; left=set(nb)
        while left:
            s=left.pop(); L=[s]
            for back in(0,1):
                cur=s
                while True:
                    n=[q for q in nb[cur] if q in left]
                    if not n: break
                    cur=n[0]; left.discard(cur); L.insert(0,cur) if back else L.append(cur)
            loops.append(L)
        L=np.array(max(loops,key=len)); q=P[L]; uv=U[first][L]; x=q[:,0]*sg; y=q[:,1]; i0=np.argmax(x); i1=np.argmin(x); n=len(L); print('eye edge',sg,n,'x',x.min().round(4),x.max().round(4),'y',y.min().round(4),y.max().round(4))
        r=np.roll(np.arange(n),-i0); way=r[:np.where(r==i1)[0][0]+1]; oth=np.r_[r[0],r[::-1]][:n-len(way)+2]; low=way if y[way].mean()<y[oth].mean() else oth; pts=uv[low]; pts=cat(np.c_[pts,np.zeros(len(pts))],500)[:,:2]; mid=uv.mean(0); t=np.linspace(0,1,500); wd=np.interp(t,[0,.10,.30,.52,.62,1],[7.5,6.5,5.0,2.6,1.6,1.2]); col=np.array([22,20,32]); soft=np.array([150,96,84])
        for j in range(500): p=(pts[j]+(pts[j]-mid)*.012)*W*3; r_=wd[j]*W/1024*1.5; cc=tuple((col*(1-ss(.35,.70,t[j]))+soft*ss(.35,.70,t[j])).astype(int)); dr.ellipse([p[0]-r_,p[1]-r_,p[0]+r_,p[1]+r_],fill=cc)
        for tt,ln,an in((.10,15,.35),(.20,11,.10)): j=int(tt*499); p=(pts[j]+(pts[j]-mid)*.012)*W*3; d=un(pts[j]-mid+np.array([0,.012])); o=np.array([-d[1],d[0]]); e_=p+(d*.8+o*an*np.sign(d[0])*0)*ln*3*W/1024; dr.polygon([tuple(p+o*2.6*W/1024*1.5),tuple(e_),tuple(p-o*2.6*W/1024*1.5)],fill=tuple(col))
    big.resize((W,W),Image.LANCZOS).save(G+'face.png')
if __name__=='__main__':
    import os; c='/home/user/art/cache/face0.png'
    if not os.path.exists(c): Image.open(G+'face.png').save(c)
    o,m=main(); f=np.asarray(Image.open(G+'face.png').convert('RGB').resize((S,S))).astype(float)/255; row=[]
    for az in(-70,-35,0,35,70): t=o[...,0 if az>=0 else 1]; l=np.clip((t-abs(az)/90)*30+.5,0,1)*np.clip((o[...,2]-.5)*20+.5,0,1); row.append(f*(l[...,None]+(1-l[...,None])*R(.86,.70,.66)))
    Image.fromarray((np.concatenate(row,1)*255).astype('u1')).resize((S*5//2,S//2)).save('/home/user/art/out/fs.jpg')
