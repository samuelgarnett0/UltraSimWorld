import sys,json,os; from handview import *; from scipy.optimize import differential_evolution, minimize
sub=np.arange(0,len(H['V']),4); W_=H['W'][sub]; V_=H['V'][sub]; own=W_.argmax(1); fin=np.where(own==0,-1,(own-1)//3); seg=np.where(own==0,-1,(own-1)%3); P0=np.r_[[[0,0,0]],H['pos']]
def quick(A,sp,sw,sw2):
    G=[(np.eye(3),np.zeros(3))]
    for i in range(5):
        R=np.eye(3); p=np.zeros(3); last=np.zeros(3)
        for k in range(3):
            q=P0[1+i*3+k]; p=p+R@(q-last); last=q; r=rot(H['axis'][i*3+k],A[i][k])
            if k==0: r=(rot((0,1,0),sw)@rot((1,0,0),sw2) if i==0 else rot((1,0,0),sp[i]))@r
            R=R@r; G.append((R,p))
    o=W_[:,:1]*V_
    for j in range(1,16): R,p=G[j]; o=o+W_[:,j:j+1]*((V_-P0[j])@R.T+p)
    tips=np.array([G[3+i*3][1]+G[3+i*3][0]@(H['tip'][i]-H['pos'][i*3+2]) for i in range(5)]); return o,tips
def sdbox(P,c,R,h): q=np.abs((P-c)@R)-h; return np.linalg.norm(np.maximum(q,0),axis=1)+np.minimum(q.max(1),0),(P-c)@R
def unpack(x): # x: pos3 rot3 | mcp4 pip4 | thumb sw sw2 flex2
    A=np.zeros((5,3)); A[1:,0]=x[6:10]; A[1:,1]=x[10:14]; A[1:,2]=x[10:14]*.62; A[0]=(x[16],x[17],x[17]*1.1); sp=np.array([0,x[18],x[18]*.4,-x[18]*.3,-x[18]]); return A,sp,x[14],x[15]
def frame(x): # columns: across (towards the fingertips), along (top of the phone), screen normal
    a0=rot((1,0,0),x[3])@np.array([0,0,-1.]); n=np.array([-1.,0,0]); al=rot((0,1,0),x[4])@a0; n=rot((0,1,0),x[4])@n; n=rot(al,x[5])@n; ac=np.cross(n,al); return np.stack([ac if ac[1]<0 else -ac,al,n],1)
BRICK='brick' in sys.argv # the old phone: narrower, thicker, and held low so the hand stays under the screen
h=np.array([.0245,.058,.0121]) if BRICK else np.array([.0355,.0735,.0046]); TX,TY=(-.004,-.030) if BRICK else (-.006,-.006); FILE='/grip_brick.json' if BRICK else '/grip_phone.json'
def E(x,full=False):
    A,sp,sw,sw2=unpack(x); P,tips=quick(A,sp,sw,sw2); R=frame(x); c=x[:3]; d,q=sdbox(P,c,R,h); e=0
    pen=np.maximum(.0006-d,0); e+=(pen**2).sum()*2e6
    tq=(tips-c)@R
    for i in range(1,5):
        m=fin==i; e+=(d[m&(seg==2)].min()*1e3)**2*.6+(d[m&(seg==1)].min()*1e3)**2*.25; e+=(max(0,h[0]+.001-tq[i][0])*1e3)**2*.10+(max(0,tq[i][0]-h[0]-.010)*1e3)**2*.1; e+=(max(0,tq[i][2]-h[2]-.004)*1e3)**2*.2+(max(0,-.003-tq[i][2])*1e3)**2*.15
    e+=(d[fin==-1].min()*1e3)**2*.5; th=d[(fin==0)]; tt=tq[0]; e+=((tt[2]-h[2]-.0105)*1e3)**2*.10+(max(0,abs(tt[0]-TX)-.008)*1e3)**2*.05+(max(0,abs(tt[1]-TY)-.006)*1e3)**2*.04
    e+=((x[3]-.30)*4)**2+((x[4]-.22)*3)**2+(x[5]*3)**2+((np.diff(x[6:10])**2).sum()+(np.diff(x[10:14])**2).sum())*3+(x[18]*4)**2+((x[14]-.5)*1)**2+(x[15]*2)**2+(np.maximum(0,.15-x[10:14])**2).sum()*20; g=(tq[1:,1]); e+=(max(0,-(g.min())-.060)*1e3)**2*.05 if not BRICK else (max(0,g.max()+.004)*1e3)**2*.12
    return (e,pen.max()*1e3,tq*1e3,d.min()*1e3) if full else e
b=[(-.075,-.02),(-.12,-.05),(-.05,.03),(.1,.9),(-.2,.7),(-.4,.4)]+[(0,1.2)]*4+[(.1,1.5)]*4+[(-.3,1.3),(-.7,.7),(-.4,.9),(-.2,1.1),(0,.12)]
if __name__=='__main__':
    b[0]=(-.055,-.018); b[1]=(-.115,-.075); b[2]=((-.090,-.030) if BRICK else (-.040,-.014)); b[3]=(.16,.50); b[4]=(-.45,.45); b[5]=(-.35,.35)
    g0=np.array([-.032,-.098,-.022,.30,.0,.0,.15,.15,.18,.22,1.0,1.1,1.05,.9,.9,.0,.25,.35,.03]); lo,hi=np.array(b).T; best=None
    for s in range(3):
        rg=np.random.default_rng(s); I=np.clip(g0+rg.normal(size=(110,19))*(hi-lo)*rg.uniform(.02,.22,(110,1)),lo,hi); I[0]=g0
        r=differential_evolution(E,b,init=I,maxiter=330,seed=s,tol=1e-7,mutation=(.35,.8),recombination=.85,polish=False); f=E(r.x,True); print(s,round(r.fun,2),'inside mm',round(f[1],2),'tips',f[2].round(0).tolist(),flush=True)
        if best is None or r.fun<best.fun: best=r
    x=best.x; print(x.round(3).tolist()); json.dump(x.tolist(),open(os.path.dirname(os.path.abspath(__file__))+FILE,'w')); ms=[]
    A,sp,sw,sw2=unpack(x); P,_=pose(A,sp,sw,sw2=sw2); R=frame(x); bx=trimesh.creation.box(h*2); bv=bx.vertices@R.T+x[:3]; sc=trimesh.creation.box([h[0]*1.86,h[1]*1.9,.0002]); sv=(np.asarray(sc.vertices)+[0,0,h[2]+.0002])@R.T+x[:3]
    board([[(P,H['T'],SK),(bv,np.asarray(bx.faces),(40,42,60)),(sv,np.asarray(sc.faces),(120,220,235))]],'/home/user/art/out/hg.jpg',420)
