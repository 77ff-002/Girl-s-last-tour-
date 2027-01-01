"""Build immutable snow relief from a --survey59 capture. All coordinates in metres."""
import json,struct,zlib,math
from pathlib import Path
import numpy as np
import cv2
from scipy.ndimage import gaussian_filter
root=Path(__file__).resolve().parents[2]
src=root/'City012'
study=root/'Study/Snow59'
paths=json.loads((src/'network.citydata').read_text('utf8'))['paths']
pitch=.5
step=48
N=int(step/pitch)
chunks=[]
def sat(x,a=0.,b=1.):
 t=np.clip((x-a)/(b-a),0,1)
 return t*t*(3-2*t)
def dist(mask):
 return cv2.distanceTransform(mask.astype('uint8'),cv2.DIST_L2,5)*pitch
def build(names,routes,mode,seed):
 tiles={}
 for key in names:
  for x,z,h in np.fromfile(study/(key+'.raw'),dtype=[('x','i4'),('z','i4'),('height','f4',(192,192))]):
   tiles[int(x),int(z)]=h
 x0,z0=map(min,zip(*tiles))
 x1,z1=[max(t)+96 for t in zip(*tiles)]
 H=np.zeros(((z1-z0)*2,(x1-x0)*2),np.float32)
 for (x,z),h in tiles.items():H[2*(z-z0):2*(z-z0)+192,2*(x-x0):2*(x-x0)+192]=h
 Z,X=np.indices(H.shape,dtype=np.float32)*pitch
 Z+=z0;X+=x0
 # A variable-width band round each authored journey, plus specific open yards.
 lines=np.zeros_like(H,np.uint8)
 for i in routes:
  p=np.array(paths[i]['p'])[:,[0,2]]
  if i==36:p=np.vstack([p,[350,-1246]])
  cv2.polylines(lines,[np.rint((p-[x0,z0])/pitch).astype('int32')],False,1,1)
 D=dist(lines==0)
 rng=np.random.default_rng(seed)
 def noise(a,b):
  raw=rng.normal(size=(int(H.shape[0]*pitch/b)+2,int(H.shape[1]*pitch/a)+2)).astype('f')
  return cv2.resize(raw,(H.shape[1],H.shape[0]),interpolation=cv2.INTER_CUBIC)
 long=noise(26,13)
 wind=noise(6.4,2.7)
 grain=noise(1.3,.91)
 def oval(x,z,w,d):
  return np.hypot((X-x)/w,(Z-z)/d)
 def outbox(x,z,w,d):
  return sat(np.maximum(abs(X-x)-w,abs(Z-z)-d),0,2.1)
 patch=.12*long+.077*wind+.036*grain
 level=152 if mode=='yard' else 352 if mode=='grave' else 682
 if mode=='yard':
  # Ep 1, bridge-end stop and wrecks; Ep 2, whiteout, pipe works and warehouse door.
  edge=np.minimum.reduce([D/54,oval(309,1108,169,136),oval(157,1096,123,96),oval(-267,1190,87,115),oval(-270,1273,60,34)])
  mask=(1-sat(edge+patch,.68,1.1))*sat(X,-353,-304)*(1-sat(X,412,435))*(1-sat(Z,1290,1317))
  mask*=outbox(-272,1209,12,18.7)*outbox(-272,1255,13,11)
  amount=.89+.08*sat(-X,0,100)
  # Keep the truss, machinery and openings clean. 
  mask*=1-sat(H,154.7,157.4)
 elif mode=='grave':
  # Ep 8: blowing snow between the tablets, dwindling at the shaft door.
  mask=(1-sat(D/31+patch,.56,1.05))*sat(-Z,531,570)*sat(X,-99,-73)
  mask*=1-sat(H,352.8,354.8)
  amount=.73
 else:
  # Ep 11-12: snow begins past the plate field, thick around the vessel and on deck.
  edge=np.minimum.reduce([D/53,oval(335,-1199,88,124),oval(349,-1085,85,85)])
  mask=(1-sat(edge+patch,.65,1.1))*sat(X,-32,31)*(1-sat(X,880,1104))
  amount=.72+.29*sat(710-X,0,295)
  # The game's square trigger over the ladder is not the round steel coaming.
  # Use the physical deck plane and recess the snow inside the lip.
  ring=np.hypot(X-331,Z+1239)
  H[(ring<2.08)&(H>691.25)]=691.4
  deck=(abs(X-331)<4.5)&(Z< -1220)&(Z> -1285)&(abs(H-691.4)<.16)
  hull=outbox(331,-1251,10.8,41.5)
  mask*=np.where(deck,sat(ring,.88,1.77),hull*(1-sat(H,687,688.2)))
  mask*=outbox(342.9,-1234,.58,.72)
 # Discontinuities are hard boundaries. No bridging gullies, wall faces, or unsupported overhangs.
 valid=(H>level-2.5)&(mask>.012)
 K=np.ones((3,3),'uint8')
 abrupt=(cv2.dilate(H,K)-cv2.erode(H,K))>.58
 near=dist(valid & ~abrupt)
 blockers=(H==0)|(H>level+.8)|abrupt
 lee=dist(~blockers)
 # Rounded wind tails and rolled banks around obstacles. Keep clear of pickup points.
 shoulder=sat(D,2.25,6.3)
 bank=(.13+.21*sat(.56*long+.33*wind,-.4,1.1))*np.exp(-((lee-1.55)/1.87)**2)
 ribs=.205*sat(long*.54+wind*.47+.12*grain,.06,1.15)
 # Uneven windrows flank the compact wheelway. Break them up into shallow
 # crescents with a long windward ramp and a shorter shaded lee face.
 ridge=D-(4.35 if mode=='grave' else 5.4)+.75*wind+.82*long
 ribbon=np.exp(-(ridge/np.where(ridge<0,1.13,2.55))**2)*sat(.91*long+.49*wind+.26*grain,-.9,.74)
 pile=shoulder*(bank*1.15+ribs+.285*ribbon)
 # Wind-scooped dips across open areas; never cut into the existing road.
 pile+=.055*sat(.38*wind+.61*long+.15*grain,-.18,1.1)*sat(D,1.1,3.6)
 for x,z in ([(398,1168),(394,1044),(274,1068),(246,1134),(168,1063)] if mode=='yard' else []):
  pile*=sat(np.hypot(X-x,Z-z),3,8)
 if mode=='upper':
  pile*=np.where(deck,.22,1.)
  pile+=np.where(deck,.115*np.exp(-((np.hypot(X-331,Z+1239)-2.16)/.65)**2),0)
 lane=.064+.016*long+.012*wind+.006*grain+.045*shoulder
 T=(np.clip(lane,.031,.14)+np.minimum(pile,.45))*amount
 T*=sat(mask*(1.02+patch),.025,.81)*sat(near,.0,1.05)
 T=np.where(valid,np.minimum(T,.48),0)
 # Keep readable patches of swept asphalt in the graveyard and around the industry.
 if mode=='grave':T*=sat(.65*long+.44*wind+.26*grain,-.98,-.32)
 if mode=='yard':T*=sat(.74*long+.44*wind+.25*grain,-1.69,-.64)
 T=gaussian_filter(T,.81)*valid
 if mode=='upper':
  T=np.where(deck,np.minimum(T,.032+.129*sat(ring,1.45,2.36)),T)
 # Feather the limits of the surveyed atlas; no vertical cuts at outermost tiles.
 T*=sat(np.minimum.reduce([X-x0,x1-step-X,Z-z0,z1-step-Z])+.8*wind,1,12)
 # Bury the edge row in its own supporting surface, rather than alpha-fading a rectangle.
 T=np.where(T<.008,-.023,T).astype('f')
 # Soft relief lighting baked at half-metre resolution. A small ambient cavity
 # is preserved under the edge of each wind lip even in flat blizzard lighting.
 dz,dx=np.gradient(gaussian_filter(np.maximum(0,T),.74),pitch)
 cavity=np.clip(gaussian_filter(np.maximum(0,T),2.6)-np.maximum(0,T),0,.21)
 occ=np.clip(.25*np.exp(-lee/1.18)+.035*wind+.018*grain+.95*dx-.64*dz+.83*cavity,-.145,.37)
 nv=nt=0
 for j in range(0,H.shape[0]-N+1,N):
  for i in range(0,H.shape[1]-N+1,N):
   sl=np.s_[j:j+N+1,i:i+N+1]
   h=H[sl]
   t=T[sl]
   if t.max()<.01:continue
   idx=np.arange(h.size,dtype='i').reshape(h.shape)
   a,b,c,d=[v.ravel() for v in (idx[:-1,:-1],idx[1:,:-1],idx[1:,1:],idx[:-1,1:])]
   tri=np.vstack((np.stack([a,b,c],axis=1),np.stack([a,c,d],axis=1)))
   heights=h.ravel()[tri]
   tri=tri[(np.ptp(heights,axis=1)<.38)&(heights.min(1)>0)&(t.ravel()[tri].max(1)>.008)]
   if len(tri)<4:continue
   used,indices=np.unique(tri.ravel(),return_inverse=True)
   xyz=np.stack([v[sl].ravel()[used] for v in [X,H,Z]],axis=1).astype('<f')
   uv=np.stack([v[sl].ravel()[used] for v in [T,occ]],axis=1).astype('<f')
   # Centimetre floor + mm depth map for fixed-time contact and footfall lookups.
   contact=np.stack([np.round(h[:-1,:-1]*20),np.maximum(0,t[:-1,:-1]*1000)],axis=2).astype('<u2')
   blob=xyz.tobytes()+uv.tobytes()+indices.astype('<i').tobytes()+contact.tobytes()
   packed=zlib.compress(blob,4)
   chunks.append(struct.pack('<iiIIII',int(X[j,i]),int(Z[j,i]),len(xyz),indices.size,len(blob),len(packed))+packed)
   nv+=len(xyz);nt+=len(tri)
 print(mode,nv,nt,'max',round(float(T.max()),3))
build(['yard'],[3,4],'yard',59)
build(['grave'],[20],'grave',60)
build(['upper','return'],[35,36,37],'upper',61)
out=src/'drifts59.citybin'
out.write_bytes(struct.pack('<II',59,len(chunks))+b''.join(chunks))
print(len(chunks),'chunks',out.stat().st_size,'bytes')
