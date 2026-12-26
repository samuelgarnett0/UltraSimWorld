"""The user's four-view target (art/mock/polish.jpg) lined up over the game's own four views.
target.json: where the game's camera and head stood in each view, and how the picture lies on them (tools: tgt.py fit).
 ray(i, px, py) -> origin, direction in head space for a pixel of target panel i (0..511); put(i, P) -> pixels of panel i for head-space points.
python target.py -> out/t.jpg: each target panel beside our picture of the same view with the target's outline in red."""
import json, os, numpy as np; from PIL import Image; HERE_=os.path.dirname(os.path.abspath(__file__)); J_=json.load(open(HERE_+'/target.json'))
A='/home/user/art/'; T4=[(0,0),(512,0),(0,512),(512,512)]; at_=np.array([0,1.511,0])
tgt=Image.open(A+'mock/polish.jpg').convert('RGB'); panel=lambda i: tgt.crop((T4[i][0],T4[i][1],T4[i][0]+512,T4[i][1]+512))
def views():
    o=[]
    for i in range(4):
        J=J_['views'][i]; f=lambda a:(np.array(a[:9]).reshape(3,3).T,np.array(a[9:])); o.append((f(J['head']),f(J['cam']),np.tan(np.radians(J['fov'])/2)))
    return o
V_=views(); 
FF_=np.array(J_['fit']); F_=lambda: FF_
def ray(i,px,py):
    f=F_()[i]; q=f@np.array([px,py,1.]); (Rh,oh),(Rc,oc),t=V_[i]; x=(q[0]-320)/320*t; y=-(q[1]-320)/320*t; d=Rc@np.array([x,y,-1.]); return Rh.T@(oc-oh)-at_, Rh.T@(d/np.linalg.norm(d))
def put(i,P):
    (Rh,oh),(Rc,oc),t=V_[i]; w=(np.asarray(P)+at_)@Rh.T+oh; c=(w-oc)@Rc; q=np.stack([320+320*c[:,0]/-c[:,2]/t,320-320*c[:,1]/-c[:,2]/t,np.ones(len(c))],-1); return (q@np.linalg.inv(F_()[i]).T)[:,:2]
if __name__=='__main__':
    import sys
    from scipy.ndimage import binary_erosion; from skimage.transform import warp, AffineTransform; out=Image.new('RGB',(2048,2048)); F=F_()
    for i in range(4):
        b=np.asarray(Image.open(A+'out/v%d.png'%i).convert('RGB').resize((1280,1280),1))/255.; M=np.diag([2.,2,1])@F[i]@np.diag([1/2,1/2,1.]); w=(warp(b,AffineTransform(M),output_shape=(1024,1024))*255).astype('u1'); a=np.asarray(panel(i).resize((1024,1024),1)).astype(int); ln=a.sum(-1)<150; w2=w.copy(); w2[ln]=[255,40,40]; c=Image.new('RGB',(1024,1024)); out.paste(Image.fromarray(w2),((i%2)*1024,(i//2)*1024))
    out.save(A+'out/t.jpg',quality=92)
