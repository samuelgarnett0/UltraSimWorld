"""Shared head helpers."""
from geo import *
R=lambda *v: np.array(v,float)
def rot(yaw=0,pitch=0,roll=0):
    a,b,c=np.radians([yaw,pitch,roll]); Y=np.array([[np.cos(a),0,np.sin(a)],[0,1,0],[-np.sin(a),0,np.cos(a)]]); X=np.array([[1,0,0],[0,np.cos(b),-np.sin(b)],[0,np.sin(b),np.cos(b)]]); Z=np.array([[np.cos(c),-np.sin(c),0],[np.sin(c),np.cos(c),0],[0,0,1]]); return Y@X@Z
class Head: pass
def smooth_face(V,N,cen,rad,k): # calm lighting: mostly the light of a simple egg shape
    e=(V-cen)/rad**2; e/=np.linalg.norm(e,axis=1,keepdims=True); f=k*np.clip((-e[:,2:]+.35)/.7,0,1); M=N*(1-f)+e*f; return M/np.linalg.norm(M,axis=1,keepdims=True)
