"""Tailoring kit: smooth pattern surfaces, folds drawn as strokes, and painted panels that also raise the surface."""
from geo import *; from rig import *; from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import map_coordinates, gaussian_filter
hx=lambda s,a=255: (int(s[1:3],16),int(s[3:5],16),int(s[5:7],16),a)
def nrm(P,wrap): # surface normals of a pattern grid
    a=np.gradient(P,axis=0); b=(np.roll(P,-1,1)-np.roll(P,1,1))*.5 if wrap else np.gradient(P,axis=1); n=np.cross(b,a); return n/np.maximum(np.linalg.norm(n,axis=-1,keepdims=True),1e-9)
def away(P,N,cen): d=(P-cen); s=np.sign((d*N).sum(-1).mean()); return N*(s if s else 1)
def strokes(X,Y,S,wrap=None): # X across, Y along, both in metres on the cloth. stroke: points, width, height[, sharp side, width at the end]
    D=np.zeros_like(X); sh=X.shape; q=np.stack([X.ravel(),Y.ravel()],1)
    for s in S:
        p,w,h=s[:3]; side=s[3] if len(s)>3 else 1; w2=s[4] if len(s)>4 else w; C=cat([(a,b,0) for a,b in p],26)[:,:2]; T=np.gradient(C,axis=0); T/=np.linalg.norm(T,axis=1,keepdims=True)
        lo,hi=C.min(0)-3.2*max(w,w2),C.max(0)+3.2*max(w,w2)
        for k in((0,) if wrap is None else (-1,0,1)):
            o=np.array([k*(wrap or 0),0]); m=((q+o>lo)&(q+o<hi)).all(1)
            if not m.any(): continue
            e=(q[m]+o)[:,None]-C[None]; d2=(e**2).sum(-1); i=d2.argmin(1); j=np.arange(len(i)); v=e[j,i]; t=i/25.; along=(v*T[i]).sum(1); t=np.clip(t+along/ (np.linalg.norm(np.diff(C,axis=0),axis=1).sum()+1e-6),0,1); sd=(v[:,0]*T[i][:,1]-v[:,1]*T[i][:,0])*side; W=w+(w2-w)*t; u=sd/W
            f=np.where(u<0,np.exp(-(u/1.15)**2),np.exp(-(u/.42)**2)) - .42*np.exp(-((u-.95)/.42)**2); tp=ss(0,.22,t)*(1-ss(.62,1.,t)); far=np.exp(-(np.maximum(np.abs(along)-W*.6,0)/(W*.5+1e-6))**2); D.ravel()[np.nonzero(m)[0]]+=f*tp*far*h
    return D
class Canvas: # paint and relief share one drawing, measured in metres
    def __init__(s,w,h,ppm=1600): s.w,s.h,s.k=w,h,ppm*2; s.sz=(int(w*s.k),int(h*s.k)); s.im=Image.new('RGBA',s.sz,(0,0,0,0)); s.hm=Image.new('F',s.sz,0.); s.d=ImageDraw.Draw(s.im); s.g=ImageDraw.Draw(s.hm)
    def P(s,pts): return [(x*s.k,y*s.k) for x,y in pts]
    def line(s,pts,w,c,smooth=0): q=s.P(cat([(a,b,0) for a,b in pts],smooth)[:,:2] if smooth else pts); s.d.line(q,fill=c,width=max(1,int(w*s.k)),joint='curve')
    def poly(s,pts,c=None,h=None): q=s.P(pts); c and s.d.polygon(q,fill=c); h is not None and s.g.polygon(q,fill=float(h))
    def ridge(s,pts,w,h,smooth=0): q=s.P(cat([(a,b,0) for a,b in pts],smooth)[:,:2] if smooth else pts); s.g.line(q,fill=float(h),width=max(1,int(w*s.k)),joint='curve')
    def stitch(s,pts,c=(150,160,185,255),w=.0009,on=.0036,off=.0022,smooth=60):
        p=cat([(a,b,0) for a,b in pts],smooth)[:,:2]; L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(p,axis=0),axis=1))]; x=0
        while x<L[-1]-on: q=[tuple(np.array([np.interp(v,L,p[:,0]),np.interp(v,L,p[:,1])])*s.k) for v in(x,x+on)]; s.d.line(q,fill=c,width=max(1,int(w*s.k))); x+=on+off
    def dots(s,box,c,p=.0032,f=lambda u,v:.6):
        x0,y0,x1,y1=box; r=0; y=y0
        while y<y1:
            x=x0+(p/2 if r%2 else 0)
            while x<x1: q=p*.5*f((x-x0)/(x1-x0),(y-y0)/(y1-y0)); a,b=x*s.k,y*s.k; q*=s.k; q>.5 and s.d.ellipse([a-q,b-q,a+q,b+q],fill=c); x+=p
            y+=p*.866; r+=1
    def relief(s,X,Y,soft=.0009): H=gaussian_filter(np.asarray(s.hm),soft*s.k); return map_coordinates(H,[np.clip(Y*s.k,0,s.sz[1]-1),np.clip(X*s.k,0,s.sz[0]-1)],order=1)
class Atlas:
    def __init__(s,W=4096,H=2048): s.W,s.H=W,H; s.im=Image.new('RGBA',(W,H),(0,0,0,0)); s.x=s.y=s.row=4
    def put(s,cv):
        im=cv.im; w,h=im.size[0]//2,im.size[1]//2; a=np.asarray(im).astype('f4'); al=a[...,3:]; a[...,:3]*=al/255; pm=Image.fromarray(np.clip(a,0,255).astype('u1')).resize((w,h),Image.BOX); a=np.asarray(pm).astype('f4'); a[...,:3]=np.where(a[...,3:]>0,a[...,:3]*255/np.maximum(a[...,3:],1),0)
        # bleed colour outwards so edges stay clean when it shrinks
        A=a[...,3]; rgb=a[...,:3]; m=A>8; from scipy.ndimage import distance_transform_edt; i=distance_transform_edt(~m,return_indices=True)[1] if m.any() else None; rgb=rgb[tuple(i)] if m.any() else rgb; im=Image.fromarray(np.dstack([rgb,A]).clip(0,255).astype('u1'))
        if s.x+w+8>s.W: s.x=4; s.y+=s.row+8; s.row=0
        assert s.y+h<=s.H,('atlas full',s.y,h); s.im.paste(im,(s.x,s.y)); r=(s.x,s.y,w,h); s.x+=w+8; s.row=max(s.row,h); return r
    def uv(s,r,cv,X,Y): return np.stack([(r[0]+.5+X/cv.w*(r[2]-1))/s.W,(r[1]+.5+Y/cv.h*(r[3]-1))/s.H],-1)
def metric(P,wrap): # distances over the cloth: around and along
    r,c=P.shape[:2]; Q=np.concatenate([P,P[:,:1]],1) if wrap else P; dx=np.linalg.norm(np.diff(Q,axis=1),axis=-1).mean(0); X=np.r_[0,np.cumsum(dx)]; dy=np.linalg.norm(np.diff(P,axis=0),axis=-1).mean(1); Y=np.r_[0,np.cumsum(dy)]; return np.tile(X[None],(r,1)),np.tile(Y[:,None],(1,len(X))),X[-1],Y[-1]
class Surf: # finished cloth you can place things on
    def __init__(s,P,wrap,cen): s.P=P; s.wrap=wrap; s.N=nrm(P,wrap); s.N=away(P,s.N,cen); s.cen=cen
    def at(s,A_,i,j): r,c=s.P.shape[:2]; i=np.atleast_1d(np.asarray(i,float)); j=np.atleast_1d(np.asarray(j,float)); m='wrap' if s.wrap else 'nearest'; Q=A_; 
    def p(s,i,j): return s._s(s.P,i,j)
    def n(s,i,j): q=s._s(s.N,i,j); return q/np.linalg.norm(q,axis=-1,keepdims=True)
    def _s(s,A_,i,j):
        r,c=A_.shape[:2]; i,j=np.broadcast_arrays(np.atleast_1d(np.asarray(i,float)),np.atleast_1d(np.asarray(j,float))); i0=np.clip(np.floor(i).astype(int),0,r-2); u=(i-i0)[:,None]
        if s.wrap: j0=np.floor(j).astype(int)%c; j1=(j0+1)%c
        else: j0=np.clip(np.floor(j).astype(int),0,c-2); j1=j0+1
        v=(j-np.floor(j))[:,None] if s.wrap else (j-j0)[:,None]; return (A_[i0,j0]*(1-v)+A_[i0,j1]*v)*(1-u)+(A_[i0+1,j0]*(1-v)+A_[i0+1,j1]*v)*u
